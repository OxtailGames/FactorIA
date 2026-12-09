#include <doctest.h>

#include <algorithm>
#include <cctype>
#include <filesystem>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include <fstream>
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/tooling/api_export.h"
#include "fa/tooling/bundle.h"
#include "fa/tooling/docs.h"
#include "fa/tooling/project_fs.h"
#include "fa_test_paths.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {
struct FsFixture {
    testing::TempDir tmp;
    testing::TempDir outside;
    CommandRegistry reg;
    FsFixture() {
        testing::write_all(tmp.path / "scripts/a.js", "const speed = 300;\nconst jump = 600;\nexport default 1;\n");
        testing::write_all(tmp.path / "dup.txt", "x = 1\nx = 1\n");
        testing::write_all(tmp.path / ".factoria/log.txt", "secret needle");
        testing::write_all(tmp.path / "bin.dat", std::string("needle\0bin", 10));
        testing::write_all(outside.path / "secret.txt", "top secret");
        std::error_code ec;
        stdfs::create_symlink(outside.path, tmp.path / "link", ec);
        register_fs_commands(reg, tmp.str());
    }
};
}  // namespace

TEST_CASE("fs: sandbox rejects escapes with helpful errors") {
    FsFixture f;
    for (const char* bad : {"../x", "scripts/../../x", "/etc/passwd", "C:/Windows/x", "~/x", "a\\..\\..\\x"}) {
        CAPTURE(bad);
        auto r = f.reg.call("fs.read", {{"path", bad}});
        CHECK_FALSE(r.ok);
        auto w = f.reg.call("fs.write", {{"path", bad}, {"content", "x"}});
        CHECK_FALSE(w.ok);
    }
    auto r = f.reg.call("fs.read", {{"path", "../x"}});
    CHECK(r.error["hint"].get<std::string>().size() > 5);
    // Symlink leaving the project
    if (stdfs::is_symlink(f.tmp.path / "link")) {
        CHECK_FALSE(f.reg.call("fs.read", {{"path", "link/secret.txt"}}).ok);
        CHECK_FALSE(f.reg.call("fs.write", {{"path", "link/new.txt"}, {"content", "x"}}).ok);
        CHECK_FALSE(stdfs::exists(f.outside.path / "new.txt"));
    }
    CHECK_FALSE(f.reg.call("fs.delete", {{"path", "."}}).ok);
    CHECK(resolve_project_path(f.tmp.str(), "scripts/a.js").ok());
}

TEST_CASE("resolve_project_path: a thin wrapper over fa::fs::resolve_for_write with the project's own folder") {
    FsFixture f;
    std::error_code ec;
    const stdfs::path root = stdfs::weakly_canonical(f.tmp.path, ec);
    // Relative paths come back canonical, below the folder given at registration (not fs::project_root()).
    CHECK(resolve_project_path(f.tmp.str(), "scripts/a.js").value() == root / "scripts" / "a.js");
    CHECK(resolve_project_path(f.tmp.str(), "scripts\\a.js").value() == root / "scripts" / "a.js");
    CHECK(resolve_project_path(f.tmp.str(), "").value() == root);
    CHECK(resolve_project_path(f.tmp.str(), ".").value() == root);
    CHECK(resolve_project_path(f.tmp.str(), "new/dir/x.txt").value() == root / "new" / "dir" / "x.txt");
    CHECK(resolve_project_path(f.tmp.str(), "scripts/../dup.txt").value() ==
          root / "dup.txt");  // inside: fine since M92.2a
    CHECK_FALSE(stdfs::exists(f.tmp.path / "new"));
    // The tools' own folders are readable and resolvable here: the managed-folder rule is the commands' (check_writable).
    CHECK(resolve_project_path(f.tmp.str(), ".factoria/log.txt").value() == root / ".factoria" / "log.txt");
    // Every absolute or escaping form is refused, with a message and a hint.
    for (const char* bad : {"/etc/passwd", "C:/x", "C:\\x", "C:x", "~", "~/x", "\\\\server\\share\\x", "\\\\?\\C:\\x",
                            "../x", "a/../../x", ".."}) {
        CAPTURE(bad);
        auto r = resolve_project_path(f.tmp.str(), bad);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find(bad) != std::string::npos);
        CHECK_FALSE(r.error().hint.empty());
    }
    CHECK(fs::path_error_code(resolve_project_path(f.tmp.str(), "/etc/passwd").error()) == "absolute_path_denied");
    CHECK(fs::path_error_code(resolve_project_path(f.tmp.str(), "../x").error()) == "path_outside_root");
    // A symlink that leaves the project is refused.
    if (stdfs::is_symlink(f.tmp.path / "link")) {
        auto r = resolve_project_path(f.tmp.str(), "link/secret.txt");
        REQUIRE_FALSE(r.ok());
        CHECK(fs::path_error_code(r.error()) == "path_outside_root");
    } else {
        MESSAGE("symlinks cannot be created here: the link case is skipped");
    }
}

