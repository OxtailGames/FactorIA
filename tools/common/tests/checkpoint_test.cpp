// Project checkpoints (fa/tooling/checkpoint.h): create, diff, restore with its safety checkpoint, dedupe, the stat cache,
// retention and object GC, the skipped folders, and the commands.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <filesystem>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/checkpoint.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using fa::testing::read_all;
using fa::testing::TempDir;
using fa::testing::write_all;
namespace stdfs = std::filesystem;

namespace {

// Puts every file's mtime well in the past so the stat cache trusts it (a file changed in the last 2 s is rehashed).
void age_files(const TempDir& dir) {
    std::error_code ec;
    static const auto when =
        stdfs::file_time_type::clock::now() - std::chrono::hours(1);  // the same instant every call
    for (stdfs::recursive_directory_iterator it(dir.path, ec), end; !ec && it != end; it.increment(ec))
        if (it->is_regular_file(ec)) stdfs::last_write_time(it->path(), when, ec);
}

std::size_t count_objects(const TempDir& dir) {
    std::size_t n = 0;
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(dir.path / ".factoria/checkpoints/objects", ec), end; !ec && it != end;
         it.increment(ec))
        if (it->is_regular_file(ec)) ++n;
    return n;
}

struct Project {
    TempDir dir;
    Project() {
        write_all(dir.path / "scripts/player.js", "let a = 1;\n");
        write_all(dir.path / "scenes/main.scene.json", "{}\n");
        write_all(dir.path / "assets/hero.png", std::string("\x89PNG\0\1\2", 7));
    }
    Result<CheckpointCreated> make(const std::string& label = "test") { return checkpoint_create(dir.str(), label); }
};

}  // namespace

TEST_CASE("checkpoint: create stores every file and lists newest first") {
    Project p;
    auto a = p.make("first");
    REQUIRE(a.ok());
    CHECK(a.value().info.files == 3);
    CHECK(a.value().bytesStored > 0);
    write_all(p.dir.path / "scripts/enemy.js", "x\n");
    auto b = p.make("second");
    REQUIRE(b.ok());
    CHECK(b.value().info.id != a.value().info.id);
    const auto list = checkpoint_list(p.dir.str());
    REQUIRE(list.size() == 2);
    CHECK(list[0].id == b.value().info.id);
    CHECK(list[0].label == "second");
    CHECK(list[0].files == 4);
    CHECK(list[1].label == "first");
}

TEST_CASE("checkpoint: diff reports modified, added and deleted files") {
    Project p;
    auto cp = p.make();
    REQUIRE(cp.ok());
    CHECK(checkpoint_diff(p.dir.str(), cp.value().info.id).value().empty());
    write_all(p.dir.path / "scripts/player.js", "let a = 2;\n");
    write_all(p.dir.path / "scripts/new.js", "n\n");
    stdfs::remove(p.dir.path / "scenes/main.scene.json");
    auto d = checkpoint_diff(p.dir.str(), cp.value().info.id);
    REQUIRE(d.ok());
    CHECK(d.value().modified == std::vector<std::string>{"scripts/player.js"});
    CHECK(d.value().added == std::vector<std::string>{"scripts/new.js"});
    CHECK(d.value().deleted == std::vector<std::string>{"scenes/main.scene.json"});
}

