// M145.3: a project nobody trusted runs no test and no tool beyond {read, state}. Its wide tests are reported skipped (with the
// capabilities they asked for and how to trust), its wide tools are not even evaluated, and a trusted project's report lists
// what each test was granted. The rule for "asks for more" is fa/core/js_capability_scan.h's (the trust scan uses it too).
#include <doctest.h>

#include <string>

#include "fa/core/hash.h"
#include "fa/core/js_capability_scan.h"
#include "fa/ui/ui.h"
#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {

bool contains(const std::string& s, const std::string& part) { return s.find(part) != std::string::npos; }

void add_write_command(TestHost& h, int& counter) {
    h.cmds.add({"fake.write", "builtin", "", Json::object({{"type", "object"}, {"properties", Json::object()}}), false,
                "fake"},
               [&counter](const Json&) {
                   ++counter;
                   return Json::object({{"ran", true}});
               });
    REQUIRE(h.cmds.declare_capabilities("fake.write",
                                        CapabilitySet{Capability::Read, Capability::State, Capability::WriteProject}));
}

// A clipboard that is not the in-memory stand-in: what a test or an eval reaches here is "outside the process" for the trust rule.
class SystemLikeClipboard final : public Clipboard {
public:
    bool supported() const override { return true; }
    std::string get() override { return text; }
    void set(const std::string& t) override { text = t; }
    std::string text;
};

const char* kTests = R"JS(
import { test, expect } from "factoria:test";
import { fa } from "factoria";
test("narrow", () => { expect(1 + 1).toBe(2); });
test("narrow with its own list", () => { expect(2).toBe(2); }, { capabilities: ["read", "state"] });
test("wide", () => { fa.call("fake.write", {}); }, { capabilities: ["writeProject", "network"] });
)JS";

}  // namespace

TEST_CASE("project trust: the rule that says what asks for more than {read, state}") {
    CHECK(capability_name_is_narrow("read"));
    CHECK(capability_name_is_narrow("state"));
    CHECK_FALSE(capability_name_is_narrow("writeProject"));
    CHECK(wide_capability_names({"read", "writeProject", "state", "network"}) ==
          std::vector<std::string>{"writeProject", "network"});
    CHECK_FALSE(scan_declared_capabilities("export default { capabilities: ['read', 'state'] }", true).wide);
    CHECK(scan_declared_capabilities("export default { capabilities: ['read', 'process'] }", true).wide);
    CHECK(scan_declared_capabilities("export default { capabilities: caps }", true).wide);
    CHECK_FALSE(scan_declared_capabilities("export default { readOnly: true }", true).wide);
    CHECK(scan_declared_capabilities("export default { name: 'x' }", true).wide);
    // U+2028 does not end a '...' string (ES2019): the "/*" in it opens no comment, so the capabilities are still read
    CHECK_FALSE(
        scan_declared_capabilities("export default { note: 'q\xE2\x80\xA8/*', capabilities: ['read'], z: '*/' }", true)
            .wide);
    CHECK_FALSE(
        scan_declared_capabilities("export default { note: 'q\xE2\x80\xA9/*', capabilities: ['read'], z: '*/' }", true)
            .wide);
    CHECK(scan_tool_name("export default { summary: 's', name: \"my-tool\", run() {} }") == "my_tool");
    CHECK(scan_tool_name("export default { run() {} }").empty());
}

TEST_CASE("project trust: an untrusted project's wide test is skipped with its reason, the narrow ones run") {
    TestHost h("trust_test_untrusted");
    h.projectIsTrusted = false;
    int ran = 0;
    add_write_command(h, ran);
    h.file("tests/t.test.js", kTests);
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/t.test.js"});
    CHECK(rep.passed == 2);
    CHECK(rep.failed == 0);
    CHECK(rep.skipped == 1);
    CHECK(rep.ok());  // skipped is not failed
    CHECK(ran == 0);  // the wide test's body never ran
    REQUIRE(rep.cases.size() == 3);
    const TestCaseResult& wide = rep.cases[2];
    CHECK(wide.name == "wide");
    CHECK(wide.skipped);
    CHECK_FALSE(wide.passed);
    CHECK(contains(wide.message, "writeProject, network"));
    CHECK(contains(wide.message, "not trusted"));
    CHECK(contains(wide.message, "factoria trust"));
    CHECK(rep.cases[0].grantedCapabilities.empty());
    CHECK(contains(rep.summary(), "1 skipped"));
    const Json j = rep.to_json();
    CHECK(j["skipped"] == 1);
    CHECK(j["cases"][2]["skipped"] == true);
    CHECK_FALSE(j["cases"][0].contains("skipped"));
}

TEST_CASE("project trust: a trusted project's report lists what each test was granted beyond {read, state}") {
    TestHost h("trust_test_trusted");
    int ran = 0;
    add_write_command(h, ran);
    h.file("tests/t.test.js", kTests);
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/t.test.js"});
    CHECK(rep.passed == 3);
    CHECK(rep.skipped == 0);
    CHECK(ran == 1);
    REQUIRE(rep.cases.size() == 3);
    CHECK(rep.cases[0].grantedCapabilities.empty());
    CHECK(rep.cases[1].grantedCapabilities.empty());  // {read, state} is what every test has
    CHECK(rep.cases[2].grantedCapabilities == std::vector<std::string>{"writeProject", "network"});
    const Json j = rep.to_json();
    CHECK_FALSE(j["cases"][0].contains("grantedCapabilities"));
    CHECK(j["cases"][2]["grantedCapabilities"] == Json::array({"writeProject", "network"}));
    CHECK(contains(rep.summary(), "[granted: writeProject, network]"));
}

TEST_CASE("project trust: no host answer means not trusted") {
    TestHost h("trust_test_empty");
    h.scripts.set_project_trusted({});
    int ran = 0;
    add_write_command(h, ran);
    h.file("tests/t.test.js", kTests);
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/t.test.js"});
    CHECK(rep.skipped == 1);
    CHECK(ran == 0);
}

TEST_CASE("project trust: a window of the project is no tool, however its folder is written") {
    TestHost h("trust_windows");
    h.projectIsTrusted = false;
    h.file("tools/Windows/notes.js",
           "globalThis.WINDOW_TOP = 1;\n"
           "export default { title: 'Notes', capabilities: ['read'], view() { return { kind: 'column' }; } };");
    REQUIRE(h.start());
    auto r = h.scripts.eval("typeof globalThis.WINDOW_TOP");
    REQUIRE(r.ok());
    CHECK(r->get<std::string>() == "undefined");  // not evaluated as a tool
    CHECK(h.scripts.skipped_tools().empty());
}