TEST_CASE("fs.write: base64 encoding writes binary files") {
    FsFixture f;
    // 1x1 PNG
    const std::string b64 =
        "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==";
    auto w = f.reg.call("fs.write", {{"path", "sprites/dot.png"}, {"content", b64}, {"encoding", "base64"}});
    REQUIRE(w.ok);
    std::string bytes = testing::read_all(f.tmp.path / "sprites/dot.png");
    CHECK(w.result["bytes"] == bytes.size());
    REQUIRE(bytes.size() > 24);
    CHECK(bytes.substr(1, 3) == "PNG");
    auto be32 = [&](size_t o) {
        return (unsigned char)bytes[o] << 24 | (unsigned char)bytes[o + 1] << 16 | (unsigned char)bytes[o + 2] << 8 |
               (unsigned char)bytes[o + 3];
    };
    CHECK(be32(16) == 1);  // IHDR width
    CHECK(be32(20) == 1);  // IHDR height

    auto bad = f.reg.call("fs.write", {{"path", "sprites/bad.png"}, {"content", "iVBO!Rw0K"}, {"encoding", "base64"}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("character 4") != std::string::npos);
    CHECK(bad.error["hint"].get<std::string>().size() > 5);
    CHECK_FALSE(stdfs::exists(f.tmp.path / "sprites/bad.png"));
    CHECK_FALSE(f.reg.call("fs.write", {{"path", "x.bin"}, {"content", "AA"}, {"encoding", "hex"}}).ok);
}

TEST_CASE("fs: list read write edit delete") {
    FsFixture f;
    auto list = f.reg.call("fs.list", {{"recursive", true}});
    REQUIRE(list.ok);
    bool sawA = false, sawHidden = false;
    for (auto& e : list.result["entries"]) {
        sawA = sawA || e["path"] == "scripts/a.js";
        sawHidden = sawHidden || e["path"].get<std::string>().find(".factoria") == 0;
    }
    CHECK(sawA);
    CHECK_FALSE(sawHidden);

    auto read = f.reg.call("fs.read", {{"path", "scripts/a.js"}, {"startLine", 2}, {"endLine", 2}});
    REQUIRE(read.ok);
    CHECK(read.result["content"] == "const jump = 600;\n");
    CHECK(read.result["totalLines"] == 3);
    CHECK(f.reg.call("fs.read", {{"path", "bin.dat"}}).error["code"] == "binary_file");
    CHECK(f.reg.call("fs.read", {{"path", "missing.js"}}).error["code"] == "not_found");

    auto w = f.reg.call("fs.write", {{"path", "scenes/new.scene.json"}, {"content", "{bad"}});
    REQUIRE(w.ok);
    CHECK(w.result.contains("warning"));
    CHECK(stdfs::exists(f.tmp.path / "scenes/new.scene.json"));
    CHECK_FALSE(
        f.reg.call("fs.write", {{"path", "scenes/new.scene.json"}, {"content", "{}"}, {"overwrite", false}}).ok);
    CHECK_FALSE(f.reg.call("fs.write", {{"path", ".factoria/x"}, {"content", "x"}}).ok);

    // edit: unique, ambiguous, missing
    CHECK(f.reg.call("fs.edit", {{"path", "scripts/a.js"}, {"find", "speed = 300"}, {"replace", "speed = 360"}}).ok);
    CHECK(testing::read_all(f.tmp.path / "scripts/a.js").find("speed = 360") != std::string::npos);
    auto amb = f.reg.call("fs.edit", {{"path", "dup.txt"}, {"find", "x = 1"}, {"replace", "x = 2"}});
    REQUIRE_FALSE(amb.ok);
    CHECK(amb.error["code"] == "ambiguous");
    CHECK(amb.error["message"].get<std::string>().find("lines 1, 2") != std::string::npos);
    CHECK(testing::read_all(f.tmp.path / "dup.txt") == "x = 1\nx = 1\n");
    CHECK(f.reg.call("fs.edit", {{"path", "dup.txt"}, {"find", "x = 1"}, {"replace", "x = 2"}, {"replaceAll", true}})
              .result["replacements"] == 2);
    CHECK(f.reg.call("fs.edit", {{"path", "dup.txt"}, {"find", "nope"}, {"replace", "y"}}).error["code"] == "no_match");

    CHECK_FALSE(f.reg.call("fs.delete", {{"path", "scripts"}}).ok);  // needs recursive
    CHECK(f.reg.call("fs.delete", {{"path", "scripts"}, {"recursive", true}}).ok);
    CHECK_FALSE(stdfs::exists(f.tmp.path / "scripts"));
}

TEST_CASE("fs: factoria.json is shown without the storage secret, and written back with it") {
    FsFixture f;
    const std::string secret = "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90";
    const std::string text = "{\n  \"name\": \"T\",\n  \"storage\": {\n    \"encryptionSecret\": \"" + secret +
                             "\"\n  },\n  \"fixedHz\": 60\n}\n";
    testing::write_all(f.tmp.path / "factoria.json", text);
    CHECK(mask_project_secrets("{\"storage\":{\"encryptionSecret\" :\t\"abc\\\"def\"}}") ==
          "{\"storage\":{\"encryptionSecret\" :\t\"(hidden)\"}}");
    CHECK(mask_project_secrets("{\"encryptionSecret\": \"cut-off-by-a-4000-byte-head") ==
          "{\"encryptionSecret\": \"(hidden)");
    CHECK(mask_project_secrets("{\"a\": 1}") == "{\"a\": 1}");
    auto read = f.reg.call("fs.read", {{"path", "factoria.json"}});
    REQUIRE(read.ok);
    const std::string content = read.result["content"].get<std::string>();
    CHECK(content.find(secret) == std::string::npos);
    CHECK(content.find("\"encryptionSecret\": \"(hidden)\"") != std::string::npos);
    CHECK(content.find("\"fixedHz\": 60") != std::string::npos);
    CHECK(read.result["totalLines"] == 7);  // line numbers agree with the file
    auto sliced = f.reg.call("fs.read", {{"path", "./factoria.json"}, {"startLine", 4}, {"endLine", 4}});
    REQUIRE(sliced.ok);
    CHECK(sliced.result["content"].get<std::string>().find(secret) == std::string::npos);
    auto found = f.reg.call("fs.search", {{"query", "encryptionSecret"}});
    REQUIRE(found.ok);
    REQUIRE(found.result["count"] == 1);
    CHECK(found.result["matches"][0]["text"].get<std::string>().find(secret) == std::string::npos);
    CHECK(f.reg.call("fs.search", {{"query", secret.substr(0, 20)}}).result["count"] == 0);
    // what the client read is what it writes back: the real secret stays
    auto write = f.reg.call("fs.write", {{"path", "factoria.json"}, {"content", content}});
    REQUIRE(write.ok);
    CHECK(testing::read_all(f.tmp.path / "factoria.json") == text);
    // fs.edit matches what fs.read shows: a find that copies the hidden line matches, and an edit that keeps "(hidden)" keeps
    // the real secret
    auto edit = f.reg.call("fs.edit", {{"path", "factoria.json"},
                                       {"find", "\"encryptionSecret\": \"(hidden)\""},
                                       {"replace", "\"encryptionSecret\": \"(hidden)\",\n    \"extra\": 1"}});
    REQUIRE(edit.ok);
    CHECK(testing::read_all(f.tmp.path / "factoria.json")
              .find("\"encryptionSecret\": \"" + secret + "\",\n    \"extra\": 1") != std::string::npos);
    testing::write_all(f.tmp.path / "factoria.json", text);
    CHECK(
        f.reg.call("fs.edit", {{"path", "factoria.json"}, {"find", "\"fixedHz\": 60"}, {"replace", "\"fixedHz\": 30"}})
            .ok);
    CHECK(testing::read_all(f.tmp.path / "factoria.json").find(secret) != std::string::npos);
    // no secret to keep: "(hidden)" as the VALUE of the secret is refused instead of being stored as the secret ...
    testing::write_all(f.tmp.path / "factoria.json", "{\"name\": \"T\"}");
    auto bad = f.reg.call("fs.write", {{"path", "factoria.json"}, {"content", content}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("encryptionSecret") != std::string::npos);
    CHECK(testing::read_all(f.tmp.path / "factoria.json") == "{\"name\": \"T\"}");
    auto badEdit = f.reg.call("fs.edit", {{"path", "factoria.json"},
                                          {"find", "\"name\": \"T\""},
                                          {"replace", "\"storage\": {\"encryptionSecret\": \"(hidden)\"}"}});
    REQUIRE_FALSE(badEdit.ok);
    CHECK(testing::read_all(f.tmp.path / "factoria.json") == "{\"name\": \"T\"}");
    // ... but the words "(hidden)" in a name or a description are just text
    auto words =
        f.reg.call("fs.write", {{"path", "factoria.json"},
                                {"content", "{\"name\": \"(hidden) tale\", \"description\": \"a (hidden) door\"}"}});
    CHECK(words.ok);
    CHECK(testing::read_all(f.tmp.path / "factoria.json").find("a (hidden) door") != std::string::npos);
    CHECK(
        f.reg
            .call("fs.edit", {{"path", "factoria.json"}, {"find", "a (hidden) door"}, {"replace", "a (hidden) window"}})
            .ok);
    // a new real secret is kept as written
    const std::string fresh = "ffffffffffffffffffffffffffffffffffffffff";
    auto set = f.reg.call("fs.write", {{"path", "factoria.json"},
                                       {"content", "{\"storage\": {\"encryptionSecret\": \"" + fresh + "\"}}"}});
    REQUIRE(set.ok);
    CHECK(testing::read_all(f.tmp.path / "factoria.json") ==
          "{\"storage\": {\"encryptionSecret\": \"" + fresh + "\"}}");
    // the copies a checkpoint keeps are masked when read as files
    testing::write_all(f.tmp.path / ".factoria/checkpoints/objects/ab/abcdef",
                       "{\"encryptionSecret\": \"" + fresh + "\"}");
    auto obj = f.reg.call("fs.read", {{"path", ".factoria/checkpoints/objects/ab/abcdef"}});
    REQUIRE(obj.ok);
    CHECK(obj.result["content"].get<std::string>().find(fresh) == std::string::npos);
    // ... and when searched with a path that names one of them (the folder walk skips .factoria, a file path does not)
    auto hit =
        f.reg.call("fs.search", {{"query", "encryptionSecret"}, {"path", ".factoria/checkpoints/objects/ab/abcdef"}});
    REQUIRE(hit.ok);
    CHECK(hit.result["count"] == 1);
    CHECK(hit.result.dump().find(fresh) == std::string::npos);
    // ... whatever the case of the path (macOS and Windows open the same file)
    auto upper = f.reg.call("fs.read", {{"path", ".Factoria/Checkpoints/Objects/ab/abcdef"}});
    if (upper.ok) CHECK(upper.result["content"].get<std::string>().find(fresh) == std::string::npos);
}

#ifndef _WIN32
TEST_CASE(
    "fs.write: an existing factoria.json that cannot be read is not replaced (its hidden secret could not be kept)") {
    FsFixture f;
    const std::string secret = "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90";
    const std::string text = "{\"name\": \"T\", \"storage\": {\"encryptionSecret\": \"" + secret + "\"}}";
    const stdfs::path file = f.tmp.path / "factoria.json";
    testing::write_all(file, text);
    std::error_code ec;
    stdfs::permissions(file, stdfs::perms::none, stdfs::perm_options::replace, ec);
    if (!ec && std::ifstream(file).good()) {  // running as root: the file stays readable, nothing to check
        stdfs::permissions(file, stdfs::perms::owner_read | stdfs::perms::owner_write);
        return;
    }
    auto w =
        f.reg.call("fs.write", {{"path", "factoria.json"},
                                {"content", "{\"name\": \"T\", \"storage\": {\"encryptionSecret\": \"(hidden)\"}}"}});
    stdfs::permissions(file, stdfs::perms::owner_read | stdfs::perms::owner_write);
    REQUIRE_FALSE(w.ok);
    CHECK(w.error["message"].get<std::string>().find("hidden storage secret") != std::string::npos);
    CHECK(testing::read_all(file) == text);  // the real secret is still there
}
#endif

TEST_CASE("fs: search skips binary and .factoria, supports regex") {
    FsFixture f;
    auto r = f.reg.call("fs.search", {{"query", "needle"}});
    REQUIRE(r.ok);
    CHECK(r.result["count"] == 0);  // only in binary + .factoria
    auto s = f.reg.call("fs.search", {{"query", "CONST \\w+ = \\d+"}, {"regex", true}});
    REQUIRE(s.ok);
    CHECK(s.result["count"] == 2);
    CHECK(s.result["matches"][0]["path"] == "scripts/a.js");
    CHECK(s.result["matches"][0]["line"] == 1);
    CHECK(f.reg.call("fs.search", {{"query", "CONST"}, {"caseSensitive", true}}).result["count"] == 0);
    CHECK_FALSE(f.reg.call("fs.search", {{"query", "(["}, {"regex", true}}).ok);
    CHECK(f.reg.call("fs.search", {{"query", "speed"}, {"glob", "**/*.js"}}).result["count"] == 1);
    CHECK(f.reg.call("fs.search", {{"query", "speed"}, {"glob", "*.txt"}}).result["count"] == 0);
}

TEST_CASE(
    "fs: .factoria is managed by the tools, .factoria/tmp is the scratch folder (write, edit, list, search, delete)") {
    FsFixture f;
    // Managed files (screenshots, saves...) cannot be written, edited or deleted, and the error names the allowed place.
    for (const char* managed :
         {".factoria/log.txt", ".factoria/save/slot1.json", ".factoria/screenshots/frame_1.png", ".git/config"}) {
        CAPTURE(managed);
        auto w = f.reg.call("fs.write", {{"path", managed}, {"content", "x"}});
        REQUIRE_FALSE(w.ok);
        CHECK(w.error["hint"].get<std::string>().find(".factoria/tmp/") != std::string::npos);
        CHECK(w.error["message"].get<std::string>().find(managed) != std::string::npos);
        CHECK_FALSE(f.reg.call("fs.edit", {{"path", managed}, {"find", "needle"}, {"replace", "y"}}).ok);
        auto d = f.reg.call("fs.delete", {{"path", managed}});
        REQUIRE_FALSE(d.ok);
        CHECK(d.error["hint"].get<std::string>().find(".factoria/tmp/") != std::string::npos);
    }
    CHECK(testing::read_all(f.tmp.path / ".factoria/log.txt") == "secret needle");  // untouched
    CHECK_FALSE(f.reg.call("fs.delete", {{"path", ".factoria"}, {"recursive", true}}).ok);
    CHECK(stdfs::exists(f.tmp.path / ".factoria/log.txt"));
    CHECK_FALSE(f.reg.call("fs.delete", {{"path", ".factoria/save"}, {"recursive", true}}).ok);

    // The scratch folder may be created, rewritten, listed, searched and deleted with the same commands.
    auto w = f.reg.call("fs.write",
                        {{"path", ".factoria/tmp/gen/base.scene.json"}, {"content", "{\"scratch\": \"needle\"}"}});
    REQUIRE_MESSAGE(w.ok, w.error.dump());
    CHECK(stdfs::exists(f.tmp.path / ".factoria/tmp/gen/base.scene.json"));
    CHECK(
        f.reg.call("fs.edit", {{"path", ".factoria/tmp/gen/base.scene.json"}, {"find", "scratch"}, {"replace", "tmp"}})
            .ok);
    CHECK(testing::read_all(f.tmp.path / ".factoria/tmp/gen/base.scene.json").find("\"tmp\"") != std::string::npos);
    auto list = f.reg.call("fs.list", {{"path", ".factoria/tmp"}, {"recursive", true}});
    REQUIRE(list.ok);
    CHECK(list.result["count"] == 2);  // gen/ and gen/base.scene.json
    CHECK(list.result["entries"][1]["path"] == ".factoria/tmp/gen/base.scene.json");
    auto root = f.reg.call("fs.list", {{"recursive", true}});  // the project listing still hides .factoria
    for (auto& e : root.result["entries"]) CHECK(e["path"].get<std::string>().find(".factoria") == std::string::npos);
    CHECK(f.reg.call("fs.search", {{"query", "needle"}, {"path", ".factoria/tmp"}}).result["count"] == 1);
    CHECK(f.reg.call("fs.search", {{"query", "needle"}}).result["count"] ==
          0);  // not found from the root: hidden there
    CHECK(f.reg.call("fs.delete", {{"path", ".factoria/tmp/gen/base.scene.json"}}).ok);
    CHECK_FALSE(stdfs::exists(f.tmp.path / ".factoria/tmp/gen/base.scene.json"));
    CHECK(f.reg.call("fs.delete", {{"path", ".factoria/tmp"}, {"recursive", true}}).ok);
    CHECK_FALSE(stdfs::exists(f.tmp.path / ".factoria/tmp"));
    CHECK(stdfs::exists(f.tmp.path / ".factoria/log.txt"));  // the rest of .factoria is still there

    // The descriptions say so, because they are what AIs read.
    for (const char* name : {"fs.write", "fs.edit", "fs.delete"}) {
        const CommandInfo* info = f.reg.info(name);
        REQUIRE(info != nullptr);
        CHECK_MESSAGE(info->description.find(".factoria/tmp") != std::string::npos, name);
    }
}

TEST_CASE("docs: list, read and search the bundled documentation") {
    auto docs = list_docs();
    REQUIRE_FALSE(docs.empty());
    bool notEmbedded = false, script = false;
    for (auto& d : docs) {
        notEmbedded = notEmbedded || d.name == "architecture" || d.name == "building" || d.name == "components";
        script = script || d.name == "scripting";
        CHECK(d.path.rfind("docs/", 0) == 0);
    }
    CHECK_FALSE(notEmbedded);  // docs/design/ and the generated COMPONENTS.md stay out of the binary
    CHECK(script);
    for (const char* repoOnly : {"architecture", "building"}) {  // each one on its own: a name that is not a doc
        auto missing = read_doc(repoOnly);
        CHECK_MESSAGE(!missing.ok(), repoOnly << " is in docs/design/, not embedded");
        if (missing.ok()) continue;  // the did_you_mean tail: the name, then the real names (no close one to suggest)
        const std::string& msg = missing.error().message;
        CHECK_MESSAGE(msg.find(std::string("No document named '") + repoOnly + "'") == 0, repoOnly << ": " << msg);
        CHECK_MESSAGE(msg.find("Valid: ") != std::string::npos, repoOnly << ": " << msg);
    }

    auto r = read_doc("scripting");
    REQUIRE(r.ok());
    CHECK(r->find("Behaviour") != std::string::npos);
    CHECK(read_doc("docs/SCRIPTING.md").ok());
    CHECK(read_doc("SCRIPTING.md").ok());
    auto bad = read_doc("scriptng");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("scripting") != std::string::npos);

    auto hits = search_docs("fixed step deterministic headless");
    REQUIRE_FALSE(hits.empty());
    CHECK_FALSE(hits[0].snippet.empty());
    CHECK(hits[0].line > 0);
    auto hits2 = search_docs("onTriggerEnter");
    REQUIRE_FALSE(hits2.empty());
    // Ranking depends on doc content; only require the reference doc to be among the hits.
    bool scriptingHit = false;
    for (const auto& h : hits2) scriptingHit = scriptingHit || h.doc == "scripting";
    CHECK(scriptingHit);
    CHECK(search_docs("zzzqqqxxx").empty());
    CHECK(search_docs("").empty());
}

TEST_CASE("docs: search puts each doc's best section first, so the top is not one guide") {
    const auto hits = search_docs("onTriggerEnter", 100);
    std::set<std::string> docs;
    for (const auto& h : hits) docs.insert(h.doc);
    REQUIRE(docs.size() >= 3);
    std::set<std::string> top;
    for (size_t i = 0; i < docs.size(); ++i)
        CHECK(top.insert(hits[i].doc).second);  // the first N hits: N distinct docs
    for (size_t i = 1; i < docs.size(); ++i) CHECK(hits[i - 1].score >= hits[i].score);
}

TEST_CASE("docs: every embedded doc has a manifest entry (summary, audience) and every entry names a doc") {
    // The manifest is the table in manifest(), tools/common/src/docs.cpp.
    std::set<std::string> embedded;
    for (const auto& d : list_docs()) {
        embedded.insert(d.name);
        CHECK_MESSAGE(!d.summary.empty(),
                      "docs/" << d.path << " has no entry in the manifest of tools/common/src/docs.cpp: add {\""
                              << d.name << "\", \"<one sentence, at most 120 chars>\", {kGameAi, kUser, kEngineDev}}.");
        CHECK_MESSAGE(!d.audience.empty(), d.name << " needs at least one audience");
    }
    std::set<std::string> seen;
    for (const auto& e : doc_manifest()) {
        CHECK_MESSAGE(embedded.count(e.name) == 1,
                      "the manifest of tools/common/src/docs.cpp names '"
                          << e.name << "' but no embedded doc has that name: remove or rename the entry.");
        CHECK_MESSAGE(seen.insert(e.name).second, "'" << e.name << "' appears twice in the manifest");
        CHECK_MESSAGE(e.summary.size() <= 120,
                      e.name << ": summary is " << e.summary.size() << " chars, keep it to 120");
        CHECK_MESSAGE((!e.summary.empty() && e.summary.back() == '.'),
                      e.name << ": the summary is one sentence ending in a full stop");
        for (const auto& a : e.audience)
            CHECK_MESSAGE((a == "gameAi" || a == "user" || a == "engineDev"), e.name << ": unknown audience " << a);
    }
}

TEST_CASE("docs.list: summary and audience per doc, audience filter") {
    CommandRegistry reg;
    register_docs_commands(reg);
    auto all = reg.call("docs.list");
    REQUIRE(all.ok);
    for (const auto& d : all.result["docs"]) {
        CHECK_MESSAGE(!d["summary"].get<std::string>().empty(), d["name"].get<std::string>());
        CHECK(d["audience"].is_array());
    }
    auto game = reg.call("docs.list", {{"audience", "gameAi"}});
    REQUIRE(game.ok);
    CHECK(game.result["docs"].size() > 0);
    CHECK(game.result["docs"].size() < all.result["docs"].size());
    std::set<std::string> names;
    for (const auto& d : game.result["docs"]) {
        names.insert(d["name"].get<std::string>());
        CHECK(std::find(d["audience"].begin(), d["audience"].end(), "gameAi") != d["audience"].end());
    }
    CHECK(names.count("ai-guide") == 1);
    CHECK(names.count("editor") == 0);
    CHECK(names.count("menu-kit") == 1);  // the kit's files are listed by name
    auto dev = reg.call("docs.list", {{"audience", "engineDev"}});
    REQUIRE(dev.ok);
    bool editor = false;
    for (const auto& d : dev.result["docs"]) editor = editor || d["name"] == "editor";
    CHECK(editor);
    auto bad = reg.call("docs.list", {{"audience", "gameai"}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error.dump().find("gameAi") != std::string::npos);  // did you mean
}

TEST_CASE("docs: commands") {
    CommandRegistry reg;
    register_docs_commands(reg);
    register_api_export_commands(reg);
    auto list = reg.call("docs.list");
    REQUIRE(list.ok);
    CHECK(list.result["docs"].size() >= 2);
    int components = 0;
    for (const auto& d : list.result["docs"]) components += d["name"] == "components" ? 1 : 0;
    CHECK(components == 0);  // not a page: docs.components serves it per component
    auto read = reg.call("docs.read", {{"name", "editor"}, {"maxLines", 5}});
    REQUIRE(read.ok);
    CHECK(read.result["truncated"] == true);
    CHECK(read.result["endLine"] == 5);
    CHECK_FALSE(reg.call("docs.read", {{"name", "nope-nope"}}).ok);
    auto search = reg.call("docs.search", {{"query", "ENGINE_FEEDBACK"}});
    REQUIRE(search.ok);
    CHECK(search.result["count"] >= 1);
    auto cmds = reg.call("docs.commands");
    REQUIRE(cmds.ok);
    CHECK(cmds.result["markdown"].get<std::string>().find("docs.search") != std::string::npos);
}

TEST_CASE("api export: the argument table shows what a path argument is used for (x-fa-path)") {
    CommandRegistry reg;
    CommandInfo info;
    info.name = "t.paths";
    info.summary = "Reads one file and writes another.";
    info.inputSchema = Json::parse(R"({"type":"object","properties":{
        "src":{"type":"string","x-fa-path":"read","description":"Input."},
        "out":{"type":"string","x-fa-path":"write","description":"Output."},
        "name":{"type":"string","description":"Not a path."}}})");
    reg.add(info, [](const Json&) { return Json::object(); });
    const std::string md = export_commands_markdown(reg);
    CHECK(md.find("| `src` | string | no | Input. Path the command reads. |") != std::string::npos);
    CHECK(md.find("| `out` | string | no | Output. Path the command writes; the write rules apply (docs/CLI.md, "
                  "\"Paths\"). |") != std::string::npos);
    CHECK(md.find("| `name` | string | no | Not a path. |") != std::string::npos);
}