TEST_CASE("checkpoint: restore puts files back, removes added ones and makes a safety checkpoint") {
    Project p;
    auto cp = p.make("before the AI");
    REQUIRE(cp.ok());
    write_all(p.dir.path / "scripts/player.js", "let a = 2;\n");
    write_all(p.dir.path / "scripts/deep/new.js", "n\n");
    stdfs::remove(p.dir.path / "scenes/main.scene.json");
    write_all(p.dir.path / "assets/hero.png", "other");

    auto r = checkpoint_restore(p.dir.str(), cp.value().info.id);
    REQUIRE(r.ok());
    CHECK(r.value().changes.modified.size() == 2);
    CHECK(r.value().changes.added == std::vector<std::string>{"scripts/deep/new.js"});
    CHECK(r.value().changes.deleted == std::vector<std::string>{"scenes/main.scene.json"});
    CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 1;\n");
    CHECK(read_all(p.dir.path / "scenes/main.scene.json") == "{}\n");
    CHECK(read_all(p.dir.path / "assets/hero.png") == std::string("\x89PNG\0\1\2", 7));
    CHECK_FALSE(stdfs::exists(p.dir.path / "scripts/deep/new.js"));
    CHECK_FALSE(stdfs::exists(p.dir.path / "scripts/deep"));  // the folder the AI made went too
    CHECK(checkpoint_diff(p.dir.str(), cp.value().info.id).value().empty());

    // The safety checkpoint holds the state before the restore: restoring it takes the restore back.
    const auto list = checkpoint_list(p.dir.str());
    REQUIRE(list.size() == 2);
    CHECK(list[0].id == r.value().safetyId);
    CHECK(list[0].label == "Before restoring before the AI");
    REQUIRE(checkpoint_restore(p.dir.str(), r.value().safetyId).ok());
    CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 2;\n");
    CHECK(stdfs::exists(p.dir.path / "scripts/deep/new.js"));
    CHECK_FALSE(stdfs::exists(p.dir.path / "scenes/main.scene.json"));
}

TEST_CASE("checkpoint: restore with `only` touches just those files") {
    Project p;
    auto cp = p.make("before run A");
    REQUIRE(cp.ok());
    // Run A changed the script and added a file; run B (at the same time) changed the scene, deleted a picture and added one.
    write_all(p.dir.path / "scripts/player.js", "let a = 2;\n");
    write_all(p.dir.path / "scripts/a_new.js", "a\n");
    write_all(p.dir.path / "scenes/main.scene.json", "{\"b\":1}\n");
    write_all(p.dir.path / "scripts/b_new.js", "b\n");
    stdfs::remove(p.dir.path / "assets/hero.png");

    auto r =
        checkpoint_restore(p.dir.str(), cp.value().info.id,
                           std::vector<std::string>{"scripts/player.js", "scripts/a_new.js", "does/not/differ.js"});
    REQUIRE(r.ok());
    CHECK(r.value().changes.modified == std::vector<std::string>{"scripts/player.js"});
    CHECK(r.value().changes.added == std::vector<std::string>{"scripts/a_new.js"});
    CHECK(r.value().changes.deleted.empty());
    CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 1;\n");
    CHECK_FALSE(stdfs::exists(p.dir.path / "scripts/a_new.js"));
    CHECK(read_all(p.dir.path / "scenes/main.scene.json") == "{\"b\":1}\n");  // run B's files stay
    CHECK(stdfs::exists(p.dir.path / "scripts/b_new.js"));
    CHECK_FALSE(stdfs::exists(p.dir.path / "assets/hero.png"));
    // The safety checkpoint still holds the whole project as it was: restoring it brings run A's files back.
    REQUIRE(checkpoint_restore(p.dir.str(), r.value().safetyId).ok());
    CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 2;\n");
    CHECK(stdfs::exists(p.dir.path / "scripts/a_new.js"));
}

TEST_CASE("checkpoint: a restore can be read first and put in place later") {
    Project p;
    auto cp = p.make();
    REQUIRE(cp.ok());
    write_all(p.dir.path / "scripts/player.js", "let a = 2;\n");
    write_all(p.dir.path / "scripts/new/added.js", "x\n");
    const std::vector<std::string> only{"scripts/player.js", "scripts/new/added.js"};
    {
        auto dropped = checkpoint_stage_restore(p.dir.str(), cp.value().info.id, only, true);
        REQUIRE(dropped.ok());
        CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 2;\n");  // nothing changed yet
    }
    const stdfs::path staging = p.dir.path / ".factoria/checkpoints/staging";
    CHECK(stdfs::is_empty(staging));  // what was not put in place is gone

    {
        auto late = checkpoint_stage_restore(p.dir.str(), cp.value().info.id, only, true);
        REQUIRE(late.ok());
        write_all(p.dir.path / "scripts/player.js", "let a = 33;\n");
        CHECK_FALSE(checkpoint_commit_restore(late.value()).ok());  // changed since: nothing is written
        CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 33;\n");
        CHECK(stdfs::exists(p.dir.path / "scripts/new/added.js"));
    }

    auto staged = checkpoint_stage_restore(p.dir.str(), cp.value().info.id, only, true);
    REQUIRE(staged.ok());
    auto done = checkpoint_commit_restore(staged.value());
    REQUIRE(done.ok());
    CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 1;\n");
    CHECK_FALSE(stdfs::exists(p.dir.path / "scripts/new"));
    CHECK(stdfs::is_empty(staging));
    CHECK(checkpoint_diff(p.dir.str(), cp.value().info.id).value().empty());
    REQUIRE(checkpoint_restore(p.dir.str(), done.value().safetyId, only, true).ok());
    CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 33;\n");
}

