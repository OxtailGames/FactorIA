// The scan for secrets and source art (fa/tooling/secret_scan.h): each rule on a sample and not on near-misses, the masked
// output, the caps, the allow list, `project.export` (release stops, development warns) and `project.validate`. The samples
// are built from pieces so that this file does not hold a token itself.
#include <chrono>
#include <doctest.h>

#include <filesystem>
#include <set>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/secret_scan.h"
#include "fa/tooling/validate.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const std::string kAlnum36 = "aB3dE5gH7jK9mN1pQ3sT5vW7yZ9bC2eF4hJ6";  // 36 mixed characters

// Scans one file with `content` and returns the rules that fired.
std::set<std::string> rules_for(const std::string& name, const std::string& content,
                                const std::vector<SecretScanAllow>& allow = {}) {
    testing::TempDir tmp;
    testing::write_all(stdfs::path(tmp.path) / name, content);
    std::set<std::string> out;
    for (const SecretFinding& f : scan_for_secrets(tmp.path, {name}, allow).findings) out.insert(f.rule);
    return out;
}

bool fires(const std::string& rule, const std::string& content, const std::string& name = "data/x.txt") {
    return rules_for(name, content).count(rule) > 0;
}

std::string make_project(const testing::TempDir& tmp) {
    const std::string dir = tmp.sub("proj");
    ScaffoldOptions so;
    so.name = "Scan Test";
    so.id = "com.example.scantest";
    auto r = create_project(dir, "2d-platformer", so);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    // The fake player has no key slot: these tests are about the scan, not about export.protect.
    const stdfs::path file = stdfs::path(dir) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["protect"] = Json::object({{"sign", false}});
    testing::write_all(file, j->dump(2));
    return dir;
}

ExportOptions options_for(const testing::TempDir& tmp, const std::string& proj, bool release) {
    ExportOptions o;
    o.projectDir = proj;
    o.platform = "linux";
    o.outDir = tmp.sub("out");
    testing::write_all(tmp.sub("fake_player/factoria_player"), "#!/bin/sh\nexit 0\n");
    o.playerBinary = tmp.sub("fake_player/factoria_player");
    o.release = release;
    return o;
}

}  // namespace

TEST_CASE("secret scan: every rule fires on a sample") {
    const std::string pem = std::string("-----BEGIN RSA ") + "PRIVATE KEY-----\nMIIE\n";
    CHECK(fires("pem-private-key", pem));
    CHECK(fires("openssh-private-key", std::string("-----BEGIN OPENSSH ") + "PRIVATE KEY-----\nb3Blbn\n"));
    CHECK(fires("aws-access-key-id", "id = " + std::string("AKIA") + "Q3W5E7R9T2Y4U6I8"));
    CHECK(fires("aws-secret-access-key",
                "aws_secret_access_key = " + std::string("wJalrXUtnFEMI") + "K7MDENGbPxRfiCYzQ9sT4uVwXyZ"));
    CHECK(fires("github-token", "t: " + std::string("ghp_") + kAlnum36));
    CHECK(fires("github-token", "t: " + std::string("github_pat_") + "11ABCDEFG0aBcDeFgHiJkL_mNoPqRsTuVwXyZ"));
    CHECK(fires("gitlab-token", "t: " + std::string("glpat-") + "aB3dE5gH7jK9mN1pQ3sT"));
    CHECK(fires("slack-token", "t: " + std::string("xoxb-") + "1234567890-aBcDeFgHiJ"));
    CHECK(fires("stripe-live-key", "k: " + std::string("sk_live_") + "aB3dE5gH7jK9mN1pQ3sT5vW7"));
    CHECK(fires("google-api-key", "k: " + std::string("AIza") + "SyA1b2C3d4E5f6G7h8I9j0K1l2M3n4O5p6Q"));
    CHECK(fires("ai-api-key", "k: " + std::string("sk-") + "proj-aB3dE5gH7jK9mN1pQ3sT5vW7yZ9bC2eF4"));
    CHECK(fires("secret-assignment", "const apiKey = \"" + kAlnum36 + "\";"));
    CHECK(fires("secret-assignment", "{\"clientSecret\": \"" + kAlnum36 + "\"}"));
    CHECK(fires("high-entropy-string", "blob = \"" + kAlnum36 + "pQ3sT5vW7yZ9bC2eF4hJ6\" end"));
    CHECK(fires("keystore-file", "x", "release.jks"));
    CHECK(fires("keystore-file", "x", "certs/game.pfx"));
    CHECK(fires("keystore-file", std::string("\xFE\xED\xFE\xED") + "data", "store.bin"));
    CHECK(fires("private-key-file", "x", "AuthKey_ABC.p8"));
    CHECK(fires("private-key-file", "x", "ssh/id_ed25519"));
    CHECK(fires("provisioning-profile", "x", "ios/app.mobileprovision"));
    CHECK(fires("env-file", "A=1", "prod.env"));
    CHECK(fires("source-art", "x", "art/hero.psd"));
    for (const char* ext : {"aseprite", "blend", "fbx", "kra", "xcf", "flp", "als", "rpp", "logicx", "ptx", "abc",
                            "usd", "usdz", "vrm", "pmx", "pmd", "vmd"})
        CHECK(fires("source-art", "x", std::string("src/a.") + ext));
    for (const SecretScanRule& r : secret_scan_rules()) {  // the table is complete
        CHECK_FALSE(r.what.empty());
        CHECK_FALSE(r.why.empty());
        CHECK_FALSE(r.fix.empty());
    }
}