TEST_CASE("api export: markdown for components and commands") {
    std::string comps = export_components_markdown();
    CHECK(comps.find("# Components reference") != std::string::npos);
    CHECK(comps.find("Sprite") != std::string::npos);
    CHECK(comps.find("enum: orthographic \\| perspective") != std::string::npos);  // the bar is escaped once...
    CHECK(comps.find("\\\\|") == std::string::npos);                               // ...never twice
    CHECK(comps.find("Range 3..64.") != std::string::npos);  // Shape2D.sides: an int range has no ".0"
    CHECK(comps.find("3.0..64.0") == std::string::npos);
    CommandRegistry reg;
    register_docs_commands(reg);
    std::string md = export_commands_markdown(reg);
    CHECK(md.find("### `docs.read`") != std::string::npos);
    CHECK(md.find("| `name` |") != std::string::npos);
    CHECK(export_commands_json(reg).size() == 3);
    // Every command page has a Capabilities line: the docs.* declare theirs, a command that does not says so.
    CHECK(md.find("Capabilities: read") != std::string::npos);
    CHECK(md.find("Capabilities: not declared yet") == std::string::npos);
    CommandInfo undeclared;
    undeclared.name = "t.undeclared";
    undeclared.summary = "Declares nothing.";
    undeclared.inputSchema = Json::parse(R"({"type":"object","properties":{}})");
    reg.add(undeclared, [](const Json&) { return Json::object(); });
    CHECK(export_commands_markdown(reg).find("Capabilities: not declared yet") != std::string::npos);
    CommandInfo spendy;
    spendy.name = "t.spendy";
    spendy.summary = "Calls a paid API.";
    spendy.inputSchema = Json::parse(R"({"type":"object","properties":{}})");
    reg.add(spendy, [](const Json&) { return Json::object(); });
    reg.declare_capabilities("t.spendy", CapabilitySet{Capability::Read, Capability::Network, Capability::Spend});
    md = export_commands_markdown(reg);
    CHECK(md.find("Capabilities: read, network, spend") != std::string::npos);
    for (const Json& c : export_commands_json(reg))
        if (c["name"] == "t.spendy") {
            CHECK(c["capabilities"] == Json::parse(R"(["read","network","spend"])"));
            CHECK(c["capabilitiesDeclared"] == true);
        }
}