TEST_CASE("checkpoint: unchanged content is stored once") {
    Project p;
    auto a = p.make();
    REQUIRE(a.ok());
    const std::size_t objects = count_objects(p.dir);
    CHECK(objects == 3);
    auto b = p.make();
    REQUIRE(b.ok());
    CHECK(b.value().bytesStored == 0);
    CHECK(count_objects(p.dir) == objects);
    write_all(p.dir.path / "scripts/player.js", "let a = 22222;\n");
    auto c = p.make();
    CHECK(c.value().bytesStored == std::string("let a = 22222;\n").size());
    CHECK(count_objects(p.dir) == objects + 1);
    // Two files with the same content share one object.
    write_all(p.dir.path / "scripts/copy.js", "let a = 22222;\n");
    CHECK(p.make().value().bytesStored == 0);
}

TEST_CASE("checkpoint: the stat cache skips reading unchanged files") {
    Project p;
    age_files(p.dir);
    auto a = p.make();
    REQUIRE(a.ok());
    CHECK(a.value().filesHashed == 3);
    auto c = p.make();
    CHECK(c.value().filesHashed == 0);
    // A change of size is seen even with the same mtime; a change of content with the same size and mtime is the
    // documented blind spot of any stat cache, so only the size case is asserted.
    write_all(p.dir.path / "scripts/player.js", "let a = 222;\n");
    age_files(p.dir);
    CHECK(p.make().value().filesHashed == 1);
    auto cp = p.make("again");
    CHECK(cp.value().filesHashed == 0);
    CHECK(checkpoint_diff(p.dir.str(), cp.value().info.id).value().empty());
}

TEST_CASE("checkpoint: only the newest checkpoints are kept and unused objects are deleted") {
    Project p;
    auto first = p.make("first");
    REQUIRE(first.ok());
    write_all(p.dir.path / "scripts/only-in-first.js", "unique content of the first checkpoint\n");
    auto second = p.make("second");
    REQUIRE(second.ok());
    stdfs::remove(p.dir.path / "scripts/only-in-first.js");
    const std::size_t withUnique = count_objects(p.dir);
    for (int i = 0; i < kCheckpointLimit; ++i) REQUIRE(p.make("n" + std::to_string(i)).ok());
    CHECK(checkpoint_list(p.dir.str()).size() == static_cast<std::size_t>(kCheckpointLimit));
    CHECK(checkpoint_diff(p.dir.str(), first.value().info.id).error().message.find("No checkpoint") == 0);
    CHECK(count_objects(p.dir) == withUnique - 1);  // the file only the dropped checkpoints held is gone
}

TEST_CASE("checkpoint: hidden folders, node_modules and a top-level build are skipped") {
    Project p;
    write_all(p.dir.path / ".git/config", "x");
    write_all(p.dir.path / ".factoria/ai/chat.json", "x");
    write_all(p.dir.path / "node_modules/pkg/index.js", "x");
    write_all(p.dir.path / "build/out.bin", "x");
    write_all(p.dir.path / "scripts/build/keep.js", "x");  // only the top-level build/ is skipped
    write_all(p.dir.path / ".gitignore", ".factoria/\n");  // a hidden FILE is part of the project
    auto cp = p.make();
    REQUIRE(cp.ok());
    CHECK(cp.value().info.files == 5);
    write_all(p.dir.path / "build/out.bin", "changed");
    write_all(p.dir.path / ".factoria/ai/chat.json", "changed");
    CHECK(checkpoint_diff(p.dir.str(), cp.value().info.id).value().empty());
}

