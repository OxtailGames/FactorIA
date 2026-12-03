// fa/platform/secret_store.h: the file and memory backends in full (what every platform falls back to and what tests use), the
// rules every backend shares (names, the backend record, counters that only go up, erase), and, only when asked for with
// FA_TEST_REAL_SECRET_STORE=1, the real system store of this machine (it may show a keychain prompt: never in CI).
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

#if !defined(_WIN32)
#include <fcntl.h>
#include <sys/file.h>
#include <unistd.h>
#endif

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kApp = "com.example.secret-test";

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
        secret_store_use_system();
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

void write_file(const stdfs::path& p, const std::string& bytes) {
    std::ofstream out(fs::os_path(p), std::ios::binary | std::ios::trunc);
    out << bytes;
}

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

    // The key file holds 32 random bytes, the record says "file", and the result is the HMAC of `info` under that key.
    const std::string key = read_file(store.folder() / "save.key");
    REQUIRE(key.size() == 32);
    CHECK(read_file(store.folder() / "backend") == "file\n");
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

TEST_CASE("secret store: a counter starts at 0, only goes up, and a lower value is refused") {
    DirStore store;
    auto start = secret_store_counter(kApp, "save");
    REQUIRE(start.ok());
    CHECK(*start == 0);
    CHECK(!stdfs::exists(store.folder() / "save.counter"));  // a read creates nothing

    auto raised = secret_store_raise_counter(kApp, "save", 5);
    REQUIRE_MESSAGE(raised.ok(), raised.error().to_string());
    CHECK(*raised == 5);
    CHECK(secret_store_counter(kApp, "save").value() == 5);
    CHECK(read_file(store.folder() / "save.counter") == "5\n");

    auto same = secret_store_raise_counter(kApp, "save", 5);
    REQUIRE(same.ok());
    CHECK(*same == 5);

    auto lower = secret_store_raise_counter(kApp, "save", 3);
    REQUIRE(!lower.ok());
    CHECK(secret_store_last_failure() == SecretStoreFailure::Refused);
    CHECK(lower.error().message.find("is at 5; 3 is lower") != std::string::npos);
    CHECK(secret_store_counter(kApp, "save").value() == 5);
    CHECK(secret_store_last_failure() == SecretStoreFailure::None);

    const std::uint64_t top = std::numeric_limits<std::uint64_t>::max();
    REQUIRE(secret_store_raise_counter(kApp, "save", top).ok());
    CHECK(secret_store_counter(kApp, "save").value() == top);

    // Counters and keys have separate names: the key "save" is untouched by all this, and another counter is independent.
    CHECK(!stdfs::exists(store.folder() / "save.key"));
    CHECK(secret_store_counter(kApp, "other").value() == 0);
}

TEST_CASE("secret store: writes are atomic and leave no temporary files") {
    DirStore store;
    REQUIRE(secret_store_derive(kApp, "save", "x").ok());
    for (std::uint64_t i = 1; i <= 20; ++i) REQUIRE(secret_store_raise_counter(kApp, "save", i).ok());
    std::vector<std::string> names;
    for (const auto& e : stdfs::directory_iterator(fs::os_path(store.folder())))
        names.push_back(fs::path_to_utf8(e.path().filename()));
    std::sort(names.begin(), names.end());
    CHECK(names == std::vector<std::string>{"backend", "lock", "save.counter", "save.key"});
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
    CHECK(secret_store_counter(kApp, "save").value() == 1);
    auto again = secret_store_raise_counter(kApp, "save", 2);  // the reader let go: it works now
    REQUIRE_MESSAGE(again.ok(), again.error().to_string());
    CHECK(secret_store_counter(kApp, "save").value() == 2);
}

TEST_CASE("secret store: an app data folder with accents") {
    DirStore store(stdfs::path(u8"Partidas guardadas ñandú café"));
    auto a = secret_store_derive(kApp, "save", "x");
    REQUIRE_MESSAGE(a.ok(), a.error().to_string());
    REQUIRE(secret_store_raise_counter(kApp, "save", 7).ok());
    CHECK(stdfs::exists(fs::os_path(store.folder() / "save.key")));
    CHECK(stdfs::exists(fs::os_path(store.folder() / "save.counter")));
    CHECK(secret_store_derive(kApp, "save", "x").value() == *a);
    CHECK(secret_store_counter(kApp, "save").value() == 7);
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
    CHECK(secret_store_counter(kApp, "save").value() == 42);

    // Erase starts over: a new key (so new derived bytes) and the counter back at 0.
    REQUIRE(secret_store_erase(kApp, "save").ok());
    CHECK(!stdfs::exists(store.folder() / "save.key"));
    CHECK(secret_store_counter(kApp, "save").value() == 0);
    CHECK(secret_store_derive(kApp, "save", "x").ok());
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
    CHECK(secret_store_counter(kApp, "save").value() == 0);
    CHECK(secret_store_derive(kApp, "save", "x").value() != a);
    secret_store_use_memory();  // a new, empty store
    CHECK(secret_store_counter(kApp, "other").value() == 0);
    secret_store_use_system();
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
    CHECK(secret_store_counter(kApp, "save").value() == 50 * 4 + 3);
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
    CHECK(secret_store_counter(kApp, "save").value() == 1);  // a read needs no lock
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
    // FA_SECRET_STORE_DIR (set by ctest) would send everything to a folder: this case wants the real store.
#if defined(_WIN32)
    _wputenv_s(L"FA_SECRET_STORE_DIR", L"");
#else
    ::unsetenv("FA_SECRET_STORE_DIR");
#endif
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
    CHECK(secret_store_counter(app, name).value() == 3);
    CHECK(!secret_store_raise_counter(app, name, 2).ok());
    REQUIRE(secret_store_erase(app, name).ok());
    CHECK(secret_store_counter(app, name).value() == 0);
    std::error_code ec;
    if (!info.folder.empty()) fs::remove_tree(info.folder.parent_path(), ec);
    secret_store_use_system();
}
