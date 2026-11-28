// M145.3: a project nobody trusted runs no test and no tool beyond {read, state}. Its wide tests are reported skipped (with the
// capabilities they asked for and how to trust), its wide tools are not even evaluated, and a trusted project's report lists
// what each test was granted. The rule for "asks for more" is fa/core/js_capability_scan.h's (the trust scan uses it too).
#include <doctest.h>

#include <string>

#include "fa/core/js_capability_scan.h"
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

    // refresh_modules after trusting evaluates the skipped tool again.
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