TEST_CASE("docs.read: the default result fits an MCP tool result, a cut read ends with contents and the call that "
          "continues") {
    CommandRegistry reg;
    register_docs_commands(reg);
    register_api_export_commands(reg);
    for (const char* doc : {"ai-guide-tools", "licenses"}) {
        CAPTURE(doc);
        auto r = reg.call("docs.read", {{"name", doc}});
        REQUIRE(r.ok);
        CHECK(r.result.dump().size() < 70000);  // far under 25k tokens
        REQUIRE(r.result["truncated"] == true);
        CHECK(r.result["content"].get<std::string>().size() <= 40000);
        const std::string contents = r.result["contents"].get<std::string>();
        if (std::string(doc) != "licenses")
            CHECK(contents.find("(line ") != std::string::npos);  // that page has no headings
        CHECK(contents.size() <= 8000);
        CHECK(r.result["next"].get<std::string>().find("docs.read") != std::string::npos);
        // Continuing with nextStartLine leaves no gap and no overlap.
        auto more = reg.call("docs.read", {{"name", doc}, {"startLine", r.result["nextStartLine"]}});
        REQUIRE(more.ok);
        CHECK(more.result["startLine"] == r.result["endLine"].get<long>() + 1);
    }
    // maxBytes is respected (down to one line at least).
    auto small = reg.call("docs.read", {{"name", "ai-guide"}, {"maxBytes", 2000}});
    REQUIRE(small.ok);
    CHECK(small.result["content"].get<std::string>().size() <= 2000);
    // A small page is returned whole, with no contents.
    auto whole = reg.call("docs.read", {{"name", "ai-guide"}, {"startLine", 10}, {"maxLines", 3}});
    REQUIRE(whole.ok);
    CHECK(whole.result["endLine"] == 12);
}

TEST_CASE("docs.read: a section is read by heading, exact title first, several matches are listed") {
    CommandRegistry reg;
    register_docs_commands(reg);
    auto r = reg.call("docs.read", {{"name", "ai-guide"}, {"heading", "9.1 platformer character"}});
    REQUIRE(r.ok);
    const std::string content = r.result["content"].get<std::string>();
    CHECK(content.rfind("### 9.1 Platformer character", 0) == 0);
    CHECK(content.find("9.2 Top-down movement") == std::string::npos);  // stops at the next heading of its level
    CHECK(r.result["truncated"] == false);
    auto partial = reg.call("docs.read", {{"name", "ai-guide"}, {"heading", "Top-down movement"}});
    REQUIRE(partial.ok);
    CHECK(partial.result["heading"] == "9.2 Top-down movement");
    auto many = reg.call("docs.read", {{"name", "ai-guide"}, {"heading", "9."}});
    REQUIRE_FALSE(many.ok);
    CHECK(many.error["message"].get<std::string>().find("matches") != std::string::npos);
    auto none = reg.call("docs.read", {{"name", "ai-guide"}, {"heading", "Platformr character"}});
    REQUIRE_FALSE(none.ok);
    CHECK(none.error["message"].get<std::string>().find("Did you mean") != std::string::npos);
}

// docs/AI_GUIDE.md starts with "## Index": a short list of every section, read alone with heading "Index" (AGENTS.md and the
// make-game prompt send agents there first). It must stay small and complete: the guide is an entry page plus pages
// (docs/ai-guide/), so the headings are those of the whole family and an entry names its page in a trailing `[page]`.
// The Index is 6386 bytes today; 6.5 KB (an agent reads it first). Lowered on purpose from 7 KB: the index is read by every
// agent on every task, so a new entry past the limit must shorten another one, not raise the limit.
constexpr size_t kIndexLimit = 6656;

TEST_CASE("ai-guide: the Index at the top is under 6.5 KB and lists exactly the ## and ### headings of the guide") {
    std::string text = testing::read_all(stdfs::path(FA_REPO_ROOT) / "docs" / "AI_GUIDE.md");
    text.erase(std::remove(text.begin(), text.end(), '\r'), text.end());
    {
        std::vector<stdfs::path> pages;
        for (const auto& de : stdfs::directory_iterator(stdfs::path(FA_REPO_ROOT) / "docs" / "ai-guide"))
            if (de.path().extension() == ".md") pages.push_back(de.path());
        std::sort(pages.begin(), pages.end());
        for (const stdfs::path& pg : pages) {
            std::string more = testing::read_all(pg);
            more.erase(std::remove(more.begin(), more.end(), '\r'), more.end());
            text += "\n" + more;  // after the Index: only the headings count
        }
    }
    REQUIRE_FALSE(text.empty());
    std::set<std::string> headings;
    std::set<std::string> listed;
    bool inFence = false;
    bool inIndex = false;
    size_t indexEnd = std::string::npos;
    size_t pos = 0;
    while (pos < text.size()) {
        size_t nl = text.find('\n', pos);
        if (nl == std::string::npos) nl = text.size();
        const std::string line = text.substr(pos, nl - pos);
        if (line.rfind("```", 0) == 0) inFence = !inFence;
        if (!inFence && (line.rfind("## ", 0) == 0 || line.rfind("### ", 0) == 0)) {
            const std::string title = line.substr(line.find(' ') + 1);
            if (inIndex && line.rfind("## ", 0) == 0) {
                inIndex = false;
                indexEnd = pos;
            }
            if (title == "Index")
                inIndex = true;
            else
                headings.insert(title);
        } else if (inIndex && line.rfind("- ", 0) == 0 && line.rfind("- [", 0) != 0) {
            const size_t sep = line.find(" -- ");
            std::string entry = sep == std::string::npos ? line.substr(2) : line.substr(2, sep - 2);
            const size_t br = entry.rfind(" [");
            if (sep == std::string::npos && br != std::string::npos && entry.back() == ']') entry.resize(br);
            listed.insert(entry);
        }
        pos = nl + 1;
    }
    REQUIRE_MESSAGE(indexEnd != std::string::npos,
                    "docs/AI_GUIDE.md needs a `## Index` section near the top, followed by the numbered sections.");
    CHECK_MESSAGE(indexEnd < kIndexLimit, "The start of docs/AI_GUIDE.md up to the end of `## Index` is "
                                              << indexEnd << " bytes; keep it under " << kIndexLimit
                                              << " (shorten the notes of the index): an agent reads it first.");
    std::string problems;
    for (const std::string& h : headings)
        if (!listed.count(h))
            problems += "  missing from the index: \"" + h + "\" -> add the line `- " + h +
                        " -- <what it holds>` in heading order\n";
    for (const std::string& l : listed)
        if (!headings.count(l))
            problems +=
                "  stale index line: \"" + l +
                "\" is no heading of the guide -> fix or remove it (entries are `- <exact heading title> -- note`)\n";
    CHECK_MESSAGE(problems.empty(), "The `## Index` of docs/AI_GUIDE.md does not match its ## and ### headings:\n"
                                        << problems);

    CommandRegistry reg;
    register_docs_commands(reg);
    auto r = reg.call("docs.read", {{"name", "ai-guide"}, {"heading", "Index"}});
    REQUIRE(r.ok);
    CHECK(r.result["heading"] == "Index");
    CHECK(r.result["truncated"] == false);
    const std::string content = r.result["content"].get<std::string>();
    CHECK(content.rfind("## Index", 0) == 0);
    CHECK(content.find("## 1. Mental model") == std::string::npos);
    CHECK(content.find("14. Where to read more") != std::string::npos);
    CHECK(content.size() < kIndexLimit);
}

