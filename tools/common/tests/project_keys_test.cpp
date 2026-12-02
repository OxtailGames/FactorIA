// The release key store (tooling/project_keys.h) and the command project.keys.
#include <doctest.h>

#include <cctype>
#include <cstdlib>
#include <filesystem>
#include <map>
#include <string>

#if !defined(_WIN32)
#include <sys/stat.h>
#endif

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// A project with an id, a separate home folder for the key store, and an environment that holds only what the test sets.
struct Store {
    testing::TempDir project;
    testing::TempDir home;
    std::map<std::string, std::string> vars;
    ExportEnvLookup env;
    explicit Store(const std::string& id = "com.test.keys") {
        testing::write_all(project.path / "factoria.json", "{\"name\":\"Keys\",\"id\":\"" + id + "\"}");
        vars["FACTORIA_HOME"] = fs::path_to_utf8(home.path);
        env = [this](const std::string& name) {
            auto it = vars.find(name);
            return it == vars.end() ? std::string() : it->second;
        };
    }
    std::string dir() const { return fs::path_to_utf8(project.path); }
};

// Sets a process environment variable for the span of a scope.
struct EnvGuard {
    std::string name;
    std::string old;
    bool had = false;
    EnvGuard(const char* n, const std::string& value) : name(n) {
        if (const char* v = std::getenv(n)) {
            had = true;
            old = v;
        }
        set(value.c_str());
    }
    ~EnvGuard() { set(had ? old.c_str() : nullptr); }
    void set(const char* value) {
#if defined(_WIN32)
        _putenv_s(name.c_str(), value ? value : "");
#else
        if (value)
            setenv(name.c_str(), value, 1);
        else
            unsetenv(name.c_str());
#endif
    }
};

const std::string kHex64 = "00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff";

}  // namespace

TEST_CASE("project_keys: the folder name of an id is safe, stable and tells different ids apart") {
    CHECK(project_key_folder_name("com.studio.game") == "com.studio.game");
    CHECK(project_key_folder_name("").empty());
    const std::string spaced = project_key_folder_name("My Game/../x");
    CHECK(spaced.find('/') == std::string::npos);
    CHECK(spaced.find(' ') == std::string::npos);
    CHECK(spaced.find("My_Game") == 0);
    CHECK(project_key_folder_name("a b") != project_key_folder_name("a_b"));  // the same text once cleaned, two folders
    CHECK(project_key_folder_name("a b") == project_key_folder_name("a b"));
    CHECK(project_key_folder_name("..").find("..") == std::string::npos);
    CHECK(project_key_folder_name(".hidden").front() == '_');
    CHECK(project_key_folder_name("CON").front() == '_');
    CHECK(project_key_folder_name("com1.x").front() == '_');
    CHECK(project_key_folder_name(std::string(300, 'a')).size() <= 64 + 9);
    CHECK(project_key_folder_name(reinterpret_cast<const char*>(u8"caf\u00e9")).find("caf") ==
          0);  // non-ASCII letters never reach the file system
}

TEST_CASE("project_keys: ids that differ only in case get different folders") {
    const std::string lower = project_key_folder_name("com.studio.game");
    const std::string mixed = project_key_folder_name("Com.Studio.Game");
    const std::string other = project_key_folder_name("com.studio.GAME");
    auto fold = [](std::string t) {
        for (char& c : t) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
        return t;
    };
    CHECK(lower == "com.studio.game");
    CHECK(mixed != lower);
    CHECK(fold(mixed) != fold(lower));  // different even where the file system ignores case
    CHECK(fold(mixed) != fold(other));
    CHECK(mixed == project_key_folder_name("Com.Studio.Game"));
}

TEST_CASE("project_keys: an id is required, and the error says how to set one") {
    Store s;
    testing::write_all(s.project.path / "factoria.json", "{\"name\":\"Keys\"}");
    auto paths = project_key_paths(s.dir(), s.env);
    REQUIRE_FALSE(paths.ok());
    CHECK(paths.error().message.find("\"id\"") != std::string::npos);
    CHECK(paths.error().hint.find("com.yourstudio") != std::string::npos);
}