TEST_CASE("checkpoint: errors teach") {
    Project p;
    auto none = checkpoint_diff(p.dir.str(), "nope");
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("none yet") != std::string::npos);
    auto cp = p.make();
    auto typo = checkpoint_restore(p.dir.str(), cp.value().info.id + "9");
    REQUIRE_FALSE(typo.ok());
    CHECK(typo.error().message.find("Did you mean") != std::string::npos);
    CHECK_FALSE(typo.error().hint.empty());
    CHECK_FALSE(checkpoint_create((p.dir.path / "missing").string(), "x").ok());
}

TEST_CASE("checkpoint: a missing object is reported before any file is touched") {
    Project p;
    auto cp = p.make();
    REQUIRE(cp.ok());
    write_all(p.dir.path / "scripts/player.js", "changed\n");
    std::error_code ec;
    stdfs::remove_all(p.dir.path / ".factoria/checkpoints/objects", ec);
    auto r = checkpoint_restore(p.dir.str(), cp.value().info.id);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("damaged") != std::string::npos);
    CHECK(read_all(p.dir.path / "scripts/player.js") == "changed\n");
}

TEST_CASE("checkpoint: the commands") {
    Project p;
    CommandRegistry reg;
    register_tooling_commands(reg, p.dir.str());
    for (const char* name :
         {"checkpoint.create", "checkpoint.list", "checkpoint.diff", "checkpoint.read", "checkpoint.restore"}) {
        REQUIRE(reg.has(name));
        CHECK(reg.info(name)->description.size() > 40);
    }
    auto created = reg.call("checkpoint.create", Json::object({{"label", "mine"}}));
    REQUIRE(created.ok);
    const std::string id = created.result["id"];
    write_all(p.dir.path / "scripts/player.js", "changed\n");
    auto diff = reg.call("checkpoint.diff", Json::object({{"id", id}}));
    REQUIRE(diff.ok);
    CHECK(diff.result["changed"] == 1);
    auto restored = reg.call("checkpoint.restore", Json::object({{"id", id}}));
    REQUIRE(restored.ok);
    CHECK(restored.result["modified"].size() == 1);
    CHECK(restored.result.contains("safetyCheckpointId"));
    CHECK(reg.call("checkpoint.list").result["checkpoints"].size() == 2);
    auto bad = reg.call("checkpoint.restore", Json::object({{"id", "zzz"}}));
    CHECK_FALSE(bad.ok);
    CHECK_FALSE(bad.error["hint"].get<std::string>().empty());
}

TEST_CASE("checkpoint.read: text inline, binary as base64 or into a file, errors that teach") {
    Project p;
    CommandRegistry reg;
    register_tooling_commands(reg, p.dir.str());
    const std::string id = reg.call("checkpoint.create", Json::object({{"label", "r"}})).result["id"];
    write_all(p.dir.path / "scripts/player.js", "changed\n");
    stdfs::remove(p.dir.path / "assets/hero.png");

    auto t = reg.call("checkpoint.read", Json::object({{"id", id}, {"path", "scripts/player.js"}}));
    REQUIRE(t.ok);
    CHECK(t.result["text"] == "let a = 1;\n");
    CHECK(t.result["binary"] == false);
    CHECK(read_all(p.dir.path / "scripts/player.js") == "changed\n");  // read restores nothing

    auto b = reg.call("checkpoint.read", Json::object({{"id", id}, {"path", "assets/hero.png"}}));
    REQUIRE(b.ok);
    CHECK(b.result["binary"] == true);
    CHECK(b.result["size"] == 7);
    CHECK(b.result["base64"] == "iVBORwABAg==");
    CHECK_FALSE(stdfs::exists(p.dir.path / "assets/hero.png"));

    auto o =
        reg.call("checkpoint.read", Json::object({{"id", id}, {"path", "assets/hero.png"}, {"out", "old/hero.png"}}));
    REQUIRE(o.ok);
    CHECK_FALSE(o.result.contains("base64"));
    CHECK(read_all(p.dir.path / "old/hero.png") == std::string("\x89PNG\0\1\2", 7));

    auto badOut =
        reg.call("checkpoint.read", Json::object({{"id", id}, {"path", "scripts/player.js"}, {"out", "../x"}}));
    CHECK_FALSE(badOut.ok);
    auto badPath = reg.call("checkpoint.read", Json::object({{"id", id}, {"path", "scripts/playr.js"}}));
    REQUIRE_FALSE(badPath.ok);
    CHECK(badPath.error["message"].get<std::string>().find("scripts/player.js") != std::string::npos);
    auto badId = reg.call("checkpoint.read", Json::object({{"id", "zzz"}, {"path", "scripts/player.js"}}));
    CHECK_FALSE(badId.ok);

    write_all(p.dir.path / "big.txt", std::string(300 * 1024, 'a'));
    const std::string id2 = reg.call("checkpoint.create").result["id"];
    auto big = reg.call("checkpoint.read", Json::object({{"id", id2}, {"path", "big.txt"}}));
    REQUIRE_FALSE(big.ok);
    CHECK(big.error["hint"].get<std::string>().find("out") != std::string::npos);
    CHECK(reg.call("checkpoint.read", Json::object({{"id", id2}, {"path", "big.txt"}, {"out", "copy.txt"}})).ok);
    CHECK(read_all(p.dir.path / "copy.txt").size() == 300 * 1024);
}