TEST_CASE("secret scan: near-misses do not fire") {
    CHECK(rules_for("a.txt", std::string("-----BEGIN PUBLIC ") + "KEY-----\nMIIB\n").empty());
    CHECK(rules_for("a.pem", std::string("-----BEGIN CERTIFICATE") + "-----\nMIIB\n").empty());
    CHECK(rules_for("a.txt", "AKIA short").empty());
    CHECK(rules_for("a.txt", "id = AKIAQ3W5E7R9T2Y4U6I8Z9").empty());  // 22 characters: not an id
    CHECK(rules_for("a.txt", "t: ghp_short").empty());
    CHECK(rules_for("a.txt", "task-this-is-a-long-css-class-name-for-the-menu-panel").empty());
    CHECK(rules_for("a.txt", "sk-this-is-a-long-package-name-with-no-digits-in-it").empty());
    // Test keys are not secret (the literal is split so that it does not look like a key in the repository).
    CHECK(rules_for("a.txt", "k: " + std::string("sk_test_") + "aB3dE5gH7jK9mN1pQ3sT5vW7").empty());
    CHECK(rules_for("a.js", "const apiKey = \"YOUR_API_KEY_GOES_HERE_1234\";").empty());  // placeholder
    CHECK(rules_for("a.js", "const apiKey = getKey();").empty());
    CHECK(rules_for("a.js", "const token = \"short\";").empty());
    CHECK(rules_for("a.js", "const password = \"assets/audio/theme_music_01.ogg\";").empty());               // a path
    CHECK(rules_for("a.json", "{\"hash\": \"0123456789abcdef0123456789abcdef0123456789abcdef\"}").empty());  // hex hash
    CHECK(rules_for("a.json", "{\"path\": \"assets/textures/characters/hero/walk_cycle_frame_01_final_v2.png\"}")
              .empty());
    CHECK(rules_for("a.txt", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa").empty());  // low entropy
    CHECK(rules_for("a.png", std::string("\x89PNG\0\0", 6) + "ghp_" + kAlnum36).empty());       // binary: not read
    CHECK(rules_for("a.pem", std::string("-----BEGIN CERTIFICATE") + "-----\nMIIB\n").empty());
    CHECK(rules_for("art/readme.txt", "A .psd file is a source").empty());
}

TEST_CASE("secret scan: Firebase configs are meant to ship") {
    const std::string google = "{\"client\": [{\"api_key\": [{\"current_key\": \"" + std::string("AIza") +
                               "SyA1b2C3d4E5f6G7h8I9j0K1l2M3n4O5p6Q\"}]}]}";
    CHECK(rules_for("google-services.json", google).empty());
    CHECK(rules_for("ios/GoogleService-Info.plist",
                    "<key>API_KEY</key><string>" + std::string("AIza") + "SyA1b2C3d4E5f6G7h8I9j0K1l2M3n4O5p6Q</string>")
              .empty());
    // The same key in a script is a finding; a service account in the config is one too.
    CHECK(fires("google-api-key", "const k = '" + std::string("AIza") + "SyA1b2C3d4E5f6G7h8I9j0K1l2M3n4O5p6Q';"));
    CHECK(rules_for("google-services.json",
                    "{\"private_key\": \"-----BEGIN PRIVATE " + std::string("KEY-----\\nMIIE\\n\"}"))
              .count("pem-private-key") == 1);
}

TEST_CASE("secret scan: the report never holds the secret, only a masked excerpt") {
    testing::TempDir tmp;
    const std::string secret = "ghp_" + kAlnum36;
    testing::write_all(stdfs::path(tmp.path) / "s.js", "var a = 1;\nvar t = '" + secret + "';\n");
    auto r = scan_for_secrets(tmp.path, {"s.js"}, {});
    REQUIRE(r.findings.size() == 1);
    const SecretFinding& f = r.findings[0];
    CHECK(f.file == "s.js");
    CHECK(f.line == 2);
    CHECK(f.excerpt == "ghp_... (40 characters)");
    for (const std::string& text : {f.message(), f.to_json().dump(), r.to_json().dump()}) {
        CHECK(text.find(kAlnum36) == std::string::npos);
        CHECK(text.find(secret) == std::string::npos);
    }
    CHECK(f.message().find("export.exclude") != std::string::npos);
    CHECK(f.message().find("\"s.js\"") != std::string::npos);
    CHECK(f.message().find("export.secretScan.allow") != std::string::npos);
    CHECK(f.message().find("high-entropy") == std::string::npos);
}

TEST_CASE("secret scan: caps are byte counts and a big file costs nothing") {
    testing::TempDir tmp;
    const stdfs::path root = tmp.path;
    const std::string secret = "t: ghp_" + kAlnum36 + "\n";
    testing::write_all(root / "big.txt", secret + std::string(4096, 'a'));
    testing::write_all(root / "small.txt", secret);
    testing::write_all(root / "video.mp4", std::string(3 * 1024 * 1024, '\0'));
    SecretScanLimits limits;
    limits.maxTextFileBytes = 1024;
    auto r = scan_for_secrets(root, {"big.txt", "small.txt", "video.mp4"}, {}, limits);
    // A text file over the chunk size is read in chunks, not skipped: its secret is found, at its line.
    CHECK(r.filesScanned == 2);
    REQUIRE(r.findings.size() == 2);
    CHECK(r.findings[0].file == "big.txt");
    CHECK(r.findings[0].line == 1);
    CHECK(r.notFullyScanned.empty());

    SecretScanLimits total;
    total.maxTotalBytes = secret.size();  // room for one file only
    auto t = scan_for_secrets(root, {"small.txt", "small.txt"}, {}, total);
    CHECK(t.truncated);
    REQUIRE(t.notFullyScanned.size() == 1);
    CHECK(t.notFullyScanned[0] == "small.txt");
    CHECK(secret_scan_warnings(t).back().find("small.txt") != std::string::npos);

    SecretScanLimits few;
    few.maxFindings = 2;
    for (int i = 0; i < 5; ++i) testing::write_all(root / ("k" + std::to_string(i) + ".jks"), "x");
    auto f = scan_for_secrets(root, {"k0.jks", "k1.jks", "k2.jks", "k3.jks", "k4.jks"}, {}, few);
    CHECK(f.findings.size() == 2);
    CHECK(f.truncated);

    // Source art never uses the room of the secrets: a release still finds one after the cap.
    SecretScanLimits artCap;
    artCap.maxFindings = 2;
    for (const char* n : {"x1.psd", "x2.psd", "x3.psd"}) testing::write_all(root / n, "x");
    auto a = scan_for_secrets(root, {"k0.jks", "k1.jks", "x1.psd", "x2.psd", "x3.psd", "small.txt"}, {}, artCap);
    CHECK(a.secrets() >= 1);
    CHECK(a.sourceArt() == 2);
    CHECK(a.truncated);
    auto b = scan_for_secrets(root, {"x1.psd", "x2.psd", "x3.psd", "small.txt"}, {}, artCap);
    CHECK(b.secrets() == 1);
}

TEST_CASE("secret scan: a secret deep in a big text file or across a chunk boundary is found, with its line") {
    testing::TempDir tmp;
    const stdfs::path root = tmp.path;
    std::string text;
    int line = 0;
    while (text.size() < 3 * 1024 * 1024 + 100) {
        text += "var filler" + std::to_string(++line) + " = 1;\n";
    }
    const int secretLine = line + 1;
    text += "var t = '" + std::string("ghp_") + kAlnum36 + "';\n";
    testing::write_all(root / "bundle.js", text);
    auto r = scan_for_secrets(root, {"bundle.js"}, {});
    REQUIRE(r.findings.size() == 1);
    CHECK(r.findings[0].line == secretLine);
    CHECK(r.notFullyScanned.empty());

    // A line that spans the boundary of two chunks is still seen whole.
    SecretScanLimits small;
    small.maxTextFileBytes = 4096;
    std::string spanning(4090, ' ');
    spanning += "var t = '" + std::string("ghp_") + kAlnum36 + "';\n";
    testing::write_all(root / "span.js", spanning);
    auto s = scan_for_secrets(root, {"span.js"}, {}, small);
    REQUIRE(s.findings.size() == 1);
    CHECK(s.findings[0].line == 1);

    // One line longer than a chunk: a token on the cut is seen through the overlap.
    std::string longLine(4090, 'a');
    longLine += " = '" + std::string("ghp_") + kAlnum36 + "'";
    testing::write_all(root / "long.js", longLine);
    CHECK(scan_for_secrets(root, {"long.js"}, {}, small).findings.size() == 1);

    // The total cap leaves a file half read: it is named.
    SecretScanLimits total;
    total.maxTotalBytes = 1024 * 1024;
    auto c = scan_for_secrets(root, {"bundle.js"}, {}, total);
    CHECK(c.truncated);
    REQUIRE(c.notFullyScanned.size() == 1);
    CHECK(c.notFullyScanned[0] == "bundle.js");
}

namespace {
// Pseudo-random base64 text, deterministic.
std::string b64(std::size_t n, unsigned seed) {
    static const char* a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string s;
    unsigned x = seed * 2654435761u + 12345u;
    for (std::size_t i = 0; i < n; ++i) {
        x = x * 1664525u + 1013904223u;
        s += a[(x >> 24) & 63];
    }
    return s;
}
}  // namespace

TEST_CASE("secret scan: certificate bundles, lock files, wrapped base64 and data URIs are not secrets") {
    std::string cacert = "## Bundle of CA Root Certificates\n";
    for (unsigned c = 0; c < 6; ++c) {
        cacert += "\nSome CA " + std::to_string(c) + "\n=========\n-----BEGIN CERTIFICATE-----\n";
        for (unsigned l = 0; l < 20; ++l) cacert += b64(64, c * 100 + l) + "\n";
        cacert += b64(23, c) + "=\n-----END CERTIFICATE-----\n";
    }
    CHECK(rules_for("certs/cacert.pem", cacert).empty());
    CHECK(rules_for("certs/ca.crt", cacert).empty());
    std::string lock = "{\n  \"packages\": {\n";
    for (unsigned i = 0; i < 6; ++i)
        lock +=
            "    \"node_modules/p" + std::to_string(i) + "\": {\n      \"version\": \"1.0." + std::to_string(i) +
            "\",\n      \"resolved\": \"https://registry.example.org/p/-/p-1.0.tgz\",\n      \"integrity\": \"sha512-" +
            b64(86, i) + "==\"\n    },\n";
    lock += "    \"x\": {\"integrity\": \"sha1-" + b64(27, 9) + "=\", \"sha256\": \"" + b64(43, 8) + "=\"}\n  }\n}\n";
    CHECK(rules_for("package-lock.json", lock).empty());
    CHECK(rules_for("yarn.lock", "p@^1.0.0:\n  version \"1.0.0\"\n  integrity sha512-" + b64(86, 3) + "==\n").empty());

    std::string svg = "<svg xmlns=\"http://www.w3.org/2000/svg\"><image href=\"data:image/png;base64,\n";
    for (unsigned l = 0; l < 10; ++l) svg += b64(76, 50 + l) + "\n";
    svg += b64(30, 70) + "\n";
    svg += "\"/><metadata>" + b64(60, 77) + "</metadata></svg>\n";
    CHECK(rules_for("art/logo.svg", svg).empty());

    CHECK(rules_for("ui/theme.css", ".a{background:url(\"data:image/png;base64," + b64(100, 5) + "\")}\n").empty());
    CHECK(rules_for("ui/theme2.css", ".a{background:url(data:image/png;base64," + b64(100, 6) + ")}\n").empty());

    // The same token as an assignment is still a finding.
    CHECK(fires("high-entropy-string", "token_value: \"" + b64(60, 123) + "\"\n"));
}

TEST_CASE("secret scan: ambiguous extensions need their magic, key files by name, UTF-16 text, allow for source art") {
    CHECK(rules_for("ui/menu.ai", "plain text, a script of the game").empty());
    CHECK(rules_for("sound/theme.song", "x").empty());
    CHECK(rules_for("data/notes.max", "x").empty());
    CHECK(rules_for("data/slides.key", "x").empty());
    CHECK(rules_for("keys/id_rsa_notes.txt", "x").empty());
    CHECK(rules_for("keys/id_rsa.pub", "ssh-rsa AAAA").empty());
    CHECK(fires("source-art", "%PDF-1.5 illustrator", "art/logo.ai"));
    CHECK(fires("source-art", std::string("\0\0\0\0\xE0\xA5", 6) + "abc", "art/hero.ase"));
    CHECK(fires("private-key-file", "x", "ssh/id_rsa"));
    CHECK(fires("private-key-file", "x", "ssh/id_rsa.bak"));
    // UTF-16 text (Windows tools write it) is read as text.
    std::string utf16 = "\xFF\xFE";
    for (char c : std::string("-----BEGIN PRIVATE ") + "KEY-----\nMIIE\n") {
        utf16 += c;
        utf16 += '\0';
    }
    CHECK(fires("pem-private-key", utf16, "certs/server.pem"));
    // Source art can be accepted too, and the message says how.
    CHECK(rules_for("art/hero.psd", "x", {{"art/**", "source-art"}}).empty());
    testing::TempDir tmp;
    testing::write_all(stdfs::path(tmp.path) / "a.psd", "x");
    auto r = scan_for_secrets(tmp.path, {"a.psd"}, {});
    REQUIRE(r.findings.size() == 1);
    CHECK(r.findings[0].message().find("export.secretScan.allow") != std::string::npos);
}

TEST_CASE("secret scan: the allow list accepts a path, a glob or one rule of a path") {
    const std::string content = "t: ghp_" + kAlnum36;
    CHECK(rules_for("data/x.txt", content, {{"data/x.txt", ""}}).empty());
    CHECK(rules_for("data/x.txt", content, {{"data/**", "github-token"}}).empty());
    CHECK(rules_for("data/x.txt", content, {{"data", ""}}).empty());  // a folder
    CHECK(rules_for("data/x.txt", content, {{"data/x.txt", "gitlab-token"}}).count("github-token") == 1);
    CHECK(rules_for("data/x.txt", content, {{"other/**", ""}}).count("github-token") == 1);
}

TEST_CASE("secret scan: export.secretScan.allow is read from factoria.json, with errors that teach") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    auto set_allow = [&](const char* text) {
        const stdfs::path file = stdfs::path(proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        auto a = parse_json(text, "a");
        REQUIRE(a.ok());
        (*j)["export"]["secretScan"]["allow"] = *a;
        testing::write_all(file, j->dump(2));
    };
    set_allow("[\"data/**\", {\"path\": \"a.txt\", \"rule\": \"github-token\"}]");
    auto parsed = load_export_settings(proj, nullptr);
    REQUIRE(parsed.ok());
    REQUIRE(parsed->secretScanAllow.size() == 2);
    CHECK(parsed->secretScanAllow[0] == SecretScanAllow{"data/**", ""});
    CHECK(parsed->secretScanAllow[1] == SecretScanAllow{"a.txt", "github-token"});

    set_allow("[{\"path\": \"a.txt\", \"rule\": \"github-tokn\"}]");
    auto bad = validate_project(proj);
    CHECK_FALSE(bad.ok);
    bool taught = false;
    for (const ValidationIssue& e : bad.errors)
        if (e.pointer == "/export/secretScan/allow/0/rule" && e.hint.find("github-token") != std::string::npos)
            taught = true;
    CHECK(taught);
}

TEST_CASE("secret scan: a release export with a secret fails and writes nothing; a development export warns") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    const std::string secret = "ghp_" + kAlnum36;
    testing::write_all(stdfs::path(proj) / "scripts" / "net.js", "const t = '" + secret + "';\n");
    testing::write_all(stdfs::path(proj) / "art" / "hero.psd", "PSD");

    auto release = export_project(options_for(tmp, proj, true));
    REQUIRE_FALSE(release.ok());
    const std::string text = release.error().to_string();
    CHECK(text.find("scripts/net.js:1") != std::string::npos);
    CHECK(text.find("github-token") != std::string::npos);
    CHECK(text.find("\"scripts/net.js\"") != std::string::npos);  // the export.exclude line
    CHECK(text.find("export.secretScan.allow") != std::string::npos);
    CHECK(text.find(secret) == std::string::npos);
    CHECK_FALSE(stdfs::exists(tmp.sub("out/scan-test-linux")));  // nothing was written

    auto dev = export_project(options_for(tmp, proj, false));
    REQUIRE_MESSAGE(dev.ok(), (dev.ok() ? "" : dev.error().to_string()));
    bool secretWarned = false, artWarned = false;
    for (const std::string& w : dev->warnings) {
        CHECK(w.find(secret) == std::string::npos);
        if (w.find("scripts/net.js") != std::string::npos && w.find("github-token") != std::string::npos)
            secretWarned = true;
        if (w.find("art/hero.psd") != std::string::npos && w.find("export.exclude") != std::string::npos)
            artWarned = true;
    }
    CHECK(secretWarned);
    CHECK(artWarned);
    CHECK(dev->secretScan.secrets() == 1);
    CHECK(dev->to_json()["secretScan"]["findings"].size() == 2);

    // Source art alone is a warning in a release export, not an error.
    stdfs::remove(stdfs::path(proj) / "scripts" / "net.js");
    auto art = export_project(options_for(tmp, proj, true));
    REQUIRE_MESSAGE(art.ok(), (art.ok() ? "" : art.error().to_string()));
    CHECK(art->secretScan.sourceArt() == 1);

    // Each way out: export.exclude, export.secretScan.allow.
    testing::write_all(stdfs::path(proj) / "scripts" / "net.js", "const t = '" + secret + "';\n");
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    (*j)["export"]["secretScan"]["allow"] =
        Json::array({Json::object({{"path", "scripts/net.js"}, {"rule", "github-token"}})});
    testing::write_all(file, j->dump(2));
    CHECK(export_project(options_for(tmp, proj, true)).ok());
    (*j)["export"].erase("secretScan");
    (*j)["export"]["exclude"] = Json::array({"scripts/net.js", "art/**"});
    testing::write_all(file, j->dump(2));
    auto excluded = export_project(options_for(tmp, proj, true));
    REQUIRE_MESSAGE(excluded.ok(), (excluded.ok() ? "" : excluded.error().to_string()));
    CHECK(excluded->secretScan.findings.empty());
}

TEST_CASE("secret scan: project.validate reports the same findings before any export") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    CHECK(validate_project(proj).warnings.empty());
    testing::write_all(stdfs::path(proj) / "scripts" / "net.js",
                       "const t = '" + std::string("ghp_") + kAlnum36 + "';\n");
    testing::write_all(stdfs::path(proj) / "art" / "hero.kra", "x");
    const ValidationReport r = validate_project(proj);
    bool secret = false, art = false;
    for (const ValidationIssue& w : r.warnings) {
        if (w.file == "scripts/net.js" && w.message.find("github-token") != std::string::npos &&
            w.hint.find("export.secretScan.allow") != std::string::npos)
            secret = true;
        if (w.file == "art/hero.kra" && w.hint.find("\"art/hero.kra\"") != std::string::npos) art = true;
        CHECK(w.message.find(kAlnum36) == std::string::npos);
        CHECK(w.hint.find(kAlnum36) == std::string::npos);
    }
    CHECK(secret);
    CHECK(art);
}