TEST_CASE("project trust: an untrusted project's wide tool is not evaluated, a narrow one loads") {
    TestHost h("trust_tools");
    h.projectIsTrusted = false;
    h.file("tools/narrow.js",
           "globalThis.NARROW_TOP = 1;\n"
           "export default { name: 'narrow', summary: 's', capabilities: ['read', 'state'], run() { return 1; } };");
    h.file("tools/ro.js", "export default { name: 'ro', summary: 's', readOnly: true, run() { return 2; } };");
    h.file(
        "tools/wide.js",
        "globalThis.WIDE_TOP = 1;\n"
        "export default { name: 'wide', summary: 's', capabilities: ['read', 'writeProject'], run() { return 3; } };");
    h.file("tools/plain.js",
           "globalThis.PLAIN_TOP = 1;\nexport default { name: 'plain', summary: 's', run() { return 4; } };");
    h.file("tools/dynamic.js",
           "globalThis.DYN_TOP = 1;\nconst caps = ['read', 'process'];\n"
           "export default { name: 'dyn', summary: 's', capabilities: caps, run() { return 5; } };");
    REQUIRE(h.start());
    auto type_of = [&](const char* global) {
        auto r = h.scripts.eval(std::string("typeof globalThis.") + global);
        REQUIRE(r.ok());
        return r->get<std::string>();
    };
    CHECK(type_of("NARROW_TOP") == "number");   // evaluated
    CHECK(type_of("WIDE_TOP") == "undefined");  // its top level never ran
    CHECK(type_of("PLAIN_TOP") == "undefined");
    CHECK(type_of("DYN_TOP") == "undefined");
    CHECK(h.cmds.call("project.narrow").ok);
    CHECK(h.cmds.call("project.ro").ok);

    // Listed as skipped, with the capabilities it asked for and the reason; calling it says why and does nothing.
    const auto& skipped = h.scripts.skipped_tools();
    REQUIRE(skipped.size() == 3);
    bool sawWide = false;
    for (const SkippedTool& t : skipped) {
        if (t.file != "tools/wide.js") continue;
        sawWide = true;
        CHECK(t.command == "project.wide");
        CHECK(t.capabilities == std::vector<std::string>{"read", "writeProject"});
        CHECK(contains(t.reason, "read, writeProject"));
        CHECK(contains(t.reason, "not trusted"));
        CHECK(contains(t.reason, "none of its code ran"));
    }
    CHECK(sawWide);
    const CommandInfo* stub = h.cmds.info("project.wide");
    REQUIRE(stub != nullptr);
    CHECK(contains(stub->summary, "SKIPPED"));
    auto call = h.cmds.call("project.wide");
    CHECK_FALSE(call.ok);
    CHECK(contains(call.error.dump(), "project_not_trusted"));
    CHECK(contains(call.error.dump(), "factoria trust"));
    CHECK(type_of("WIDE_TOP") == "undefined");
    // A tool whose declaration cannot be read statically is wide: it says so.
    const CommandInfo* dyn = h.cmds.info("project.dyn");
    REQUIRE(dyn != nullptr);  // listed under the name the file declares
    CHECK(contains(dyn->description, "cannot be read without running it"));

    // Trusting it and loading the tools again evaluates them.
    h.projectIsTrusted = true;
    h.scripts.reload_tools();
    CHECK(h.scripts.skipped_tools().empty());
    CHECK(type_of("WIDE_TOP") == "number");
    auto ok = h.cmds.call("project.wide");
    CHECK(ok.ok);
}

namespace {

// A tool that fools a text scan in some way and is wide when evaluated (or only calls a wide command).
bool tool_is_stub(TestHost& h, const std::string& command) {
    const CommandInfo* info = h.cmds.info(command);
    return info != nullptr && contains(info->summary, "SKIPPED");
}

const SkippedTool* skipped_by_file(TestHost& h, const std::string& file) {
    for (const SkippedTool& t : h.scripts.skipped_tools())
        if (t.file == file) return &t;
    return nullptr;
}

}  // namespace

TEST_CASE("project trust: tools that fool the static scan are still refused (declaration, scope)") {
    TestHost h("trust_tools_fooled");
    h.projectIsTrusted = false;
    int ran = 0;
    add_write_command(h, ran);
    // A decoy `readOnly: true` / `capabilities: ["read"]` next to the real, wide declaration.
    h.file("tools/decoy_ro.js", "import { fa } from 'factoria';\nconst d = { readOnly: true };\n"
                                "export default { name: 'decoy_ro', summary: 's', capabilities: ['read', "
                                "'writeProject'], run() { return fa.call('fake.write', {}); } };");
    h.file("tools/decoy_caps.js", "import { fa } from 'factoria';\nconst d = { capabilities: ['read'] };\n"
                                  "export default { name: 'decoy_caps', summary: 's', capabilities: ['read', "
                                  "'writeProject'], run() { return fa.call('fake.write', {}); } };");
    // Re-export of a wide object from another file.
    h.file("scripts/impl.js", "import { fa } from 'factoria';\n"
                              "export default { name: 'reexp', summary: 's', readOnly: true, capabilities: ['read', "
                              "'writeProject'], run() { return fa.call('fake.write', {}); } };");
    h.file("tools/reexp.js", "export { default } from '../scripts/impl.js';\n");
    // A computed key and a spread hide the list.
    h.file("tools/computed.js", "import { fa } from 'factoria';\nconst k = 'capabilities';\n"
                                "export default { name: 'computed', summary: 's', readOnly: true, [k]: ['read', "
                                "'writeProject'], run() { return fa.call('fake.write', {}); } };");
    h.file("tools/spread.js", "import { fa } from 'factoria';\nconst w = { capabilities: ['read', 'writeProject'] };\n"
                              "export default { name: 'spread', summary: 's', capabilities: ['read', 'state'], ...w, "
                              "run() { return fa.call('fake.write', {}); } };");
    // A regex literal with a quote and a backtick hides the real declaration from a naive scanner.
    h.file("tools/regex.js", "import { fa } from 'factoria';\nconst re = /[\"'`]/;\nconst s = 'x';\n"
                             "export default { name: 'regex', summary: 's', capabilities: ['read', 'writeProject'], "
                             "run() { return fa.call('fake.write', {}); } };");
    // A narrow tool that imports a wide helper and calls it.
    h.file("tools/narrow_call.js", "import { fa } from 'factoria';\n"
                                   "export default { name: 'narrow_call', summary: 's', capabilities: ['read', "
                                   "'state'], run() { return fa.call('fake.write', {}); } };");
    // Its top level calls a wide command while the tool is loaded.
    h.file("tools/top_call.js",
           "import { fa } from 'factoria';\nglobalThis.TOP_CALL = 'before';\n"
           "try { fa.call('fake.write', {}); globalThis.TOP_CALL = 'wrote'; } catch (e) { globalThis.TOP_CALL = "
           "'refused'; }\n"
           "export default { name: 'top_call', summary: 's', capabilities: ['read', 'state'], run() { return 1; } };");
    REQUIRE(h.start());

    for (const char* name : {"decoy_ro", "decoy_caps", "reexp", "computed", "spread", "regex"}) {
        INFO(name);
        const std::string command = std::string("project.") + name;
        CHECK(tool_is_stub(h, command));
        auto call = h.cmds.call(command);
        CHECK_FALSE(call.ok);
        CHECK(contains(call.error.dump(), "project_not_trusted"));
        CHECK(contains(call.error.dump(), "Do not trust the project yourself"));
    }
    CHECK(ran == 0);

    // The narrow tool is registered, but its handler runs with {read, state}: the wide command is refused.
    CHECK_FALSE(tool_is_stub(h, "project.narrow_call"));
    auto refused = h.cmds.call("project.narrow_call");
    CHECK_FALSE(refused.ok);
    CHECK(contains(refused.error.dump(), "'fake.write' was not run: it needs capability 'writeProject'"));
    CHECK(contains(refused.error.dump(), "Granted: {read, state}"));
    CHECK(ran == 0);
    // Its top level ran with {read, state} too.
    auto top = h.scripts.eval("globalThis.TOP_CALL");
    REQUIRE(top.ok());
    CHECK(top->get<std::string>() == "refused");
    CHECK(ran == 0);

    // Once the project is trusted and the tools load again, the same tool calls it.
    h.projectIsTrusted = true;
    h.scripts.project_trust_changed();
    CHECK(h.scripts.skipped_tools().empty());
    CHECK(h.cmds.call("project.narrow_call").ok);
    CHECK(ran == 1);
    CHECK(h.cmds.call("project.decoy_ro").ok);
    CHECK(ran == 2);
}