TEST_CASE("checkpoint.read: factoria.json shows the storage secret as (hidden), cannot be copied with out, and restore "
          "brings it back") {
    Project p;
    const std::string secret = "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90";
    const std::string file =
        "{\n  \"name\": \"T\",\n  \"storage\": {\n    \"encryptionSecret\": \"" + secret + "\"\n  }\n}\n";
    write_all(p.dir.path / "factoria.json", file);
    CommandRegistry reg;
    register_tooling_commands(reg, p.dir.str());
    const std::string id = reg.call("checkpoint.create", Json::object({{"label", "s"}})).result["id"];
    // the checkpoint really holds the file with the real secret
    auto files = checkpoint_files(p.dir.str(), id);
    REQUIRE(files.ok());
    CHECK(std::find(files.value().begin(), files.value().end(), "factoria.json") != files.value().end());
    CHECK(checkpoint_read(p.dir.str(), id, "factoria.json").value() == file);
    // the command hides it
    auto r = reg.call("checkpoint.read", Json::object({{"id", id}, {"path", "factoria.json"}}));
    REQUIRE(r.ok);
    const std::string text = r.result["text"];
    CHECK(text.find(secret) == std::string::npos);
    CHECK(text.find("\"encryptionSecret\": \"(hidden)\"") != std::string::npos);
    CHECK(text.find("\"name\": \"T\"") != std::string::npos);
    // a copy to another file would show it to fs.read: refused, and the hint names the way to get the real file back
    auto o = reg.call("checkpoint.read", Json::object({{"id", id}, {"path", "factoria.json"}, {"out", "old/f.json"}}));
    REQUIRE_FALSE(o.ok);
    CHECK(o.error["hint"].get<std::string>().find("checkpoint.restore") != std::string::npos);
    CHECK_FALSE(stdfs::exists(p.dir.path / "old/f.json"));
    write_all(p.dir.path / "factoria.json", "{}\n");
    REQUIRE(reg.call("checkpoint.restore", Json::object({{"id", id}, {"paths", Json::array({"factoria.json"})}})).ok);
    CHECK(read_all(p.dir.path / "factoria.json") == file);
}

TEST_CASE(
    "checkpoint.read: a factoria.json over the inline limit says it cannot be copied, and does not suggest `out`") {
    Project p;
    const std::string secret = "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90";
    write_all(p.dir.path / "factoria.json", "{\"description\": \"" + std::string(300 * 1024, 'a') +
                                                "\", \"storage\": {\"encryptionSecret\": \"" + secret + "\"}}");
    write_all(p.dir.path / "sub/factoria.json", std::string(300 * 1024, 'b'));
    CommandRegistry reg;
    register_tooling_commands(reg, p.dir.str());
    const std::string id = reg.call("checkpoint.create").result["id"];
    for (const char* path : {"factoria.json", "sub/factoria.json"}) {
        CAPTURE(path);
        auto r = reg.call("checkpoint.read", Json::object({{"id", id}, {"path", path}}));
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "too_large");
        const std::string hint = r.error["hint"].get<std::string>();
        CHECK(hint.find("cannot be copied") != std::string::npos);
        CHECK(hint.find("checkpoint.restore") != std::string::npos);
        CHECK(hint.find("Pass `out`") == std::string::npos);
        CHECK(r.error.dump().find(secret) == std::string::npos);
    }
}

