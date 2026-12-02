// The scan for secrets and source art (fa/tooling/secret_scan.h): each rule on a sample and not on near-misses, the masked
// output, the caps, the allow list, `project.export` (release stops, development warns) and `project.validate`. The samples
// are built from pieces so that this file does not hold a token itself.
#include <doctest.h>

#include <filesystem>
#include <set>

#include "fa/core/fs.h"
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
    for (const char* ext : {"aseprite", "blend", "kra", "xcf", "flp", "als", "rpp", "logicx", "ptx"})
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
    CHECK(rules_for("a.txt", "k: " + std::string("sk_test_") + "aB3dE5gH7jK9mN1pQ3sT5vW7").empty());             // test keys are not secret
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
    // Inside a certificate the indentation or a quote does not matter either.
    CHECK(rules_for("certs/ca.txt",
                    "-----BEGIN CERTIFICATE-----\n  x = \"" + b64(60, 1) + "\"\n-----END CERTIFICATE-----\n")
              .empty());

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
    CHECK(fires("source-art", std::string("\0\0\0\0\xA5\xE0", 6) + "abc", "art/hero.ase"));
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
