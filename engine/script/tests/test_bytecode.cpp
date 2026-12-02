// Scripts as QuickJS bytecode (fa/script/bytecode.h): what a `--release` export puts in the game pack.
#include <doctest.h>

#include <memory>
#include <mutex>

#include "fa/core/log.h"
#include "test_host.h"
#include "fa/script/bytecode.h"

using namespace fa;
using namespace fa::test;

namespace {

// Compiles `source` the way the export does and stores the result in the test project under `path`.
std::string compiled(TestHost& h, const std::string& path, const std::string& source) {
    auto bytes = compile_script_bytecode(source, path);
    REQUIRE_MESSAGE(bytes.ok(), (bytes.ok() ? "" : bytes.error().to_string()));
    std::string text(bytes->begin(), bytes->end());
    h.file(path, text);
    return text;
}

Json scene_with_script(const std::string& path) {
    return Json::object(
        {{"format", "factoria.scene/1"},
         {"entities",
          Json::array({Json::object(
              {{"id", "p"}, {"components", Json::object({{"Script", Json::object({{"path", path}})}})}})})}});
}

bool any_error_has(const TestHost& h, const std::string& needle) {
    for (const auto& e : h.scripts.errors())
        if (e.message.find(needle) != std::string::npos) return true;
    return false;
}

}  // namespace

TEST_CASE("bytecode: a compiled script has the signature, the version tag and no source text") {
    TestHost h("bc_format");
    const std::string text = compiled(h, "scripts/a.js", "// UNIQUE_COMMENT_IN_SOURCE\nexport const answer = 42;\n");
    CHECK(is_script_bytecode(text));
    CHECK_FALSE(is_script_bytecode("export const answer = 42;\n"));
    CHECK_FALSE(is_script_bytecode(""));
    CHECK(text.find(script_bytecode_tag()) != std::string::npos);
    CHECK(text.find("UNIQUE_COMMENT_IN_SOURCE") == std::string::npos);  // the source is not shipped
    CHECK(script_bytecode_tag().find("QuickJS") != std::string::npos);
    auto payload = script_bytecode_payload(text, "scripts/a.js");
    REQUIRE(payload.ok());
    CHECK_FALSE(payload->empty());
}

TEST_CASE("bytecode: a syntax error is reported with file, line and column at compile time") {
    auto r = compile_script_bytecode("export const ok = 1;\n\nconst = ;\n", "scripts/broken.js");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.rfind("scripts/broken.js:3:", 0) == 0);
    CHECK(r.error().message.find("SyntaxError") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
}

TEST_CASE("bytecode: behaviours, imports between modules, JSON data and tools run from compiled scripts") {
    TestHost h("bc_run");
    compiled(h, "lib/util.js", "// UNIQUE_COMMENT_LIB\nexport const twice = (n) => n * 2;\n");
    h.file("scripts/data.json", "{\"base\": 21}");
    compiled(h, "scripts/a.js",
             "import { Behaviour } from 'factoria';\nimport { twice } from '../lib/util.js';\nimport data from "
             "'./data.json';\n"
             "export default class A extends Behaviour {\n  speed = 3;\n  onStart() { globalThis.V = twice(data.base) "
             "+ this.speed; }\n}\n");
    compiled(h, "tools/hello.js",
             "export default { name: 'hello', summary: 's', input: {type:'object', properties:{n:{type:'integer', "
             "default: 2}}}, "
             "run({n}) { return { twice: n * 2 }; } };\n");
    h.file("scenes/main.scene.json", scene_with_script("scripts/a.js").dump());
    REQUIRE(h.start());
    CHECK(h.scripts.check_syntax("scripts/a.js").ok());
    REQUIRE(h.load_scene_now("scenes/main.scene.json").empty());
    h.step_frames(2);
    CHECK(h.scripts.errors().empty());
    CHECK(h.scripts.eval("globalThis.V")->get<int>() == 45);
    auto tool = h.cmds.call("project.hello", Json::object());
    REQUIRE(tool.ok);
    CHECK(tool.result["twice"] == 4);

    // Plain source and compiled scripts can be mixed: the loader looks at each file.
    h.file("scripts/plain.js", "import { Behaviour } from 'factoria';\nexport default class P extends Behaviour { "
                               "onStart() { globalThis.W = 7; } }\n");
    h.file("scenes/mixed.scene.json", scene_with_script("scripts/plain.js").dump());
    REQUIRE(h.load_scene_now("scenes/mixed.scene.json").empty());
    h.step_frames(1);
    CHECK(h.scripts.eval("globalThis.W")->get<int>() == 7);
    CHECK(h.scripts.errors().empty());
}