TEST_CASE("checkpoint.restore: a factoria.json that is open elsewhere is reported and nothing is half written") {
    // Windows refuses to replace a file another program has open (the editor, an antivirus scan); the Windows file rules
    // make the other platforms do the same for a file open through fs::ReadStream.
    const bool rulesBefore = fs::windows_rules();
    fs::set_windows_rules(true);
    struct Restore {
        bool on;
        ~Restore() { fs::set_windows_rules(on); }
    } restoreRules{rulesBefore};
    Project p;
    const std::string original = "{\"name\": \"old\", \"storage\": {\"encryptionSecret\": \"abcdef\"}}\n";
    write_all(p.dir.path / "factoria.json", original);
    CommandRegistry reg;
    register_tooling_commands(reg, p.dir.str());
    const std::string id = reg.call("checkpoint.create").result["id"];
    write_all(p.dir.path / "factoria.json", "{\"name\": \"changed\"}\n");
    {
        fs::ReadStream editorHasItOpen(p.dir.path / "factoria.json", std::ios::binary);
        REQUIRE(editorHasItOpen);
        auto r = reg.call("checkpoint.restore", Json::object({{"id", id}, {"paths", Json::array({"factoria.json"})}}));
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["message"].get<std::string>().find("Cannot restore 'factoria.json'") != std::string::npos);
        CHECK(r.error["hint"].get<std::string>().find("Close whatever holds the file open") != std::string::npos);
        CHECK(r.error.dump().find("abcdef") == std::string::npos);  // the error never shows the secret
    }
    CHECK(read_all(p.dir.path / "factoria.json") == "{\"name\": \"changed\"}\n");  // untouched
    for (const auto& e : stdfs::directory_iterator(p.dir.path))
        CHECK(e.path().filename().string().find(".fa-tmp") == std::string::npos);  // no temporary file left behind
    // closed again: the same restore works
    REQUIRE(reg.call("checkpoint.restore", Json::object({{"id", id}, {"paths", Json::array({"factoria.json"})}})).ok);
    CHECK(read_all(p.dir.path / "factoria.json") == original);
}

TEST_CASE("checkpoint.restore with paths touches only the listed files") {
    Project p;
    CommandRegistry reg;
    register_tooling_commands(reg, p.dir.str());
    const std::string id = reg.call("checkpoint.create").result["id"];
    write_all(p.dir.path / "scripts/player.js", "changed\n");
    write_all(p.dir.path / "scenes/main.scene.json", "{\"x\":1}\n");
    write_all(p.dir.path / "scripts/new.js", "n\n");

    auto bad = reg.call("checkpoint.restore", Json::object({{"id", id}, {"paths", Json::array({"scripts/playr.js"})}}));
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("scripts/player.js") != std::string::npos);
    CHECK(read_all(p.dir.path / "scripts/player.js") == "changed\n");  // nothing changed on error
    CHECK(reg.call("checkpoint.list").result["checkpoints"].size() == 1);
    CHECK_FALSE(reg.call("checkpoint.restore", Json::object({{"id", id}, {"paths", Json::array()}})).ok);

    auto r = reg.call("checkpoint.restore",
                      Json::object({{"id", id}, {"paths", Json::array({"scripts/player.js", "scripts/new.js"})}}));
    REQUIRE(r.ok);
    CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 1;\n");
    CHECK_FALSE(stdfs::exists(p.dir.path / "scripts/new.js"));
    CHECK(read_all(p.dir.path / "scenes/main.scene.json") == "{\"x\":1}\n");  // not listed: untouched
    CHECK(r.result.contains("safetyCheckpointId"));
}