TEST_CASE("project_keys: a project without an id works when both keys come from the environment (CI)") {
    Store s;
    testing::write_all(s.project.path / "factoria.json", "{\"name\":\"Keys\"}");
    s.vars.erase("FACTORIA_HOME");
    s.vars["FACTORIA_PACK_KEY"] = kHex64;
    s.vars["FACTORIA_PACK_SIGNING_SEED"] = "9D61B19DEFFD5A60BA844AF492EC2CC44449C5697B326919703BAC031CAE7F60";
    auto both = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, true}, s.env);
    REQUIRE_MESSAGE(both.ok(), (both.ok() ? "" : both.error().message));
    CHECK(both->created.empty());
    CHECK(both->hasPackKey);
    CHECK(both->hasSigningKey);
    // Only one key from the environment: the other one needs the id (and a store), and the error still says so.
    s.vars.erase("FACTORIA_PACK_SIGNING_SEED");
    auto half = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, true}, s.env);
    REQUIRE_FALSE(half.ok());
    CHECK(half.error().message.find("\"id\"") != std::string::npos);
}

TEST_CASE("project_keys: ensure creates the missing keys once, owner-only, and load reads them back") {
    Store s;
    auto before = load_project_keys(s.dir(), s.env);
    REQUIRE(before.ok());
    CHECK_FALSE(before->hasPackKey);
    CHECK_FALSE(before->hasSigningKey);
    CHECK_FALSE(stdfs::exists(fs::path_from_utf8(before->paths.folder)));  // load never creates

    auto made = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, true}, s.env);
    REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
    CHECK(made->hasPackKey);
    CHECK(made->hasSigningKey);
    CHECK(made->packKeySource == KeySource::File);
    CHECK(made->created.size() == 2);
    CHECK(made->key_id_hex().size() == 16);
    CHECK(made->public_key_hex().size() == 64);
    CHECK(made->paths.folder.find("keys") != std::string::npos);
    CHECK(made->paths.name == "com.test.keys");
    const stdfs::path packFile = fs::path_from_utf8(made->paths.packKeyFile);
    const stdfs::path seedFile = fs::path_from_utf8(made->paths.signingSeedFile);
    CHECK(stdfs::exists(packFile));
    CHECK(stdfs::exists(seedFile));
    CHECK_FALSE(stdfs::exists(fs::path_from_utf8(made->paths.folder) / "keys.lock"));  // the lock is gone
#if !defined(_WIN32)
    struct stat st{};
    REQUIRE(::stat(packFile.c_str(), &st) == 0);
    CHECK((st.st_mode & 0777) == 0600);
    REQUIRE(::stat(seedFile.c_str(), &st) == 0);
    CHECK((st.st_mode & 0777) == 0600);
    REQUIRE(::stat(fs::path_from_utf8(made->paths.folder).c_str(), &st) == 0);
    CHECK((st.st_mode & 0777) == 0700);
#endif

    // The seed file is the one `crypto.keygen` writes: 64 hex characters.
    const std::string seedText = testing::read_all(seedFile);
    CHECK(seed_from_hex(seedText).ok());

    auto again = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, true}, s.env);
    REQUIRE(again.ok());
    CHECK(again->created.empty());
    CHECK(again->packKey == made->packKey);
    CHECK(again->public_key_hex() == made->public_key_hex());

    auto loaded = load_project_keys(s.dir(), s.env);
    REQUIRE(loaded.ok());
    CHECK(loaded->hasPackKey);
    CHECK(loaded->packKey == made->packKey);
    CHECK(loaded->key_id_hex() == made->key_id_hex());
    CHECK(loaded->warnings.empty());
}

TEST_CASE("project_keys: ensure makes only what is asked for and what is missing") {
    Store s;
    auto packOnly = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, false}, s.env);
    REQUIRE(packOnly.ok());
    CHECK(packOnly->hasPackKey);
    CHECK_FALSE(packOnly->hasSigningKey);
    CHECK_FALSE(stdfs::exists(fs::path_from_utf8(packOnly->paths.signingSeedFile)));
    auto both = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, true}, s.env);
    REQUIRE(both.ok());
    CHECK(both->created.size() == 1);  // the pack key was there
    CHECK(both->packKey == packOnly->packKey);
}