TEST_CASE("secret scan: the engine's examples and templates have no findings") {
    std::size_t files = 0;
    std::error_code ec;
    auto scan_tree = [&](const stdfs::path& dir, const std::string& label) {
        auto r = scan_project_for_secrets(fs::path_to_utf8(dir));
        REQUIRE_MESSAGE(r.ok(), label << ": " << (r.ok() ? "" : r.error().to_string()));
        files += r->filesScanned;
        for (const SecretFinding& f : r->findings) FAIL_CHECK(label << ": " << f.message());
    };
    for (const auto& d : stdfs::directory_iterator(stdfs::path(FA_REPO_ROOT) / "examples", ec))
        if (d.is_directory(ec) && stdfs::exists(d.path() / "factoria.json"))
            scan_tree(d.path(), d.path().filename().string());
    testing::TempDir tmp;
    for (const TemplateInfo& t : list_templates()) {
        ScaffoldOptions so;
        so.name = "Template Scan";
        so.id = "com.example.templatescan";
        const std::string dir = tmp.sub("tpl-" + t.name);
        auto c = create_project(dir, t.name, so);
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? "" : c.error().to_string()));
        scan_tree(dir, "template " + t.name);
    }
    CHECK(files > 50);  // it did read the games
    MESSAGE("text files scanned in examples and templates: " << files);
}