TEST_CASE("bytecode: an error inside a compiled module still names the file and the line") {
    TestHost h("bc_errors");
    compiled(h, "scripts/e.js",
             "import { Behaviour } from 'factoria';\n// a comment line\nexport default class E extends Behaviour {\n"
             "  onUpdate() { this.nothing.x = 1; }\n}\n");
    h.file("scenes/main.scene.json", scene_with_script("scripts/e.js").dump());
    REQUIRE(h.start());
    REQUIRE(h.load_scene_now("scenes/main.scene.json").empty());
    h.step_frames(2);
    int typeErrors = 0;
    for (const auto& e : h.scripts.errors())
        if (e.message.find("TypeError") != std::string::npos) {
            ++typeErrors;
            CHECK(e.file == "scripts/e.js");
            CHECK(e.line == 4);  // the line of the source, though the source is not shipped
            CHECK(e.entityId == "p");
        }
    CHECK(typeErrors == 1);  // recorded once, like for a plain script

    // Also an error thrown while the module loads (top level code), and through an import.
    compiled(h, "scripts/lib.js", "export const x = 1;\nthrow new Error('boom at load');\n");
    compiled(h, "scripts/user.js",
             "import { Behaviour } from 'factoria';\nimport { x } from './lib.js';\nexport default class U extends "
             "Behaviour {}\n");
    h.file("scenes/user.scene.json", scene_with_script("scripts/user.js").dump());
    h.scripts.clear_errors();
    h.load_scene_now("scenes/user.scene.json");
    bool named = false;
    for (const auto& e : h.scripts.errors())
        if (e.message.find("boom at load") != std::string::npos) {
            named = true;
            CHECK(e.file == "scripts/lib.js");
            CHECK(e.line == 2);
        }
    CHECK(named);
}

TEST_CASE("bytecode: a script from another version, or a damaged one, fails with an error that says what to do") {
    TestHost h("bc_version");
    const std::string good = compiled(h, "scripts/a.js", "export const answer = 42;\n");

    // The tag names the versions that compiled the script; another FactorIA or QuickJS is refused before QuickJS sees the bytes.
    const std::string tag = script_bytecode_tag();
    std::string other = good;
    other.replace(10 + tag.find("FactorIA") + 7, 1, "B");  // "FactorIB ..."
    auto mismatch = script_bytecode_payload(other, "scripts/a.js");
    REQUIRE_FALSE(mismatch.ok());
    CHECK(mismatch.error().message.find("'scripts/a.js' was compiled by FactorIB") != std::string::npos);
    CHECK(mismatch.error().message.find("but this game runs " + tag) != std::string::npos);
    CHECK(mismatch.error().hint.find("Export the game again with this FactorIA version") != std::string::npos);
    CHECK(mismatch.error().hint.find("export.scriptBytecode: false") != std::string::npos);

    std::string newerFormat = good;
    newerFormat[7] = 9;
    auto format = script_bytecode_payload(newerFormat, "scripts/a.js");
    REQUIRE_FALSE(format.ok());
    CHECK(format.error().message.find("format 9") != std::string::npos);
    CHECK(format.error().hint.find("Export the game again") != std::string::npos);

    auto cut = script_bytecode_payload(good.substr(0, 11), "scripts/a.js");
    REQUIRE_FALSE(cut.ok());
    CHECK(cut.error().message.find("cut short") != std::string::npos);

    auto plain = script_bytecode_payload("export const a = 1;", "scripts/a.js");
    REQUIRE_FALSE(plain.ok());
    CHECK(plain.error().message.find("not a compiled script") != std::string::npos);

    // The game itself: the error is a script error that names the file and carries the hint, and nothing crashes.
    h.file("scripts/mismatch.js", other);
    h.file("scenes/main.scene.json", scene_with_script("scripts/mismatch.js").dump());
    REQUIRE(h.start());
    h.load_scene_now("scenes/main.scene.json");
    h.step_frames(1);
    REQUIRE_FALSE(h.scripts.errors().empty());
    CHECK(any_error_has(h, "was compiled by FactorIB"));
    CHECK(any_error_has(h, "Export the game again with this FactorIA version"));
    CHECK(any_error_has(h, "scripts/mismatch.js"));
    auto syntax = h.scripts.check_syntax("scripts/mismatch.js");  // what validate and the editor ask about a script
    REQUIRE_FALSE(syntax.ok());
    CHECK(syntax.error().message.find("was compiled by FactorIB") != std::string::npos);

    // Right tag, damaged bytecode: QuickJS refuses it (its own version and checksum checks), the error still says what to do.
    std::string damaged = good.substr(0, good.size() - 6);
    h.file("scripts/damaged.js", damaged);
    h.file("scenes/damaged.scene.json", scene_with_script("scripts/damaged.js").dump());
    h.scripts.clear_errors();
    h.load_scene_now("scenes/damaged.scene.json");
    h.step_frames(1);
    REQUIRE_FALSE(h.scripts.errors().empty());
    CHECK(any_error_has(h, "scripts/damaged.js"));
    CHECK(any_error_has(h, "Export the game again"));
}

