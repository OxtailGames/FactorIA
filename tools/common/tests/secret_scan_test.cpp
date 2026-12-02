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
    CHECK(fires("high-entropy-string", "blob " + kAlnum36 + "pQ3sT5vW7yZ9bC2eF4hJ6 end"));
    CHECK(fires("keystore-file", "x", "release.jks"));
    CHECK(fires("keystore-file", "x", "certs/game.pfx"));
    CHECK(fires("keystore-file", std::string("\xFE\xED\xFE\xED") + "data", "store.bin"));
    CHECK(fires("private-key-file", "x", "keys/server.key"));
    CHECK(fires("private-key-file", "x", "AuthKey_ABC.p8"));
    CHECK(fires("private-key-file", "x", "ssh/id_ed25519"));
    CHECK(fires("provisioning-profile", "x", "ios/app.mobileprovision"));
    CHECK(fires("env-file", "A=1", "prod.env"));
    CHECK(fires("source-art", "x", "art/hero.psd"));
    for (const char* ext : {"aseprite", "ase", "blend", "kra", "xcf", "flp", "als", "rpp", "logicx", "ptx"})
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
    CHECK(rules_for("a.txt", "k: " + std::string("sk_test_") + "aB3dE5gH7jK9mN1pQ3sT5vW7").empty());  // test keys are not secret
    CHECK(rules_for("a.js", "const apiKey = \"YOUR_API_KEY_GOES_HERE_1234\";").empty());  // placeholder
    CHECK(rules_for("a.js", "const apiKey = getKey();").empty());
    CHECK(rules_for("a.js", "const token = \"short\";").empty());
    CHECK(rules_for("a.js", "const password = \"assets/audio/theme_music_01.ogg\";").empty());  // a path
    CHECK(rules_for("a.json", "{\"hash\": \"0123456789abcdef0123456789abcdef0123456789abcdef\"}").empty());  // hex hash
    CHECK(rules_for("a.json", "{\"path\": \"assets/textures/characters/hero/walk_cycle_frame_01_final_v2.png\"}").empty());
    CHECK(rules_for("a.txt", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa").empty());  // low entropy
    CHECK(rules_for("a.png", std::string("\x89PNG\0\0", 6) + "ghp_" + kAlnum36).empty());  // binary: not read
    CHECK(rules_for("a.pem", std::string("-----BEGIN CERTIFICATE") + "-----\nMIIB\n").empty());
    CHECK(rules_for("art/readme.txt", "A .psd file is a source").empty());
}

TEST_CASE("secret scan: Firebase configs are meant to ship") {
    const std::string google = "{\"client\": [{\"api_key\": [{\"current_key\": \"" + std::string("AIza") +
                               "SyA1b2C3d4E5f6G7h8I9j0K1l2M3n4O5p6Q\"}]}]}";
    CHECK(rules_for("google-services.json", google).empty());
    CHECK(rules_for("ios/GoogleService-Info.plist", "<key>API_KEY</key><string>" + std::string("AIza") +
                                                       "SyA1b2C3d4E5f6G7h8I9j0K1l2M3n4O5p6Q</string>")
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
    CHECK(r.filesTooBig == 1);
    CHECK(r.filesScanned == 1);
    REQUIRE(r.findings.size() == 1);
    CHECK(r.findings[0].file == "small.txt");

    SecretScanLimits total;
    total.maxTotalBytes = secret.size();  // room for one file only
    auto t = scan_for_secrets(root, {"small.txt", "small.txt"}, {}, total);
    CHECK(t.truncated);
    CHECK(t.filesScanned == 1);

    SecretScanLimits few;
    few.maxFindings = 2;
    for (int i = 0; i < 5; ++i) testing::write_all(root / ("k" + std::to_string(i) + ".jks"), "x");
    auto f = scan_for_secrets(root, {"k0.jks", "k1.jks", "k2.jks", "k3.jks", "k4.jks"}, {}, few);
    CHECK(f.findings.size() == 2);
    CHECK(f.truncated);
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
        if (e.pointer == "/export/secretScan/allow/0/rule" && e.hint.find("github-token") != std::string::npos) taught = true;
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
        if (w.find("scripts/net.js") != std::string::npos && w.find("github-token") != std::string::npos) secretWarned = true;
        if (w.find("art/hero.psd") != std::string::npos && w.find("export.exclude") != std::string::npos) artWarned = true;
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
    (*j)["export"]["secretScan"]["allow"] = Json::array({Json::object({{"path", "scripts/net.js"}, {"rule", "github-token"}})});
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
    testing::write_all(stdfs::path(proj) / "scripts" / "net.js", "const t = '" + std::string("ghp_") + kAlnum36 + "';\n");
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
        if (d.is_directory(ec) && stdfs::exists(d.path() / "factoria.json")) scan_tree(d.path(), d.path().filename().string());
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