TEST_CASE("docs.components and docs.commands: the default lists names, name gives one in full, filter narrows, full is "
          "everything") {
    CommandRegistry reg;
    register_docs_commands(reg);
    register_api_export_commands(reg);
    auto list = reg.call("docs.components");
    REQUIRE(list.ok);
    const std::string md = list.result["markdown"].get<std::string>();
    CHECK(md.size() < 40000);
    CHECK(md.find("- `Sprite`: ") != std::string::npos);
    CHECK(md.find("docs.components {\"name\":") != std::string::npos);
    auto one = reg.call("docs.components", {{"name", "sprite"}});
    REQUIRE(one.ok);
    CHECK(one.result["markdown"].get<std::string>().find("| Field | Type | Default | Description |") !=
          std::string::npos);
    auto bad = reg.call("docs.components", {{"name", "Spritee"}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("Did you mean 'Sprite'") != std::string::npos);
    auto filtered = reg.call("docs.components", {{"filter", "sprite"}});
    REQUIRE(filtered.ok);
    CHECK(filtered.result["markdown"].get<std::string>().size() < md.size());
    auto full = reg.call("docs.components", {{"full", true}});
    REQUIRE(full.ok);
    CHECK(full.result["markdown"].get<std::string>().size() < 45000);  // one page, not everything
    CHECK(full.result.contains("nextCursor"));
    auto json = reg.call("docs.components", {{"format", "json"}});
    REQUIRE(json.ok);
    CHECK(json.result.dump().size() < 40000);

    auto cmds = reg.call("docs.commands");
    REQUIRE(cmds.ok);
    CHECK(cmds.result["markdown"].get<std::string>().size() < 40000);
    auto cmd = reg.call("docs.commands", {{"name", "docs.read"}});
    REQUIRE(cmd.ok);
    CHECK(cmd.result["markdown"].get<std::string>().find("| `maxBytes` |") != std::string::npos);
    CHECK_FALSE(reg.call("docs.commands", {{"name", "docs.reed"}}).ok);
}

// full:true pages: whole entries up to maxBytes, nextCursor until the last page; walking the pages returns the unpaged set once.
TEST_CASE("docs.components and docs.commands: full pages with a cursor, in json and markdown, with filter, and reject "
          "a stale cursor") {
    CommandRegistry reg;
    register_docs_commands(reg);
    register_api_export_commands(reg);
    struct Kind {
        const char* tool;
        const char* key;
        bool hasFields;
    };
    for (const Kind k : {Kind{"docs.components", "components", true}, Kind{"docs.commands", "commands", false}}) {
        // The names, from the summary list with the biggest page.
        auto all = reg.call(k.tool, {{"format", "json"}, {"maxBytes", 90000}});
        REQUIRE(all.ok);
        std::vector<std::string> expected;
        for (const Json& e : all.result[k.key]) expected.push_back(e["name"].get<std::string>());
        REQUIRE_FALSE(all.result.contains("nextCursor"));
        CHECK(all.result["total"].get<size_t>() == expected.size());

        for (const char* format : {"json", "markdown"}) {
            std::vector<std::string> seen;
            size_t markdownEntries = 0;
            std::string cursor;
            int pages = 0;
            do {
                Json args = {{"full", true}, {"format", format}, {"maxBytes", 3000}};
                if (!cursor.empty()) args["cursor"] = cursor;
                auto r = reg.call(k.tool, args);
                REQUIRE_MESSAGE(r.ok, r.error.dump());
                CHECK(r.result["total"].get<size_t>() == expected.size());
                const size_t returned = r.result["returned"].get<size_t>();
                CHECK(returned >= 1);
                if (std::string(format) == "json") {
                    CHECK(r.result[k.key].size() == returned);
                    for (const Json& e : r.result[k.key]) {
                        seen.push_back(e["name"].get<std::string>());
                        CHECK(e.contains("fields") == k.hasFields);
                    }
                } else {
                    const std::string md = r.result["markdown"].get<std::string>();
                    markdownEntries += returned;
                    CHECK(md.find("### ") != std::string::npos);
                }
                cursor = r.result.contains("nextCursor") ? r.result["nextCursor"].get<std::string>() : "";
                ++pages;
            } while (!cursor.empty() && pages < 2000);
            CHECK(pages >= 2);
            if (std::string(format) == "json")
                CHECK(seen == expected);
            else
                CHECK(markdownEntries == expected.size());
        }

        // Same call, same page.
        auto a = reg.call(k.tool, {{"full", true}, {"maxBytes", 5000}});
        auto b = reg.call(k.tool, {{"full", true}, {"maxBytes", 5000}});
        CHECK(a.result == b.result);

        // maxBytes: the schema (1000..90000, like docs.read) rejects the rest of the range when called through the registry; the
        // handler clamps anyway (a huge or negative number must not wrap), which a handler called directly shows.
        for (const auto& [wanted, shown] : {std::pair<double, const char*>{1000, "1000"}, {90000, "90000"}}) {
            auto r = reg.call(k.tool, {{"full", true}, {"maxBytes", wanted}});
            REQUIRE(r.ok);
            CHECK(r.result["markdown"].get<std::string>().find(std::string("at most ") + shown + " bytes") !=
                  std::string::npos);
        }
        CHECK_FALSE(reg.call(k.tool, {{"full", true}, {"maxBytes", 1}}).ok);
        CHECK_FALSE(reg.call(k.tool, {{"full", true}, {"maxBytes", 1e30}}).ok);

        // A bad cursor teaches and never restarts.
        auto bad = reg.call(k.tool, {{"full", true}, {"cursor", "NoSuchEntry"}});
        REQUIRE_FALSE(bad.ok);
        CHECK(bad.error["message"].get<std::string>().find("NoSuchEntry") != std::string::npos);
        CHECK(bad.error["hint"].get<std::string>().find("without cursor") != std::string::npos);
    }

    // filter + cursor: the cursor pages within the filtered set, and is stale outside it.
    auto f1 = reg.call("docs.commands", {{"filter", "docs"}, {"full", true}, {"format", "json"}, {"maxBytes", 1000}});
    REQUIRE(f1.ok);
    REQUIRE(f1.result.contains("nextCursor"));
    const size_t total = f1.result["total"].get<size_t>();
    size_t count = f1.result["returned"].get<size_t>();
    std::string cursor = f1.result["nextCursor"].get<std::string>();
    while (!cursor.empty()) {
        auto r =
            reg.call("docs.commands",
                     {{"filter", "docs"}, {"full", true}, {"format", "json"}, {"maxBytes", 1000}, {"cursor", cursor}});
        REQUIRE(r.ok);
        count += r.result["returned"].get<size_t>();
        cursor = r.result.contains("nextCursor") ? r.result["nextCursor"].get<std::string>() : "";
    }
    CHECK(count == total);
    CHECK_FALSE(reg.call("docs.commands", {{"filter", "docs"}, {"cursor", "game.step"}}).ok);
}

// maxBytes bounds the serialized result: entries plus the header, next/nextCursor and the JSON escaping of the markdown.
TEST_CASE("docs.components and docs.commands: a page stays under maxBytes counted on the serialized result") {
    CommandRegistry reg;
    register_docs_commands(reg);
    register_api_export_commands(reg);
    for (const char* tool : {"docs.components", "docs.commands"})
        for (const char* format : {"markdown", "json"})
            for (const bool full : {false, true})
                for (const int maxBytes : {4000, 12000, 40000}) {
                    std::string cursor;
                    int pages = 0;
                    do {
                        Json args = {{"full", full}, {"format", format}, {"maxBytes", maxBytes}};
                        if (!cursor.empty()) args["cursor"] = cursor;
                        auto r = reg.call(tool, args);
                        REQUIRE_MESSAGE(r.ok, r.error.dump());
                        // A page may pass maxBytes only when it holds a single (huge) entry.
                        if (r.result["returned"].get<size_t>() > 1)
                            CHECK_MESSAGE(r.result.dump().size() <= size_t(maxBytes),
                                          tool << " " << format << " full=" << full << " maxBytes=" << maxBytes << ": "
                                               << r.result.dump().size());
                        cursor = r.result.contains("nextCursor") ? r.result["nextCursor"].get<std::string>() : "";
                    } while (!cursor.empty() && ++pages < 3000);
                }
}

TEST_CASE("docs.components and docs.commands: cursor with name is refused; full markdown starts with the reference's "
          "preamble") {
    CommandRegistry reg;
    register_docs_commands(reg);
    register_api_export_commands(reg);
    for (const std::string tool : {"docs.components", "docs.commands"}) {
        const bool commands = tool == "docs.commands";
        auto first = reg.call(tool, {{"full", true}, {"maxBytes", 3000}});
        REQUIRE(first.ok);
        REQUIRE(first.result.contains("nextCursor"));
        auto both =
            reg.call(tool, {{"name", commands ? "game.step" : "Sprite"}, {"cursor", first.result["nextCursor"]}});
        REQUIRE_FALSE(both.ok);
        CHECK(both.error["message"].get<std::string>().find("cannot be used together") != std::string::npos);
        CHECK(both.error["hint"].get<std::string>().find("Drop 'cursor'") != std::string::npos);
        // The preamble is on the first full page only, never on the next one or on the list.
        auto second = reg.call(tool, {{"full", true}, {"maxBytes", 3000}, {"cursor", first.result["nextCursor"]}});
        REQUIRE(second.ok);
        const std::string needle = commands ? "an MCP tool (dots become underscores)" : "Version marks:";
        CHECK(first.result["markdown"].get<std::string>().find(needle) != std::string::npos);
        CHECK(second.result["markdown"].get<std::string>().find(needle) == std::string::npos);
        auto list = reg.call(tool);
        REQUIRE(list.ok);
        CHECK(list.result.dump().find(needle) == std::string::npos);
    }
}

TEST_CASE("docs.list: the pages FINISHING links (mcp, legal, publishing) are for the AI that makes the game too") {
    CommandRegistry reg;
    register_docs_commands(reg);
    auto game = reg.call("docs.list", {{"audience", "gameAi"}});
    REQUIRE(game.ok);
    std::set<std::string> names;
    for (const auto& d : game.result["docs"]) names.insert(d["name"].get<std::string>());
    for (const char* n : {"mcp", "legal", "publishing"}) CHECK_MESSAGE(names.count(n) == 1, n);
}

TEST_CASE("docs.read components: no 1.8 MB page, a pointer to docs.components instead") {
    CommandRegistry reg;
    register_docs_commands(reg);
    register_api_export_commands(reg);
    for (const char* name : {"components", "COMPONENTS.md", "docs/COMPONENTS.md", "factoria://docs/components"}) {
        CAPTURE(name);
        auto r = reg.call("docs.read", {{"name", name}});
        REQUIRE_FALSE(r.ok);
        const std::string error = r.error.dump();
        CHECK(error.find("docs.components") != std::string::npos);
        CHECK(error.find("Sprite") != std::string::npos);
    }
    CHECK(read_doc("components").error().hint.find("docs.components") != std::string::npos);
    // The pointer works: one component by name.
    auto sprite = reg.call("docs.components", {{"name", "Sprite"}});
    REQUIRE(sprite.ok);
}

TEST_CASE("docs: the menu kit is served from the embedded kit, not copied into MENUS.md") {
    auto listing = read_doc("menu-kit");
    REQUIRE(listing.ok());
    CHECK(listing->find("`kit.json`") != std::string::npos);
    CHECK(listing->find("`scripts/settings.js`") != std::string::npos);
    auto settings = read_doc("menu-kit/scripts/settings.js");
    REQUIRE(settings.ok());
    CHECK(*settings == *bundled_read("templates/menus/scripts/settings.js"));
    CHECK(read_doc("factoria://docs/menu-kit/kit.json").ok());
    auto bad = read_doc("menu-kit/scripts/setings.js");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("scripts/settings.js") != std::string::npos);  // did you mean
    CHECK_FALSE(read_doc("menu-kitten").ok());
    // docs.list names the kit's folder and the sum of its files, not an empty path and 0 bytes
    CommandRegistry listReg;
    register_docs_commands(listReg);
    auto listed = listReg.call("docs.list", {{"audience", "gameAi"}});
    REQUIRE(listed.ok);
    long expectedBytes = 0;
    for (const std::string& f : bundled_list("templates/menus/")) expectedBytes += long(bundled_read(f)->size());
    bool foundKit = false;
    for (const auto& d : listed.result["docs"])
        if (d["name"] == "menu-kit") {
            foundKit = true;
            CHECK(d["path"] == "templates/menus/");
            CHECK(d["bytes"].get<long>() == expectedBytes);
            CHECK(expectedBytes > 0);
        }
    CHECK(foundKit);

    CommandRegistry reg;
    register_docs_commands(reg);
    auto r = reg.call("docs.read", {{"name", "menu-kit/scripts/ui/options.js"}, {"maxLines", 5}});
    REQUIRE(r.ok);
    CHECK(r.result["truncated"] == true);
    // MENUS.md keeps the recipes: it prints no file of the kit.
    auto menus = read_doc("menus");
    REQUIRE(menus.ok());
    CHECK(menus->size() < 100000);
    CHECK(menus->find("```js scripts/settings.js") == std::string::npos);
    CHECK(menus->find("menu-kit") != std::string::npos);
}