TEST_CASE("secret scan: the context of a token is its own 48 bytes, not the whole line") {
    const std::string tok = b64(60, 321);
    // A real token on a line that mentions base64, digest or checksum elsewhere is still a finding.
    CHECK(fires("high-entropy-string", "const k = \"" + tok + "\"; // decode base64 with it\n"));
    CHECK(
        fires("high-entropy-string",
              "{\"digest\": \"x\", \"name\": \"a-long-name-that-is-not-a-hash-at-all\", \"val\": \"" + tok + "\"}\n"));
    CHECK(fires("high-entropy-string",
                "{\"checksumOf\": 1, \"padding\": \"" + std::string(60, 'x') + "\", \"k\": \"" + tok + "\"}\n"));
    // The value of a key named integrity, checksum or digest, right before it, is not.
    CHECK(rules_for("a.json", "{\"a\": 1, \"integrity\": \"" + tok + "\"}\n").empty());
    CHECK(rules_for("b.json", "{\"checksum\": \"" + tok + "\"}\n").empty());
    CHECK(rules_for("c.txt", "digest = " + tok + "\n").empty());
    // A very long single line costs a linear time (it is a test of speed more than of rules).
    std::string longLine = "{";
    for (int i = 0; i < 20000; ++i) longLine += "\"k" + std::to_string(i) + "\":\"digest base64\",";
    longLine += "\"t\":\"" + tok + "\"}";
    CHECK(fires("high-entropy-string", longLine));
}

TEST_CASE("secret scan: a public block does not switch the net off, a private key never counts as public") {
    const std::string tok = b64(60, 654);
    const std::string real = "const k = \"" + tok + "\";\n";
    // A certificate on one line (a JSON string) closes at once: the token after it is found.
    CHECK(fires("high-entropy-string", "{\"cert\": \"-----BEGIN CERTIFICATE-----\\n" + b64(50, 1) +
                                           "\\n-----END CERTIFICATE-----\"}\n" + real));
    // A BEGIN nobody closes (in a comment) does not switch the rule off for the rest of the file.
    CHECK(fires("high-entropy-string", "// the -----BEGIN CERTIFICATE----- header goes here\n" + real));
    CHECK(fires("high-entropy-string", "-----BEGIN CERTIFICATE-----\nthis is not base64, it is code;\n" + real));
    std::string dangling = "-----BEGIN CERTIFICATE-----\n";
    for (int i = 0; i < 500; ++i) dangling += b64(64, i) + "\n";
    CHECK(fires("high-entropy-string", dangling + real));
    // An unclosed BEGIN ends at the first row that is not base64, not after a number of lines.
    CHECK(
        fires("high-entropy-string", "-----BEGIN CERTIFICATE-----\n" + b64(64, 1) + "\n\n" + b64(60, 2) + "\n" + real));
    // A PGP private key block is a private key.
    std::string pgp = std::string("-----BEGIN PGP PRIVATE ") + "KEY BLOCK-----\n\n";
    for (int i = 0; i < 5; ++i) pgp += b64(64, 900 + i) + "\n";
    pgp += std::string("-----END PGP PRIVATE ") + "KEY BLOCK-----\n";
    CHECK(fires("pem-private-key", pgp, "keys/signing.asc"));
    // The real certificate still gives nothing.
    CHECK(rules_for("c.pem",
                    "-----BEGIN CERTIFICATE-----\n" + b64(64, 5) + "\n" + b64(64, 6) + "\n-----END CERTIFICATE-----\n")
              .empty());
}

TEST_CASE("secret scan: Bearer, Basic, Token and a list dash are delimiters; a lone token needs a wrapped neighbour") {
    const std::string tok = b64(60, 777);
    CHECK(fires("high-entropy-string", "Authorization: Bearer " + tok + "\n"));
    CHECK(fires("high-entropy-string", "header = Basic " + tok + "\n"));
    CHECK(fires("high-entropy-string", "curl -H 'Authorization: Token " + tok + "'\n"));
    CHECK(fires("high-entropy-string", "keys:\n  - " + tok + "\n", "ci/config.yml"));
    CHECK(fires("high-entropy-string", tok + "\n", "data/token.txt"));  // a lone token, no wrapped row next to it
    CHECK(fires("high-entropy-string", "  " + tok + "\nsecond line\n", "data/token2.txt"));
    CHECK(rules_for("data/rows.txt", b64(64, 1) + "\n" + b64(64, 3) + "\n" + b64(64, 2) + "\n" + b64(20, 4) + "\n")
              .empty());
    CHECK(fires("high-entropy-string", b64(64, 1) + "\n" + b64(64, 3) + "\n" + b64(64, 2) + "\n", "data/rows2.txt"));
    CHECK_FALSE(fires("high-entropy-string", "blob " + tok + "\n"));  // a plain word before it is not a delimiter
}

TEST_CASE("secret scan: a DER .key file is a private key, a zip named .key is not") {
    std::string der = std::string("\x30\x82\x04\xA4\x02\x01\x00\x02\x82", 9) + std::string(200, '\x11');
    CHECK(fires("private-key-file", der, "keys/server.key"));
    CHECK(rules_for("deck/slides.key", std::string("PK\x03\x04\0\0\0\0", 8) + "x").empty());
    CHECK(rules_for("data/notes.key", "just text").empty());
}

TEST_CASE("secret scan: the total cap reads scripts first, big data files last, and names what it left unread") {
    testing::TempDir tmp;
    const stdfs::path root = tmp.path;
    std::string big;
    while (big.size() < 2 * 1024 * 1024) big += "plain line of data number " + std::to_string(big.size()) + "\n";
    testing::write_all(root / "a_big.dat", big);
    testing::write_all(root / "z.js", "var t = '" + std::string("ghp_") + kAlnum36 + "';\n");
    SecretScanLimits total;
    total.maxTotalBytes = 512 * 1024;
    auto r = scan_for_secrets(root, {"a_big.dat", "z.js"}, {}, total);
    CHECK(r.secrets() == 1);  // z.js was read although it sorts last
    REQUIRE(r.notFullyScanned.size() == 1);
    CHECK(r.notFullyScanned[0] == "a_big.dat");
    CHECK(r.truncated);
}