TEST_CASE("project_keys: the environment wins over the files and a variable that is set is never replaced by a file") {
    Store s;
    auto files = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, true}, s.env);
    REQUIRE(files.ok());
    s.vars["FACTORIA_PACK_KEY"] = "  " + kHex64 + "\r\n";
    s.vars["FACTORIA_PACK_SIGNING_SEED"] = "9D61B19DEFFD5A60BA844AF492EC2CC44449C5697B326919703BAC031CAE7F60";
    auto fromEnv = load_project_keys(s.dir(), s.env);
    REQUIRE(fromEnv.ok());
    CHECK(fromEnv->packKeySource == KeySource::Environment);
    CHECK(fromEnv->signingKeySource == KeySource::Environment);
    CHECK(crypto::hex_encode(fromEnv->packKey) == kHex64);
    CHECK(fromEnv->public_key_hex() ==
          "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a");  // RFC 8032 test 1
    CHECK(fromEnv->packKey != files->packKey);

    // Only one variable: the other key comes from the file.
    s.vars.erase("FACTORIA_PACK_SIGNING_SEED");
    auto mixed = load_project_keys(s.dir(), s.env);
    REQUIRE(mixed.ok());
    CHECK(mixed->packKeySource == KeySource::Environment);
    CHECK(mixed->signingKeySource == KeySource::File);
    CHECK(mixed->key_id_hex() == files->key_id_hex());

    // A CI with variables and no key store at all: nothing is created, no home folder is needed.
    Store ci;
    ci.vars.erase("FACTORIA_HOME");
    ci.vars["FACTORIA_PACK_KEY"] = kHex64;
    ci.vars["FACTORIA_PACK_SIGNING_SEED"] = "9D61B19DEFFD5A60BA844AF492EC2CC44449C5697B326919703BAC031CAE7F60";
    auto ciKeys = ensure_project_keys(ci.dir(), ProjectKeyNeeds{true, true}, ci.env);
    REQUIRE_MESSAGE(ciKeys.ok(), (ciKeys.ok() ? "" : ciKeys.error().message));
    CHECK(ciKeys->created.empty());
    // ... and without them and without a home folder, a create says what to set.
    ci.vars.erase("FACTORIA_PACK_KEY");
    auto noHome = ensure_project_keys(ci.dir(), ProjectKeyNeeds{true, true}, ci.env);
    REQUIRE_FALSE(noHome.ok());
    CHECK(noHome.error().message.find("home folder") != std::string::npos);
    CHECK(noHome.error().hint.find("FACTORIA_PACK_KEY") != std::string::npos);
}

TEST_CASE("project_keys: a bad variable or file is an error that never repeats it") {
    Store s;
    const std::string secretish = "ZZ-this-is-a-secret-looking-value-ZZ-this-is-a-secret-looking-value-ZZ";
    for (const std::string& bad : {std::string("abcd"), secretish, kHex64.substr(0, 63) + "g", kHex64 + "00"}) {
        s.vars["FACTORIA_PACK_KEY"] = bad;
        auto r = load_project_keys(s.dir(), s.env);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("FACTORIA_PACK_KEY") != std::string::npos);
        CHECK(r.error().message.find(bad) == std::string::npos);
        CHECK(r.error().hint.find(bad) == std::string::npos);
        CHECK_FALSE(r.error().hint.empty());
    }
    auto position = parse_key_hex(kHex64.substr(0, 10) + "x" + kHex64.substr(11), "the test");
    REQUIRE_FALSE(position.ok());
    CHECK(position.error().message.find("position 10") != std::string::npos);

    s.vars.erase("FACTORIA_PACK_KEY");
    auto folder = project_key_paths(s.dir(), s.env);
    REQUIRE(folder.ok());
    stdfs::create_directories(fs::path_from_utf8(folder->folder));
    testing::write_all(fs::path_from_utf8(folder->packKeyFile), secretish);
    auto fileBad = load_project_keys(s.dir(), s.env);
    REQUIRE_FALSE(fileBad.ok());
    CHECK(fileBad.error().message.find("pack.key") != std::string::npos);
    CHECK(fileBad.error().message.find(secretish) == std::string::npos);
}