namespace {
// A small split doc: docs/BIG.md (entry page) with two pages in docs/big/, and a doc that is not split.
struct DocFamilyFixture {
    std::map<std::string, std::string> files;
    DocFiles source;
    explicit DocFamilyFixture(bool linkSecondPage = true) {
        files["docs/BIG.md"] =
            "# Big\n\nIndex:\n\n- [Input](big/BIG_INPUT.md): keys\n" +
            std::string(linkSecondPage ? "- [Audio](big/BIG_AUDIO.md): sound\n" : "") +
            "\n## Essentials\n\nText.\n\n## Keyboard shortcuts (summary)\n\nshort\n\n## Both\n\nentry both\n";
        files["docs/big/BIG_INPUT.md"] = "# Big input\n\n## Keyboard\n\nkeys\n\n### Repeat\n\nrepeat\n\n## "
                                         "Shared\n\nin input\n\n## Both\n\ninput both\n\n## Mixer settings\n\nknobs\n";
        files["docs/big/BIG_AUDIO.md"] =
            "# Big audio\n\n## Mixer\n\nbus\n\n## Shared\n\nin audio\n\n## Both\n\naudio both\n";
        files["docs/SMALL.md"] = "# Small\n\n## Only\n\nx\n";
        source.list = [this](std::string_view) {
            std::vector<std::string> out;
            for (const auto& [k, v] : files) out.push_back(k);
            return out;
        };
        source.read = [this](std::string_view p) -> std::optional<std::string> {
            auto it = files.find(std::string(p));
            if (it == files.end()) return std::nullopt;
            return it->second;
        };
        set_doc_files_for_tests(&source);
    }
    ~DocFamilyFixture() { set_doc_files_for_tests(nullptr); }
};
}  // namespace

TEST_CASE("docs: a split doc's heading is served from the page that has it, and the entry page lists its pages") {
    DocFamilyFixture f;
    CommandRegistry reg;
    register_docs_commands(reg);

    bool sawPage = false, sawEntry = false;
    for (const auto& d : list_docs()) {
        if (d.name == "big-input") sawPage = d.family == "big";
        if (d.name == "big") sawEntry = d.family.empty();
    }
    CHECK(sawPage);
    CHECK(sawEntry);
    auto list = reg.call("docs.list", Json::object());
    REQUIRE(list.ok);
    bool listed = false;
    for (const auto& d : list.result["docs"])
        if (d["name"] == "big-input") listed = d.value("family", "") == "big";
    CHECK(listed);

    // A partial title on the entry page does not hide an exact title on a page.
    auto exactPage = reg.call("docs.read", {{"name", "big"}, {"heading", "Keyboard"}});
    REQUIRE(exactPage.ok);
    CHECK(exactPage.result["page"] == "big-input");
    CHECK(exactPage.result["heading"] == "Keyboard");
    // An exact title on the entry page and on pages: the entry page wins and says where the others are.
    auto both = reg.call("docs.read", {{"name", "big"}, {"heading", "Both"}});
    REQUIRE(both.ok);
    CHECK_FALSE(both.result.contains("page"));
    CHECK(both.result["content"].get<std::string>().find("entry both") != std::string::npos);
    REQUIRE(both.result["alsoOnPages"].size() == 2);
    CHECK(both.result["note"].get<std::string>().find("longer version") != std::string::npos);
    // A partial match in the entry page and in a page: ambiguous, the entry page is listed.
    auto partials = reg.call("docs.read", {{"name", "big"}, {"heading", "settings"}});
    REQUIRE(partials.ok);  // only one place: the input page
    CHECK(partials.result["page"] == "big-input");
    auto twoPlaces = reg.call("docs.read", {{"name", "big"}, {"heading", "shortcuts"}});
    REQUIRE(twoPlaces.ok);  // only the entry page
    CHECK_FALSE(twoPlaces.result.contains("page"));

    // A heading of the entry page itself: no page field.
    auto own = reg.call("docs.read", {{"name", "big"}, {"heading", "Essentials"}});
    REQUIRE(own.ok);
    CHECK_FALSE(own.result.contains("page"));
    CHECK(own.result["name"] == "big");

    // An old reference: the heading is on a page.
    auto r = reg.call("docs.read", {{"name", "big"}, {"heading", "Keyboard"}});
    REQUIRE(r.ok);
    CHECK(r.result["page"] == "big-input");
    CHECK(r.result["name"] == "big-input");
    CHECK(r.result["requestedName"] == "big");
    CHECK(r.result["note"].get<std::string>().find("this section is on page `big-input`") != std::string::npos);
    CHECK(r.result["content"].get<std::string>().find("keys") != std::string::npos);
    CHECK(r.result["heading"] == "Keyboard");
    // Reading the page by name works the same, without the page field.
    auto direct = reg.call("docs.read", {{"name", "big-input"}, {"heading", "Keyboard"}});
    REQUIRE(direct.ok);
    CHECK_FALSE(direct.result.contains("page"));

    // Two pages: an error that lists both. An exact title on one page beats a part of a title on the other.
    auto amb = reg.call("docs.read", {{"name", "big"}, {"heading", "Shared"}});
    REQUIRE_FALSE(amb.ok);
    CHECK(amb.error["message"].get<std::string>().find("big-input") != std::string::npos);
    CHECK(amb.error["message"].get<std::string>().find("big-audio") != std::string::npos);
    auto exact = reg.call("docs.read", {{"name", "big"}, {"heading", "Mixer"}});
    REQUIRE(exact.ok);
    CHECK(exact.result["page"] == "big-audio");  // "Mixer settings" on the other page is only a partial match
    // A partial title on the entry page and one on a page: ambiguous, and the entry page is listed.
    auto split = reg.call("docs.read", {{"name", "big"}, {"heading", "summary"}});
    REQUIRE(split.ok);  // only the entry page has it
    const std::string audioText = f.files["docs/big/BIG_AUDIO.md"];
    f.files["docs/big/BIG_AUDIO.md"] += "\n## Summary of audio\n\nx\n";
    set_doc_files_for_tests(&f.source);  // the source changed: drop what was read
    auto both2 = reg.call("docs.read", {{"name", "big"}, {"heading", "summary"}});
    REQUIRE_FALSE(both2.ok);
    CHECK(both2.error["message"].get<std::string>().find("entry page `big`") != std::string::npos);
    CHECK(both2.error["message"].get<std::string>().find("big-audio") != std::string::npos);
    f.files["docs/big/BIG_AUDIO.md"] = audioText;
    set_doc_files_for_tests(&f.source);

    // Not found anywhere: did you mean, with the titles of the whole family.
    auto none = reg.call("docs.read", {{"name", "big"}, {"heading", "Keybord"}});
    REQUIRE_FALSE(none.ok);
    CHECK(none.error["message"].get<std::string>().find("Keyboard") != std::string::npos);
    // A doc that is not split keeps its behaviour.
    CHECK_FALSE(reg.call("docs.read", {{"name", "small"}, {"heading", "Keyboard"}}).ok);

    // The entry page read without a heading carries `pages`; a cut read lists them in `contents` as well.
    auto whole = reg.call("docs.read", {{"name", "big"}});
    REQUIRE(whole.ok);
    REQUIRE(whole.result["pages"].size() == 2);
    CHECK(whole.result["pages"][0]["name"] == "big-audio");  // sorted by path
    CHECK(whole.result["pages"][1]["title"] == "Big input");
    CHECK(whole.result["pages"][1]["bytes"].get<size_t>() == f.files["docs/big/BIG_INPUT.md"].size());
    CHECK_FALSE(whole.result.contains("contents"));
    auto cut = reg.call("docs.read", {{"name", "big"}, {"maxLines", 1}});
    REQUIRE(cut.ok);
    const std::string contents = cut.result["contents"].get<std::string>();
    CHECK(contents.find("big-input: Big input (") != std::string::npos);
    CHECK_FALSE(reg.call("docs.read", {{"name", "small"}}).result.contains("pages"));

    // docs.search names the page.
    auto hits = search_docs("Mixer");
    REQUIRE_FALSE(hits.empty());
    CHECK(hits[0].doc == "big-audio");
    CHECK(hits[0].family == "big");
    auto searched = reg.call("docs.search", {{"query", "mixer"}});
    REQUIRE(searched.ok);
    CHECK(searched.result["results"][0]["family"] == "big");
}

