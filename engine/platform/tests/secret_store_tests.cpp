// fa/platform/secret_store.h: the file and memory backends in full (what every platform falls back to and what tests use), the
// rules every backend shares (names, counters that only go up, the marks that make a lost item a typed failure, erase), the
// backend record and the fallback with a system store in memory (secret_store_impl.h, FakeSystem), the plain parts of the
// Android and web backends (secret_store_parts.h), and, only when asked for with FA_TEST_REAL_SECRET_STORE=1, the real system
// store of this machine (it may show a keychain prompt: never in CI). Every case leaves the store as the test host set it
// (cmake/doctest_main.cpp: files under FA_SECRET_STORE_DIR), never on the real one.
#include <doctest.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <limits>
#include <string>
#include <system_error>
#include <thread>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/platform/secret_store.h"
#include "../src/secret_store_impl.h"
#include "../src/secret_store_parts.h"

#if defined(_WIN32)
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#else
#include <fcntl.h>
#include <sys/file.h>
#include <unistd.h>
#endif

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kApp = "com.example.secret-test";
using secret_store_detail::FakeSystem;
using secret_store_detail::Item;

// Back to the store the test host set (cmake/doctest_main.cpp: secret_store_use_directory(FA_SECRET_STORE_DIR)); memory when
// the variable is missing, never the system store.
void back_to_host_store() {
#if defined(_WIN32)
    const wchar_t* v = _wgetenv(L"FA_SECRET_STORE_DIR");
#else
    const char* v = std::getenv("FA_SECRET_STORE_DIR");
#endif
    if (v && *v)
        secret_store_use_directory(stdfs::path(v));
    else
        secret_store_use_memory();
}

// The counter (appId, name), which must read without an error.
std::optional<std::uint64_t> counter_of(std::string_view appId, std::string_view name) {
    auto c = secret_store_counter(appId, name);
    REQUIRE_MESSAGE(c.ok(), c.error().to_string());
    return *c;
}

// A scratch folder as the store of every app for the test's lifetime; back to the default after.
struct DirStore {
    stdfs::path root;  // make_temp_dir's folder
    stdfs::path dir;   // the store's base: root, or a folder inside it
    explicit DirStore(const stdfs::path& sub = {}) {
        root = fs::make_temp_dir("fa_test_secret_store").value();
        dir = sub.empty() ? root : root / sub;
        secret_store_use_directory(dir);
    }
    ~DirStore() {
        back_to_host_store();
        std::error_code ec;
        fs::remove_tree(root, ec);
    }
    DirStore(const DirStore&) = delete;
    DirStore& operator=(const DirStore&) = delete;
    stdfs::path folder(const std::string& app = kApp) const { return dir / fs::path_from_utf8(app) / "secret-store"; }
};

std::string read_file(const stdfs::path& p) {
    std::ifstream in(fs::os_path(p), std::ios::binary);
    return std::string(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
}

bool remove_path(const stdfs::path& p) {
    std::error_code ec;
    return fs::remove_file(fs::os_path(p), ec);
}

void write_file(const stdfs::path& p, const std::string& bytes) {
    std::ofstream out(fs::os_path(p), std::ios::binary | std::ios::trunc);
    out << bytes;
}

// A system store in memory (secret_store_impl.h, FakeSystem) whose app folders are under a scratch folder, for the test's
// lifetime; back to the host's store after.
struct FakeStore {
    stdfs::path root;
    FakeSystem fake;
    FakeStore() {
        root = fs::make_temp_dir("fa_test_secret_fake").value();
        fake.status.kind = SecretStoreKind::Keychain;
        fake.status.available = true;
        fake.status.detail = "a store in memory";
        fake.base = root;
        secret_store_detail::use_fake_system(&fake);
    }
    ~FakeStore() {
        secret_store_detail::use_fake_system(nullptr);
        back_to_host_store();
        std::error_code ec;
        fs::remove_tree(root, ec);
    }
    FakeStore(const FakeStore&) = delete;
    FakeStore& operator=(const FakeStore&) = delete;
    stdfs::path folder(const std::string& app = kApp) const { return root / fs::path_from_utf8(app) / "secret-store"; }
    bool has(Item item, std::string_view name, const std::string& app = kApp) const {
        return fake.items.count(app + "\n" + secret_store_detail::item_account(item, name)) != 0;
    }
    void remove(Item item, std::string_view name, const std::string& app = kApp) {
        fake.items.erase(app + "\n" + secret_store_detail::item_account(item, name));
    }
};

struct RulesScope {
    bool before = fs::windows_rules();
    explicit RulesScope(bool on) { fs::set_windows_rules(on); }
    ~RulesScope() { fs::set_windows_rules(before); }
};

}  // namespace