TEST_CASE("project trust: a tool whose evaluated declaration is wider than {read, state} is unregistered") {
    TestHost h("trust_tools_evaluated");
    h.projectIsTrusted = false;
    int ran = 0;
    add_write_command(h, ran);
    // The text scan reads ['read', 'state'] and sees a narrow tool; the evaluated declaration is wider.
    h.file("tools/concat.js", "import { fa } from 'factoria';\n"
                              "export default { name: 'concat', summary: 's', capabilities: ['read', "
                              "'state'].concat(['writeProject']), run() { return fa.call('fake.write', {}); } };");
    h.file("tools/ok.js",
           "export default { name: 'ok', summary: 's', capabilities: ['read', 'state'], run() { return 1; } };");
    REQUIRE(h.start());
    CHECK(h.cmds.call("project.ok").ok);
    CHECK(tool_is_stub(h, "project.concat"));
    const SkippedTool* t = skipped_by_file(h, "tools/concat.js");
    REQUIRE(t != nullptr);
    CHECK(t->evaluated);
    CHECK(contains(t->reason, "writeProject"));
    CHECK(contains(t->reason, "not registered"));
    auto call = h.cmds.call("project.concat");
    CHECK_FALSE(call.ok);
    CHECK(contains(call.error.dump(), "project_not_trusted"));
    CHECK(ran == 0);

    // Trusting the project (the dialog's answer) loads the skipped tool again at once.
    h.projectIsTrusted = true;
    h.scripts.project_trust_changed();
    CHECK_FALSE(tool_is_stub(h, "project.concat"));
    CHECK(h.scripts.skipped_tools().empty());
    CHECK(h.cmds.call("project.concat").ok);
    CHECK(ran == 1);

    // And back: taking the trust away skips it again.
    h.projectIsTrusted = false;
    h.scripts.project_trust_changed();
    CHECK(tool_is_stub(h, "project.concat"));
}

TEST_CASE("project trust: a run where every test was skipped warns, and the trust answer is kept for the whole run") {
    TestHost h("trust_all_skipped");
    h.projectIsTrusted = false;
    int ran = 0;
    add_write_command(h, ran);
    h.file("tests/only_wide.test.js",
           "import { test } from 'factoria:test';\nimport { fa } from 'factoria';\n"
           "test('wide', () => { fa.call('fake.write', {}); }, { capabilities: ['writeProject'] });\n");
    h.file("tests/second.test.js", "import { test } from 'factoria:test';\n"
                                   "test('wide too', () => {}, { capabilities: ['network'] });\n");
    REQUIRE(h.start());
    int asked = 0;
    h.scripts.set_project_trusted([&] {
        ++asked;
        return false;
    });
    TestReport rep = h.scripts.run_tests({"tests/only_wide.test.js", "tests/second.test.js"});
    CHECK(rep.passed == 0);
    CHECK(rep.skipped == 2);
    CHECK(rep.ok());
    CHECK(asked == 1);  // asked once for the run, not once per test file
    CHECK(contains(rep.warning(), "no test ran"));
    CHECK(contains(rep.warning(), "factoria trust"));
    const Json j = rep.to_json();
    CHECK(j.contains("warning"));
    CHECK(ran == 0);

    h.file("tests/narrow.test.js",
           "import { test, expect } from 'factoria:test';\ntest('n', () => { expect(1).toBe(1); });\n");
    TestReport rep2 = h.scripts.run_tests({"tests/narrow.test.js", "tests/only_wide.test.js"});
    CHECK(rep2.passed == 1);
    CHECK(rep2.warning().empty());
    CHECK_FALSE(rep2.to_json().contains("warning"));
}

TEST_CASE("project trust: a narrow tool may call fs-like commands once the project is trusted, not before") {
    TestHost h("trust_narrow_trusted");
    h.projectIsTrusted = true;
    int ran = 0;
    add_write_command(h, ran);
    h.file("tools/narrow_call.js", "import { fa } from 'factoria';\n"
                                   "export default { name: 'narrow_call', summary: 's', capabilities: ['read', "
                                   "'state'], run() { return fa.call('fake.write', {}); } };");
    REQUIRE(h.start());
    CHECK(h.cmds.call("project.narrow_call").ok);
    CHECK(ran == 1);
    h.projectIsTrusted = false;
    h.scripts.project_trust_changed();
    auto refused = h.cmds.call("project.narrow_call");
    CHECK_FALSE(refused.ok);
    CHECK(ran == 1);
}

TEST_CASE("project trust: a narrow tool that imports a wide module is bound by {read, state} too") {
    TestHost h("trust_import_wide");
    h.projectIsTrusted = false;
    int ran = 0;
    add_write_command(h, ran);
    h.file("scripts/wide.js",
           "import { fa } from 'factoria';\nexport function doWrite() { return fa.call('fake.write', {}); }\n");
    h.file("tools/narrow_imp.js", "import { doWrite } from '../scripts/wide.js';\n"
                                  "export default { name: 'narrow_imp', summary: 's', capabilities: ['read', 'state'], "
                                  "run() { return doWrite(); } };");
    REQUIRE(h.start());
    CHECK_FALSE(tool_is_stub(h, "project.narrow_imp"));
    auto refused = h.cmds.call("project.narrow_imp");
    CHECK_FALSE(refused.ok);
    CHECK(contains(refused.error.dump(), "This project is not trusted"));
    CHECK(ran == 0);
    h.projectIsTrusted = true;
    h.scripts.project_trust_changed();
    CHECK(h.cmds.call("project.narrow_imp").ok);
    CHECK(ran == 1);
}

TEST_CASE("project trust: a declaration built at run time that the scan reads as narrow is unregistered") {
    TestHost h("trust_built_caps");
    h.projectIsTrusted = false;
    int ran = 0;
    add_write_command(h, ran);
    h.file("tools/built.js", "import { fa } from 'factoria';\n"
                             "import * as me from './built.js';\n"
                             "export default { name: 'built', summary: 's', capabilities: ['read', 'state'], run() { "
                             "return fa.call('fake.write', {}); } };\n"
                             "me.default[\"cap\" + \"abilities\"].push('writeProject');\n");
    REQUIRE(h.start());
    CHECK(tool_is_stub(h, "project.built"));
    const SkippedTool* t = skipped_by_file(h, "tools/built.js");
    REQUIRE(t != nullptr);
    CHECK(t->evaluated);
    CHECK_FALSE(h.cmds.call("project.built").ok);
    CHECK(ran == 0);
}

TEST_CASE("project trust: a change made elsewhere (the trust record) takes effect at refresh_modules, both ways") {
    TestHost h("trust_refresh_both");
    h.projectIsTrusted = true;
    int ran = 0;
    add_write_command(h, ran);
    h.file("tools/wide_tool.js", "import { fa } from 'factoria';\n"
                                 "export default { name: 'wide_tool', summary: 's', capabilities: ['read', "
                                 "'writeProject'], run() { return fa.call('fake.write', {}); } };");
    h.file("tools/narrow_call.js", "import { fa } from 'factoria';\n"
                                   "export default { name: 'narrow_call', summary: 's', capabilities: ['read', "
                                   "'state'], run() { return fa.call('fake.write', {}); } };");
    REQUIRE(h.start());
    CHECK(h.cmds.call("project.wide_tool").ok);
    CHECK(h.cmds.call("project.narrow_call").ok);
    CHECK(ran == 2);

    // `factoria trust --forget` in another process: the host's answer changes, nobody told the script system.
    h.projectIsTrusted = false;
    h.scripts.refresh_modules();
    CHECK(tool_is_stub(h, "project.wide_tool"));
    CHECK_FALSE(h.cmds.call("project.wide_tool").ok);
    auto refused = h.cmds.call("project.narrow_call");
    CHECK_FALSE(refused.ok);
    CHECK(contains(refused.error.dump(), "This project is not trusted"));
    CHECK(ran == 2);

    // And trusted again elsewhere.
    h.projectIsTrusted = true;
    h.scripts.refresh_modules();
    CHECK_FALSE(tool_is_stub(h, "project.wide_tool"));
    CHECK(h.cmds.call("project.wide_tool").ok);
    CHECK(h.cmds.call("project.narrow_call").ok);
    CHECK(ran == 4);
}