TEST_CASE("project_keys: a key store inside the project is refused") {
    Store s;
    s.vars["FACTORIA_HOME"] = fs::path_to_utf8(s.project.path / "home");
    auto paths = project_key_paths(s.dir(), s.env);
    REQUIRE(paths.ok());
    CHECK(paths->insideProject);
    auto load = load_project_keys(s.dir(), s.env);
    REQUIRE_FALSE(load.ok());
    CHECK(load.error().message.find("inside the project") != std::string::npos);
    auto ensure = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, true}, s.env);
    REQUIRE_FALSE(ensure.ok());
    CHECK_FALSE(stdfs::exists(s.project.path / "home"));  // nothing was made there
    // Both keys from the environment: the key store is not needed, so its place does not matter.
    s.vars["FACTORIA_PACK_KEY"] = kHex64;
    s.vars["FACTORIA_PACK_SIGNING_SEED"] = kHex64;
    CHECK(load_project_keys(s.dir(), s.env).ok());

    CHECK(path_is_inside(fs::path_to_utf8(s.project.path / "a" / "b"), s.dir()));
    CHECK(path_is_inside(s.dir(), s.dir()));
    CHECK_FALSE(path_is_inside(fs::path_to_utf8(s.home.path), s.dir()));
    CHECK_FALSE(path_is_inside(fs::path_to_utf8(s.project.path.parent_path()), s.dir()));
    // Fails closed: what cannot be resolved counts as inside, so a secret is never written there.
    CHECK(path_is_inside("", s.dir()));
    CHECK(path_is_inside(fs::path_to_utf8(s.home.path), ""));
#if !defined(_WIN32)
    // A loop of symbolic links cannot be resolved (weakly_canonical fails): refused, not "outside".
    std::error_code ec;
    stdfs::create_symlink("loopB", s.home.path / "loopA", ec);
    stdfs::create_symlink("loopA", s.home.path / "loopB", ec);
    if (!ec) CHECK(path_is_inside(fs::path_to_utf8(s.home.path / "loopA" / "keys.env"), s.dir()));
#endif
}

TEST_CASE("project_keys: a home folder with non-ASCII letters works") {
    Store s;
    const stdfs::path home = s.home.path / stdfs::path(u8"Zoë Müller 日本");
    stdfs::create_directories(home);
    s.vars["FACTORIA_HOME"] = fs::path_to_utf8(home);
    auto made = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, true}, s.env);
    REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
    CHECK(stdfs::exists(home / "keys" / "projects" / "com.test.keys" / "pack.key"));
    auto loaded = load_project_keys(s.dir(), s.env);
    REQUIRE(loaded.ok());
    CHECK(loaded->packKey == made->packKey);
    CHECK(loaded->paths.folder == made->paths.folder);
}

TEST_CASE("project_keys: the home folder comes from FACTORIA_HOME, then USERPROFILE or HOME") {
    Store s;
    s.vars.erase("FACTORIA_HOME");
    CHECK(project_key_paths(s.dir(), s.env)->folder.empty());
#ifdef _WIN32
    s.vars["USERPROFILE"] = fs::path_to_utf8(s.home.path);
#else
    s.vars["HOME"] = fs::path_to_utf8(s.home.path);
#endif
    auto paths = project_key_paths(s.dir(), s.env);
    REQUIRE(paths.ok());
    CHECK(stdfs::path(fs::path_from_utf8(paths->folder)) ==
          s.home.path / ".factoria" / "keys" / "projects" / "com.test.keys");
    s.vars["FACTORIA_HOME"] = "relative/path";
    auto relative = ensure_project_keys(s.dir(), ProjectKeyNeeds{true, false}, s.env);
    REQUIRE_FALSE(relative.ok());
    CHECK(relative.error().message.find("relative") != std::string::npos);
}

