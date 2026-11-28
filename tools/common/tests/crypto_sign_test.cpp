// crypto.keygen, crypto.sign_file and crypto.verify_file, and the signing functions under them (tools/common/src/crypto_sign.cpp).
// The arithmetic itself is tested against RFC 8032 in engine/core/tests/test_ed25519.cpp.
#include <doctest.h>

#include <cstdlib>
#include <filesystem>
#include <string>

#if !defined(_WIN32)
#include <sys/stat.h>
#endif

#include "fa/core/command.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct Project {
    testing::TempDir tmp;
    CommandRegistry registry;
    Project() { register_tooling_commands(registry, tmp.str()); }
    void write(const std::string& rel, const std::string& data) { testing::write_all(tmp.path / rel, data); }
    std::string read(const std::string& rel) { return testing::read_all(tmp.path / rel); }
    CommandResult keygen(const std::string& out) {
        return registry.call("crypto.keygen", Json::object({{"out", out}}));
    }
};

std::string code_of(const CommandResult& r) {
    return r.error.contains("code") ? r.error["code"].get<std::string>() : std::string();
}

void set_env(const char* name, const char* value) {
#if defined(_WIN32)
    _putenv_s(name, value);
#else
    setenv(name, value, 1);
#endif
}

crypto::Ed25519Seed seed_of(const std::string& hex) {
    auto s = seed_from_hex(hex);
    REQUIRE(s.ok());
    return *s;
}

}  // namespace

TEST_CASE("crypto_sign: the key pair and the signature agree with RFC 8032 and with the verifier") {
    // RFC 8032, 7.1, TEST 1.
    const auto seed = seed_of("9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60");
    const Ed25519KeyPair pair = ed25519_keypair_from_seed(seed);
    CHECK(crypto::hex_encode(pair.publicKey) == "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a");
    const crypto::Ed25519Signature sig = ed25519_sign(pair, {});
    CHECK(crypto::hex_encode(sig) == "e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e065224901555fb8821590a33bacc"
                                     "61e39701cf9b46bd25bf5f0595bbe24655"
                                     "141438e7a100b");
    CHECK(crypto::ed25519_verify(pair.publicKey, {}, sig));

    auto fresh = ed25519_generate();
    REQUIRE(fresh.ok());
    auto other = ed25519_generate();
    REQUIRE(other.ok());
    CHECK(fresh->publicKey != other->publicKey);  // two draws of 256 random bits
    const std::string text = "a message";
    const crypto::Ed25519Signature s2 = ed25519_sign(*fresh, crypto::as_bytes(text));
    CHECK(crypto::ed25519_verify(fresh->publicKey, crypto::as_bytes(text), s2));
    CHECK_FALSE(crypto::ed25519_verify(other->publicKey, crypto::as_bytes(text), s2));
}

TEST_CASE("crypto_sign: a moved key pair leaves no seed behind") {
    Ed25519KeyPair a =
        ed25519_keypair_from_seed(seed_of("9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60"));
    Ed25519KeyPair b = std::move(a);
    CHECK(crypto::hex_encode(b.publicKey) == "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a");
    for (std::uint8_t byte : a.seed) CHECK(byte == 0);  // NOLINT(bugprone-use-after-move): the point of the test
}

TEST_CASE("crypto_sign: seed_from_hex accepts 64 hex characters and teaches about anything else") {
    const std::string hex = "9D61B19DEFFD5A60BA844AF492EC2CC44449C5697B326919703BAC031CAE7F60";
    CHECK(seed_from_hex("  " + hex + "\r\n").ok());
    auto shortKey = seed_from_hex("abcd");
    REQUIRE_FALSE(shortKey.ok());
    CHECK(shortKey.error().message.find("64") != std::string::npos);
    std::string bad = hex;
    bad[10] = 'g';
    auto notHex = seed_from_hex(bad);
    REQUIRE_FALSE(notHex.ok());
    CHECK(notHex.error().message.find("position 10") != std::string::npos);
    CHECK(notHex.error().message.find(bad) == std::string::npos);  // a secret is never repeated in an error
}