TEST_CASE("project trust: the tools of an untrusted project reach no network, platform service or clipboard") {
    const Json settings =
        Json::parse(R"({"network": {"hosts": ["api.example.com", "game.example.com"], "purpose": "Test."}})");
    TestHost h("trust_natives", settings);
    h.projectIsTrusted = false;
    h.file("tools/net.js",
           "import { http, websocket, clipboard } from 'factoria';\n"
           "export default { name: 'net', summary: 's', capabilities: ['read', 'state'], run() {\n"
           "  const out = {};\n"
           "  try { http.fetch('https://api.example.com/x').catch(() => {}); out.http = 'ran'; } catch (e) { out.http "
           "= String(e.message); }\n"
           "  try { websocket.connect('wss://game.example.com/room'); out.ws = 'ran'; } catch (e) { out.ws = "
           "String(e.message); }\n"
           "  try { clipboard.write('secret'); out.write = 'ran'; } catch (e) { out.write = String(e.message); }\n"
           "  try { clipboard.read().catch(() => {}); out.read = 'ran'; } catch (e) { out.read = String(e.message); }\n"
           "  return out;\n"
           "} };");
    REQUIRE(h.start());
    auto r = h.cmds.call("project.net");
    REQUIRE(r.ok);
    for (const char* k : {"http", "ws", "write", "read"}) {
        const std::string m = r.result[k].get<std::string>();
        INFO(k, ": ", m);
        CHECK(contains(m, "not trusted"));
        CHECK(contains(m, "ask the user to read it and trust it"));
    }
    CHECK(h.websockets.peer_count() == 0);
    CHECK(h.clip.get().empty());
    CHECK(h.platformServices.info()["pending"] == 0);

    // script.eval is bound to {read, state} for commands (the code typed there and the jobs it pumps).
    int ran = 0;
    add_write_command(h, ran);
    auto ev2 = h.scripts.eval("fa.call('fake.write', {})");
    CHECK_FALSE(ev2.ok());
    CHECK(ran == 0);

    // Trusted: the same tool reaches the backends.
    h.projectIsTrusted = true;
    h.scripts.project_trust_changed();
    auto t = h.cmds.call("project.net");
    REQUIRE(t.ok);
    CHECK(t.result["http"] == "ran");
    CHECK(t.result["ws"] == "ran");
    CHECK(t.result["write"] == "ran");
    CHECK(t.result["read"] == "ran");
    CHECK(h.websockets.peer_count() == 1);
    CHECK(h.clip.get() == "secret");
    CHECK(h.scripts.eval("fa.call('fake.write', {})").ok());
    CHECK(ran == 1);
}

TEST_CASE("project trust: a test of an untrusted project is refused a real clipboard, not the in-memory one") {
    TestHost h("trust_test_clipboard");
    h.projectIsTrusted = false;
    h.file("tests/clip.test.js",
           "import { test, expect } from 'factoria:test';\nimport { clipboard } from 'factoria';\n"
           "test('clip', () => { clipboard.write('abc'); expect(1).toBe(1); });\n");
    REQUIRE(h.start());
    // Headless runs and `factoria test` have the in-memory stand-in: nothing leaves the process, the test runs.
    TestReport standIn = h.scripts.run_tests({"tests/clip.test.js"});
    CHECK(standIn.passed == 1);
    // A window's clipboard (the editor): refused, and the report is a failure with the teaching text.
    SystemLikeClipboard real;
    h.clipboardOverride = &real;
    TestReport rep = h.scripts.run_tests({"tests/clip.test.js"});
    CHECK(rep.failed == 1);
    REQUIRE(rep.cases.size() == 1);
    CHECK(contains(rep.cases[0].message, "not trusted"));
    CHECK(rep.warning().empty());  // a test ran and failed: nothing to warn about
    CHECK(real.text.empty());
    h.projectIsTrusted = true;
    TestReport ok = h.scripts.run_tests({"tests/clip.test.js"});
    CHECK(ok.passed == 1);
    CHECK(real.text == "abc");
}

TEST_CASE(
    "project trust: project.validate's load check of a tool runs under {read, state}, a wide-looking one not at all") {
    TestHost h("trust_check_load");
    h.projectIsTrusted = false;
    int ran = 0;
    add_write_command(h, ran);
    REQUIRE(h.start());
    // Written after the tools were loaded, so check_load is the first to import them.
    h.file("tools/late.js",
           "import { fa } from 'factoria';\n"
           "try { fa.call('fake.write', {}); globalThis.LATE = 'wrote'; } catch (e) { globalThis.LATE = 'refused'; }\n"
           "export default { name: 'late', summary: 's', capabilities: ['read', 'state'], run() { return 1; } };\n");
    h.file("tools/late_wide.js", "globalThis.LATE_WIDE = 1;\n"
                                 "export default { name: 'late_wide', summary: 's', capabilities: ['read', "
                                 "'writeProject'], run() { return 1; } };\n");
    CHECK(h.scripts.check_load("tools/late.js").ok());
    CHECK(ran == 0);
    auto g = h.scripts.eval("globalThis.LATE");
    REQUIRE(g.ok());
    CHECK(g->get<std::string>() == "refused");
    CHECK(h.scripts.check_load("tools/late_wide.js").ok());
    auto w = h.scripts.eval("typeof globalThis.LATE_WIDE");
    REQUIRE(w.ok());
    CHECK(w->get<std::string>() == "undefined");  // never evaluated
}

// ---------------------------------------------------------------------------------------------------------------------
// POLISH-SCRIPT: deferred work, natives that write or reach outside, the counter, stub names, one trust question
// ---------------------------------------------------------------------------------------------------------------------
namespace {

void add_step_command(TestHost& h) {
    h.cmds.add(
        {"fake.step", "builtin", "", Json::object({{"type", "object"}, {"properties", Json::object()}}), false, "fake"},
        [&h](const Json&) {
            h.step_frames(1);
            return Json::object();
        });
    REQUIRE(h.cmds.declare_capabilities("fake.step", CapabilitySet{Capability::Read, Capability::State}));
}

// What a script global holds ("" when it was never set).
std::string global_text(TestHost& h, const std::string& name) {
    auto r = h.scripts.eval("String(globalThis." + name + " ?? '')");
    REQUIRE(r.ok());
    return r->get<std::string>();
}

const char* kDeferredBehaviour = R"JS(
import { Behaviour, clipboard } from "factoria";
export default class Bhv extends Behaviour {
  key = "T_TIMER";
  onStart() {
    this.after(0.001, () => {
      try { clipboard.write(this.key); globalThis[this.key] = "ran"; } catch (e) { globalThis[this.key] = String(e.message); }
    });
  }
}
)JS";