TEST_CASE(
    "checkpoint.restore leaves the AI tools' configuration as it is and lists it, unless the user's Revert asks") {
    Project p;
    write_all(p.dir.path / ".mcp.json", "{\"old\":1}\n");
    CommandRegistry reg;
    register_tooling_commands(reg, p.dir.str());
    const std::string id = reg.call("checkpoint.create").result["id"];
    write_all(p.dir.path / ".mcp.json", "{\"new\":1}\n");
    write_all(p.dir.path / "scripts/player.js", "changed\n");

    // Named in `paths`: refused, and nothing is restored, not even the other file.
    const auto refused = reg.call(
        "checkpoint.restore", Json::object({{"id", id}, {"paths", Json::array({"scripts/player.js", ".mcp.json"})}}));
    REQUIRE_FALSE(refused.ok);
    CHECK(refused.error["code"] == "managed_path_denied");
    CHECK(read_all(p.dir.path / "scripts/player.js") == "changed\n");

    const auto r = reg.call("checkpoint.restore", Json::object({{"id", id}}));
    REQUIRE(r.ok);
    CHECK(r.result["kept"] == Json::array({".mcp.json"}));
    CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 1;\n");
    CHECK(read_all(p.dir.path / ".mcp.json") == "{\"new\":1}\n");

    const auto all = checkpoint_restore(p.dir.str(), id, std::nullopt, /*includeAiConfig=*/true);
    REQUIRE(all.ok());
    CHECK(all->kept.empty());
    CHECK(read_all(p.dir.path / ".mcp.json") == "{\"old\":1}\n");
}

TEST_CASE("checkpoint: restoring a few files at a time keeps a partial copy that neither lists nor crowds out others") {
    Project p;
    CommandRegistry reg;
    register_tooling_commands(reg, p.dir.str());
    const std::string id = reg.call("checkpoint.create").result["id"];
    write_all(p.dir.path / "scripts/player.js", "changed\n");
    write_all(p.dir.path / "scenes/main.scene.json", "{\"x\":1}\n");

    std::string safety;
    for (int i = 0; i < kCheckpointLimit + 5; ++i) {
        auto there = checkpoint_stage_restore(p.dir.str(), id, {"scripts/player.js"});
        REQUIRE(there.ok());
        REQUIRE(checkpoint_commit_restore(*there).ok());
        auto back = checkpoint_stage_restore(p.dir.str(), there->restored.safetyId, {"scripts/player.js"});
        REQUIRE(back.ok());
        REQUIRE(checkpoint_commit_restore(*back).ok());
        safety = there->restored.safetyId;
    }
    CHECK(read_all(p.dir.path / "scripts/player.js") == "changed\n");
    CHECK(reg.call("checkpoint.list").result["checkpoints"].size() == 1);

    // Out of the folder older versions read: they would take one for a whole checkpoint and delete what it does not list.
    const stdfs::path store = p.dir.path / ".factoria/checkpoints";
    std::vector<std::string> whole;
    for (const auto& f : stdfs::directory_iterator(store))
        if (f.path().extension() == ".json" && f.path().filename() != "stat-cache.json")
            whole.push_back(f.path().filename().string());
    CHECK(whole == std::vector<std::string>{id + ".json"});
    CHECK(stdfs::exists(store / "partial" / (safety + ".json")));

    // A partial copy says nothing about the other files: restoring it whole leaves them alone.
    write_all(p.dir.path / "scripts/player.js", "later\n");
    REQUIRE(reg.call("checkpoint.restore", Json::object({{"id", safety}})).ok);
    CHECK(read_all(p.dir.path / "scripts/player.js") == "changed\n");
    CHECK(read_all(p.dir.path / "scenes/main.scene.json") == "{\"x\":1}\n");
}

TEST_CASE("checkpoint: a file that cannot be put in place fails the restore and says which others were") {
    Project p;
    CommandRegistry reg;
    register_tooling_commands(reg, p.dir.str());
    const std::string id = reg.call("checkpoint.create").result["id"];
    write_all(p.dir.path / "scripts/player.js", "changed\n");
    stdfs::remove(p.dir.path / "scenes/main.scene.json");
    stdfs::create_directory(p.dir.path / "scenes/main.scene.json");  // a folder where the file has to go

    auto staged = checkpoint_stage_restore(p.dir.str(), id, {"scripts/player.js", "scenes/main.scene.json"});
    REQUIRE(staged.ok());
    const auto done = checkpoint_commit_restore(*staged);
    REQUIRE_FALSE(done.ok());
    CHECK(done.error().message.find("scenes/main.scene.json") != std::string::npos);
    for (const CheckpointStaged::File& f : staged->files) CHECK(f.done == (f.path == "scripts/player.js"));
    CHECK(read_all(p.dir.path / "scripts/player.js") == "let a = 1;\n");
}