TEST_CASE("crypto.keygen: writes an owner-only key file, returns only the public half and never overwrites") {
    Project p;
    CommandResult r = p.keygen("keys/release.key");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const std::string pub = r.result["publicKey"].get<std::string>();
    CHECK(pub.size() == 64);
    CHECK(r.result["keyId"].get<std::string>().size() == 16);
    CHECK(r.result["algorithm"] == "ed25519");
    CHECK(r.result.contains("warnings"));  // the key is inside the project

    const std::string file = p.read("keys/release.key");
    REQUIRE(file.size() == 65);                                            // 64 hex characters and a newline
    CHECK(r.result.dump().find(file.substr(0, 64)) == std::string::npos);  // the private key is not in the answer
    auto seed = seed_from_hex(file);
    REQUIRE(seed.ok());
    CHECK(crypto::hex_encode(ed25519_keypair_from_seed(*seed).publicKey) == pub);

#if !defined(_WIN32)
    struct stat st{};
    REQUIRE(stat((p.tmp.path / "keys/release.key").c_str(), &st) == 0);
    CHECK((st.st_mode & 0777) == 0600);
#endif

    CommandResult again = p.keygen("keys/release.key");
    CHECK_FALSE(again.ok);
    CHECK(code_of(again) == "already_exists");
    CHECK(p.read("keys/release.key") == file);  // untouched

    CommandResult second = p.keygen("keys/other.key");
    REQUIRE(second.ok);
    CHECK(second.result["publicKey"] != r.result["publicKey"]);
}

TEST_CASE("crypto.sign_file and crypto.verify_file: a round trip, and every way a check can fail") {
    Project p;
    const std::string content = std::string("release 1.2.3\n") + std::string(5000, 'x');
    p.write("dist/SHA256SUMS", content);
    CommandResult gen = p.keygen("secret/release.key");
    REQUIRE(gen.ok);
    const std::string pub = gen.result["publicKey"].get<std::string>();

    CommandResult signed1 =
        p.registry.call("crypto.sign_file", Json::object({{"file", "dist/SHA256SUMS"}, {"key", "secret/release.key"}}));
    REQUIRE_MESSAGE(signed1.ok, signed1.error.dump());
    CHECK(signed1.result["out"] == "dist/SHA256SUMS.sig");
    CHECK(signed1.result["keyId"] == gen.result["keyId"]);
    CHECK(signed1.result["publicKey"] == pub);
    CHECK(signed1.result["size"] == double(content.size()));
    const std::string sigFile = p.read("dist/SHA256SUMS.sig");
    CHECK(sigFile.size() == crypto::kSignatureFileSize);
    CHECK(crypto::is_signature_file(crypto::as_bytes(sigFile)));

    // Signing is deterministic: the same file and key give the same 78 bytes.
    REQUIRE(p.registry
                .call("crypto.sign_file",
                      Json::object({{"file", "dist/SHA256SUMS"}, {"key", "secret/release.key"}, {"out", "again.sig"}}))
                .ok);
    CHECK(p.read("again.sig") == sigFile);

    const Json verifyArgs = Json::object({{"file", "dist/SHA256SUMS"}, {"publicKey", pub}});
    CommandResult ok = p.registry.call("crypto.verify_file", verifyArgs);
    REQUIRE_MESSAGE(ok.ok, ok.error.dump());
    CHECK(ok.result["ok"] == true);
    CHECK(ok.result["keyId"] == gen.result["keyId"]);
    CHECK(p.registry
              .call("crypto.verify_file",
                    Json::object({{"file", "dist/SHA256SUMS"}, {"sig", "again.sig"}, {"publicKey", pub}}))
              .ok);
    CHECK(p.registry
              .call("crypto.verify_file", Json::object({{"file", "dist/SHA256SUMS"}, {"publicKey", " " + pub + "\n"}}))
              .ok);

    SUBCASE("the file was changed") {
        p.write("dist/SHA256SUMS", content + "!");
        CommandResult r = p.registry.call("crypto.verify_file", verifyArgs);
        CHECK_FALSE(r.ok);
        CHECK(code_of(r) == "signature_invalid");
        CHECK(r.error["message"].get<std::string>().find("does not match") != std::string::npos);
        CHECK(r.error["data"]["keyId"] == gen.result["keyId"]);
    }
    SUBCASE("the signature file was changed: one flipped bit anywhere") {
        for (std::size_t i = 0; i < sigFile.size(); ++i) {
            std::string bad = sigFile;
            bad[i] = char(bad[i] ^ 1);
            p.write("dist/SHA256SUMS.sig", bad);
            CHECK_FALSE(p.registry.call("crypto.verify_file", verifyArgs).ok);
        }
    }
    SUBCASE("another key signed it") {
        CommandResult other = p.keygen("secret/other.key");
        REQUIRE(other.ok);
        CommandResult r =
            p.registry.call("crypto.verify_file",
                            Json::object({{"file", "dist/SHA256SUMS"}, {"publicKey", other.result["publicKey"]}}));
        CHECK_FALSE(r.ok);
        CHECK(code_of(r) == "signature_invalid");
        CHECK(r.error["data"]["keyId"] == gen.result["keyId"]);
        CHECK(r.error["data"]["expectedKeyId"] == other.result["keyId"]);
        CHECK(r.error["message"].get<std::string>().find(gen.result["keyId"].get<std::string>()) != std::string::npos);
    }
    SUBCASE("the .sig is not a signature file") {
        p.write("dist/SHA256SUMS.sig", "not a signature");
        CommandResult r = p.registry.call("crypto.verify_file", verifyArgs);
        CHECK_FALSE(r.ok);
        CHECK(code_of(r) == "signature_invalid");
        p.write("dist/SHA256SUMS.sig", sigFile + "x");  // bytes after the end
        CHECK_FALSE(p.registry.call("crypto.verify_file", verifyArgs).ok);
        p.write("dist/SHA256SUMS.sig", sigFile.substr(0, 40));  // truncated
        CHECK_FALSE(p.registry.call("crypto.verify_file", verifyArgs).ok);
    }
    SUBCASE("the signature file is missing") {
        stdfs::remove(p.tmp.path / "dist/SHA256SUMS.sig");
        CommandResult r = p.registry.call("crypto.verify_file", verifyArgs);
        CHECK_FALSE(r.ok);
        CHECK(code_of(r) == "not_found");
    }
    SUBCASE("the public key is not a key") {
        CommandResult r =
            p.registry.call("crypto.verify_file", Json::object({{"file", "dist/SHA256SUMS"}, {"publicKey", "zz"}}));
        CHECK_FALSE(r.ok);
        CHECK(code_of(r) == "invalid_argument");
        CHECK(r.error["message"].get<std::string>().find("/publicKey") != std::string::npos);
    }
}