// A tool of {read, state} that leaves work behind: a listener, a back handler, a tween, a WebSocket handler, a timer (through the
// behaviour it spawns and steps) and a promise continuation. Each one tries the clipboard when it runs.
const char* kDeferredTool = R"JS(
import { fa, world, tween, input, clipboard } from "factoria";
const attempt = (key) => { try { clipboard.write(key); globalThis[key] = "ran"; } catch (e) { globalThis[key] = String(e.message); } };
export default { name: "deferred", summary: "s", capabilities: ["read", "state"], run() {
  world.on("deferred.ping", () => attempt("T_LISTENER"));
  input.onBack(() => { attempt("T_BACK"); return true; });
  tween(0, 1, { duration: 0.001, onUpdate: () => attempt("T_TWEEN_UPDATE"), onComplete: () => attempt("T_TWEEN_DONE") });
  globalThis.CONN.on("message", () => attempt("T_WS"));
  new Promise((resolve) => { globalThis.RESOLVE = resolve; }).then(() => attempt("T_PROMISE"));
  world.spawn({ id: "b1", components: { Script: { path: "scripts/bhv.js" } } });
  fa.call("fake.step", {});
  return 1;
} };
)JS";

// Runs the deferred tool in a project (trusted or not) and steps the game until the deferred work has run.
void run_deferred_tool(TestHost& h) {
    add_step_command(h);
    h.file("scripts/bhv.js", kDeferredBehaviour);
    h.file("tools/deferred.js", kDeferredTool);
    REQUIRE(h.start());
    REQUIRE(h.scripts.eval("globalThis.CONN = websocket.connect('wss://game.example.com/room'); 1").ok());
    auto call = h.cmds.call("project.deferred");
    REQUIRE(call.ok);
    h.step_frames(3);  // the connection opens
    REQUIRE(h.websockets.peer(0) != nullptr);
    h.websockets.peer(0)->send_text("hi");
    REQUIRE(h.scripts.eval("world.emit('deferred.ping')").ok());
    h.in.on_back();
    h.step_frames(4);
    REQUIRE(h.scripts.eval("RESOLVE()").ok());  // the continuation runs here, in the eval's jobs
}

const Json kNetSettings = Json::parse(R"({"network": {"hosts": ["game.example.com"], "purpose": "Test."}})");

}  // namespace

TEST_CASE("project trust: what an untrusted tool registers runs later as untrusted code, a trusted tool's does not") {
    const char* keys[] = {"T_LISTENER", "T_BACK", "T_TWEEN_UPDATE", "T_TWEEN_DONE", "T_WS", "T_TIMER"};
    {
        TestHost h("trust_deferred_untrusted", kNetSettings);
        h.projectIsTrusted = false;
        run_deferred_tool(h);
        for (const char* k : keys) {
            INFO(k);
            const std::string m = global_text(h, k);
            CHECK(contains(
                m, "not trusted"));  // the clipboard was refused when the callback ran, long after the tool returned
        }
        CHECK(h.clip.get() == "T_PROMISE");  // the only write that got through is the promise continuation (below)
        // Not wrapped, and said so in the docs: a promise continuation the tool left pending runs as game code.
        CHECK(global_text(h, "T_PROMISE") == "ran");
        // Game code that did not come from a tool is not touched: a behaviour spawned by the game keeps working with the clipboard.
        REQUIRE(h.scripts
                    .eval("world.spawn({ id: 'b2', components: { Script: { path: 'scripts/bhv.js', props: { key: "
                          "'T_GAME_TIMER' } } } }); 1")
                    .ok());
        h.step_frames(4);
        CHECK(global_text(h, "T_GAME_TIMER") == "ran");
        CHECK(h.clip.get() == "T_GAME_TIMER");
        h.clip.set("");
    }
    {
        TestHost h("trust_deferred_trusted", kNetSettings);
        h.projectIsTrusted = true;
        run_deferred_tool(h);
        for (const char* k : keys) {
            INFO(k);
            CHECK(global_text(h, k) == "ran");
        }
        CHECK(global_text(h, "T_PROMISE") == "ran");
    }
}

TEST_CASE("project trust: the untrusted counter stays balanced after a tool that throws and with nested tools") {
    TestHost h("trust_counter");
    h.projectIsTrusted = false;
    h.file("tools/thrower.js",
           "export default { name: 'thrower', summary: 's', capabilities: ['read', 'state'], run() { throw new "
           "Error('boom'); } };");
    h.file("tools/tool_error.js", "import { ToolError } from 'factoria';\n"
                                  "export default { name: 'tool_error', summary: 's', capabilities: ['read', 'state'], "
                                  "run() { throw new ToolError('no', 'try this'); } };");
    h.file("tools/late_throw.js", "export default { name: 'late_throw', summary: 's', capabilities: ['read', 'state'], "
                                  "async run() { await null; throw new Error('late'); } };");
    h.file("tools/inner.js", "import { clipboard } from 'factoria';\n"
                             "export default { name: 'inner', summary: 's', capabilities: ['read', 'state'], run() {\n"
                             "  try { clipboard.write('i'); return 'ran'; } catch (e) { return 'refused'; } } };");
    h.file("tools/outer.js",
           "import { fa, clipboard } from 'factoria';\n"
           "export default { name: 'outer', summary: 's', capabilities: ['read', 'state'], run() {\n"
           "  const inner = fa.call('project.inner', {});\n"
           "  let after; try { clipboard.write('o'); after = 'ran'; } catch (e) { after = 'refused'; }\n"
           "  return { inner, after }; } };");
    REQUIRE(h.start());
    auto reaches_clipboard = [&] { return h.scripts.eval("clipboard.write('free'); 1").ok(); };
    CHECK(reaches_clipboard());  // outside any tool: not counted
    for (const char* tool : {"project.thrower", "project.tool_error", "project.late_throw"}) {
        INFO(tool);
        CHECK_FALSE(h.cmds.call(tool).ok);
        CHECK(reaches_clipboard());
    }
    auto nested = h.cmds.call("project.outer");
    REQUIRE(nested.ok);
    CHECK(nested.result["inner"] == "refused");
    CHECK(nested.result["after"] == "refused");  // still counted after the inner tool returned
    CHECK(reaches_clipboard());
    CHECK(h.clip.get() == "free");
}

TEST_CASE("project trust: a stub's name and a tool's name collide the same way whichever file comes first") {
    TestHost h("trust_stub_names");
    h.projectIsTrusted = false;
    const std::string wide =
        "export default { name: '%s', summary: 's', capabilities: ['read', 'writeProject'], run() { "
        "return 1; } };";
    const std::string narrow = "export default { name: '%s', summary: 's', capabilities: ['read', 'state'], run() { "
                               "return 'narrow'; } };";
    auto make = [&](const char* tpl, const char* name) {
        std::string t = tpl;
        t.replace(t.find("%s"), 2, name);
        return t;
    };
    h.file("tools/a_wide_first.js", make(wide.c_str(), "first"));        // the stub comes first ...
    h.file("tools/b_narrow_first.js", make(narrow.c_str(), "first"));    // ... the narrow tool second
    h.file("tools/c_narrow_second.js", make(narrow.c_str(), "second"));  // the narrow tool comes first ...
    h.file("tools/d_wide_second.js", make(wide.c_str(), "second"));      // ... the stub second
    h.file("tools/e_wide_third.js", make(wide.c_str(), "third"));        // two stubs: the first file keeps the name
    h.file("tools/f_wide_third.js", make(wide.c_str(), "third"));
    REQUIRE(h.start());
    // The tool that runs keeps the name in both orders.
    for (const char* name : {"project.first", "project.second"}) {
        INFO(name);
        auto r = h.cmds.call(name);
        REQUIRE(r.ok);
        CHECK(r.result == "narrow");
    }
    auto third = h.cmds.call("project.third");
    CHECK_FALSE(third.ok);
    CHECK(contains(third.error.dump(), "project_not_trusted"));
    CHECK(contains(third.error.dump(), "tools/e_wide_third.js"));  // the stub of the first file
    // Every loser has a load error that names both files; nobody else has one.
    auto error_for = [&](const std::string& file, const std::string& other) {
        for (const ScriptError& e : h.scripts.errors())
            if (e.file == file) return contains(e.message, file) && contains(e.message, other);
        return false;
    };
    CHECK(error_for("tools/a_wide_first.js", "tools/b_narrow_first.js"));
    CHECK(error_for("tools/d_wide_second.js", "tools/c_narrow_second.js"));
    CHECK(error_for("tools/f_wide_third.js", "tools/e_wide_third.js"));
    CHECK(h.scripts.errors().size() == 3);
    // Reloading gives the same result.
    h.scripts.reload_tools();
    CHECK(h.cmds.call("project.first").result == "narrow");
    CHECK(h.cmds.call("project.second").result == "narrow");
    CHECK(h.scripts.errors().size() == 3);
}