TEST_CASE("secret store: a derived key is stable across calls and runs, and is HMAC-SHA256 of the stored key") {
    DirStore store;
    auto a = secret_store_derive(kApp, "save", "slot 1");
    REQUIRE_MESSAGE(a.ok(), a.error().to_string());
    CHECK(secret_store_last_failure() == SecretStoreFailure::None);
    auto b = secret_store_derive(kApp, "save", "slot 1");
    REQUIRE(b.ok());
    CHECK(*a == *b);

    // Nothing is cached in the process: a "new run" (the store set up again) reads the same key file.
    secret_store_use_system();
    secret_store_use_directory(store.dir);
    auto c = secret_store_derive(kApp, "save", "slot 1");
    REQUIRE(c.ok());
    CHECK(*a == *c);

    // The key file holds 32 random bytes and the result is the HMAC of `info` under that key. The test folder has nothing to
    // choose between, so it writes no backend record.
    const std::string key = read_file(store.folder() / "save.key");
    REQUIRE(key.size() == 32);
    CHECK(!stdfs::exists(fs::os_path(store.folder() / "backend")));
    const crypto::Digest expect = crypto::hmac_sha256(crypto::as_bytes(key), crypto::as_bytes("slot 1"));
    CHECK(std::equal(expect.begin(), expect.end(), a->begin()));
    // The byte-span form is the same function.
    const std::string info = "slot 1";
    auto d = secret_store_derive(
        kApp, "save", std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(info.data()), info.size()));
    REQUIRE(d.ok());
    CHECK(*d == *a);
}

TEST_CASE("secret store: different names, infos and apps give unrelated bytes") {
    DirStore store;
    const auto save = secret_store_derive(kApp, "save", "x").value();
    const auto other = secret_store_derive(kApp, "settings", "x").value();
    const auto info = secret_store_derive(kApp, "save", "y").value();
    const auto empty = secret_store_derive(kApp, "save", std::string_view()).value();
    const auto app2 = secret_store_derive("com.example.other", "save", "x").value();
    CHECK(save != other);
    CHECK(save != info);
    CHECK(save != empty);
    CHECK(save != app2);
    CHECK(read_file(store.folder() / "save.key") != read_file(store.folder("com.example.other") / "save.key"));
}

TEST_CASE("secret store: a counter reads nothing until it is made, only goes up, and a lower value is refused") {
    DirStore store;
    auto start = secret_store_counter(kApp, "save");
    REQUIRE(start.ok());
    CHECK(!start->has_value());
    CHECK(!stdfs::exists(store.folder() / "save.counter"));  // a read creates nothing

    auto raised = secret_store_raise_counter(kApp, "save", 5);
    REQUIRE_MESSAGE(raised.ok(), raised.error().to_string());
    CHECK(*raised == 5);
    CHECK(counter_of(kApp, "save") == std::uint64_t{5});
    CHECK(read_file(store.folder() / "save.counter") == "5\n");
    CHECK(stdfs::exists(store.folder() / "save.counter-made"));

    auto same = secret_store_raise_counter(kApp, "save", 5);
    REQUIRE(same.ok());
    CHECK(*same == 5);

    auto lower = secret_store_raise_counter(kApp, "save", 3);
    REQUIRE(!lower.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Refused);
    CHECK(lower.error().message.find("is at 5; 3 is lower") != std::string::npos);
    CHECK(counter_of(kApp, "save") == std::uint64_t{5});
    CHECK(secret_store_last_failure() == SecretStoreFailure::None);

    const std::uint64_t top = std::numeric_limits<std::uint64_t>::max();
    REQUIRE(secret_store_raise_counter(kApp, "save", top).ok());
    CHECK(counter_of(kApp, "save") == top);

    // A raise makes no key, and another counter is independent.
    CHECK(!stdfs::exists(store.folder() / "save.key"));
    CHECK(!counter_of(kApp, "other").has_value());
}

TEST_CASE("secret store: a key's first derive makes the counter of the same name at 0") {
    DirStore store;
    REQUIRE(secret_store_raise_counter(kApp, "kept", 9).ok());
    REQUIRE(secret_store_derive(kApp, "save", "x").ok());
    REQUIRE(secret_store_derive(kApp, "kept", "x").ok());
    CHECK(counter_of(kApp, "save") == std::uint64_t{0});
    CHECK(counter_of(kApp, "kept") == std::uint64_t{9});  // a counter that was there is left as it is
    CHECK(stdfs::exists(store.folder() / "save.key-made"));
    CHECK(stdfs::exists(store.folder() / "save.counter-made"));
}

TEST_CASE("secret store: writes are atomic and leave no temporary files") {
    DirStore store;
    REQUIRE(secret_store_derive(kApp, "save", "x").ok());
    for (std::uint64_t i = 1; i <= 20; ++i) REQUIRE(secret_store_raise_counter(kApp, "save", i).ok());
    std::vector<std::string> names;
    for (const auto& e : stdfs::directory_iterator(fs::os_path(store.folder())))
        names.push_back(fs::path_to_utf8(e.path().filename()));
    std::sort(names.begin(), names.end());
    CHECK(names == std::vector<std::string>{"lock", "save.counter", "save.counter-made", "save.key", "save.key-made"});
    CHECK(read_file(store.folder() / "save.counter") == "20\n");
}