TEST_CASE(
    "secret scan: an earlier export kept in the project is not packed and not scanned; dryRun and validate agree") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    const std::string secret = "ghp_" + kAlnum36;
    testing::write_all(stdfs::path(proj) / "dist" / ".factoria-export", "{}");
    testing::write_all(stdfs::path(proj) / "dist" / "old" / "net.js", "const t = '" + secret + "';\n");
    testing::write_all(stdfs::path(proj) / "scripts" / "net.js", "const t = '" + secret + "';\n");

    // The scan the dry run reports: with the output folder = the project, folders under it are still scanned.
    ExportOptions o = options_for(tmp, proj, false);
    o.outDir = proj;
    SecretScanResult scanned;
    auto planned = plan_export_with_scan(o, scanned);
    REQUIRE_MESSAGE(planned.ok(), (planned.ok() ? "" : planned.error().to_string()));
    REQUIRE(scanned.findings.size() == 1);
    CHECK(scanned.findings[0].file == "scripts/net.js");
    REQUIRE(scanned.earlierExports.size() == 1);
    CHECK(scanned.earlierExports[0] == "dist");
    bool inValidate = false;
    for (const auto& w : validate_project(proj).warnings)
        if (w.message.find("earlier export") != std::string::npos) inValidate = true;
    CHECK(inValidate);
    // And the default output folder (build/export) is left out.
    testing::write_all(stdfs::path(proj) / "build" / "export" / "x" / "leak.js", "const t = '" + secret + "';\n");
    auto plain = scan_project_for_secrets(proj);
    REQUIRE(plain.ok());
    CHECK(plain->findings.size() == 1);

    // The export does not pack the old export and says so.
    auto dev = export_project(options_for(tmp, proj, false));
    REQUIRE_MESSAGE(dev.ok(), (dev.ok() ? "" : dev.error().to_string()));
    bool warned = false;
    for (const std::string& w : dev->warnings)
        if (w.find("'dist'") != std::string::npos && w.find("earlier export") != std::string::npos) warned = true;
    CHECK(warned);
    for (const std::string& f : dev->files) CHECK(f.find("old/net.js") == std::string::npos);
}

TEST_CASE("secret scan: the cap reads scripts before any amount of small data files") {
    testing::TempDir tmp;
    const stdfs::path root = tmp.path;
    std::vector<std::string> files;
    for (int i = 0; i < 12; ++i) {  // 12 x 100 KiB of JSON, in folders that sort before scripts/
        const std::string name = "data/level" + std::to_string(i) + ".json";
        testing::write_all(root / name, std::string(100 * 1024, ' ') + "{}\n");
        files.push_back(name);
    }
    testing::write_all(root / "scripts/z.js", "var t = '" + std::string("ghp_") + kAlnum36 + "';\n");
    files.push_back("scripts/z.js");
    SecretScanLimits total;
    total.maxTotalBytes = 400 * 1024;  // the data alone is three times that
    auto r = scan_for_secrets(root, files, {}, total);
    CHECK(r.secrets() == 1);
    CHECK(r.truncated);
    CHECK_FALSE(r.notFullyScanned.empty());
    for (const std::string& f : r.notFullyScanned) CHECK(f.find("scripts/") == std::string::npos);
}

TEST_CASE("secret scan: a run of base64 rows is wrapped only when it ends like a block") {
    // A list of keys (openssl rand -base64 48), one per line, is a list of secrets.
    std::string keys;
    for (unsigned i = 0; i < 10; ++i) keys += b64(64, 300 + i) + "\n";
    CHECK(fires("high-entropy-string", keys, "k/keys.txt"));
    CHECK(fires("high-entropy-string", b64(50, 20) + "\n" + b64(55, 21) + "\n", "k/keys2.txt"));
    CHECK(fires("high-entropy-string", b64(64, 22) + "\n" + b64(50, 23) + "\n", "k/keys3.txt"));
    CHECK(fires("high-entropy-string", b64(64, 24) + "\nname\n", "k/keys4.txt"));
    // A real wrapped blob: 5 rows and a shorter last one.
    std::string blob;
    for (unsigned i = 0; i < 5; ++i) blob += b64(64, 400 + i) + "\n";
    CHECK(rules_for("k/blob.txt", blob + b64(30, 9) + "\n").empty());
    // The same blob across the 1 MiB chunk boundary.
    std::string big(1024 * 1024 - 200, ' ');
    big += "\n" + blob + b64(30, 9) + "\n";
    CHECK(rules_for("k/blob2.txt", big).empty());
    std::string bigKeys(1024 * 1024 - 200, ' ');
    bigKeys += "\n" + keys;
    CHECK(fires("high-entropy-string", bigKeys, "k/keys5.txt"));
    // A private key body pasted without its BEGIN and END lines.
    std::string body = "MIIEpAIBAAKCAQEA" + b64(48, 31) + "\n";
    for (unsigned i = 0; i < 5; ++i) body += b64(64, 500 + i) + "\n";
    body += b64(30, 8) + "\n";
    CHECK(fires("pem-private-key", body, "k/body.txt"));
}

TEST_CASE("secret scan: the key before the token says whether it is a hash") {
    const std::string tok = b64(60, 4242);
    CHECK(fires("high-entropy-string", "// checksum ok: val = \"" + tok + "\"\n"));
    CHECK(rules_for("go.sum", "example.com/mod v1.2.3 h1:" + b64(43, 5) +
                                  "=\nexample.com/mod v1.2.3/go.mod h1:" + b64(43, 6) + "=\n")
              .empty());
    CHECK(rules_for("packages.lock.json",
                    "{\"dependencies\": {\"A\": {\"type\": \"Direct\", \"contentHash\": \"" + b64(86, 7) + "==\"}}}\n")
              .empty());
    CHECK(rules_for("a.json", "{\"thumbnailBase64\": \"" + tok + "\"}\n").empty());
    CHECK(rules_for("b.json", "{\"integrity\": \"" + tok + "\"}\n").empty());
    for (const char* key : {"apiKeyBase64", "signingKeyBase64", "secret_hash", "keyHash"})
        CHECK(fires("high-entropy-string", std::string("{\"") + key + "\": \"" + tok + "\"}\n"));
}

TEST_CASE("secret scan: short-form DER keys and certificates with indented or quoted lines") {
    CHECK(fires("private-key-file", std::string("\x30\x2E\x02\x01\x00\x30\x05", 7) + std::string(60, '\x22'),
                "k/ed.key"));
    CHECK(fires("private-key-file", std::string("\x30\x77\x02\x01\x01\x04\x20", 7) + std::string(100, '\x22'),
                "k/ec.key"));
    CHECK(rules_for("certs/ca.txt", "-----BEGIN CERTIFICATE-----\n  " + b64(60, 1) + "\n\"" + b64(60, 2) +
                                        "\"\n-----END CERTIFICATE-----\n")
              .empty());
}

TEST_CASE("secret scan: project.export dryRun with release fails through the command, a development dryRun reports the "
          "scan") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "scripts" / "net.js",
                       "const t = '" + std::string("ghp_") + kAlnum36 + "';\n");
    testing::write_all(stdfs::path(proj) / "dist" / ".factoria-export", "{}");
    const ExportOptions o = options_for(tmp, proj, false);
    CommandRegistry registry;
    register_export_commands(registry, proj);
    auto release = registry.call("project.export", Json::object({{"platform", "linux"},
                                                                 {"out", o.outDir},
                                                                 {"player", o.playerBinary},
                                                                 {"release", true},
                                                                 {"dryRun", true}}));
    REQUIRE_FALSE(release.ok);
    CHECK(release.error["message"].get<std::string>().find("github-token") != std::string::npos);
    CHECK(release.error["message"].get<std::string>().find(kAlnum36) == std::string::npos);
    auto dev = registry.call(
        "project.export",
        Json::object({{"platform", "linux"}, {"out", o.outDir}, {"player", o.playerBinary}, {"dryRun", true}}));
    REQUIRE_MESSAGE(dev.ok, dev.error.dump());
    CHECK(dev.result["secretScan"]["findings"].size() == 1);
    bool earlier = false;
    for (const Json& w : dev.result["warnings"])
        if (w.get<std::string>().find("earlier export") != std::string::npos) earlier = true;
    CHECK(earlier);
}

TEST_CASE("secret scan: scripts/ and plugins/ rank first whatever their case or size") {
    testing::TempDir tmp;
    const stdfs::path root = tmp.path;
    std::vector<std::string> files;
    for (int i = 0; i < 12; ++i) {
        const std::string name = "data/level" + std::to_string(i) + ".json";
        testing::write_all(root / name, std::string(100 * 1024, ' ') + "{}\n");
        files.push_back(name);
    }
    testing::write_all(root / "Plugins/z.js",
                       std::string(1100 * 1024, ' ') + "\nvar t = '" + std::string("ghp_") + kAlnum36 + "';\n");
    files.push_back("Plugins/z.js");
    SecretScanLimits total;
    total.maxTotalBytes = 1500 * 1024;
    auto r = scan_for_secrets(root, files, {}, total);
    CHECK(r.secrets() == 1);
}