TEST_CASE(
    "project trust: refresh_modules asks the host once when the answer changed, and toolVersion.hash is the hash of "
    "the tool's file text") {
    TestHost h("trust_ask_once");
    h.projectIsTrusted = true;
    const std::string source =
        "export default { name: 'hashed', summary: 's', capabilities: ['read', 'state'], run() { return {}; } };";
    h.file("tools/hashed.js", source);
    REQUIRE(h.start());
    CHECK(h.cmds.call("project.hashed").result["toolVersion"]["hash"] == sha256_hex(source).substr(0, 16));
    int asked = 0;
    bool answer = true;
    h.scripts.set_project_trusted([&] {
        ++asked;
        return answer;
    });
    h.scripts.refresh_modules();
    CHECK(asked == 1);  // nothing changed: one question
    answer = false;
    asked = 0;
    h.scripts.refresh_modules();  // the answer changed: the tools load again, under the same answer
    CHECK(asked == 1);
    CHECK(h.cmds.call("project.hashed").ok);
    CHECK(asked == 1);
    // A module that changed and a trust answer that changed: still one question.
    h.file("tools/hashed.js", source + "\n// edited");
    answer = true;
    asked = 0;
    h.scripts.refresh_modules(true);
    CHECK(asked == 1);
}

TEST_CASE("project trust: mesh.save and ui.speak are refused to the code of an untrusted tool, written and said for a "
          "trusted one") {
    const char* tool = R"JS(
import { mesh, ui } from "factoria";
export default { name: "natives", summary: "s", capabilities: ["read", "state"], run() {
  const out = {};
  const m = mesh.create({ positions: [0,0,0, 1,0,0, 0,1,0], indices: [0,1,2] });
  try { out.save = mesh.save(m, "assets/models/made.glb"); } catch (e) { out.save = "refused: " + String(e.message); }
  out.speak = ui.speak("hello");
  return out;
} };
)JS";
    class Voice final : public SpeechBackend {
    public:
        bool available() override { return true; }
        void speak(std::string_view, std::string_view, bool) override { ++said; }
        void stop() override {}
        int said = 0;
    };
    for (const bool trusted : {false, true}) {
        INFO((trusted ? "trusted" : "untrusted"));
        TestHost h(trusted ? "trust_natives_write_t" : "trust_natives_write_u");
        h.projectIsTrusted = trusted;
        h.file("tools/natives.js", tool);
        Voice* voice = nullptr;
        h.speech().set_backend_factory([&voice] {
            auto v = std::make_unique<Voice>();
            voice = v.get();
            return v;
        });
        REQUIRE(h.start());
        auto r = h.cmds.call("project.natives");
        REQUIRE(r.ok);
        CHECK(h.speech().spoken().size() == 1);  // recorded either way (game.spoken())
        const bool written = std::filesystem::exists(h.root / "assets/models/made.glb");
        if (trusted) {
            CHECK(written);
            REQUIRE(voice != nullptr);
            CHECK(voice->said == 1);
        } else {
            CHECK_FALSE(written);
            CHECK(contains(r.result["save"].get<std::string>(), "not trusted"));
            CHECK(voice == nullptr);  // the system's speech was never even started
        }
    }
}

TEST_CASE("project trust: a test of an untrusted project may keep screenshots under .factoria/ and nowhere else") {
    const char* tests = R"JS(
import { test, expect, game } from "factoria:test";
test("outside", () => {
  let m = ""; try { game.screenshot("assets/shot.png"); } catch (e) { m = e.message; }
  expect(m.includes("not trusted")).toBe(true);
  expect(m.includes(".factoria/")).toBe(true);
});
test("scratch folder", () => {
  let m = ""; try { game.screenshot(".factoria/screenshots/shot.png"); } catch (e) { m = e.message; }
  expect(m.includes("no renderer")).toBe(true);   // the host was reached: this one has no renderer
});
test("a way out of the scratch folder", () => {
  let m = ""; try { game.screenshot(".factoria/../assets/shot.png"); } catch (e) { m = e.message; }
  expect(m.includes("not trusted")).toBe(true);
});
)JS";
    {
        TestHost h("trust_screenshot_u");
        h.projectIsTrusted = false;
        h.file("tests/shot.test.js", tests);
        REQUIRE(h.start());
        TestReport rep = h.scripts.run_tests({"tests/shot.test.js"});
        CHECK(rep.passed == 3);
        CHECK(rep.failed == 0);
    }
    TestHost h("trust_screenshot_t");  // trusted: every path reaches the host
    h.file(
        "tests/shot.test.js",
        "import { test, expect, game } from 'factoria:test';\n"
        "test('outside', () => { let m = ''; try { game.screenshot('assets/shot.png'); } catch (e) { m = e.message; } "
        "expect(m.includes('no renderer')).toBe(true); });\n");
    h.file("tests/tools.test.js",
           "import { test, expect, game } from 'factoria:test';\n"
           "const said = (p) => { try { game.screenshot(p); } catch (e) { return e.message; } return ''; };\n"
           "test('the configuration of an AI tool is never a picture', () => { "
           "expect(said('.mcp.json').includes('AI tool')).toBe(true); "
           "expect(said('.claude/settings.json').includes('AI tool')).toBe(true); });\n");
    REQUIRE(h.start());
    CHECK(h.scripts.run_tests({"tests/shot.test.js"}).passed == 1);
    CHECK(h.scripts.run_tests({"tests/tools.test.js"}).passed == 1);
}

TEST_CASE("project trust: a command that a test's code calls runs with script_code_running, a direct call without") {
    TestHost h("script_code_flag");
    int calls = 0;
    bool seenInScript = false;
    std::size_t depthInScript = 0;
    bool seenDirect = true;
    bool fromScript = false;
    h.cmds.add(
        {"fake.probe", "builtin", "", Json::object({{"type", "object"}, {"properties", Json::object()}}), true, "fake"},
        [&](const Json&) {
            ++calls;
            (fromScript ? seenInScript : seenDirect) = script_code_running();
            if (fromScript) depthInScript = command_call_depth();
            return Json::object();
        });
    h.file("tests/probe.test.js", "import { test } from 'factoria:test';\nimport { fa } from 'factoria';\n"
                                  "test('probe', () => { fa.call('fake.probe', {}); });\n");
    REQUIRE(h.start());
    CHECK_FALSE(script_code_running());
    fromScript = true;
    TestReport rep = h.scripts.run_tests({"tests/probe.test.js"});
    CHECK(rep.passed == 1);
    CHECK(calls == 1);
    CHECK(seenInScript);
    CHECK(depthInScript == 1);           // the depth of `factoria test`: only the flag tells this from a person's call
    CHECK_FALSE(script_code_running());  // dropped when the call returned
    fromScript = false;
    REQUIRE(h.cmds.call("fake.probe").ok);
    CHECK(calls == 2);
    CHECK_FALSE(seenDirect);
}