TEST_CASE("crypto.sign_file: the key from an environment variable, and what it refuses") {
    Project p;
    p.write("data.bin", "payload");
    CommandResult gen = p.keygen("k.key");
    REQUIRE(gen.ok);
    std::string hex = p.read("k.key");
    while (!hex.empty() && hex.back() == '\n') hex.pop_back();
    set_env("FA_TEST_SIGNING_KEY", hex.c_str());

    CommandResult viaEnv =
        p.registry.call("crypto.sign_file", Json::object({{"file", "data.bin"}, {"keyEnv", "FA_TEST_SIGNING_KEY"}}));
    REQUIRE_MESSAGE(viaEnv.ok, viaEnv.error.dump());
    CHECK(viaEnv.result["publicKey"] == gen.result["publicKey"]);
    CHECK(viaEnv.result.dump().find(hex) == std::string::npos);  // the key is not echoed
    CHECK(p.registry
              .call("crypto.verify_file", Json::object({{"file", "data.bin"}, {"publicKey", gen.result["publicKey"]}}))
              .ok);

    auto refused = [&](const Json& args, const char* code, const char* needle) {
        CommandResult r = p.registry.call("crypto.sign_file", args);
        CHECK_FALSE(r.ok);
        CHECK_MESSAGE(code_of(r) == code, r.error.dump());
        CHECK_MESSAGE(r.error["message"].get<std::string>().find(needle) != std::string::npos, r.error.dump());
    };
    refused(Json::object({{"file", "data.bin"}}), "invalid_argument", "No private key");
    refused(Json::object({{"file", "data.bin"}, {"key", "k.key"}, {"keyEnv", "FA_TEST_SIGNING_KEY"}}),
            "invalid_argument", "Both");
    refused(Json::object({{"file", "data.bin"}, {"keyEnv", "FA_TEST_NOT_SET_ANYWHERE"}}), "not_found", "not set");
    refused(Json::object({{"file", "data.bin"}, {"keyEnv", "not a name"}}), "invalid_argument", "not the name");
    refused(Json::object({{"file", "missing.bin"}, {"key", "k.key"}}), "not_found", "missing.bin");
    refused(Json::object({{"file", "data.bin"}, {"key", "missing.key"}}), "not_found", "missing.key");
    refused(Json::object({{"file", "../outside.bin"}, {"key", "k.key"}}), "invalid_argument", "");
    p.write("junk.key", "this is not a key\n");
    refused(Json::object({{"file", "data.bin"}, {"key", "junk.key"}}), "invalid_argument", "not valid");
    p.write("short.key", std::string(40, 'a'));
    refused(Json::object({{"file", "data.bin"}, {"key", "short.key"}}), "invalid_argument", "64");
    p.write("big.key", std::string(5000, 'a'));
    refused(Json::object({{"file", "data.bin"}, {"key", "big.key"}}), "too_large", "key file");
    set_env("FA_TEST_SIGNING_KEY", "not hex");
    refused(Json::object({{"file", "data.bin"}, {"keyEnv", "FA_TEST_SIGNING_KEY"}}), "invalid_argument", "not valid");
    set_env("FA_TEST_SIGNING_KEY", "");
}