TEST_CASE("secret store: a counter file another program holds open is a busy error that changes nothing") {
    // Windows refuses to replace a file that is open elsewhere; the Windows rules emulation makes macOS and Linux do the same
    // for a ReadStream. fs::replace_file waits about a second for the reader, then the raise fails with Busy.
    RulesScope rules(true);
    DirStore store;
    REQUIRE(secret_store_raise_counter(kApp, "save", 1).ok());
    {
        fs::ReadStream holder(fs::os_path(store.folder() / "save.counter"));
        REQUIRE(holder.is_open());
        auto raised = secret_store_raise_counter(kApp, "save", 2);
        CHECK(!raised.ok());
        CHECK(secret_store_last_failure() == SecretStoreFailure::Busy);
    }
    CHECK(counter_of(kApp, "save") == std::uint64_t{1});
    auto again = secret_store_raise_counter(kApp, "save", 2);  // the reader let go: it works now
    REQUIRE_MESSAGE(again.ok(), again.error().to_string());
    CHECK(counter_of(kApp, "save") == std::uint64_t{2});
}

TEST_CASE("secret store: an app data folder with accents") {
    DirStore store(stdfs::path(u8"Partidas guardadas ñandú café"));
    auto a = secret_store_derive(kApp, "save", "x");
    REQUIRE_MESSAGE(a.ok(), a.error().to_string());
    REQUIRE(secret_store_raise_counter(kApp, "save", 7).ok());
    CHECK(stdfs::exists(fs::os_path(store.folder() / "save.key")));
    CHECK(stdfs::exists(fs::os_path(store.folder() / "save.counter")));
    CHECK(secret_store_derive(kApp, "save", "x").value() == *a);
    CHECK(counter_of(kApp, "save") == std::uint64_t{7});
    const SecretStoreInfo info = secret_store_info(kApp);
    CHECK(info.kind == SecretStoreKind::File);
    CHECK(info.folder == store.folder());
    // The detail is UTF-8 text, accents included.
    CHECK(info.detail.find(reinterpret_cast<const char*>(u8"ñandú")) != std::string::npos);
}

TEST_CASE("secret store: damaged items are reported and never replaced") {
    DirStore store;
    REQUIRE(secret_store_derive(kApp, "save", "x").ok());
    write_file(store.folder() / "save.key", "short");
    auto key = secret_store_derive(kApp, "save", "x");
    REQUIRE(!key.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Damaged);
    CHECK(key.error().message.find("has 5 bytes, not 32") != std::string::npos);
    CHECK(read_file(store.folder() / "save.key") == "short");  // untouched

    write_file(store.folder() / "save.counter", "12a\n");
    auto counter = secret_store_counter(kApp, "save");
    REQUIRE(!counter.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Damaged);
    CHECK(!secret_store_raise_counter(kApp, "save", 99).ok());
    CHECK(read_file(store.folder() / "save.counter") == "12a\n");

    write_file(store.folder() / "save.counter", "99999999999999999999\n");  // over 2^64 - 1
    CHECK(!secret_store_counter(kApp, "save").ok());
    write_file(store.folder() / "save.counter", "42\r\n");  // a CRLF from an editor on Windows still reads
    CHECK(counter_of(kApp, "save") == std::uint64_t{42});

    // Erase starts over: no key, no counter, no marks; the next derive makes a new key and the counter at 0.
    REQUIRE(secret_store_erase(kApp, "save").ok());
    CHECK(!stdfs::exists(store.folder() / "save.key"));
    CHECK(!stdfs::exists(store.folder() / "save.key-made"));
    CHECK(!stdfs::exists(store.folder() / "save.counter-made"));
    CHECK(!counter_of(kApp, "save").has_value());
    CHECK(secret_store_derive(kApp, "save", "x").ok());
    CHECK(counter_of(kApp, "save") == std::uint64_t{0});
    CHECK(secret_store_erase(kApp, "never-made").ok());
    CHECK(secret_store_erase("com.example.never", "save").ok());
}

TEST_CASE("secret store: erase makes a new key next time") {
    DirStore store;
    const auto before = secret_store_derive(kApp, "save", "x").value();
    REQUIRE(secret_store_erase(kApp, "save").ok());
    const auto after = secret_store_derive(kApp, "save", "x").value();
    CHECK(before != after);
}

TEST_CASE("secret store: bad app ids and names are refused before anything is touched") {
    DirStore store;
    auto space = secret_store_derive("com.example game", "save", "x");
    REQUIRE(!space.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::InvalidArgument);
    CHECK(space.error().message.find("' ' at position 11") != std::string::npos);

    auto upper = secret_store_counter(kApp, "Save");
    REQUIRE(!upper.ok());
    CHECK(upper.error().message.find("did you mean 'save'?") != std::string::npos);

    CHECK(!secret_store_derive("", "save", "x").ok());
    CHECK(!secret_store_derive(kApp, "", "x").ok());
    CHECK(!secret_store_derive("../evil", "save", "x").ok());
    CHECK(!secret_store_derive("a..b", "save", "x").ok());
    CHECK(!secret_store_derive(kApp, ".hidden", "x").ok());
    CHECK(!secret_store_derive(kApp, "a/b", "x").ok());
    CHECK(!secret_store_derive(kApp, std::string(65, 'a'), "x").ok());
    CHECK(!secret_store_derive(std::string(129, 'a'), "save", "x").ok());
    CHECK(secret_store_derive(std::string(128, 'a'), std::string(64, 'a'), "x").ok());
    auto byte = secret_store_derive(kApp, std::string("caf\xc3\xa9"), "x");
    REQUIRE(!byte.ok());
    CHECK(byte.error().message.find("byte 0xc3") != std::string::npos);
    CHECK(secret_store_last_failure() == SecretStoreFailure::InvalidArgument);

    std::error_code ec;
    CHECK(!stdfs::exists(store.dir / "com.example game", ec));
    CHECK(secret_store_info("bad id").available == false);
}