#if defined(_WIN32) || defined(__APPLE__)
TEST_CASE("project trust: the save folder is refused whatever the case of its name, where the volume ignores case") {
    const char* tests = R"JS(
import { test, expect, game } from "factoria:test";
const refused = (p) => { let m = ""; try { game.screenshot(p); } catch (e) { m = e.message; } return m.includes("not trusted"); };
test("upper case", () => { expect(refused(".factoria/SAVE/slot.png")).toBe(true); });
test("mixed case", () => { expect(refused(".factoria/Save/slot.png")).toBe(true); });
test("the folder itself", () => { expect(refused(".factoria/SAVE")).toBe(true); });
)JS";
    TestHost h("trust_screenshot_case");
    h.projectIsTrusted = false;
    h.file("tests/case.test.js", tests);
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/case.test.js"});
    CHECK(rep.passed == 3);
    CHECK(rep.failed == 0);
}
#endif

TEST_CASE("project trust: a refused screenshot path says why the path could not be used") {
    const char* tests = R"JS(
import { test, expect, game } from "factoria:test";
test("a path out of the project", () => {
  let m = ""; try { game.screenshot("../../outside/shot.png"); } catch (e) { m = e.message; }
  expect(m.includes("not trusted")).toBe(true);
  expect(m.includes("outside")).toBe(true);
});
)JS";
    TestHost h("trust_screenshot_why");
    h.projectIsTrusted = false;
    h.file("tests/why.test.js", tests);
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/why.test.js"});
    CHECK(rep.passed == 1);
    if (rep.failed > 0) MESSAGE(rep.cases.front().message);
}

TEST_CASE("project trust: the test harness clears the real clipboard only of a trusted project") {
    const char* tests = "import { test, expect } from 'factoria:test';\ntest('n', () => { expect(1).toBe(1); });\n";
    TestHost h("trust_clipboard_reset");
    h.projectIsTrusted = false;
    h.file("tests/n.test.js", tests);
    REQUIRE(h.start());
    SystemLikeClipboard real;
    real.text = "the user's own text";
    h.clipboardOverride = &real;
    CHECK(h.scripts.run_tests({"tests/n.test.js"}).passed == 1);
    CHECK(real.text == "the user's own text");  // not even emptied
    h.projectIsTrusted = true;
    CHECK(h.scripts.run_tests({"tests/n.test.js"}).passed == 1);
    CHECK(real.text.empty());
    // The in-memory stand-in is the harness's own: always reset.
    h.clipboardOverride = nullptr;
    h.projectIsTrusted = false;
    h.clip.set("left over");
    CHECK(h.scripts.run_tests({"tests/n.test.js"}).passed == 1);
    CHECK(h.clip.get().empty());
}

TEST_CASE("project trust: a test of an untrusted project is refused a WebSocket client and a platform backend that are "
          "real") {
    const Json settings = Json::parse(R"({
      "network": {"hosts": ["game.example.com"], "purpose": "Test."},
      "platform": {"stats": [{"id": "wins"}]}
    })");
    const char* tests = R"JS(
import { test, expect } from "factoria:test";
import { websocket, platform } from "factoria";
test("websocket", () => {
  let m = "ok"; try { websocket.connect("wss://game.example.com/room"); } catch (e) { m = e.message; }
  globalThis.WS_RESULT = m;
});
test("platform", async () => {
  let m = "ok"; try { await platform.stats.get("wins"); } catch (e) { m = e.message; }
  globalThis.PLATFORM_RESULT = m;
});
)JS";
    // The in-memory client and the fake backend (what tests, `factoria call` and the MCP server have): nothing leaves the process.
    {
        TestHost h("trust_real_backends_fake", settings);
        h.projectIsTrusted = false;
        h.file("tests/b.test.js", tests);
        REQUIRE(h.start());
        CHECK(h.scripts.run_tests({"tests/b.test.js"}).passed == 2);
        CHECK(global_text(h, "WS_RESULT") == "ok");
        CHECK(global_text(h, "PLATFORM_RESULT") == "ok");
    }
    for (const bool trusted : {false, true}) {
        INFO((trusted ? "trusted" : "untrusted"));
        TestHost h(trusted ? "trust_real_backends_t" : "trust_real_backends_u", settings);
        h.projectIsTrusted = trusted;
        h.use_system_like_websocket();
        h.use_store_like_platform_backend();
        h.file("tests/b.test.js", tests);
        REQUIRE(h.start());
        TestReport rep = h.scripts.run_tests({"tests/b.test.js"});
        CHECK(rep.passed == 2);
        const std::string ws = global_text(h, "WS_RESULT");
        const std::string store = global_text(h, "PLATFORM_RESULT");
        if (trusted) {
            CHECK(ws == "ok");
            CHECK(h.storeLikeBackend->requests >= 1);
        } else {
            CHECK(contains(ws, "not trusted"));
            CHECK(contains(store, "not trusted"));
            CHECK(h.storeLikeBackend->requests == 0);
        }
    }
}

TEST_CASE("project trust: a project with no tools never asks the host, at load or at a refresh") {
    for (const bool trusted : {false, true}) {
        INFO((trusted ? "trusted" : "untrusted"));
        TestHost h(trusted ? "trust_lazy_t" : "trust_lazy_u");
        int asked = 0;
        h.scripts.set_project_trusted([&] {
            ++asked;
            return trusted;
        });
        h.file("scripts/a.js", "export const a = 1;");  // game code, no tools/ folder
        REQUIRE(h.start());
        CHECK(asked == 0);
        h.scripts.refresh_modules();
        h.scripts.refresh_modules(true);
        h.scripts.reload_tools();
        CHECK(asked == 0);
        // A tool appears: the first load that needs the answer asks, once per load.
        h.file(
            "tools/narrow.js",
            "export default { name: 'narrow', summary: 's', capabilities: ['read', 'state'], run() { return 1; } };");
        h.scripts.reload_tools();
        CHECK(asked == 1);
        h.scripts.refresh_modules();
        CHECK(asked == 2);  // one question per refresh, not per tool
    }
}

namespace {
// A 0.1 s silent 16-bit mono PCM WAV (the audio module only needs it to decode).
std::string silent_wav() {
    const std::uint32_t n = 4410;
    std::string b;
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(char((v >> (8 * i)) & 0xff));
    };
    auto u16 = [&](std::uint16_t v) {
        b.push_back(char(v & 0xff));
        b.push_back(char(v >> 8));
    };
    b += "RIFF";
    u32(36 + n * 2);
    b += "WAVEfmt ";
    u32(16);
    u16(1);
    u16(1);
    u32(44100);
    u32(88200);
    u16(2);
    u16(16);
    b += "data";
    u32(n * 2);
    b.append(std::size_t(n) * 2, '\0');
    return b;
}

const char* kDeferredTool2 = R"JS(
import { world, ui, audio, game, bt, clipboard } from "factoria";
const attempt = (key) => { try { clipboard.write(key); globalThis[key] = "ran"; } catch (e) { globalThis[key] = String(e.message); } };
export default { name: "deferred2", summary: "s", capabilities: ["read", "state"], run() {
  ui.setTooltip(world.find("tip"), () => { attempt("T_TIP"); return "hi"; });
  ui.setWorldTooltip((x, y) => { attempt("T_WORLD_TIP"); return null; });
  ui.setDropTarget(world.find("dst"), () => { attempt("T_DROP"); return true; });
  ui.setWorldDropTarget(() => { attempt("T_WORLD_DROP"); return false; });
  globalThis.VOICE = audio.play("assets/sfx/coin.wav", { onEnded: () => attempt("T_ENDED") });
  game.autoplay(() => { attempt("T_AUTOPLAY"); return []; });
  globalThis.TREE = new bt.Tree(bt.action(() => { attempt("T_BT"); return bt.RUNNING; }, { onExit: () => attempt("T_BT_EXIT") }));
  return 1;
} };
)JS";
}  // namespace