TEST_CASE("bytecode: without debug info a module holds no source text and no line table") {
    const std::string source =
        "// UNIQUE_COMMENT_STRIPPED\nexport function explode(n) {\n  const unique_local_value = n * 2;\n  "
        "return unique_local_value.nothing.x;\n}\n";
    ScriptBytecodeOptions stripped;
    stripped.debugInfo = false;
    std::vector<std::string> imports;
    stripped.imports = &imports;
    const std::string withImports = "import { a } from './lib.js';\nimport 'factoria';\n" + source;
    auto kept = compile_script_bytecode(withImports, "scripts/very_unique_name.js");
    auto bare = compile_script_bytecode(withImports, "scripts/very_unique_name.js", stripped);
    REQUIRE(kept.ok());
    REQUIRE(bare.ok());
    const std::string k(kept->begin(), kept->end()), b(bare->begin(), bare->end());
    CHECK(k.find("very_unique_name.js") != std::string::npos);  // the default keeps it (file name and line table)
    CHECK(b.find("UNIQUE_COMMENT_STRIPPED") == std::string::npos);
    CHECK(b.find("explode") != std::string::npos);  // function names stay: they are what a frame shows
    // The module's own name stays (QuickJS names a module by it and resolves its imports against it); what goes is the
    // function-level file name and the line tables, so the stripped module is smaller.
    CHECK(imports == std::vector<std::string>{"scripts/lib.js", "factoria"});
    CHECK(b.size() < k.size());
}

TEST_CASE("bytecode: import() and import.meta are found in the source") {
    CHECK(script_needs_module_location("const m = await import('./a.js');"));
    CHECK(script_needs_module_location("x = import ( './a.js' )"));
    CHECK(script_needs_module_location("const u = import.meta.url;"));
    CHECK(script_needs_module_location("const u = import . meta;"));
    CHECK_FALSE(script_needs_module_location("import { a } from './a.js';\nexport const important = 1;\n"));
    CHECK_FALSE(script_needs_module_location("obj.import('x'); const reimport = 2;"));
}

TEST_CASE("bytecode: an error in a module without debug info shows function names only, and never a file:0") {
    TestHost h("bc_stripped");
    ScriptBytecodeOptions stripped;
    stripped.debugInfo = false;
    auto bytes =
        compile_script_bytecode("import { Behaviour } from 'factoria';\nfunction inner() { return this.nothing.x; }\n"
                                "export default class E extends Behaviour {\n  onUpdate() { inner.call(this); }\n}\n",
                                "scripts/e.js", stripped);
    REQUIRE(bytes.ok());
    h.file("scripts/e.js", std::string(bytes->begin(), bytes->end()));
    h.file("scenes/main.scene.json", scene_with_script("scripts/e.js").dump());
    REQUIRE(h.start());
    REQUIRE(h.load_scene_now("scenes/main.scene.json").empty());
    h.step_frames(2);
    int typeErrors = 0;
    for (const auto& e : h.scripts.errors())
        if (e.message.find("TypeError") != std::string::npos) {
            ++typeErrors;
            CHECK(e.line == 0);  // no line table: no invented line
            CHECK(e.column == 0);
            CHECK(e.file.rfind("scripts/e.js", 0) == 0);  // where the script ran (its behaviour), not a parsed frame
            CHECK(e.to_string().find(":0") == std::string::npos);
            CHECK(e.stack.find("at inner (<null>:0:1)") != std::string::npos);
            CHECK(e.stack.find("at onUpdate (<null>:0:1)") != std::string::npos);
            CHECK(e.stack.find("e.js") == std::string::npos);
        }
    CHECK(typeErrors == 1);
}