TEST_CASE("secret store: prepare checks the names and answers at once on the desktop") {
    DirStore store;
    int calls = 0;
    bool ok = false;
    secret_store_prepare(kApp, {"save", "settings"}, [&](Result<void> r) {
        ++calls;
        ok = r.ok();
    });
    CHECK(calls == 1);
    CHECK(ok);
    std::string message;
    secret_store_prepare(kApp, {"save", "Bad Name"}, [&](Result<void> r) {
        ++calls;
        message = r.ok() ? std::string() : r.error().message;
    });
    CHECK(calls == 2);
    CHECK(message.find("Bad Name") != std::string::npos);
    secret_store_prepare(kApp, {"save"});  // no callback is fine
}

TEST_CASE("secret store: the memory backend") {
    secret_store_use_memory();
    const SecretStoreInfo info = secret_store_info(kApp);
    CHECK(info.kind == SecretStoreKind::Memory);
    CHECK(info.available);
    CHECK(std::string(secret_store_kind_name(info.kind)) == "memory");
    const auto a = secret_store_derive(kApp, "save", "x").value();
    CHECK(secret_store_derive(kApp, "save", "x").value() == a);
    CHECK(secret_store_derive(kApp, "other", "x").value() != a);
    REQUIRE(secret_store_raise_counter(kApp, "save", 3).ok());
    CHECK(!secret_store_raise_counter(kApp, "save", 2).ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Refused);
    REQUIRE(secret_store_erase(kApp, "save").ok());
    CHECK(!counter_of(kApp, "save").has_value());
    CHECK(secret_store_derive(kApp, "save", "x").value() != a);
    CHECK(counter_of(kApp, "save") == std::uint64_t{0});
    secret_store_use_memory();  // a new, empty store
    CHECK(!counter_of(kApp, "other").has_value());
    back_to_host_store();
}

TEST_CASE("secret store: info names the kinds and the test folder") {
    DirStore store;
    const SecretStoreInfo none = secret_store_info();
    CHECK(none.kind == SecretStoreKind::File);
    CHECK(none.available);
    CHECK(none.folder.empty());
    const SecretStoreInfo app = secret_store_info(kApp);
    CHECK(app.folder == store.folder());
    CHECK(!stdfs::exists(store.folder()));  // info never creates anything
    CHECK(std::string(secret_store_kind_name(SecretStoreKind::DpapiCredman)) == "dpapi+credman");
    CHECK(std::string(secret_store_kind_name(SecretStoreKind::SecretService)) == "secret-service");
    CHECK(std::string(secret_store_kind_name(SecretStoreKind::Keychain)) == "keychain");
    CHECK(std::string(secret_store_kind_name(SecretStoreKind::File)) == "file");
}

TEST_CASE("secret store: threads raising one counter end at the highest value, and agree on one key") {
    DirStore store;
    std::vector<std::thread> threads;
    std::atomic<int> refused{0}, failed{0};
    std::vector<SecretBytes> keys(4);
    for (int t = 0; t < 4; ++t) {
        threads.emplace_back([&, t] {
            keys[static_cast<std::size_t>(t)] = secret_store_derive(kApp, "save", "x").value_or(SecretBytes{});
            for (std::uint64_t i = 1; i <= 50; ++i) {
                auto r = secret_store_raise_counter(kApp, "save", i * 4 + static_cast<std::uint64_t>(t));
                if (!r.ok()) {
                    if (secret_store_last_failure() == SecretStoreFailure::Refused)
                        ++refused;
                    else
                        ++failed;
                }
            }
        });
    }
    for (auto& th : threads) th.join();
    CHECK(failed.load() == 0);
    CHECK(counter_of(kApp, "save") == std::uint64_t{50 * 4 + 3});
    for (const auto& k : keys) CHECK(k == keys[0]);
    CHECK(keys[0] != SecretBytes{});
}

#if !defined(_WIN32) && !defined(__EMSCRIPTEN__)
TEST_CASE("secret store: another process holding the app's lock makes a write busy, never half-done") {
    DirStore store;
    REQUIRE(secret_store_raise_counter(kApp, "save", 1).ok());
    // flock locks belong to the open file: a second open of the lock file in this process stands for another process.
    const stdfs::path lockFile = store.folder() / "lock";
    const int fd = ::open(lockFile.c_str(), O_RDWR);
    REQUIRE(fd >= 0);
    REQUIRE(::flock(fd, LOCK_EX | LOCK_NB) == 0);
    auto raised = secret_store_raise_counter(kApp, "save", 2);  // waits the 5 s safety net, then gives up
    CHECK(!raised.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Busy);
    CHECK(counter_of(kApp, "save") == std::uint64_t{1});  // a read needs no lock
    ::flock(fd, LOCK_UN);
    ::close(fd);
    CHECK(secret_store_raise_counter(kApp, "save", 2).ok());
}
#endif