TEST_CASE("secret scan: the short row that closes a wrapped block is not a new run; '=' is padding only") {
    std::string blob;
    for (unsigned i = 0; i < 5; ++i) blob += b64(76, 600 + i) + "\n";
    CHECK(rules_for("k/w1.txt", blob + b64(70, 9) + "\n").empty());
    CHECK(rules_for("k/w2.txt", blob + b64(68, 9) + "==\n").empty());
    CHECK(rules_for("k/w3.txt", blob + b64(70, 9) + "\n").empty());
    std::string big(1024 * 1024 - 200, ' ');
    CHECK(rules_for("k/w4.txt", big + "\n" + blob + b64(68, 9) + "==\n").empty());
    // CRLF inside a run.
    std::string crlf;
    for (unsigned i = 0; i < 5; ++i) crlf += b64(64, 700 + i) + "\r\n";
    CHECK(rules_for("k/w5.txt", crlf + b64(30, 3) + "\r\n").empty());
    // '=' inside the row is an assignment, not base64.
    const std::string tok = b64(60, 77);
    for (const char* key : {"key", "auth", "signature", "session"})
        CHECK_FALSE(rules_for("app/x.txt", std::string(key) + "=" + tok.substr(0, 56) + "\n").empty());
    // A deferred finding keeps its line number.
    std::string keys = "first line\n";
    for (unsigned i = 0; i < 4; ++i) keys += b64(64, 800 + i) + "\n";
    testing::TempDir tmp;
    testing::write_all(stdfs::path(tmp.path) / "k.txt", keys);
    auto r = scan_for_secrets(tmp.path, {"k.txt"}, {});
    bool line2 = false;
    for (const SecretFinding& f : r.findings) line2 = line2 || (f.rule == "high-entropy-string" && f.line == 2);
    CHECK(line2);
}

TEST_CASE("secret scan: digest words split like identifiers, a certificate body is not a private key") {
    const std::string tok = b64(60, 4243);
    CHECK(fires("high-entropy-string", "{\"APIKeyBase64\": \"" + tok + "\"}\n"));
    for (const char* key : {"sha256Hash", "md5Checksum", "sha1Digest", "SHA256Hash"})
        CHECK(rules_for("c.json", std::string("{\"") + key + "\": \"" + tok + "\"}\n").empty());
    std::string cert = "MIIDdzCCAkigAwIBAgIJAJ" + b64(40, 1) + "\n";
    for (unsigned i = 0; i < 5; ++i) cert += b64(64, 900 + i) + "\n";
    CHECK_FALSE(fires("pem-private-key", cert + b64(20, 1) + "\n", "k/cert.txt"));
}

TEST_CASE("secret scan: the script prefix is case-insensitive for any extension") {
    for (const char* name : {"Plugins/z.txt", "SCRIPTS/z.txt"}) {
        testing::TempDir tmp;
        const stdfs::path root = tmp.path;
        std::vector<std::string> files;
        for (int i = 0; i < 12; ++i) {
            const std::string n = "data/level" + std::to_string(i) + ".json";
            testing::write_all(root / n, std::string(100 * 1024, ' ') + "{}\n");
            files.push_back(n);
        }
        testing::write_all(root / name, "var t = '" + std::string("ghp_") + kAlnum36 + "';\n");
        files.push_back(name);
        SecretScanLimits total;
        total.maxTotalBytes = 400 * 1024;
        CHECK(scan_for_secrets(root, files, {}, total).secrets() == 1);
    }
}

namespace {
std::string b64url(const std::string& text) {
    std::string s = base64_encode(text.data(), text.size());
    for (char& c : s) c = c == '+' ? '-' : c == '/' ? '_' : c;
    while (!s.empty() && s.back() == '=') s.pop_back();
    return s;
}
std::string jwt(const std::string& payload) {
    return b64url("{\"alg\":\"HS256\",\"typ\":\"JWT\"}") + "." + b64url(payload) + "." + b64url(b64(30, 1));
}
}  // namespace

TEST_CASE("secret scan: alphabets, compressed data and public JWTs are not secrets") {
    const std::string alnum = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
    CHECK(rules_for("a.js", "const A = \"" + alnum + "+/=\";\n").empty());
    CHECK(rules_for("b.js", "const A = '0123456789" + alnum.substr(0, 26) + alnum.substr(26, 26) + "';\n").empty());
    CHECK(
        rules_for("c.js", "const A = \"useandom-26T198340PX75pxJACKVERYMINDBUSHWOLF_GQZbfghjklqvwyzrict\";\n").empty());
    CHECK(rules_for("font.json", "{\"chars\": \" " + alnum + ".,!?\"}\n").empty());
    // zlib data in base64 (a Tiled layer) is not a token; the same shape with another start is.
    CHECK(rules_for("map.tmj", "{\"data\": \"eJ" + b64(70, 5) + "\"}\n").empty());
    CHECK(rules_for("map2.tmj", "{\"data\": \"H4sI" + b64(70, 6) + "\"}\n").empty());
    CHECK(fires("high-entropy-string", "{\"data\": \"xJ" + kAlnum36 + "pQ3sT5vW7yZ9bC2eF4hJ6\"}\n", "map3.tmj"));

    const std::string anon = jwt("{\"role\":\"anon\",\"iss\":\"supabase\",\"exp\":1983812996}");
    const std::string bare = jwt("{\"iss\":\"firebase\"}");
    const std::string user = jwt("{\"sub\":\"1234\",\"role\":\"authenticated\"}");
    const std::string service = jwt("{\"role\":\"service_role\",\"iss\":\"supabase\"}");
    CHECK(rules_for("a.json", "{\"apiKey\": \"" + anon + "\"}\n").empty());
    CHECK(rules_for("b.json", "Authorization: Bearer " + anon + "\n").empty());
    CHECK(fires("high-entropy-string", "Authorization: Bearer " + bare + "\n"));
    CHECK(fires("high-entropy-string", "{\"token\": \"" + bare + "\"}\n"));
    // A Django SimpleJWT access token and an Apple MusicKit / App Store Connect token have no role.
    const std::string simple = jwt("{\"token_type\":\"access\",\"exp\":1,\"iat\":1,\"jti\":\"ab12\",\"user_id\":1}");
    const std::string apple = jwt("{\"iss\":\"TEAMID1234\",\"iat\":1700000000,\"exp\":1700003600}");
    CHECK(fires("high-entropy-string", "{\"token\": \"" + simple + "\"}\n"));
    CHECK(fires("high-entropy-string", "Authorization: Bearer " + apple + "\n"));
    CHECK(fires("high-entropy-string", "{\"apiKey\": \"" + apple + "\"}\n"));
    // Prefixes of real zlib data are skipped, an unlucky token that starts with "eJ" is not.
    CHECK(rules_for("m.tmj", "{\"data\": \"eJz" + kAlnum36 + "pQ3sT5vW7yZ9bC2eF4hJ6\"}\n").empty());
    CHECK(fires("high-entropy-string", "{\"data\": \"eJa" + kAlnum36 + "pQ3sT5vW7yZ9bC2eF4hJ6\"}\n"));
    // 8 ascending characters in a token of 50 with repeats make it an alphabet.
    const std::string ctrl = "Ab3Kx9Zq7Mn2Pw5ahcfedbgLr8Tv4Ys6Dh1Fj3Gk0Bz9QwAb3Kx9";
    const std::string asc = "Ab3Kx9Zq7Mn2Pw5abcdefghLr8Tv4Ys6Dh1Fj3Gk0Bz9QwAb3Kx9";
    CHECK(fires("high-entropy-string", "{\"v\": \"" + ctrl + "\"}\n"));
    CHECK(rules_for("n.json", "{\"v\": \"" + asc + "\"}\n").empty());
    // A line of eyJ.eyJ.eyJ... is not quadratic work.
    std::string dots;
    for (int i = 0; i < 20000; ++i) dots += "eyJ.";
    CHECK(rules_for("o.json", "{\"note\": \"" + dots + "\"}\n").empty());
    CHECK(fires("high-entropy-string", "Authorization: Bearer " + user + "\n"));
    CHECK(fires("high-entropy-string", "{\"apiKey\": \"" + user + "\"}\n"));
    CHECK(fires("high-entropy-string", "var x = " + service + ";\n"));
    CHECK(rules_for("d.json", "{\"note\": \"" + user + "\"}\n").empty());
}