TEST_CASE("crypto commands: an AI client cannot reach outside the project or read the machine's environment") {
    Project p;
    p.write("data.bin", "payload");
    REQUIRE(p.keygen("k.key").ok);
    CommandCallerScope mcp(CommandCaller::Mcp);
    const std::string outside = fs::path_to_utf8(stdfs::temp_directory_path() / "fa_crypto_outside.key");

    CHECK(code_of(p.keygen(outside)) != "");  // the write rule of every command: absolute paths are for the user
    CHECK_FALSE(p.keygen(outside).ok);
    CommandResult env = p.registry.call("crypto.sign_file", Json::object({{"file", "data.bin"}, {"keyEnv", "PATH"}}));
    CHECK_FALSE(env.ok);
    CHECK(code_of(env) == "capability_denied");
    CommandResult abs = p.registry.call(
        "crypto.sign_file", Json::object({{"file", fs::path_to_utf8(p.tmp.path / "data.bin")}, {"key", "k.key"}}));
    CHECK_FALSE(abs.ok);
    CHECK(code_of(abs) == "capability_denied");
    // Inside the project it works the same as for the user.
    CHECK(p.registry.call("crypto.sign_file", Json::object({{"file", "data.bin"}, {"key", "k.key"}})).ok);
}

TEST_CASE("crypto commands: absolute paths with accents work when no project is given") {
    Project p;  // only for its temporary folder
    CommandRegistry bare;
    register_crypto_commands(bare, "");
    const stdfs::path file = p.tmp.path / stdfs::path(u8"firma áñ.bin");
    testing::write_all(file, "bytes");
    const std::string key = fs::path_to_utf8(p.tmp.path / stdfs::path(u8"clave.key"));
    CommandResult gen = bare.call("crypto.keygen", Json::object({{"out", key}}));
    REQUIRE_MESSAGE(gen.ok, gen.error.dump());
    CHECK_FALSE(gen.result.contains("warnings"));  // an absolute path: outside the folder
    CommandResult sign = bare.call("crypto.sign_file", Json::object({{"file", fs::path_to_utf8(file)}, {"key", key}}));
    REQUIRE_MESSAGE(sign.ok, sign.error.dump());
    CHECK(stdfs::exists(p.tmp.path / stdfs::path(u8"firma áñ.bin.sig")));
    CHECK(bare.call("crypto.verify_file",
                    Json::object({{"file", fs::path_to_utf8(file)}, {"publicKey", gen.result["publicKey"]}}))
              .ok);
}

