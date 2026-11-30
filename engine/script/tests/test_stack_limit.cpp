// Deep script recursion throws a RangeError on every thread, never runs the native stack out (which kills the process):
// the runtime's call stack limit fits the stack of the thread that runs it (script_stack.h, fa/core/thread_stack.h).
#include <doctest.h>

#include "fa/core/thread_stack.h"
#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr const char* kRecursionTests = R"(
import { test, expect } from "factoria:test";

function caught(fn) { try { fn(); } catch (e) { return e; } return null; }

test("unbounded recursion throws a RangeError the script can catch", () => {
  let depth = 0;
  function down() { ++depth; return down() + 1; }
  const e = caught(down);
  expect(e instanceof RangeError).toBe(true);
  expect(e.message).toContain("stack");
  expect(depth).toBeGreaterThan(10);
  // The runtime is still usable after it: the same recursion fails the same way, a shallow one works.
  expect(caught(down) instanceof RangeError).toBe(true);
  function sum(n) { return n === 0 ? 0 : n + sum(n - 1); }
  expect(sum(5)).toBe(15);
});

test("through native frames too: Array.prototype.map, JSON.stringify and a getter", () => {
  function viaMap(n) { return [n].map((x) => viaMap(x + 1)); }
  expect(caught(() => viaMap(0)) instanceof RangeError).toBe(true);
  const loop = { toJSON() { return { inner: JSON.stringify(loop) }; } };
  expect(caught(() => JSON.stringify(loop)) instanceof RangeError).toBe(true);
  const o = { get deep() { return this.deep; } };
  expect(caught(() => o.deep) instanceof RangeError).toBe(true);
});
)";

void run_recursion_tests(const char* tag, TestReport& report, bool& started) {
    TestHost h(tag, Json::object());
    h.file("tests/recursion.test.js", kRecursionTests);
    started = h.start();
    if (started) report = h.scripts.run_tests({"tests/recursion.test.js"});
}

}  // namespace

TEST_CASE("script recursion: an unbounded one throws a RangeError on the main thread") {
    TestReport rep;
    bool started = false;
    run_recursion_tests("stack_main", rep, started);
    REQUIRE(started);
    MESSAGE(rep.summary());
    CHECK(rep.ok());
}

TEST_CASE("script recursion: on a thread of 1 MB (an iOS main thread, an Android app thread) it throws too") {
    // The runtime's 2 MB limit does not fit there: before it was fitted to the thread, this recursion ran the native stack
    // out and the process died.
    TestReport rep;
    bool started = false;
    const bool ran = run_on_thread_with_stack(1024 * 1024, [&] { run_recursion_tests("stack_1mb", rep, started); });
    if (!ran) {
        MESSAGE("this build cannot start a thread: nothing to check");
        return;
    }
    REQUIRE(started);
    MESSAGE(rep.summary());
    CHECK(rep.ok());
}