TEST_CASE("secret scan: more private key shapes in base64, and one finding for a key with a header and a long line") {
    const std::string tail = b64(120, 12);
    CHECK(fires("pem-private-key", "{\"k\": \"MIHcAgEBBEIB" + tail + "\"}\n"));                      // P-521, SEC1
    CHECK(fires("pem-private-key", "{\"k\": \"MIHuAgEAMBAGByqGSM49AgEGBSuBBAAj" + tail + "\"}\n"));  // P-521, PKCS#8
    CHECK(fires("pem-private-key", "{\"k\": \"MIIE6TAbBgkqhkiG9w0BBQMwDgQI" + tail + "\"}\n"));      // encrypted PKCS#8
    CHECK(fires("pem-private-key", "{\"k\": \"MIIFHDBOBgkqhkiG9w0BBQ0wQTAp" + tail + "\"}\n"));
    CHECK(fires("pem-private-key", "{\"k\": \"b3BlbnNzaC1rZXktdjEAAAAABG5vbmUAAAAEbm9uZQAAAAAAAAAB" + tail + "\"}\n"));
    std::string pem = std::string("-----BEGIN PRIVATE ") + "KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASC" + b64(1500, 3) +
                      "\n" + std::string("-----END PRIVATE ") + "KEY-----\n";
    testing::TempDir tmp;
    testing::write_all(stdfs::path(tmp.path) / "one.pem", pem);
    CHECK(scan_for_secrets(tmp.path, {"one.pem"}, {}).findings.size() == 1);
}

TEST_CASE("secret scan: a private key in DER on one line, in rows, or with a header is one finding") {
    const std::string rsa = "MIIEvQIBADANBgkqhkiG9w0BAQEFAASC" + b64(1580, 3);
    CHECK(fires("pem-private-key", "{\"privateKey\": \"" + rsa + "\"}\n"));
    const std::string p8 = "MIGTAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBHkwdwIBAQQg" + b64(90, 4);
    CHECK(fires("pem-private-key", "{\"authKey\": \"" + p8 + "\"}\n"));
    CHECK(fires("pem-private-key", "APPLE_KEY=" + p8 + "\n", "ci/x.env.txt"));
    std::string rows = p8.substr(0, 64) + "\n" + b64(64, 5) + "\n" + b64(64, 6) + "\n" + b64(8, 7) + "\n";
    CHECK(fires("pem-private-key", rows));
    // A certificate (CC where a key has IB) is not a key, whatever its first letters.
    std::string cert = "MIIEdzCCBAigAwIBAgIJAJ" + b64(42, 1) + "\n";
    for (unsigned i = 0; i < 4; ++i) cert += b64(64, 30 + i) + "\n";
    CHECK(rules_for("cert.txt", cert + b64(20, 2) + "\n").empty());
    // A PEM key with a header is one finding, whatever its body looks like.
    std::string pem =
        std::string("-----BEGIN PRIVATE ") + "KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQ\n";
    for (unsigned i = 0; i < 5; ++i) pem += b64(64, 40 + i) + "\n";
    pem += std::string("-----END PRIVATE ") + "KEY-----\n";
    testing::TempDir tmp;
    testing::write_all(stdfs::path(tmp.path) / "k.pem", pem);
    CHECK(scan_for_secrets(tmp.path, {"k.pem"}, {}).findings.size() == 1);
}

TEST_CASE("secret scan: unquoted values of a secret's name are found, a short one is not") {
    const std::string hex = "8f14e45fceea167a5a36dedd4bea2543a1b2c3d4";
    CHECK(fires("secret-assignment", "api_key: " + hex + "\n", "ci/x.yml"));
    CHECK(fires("secret-assignment", "API_TOKEN=" + kAlnum36 + "\n", "ci/x.ini"));
    CHECK(fires("secret-assignment", "export SECRET_KEY=" + kAlnum36 + "\n", "ci/x.sh"));
    CHECK(fires("secret-assignment", "GAMEANALYTICS_SECRET_KEY=" + hex + " # comment\n", "ci/y.cfg"));
    CHECK(rules_for("ci/z.yml", "password: hunter2\n").empty());
    // token_urlsafe output and a Stripe key, unquoted; snake_case words, kebab-case words and paths are not.
    CHECK_FALSE(rules_for("ci/u.env.txt", "SECRET_KEY=Ab3_dE9-xK2mQ7pLw0ZrT5vY\n").empty());
    CHECK_FALSE(
        rules_for("ci/v.env.txt", "STRIPE_SECRET_KEY=" + std::string("sk_live_") + "aB3dE5gH7jK9mN1p\n").empty());
    CHECK(rules_for("ci/s.env.txt", "SECRET_KEY=load_the_key_from_the_vault_2\n").empty());
    CHECK(rules_for("ci/t.env.txt", "SECRET_KEY=MY_SETTING_KEY_NAME_V2_FINAL\n").empty());
    CHECK(rules_for("ci/r.env.txt", "api_key: config.api_key_value_number_2\n").empty());
    CHECK(rules_for("ci/q.env.txt", "api_key: my-key-from-the-store-number-2\n").empty());
    CHECK(rules_for("ci/w.js", "const apiKey = load_the_key_from_the_store_2(x);\n").empty());
}

TEST_CASE("secret scan: game identifiers are not secrets, prefixed and plain lower-case keys are") {
    CHECK(rules_for("g/a.yml", "secret: Hidden_Room_Level01_Door\n").empty());
    CHECK(rules_for("g/b.yml", "token: Gold_Token_Sprite_Level01\n").empty());
    CHECK(rules_for("g/c.yml", "password: Enter_Password_Screen01_Ui\n").empty());
    CHECK(rules_for("g/d.yml", "secret: Secret-Passage-Level01-Door\n").empty());
    CHECK(rules_for("g/e.js", "const token = Auth_Token_Manager_V2_Impl;\n").empty());
    CHECK(fires("secret-assignment", "MAILGUN_API_KEY=key-3ax6xnjp29jd6fds4gc373sgvjxteol0\n", "ci/m.env.txt"));
    CHECK(fires("secret-assignment", "NPM_TOKEN=npm_aB3dE5gH7jK9mN1pQ3sT5vW7yZ9bC2\n", "ci/n.env.txt"));
    CHECK(fires("secret-assignment", "api_key: 3ax6xnjp29jd6fds4gc373sgvjxteol0q7\n", "ci/o.yml"));
}