TEST_CASE("crypto commands: in the scratch project of the command line a relative path is in the current folder") {
    testing::TempDir scratch, cwd;
    struct Cwd {
        stdfs::path saved = stdfs::current_path();
        ~Cwd() {
            std::error_code ec;
            stdfs::current_path(saved, ec);
        }
    } restore;
    stdfs::current_path(cwd.path);
    CommandRegistry reg;
    register_tooling_commands(reg, scratch.str(), true);  // what Session::open registers when there is no project
    testing::write_all(cwd.path / "data.bin", "bytes");
    CommandResult gen = reg.call("crypto.keygen", Json::object({{"out", "release.key"}}));
    REQUIRE_MESSAGE(gen.ok, gen.error.dump());
    CHECK(stdfs::exists(cwd.path / "release.key"));
    CHECK_FALSE(stdfs::exists(scratch.path / "release.key"));
    CHECK(reg.call("crypto.sign_file", Json::object({{"file", "data.bin"}, {"key", "release.key"}})).ok);
    CHECK(stdfs::exists(cwd.path / "data.bin.sig"));
    CHECK(reg.call("crypto.verify_file", Json::object({{"file", "data.bin"}, {"publicKey", gen.result["publicKey"]}}))
              .ok);
}

TEST_CASE(
    "crypto commands: with no project a relative path is in the folder current at the call, not at registration") {
    testing::TempDir first, second;
    struct Cwd {
        stdfs::path saved = stdfs::current_path();
        ~Cwd() {
            std::error_code ec;
            stdfs::current_path(saved, ec);
        }
    } restore;
    stdfs::current_path(first.path);
    CommandRegistry reg;
    register_crypto_commands(reg, "");  // registered while `first` is the current folder
    stdfs::current_path(second.path);   // the process moves on before the call
    testing::write_all(second.path / "data.bin", "bytes");
    CommandResult gen = reg.call("crypto.keygen", Json::object({{"out", "a.key"}}));
    REQUIRE_MESSAGE(gen.ok, gen.error.dump());
    CHECK(stdfs::exists(second.path / "a.key"));
    CHECK_FALSE(stdfs::exists(first.path / "a.key"));
    CHECK(reg.call("crypto.sign_file", Json::object({{"file", "data.bin"}, {"key", "a.key"}})).ok);
    CHECK(stdfs::exists(second.path / "data.bin.sig"));
    CHECK(reg.call("crypto.verify_file", Json::object({{"file", "data.bin"}, {"publicKey", gen.result["publicKey"]}}))
              .ok);
}

TEST_CASE("crypto commands: keygen never overwrites, and sign_file never writes over its file or its key") {
    Project p;
    p.write("data.bin", "bytes");
    REQUIRE(p.keygen("k.key").ok);
    const std::string before = p.read("k.key");
    CHECK(code_of(p.keygen("k.key")) == "already_exists");
    CHECK(p.read("k.key") == before);
    CommandResult a = p.registry.call("crypto.sign_file",
                                      Json::object({{"file", "data.bin"}, {"key", "k.key"}, {"out", "data.bin"}}));
    CHECK_FALSE(a.ok);
    CHECK(p.read("data.bin") == "bytes");
    CommandResult b =
        p.registry.call("crypto.sign_file", Json::object({{"file", "data.bin"}, {"key", "k.key"}, {"out", "./k.key"}}));
    CHECK_FALSE(b.ok);
    CHECK(p.read("k.key") == before);
}

TEST_CASE("crypto commands: declared capabilities") {
    Project p;
    const CommandInfo* keygen = p.registry.info("crypto.keygen");
    const CommandInfo* sign = p.registry.info("crypto.sign_file");
    const CommandInfo* verify = p.registry.info("crypto.verify_file");
    REQUIRE(keygen);
    REQUIRE(sign);
    REQUIRE(verify);
    CHECK(keygen->capabilitiesDeclared);
    CHECK(keygen->capabilities.has(Capability::WriteProject));
    CHECK(sign->capabilities.has(Capability::WriteProject));
    CHECK(verify->readOnly);
    CHECK_FALSE(verify->capabilities.has(Capability::WriteProject));
}