TEST_CASE("docs: the layout check names duplicate names, orphan pages and pages the entry page does not link to") {
    {
        DocFamilyFixture f;
        CHECK(doc_layout_problems().empty());
    }
    {
        DocFamilyFixture f(false);  // BIG.md forgets to link BIG_AUDIO.md
        const auto problems = doc_layout_problems();
        REQUIRE(problems.size() == 1);
        CHECK(problems[0].find("docs/BIG.md") != std::string::npos);
        CHECK(problems[0].find("docs/big/BIG_AUDIO.md") != std::string::npos);
    }
    {
        DocFamilyFixture f;  // a path in plain text is not a link, and a page must be named <ENTRY>_<PART>.md
        f.files["docs/BIG.md"] = "# Big\n\nSee big/BIG_INPUT.md and [x](big/BIG_AUDIO.md.bak)\n";
        f.files["docs/big/OTHER.md"] = "# O\n";
        set_doc_files_for_tests(&f.source);
        const auto problems = doc_layout_problems();
        std::string all;
        for (const auto& p : problems) all += p + "\n";
        CHECK(all.find("does not link to its page docs/big/BIG_INPUT.md") != std::string::npos);
        CHECK(all.find("does not link to its page docs/big/BIG_AUDIO.md") != std::string::npos);
        CHECK(all.find("docs/big/OTHER.md must be named BIG_<PART>.md") != std::string::npos);
    }
    {
        DocFamilyFixture f;
        f.files["docs/other/BIG.md"] = "# Again\n";  // the name "big" twice, and no entry page for docs/other/
        const auto problems = doc_layout_problems();
        REQUIRE(problems.size() == 2);
        std::string all = problems[0] + problems[1];
        CHECK(all.find("docs/BIG.md") != std::string::npos);
        CHECK(all.find("docs/other/BIG.md") != std::string::npos);
        CHECK(all.find("docs/OTHER.md") != std::string::npos);
    }
}

TEST_CASE("docs: the real docs follow the layout (unique names, every page linked from its entry page)") {
    const auto problems = doc_layout_problems();
    std::string all;
    for (const auto& p : problems) all += "\n  - " + p;
    CHECK_MESSAGE(problems.empty(), "docs layout problems:" << all);
}

TEST_CASE("fs.edit: a find that guesses the start of the secret learns nothing") {
    FsFixture f;
    const std::string secret = "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90";
    const std::string text = "{\n  \"storage\": {\n    \"encryptionSecret\": \"" + secret + "\"\n  }\n}\n";
    testing::write_all(f.tmp.path / "factoria.json", text);
    // the right prefix and a wrong one answer the same way: not found
    for (const std::string& guess : {secret.substr(0, 6), std::string("zzzzzz")}) {
        auto r = f.reg.call("fs.edit", {{"path", "factoria.json"}, {"find", guess}, {"replace", "x"}});
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "no_match");
    }
    CHECK(testing::read_all(f.tmp.path / "factoria.json") == text);
}

TEST_CASE("fs: a factoria.json in a folder is hidden too, and \"(hidden)\" in a description is only text") {
    FsFixture f;
    const std::string secret = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";
    const std::string nested =
        "{\"description\": \"a (hidden) door\", \"storage\": {\"encryptionSecret\": \"" + secret + "\"}}\n";
    testing::write_all(f.tmp.path / "games/inner/factoria.json", nested);
    CHECK(is_project_file_path("games/inner/factoria.json"));
    CHECK(is_project_file_path("./Games\\Inner\\FACTORIA.JSON"));
    CHECK_FALSE(is_project_file_path("games/inner/factoria.json.bak"));
    CHECK_FALSE(is_project_file_path("games/my-factoria.json"));
    auto read = f.reg.call("fs.read", {{"path", "games/inner/factoria.json"}});
    REQUIRE(read.ok);
    const std::string content = read.result["content"].get<std::string>();
    CHECK(content.find(secret) == std::string::npos);
    CHECK(content.find("a (hidden) door") != std::string::npos);
    auto found = f.reg.call("fs.search", {{"query", "encryptionSecret"}});
    REQUIRE(found.ok);
    CHECK(found.result.dump().find(secret) == std::string::npos);
    // writing back what was read replaces only the secret's value: the description (which also says "(hidden)") is untouched
    REQUIRE(f.reg.call("fs.write", {{"path", "games/inner/factoria.json"}, {"content", content}}).ok);
    CHECK(testing::read_all(f.tmp.path / "games/inner/factoria.json") == nested);
    // the same through fs.edit
    REQUIRE(f.reg.call("fs.edit", {{"path", "games/inner/factoria.json"}, {"find", "door"}, {"replace", "gate"}}).ok);
    const std::string edited = testing::read_all(f.tmp.path / "games/inner/factoria.json");
    CHECK(edited.find("a (hidden) gate") != std::string::npos);
    CHECK(edited.find(secret) != std::string::npos);
}

TEST_CASE("fs: factoria.json with CRLF line endings keeps its real secret and its line endings") {
    FsFixture f;
    const std::string secret = "fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210";
    const std::string text =
        "{\r\n  \"name\": \"T\",\r\n  \"storage\": {\r\n    \"encryptionSecret\": \"" + secret + "\"\r\n  }\r\n}\r\n";
    testing::write_all(f.tmp.path / "factoria.json",
                       text);  // binary: the bytes are what the test says on every platform
    auto read = f.reg.call("fs.read", {{"path", "factoria.json"}});
    REQUIRE(read.ok);
    const std::string content = read.result["content"].get<std::string>();
    CHECK(content.find(secret) == std::string::npos);
    CHECK(read.result["totalLines"] == 6);
    auto edit =
        f.reg.call("fs.edit", {{"path", "factoria.json"}, {"find", "\"name\": \"T\""}, {"replace", "\"name\": \"U\""}});
    REQUIRE(edit.ok);
    std::string expected = text;
    expected.replace(expected.find("\"T\""), 3, "\"U\"");
    CHECK(testing::read_all(f.tmp.path / "factoria.json") == expected);
    // a write of the text fs.read showed (its lines end in "\r\n" there: fs.read keeps the \r) still keeps the secret
    REQUIRE(f.reg.call("fs.write", {{"path", "factoria.json"}, {"content", content}}).ok);
    const std::string written = testing::read_all(f.tmp.path / "factoria.json");
    CHECK(written.find(secret) != std::string::npos);
    CHECK(written.find("(hidden)") == std::string::npos);
}

TEST_CASE("fs: an empty storage.encryptionSecret is not hidden, so the file can still be edited") {
    FsFixture f;
    const std::string text = "{\n  \"name\": \"T\",\n  \"storage\": {\"encryptionSecret\": \"\"}\n}\n";
    testing::write_all(f.tmp.path / "factoria.json", text);
    CHECK(mask_project_secrets("{\"encryptionSecret\": \"\"}") == "{\"encryptionSecret\": \"\"}");
    auto read = f.reg.call("fs.read", {{"path", "factoria.json"}});
    REQUIRE(read.ok);
    CHECK(read.result["content"].get<std::string>().find("(hidden)") == std::string::npos);
    auto edit =
        f.reg.call("fs.edit", {{"path", "factoria.json"}, {"find", "\"name\": \"T\""}, {"replace", "\"name\": \"U\""}});
    REQUIRE(edit.ok);
    std::string expected = text;
    expected.replace(expected.find("\"T\""), 3, "\"U\"");
    CHECK(testing::read_all(f.tmp.path / "factoria.json") == expected);
}

// The citations of `examples/<name>` in `text` whose paragraph or list item never mentions `project.create`: "file:line:
// examples/<name>". Code fences are skipped, a CRLF text reads like an LF one, and every list item (`- `, `* `, `1. `) is
// a unit of its own, so a sentence in one item does not vouch for another. `checked` counts every citation seen.
namespace {
std::vector<std::string> unguarded_example_citations(const std::string& path, const std::string& text,
                                                     size_t& checked) {
    std::vector<std::string> out;
    std::vector<std::string> lines;
    size_t pos = 0;
    while (pos <= text.size()) {
        size_t nl = text.find('\n', pos);
        if (nl == std::string::npos) nl = text.size();
        std::string l = text.substr(pos, nl - pos);
        if (!l.empty() && l.back() == '\r') l.pop_back();
        lines.push_back(std::move(l));
        pos = nl + 1;
    }
    auto starts_item = [](const std::string& l) {
        size_t i = 0;
        while (i < l.size() && l[i] == ' ') ++i;
        if (i + 1 < l.size() && (l[i] == '-' || l[i] == '*') && l[i + 1] == ' ') return true;
        size_t d = i;
        while (d < l.size() && std::isdigit(static_cast<unsigned char>(l[d]))) ++d;
        return d > i && d + 1 < l.size() && l[d] == '.' && l[d + 1] == ' ';
    };
    bool optional = false;
    std::vector<std::pair<size_t, std::string>> cites;
    auto flush = [&]() {
        checked += cites.size();
        if (!optional)
            for (const auto& c : cites) out.push_back(path + ":" + std::to_string(c.first) + ": " + c.second);
        optional = false;
        cites.clear();
    };
    bool inFence = false;
    for (size_t n = 0; n < lines.size(); ++n) {
        const std::string& l = lines[n];
        const size_t nb = l.find_first_not_of(' ');
        if (nb != std::string::npos && (l.compare(nb, 3, "```") == 0 || l.compare(nb, 3, "~~~") == 0)) {
            inFence = !inFence;
            flush();
            continue;
        }
        if (inFence) continue;
        if (l.empty() || starts_item(l)) flush();
        if (l.find("project.create") != std::string::npos) optional = true;
        for (size_t p = l.find("examples/"); p != std::string::npos; p = l.find("examples/", p + 1)) {
            size_t q = p + 9, e = q;
            while (e < l.size() && (std::islower(static_cast<unsigned char>(l[e])) ||
                                    std::isdigit(static_cast<unsigned char>(l[e])) || l[e] == '-'))
                ++e;
            if (e - q >= 2)
                cites.emplace_back(n + 1, l.substr(p, e - p));  // examples/<name>, not examples/ or examples/*
        }
    }
    flush();
    return out;
}
}  // namespace