TEST_CASE("project.keys: status shows where the keys are and never a secret; create and exportEnv") {
    Store s;
    EnvGuard home("FACTORIA_HOME", fs::path_to_utf8(s.home.path));
    EnvGuard userProfile("USERPROFILE", fs::path_to_utf8(s.home.path));
    EnvGuard posixHome("HOME", fs::path_to_utf8(s.home.path));
    EnvGuard noPack("FACTORIA_PACK_KEY", "");
    EnvGuard noSeed("FACTORIA_PACK_SIGNING_SEED", "");
    CommandRegistry registry;
    register_tooling_commands(registry, s.dir());

    // `status` only reads: the command is declared with the read capability; create and exportEnv ask for writeProject.
    const CommandInfo* declared = registry.info("project.keys");
    REQUIRE(declared != nullptr);
    CHECK(declared->capabilities.has(Capability::Read));
    CHECK_FALSE(declared->capabilities.has(Capability::WriteProject));

    CommandResult status = registry.call("project.keys", Json::object());
    REQUIRE_MESSAGE(status.ok, status.error.dump());
    CHECK(status.result["packKey"]["exists"] == false);
    CHECK(status.result["packKey"]["source"] == "missing");
    CHECK(status.result["signingKey"]["environmentVariable"] == "FACTORIA_PACK_SIGNING_SEED");

    CommandResult create = registry.call("project.keys", Json::object({{"action", "create"}}));
    REQUIRE_MESSAGE(create.ok, create.error.dump());
    CHECK(create.result["created"].size() == 2);
    CHECK(create.result["note"].get<std::string>().find("Back up") != std::string::npos);
    CHECK(create.result["signingKey"]["keyId"].get<std::string>().size() == 16);
    CHECK(create.result["signingKey"]["publicKey"].get<std::string>().size() == 64);

    auto keys = load_project_keys(s.dir(), system_export_env());
    REQUIRE(keys.ok());
    const std::string packHex = crypto::hex_encode(keys->packKey);
    const std::string seedHex = crypto::hex_encode(keys->signing.seed);
    CommandResult again = registry.call("project.keys", Json::object({{"action", "status"}}));
    REQUIRE(again.ok);
    CHECK(again.result["packKey"]["source"] == "file");
    CHECK(again.result["signingKey"]["keyId"] == keys->key_id_hex());
    for (const auto* r : {&status.result, &create.result, &again.result}) {
        const std::string dump = r->dump();
        CHECK(dump.find(packHex) == std::string::npos);
        CHECK(dump.find(seedHex) == std::string::npos);
    }

    // exportEnv: a file outside the project, owner-only, never overwritten, never inside the project.
    testing::TempDir out;
    const std::string target = fs::path_to_utf8(out.path / "ci.env");
    CommandResult exported = registry.call("project.keys", Json::object({{"action", "exportEnv"}, {"file", target}}));
    REQUIRE_MESSAGE(exported.ok, exported.error.dump());
    CHECK(exported.result.dump().find(packHex) == std::string::npos);
    const std::string text = testing::read_all(out.path / "ci.env");
    CHECK(text == "FACTORIA_PACK_KEY=" + packHex + "\nFACTORIA_PACK_SIGNING_SEED=" + seedHex + "\n");
#if !defined(_WIN32)
    struct stat st{};
    REQUIRE(::stat((out.path / "ci.env").c_str(), &st) == 0);
    CHECK((st.st_mode & 0777) == 0600);
#endif
    CommandResult twice = registry.call("project.keys", Json::object({{"action", "exportEnv"}, {"file", target}}));
    CHECK_FALSE(twice.ok);
    CHECK(twice.error["code"] == "already_exists");
    CommandResult inside = registry.call(
        "project.keys", Json::object({{"action", "exportEnv"}, {"file", fs::path_to_utf8(s.project.path / "ci.env")}}));
    CHECK_FALSE(inside.ok);
    CHECK_FALSE(stdfs::exists(s.project.path / "ci.env"));
    CommandResult noFile = registry.call("project.keys", Json::object({{"action", "exportEnv"}}));
    CHECK_FALSE(noFile.ok);
    CommandResult stray = registry.call("project.keys", Json::object({{"action", "status"}, {"file", target}}));
    CHECK_FALSE(stray.ok);

    // An MCP client may look and create, but not write the secrets anywhere.
    CommandCallerScope mcp(CommandCaller::Mcp);
    CommandResult denied = registry.call(
        "project.keys", Json::object({{"action", "exportEnv"}, {"file", fs::path_to_utf8(out.path / "mcp.env")}}));
    CHECK_FALSE(denied.ok);
    CHECK(denied.error["code"] == "capability_denied");
    CHECK_FALSE(stdfs::exists(out.path / "mcp.env"));
    CHECK(registry.call("project.keys", Json::object()).ok);
}