TEST_CASE("secret store: the real system store of this machine (FA_TEST_REAL_SECRET_STORE=1 only)") {
    const char* optIn = std::getenv("FA_TEST_REAL_SECRET_STORE");
    if (!optIn || std::string(optIn) != "1") {
        MESSAGE("skipped: set FA_TEST_REAL_SECRET_STORE=1 to use this machine's keychain / credential store / keyring");
        return;
    }
    // The test host pointed the store at a folder: this case wants the real one, and goes back after.
    struct Back {
        ~Back() { back_to_host_store(); }
    } back;
    secret_store_use_system();
    const SecretStoreInfo sys = secret_store_info();
    MESSAGE("system store: " << std::string(secret_store_kind_name(sys.kind)) << ", available " << sys.available << ": "
                             << sys.detail);
    const std::string app = "org.factoria.test.secret-store";
    const std::string name = "probe-" + std::to_string(static_cast<unsigned long long>(
                                            std::chrono::steady_clock::now().time_since_epoch().count() % 1000000007));
    const SecretStoreInfo info = secret_store_info(app);
    MESSAGE("app store: " << std::string(secret_store_kind_name(info.kind)) << " in " << fs::path_to_utf8(info.folder));
    auto a = secret_store_derive(app, name, "x");
    REQUIRE_MESSAGE(a.ok(), a.error().to_string());
    auto b = secret_store_derive(app, name, "x");
    REQUIRE(b.ok());
    CHECK(*a == *b);
    REQUIRE(secret_store_raise_counter(app, name, 3).ok());
    CHECK(counter_of(app, name) == std::uint64_t{3});
    CHECK(!secret_store_raise_counter(app, name, 2).ok());
    REQUIRE(secret_store_erase(app, name).ok());
    CHECK(!counter_of(app, name).has_value());
    std::error_code ec;
    if (!info.folder.empty()) fs::remove_tree(info.folder.parent_path(), ec);
}

// ---- Made once, missed when gone ---------------------------------------------------------------------------------------------

TEST_CASE("secret store: a key that was made and is gone is KeyLost, never a new key") {
    DirStore store;
    const auto before = secret_store_derive(kApp, "save", "x").value();
    REQUIRE(remove_path(store.folder() / "save.key"));
    auto lost = secret_store_derive(kApp, "save", "x");
    REQUIRE(!lost.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::KeyLost);
    CHECK(lost.error().message.find("was made and is gone") != std::string::npos);
    CHECK(lost.error().hint.find("secret_store_erase") != std::string::npos);
    CHECK(!stdfs::exists(store.folder() / "save.key"));  // nothing made in its place
    // The counter made with the key is still there: only the key is lost.
    CHECK(counter_of(kApp, "save") == std::uint64_t{0});
    // The game decides: erase, and the next derive makes a new key.
    REQUIRE(secret_store_erase(kApp, "save").ok());
    const auto after = secret_store_derive(kApp, "save", "x");
    REQUIRE_MESSAGE(after.ok(), after.error().to_string());
    CHECK(*after != before);
}

TEST_CASE("secret store: a counter that was made and is gone is CounterLost, never a fresh 0") {
    DirStore store;
    // A counter alone: its mark says it was made.
    REQUIRE(secret_store_raise_counter(kApp, "solo", 3).ok());
    REQUIRE(remove_path(store.folder() / "solo.counter"));
    auto read = secret_store_counter(kApp, "solo");
    REQUIRE(!read.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::CounterLost);
    CHECK(read.error().message.find("its mark is there") != std::string::npos);
    auto again = secret_store_raise_counter(kApp, "solo", 4);
    REQUIRE(!again.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::CounterLost);
    CHECK(!stdfs::exists(store.folder() / "solo.counter"));  // not made again

    // A counter made with its key: the key there and the counter gone (its mark too) is CounterLost as well.
    REQUIRE(secret_store_derive(kApp, "save", "x").ok());
    REQUIRE(remove_path(store.folder() / "save.counter"));
    REQUIRE(remove_path(store.folder() / "save.counter-made"));
    auto keyed = secret_store_counter(kApp, "save");
    REQUIRE(!keyed.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::CounterLost);
    CHECK(keyed.error().message.find("the key of the same name is there") != std::string::npos);
    // A derive of that key goes on: the counter is not made again behind the game's back.
    REQUIRE(secret_store_derive(kApp, "save", "x").ok());
    CHECK(!stdfs::exists(store.folder() / "save.counter"));

    REQUIRE(secret_store_erase(kApp, "solo").ok());
    CHECK(!counter_of(kApp, "solo").has_value());
    REQUIRE(secret_store_raise_counter(kApp, "solo", 1).ok());
    CHECK(counter_of(kApp, "solo") == std::uint64_t{1});
}