TEST_CASE("secret scan: identifiers by density and shape, short prefixes by their token's shape") {
    CHECK(rules_for("g/f.json", "{\"unlockToken\": \"Hidden_Room_Level01_Door_Key\"}\n").empty());
    // The edge of the density: three separators in 48 characters pass, in 49 they do not (random-looking words).
    CHECK(rules_for("g/e1.yml", "token: Crimsonwolfa_Hiddenvault_Brokenlamps_Mistypeaks1\n").empty());
    CHECK(fires("secret-assignment", "token: Crimsonwolfa_Hiddenvault_Brokenlamps_Mistypeakss1\n", "g/e2.yml"));
    CHECK(rules_for("g/k.yml", "secret: Hidden_Treasure_Chamber_Level01\n").empty());
    CHECK(rules_for("g/l.yml", "unlockToken: UI_MainMenu_PlayButton_01\n").empty());
    // A value with the shape of a pass phrase, under a name that holds one, is not taken for an identifier.
    CHECK(fires("secret-assignment", "password = \"correct-horse-battery-staple-9\"\n", "ci/p1.py"));
    CHECK(fires("secret-assignment", "password = \"CorrectHorseBatteryStaple1\"\n", "ci/p2.py"));
    CHECK(fires("secret-assignment", "password: correct-horse-battery-staple-9\n", "ci/p3.yml"));
    CHECK(fires("secret-assignment", "PASSWORD=correct_horse_battery_staple_9\n", "ci/p4.env.txt"));
    CHECK(fires("secret-assignment", "password = \"correct-horse-battery-staple9\"\n", "ci/q1.py"));
    CHECK(fires("secret-assignment", "password = \"Correct-Horse-Battery-Staple-9\"\n", "ci/q2.py"));
    CHECK(fires("secret-assignment", "passphrase: \"correctHorseBatteryStaple1\"\n", "ci/q3.yml"));
    CHECK(fires("secret-assignment", "passphrase: \"Correct_Horse_Battery_Staple9\"\n", "ci/q4.yml"));
    CHECK(fires("secret-assignment", "password = \"purple-monkey-dishwasher-7\"\n", "ci/q5.py"));
    CHECK(fires("secret-assignment", "passphrase: \"correct.horse.battery.staple9\"\n", "ci/q6.yml"));
    // A number with a leading zero or a digit inside a segment is an identifier's.
    CHECK(rules_for("g/q7.json", "{\"secret\": \"Open_The_Door_Level01\"}\n").empty());
    // Words of two letters are not CamelCase words (camel_run needs two lower case letters): this id is a finding.
    CHECK(fires("secret-assignment", "token = \"GoToMainMenuScreen01\"\n", "g/q8.py"));
    // Only a phrase is exempt: segments with digits inside, or the name `secretKey`, go back to the identifier filter.
    CHECK(rules_for("g/p5.json", "{\"secret\": \"Hidden_Room_Level01_Door\"}\n").empty());
    CHECK(rules_for("g/p6.py", "\"password\": \"Open_The_Door_Level01\"\n").empty());
    CHECK(rules_for("g/p7.json", "{\"secretKey\": \"correct-horse-battery-staple-9\"}\n").empty());
    CHECK(fires("secret-assignment", "keyPassphrase = \"" + kAlnum36 + "\"\n", "ci/p8.py"));
    // AbCdEf is not a word: these segments are random-looking, so the identifier filter does not take them.
    CHECK(fires("secret-assignment", "token = \"AbCdEf_GhIjKl_MnOpQr_StUvWx1\"\n", "ci/p9.py"));
    CHECK(rules_for("g/p10.py", "token = \"Abcdef_Ghijkl_Mnopqr_Stuvwx1\"\n").empty());
    // The density edge: two separators in 32 characters pass (one per sixteen), in 33 they do not.
    CHECK(rules_for("g/p11.yml", "token: Crimsonwolf_Hiddenvault_Mistpea1\n").empty());
    CHECK(fires("secret-assignment", "token: Crimsonwolf_Hiddenvault_Mistpeak1\n", "g/p12.yml"));
    CHECK(rules_for("g/g.js", "const token = \"Auth_Token_Manager_V2_Impl\";\n").empty());
    CHECK(rules_for("g/h.yml", "unlockToken: DoorKeyGoldLevel01Cabinet\n").empty());
    CHECK(rules_for("g/i.yml", "secret: key-Hidden-Room-Level01\n").empty());
    CHECK(rules_for("g/j.yml", "token: hf_Gold_Token_Level01_Door\n").empty());
    // A long base64url token has a separator every ~32 characters; pypi- and github_pat_ are known prefixes.
    const std::string t150 = b64(40, 1) + "-" + b64(40, 2) + "_" + b64(40, 3) + "-" + b64(30, 4) + "_" + b64(20, 5);
    std::string url150;
    for (char c : t150) url150 += (c == '+' ? 'x' : c == '/' ? 'y' : c);
    CHECK(fires("secret-assignment", "password = pypi-" + url150 + "\n", "ci/pypirc.txt"));
    CHECK(fires("secret-assignment", "password = " + url150 + "\n", "ci/pypirc2.txt"));
    CHECK(fires("secret-assignment", "token: github_pat_" + url150.substr(0, 60) + "\n", "ci/gh.yml"));
    // A 30-character token with a four-letter lower case segment.
    CHECK(fires("secret-assignment", "api_key: aB3dE9xK2mQ7-qrst-pLw0ZrT5vY_a\n", "ci/k.yml"));
    CHECK(fires("secret-assignment", "token = \"" + kAlnum36 + "\"\n", "ci/l.py"));
}

TEST_CASE("secret scan: the length cap is 256 characters, quoted or not") {
    std::string v;
    while (v.size() < 257) v += kAlnum36 + "Zq";
    const std::string v256 = v.substr(0, 256), v257 = v.substr(0, 257);
    CHECK(fires("secret-assignment", "api_key: " + v256 + "\n", "ci/a.yml"));
    CHECK_FALSE(fires("secret-assignment", "api_key: " + v257 + "\n", "ci/b.yml"));
    CHECK(fires("secret-assignment", "api_key = \"" + v256 + "\"\n", "ci/c.py"));
    CHECK_FALSE(fires("secret-assignment", "api_key = \"" + v257 + "\"\n", "ci/d.py"));
}

TEST_CASE("secret scan: pathological 1 MiB lines are measured once") {
    const std::string key = "MIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQC";
    std::string der = key, tok;
    while (der.size() < (1u << 20)) der += "=MIIAAAIBA";
    while (tok.size() < (1u << 20)) tok += "token=";
    auto count = [](const std::string& name, const std::string& content, const char* rule) {
        testing::TempDir tmp;
        testing::write_all(stdfs::path(tmp.path) / name, content + "\n");
        const auto t0 = std::chrono::steady_clock::now();
        const SecretScanResult r = scan_for_secrets(tmp.path, {name}, {});
        const auto ms =
            std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now() - t0).count();
        CHECK(ms < 30000);
        int n = 0;
        for (const SecretFinding& f : r.findings) n += f.rule == rule ? 1 : 0;
        return n;
    };
    CHECK(count("p/a.json", der, "pem-private-key") == 1);
    CHECK(count("p/b.txt", tok, "secret-assignment") == 0);
    CHECK(count("p/c.txt", tok, "pem-private-key") == 0);
    // A second DER start inside the run already measured is not a second finding; a short one, then a long one.
    CHECK(count("p/d.json", key + "=" + key, "pem-private-key") == 1);
    CHECK(count("p/e.json", "MIIAAAIBA " + key, "pem-private-key") == 1);
}

TEST_CASE("secret scan: wrapped base64 that ends at the exact width, PGP armor, END inside a line, caps and unreadable "
          "files") {
    std::string svg = "<svg><image href=\"data:image/png;base64,\n";
    for (unsigned i = 0; i < 4; ++i) svg += b64(76, 70 + i) + "\n";
    svg += "\"/></svg>\n";
    CHECK(rules_for("a.svg", svg).empty());
    std::string js = "const pem = `-----BEGIN CERTIFICATE-----\n";
    for (unsigned i = 0; i < 4; ++i) js += b64(64, 80 + i) + "\n";
    js += "-----END CERTIFICATE-----`;\n";
    CHECK(rules_for("b.js", js).empty());
    // PGP armor: the blank line and the headers stay in the block, the =CRC line ends it.
    std::string pgp = "-----BEGIN PGP PUBLIC KEY BLOCK-----\nVersion: x\nComment: y\n\n";
    for (unsigned i = 0; i < 4; ++i) pgp += b64(64, 90 + i) + "\n";
    pgp += "=AbCd\n-----END PGP PUBLIC KEY BLOCK-----\n";
    CHECK(rules_for("k.asc", pgp).empty());
    // An END in the middle of a line does not switch the net off for the line.
    CHECK(fires("high-entropy-string", "const k = \"" + b64(60, 654) + "\"; // see -----END CERTIFICATE-----\n"));
    // Cut by the total cap with a run open: the run is not judged.
    std::string keys;
    for (unsigned i = 0; i < 20; ++i) keys += b64(64, 500 + i) + "\n";
    testing::TempDir tmp;
    testing::write_all(stdfs::path(tmp.path) / "keys.txt", keys);
    SecretScanLimits cap;
    cap.maxTotalBytes = 650;
    auto r = scan_for_secrets(tmp.path, {"keys.txt"}, {}, cap);
    CHECK(r.truncated);
    CHECK(r.findings.empty());
    // ... unless the open run is a private key.
    std::string keyRows = ("MIGTAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBHkwdwIBAQQg" + b64(16, 4)) + "\n";
    for (unsigned i = 0; i < 19; ++i) keyRows += b64(64, 600 + i) + "\n";
    testing::write_all(stdfs::path(tmp.path) / "keyrows.txt", keyRows);
    auto k = scan_for_secrets(tmp.path, {"keyrows.txt"}, {}, cap);
    CHECK(k.truncated);
    bool key = false;
    for (const SecretFinding& f : k.findings) key = key || f.rule == "pem-private-key";
    CHECK(key);
    // A file that cannot be opened was not looked at.
    auto missing = scan_for_secrets(tmp.path, {"nothing.txt"}, {});
    REQUIRE(missing.unreadable.size() == 1);
    CHECK(missing.unreadable[0] == "nothing.txt");
    bool warned = false;
    for (const std::string& w : secret_scan_warnings(missing))
        warned = warned ||
                 (w.find("could not be opened") != std::string::npos && w.find("nothing.txt") != std::string::npos);
    CHECK(warned);
}