TEST_CASE("bytecode: a module compiled without debug info runs, imports each other and logs its build") {
    TestHost h("bc_stripped_run");
    ScriptBytecodeOptions stripped;
    stripped.debugInfo = false;
    auto lib = compile_script_bytecode("export const twice = (n) => n * 2;\n", "lib/util.js", stripped);
    auto main = compile_script_bytecode(
        "import { Behaviour } from 'factoria';\nimport { twice } from '../lib/util.js';\n"
        "export default class A extends Behaviour { onStart() { globalThis.V = twice(21); } }\n",
        "scripts/a.js", stripped);
    REQUIRE(lib.ok());
    REQUIRE(main.ok());
    h.file("lib/util.js", std::string(lib->begin(), lib->end()));
    h.file("scripts/a.js", std::string(main->begin(), main->end()));
    h.file("scenes/main.scene.json", scene_with_script("scripts/a.js").dump());
    h.file(kScriptBuildFile, "0123456789abcdef");  // what the export packs: the id of the map's build
    auto lines = std::make_shared<std::vector<std::string>>();
    auto mutex = std::make_shared<std::mutex>();
    const int sink = add_log_sink([lines, mutex](const LogEntry& e) {
        if (e.category == "script" && e.message.rfind("script build ", 0) == 0) {
            std::lock_guard<std::mutex> lock(*mutex);
            lines->push_back(e.message);
        }
    });
    REQUIRE(h.start());
    remove_log_sink(sink);
    {
        std::lock_guard<std::mutex> lock(*mutex);
        REQUIRE(lines->size() == 1);  // once at start
        CHECK(lines->front().rfind("script build 0123456789abcdef (", 0) == 0);
        CHECK(lines->front().find(".scriptmap.json") != std::string::npos);
    }
    REQUIRE(h.load_scene_now("scenes/main.scene.json").empty());
    h.step_frames(2);
    CHECK(h.scripts.errors().empty());
    CHECK(h.scripts.eval("globalThis.V")->get<int>() == 42);
}

TEST_CASE("bytecode: a game without a build id file logs no script build line") {
    TestHost h("bc_no_build_id");
    auto lines = std::make_shared<std::vector<std::string>>();
    auto mutex = std::make_shared<std::mutex>();
    const int sink = add_log_sink([lines, mutex](const LogEntry& e) {
        if (e.category == "script" && e.message.rfind("script build ", 0) == 0) {
            std::lock_guard<std::mutex> lock(*mutex);
            lines->push_back(e.message);
        }
    });
    REQUIRE(h.start());
    remove_log_sink(sink);
    std::lock_guard<std::mutex> lock(*mutex);
    CHECK(lines->empty());
}

TEST_CASE("bytecode: errors without a line table that share a message are told apart by their first frame") {
    TestHost h("bc_stripped_dedup");
    ScriptBytecodeOptions stripped;
    stripped.debugInfo = false;
    auto bytes = compile_script_bytecode(
        "import { Behaviour } from 'factoria';\nfunction firstFailure() { return this.nothing.x; }\n"
        "function secondFailure() { return this.nothing.x; }\n"
        "export default class E extends Behaviour {\n  onStart() { firstFailure.call(this); }\n"
        "  onUpdate() { secondFailure.call(this); }\n}\n",
        "scripts/e.js", stripped);
    REQUIRE(bytes.ok());
    h.file("scripts/e.js", std::string(bytes->begin(), bytes->end()));
    h.file("scenes/main.scene.json", scene_with_script("scripts/e.js").dump());
    REQUIRE(h.start());
    REQUIRE(h.load_scene_now("scenes/main.scene.json").empty());
    h.step_frames(3);
    int first = 0, second = 0, total = 0;
    for (const auto& e : h.scripts.errors()) {
        if (e.message.find("TypeError") == std::string::npos) continue;
        ++total;
        CHECK(e.line == 0);
        first += e.stack.find("at firstFailure") != std::string::npos ? 1 : 0;
        second += e.stack.find("at secondFailure") != std::string::npos ? 1 : 0;
    }
    CHECK(total == 2);  // one message, two functions, each reported once (not once per frame)
    CHECK(first == 1);
    CHECK(second == 1);
}

TEST_CASE("bytecode: a native frame before the first line-less frame does not hide the function in the dedup key") {
    TestHost h("bc_stripped_native_dedup");
    ScriptBytecodeOptions stripped;
    stripped.debugInfo = false;
    auto bytes = compile_script_bytecode(
        "import { Behaviour } from 'factoria';\nfunction firstFailure() { return JSON.parse('{'); }\n"
        "function secondFailure() { return JSON.parse('{'); }\n"
        "export default class E extends Behaviour {\n  onStart() { firstFailure(); }\n"
        "  onUpdate() { secondFailure(); }\n}\n",
        "scripts/e.js", stripped);
    REQUIRE(bytes.ok());
    h.file("scripts/e.js", std::string(bytes->begin(), bytes->end()));
    h.file("scenes/main.scene.json", scene_with_script("scripts/e.js").dump());
    REQUIRE(h.start());
    REQUIRE(h.load_scene_now("scenes/main.scene.json").empty());
    h.step_frames(3);
    int first = 0, second = 0;
    for (const auto& e : h.scripts.errors()) {
        first += e.stack.find("at firstFailure") != std::string::npos ? 1 : 0;
        second += e.stack.find("at secondFailure") != std::string::npos ? 1 : 0;
    }
    CHECK(first == 1);
    CHECK(second == 1);
}