// ---- The system store (a fake one): the record, the marks, the fallback ------------------------------------------------------

TEST_CASE("secret store: the record is written once the first item is stored, and never changes") {
    FakeStore store;
    store.fake.newRecord = "keychain-dp";
    const SecretStoreInfo before = secret_store_info(kApp);
    CHECK(before.kind == SecretStoreKind::Keychain);
    CHECK(before.folder == store.folder());
    CHECK(!stdfs::exists(store.folder()));  // info creates nothing

    const auto a = secret_store_derive(kApp, "save", "x");
    REQUIRE_MESSAGE(a.ok(), a.error().to_string());
    CHECK(read_file(store.folder() / "backend") == "keychain-dp\n");
    // The key and the counter are items of the system store; their marks are files next to the record.
    CHECK(store.has(Item::Key, "save"));
    CHECK(store.has(Item::Counter, "save"));
    CHECK(!store.has(Item::KeyMark, "save"));
    CHECK(stdfs::exists(store.folder() / "save.key-made"));
    CHECK(stdfs::exists(store.folder() / "save.counter-made"));
    CHECK(!stdfs::exists(store.folder() / "save.key"));

    // A system that would now pick another place still uses the recorded one.
    store.fake.newRecord = "keychain-login";
    store.fake.recordStatus["keychain-dp"] = "";
    REQUIRE(secret_store_derive(kApp, "other", "x").ok());
    CHECK(read_file(store.folder() / "backend") == "keychain-dp\n");
    CHECK(secret_store_derive(kApp, "save", "x").value() == *a);

    // A record removed by hand comes back with the next call that finds the items.
    REQUIRE(remove_path(store.folder() / "backend"));
    store.fake.newRecord = "keychain-dp";
    REQUIRE(secret_store_derive(kApp, "save", "x").ok());
    CHECK(read_file(store.folder() / "backend") == "keychain-dp\n");
}

TEST_CASE("secret store: a record of another store, or of one that does not answer, changes nothing") {
    FakeStore store;
    std::error_code ec;
    stdfs::create_directories(fs::os_path(store.folder()), ec);
    write_file(store.folder() / "backend", "secret-service\n");
    auto other = secret_store_derive(kApp, "save", "x");
    REQUIRE(!other.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Unavailable);
    CHECK(other.error().message.find("secret-service") != std::string::npos);
    CHECK(!secret_store_info(kApp).available);
    CHECK(store.fake.items.empty());
    CHECK(!stdfs::exists(store.folder() / "save.key-made"));

    store.fake.recordStatus["keychain-login"] = "the login keychain is locked";
    write_file(store.folder() / "backend", "keychain-login\n");
    auto locked = secret_store_raise_counter(kApp, "save", 1);
    REQUIRE(!locked.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Unavailable);
    CHECK(locked.error().message.find("the login keychain is locked") != std::string::npos);
    CHECK(store.fake.items.empty());
    CHECK(read_file(store.folder() / "backend") == "keychain-login\n");
}

TEST_CASE("secret store: a new app falls back to files only where the platform allows it, and stays there") {
    FakeStore store;
    store.fake.status.available = false;
    store.fake.status.detail = "no keyring in this session";
    store.fake.status.fileFallback = false;
    auto refused = secret_store_derive(kApp, "save", "x");
    REQUIRE(!refused.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Unavailable);
    CHECK(refused.error().message.find("no keyring in this session") != std::string::npos);
    CHECK(!stdfs::exists(store.folder() / "backend"));

    store.fake.status.fileFallback = true;
    const auto a = secret_store_derive(kApp, "save", "x");
    REQUIRE_MESSAGE(a.ok(), a.error().to_string());
    CHECK(read_file(store.folder() / "backend") == "file\n");
    CHECK(read_file(store.folder() / "save.key").size() == 32);
    CHECK(secret_store_info(kApp).kind == SecretStoreKind::File);
    // The system store answers again: the app keeps its key in the file.
    store.fake.status.available = true;
    CHECK(secret_store_derive(kApp, "save", "x").value() == *a);
    CHECK(store.fake.items.empty());
}

TEST_CASE("secret store: a key removed from the system store is KeyLost") {
    FakeStore store;
    REQUIRE(secret_store_derive(kApp, "save", "x").ok());
    store.remove(Item::Key, "save");
    auto lost = secret_store_derive(kApp, "save", "x");
    REQUIRE(!lost.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::KeyLost);
    CHECK(!store.has(Item::Key, "save"));
    store.remove(Item::Counter, "save");
    auto counter = secret_store_counter(kApp, "save");
    REQUIRE(!counter.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::CounterLost);
    REQUIRE(secret_store_erase(kApp, "save").ok());
    CHECK(!stdfs::exists(store.folder() / "save.key-made"));
    REQUIRE(secret_store_derive(kApp, "save", "x").ok());
    CHECK(store.has(Item::Key, "save"));
}