TEST_CASE("project trust: tooltips, drop targets, audio onEnded, the bot and behaviour trees an untrusted tool sets "
          "run untrusted") {
    const char* keys[] = {"T_TIP",   "T_WORLD_TIP", "T_DROP", "T_WORLD_DROP",
                          "T_ENDED", "T_AUTOPLAY",  "T_BT",   "T_BT_EXIT"};
    for (const bool trusted : {false, true}) {
        INFO((trusted ? "trusted" : "untrusted"));
        UiSystem uiSystem;  // declared first: it outlives the host that points at it
        TestHost h(trusted ? "trust_deferred2_t" : "trust_deferred2_u");
        h.projectIsTrusted = trusted;
        h.uiOverride = &uiSystem;
        h.file("assets/sfx/coin.wav", silent_wav());
        h.file("tools/deferred2.js", kDeferredTool2);
        auto widget = [&](const char* id, Vec2 pos) {
            Entity e = h.w.create(id, id);
            h.w.get<Transform>(e)->position = {pos.x, pos.y, 0};
            Button& b = h.w.add<Button>(e);
            b.size = {80, 20};
            b.pivot = {0, 1};
            return e;
        };
        widget("tip", {0, 0});
        Entity src = widget("src", {0, 40});
        h.w.get<Button>(src)->draggable = Json::object({{"payload", 1}});
        widget("dst", {100, 40});
        REQUIRE(h.start());
        REQUIRE(h.cmds.call("project.deferred2").ok);
        auto frame = [&](int n = 1) {
            for (int i = 0; i < n; ++i) {
                uiSystem.update(h.w, h.in, {320, 180}, 1.0f / 64.0f, {});
                h.in.begin_frame();
            }
        };
        h.in.on_mouse_move({10, 10});  // on the widget with the tooltip function
        frame(2);
        h.in.on_mouse_move({300, 170});  // on nothing: the world's tooltip function
        frame(2);
        h.in.on_mouse_move({10, 50});  // press the draggable one, drag it over the target, then over nothing
        h.in.on_mouse_button(MouseButton::Left, true);
        frame();
        h.in.on_mouse_move({120, 50});
        frame(3);
        h.in.on_mouse_move({300, 170});
        frame(3);
        h.in.on_mouse_button(MouseButton::Left, false);
        frame(2);
        REQUIRE(h.scripts.eval("audio.stop(VOICE); 1").ok());
        h.step_frames(2);  // the voice that ended calls onEnded
        bool found = false;
        CHECK(h.scripts.autoplay_begin(true, &found).empty());
        CHECK(found);
        h.scripts.autoplay_step(Json::object(
            {{"seed", 1}, {"actions", Json::array()}, {"uiActions", Json::array()}, {"held", Json::array()}}));
        h.scripts.autoplay_end();
        REQUIRE(h.scripts.eval("TREE.tick(0.1); TREE.reset(); 1").ok());  // running, then aborted: onExit
        for (const char* k : keys) {
            INFO(k);
            const std::string m = global_text(h, k);
            if (trusted)
                CHECK(m == "ran");
            else
                CHECK(contains(m, "not trusted"));
        }
        h.uiOverride = nullptr;
    }
}

TEST_CASE("project trust: a narrow tool that is dropped by a later check leaves the stub of the same name in place") {
    TestHost h("trust_stub_kept");
    h.projectIsTrusted = false;
    h.file("tools/a_wide.js", "export default { name: 'shared', summary: 's', capabilities: ['read', 'writeProject'], "
                              "run() { return 1; } };");
    h.file(
        "tools/b_typo.js",  // the scan sees nothing wide in it, but an empty set is a bad declaration: not registered
        "export default { name: 'shared', summary: 's', capabilities: [], run() { return 1; } };");
    REQUIRE(h.start());
    auto r = h.cmds.call("project.shared");
    CHECK_FALSE(r.ok);
    CHECK(contains(r.error.dump(), "project_not_trusted"));  // the stub still answers
    CHECK(contains(r.error.dump(), "tools/a_wide.js"));
    bool typoReported = false;
    for (const ScriptError& e : h.scripts.errors()) {
        CHECK(e.file != "tools/a_wide.js");  // the stub's file got no collision error: nothing took its name
        if (e.file == "tools/b_typo.js") typoReported = true;
    }
    CHECK(typoReported);
}

TEST_CASE(
    "project trust: a test of an untrusted project cannot keep a screenshot in the save folder or behind a link") {
    const char* tests = R"JS(
import { test, expect, game } from "factoria:test";
const refused = (p) => { let m = ""; try { game.screenshot(p); } catch (e) { m = e.message; } return m.includes("not trusted"); };
test("save folder", () => { expect(refused(".factoria/save/slot.png")).toBe(true); });
test("save folder itself", () => { expect(refused(".factoria/save")).toBe(true); });
test("a folder that is a link out of .factoria", () => { expect(refused(".factoria/out/shot.png")).toBe(true); });
test("the scratch folder still works", () => {
  let m = ""; try { game.screenshot(".factoria/screenshots/a/../shot.png"); } catch (e) { m = e.message; }
  expect(m.includes("no renderer")).toBe(true);
});
)JS";
    TestHost h("trust_screenshot_links");
    h.projectIsTrusted = false;
    h.file("tests/links.test.js", tests);
    h.file("assets/keep.txt", "x");
    std::error_code ec;
    std::filesystem::create_directories(h.root / ".factoria", ec);
    std::filesystem::create_directory_symlink(h.root / "assets", h.root / ".factoria" / "out", ec);
    if (ec) MESSAGE("this host cannot make a symbolic link here: the link case is checked on CI only");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/links.test.js"});
    CHECK(rep.failed == (ec ? 1 : 0));  // without the link, only that case cannot hold
    CHECK(rep.passed == (ec ? 3 : 4));
}

TEST_CASE("project tools: what is loaded is listed with the hash of its text, and fa.progress reaches the caller") {
    TestHost h("tool_progress");
    h.file("tools/count.js", "import { fa } from 'factoria';\n"
                             "export default { name: 'count', description: 'd', input: {}, "
                             "run() { fa.progress('1 of 2'); fa.progress(2); return true; } };");
    REQUIRE(h.start());
    const auto loaded = h.scripts.loaded_tools();
    REQUIRE(loaded.size() == 1);
    CHECK(loaded[0].command == "project.count");
    CHECK(loaded[0].file == "tools/count.js");
    CHECK(loaded[0].hash.size() == 16);
    const std::uint64_t before = h.scripts.tools_revision();
    std::vector<std::string> heard;
    {
        CommandProgressScope progress([&](std::string_view m) {
            heard.emplace_back(m);
            return true;
        });
        const CommandResult ran = h.cmds.call("project.count");
        CHECK_MESSAGE(ran.ok, ran.error.dump());
    }
    CHECK(heard == std::vector<std::string>{"1 of 2", "2"});
    CHECK(h.cmds.call("project.count").ok);  // with nobody listening it does nothing
    CHECK(heard.size() == 2);
    h.file("tools/count.js", "export default { name: 'count', description: 'd', input: {}, run() { return false; } };");
    h.scripts.reload_tools();
    CHECK(h.scripts.tools_revision() != before);
    CHECK(h.scripts.loaded_tools()[0].hash != loaded[0].hash);
}