TEST_CASE("docs: an embedded doc names an example game only as optional (the recipe lives in the doc)") {
    // The download carries no example games (project.create {example} fetches one), so a doc a user gets must not
    // send them to `examples/<name>` as if it were there. The rule: a paragraph or list item that cites
    // `examples/<name>` must also mention `project.create`, e.g. "(if you got it with
    // `project.create {example: \"gem-roller\"}`)".
    size_t checked = 0;
    for (const auto& d : list_docs()) {
        auto text = read_doc(d.path);
        REQUIRE(text.ok());
        for (const std::string& p : unguarded_example_citations(d.path, *text, checked))
            FAIL_CHECK(
                p << " is cited but its paragraph or list item never says the example is optional: a download has "
                     "no examples/. Keep the recipe in the doc and add, in the same paragraph or item, \"(if you got "
                     "it with `project.create {example: \\\"<name>\\\"}`)\".");
    }
    CHECK(checked > 0);  // the scan found the citations it guards
}

TEST_CASE("docs: the examples/ citation rule reads CRLF text, list items and skips code fences") {
    size_t n = 0;
    // CRLF: the blank line is "\r\n", so the paragraph ends there and the next one is judged alone
    CHECK(unguarded_example_citations("d.md",
                                      "see examples/foo-bar here\r\n\r\nuse project.create {example: \"x\"}\r\n", n)
              .size() == 1);
    CHECK(unguarded_example_citations("d.md",
                                      "see examples/foo-bar (project.create {example: \"foo-bar\"})\r\nmore\r\n", n)
              .empty());
    // a fence is not prose
    CHECK(unguarded_example_citations("d.md", "```sh\ncd examples/foo-bar\n```\n", n).empty());
    // each list item stands alone
    const auto items = unguarded_example_citations(
        "d.md", "- one: project.create {example: \"a\"} (examples/aaa)\n- two: examples/bbb\n", n);
    REQUIRE(items.size() == 1);
    CHECK(items[0].find("d.md:2: examples/bbb") == 0);
}

TEST_CASE("fs: expectedRevision refuses a stale write, edit and delete with the current content") {
    FsFixture f;
    const std::string crlf = "one\r\ntwo\r\n";
    testing::write_all(f.tmp.path / "crlf.txt", crlf);
    auto rd = f.reg.call("fs.read", {{"path", "crlf.txt"}});
    REQUIRE(rd.ok);
    const std::string rev = rd.result["revision"].get<std::string>();
    CHECK(rev.size() == 16);
    CHECK(rev == sha256_hex(crlf).substr(0, 16));  // hashed as stored, line endings included
    CHECK(f.reg.call("fs.read", {{"path", "crlf.txt"}, {"startLine", 2}}).result["revision"] == rev);

    // A fresh revision passes and the answer carries the new one.
    auto w = f.reg.call("fs.write", {{"path", "crlf.txt"}, {"content", "three\n"}, {"expectedRevision", rev}});
    REQUIRE(w.ok);
    const std::string rev2 = w.result["revision"].get<std::string>();
    CHECK(rev2 != rev);
    CHECK(f.reg.call("fs.read", {{"path", "crlf.txt"}}).result["revision"] == rev2);

    // The old one is stale for write, edit and delete; nothing changes and the hint holds the file.
    auto sw = f.reg.call("fs.write", {{"path", "crlf.txt"}, {"content", "x"}, {"expectedRevision", rev}});
    REQUIRE_FALSE(sw.ok);
    CHECK(sw.error["code"] == "stale_revision");
    CHECK(sw.error["message"].get<std::string>().find(rev2) != std::string::npos);
    CHECK(sw.error["hint"].get<std::string>().find("three") != std::string::npos);
    auto se =
        f.reg.call("fs.edit", {{"path", "crlf.txt"}, {"find", "three"}, {"replace", "4"}, {"expectedRevision", rev}});
    REQUIRE_FALSE(se.ok);
    CHECK(se.error["code"] == "stale_revision");
    auto sd = f.reg.call("fs.delete", {{"path", "crlf.txt"}, {"expectedRevision", rev}});
    REQUIRE_FALSE(sd.ok);
    CHECK(sd.error["code"] == "stale_revision");
    CHECK(testing::read_all(f.tmp.path / "crlf.txt") == "three\n");

    auto e =
        f.reg.call("fs.edit", {{"path", "crlf.txt"}, {"find", "three"}, {"replace", "4"}, {"expectedRevision", rev2}});
    REQUIRE(e.ok);
    const std::string rev3 = e.result["revision"].get<std::string>();
    CHECK(testing::read_all(f.tmp.path / "crlf.txt") == "4\n");
    CHECK(rev3 == sha256_hex(std::string("4\n")).substr(0, 16));
    CHECK(f.reg.call("fs.delete", {{"path", "crlf.txt"}, {"expectedRevision", rev3}}).ok);
    CHECK_FALSE(stdfs::exists(f.tmp.path / "crlf.txt"));

    // Without expectedRevision nothing is checked.
    CHECK(f.reg.call("fs.edit", {{"path", "dup.txt"}, {"find", "x = 1"}, {"replace", "y"}, {"replaceAll", true}}).ok);
}

TEST_CASE("fs.write: expectedRevision null creates only, and a bad value is refused") {
    FsFixture f;
    auto c = f.reg.call("fs.write", {{"path", "new.txt"}, {"content", "a"}, {"expectedRevision", nullptr}});
    REQUIRE(c.ok);
    auto again = f.reg.call("fs.write", {{"path", "new.txt"}, {"content", "b"}, {"expectedRevision", nullptr}});
    REQUIRE_FALSE(again.ok);
    CHECK(again.error["code"] == "stale_revision");
    CHECK(testing::read_all(f.tmp.path / "new.txt") == "a");
    // A revision for a file that does not exist is stale too; null is for fs.write only; a number is a mistake.
    CHECK(f.reg.call("fs.write", {{"path", "none.txt"}, {"content", "b"}, {"expectedRevision", "0123456789abcdef"}})
              .error["code"] == "stale_revision");
    // (the schema check of the registry answers before the handler does)
    CHECK_FALSE(
        f.reg.call("fs.edit", {{"path", "new.txt"}, {"find", "a"}, {"replace", "b"}, {"expectedRevision", nullptr}})
            .ok);
    CHECK_FALSE(f.reg.call("fs.write", {{"path", "new.txt"}, {"content", "b"}, {"expectedRevision", 5}}).ok);
    CHECK(testing::read_all(f.tmp.path / "new.txt") == "a");
}

TEST_CASE("fs: a stale hint on factoria.json masks the secret, and one on a binary file holds no bytes") {
    FsFixture f;
    const std::string secret = "s3cr3t-value-0123456789";
    testing::write_all(f.tmp.path / "factoria.json",
                       "{\"name\":\"T\",\"storage\":{\"encryptionSecret\":\"" + secret + "\"}}");
    auto w = f.reg.call("fs.write",
                        {{"path", "factoria.json"}, {"content", "{}"}, {"expectedRevision", "0123456789abcdef"}});
    REQUIRE_FALSE(w.ok);
    CHECK(w.error["code"] == "stale_revision");
    const std::string hint = w.error["hint"].get<std::string>();
    CHECK(hint.find("(hidden)") != std::string::npos);
    CHECK(hint.find(secret) == std::string::npos);
    CHECK(w.error["message"].get<std::string>().find(secret) == std::string::npos);

    // bin.dat holds "needle\0bin" (10 bytes)
    auto b = f.reg.call("fs.write", {{"path", "bin.dat"}, {"content", "x"}, {"expectedRevision", "0123456789abcdef"}});
    REQUIRE_FALSE(b.ok);
    CHECK(b.error["code"] == "stale_revision");
    const std::string bhint = b.error["hint"].get<std::string>();
    CHECK(bhint.find("binary file, 10 bytes, revision " + sha256_hex(std::string("needle\0bin", 10)).substr(0, 16)) !=
          std::string::npos);
    CHECK(bhint.find("needle") == std::string::npos);
    CHECK(testing::read_all(f.tmp.path / "bin.dat") == std::string("needle\0bin", 10));
}

TEST_CASE("fs.delete: expectedRevision on a folder is refused and nothing is deleted; a stale one keeps the file") {
    FsFixture f;
    auto d =
        f.reg.call("fs.delete", {{"path", "scripts"}, {"recursive", true}, {"expectedRevision", "0123456789abcdef"}});
    REQUIRE_FALSE(d.ok);
    CHECK(d.error["code"] == "invalid_argument");
    CHECK(stdfs::exists(f.tmp.path / "scripts/a.js"));
    auto s = f.reg.call("fs.delete", {{"path", "dup.txt"}, {"expectedRevision", "0123456789abcdef"}});
    REQUIRE_FALSE(s.ok);
    CHECK(s.error["code"] == "stale_revision");
    CHECK(stdfs::exists(f.tmp.path / "dup.txt"));
}

#ifndef _WIN32
TEST_CASE("fs: a file that exists but cannot be read is not reported as missing") {
    FsFixture f;
    const stdfs::path locked = f.tmp.path / "locked.txt";
    testing::write_all(locked, "data");
    std::error_code ec;
    stdfs::permissions(locked, stdfs::perms::none, stdfs::perm_options::replace, ec);
    if (!ec && !std::ifstream(locked).good()) {
        auto w = f.reg.call("fs.write", {{"path", "locked.txt"}, {"content", "x"}, {"expectedRevision", nullptr}});
        REQUIRE_FALSE(w.ok);
        CHECK(w.error["message"].get<std::string>().find("Cannot read") != std::string::npos);
        auto d = f.reg.call("fs.delete", {{"path", "locked.txt"}, {"expectedRevision", "0123456789abcdef"}});
        REQUIRE_FALSE(d.ok);
        CHECK(d.error["message"].get<std::string>().find("Cannot read") != std::string::npos);
        auto e = f.reg.call("fs.edit", {{"path", "locked.txt"}, {"find", "data"}, {"replace", "x"}});
        REQUIRE_FALSE(e.ok);
        CHECK(e.error["message"].get<std::string>().find("Cannot read") != std::string::npos);
    }
    stdfs::permissions(locked, stdfs::perms::owner_all, stdfs::perm_options::replace, ec);
}
#endif