TEST_CASE("secret store: a locked store that answers 'not found' is Unavailable, never KeyLost or CounterLost") {
    FakeStore store;
    const auto a = secret_store_derive(kApp, "save", "x");
    REQUIRE(a.ok());
    REQUIRE(secret_store_raise_counter(kApp, "save", 3).ok());
    // Linux: libsecret answers "not found" for the items of a keyring whose unlock prompt was dismissed.
    store.fake.locked = "the default keyring is locked";
    auto derived = secret_store_derive(kApp, "save", "x");
    REQUIRE(!derived.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Unavailable);
    CHECK(derived.error().message.find("locked") != std::string::npos);
    auto counter = secret_store_counter(kApp, "save");
    REQUIRE(!counter.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Unavailable);
    auto raised = secret_store_raise_counter(kApp, "save", 4);
    REQUIRE(!raised.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Unavailable);
    // Nothing was changed: unlocked, the same key and counter.
    store.fake.locked.clear();
    CHECK(secret_store_derive(kApp, "save", "x").value() == *a);
    CHECK(counter_of(kApp, "save") == std::uint64_t{3});
}

TEST_CASE("secret store: prepare_derive checks the names and the size and answers at once on the desktop") {
    DirStore store;
    int calls = 0;
    bool ok = false;
    secret_store_prepare_derive(kApp, {secret_derivation("save", "slot 1"), secret_derivation("save", "slot 2")},
                                [&](Result<void> r) {
                                    ++calls;
                                    ok = r.ok();
                                });
    CHECK(calls == 1);
    CHECK(ok);
    CHECK(!stdfs::exists(store.folder() / "save.key"));  // nothing to load here: the derive makes the key itself

    std::string message;
    secret_store_prepare_derive(kApp, {secret_derivation("Bad Name", "x")}, [&](Result<void> r) {
        ++calls;
        message = r.ok() ? std::string() : r.error().message;
    });
    CHECK(calls == 2);
    CHECK(message.find("Bad Name") != std::string::npos);

    std::vector<SecretDerivation> many(kSecretStoreMaxPreparedDerivations + 1, secret_derivation("save", "x"));
    SecretStoreFailure why = SecretStoreFailure::None;
    secret_store_prepare_derive(kApp, std::move(many), [&](Result<void> r) {
        ++calls;
        CHECK(!r.ok());
        why = secret_store_last_failure();
    });
    CHECK(calls == 3);
    CHECK(why == SecretStoreFailure::InvalidArgument);
}

// ---- The parts of the Android and web backends (secret_store_parts.h) ----------------------------------------------------------

TEST_CASE("secret store parts: the signed counter record of Android") {
    using namespace secret_store_detail;
    SecretBytes mac{};
    for (std::size_t i = 0; i < mac.size(); ++i) mac[i] = static_cast<std::uint8_t>(i * 7 + 1);
    const std::string text = counter_record("42", mac);
    CHECK(text.rfind("factoria-counter 1\n42\n", 0) == 0);
    const auto back = parse_counter_record(text);
    REQUIRE(back.has_value());
    CHECK(back->valueText == "42");
    CHECK(back->mac == mac);
    // CRLF line ends (an editor on Windows) still read.
    std::string crlf;
    for (char c : text) crlf += c == '\n' ? std::string("\r\n") : std::string(1, c);
    CHECK(parse_counter_record(crlf).has_value());
    // Any other form is not a record.
    CHECK(!parse_counter_record("").has_value());
    CHECK(!parse_counter_record("42\n").has_value());
    CHECK(!parse_counter_record(text.substr(0, text.size() - 1)).has_value());  // no final line end
    CHECK(!parse_counter_record(counter_record("4a", mac)).has_value());
    CHECK(!parse_counter_record(counter_record("99999999999999999999", mac)).has_value());
    CHECK(!parse_counter_record("factoria-counter 2\n42\n" + crypto::hex_encode(mac) + "\n").has_value());
    CHECK(!parse_counter_record(text + "extra\n").has_value());
    std::string upper = text;
    for (char& c : upper)
        if (c >= 'a' && c <= 'f') c = static_cast<char>(c - 'a' + 'A');
    CHECK(!parse_counter_record(upper).has_value());
    // The message the HMAC covers changes with the app, the name and the value.
    const std::string m = counter_mac_message("a.b", "save", "1");
    CHECK(m != counter_mac_message("a.c", "save", "1"));
    CHECK(m != counter_mac_message("a.b", "other", "1"));
    CHECK(m != counter_mac_message("a.b", "save", "2"));
    CHECK(counter_mac_message("a", "bc", "1") != counter_mac_message("ab", "c", "1"));
}

TEST_CASE("secret store parts: counter values") {
    using secret_store_detail::counter_value;
    CHECK(counter_value("0") == std::uint64_t{0});
    CHECK(counter_value("17\r\n") == std::uint64_t{17});
    CHECK(counter_value("18446744073709551615") == std::numeric_limits<std::uint64_t>::max());
    CHECK(!counter_value("18446744073709551616").has_value());
    CHECK(!counter_value("").has_value());
    CHECK(!counter_value("-1").has_value());
    CHECK(!counter_value("1 2").has_value());
    CHECK(!counter_value("000000000000000000001").has_value());  // 21 digits
}

TEST_CASE("secret store parts: what the web's prepares loaded") {
    using namespace secret_store_detail;
    PreparedStore p;
    const std::string info = "slot 1";
    const auto infoBytes = crypto::as_bytes(info);
    SecretBytes bytes{};
    bytes[0] = 9;

    CHECK(!p.name("a", "save").has_value());
    CHECK(!p.derived("a", "save", infoBytes).has_value());
    const std::uint64_t g0 = p.generation("a", "save");

    PreparedName stored;
    stored.key = true;
    stored.keyMark = true;
    stored.counter = "5";
    REQUIRE(p.loaded("a", "save", stored, g0));
    REQUIRE(p.put_derived("a", "save", infoBytes, bytes, g0));
    CHECK(p.derived("a", "save", infoBytes) == bytes);
    CHECK(!p.derived("b", "save", infoBytes).has_value());  // apps are apart
    CHECK(p.derived_count() == 1);

    // A later load merges: the higher valid counter stays; a damaged text never replaces a known value.
    PreparedName older;
    older.counter = "3";
    REQUIRE(p.loaded("a", "save", older, g0));
    CHECK(p.name("a", "save")->counter == std::string("5"));
    CHECK(p.name("a", "save")->key);  // what either saw stays
    PreparedName newer;
    newer.counter = "8";
    newer.counterMark = true;
    REQUIRE(p.loaded("a", "save", newer, g0));
    CHECK(p.name("a", "save")->counter == std::string("8"));
    CHECK(p.name("a", "save")->counterMark);
    PreparedName damaged;
    damaged.counter = "x";
    REQUIRE(p.loaded("a", "save", damaged, g0));
    CHECK(p.name("a", "save")->counter == std::string("8"));
    p.counter_written("a", "save", "11");
    CHECK(p.name("a", "save")->counter == std::string("11"));

    // An erase forgets the name's derivations, knows everything is absent, and drops what an older prepare brings.
    p.erased("a", "save");
    const auto after = p.name("a", "save");
    REQUIRE(after.has_value());
    CHECK(!after->key);
    CHECK(!after->keyMark);
    CHECK(!after->counter.has_value());
    CHECK(!after->counterMark);
    CHECK(!p.derived("a", "save", infoBytes).has_value());
    CHECK(p.generation("a", "save") != g0);
    CHECK(!p.loaded("a", "save", stored, g0));
    CHECK(!p.put_derived("a", "save", infoBytes, bytes, g0));
    CHECK(!p.name("a", "save")->key);
    CHECK(p.loaded("a", "save", stored, p.generation("a", "save")));

    // The cap is a count of derivations.
    CHECK(p.has_room(kSecretStoreMaxPreparedDerivations));
    CHECK(!p.has_room(kSecretStoreMaxPreparedDerivations + 1));
    const std::uint64_t g = p.generation("a", "many");
    for (std::size_t i = 0; i < kSecretStoreMaxPreparedDerivations; ++i) {
        const std::string text = std::to_string(i);
        REQUIRE(p.put_derived("a", "many", crypto::as_bytes(text), bytes, g));
    }
    CHECK(!p.has_room(1));
    CHECK(!p.put_derived("a", "many", crypto::as_bytes("one more"), bytes, g));
    CHECK(p.put_derived("a", "many", crypto::as_bytes("0"), bytes, g));  // one it keeps already: replaced, not added
    p.erased("a", "many");
    CHECK(p.has_room(kSecretStoreMaxPreparedDerivations));

    p.set_last_failure("a", "IndexedDB refused");
    CHECK(p.last_failure("a") == "IndexedDB refused");
    CHECK(p.last_failure("b").empty());
    p.set_last_failure("a", {});
    CHECK(p.last_failure("a").empty());
    p.clear();
    CHECK(!p.name("a", "save").has_value());
}

#if defined(_WIN32)
TEST_CASE("secret store: another process holding the app's lock (LockFileEx) makes a write busy, never half-done") {
    DirStore store;
    REQUIRE(secret_store_raise_counter(kApp, "save", 1).ok());
    // LockFileEx locks belong to the handle: a second handle in this process stands for another process.
    const stdfs::path lockFile = fs::os_path(store.folder() / "lock");
    HANDLE h = CreateFileW(lockFile.c_str(), GENERIC_READ | GENERIC_WRITE,
                           FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr, OPEN_EXISTING,
                           FILE_ATTRIBUTE_NORMAL, nullptr);
    REQUIRE(h != INVALID_HANDLE_VALUE);
    OVERLAPPED ov{};
    REQUIRE(LockFileEx(h, LOCKFILE_EXCLUSIVE_LOCK | LOCKFILE_FAIL_IMMEDIATELY, 0, 1, 0, &ov));
    auto raised = secret_store_raise_counter(kApp, "save", 2);  // waits the 5 s safety net, then gives up
    CHECK(!raised.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Busy);
    CHECK(counter_of(kApp, "save") == std::uint64_t{1});
    OVERLAPPED ov2{};
    UnlockFileEx(h, 0, 1, 0, &ov2);
    CloseHandle(h);
    CHECK(secret_store_raise_counter(kApp, "save", 2).ok());
}
#endif
