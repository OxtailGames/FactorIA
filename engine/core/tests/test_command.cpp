#include <doctest.h>

#include <atomic>
#include <condition_variable>
#include <mutex>
#include <stdexcept>
#include <thread>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/features.h"
#include "fa/core/json_schema.h"
#include "fa/core/log.h"

using namespace fa;

namespace {
CommandRegistry make_registry() {
    CommandRegistry reg;
    CommandInfo add;
    add.name = "math.add";
    add.summary = "Add two numbers.";
    add.category = "math";
    add.inputSchema = Json::parse(R"({
        "type":"object",
        "properties":{
            "a":{"type":"number"},
            "b":{"type":"number","default":10},
            "mode":{"type":"string","enum":["fast","exact"],"default":"fast"}
        },
        "required":["a"],
        "additionalProperties":false})");
    reg.add(add, [](const Json& args) {
        return Json::object({{"sum", args["a"].get<double>() + args["b"].get<double>()}, {"mode", args["mode"]}});
    });

    CommandInfo fail;
    fail.name = "test.fail";
    fail.readOnly = false;
    fail.category = "test";
    reg.add(fail, [](const Json&) -> Json { throw CommandError("not_found", "No such thing", "Use test.list."); });
    CommandInfo boom;
    boom.name = "test.boom";
    boom.category = "test";
    reg.add(boom, [](const Json&) -> Json { throw std::runtime_error("kaboom"); });
    return reg;
}
}  // namespace

TEST_CASE("command: success applies defaults") {
    auto reg = make_registry();
    auto r = reg.call("math.add", Json::parse(R"({"a": 1})"));
    REQUIRE(r.ok);
    CHECK(r.result["sum"] == 11);
    CHECK(r.result["mode"] == "fast");
    CHECK(reg.call("math.add", Json::parse(R"({"a": 1, "b": 2})")).result["sum"] == 3);
}

TEST_CASE("command: validation errors are structured and teach") {
    auto reg = make_registry();
    auto missing = reg.call("math.add", Json::object());
    REQUIRE(!missing.ok);
    CHECK(missing.error["code"] == "invalid_arguments");
    CHECK(missing.error["message"].get<std::string>().find("missing required property 'a'") != std::string::npos);

    auto typo = reg.call("math.add", Json::parse(R"({"a": 1, "bb": 2})"));
    REQUIRE(!typo.ok);
    CHECK(typo.error["message"].get<std::string>().find("/bb") != std::string::npos);
    CHECK(typo.error["hint"].get<std::string>().find("Did you mean 'b'") != std::string::npos);

    auto wrong = reg.call("math.add", Json::parse(R"({"a": "x"})"));
    REQUIRE(!wrong.ok);
    CHECK(wrong.error["message"].get<std::string>().find("/a: expected number, got string") != std::string::npos);

    auto en = reg.call("math.add", Json::parse(R"({"a": 1, "mode": "fats"})"));
    REQUIRE(!en.ok);
    CHECK(en.error["hint"].get<std::string>().find("Did you mean 'fast'") != std::string::npos);
}

TEST_CASE("command: unknown command suggests names") {
    auto reg = make_registry();
    auto r = reg.call("math.ad", Json::object());
    REQUIRE(!r.ok);
    CHECK(r.error["code"] == "unknown_command");
    CHECK(r.error["hint"].get<std::string>().find("Did you mean 'math.add'") != std::string::npos);
    auto mcp = reg.call("math_add", Json::object({{"a", 1}}));
    CHECK(!mcp.ok);
    CHECK(mcp.error["hint"].get<std::string>().find("'math.add'") != std::string::npos);
}

TEST_CASE("command: exceptions become results") {
    auto reg = make_registry();
    auto e = reg.call("test.fail");
    REQUIRE(!e.ok);
    CHECK(e.error["code"] == "not_found");
    CHECK(e.error["message"] == "No such thing");
    CHECK(e.error["hint"] == "Use test.list.");
    auto b = reg.call("test.boom");
    REQUIRE(!b.ok);
    CHECK(b.error["code"] == "failed");
    CHECK(b.error["message"].get<std::string>().find("kaboom") != std::string::npos);
}

TEST_CASE("command: listing, describe, remove") {
    auto reg = make_registry();
    CHECK(reg.has("math.add"));
    REQUIRE(reg.info("math.add") != nullptr);
    CHECK(reg.info("math.add")->summary == "Add two numbers.");
    auto all = reg.list();
    REQUIRE(all.size() == 3);
    CHECK(all[0]->name == "math.add");
    CHECK(all[2]->name == "test.fail");
    CHECK(reg.list("test").size() == 2);
    Json d = reg.describe();
    REQUIRE(d.size() == 3);
    CHECK(d[0]["name"] == "math.add");
    CHECK(d[0].contains("inputSchema"));
    CHECK(d[2]["readOnly"] == false);
    reg.remove("math.add");
    CHECK(!reg.has("math.add"));
}

TEST_CASE("command: handler() lets a caller wrap a command") {
    auto reg = make_registry();
    CHECK_FALSE(reg.handler("nope"));
    CommandHandler inner = reg.handler("math.add");
    REQUIRE(inner);
    int seen = 0;
    CommandInfo info = *reg.info("math.add");
    reg.add(info, [inner, &seen](const Json& args) {
        ++seen;
        return inner(args);
    });
    const CommandResult r = reg.call("math.add", Json{{"a", 2}, {"b", 3}});
    REQUIRE(r.ok);
    CHECK(r.result == reg.call("math.add", Json{{"a", 2}, {"b", 3}}).result);
    CHECK(seen == 2);
}

TEST_CASE("command progress: reports reach the sink of the calling thread's scope, and nowhere else") {
    CHECK_FALSE(command_progress_active());
    CHECK_FALSE(report_command_progress("nobody listens"));  // a no-op without a scope

    std::vector<std::string> outer, inner;
    {
        CommandProgressScope a([&](std::string_view m) {
            outer.emplace_back(m);
            return true;
        });
        CHECK(command_progress_active());
        CHECK(report_command_progress("one"));
        {
            CommandProgressScope b([&](std::string_view m) {
                inner.emplace_back(m);
                return false;  // "nobody listens any more" comes back to the reporter
            });
            CHECK_FALSE(report_command_progress("two"));
        }
        CHECK(report_command_progress("three"));  // the outer scope is back
        bool otherThread = true;
        std::thread t([&] { otherThread = command_progress_active(); });
        t.join();
        CHECK_FALSE(otherThread);  // per thread
    }
    CHECK_FALSE(command_progress_active());
    CHECK(outer == std::vector<std::string>{"one", "three"});
    CHECK(inner == std::vector<std::string>{"two"});
}

TEST_CASE("command caller: the user outside any scope, the stricter caller inside nested ones, per thread") {
    CHECK(command_caller() == CommandCaller::User);
    {
        CommandCallerScope mcp(CommandCaller::Mcp);
        CHECK(command_caller() == CommandCaller::Mcp);
        {
            CommandCallerScope agent(CommandCaller::Agent);  // inside an MCP call: still refused as an MCP client
            CHECK(command_caller() == CommandCaller::Mcp);
        }
        CHECK(command_caller() == CommandCaller::Mcp);
        CommandCaller other = CommandCaller::Mcp;
        std::thread t([&] { other = command_caller(); });
        t.join();
        CHECK(other == CommandCaller::User);  // per thread
    }
    CHECK(command_caller() == CommandCaller::User);
    {
        CommandCallerScope agent(CommandCaller::Agent);
        CHECK(command_caller() == CommandCaller::Agent);
    }
    CHECK(command_caller() == CommandCaller::User);
    CHECK(std::string(command_caller_name(CommandCaller::Agent)) == "an AI agent");
}

TEST_CASE(
    "command caller floor: a process started by an AI is never the user, on every thread, and only gets stricter") {
    CHECK_FALSE(command_caller_from_env_value(nullptr).has_value());
    CHECK_FALSE(command_caller_from_env_value("").has_value());
    CHECK(command_caller_from_env_value("agent") == CommandCaller::Agent);
    CHECK(command_caller_from_env_value("mcp") == CommandCaller::Mcp);
    CHECK(command_caller_from_env_value("user") == CommandCaller::Agent);      // never the user
    CHECK(command_caller_from_env_value("whatever") == CommandCaller::Agent);  // unknown: restricted
    CHECK(command_caller() == CommandCaller::User);
    {
        CommandCallerFloor agent(CommandCaller::Agent);
        CHECK(command_caller() == CommandCaller::Agent);
        CommandCaller other = CommandCaller::User;
        std::thread t([&] { other = command_caller(); });
        t.join();
        CHECK(other == CommandCaller::Agent);  // any thread, unlike a scope
        {
            CommandCallerFloor user(CommandCaller::User);  // cannot loosen
            CHECK(command_caller() == CommandCaller::Agent);
        }
        CHECK(command_caller() == CommandCaller::Agent);
        {
            CommandCallerScope mcp(
                CommandCaller::Mcp);  // a scope inside a floor that is not User keeps the outer caller
            CHECK(command_caller() == CommandCaller::Agent);
        }
    }
    CHECK(command_caller() == CommandCaller::User);
}

TEST_CASE("CommandRegistry interceptor: refuse, change the arguments, add to the result, skip what it does not want") {
    CommandRegistry reg;
    for (const char* name : {"t.echo", "t.skipped", "t.refused"}) {
        CommandInfo info;
        info.name = name;
        info.summary = "Returns its arguments.";
        info.inputSchema =
            Json::parse(R"({"type":"object","properties":{"x":{"type":"integer"},"added":{"type":"integer"}}})");
        reg.add(info, [](const Json& a) { return Json::object({{"args", a}}); });
    }
    int afters = 0;
    double lastMs = -1;
    auto icp = std::make_shared<CommandInterceptor>();
    icp->wants = [](std::string_view n) { return n != "t.skipped"; };
    icp->before = [](std::string_view n, Json& args) -> std::optional<CommandResult> {
        if (n == "t.refused")
            return CommandResult{false, Json(), Json::object({{"code", "refused"}, {"message", "no"}})};
        args["added"] = 1;
        return std::nullopt;
    };
    icp->after = [&](std::string_view, const Json&, CommandResult& r, double ms) {
        ++afters;
        lastMs = ms;
        if (r.ok) r.result["seen"] = true;
    };
    CHECK_FALSE(reg.has_interceptor());
    CHECK_FALSE(reg.intercepts("t.echo"));
    reg.set_interceptor(icp);
    CHECK(reg.has_interceptor());
    CHECK(reg.intercepts("t.echo"));  // what the interceptor wants, and only that
    CHECK_FALSE(reg.intercepts("t.skipped"));

    auto refused = reg.call("t.refused");
    REQUIRE_FALSE(refused.ok);
    CHECK(refused.error["code"] == "refused");
    CHECK(afters == 0);  // refused: the handler did not run and `after` was not called
    auto changed = reg.call("t.echo", Json::object({{"x", 1}}));
    REQUIRE(changed.ok);
    CHECK(changed.result["args"]["added"] == 1);
    CHECK(changed.result["seen"] == true);
    CHECK(lastMs >= 0);
    auto skipped = reg.call("t.skipped");
    REQUIRE(skipped.ok);
    CHECK_FALSE(skipped.result.contains("seen"));
    CHECK(afters == 1);
    reg.set_interceptor(nullptr);
    CHECK_FALSE(reg.has_interceptor());
    CHECK_FALSE(reg.call("t.echo").result.contains("seen"));
}

// ---------------------------------------------------------------------------------------------------------------------
// Closed by default: a key the schema does not declare is an error, not something silently ignored.
// ---------------------------------------------------------------------------------------------------------------------

namespace {
CommandRegistry closed_registry() {
    CommandRegistry reg;
    CommandInfo in;
    in.name = "game.input";
    in.summary = "Press things.";
    in.inputSchema = Json::parse(R"({"type":"object","properties":{
        "press":{"type":"array","items":{"type":"string"}},
        "entity":{"type":"string"},
        "mouse":{"type":"object","properties":{"x":{"type":"number"},"y":{"type":"number"}}},
        "pads":{"type":"array","items":{"type":"object","properties":{"index":{"type":"integer"},"buttons":{"type":"array"}}}}}})");
    reg.add(in, [](const Json& a) { return Json::object({{"args", a}}); });

    CommandInfo open;
    open.name = "scene.set_values";
    open.inputSchema = Json::parse(R"({"type":"object","properties":{
        "id":{"type":"string"},
        "fields":{"type":"object","additionalProperties":true},
        "free":{"type":"object"},
        "typed":{"type":"object","additionalProperties":{"type":"number"}}},
        "additionalProperties":true})");
    reg.add(open, [](const Json& a) { return Json::object({{"args", a}}); });

    CommandInfo none;  // the default schema: no properties
    none.name = "game.state";
    reg.add(none, [](const Json&) { return Json::object(); });
    return reg;
}
}  // namespace

TEST_CASE("command: an undeclared top-level key is rejected with its pointer, near misses and the accepted keys") {
    auto reg = closed_registry();
    auto r = reg.call("game.input", Json::parse(R"({"press":["back"],"frames":2})"));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "invalid_arguments");
    const std::string message = r.error["message"].get<std::string>();
    CHECK(message.find("'game.input'") != std::string::npos);
    CHECK(message.find("/frames") != std::string::npos);
    CHECK(message.find("unknown property 'frames'") != std::string::npos);
    const std::string hint = r.error["hint"].get<std::string>();
    for (const char* key : {"press", "entity", "mouse", "pads"}) CHECK(hint.find(key) != std::string::npos);

    auto typo = reg.call("game.input", Json::parse(R"({"entiy":"hero"})"));
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error["hint"].get<std::string>().find("Did you mean 'entity'") != std::string::npos);

    CHECK(reg.call("game.input", Json::parse(R"({"press":["back"],"entity":"hero"})")).ok);
}

TEST_CASE("command: a command with no declared arguments takes none") {
    auto reg = closed_registry();
    CHECK(reg.call("game.state").ok);
    CHECK(reg.call("game.state", Json::object()).ok);
    auto r = reg.call("game.state", Json::parse(R"({"verbose":true})"));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "invalid_arguments");
    CHECK(r.error["message"].get<std::string>().find("/verbose") != std::string::npos);
    CHECK(r.error["hint"].get<std::string>().find("takes no properties") != std::string::npos);
}

TEST_CASE("command: nested objects that declare properties are closed too, arrays of them as well") {
    auto reg = closed_registry();
    auto mouse = reg.call("game.input", Json::parse(R"({"mouse":{"x":1,"y":2,"z":3}})"));
    REQUIRE_FALSE(mouse.ok);
    CHECK(mouse.error["message"].get<std::string>().find("/mouse/z") != std::string::npos);
    CHECK(mouse.error["hint"].get<std::string>().find("Valid: x, y") != std::string::npos);

    auto pads = reg.call("game.input", Json::parse(R"({"pads":[{"index":0},{"index":1,"buton":[]}]})"));
    REQUIRE_FALSE(pads.ok);
    CHECK(pads.error["message"].get<std::string>().find("/pads/1/buton") != std::string::npos);
    CHECK(pads.error["hint"].get<std::string>().find("Did you mean 'buttons'") != std::string::npos);

    CHECK(reg.call("game.input", Json::parse(R"({"mouse":{"x":1},"pads":[{"index":0,"buttons":[]}]})")).ok);
}

TEST_CASE("command: additionalProperties true (or a schema) is the explicit opt-out") {
    auto reg = closed_registry();
    // Root opened explicitly.
    auto root = reg.call("scene.set_values", Json::parse(R"({"id":"a","anything":[1,2]})"));
    REQUIRE(root.ok);
    CHECK(root.result["args"]["anything"].size() == 2);
    // A nested object that says true, a nested object with no properties at all, and one that types its values.
    CHECK(reg.call("scene.set_values", Json::parse(R"({"fields":{"hp":3,"whatever":"x"}})")).ok);
    CHECK(reg.call("scene.set_values", Json::parse(R"({"free":{"hp":3,"whatever":"x"}})")).ok);
    CHECK(reg.call("scene.set_values", Json::parse(R"({"typed":{"a":1,"b":2}})")).ok);
    auto typed = reg.call("scene.set_values", Json::parse(R"({"typed":{"a":"one"}})"));
    REQUIRE_FALSE(typed.ok);
    CHECK(typed.error["message"].get<std::string>().find("/typed/a") != std::string::npos);
}

TEST_CASE("command: the stored schema is the closed one, so describe shows what call enforces") {
    auto reg = closed_registry();
    const CommandInfo* in = reg.info("game.input");
    REQUIRE(in != nullptr);
    CHECK(in->inputSchema["additionalProperties"] == false);
    CHECK(in->inputSchema["properties"]["mouse"]["additionalProperties"] == false);
    CHECK(in->inputSchema["properties"]["pads"]["items"]["additionalProperties"] == false);
    const CommandInfo* open = reg.info("scene.set_values");
    CHECK(open->inputSchema["additionalProperties"] == true);
    CHECK(open->inputSchema["properties"]["fields"]["additionalProperties"] == true);
    CHECK_FALSE(open->inputSchema["properties"]["free"].contains("additionalProperties"));
    CHECK(reg.info("game.state")->inputSchema["additionalProperties"] == false);
    // describe() carries the same schema, and re-adding a stored schema changes nothing.
    CHECK(reg.describe()[0]["inputSchema"] == reg.info(reg.describe()[0]["name"].get<std::string>())->inputSchema);
    CommandRegistry again;
    again.add(*in, [](const Json&) { return Json::object(); });
    CHECK(again.info("game.input")->inputSchema == in->inputSchema);
}

TEST_CASE("command: a transport key in the arguments (MCP _meta) is not an unknown argument") {
    auto reg = closed_registry();
    auto r = reg.call("game.input", Json::parse(R"({"press":["back"],"_meta":{"progressToken":"t1"}})"));
    REQUIRE(r.ok);
    CHECK_FALSE(r.result["args"].contains("_meta"));  // the handler never sees it
    CHECK(reg.call("game.state", Json::parse(R"({"_meta":{"progressToken":7}})")).ok);
    // Other unknown keys next to it are still refused.
    CHECK_FALSE(reg.call("game.state", Json::parse(R"({"_meta":{},"verbose":1})")).ok);
}

TEST_CASE("command: the compiled schema gives call() defaults, _meta handling and a bad pattern as before") {
    CommandRegistry reg;
    CommandInfo info;
    info.name = "test.compiled";
    info.summary = "Takes defaults, a pattern and a $ref.";
    info.category = "test";
    info.inputSchema = Json::parse(R"({"type":"object","properties":{
        "count":{"type":"integer","default":3},
        "opts":{"$ref":"#/$defs/opts"},
        "id":{"type":"string","pattern":"^[a-z]+$"},
        "bad":{"type":"string","pattern":"([a-z"}},
        "$defs":{"opts":{"type":"object","properties":{"level":{"type":"integer","default":1}}}}})");
    reg.add(info, [](const Json& args) { return args; });  // echoes what the handler received

    auto r = reg.call("test.compiled", Json::parse(R"({"opts":{}})"));
    REQUIRE(r.ok);
    CHECK(r.result["count"] == 3);
    CHECK(r.result["opts"]["level"] == 1);
    // The caller's value is not changed by the defaults (the handler got a copy).
    const Json given = Json::parse(R"({"opts":{}})");
    CHECK(reg.call("test.compiled", given).ok);
    CHECK(given == Json::parse(R"({"opts":{}})"));
    // null arguments are an empty object.
    CHECK(reg.call("test.compiled", Json()).result["count"] == 3);
    // _meta is dropped when the schema does not declare it.
    auto meta = reg.call("test.compiled", Json::parse(R"({"_meta":{"progressToken":1},"count":9})"));
    REQUIRE(meta.ok);
    CHECK_FALSE(meta.result.contains("_meta"));
    CHECK(meta.result["count"] == 9);
    // A pattern mismatch and an invalid pattern name their pointer.
    auto mismatch = reg.call("test.compiled", Json::parse(R"({"id":"A1"})"));
    REQUIRE_FALSE(mismatch.ok);
    CHECK(mismatch.error["message"].get<std::string>().find("/id: string ") != std::string::npos);
    CHECK(mismatch.error["message"].get<std::string>().find("A1") != std::string::npos);
    CHECK(mismatch.error["message"].get<std::string>().find("does not match the pattern") != std::string::npos);
    auto invalid = reg.call("test.compiled", Json::parse(R"({"bad":"x"})"));
    REQUIRE_FALSE(invalid.ok);
    CHECK(invalid.error["message"].get<std::string>().find("/bad: schema error: invalid pattern") != std::string::npos);
    CHECK(reg.call("test.compiled", Json::parse(R"({"count":1})")).ok);  // not touched: no string to check

    // A schema that declares _meta keeps the key.
    CommandInfo withMeta;
    withMeta.name = "test.meta";
    withMeta.summary = "Declares _meta.";
    withMeta.category = "test";
    withMeta.inputSchema = Json::parse(R"({"type":"object","properties":{"_meta":{"type":"object"}}})");
    reg.add(withMeta, [](const Json& args) { return args; });
    CHECK(reg.call("test.meta", Json::parse(R"({"_meta":{"a":1}})")).result["_meta"]["a"] == 1);
}

TEST_CASE("command: the schema is compiled on the first call, also when several threads make it at once") {
    CommandRegistry reg;
    for (int c = 0; c < 4; ++c) {
        CommandInfo info;
        info.name = "test.lazy" + std::to_string(c);
        info.summary = "Takes a default and a bounded integer.";
        info.category = "test";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "count":{"type":"integer","default":3},"n":{"type":"integer","maximum":10}}})");
        reg.add(info, [](const Json& args) { return args; });
    }
    // Every thread waits at the gate, then all of them make the first call of the same command at once: without the
    // once-only compile they would build the schema together.
    std::atomic<int> failures{0};
    std::atomic<int> ready{0};
    std::atomic<bool> go{false};
    const Json small = Json::parse(R"({"n":5})");
    const Json big = Json::parse(R"({"n":50})");
    std::vector<std::thread> threads;
    for (int t = 0; t < 4; ++t)
        threads.emplace_back([&, t] {
            ++ready;
            while (!go.load()) std::this_thread::yield();
            for (int k = 0; k < 4; ++k) {
                const int c = (k + (t & 1)) % 4;  // two threads start on each of two commands
                const std::string name = "test.lazy" + std::to_string(c);
                auto ok = reg.call(name, small);
                if (!ok.ok || ok.result["count"] != 3) ++failures;
                if (reg.call(name, big).ok) ++failures;
            }
        });
    while (ready.load() < 4) std::this_thread::yield();
    go = true;
    for (std::thread& t : threads) t.join();
    CHECK(failures.load() == 0);
}

TEST_CASE("close_object_schemas: properties get closed, $defs too, objects without properties are left alone") {
    Json s = close_object_schemas(Json::parse(R"({"type":"object","properties":{
        "a":{"oneOf":[{"type":"object","properties":{"x":{"type":"number"}}},{"type":"string"}]},
        "b":{"$ref":"#/$defs/Point"},
        "c":{"type":"object"},
        "default":{"type":"object","default":{"properties":{"k":1}}}},
        "$defs":{"Point":{"type":"object","properties":{"x":{"type":"number"}}}}})"));
    CHECK(s["additionalProperties"] == false);
    CHECK(s["properties"]["a"]["oneOf"][0]["additionalProperties"] == false);
    CHECK_FALSE(s["properties"]["a"]["oneOf"][1].contains("additionalProperties"));
    CHECK(s["$defs"]["Point"]["additionalProperties"] == false);
    CHECK_FALSE(s["properties"]["c"].contains("additionalProperties"));
    CHECK(s["properties"]["default"]["default"] == Json::parse(R"({"properties":{"k":1}})"));  // data, not a schema
    CHECK(close_object_schemas(Json::object({{"type", "string"}})) == Json::object({{"type", "string"}}));
}

TEST_CASE("command: the before-call hook runs for the outermost call of a thread only, never for a nested call") {
    CommandRegistry reg;
    std::atomic<int> hooks{0};
    reg.set_before_call([&](std::string_view) { ++hooks; });
    CommandInfo inner;
    inner.name = "t.inner";
    reg.add(inner, [](const Json&) { return Json::object(); });
    CommandInfo outer;
    outer.name = "t.outer";
    reg.add(outer, [&reg](const Json&) {
        reg.call("t.inner");
        reg.call("t.inner");
        return Json::object();
    });
    CHECK(reg.call("t.outer").ok);
    CHECK(hooks == 1);  // the two nested calls did not run it
    CHECK(reg.call("t.inner").ok);
    CHECK(hooks == 2);  // the depth went back to 0 after the first call

    // A second registry called from a handler is its own outermost call.
    CommandRegistry other;
    std::atomic<int> otherHooks{0};
    other.set_before_call([&](std::string_view) { ++otherHooks; });
    CommandInfo plain;
    plain.name = "t.plain";
    other.add(plain, [](const Json&) { return Json::object(); });
    CommandInfo crossing;
    crossing.name = "t.cross";
    reg.add(crossing, [&other](const Json&) {
        other.call("t.plain");
        return Json::object();
    });
    CHECK(reg.call("t.cross").ok);
    CHECK(otherHooks == 1);
}

TEST_CASE("command: calls on several threads at once keep their own depth") {
    constexpr int kThreads = 4;
    constexpr int kCalls = 25;
    CommandRegistry reg;
    std::atomic<int> hooks{0};
    std::atomic<int> insideHandlers{0};
    std::atomic<int> maxInside{0};
    // A rendezvous inside the handler: every thread waits for all the others, so the calls overlap in every round
    // whatever the speed of the machine. Each thread makes exactly kCalls calls, so nobody waits for a partner that is gone.
    std::mutex rvMutex;
    std::condition_variable rvCv;
    int arrived = 0;
    long generation = 0;
    reg.set_before_call([&](std::string_view) { ++hooks; });
    CommandInfo inner;
    inner.name = "t.inner";
    reg.add(inner, [](const Json&) { return Json::object(); });
    CommandInfo outer;
    outer.name = "t.outer";
    reg.add(outer, [&](const Json&) {
        const int now = ++insideHandlers;
        int seen = maxInside.load();
        while (now > seen && !maxInside.compare_exchange_weak(seen, now)) {
        }
        {
            std::unique_lock<std::mutex> lock(rvMutex);
            const long myGeneration = generation;
            if (++arrived == kThreads) {
                arrived = 0;
                ++generation;
                rvCv.notify_all();
            } else {
                rvCv.wait(lock, [&] { return generation != myGeneration; });
            }
        }
        reg.call("t.inner");
        --insideHandlers;
        return Json::object();
    });
    std::atomic<int> failures{0};
    std::vector<std::thread> threads;
    for (int t = 0; t < kThreads; ++t)
        threads.emplace_back([&] {
            for (int i = 0; i < kCalls; ++i)
                if (!reg.call("t.outer").ok) ++failures;
        });
    for (auto& th : threads) th.join();
    CHECK(failures == 0);
    CHECK(maxInside.load() == kThreads);  // the rendezvous guarantees all four handlers were open at the same time
    CHECK(hooks == kThreads * kCalls);    // every outermost call ran the hook once; no nested call did
}

TEST_CASE("command: a CommandCancelScope cancels the calls of its thread once its flag is set, and only those") {
    CommandRegistry reg = make_registry();
    CHECK_FALSE(command_cancelled());
    CHECK(command_cancel_flag() == nullptr);
    std::atomic<bool> flag{false};
    {
        CommandCancelScope scope(&flag);
        CHECK(command_cancel_flag() == &flag);
        CHECK(reg.call("math.add", Json::object({{"a", 1}, {"b", 2}})).ok);  // not set yet: runs
        flag = true;
        CHECK(command_cancelled());
        const CommandResult refused = reg.call("math.add", Json::object({{"a", 1}, {"b", 2}}));
        CHECK_FALSE(refused.ok);
        CHECK(refused.error["code"] == "cancelled");
        CHECK(refused.error["message"].get<std::string>().find("math.add") != std::string::npos);
        // another thread has no scope: its calls run
        bool otherOk = false;
        std::thread([&] { otherOk = reg.call("math.add", Json::object({{"a", 1}, {"b", 2}})).ok; }).join();
        CHECK(otherOk);
        {
            CommandCancelScope inner(nullptr);  // an inner scope replaces the flag while it lives
            CHECK_FALSE(command_cancelled());
        }
        CHECK(command_cancelled());
    }
    CHECK_FALSE(command_cancelled());  // the scope ended
    CHECK(reg.call("math.add", Json::object({{"a", 1}, {"b", 2}})).ok);
}

TEST_CASE("command: a description splits at FA_COMMAND_DETAILS into description and details") {
    CommandRegistry reg;
    CommandInfo info;
    info.name = "test.long";
    info.summary = "Does a thing.";
    info.description = "Short part. " FA_COMMAND_DETAILS "The rest.";
    reg.add(info, [](const Json&) { return Json::object(); });
    const CommandInfo* got = reg.info("test.long");
    REQUIRE(got != nullptr);
    CHECK(got->description == "Short part.");
    CHECK(got->details == "The rest.");
    CHECK(reg.describe()[0]["details"] == "The rest.");
}

TEST_CASE("command: FA_COMMAND_DETAILS in a description that has details too is removed and warned about") {
    std::vector<std::string> warnings;
    const int sink = add_log_sink([&](const LogEntry& e) {
        if (e.level == LogLevel::Warn && e.category == "command") warnings.push_back(e.message);
    });
    CommandRegistry reg;
    CommandInfo info;
    info.name = "test.both";
    info.summary = "Does a thing.";
    info.description = "Short part. " FA_COMMAND_DETAILS "The rest.";
    info.details = "Already here.";
    reg.add(info, [](const Json&) { return Json::object(); });
    remove_log_sink(sink);
    const CommandInfo* got = reg.info("test.both");
    REQUIRE(got != nullptr);
    CHECK(got->description.find(kCommandDetailsMark) == std::string::npos);  // no control character reaches a client
    CHECK(got->description == "Short part. The rest.");                      // nothing is lost
    CHECK(got->details == "Already here.");
    REQUIRE(warnings.size() == 1);
    CHECK(warnings[0].find("test.both") != std::string::npos);
    CHECK(warnings[0].find("FA_COMMAND_DETAILS") != std::string::npos);
}

namespace {
void add_cap_command(CommandRegistry& reg, const char* name, bool readOnly, CapabilitySet caps = {}) {
    CommandInfo info;
    info.name = name;
    info.summary = "A command for the capability tests.";
    info.readOnly = readOnly;
    info.capabilities = caps;
    reg.add(info, [](const Json&) { return Json::object({{"ran", true}}); });
}
}  // namespace

TEST_CASE("capabilities: a command that declares none gets a set derived from readOnly") {
    CommandRegistry reg;
    add_cap_command(reg, "t.reader", true);
    add_cap_command(reg, "t.writer", false);
    CHECK(reg.info("t.reader")->capabilities == CapabilitySet{Capability::Read});
    CHECK_FALSE(reg.info("t.reader")->capabilitiesDeclared);
    CHECK(reg.info("t.writer")->capabilities ==
          CapabilitySet{Capability::Read, Capability::State, Capability::WriteProject});
    CHECK_FALSE(reg.info("t.writer")->capabilitiesDeclared);
    // The derived set is conservative: never one of the dangerous capabilities.
    for (Capability c :
         {Capability::WriteAnywhere, Capability::Network, Capability::Process, Capability::Spend, Capability::Publish})
        CHECK_FALSE(reg.info("t.writer")->capabilities.has(c));
}

TEST_CASE("capabilities: an explicit declaration is kept, flagged, and described") {
    CommandRegistry reg;
    add_cap_command(reg, "t.upload", false, CapabilitySet{Capability::Read, Capability::Network, Capability::Publish});
    const CommandInfo* info = reg.info("t.upload");
    REQUIRE(info != nullptr);
    CHECK(info->capabilitiesDeclared);
    CHECK(info->capabilities == CapabilitySet{Capability::Read, Capability::Network, Capability::Publish});
    // Re-adding a copy of a registered info (the editor wraps handlers like this) changes nothing.
    const CommandInfo copy = *info;
    reg.add(copy, [](const Json&) { return Json::object(); });
    CHECK(reg.info("t.upload")->capabilities == copy.capabilities);
    const Json d = reg.describe();
    REQUIRE(d.size() == 1);
    CHECK(d[0]["capabilities"] == Json::parse(R"(["read","network","publish"])"));
    CHECK(d[0]["readOnly"] == false);
    CHECK(d[0]["capabilitiesDeclared"] == true);
}

TEST_CASE("capabilities: describe() says capabilitiesDeclared false for an undeclared command") {
    CommandRegistry reg;
    add_cap_command(reg, "t.old", true);
    const Json d = reg.describe();
    REQUIRE(d.size() == 1);
    CHECK(d[0]["capabilitiesDeclared"] == false);
    CHECK(d[0]["capabilities"] == Json::parse(R"(["read"])"));
}

TEST_CASE("capabilities: re-adding a copy of a derived info keeps it undeclared; declare_capabilities declares") {
    CommandRegistry reg;
    add_cap_command(reg, "t.reader", true);
    add_cap_command(reg, "t.writer", false);
    for (const char* n : {"t.reader", "t.writer"}) {
        CommandInfo copy = *reg.info(n);  // what the editor does when it wraps a handler
        reg.add(copy, [](const Json&) { return Json::object(); });
        CHECK_FALSE(reg.info(n)->capabilitiesDeclared);
        CHECK(reg.info(n)->capabilities == copy.capabilities);
    }
    CHECK(reg.declare_capabilities("t.writer", CapabilitySet{Capability::Read, Capability::State}));
    CHECK(reg.info("t.writer")->capabilitiesDeclared);
    CHECK(reg.info("t.writer")->capabilities == CapabilitySet{Capability::Read, Capability::State});
    CHECK_FALSE(reg.declare_capabilities("t.missing", CapabilitySet{}));
    // A declared copy stays declared, even when its set equals the derived one.
    CommandInfo copy = *reg.info("t.writer");
    copy.readOnly = true;
    copy.capabilities = CapabilitySet{Capability::Read};
    copy.capabilitiesDeclared = true;
    reg.add(copy, [](const Json&) { return Json::object(); });
    CHECK(reg.info("t.writer")->capabilitiesDeclared);
}

TEST_CASE("capabilities: a call needing a capability the caller lacks is denied with a teaching error") {
    CommandRegistry reg;
    add_cap_command(reg, "t.upload", false, CapabilitySet{Capability::Read, Capability::Publish});
    add_cap_command(reg, "t.local", false, CapabilitySet{Capability::Read, Capability::State});
    CHECK(reg.call("t.upload").ok);  // the user has everything
    {
        CommandCapabilityScope scope(capability_sets::game_player());
        CHECK(reg.call("t.local").ok);
        const CommandResult r =
            reg.call("t.upload", Json::object({{"nonsense", 1}}));  // denied before the arguments are validated
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "capability_denied");
        const std::string message = r.error["message"].get<std::string>();
        CHECK(message.find("t.upload") != std::string::npos);
        CHECK(message.find("'publish'") != std::string::npos);
        CHECK(message.find("makes something public") != std::string::npos);  // the one-line meaning
        CHECK(message.find("the user") != std::string::npos);                // the caller
        CHECK(message.find("{read, state}") != std::string::npos);           // the granted set
        CHECK(message.find("capability 'read'") == std::string::npos);       // only what is missing is named
        const std::string hint = r.error["hint"].get<std::string>();
        CHECK(hint.find("factoria mcp") != std::string::npos);
        CHECK(hint.find("--read-only") != std::string::npos);
        CHECK(hint.find("`capabilities` in its test options") != std::string::npos);
        CHECK(r.error["data"]["missing"] == Json::parse(R"(["publish"])"));
    }
    CHECK(reg.call("t.upload").ok);  // the scope ended
}

TEST_CASE("capabilities: the caller kinds grant their named sets") {
    CommandRegistry reg;
    add_cap_command(reg, "t.outside", false, CapabilitySet{Capability::WriteAnywhere});
    add_cap_command(reg, "t.publish", false, CapabilitySet{Capability::Publish});
    add_cap_command(reg, "t.project", false);
    CHECK(caller_capabilities() == capability_sets::cli_user());
    {
        CommandCallerScope mcp(CommandCaller::Mcp);
        CHECK(caller_capabilities() == capability_sets::mcp());
        CHECK(reg.call("t.project").ok);
        CHECK(reg.call("t.publish").ok);
        CHECK(reg.call("t.outside").error["code"] == "capability_denied");
        CHECK(reg.call("t.outside").error["message"].get<std::string>().find("an MCP client") != std::string::npos);
        {
            CommandCallerScope agent(CommandCaller::Agent);  // inside an MCP call: the narrower of the two
            CHECK(caller_capabilities() == capability_sets::agent());
            CHECK(reg.call("t.publish").error["code"] == "capability_denied");
        }
        CHECK(reg.call("t.publish").ok);
    }
    {
        CommandCallerScope agent(CommandCaller::Agent);
        CHECK(reg.call("t.project").ok);
        CHECK(reg.call("t.publish").error["code"] == "capability_denied");
    }
    {
        CommandCapabilityScope ro(capability_sets::mcp_read_only());
        CHECK_FALSE(reg.call("t.project").ok);
        CHECK(reg.call("t.publish").error["code"] == "capability_denied");
        CHECK(reg.call("t.outside").error["code"] == "capability_denied");
    }
    CHECK(capability_sets::game_player() == CapabilitySet{Capability::Read, Capability::State});
    CHECK(capability_sets::editor_play() == capability_sets::game_player());
    CHECK(capability_sets::test_script() == capability_sets::game_player());
    CHECK(capability_sets::mcp().has(Capability::Publish));
    CHECK_FALSE(capability_sets::mcp().has(Capability::WriteAnywhere));
    CHECK_FALSE(capability_sets::agent().has(Capability::Publish));
    CHECK_FALSE(capability_sets::agent().has(Capability::WriteAnywhere));
}

TEST_CASE("capabilities: a nested scope can narrow but never widen") {
    const CapabilitySet rs{Capability::Read, Capability::State};
    CommandCapabilityScope outer(rs);
    CHECK(caller_capabilities() == rs);
    {
        CommandCapabilityScope wider(CapabilitySet::all());
        CHECK(caller_capabilities() == rs);
    }
    {
        CommandCapabilityScope narrower(CapabilitySet{Capability::Read, Capability::Network});
        CHECK(caller_capabilities() == CapabilitySet{Capability::Read});
    }
    CHECK(caller_capabilities() == rs);
}

TEST_CASE("capabilities: a context captured on one thread is restored on another") {
    CommandRegistry reg;
    add_cap_command(reg, "t.net", false, CapabilitySet{Capability::Network});
    CommandContext captured;
    {
        CommandCallerScope agent(CommandCaller::Agent);
        CommandCapabilityScope narrow(CapabilitySet{Capability::Read, Capability::State, Capability::WriteProject});
        captured = command_context();
    }
    CHECK(captured.caller == CommandCaller::Agent);
    CHECK(captured.capabilities == CapabilitySet{Capability::Read, Capability::State, Capability::WriteProject});
    std::string codeWith, outcomeWithout;
    bool startedWide = false;
    CommandCaller callerInThread = CommandCaller::Mcp;
    CapabilitySet capsInThread;
    std::thread t([&] {
        startedWide = caller_capabilities() == CapabilitySet::all();  // a new thread starts with nothing narrowed
        {
            CommandContextScope scope(captured);
            callerInThread = command_caller();
            capsInThread = caller_capabilities();
            codeWith = reg.call("t.net").error["code"].get<std::string>();
        }
        outcomeWithout = reg.call("t.net").ok ? "ok" : "failed";
    });
    t.join();
    CHECK(startedWide);
    CHECK(callerInThread == CommandCaller::Agent);
    CHECK(capsInThread == captured.capabilities);
    CHECK(codeWith == "capability_denied");
    CHECK(outcomeWithout == "ok");
}

TEST_CASE("capabilities: FACTORIA_CAPABILITIES parses, and an unreadable value is the empty set") {
    CHECK_FALSE(command_capabilities_from_env_value(nullptr).has_value());
    CHECK_FALSE(command_capabilities_from_env_value("").has_value());
    CHECK(*command_capabilities_from_env_value("read,state") == CapabilitySet{Capability::Read, Capability::State});
    CHECK(*command_capabilities_from_env_value("none") == CapabilitySet());
    CHECK(*command_capabilities_from_env_value("read,wirteProject") == CapabilitySet());  // fail closed
    CHECK(capabilities_env_value(CapabilitySet()) == "none");
    CHECK(capabilities_env_value(CapabilitySet{Capability::Read, Capability::State}) == "read,state");
    for (const CapabilitySet& s : {capability_sets::agent(), capability_sets::mcp_read_only(), CapabilitySet()})
        CHECK(*command_capabilities_from_env_value(capabilities_env_value(s).c_str()) == s);
}

namespace {
// A hint provider that says a fixed text with the refused command's name.
struct TextHint final : CapabilityHintProvider {
    explicit TextHint(std::string text) : text_(std::move(text)) {}
    std::string hint(const CapabilityDenial& denial) const override { return text_ + " [" + denial.command.name + "]"; }
    std::string text_;
};
std::shared_ptr<const CapabilityHintProvider> text_hint(std::string text) {
    return std::make_shared<TextHint>(std::move(text));
}
}  // namespace

TEST_CASE("capabilities: a process floor narrows on every thread, never widens, and words the refusals") {
    CommandRegistry reg;
    add_cap_command(reg, "t.project", false);
    add_cap_command(reg, "t.publish", false, CapabilitySet{Capability::Publish});
    add_cap_command(reg, "t.reader", true);
    std::string codeOnThread, messageOnThread, hintOnThread;
    bool readerOnThread = false;
    {
        CommandCapabilityFloor floor(CapabilitySet{Capability::Read, Capability::State},
                                     text_hint("The reviewer role may not."));
        CHECK(caller_capabilities() == CapabilitySet({Capability::Read, Capability::State}));
        {
            CommandCapabilityFloor wider(CapabilitySet::all());  // inside another floor: the intersection
            CHECK(caller_capabilities() == CapabilitySet({Capability::Read, Capability::State}));
        }
        std::thread t([&] {  // a thread with no scope of its own (a `factoria mcp` worker)
            const CommandResult r = reg.call("t.project");
            codeOnThread = r.error["code"].get<std::string>();
            messageOnThread = r.error["message"].get<std::string>();
            hintOnThread = r.error["hint"].get<std::string>();
            readerOnThread = reg.call("t.reader").ok;
        });
        t.join();
        {
            CommandCallerScope agent(CommandCaller::Agent);  // the Agent set is wider than the floor: the floor wins
            CHECK(reg.call("t.publish").error["code"] == "capability_denied");
        }
    }
    CHECK(readerOnThread);
    CHECK(codeOnThread == "capability_denied");
    CHECK(messageOnThread.find("t.project") != std::string::npos);
    CHECK(hintOnThread == "The reviewer role may not. [t.project]");
    CHECK(reg.call("t.project").ok);  // the floor ended
}

TEST_CASE("capabilities: a thread's hint provider beats the floor's, a nested scope without one keeps it, and it "
          "travels in the context") {
    CommandRegistry reg;
    add_cap_command(reg, "t.project", false);
    CommandCapabilityFloor floor(CapabilitySet::all(), text_hint("floor"));
    const auto hint_of = [&] { return reg.call("t.project").error["hint"].get<std::string>(); };
    {
        CommandCapabilityScope ro(CapabilitySet{Capability::Read}, text_hint("critic"));
        CHECK(hint_of() == "critic [t.project]");
        {
            CommandCapabilityScope inner(
                CapabilitySet{Capability::Read});  // no provider of its own: the outer one stays
            CHECK(hint_of() == "critic [t.project]");
        }
        const CommandContext captured = command_context();
        REQUIRE(captured.hint);
        std::string hintThere;
        std::thread t([&] {
            CommandContextScope scope(captured);
            hintThere = hint_of();
        });
        t.join();
        CHECK(hintThere == "critic [t.project]");
    }
    {
        CommandCapabilityScope ro(CapabilitySet{Capability::Read});  // no provider on the thread: the floor's words
        CHECK(hint_of() == "floor [t.project]");
    }
}

TEST_CASE("capabilities: an exception inside a scope restores the outer scope") {
    CommandCapabilityScope outer(CapabilitySet{Capability::Read, Capability::State, Capability::Network});
    const CapabilitySet before = caller_capabilities();
    try {
        CommandCapabilityScope inner(CapabilitySet{Capability::Read});
        CHECK(caller_capabilities() == CapabilitySet{Capability::Read});
        throw std::runtime_error("boom");
    } catch (const std::runtime_error&) {
    }
    CHECK(caller_capabilities() == before);
    CHECK(before == CapabilitySet({Capability::Read, Capability::State, Capability::Network}));
}

TEST_CASE("capabilities: a process floor and a scope intersect") {
    CommandRegistry reg;
    add_cap_command(reg, "t.net", false, CapabilitySet{Capability::Read, Capability::Network});
    add_cap_command(reg, "t.state", false, CapabilitySet{Capability::Read, Capability::State});
    CommandCapabilityFloor floor(CapabilitySet{Capability::Read, Capability::State});
    CommandCapabilityScope scope(
        CapabilitySet{Capability::Read, Capability::Network});  // each is wider than the other in one bit
    CHECK(caller_capabilities() == CapabilitySet{Capability::Read});
    CHECK(reg.call("t.net").error["code"] == "capability_denied");    // the floor lacks network
    CHECK(reg.call("t.state").error["code"] == "capability_denied");  // the scope lacks state
}

TEST_CASE("capabilities: a denied call never reaches an interceptor, a granted one does") {
    CommandRegistry reg;
    add_cap_command(reg, "t.publish", false, CapabilitySet{Capability::Read, Capability::Publish});
    add_cap_command(reg, "t.reader", true);
    int befores = 0, afters = 0;
    auto icp = std::make_shared<CommandInterceptor>();
    icp->wants = [](std::string_view) { return true; };
    icp->before = [&](std::string_view, Json&) -> std::optional<CommandResult> {
        ++befores;
        return std::nullopt;
    };
    icp->after = [&](std::string_view, const Json&, CommandResult&, double) { ++afters; };
    reg.set_interceptor(icp);
    {
        CommandCapabilityScope scope(capability_sets::game_player());
        const CommandResult denied = reg.call("t.publish");
        REQUIRE_FALSE(denied.ok);
        CHECK(denied.error["code"] == "capability_denied");
        CHECK(befores == 0);
        CHECK(afters == 0);
        CHECK(reg.call("t.reader").ok);
        CHECK(befores == 1);
        CHECK(afters == 1);
    }
    CHECK(reg.call("t.publish").ok);  // the user has everything: the interceptor sees it
    CHECK(befores == 2);
    CHECK(afters == 2);
}

TEST_CASE("capabilities: capability_denied lists each missing capability once, in declaration order") {
    CommandRegistry reg;
    add_cap_command(reg, "t.big", false,
                    CapabilitySet{Capability::Publish, Capability::Read, Capability::Network, Capability::Spend});
    CommandCapabilityScope scope(CapabilitySet{Capability::Read});
    const CommandResult r = reg.call("t.big");
    REQUIRE_FALSE(r.ok);
    const std::string message = r.error["message"].get<std::string>();
    std::size_t last = 0;
    for (const char* name : {"capability 'network'", "capability 'spend'", "capability 'publish'"}) {
        const std::size_t at = message.find(name);
        REQUIRE(at != std::string::npos);
        CHECK(at > last);                                        // in declaration order
        CHECK(message.find(name, at + 1) == std::string::npos);  // once
        last = at;
    }
    CHECK(r.error["data"]["missing"] == Json::parse(R"(["network","spend","publish"])"));
}

TEST_CASE(
    "capabilities: require_capability(WriteProject) tells a command with dryRun that a dry run needs no writeProject") {
    CommandRegistry reg;
    for (const bool withDryRun : {true, false}) {
        CommandInfo info;
        info.name = withDryRun ? "t.dry" : "t.plain";
        info.summary = "Asks for writeProject itself.";
        info.capabilities = CapabilitySet{Capability::Read};
        info.capabilitiesDeclared = true;
        info.inputSchema = Json::parse(withDryRun ? R"({"type":"object","properties":{"dryRun":{"type":"boolean"}}})"
                                                  : R"({"type":"object","properties":{"path":{"type":"string"}}})");
        const std::string name = info.name;
        reg.add(info, [name](const Json&) -> Json {
            require_capability(Capability::WriteProject, name, "writing the file");
            return Json::object();
        });
    }
    CommandCapabilityScope scope(CapabilitySet{Capability::Read});
    const CommandResult dry = reg.call("t.dry");
    REQUIRE_FALSE(dry.ok);
    CHECK(dry.error["code"] == "capability_denied");
    CHECK(dry.error["hint"].get<std::string>().find("dryRun: true") != std::string::npos);
    const CommandResult plain = reg.call("t.plain");
    REQUIRE_FALSE(plain.ok);
    CHECK(plain.error["hint"].get<std::string>().find("dryRun") == std::string::npos);
}

TEST_CASE("capabilities: an empty declaration is refused and teaches, from core and from the parser") {
    CommandRegistry reg;
    add_cap_command(reg, "t.writer", false);
    const CapabilitySet before = reg.info("t.writer")->capabilities;
    // declare_capabilities / declare_command_capabilities: the command keeps what it had.
    CHECK_FALSE(reg.declare_capabilities("t.writer", CapabilitySet{}));
    declare_command_capabilities(reg, {{"t.writer", CapabilitySet{}}});
    CHECK(reg.info("t.writer")->capabilities == before);
    CHECK_FALSE(reg.info("t.writer")->capabilitiesDeclared);
    // The parser every JSON entry point shares (a JS tool, a plugin).
    const Result<CapabilitySet> empty = CapabilitySet::parse_declaration(Json::array(), "/capabilities");
    REQUIRE_FALSE(empty.ok());
    CHECK(empty.error().message.find("at least \"read\"") != std::string::npos);
    CHECK(empty.error().message.find("/capabilities") != std::string::npos);
    CHECK(empty.error().hint.find("[\"read\"]") != std::string::npos);
    CHECK(CapabilitySet::parse_declaration(Json::parse(R"(["read"])")).ok());
    CHECK(
        CapabilitySet::parse(Json::array()).ok());  // a plain parse (a test's `capabilities` option) still accepts none
    // The root is named properly, not as "at /".
    const Result<CapabilitySet> badRoot = CapabilitySet::parse(Json::parse("{}"));
    REQUIRE_FALSE(badRoot.ok());
    CHECK(badRoot.error().message.find("at /") == std::string::npos);
    const Result<CapabilitySet> badName = CapabilitySet::parse(Json("wirteProject"));
    REQUIRE_FALSE(badName.ok());
    CHECK(badName.error().message.find("at /") == std::string::npos);
}

TEST_CASE("capabilities: names, JSON and parsing, with did-you-mean on an unknown name") {
    const CapabilitySet set{Capability::State, Capability::Read, Capability::Publish};
    CHECK(set.names() == std::vector<std::string>{"read", "state", "publish"});
    CHECK(set.to_json() == Json::parse(R"(["read","state","publish"])"));
    CHECK(set.to_string() == "{read, state, publish}");
    CHECK(CapabilitySet().to_string() == "{}");
    CHECK(set.has(Capability::Read));
    CHECK_FALSE(set.has(Capability::Spend));
    CHECK(set.without(Capability::Read).with(Capability::Spend) ==
          CapabilitySet{Capability::State, Capability::Publish, Capability::Spend});
    CHECK(set.intersect(CapabilitySet{Capability::State, Capability::Network}) == CapabilitySet{Capability::State});
    CHECK(CapabilitySet::all().names().size() == static_cast<std::size_t>(kCapabilityCount));
    for (const std::string& n : capability_names()) {  // names round-trip and every one is documented
        const std::optional<Capability> c = capability_from_name(n);
        REQUIRE(c.has_value());
        CHECK(n == capability_name(*c));
        CHECK(std::string(capability_doc(*c)).size() > 10);
    }

    const Result<CapabilitySet> ok = CapabilitySet::parse(Json::parse(R"(["read","writeProject"])"));
    REQUIRE(ok.ok());
    CHECK(*ok == CapabilitySet{Capability::Read, Capability::WriteProject});
    CHECK(*CapabilitySet::parse(Json("network")) == CapabilitySet{Capability::Network});
    CHECK(*CapabilitySet::parse_list("read, state network") ==
          CapabilitySet{Capability::Read, Capability::State, Capability::Network});

    const Result<CapabilitySet> bad = CapabilitySet::parse(Json::parse(R"(["read","wirteProject"])"), "/capabilities");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("'wirteProject'") != std::string::npos);
    CHECK(bad.error().message.find("/capabilities/1") != std::string::npos);
    CHECK(bad.error().hint.find("Did you mean 'writeProject'?") != std::string::npos);
    CHECK(bad.error().hint.find("Valid: read, state") != std::string::npos);
    CHECK_FALSE(CapabilitySet::parse(Json::parse("[1]")).ok());
    CHECK_FALSE(CapabilitySet::parse(Json::parse("{}")).ok());
    CHECK_FALSE(CapabilitySet::parse_list("read, writ").ok());
}

TEST_CASE("project content as data: the set is sorted and unique, the fence beats any run of backticks") {
    const auto& names = fa::project_content_commands();
    REQUIRE_FALSE(names.empty());
    for (std::size_t i = 1; i < names.size(); ++i)
        CHECK(names[i - 1] < names[i]);  // sorted: the lookup is a binary search
    for (const std::string& n : names) CHECK(fa::command_carries_project_content(n));
    CHECK_FALSE(fa::command_carries_project_content("fs.write"));
    CHECK_FALSE(fa::command_carries_project_content("docs.read"));
    CHECK_FALSE(fa::command_carries_project_content(""));
    for (const char* n : {"fs.read", "fs.list", "script.eval", "game.state", "feedback.verdicts",
                          "feedback.share_preview", "project.validate", "ai.run", "ai.review", "play.to_test",
                          "design.review", "review.fix_step", "review.build_to"})
        CHECK_MESSAGE(fa::command_carries_project_content(n), n);

    const std::string text = "a ````` b `` c";
    const std::string fenced = fa::fence_content(text);
    CHECK(fenced == std::string(6, '`') + "\n" + text + "\n" + std::string(6, '`'));
    CHECK(fa::fence_content("plain").rfind("```\n", 0) == 0);
    CHECK(fa::wrap_content_for_model("marker", "x") == "marker\n```\nx\n```");
    CHECK(fa::agent_report_marker("worker").find("worker") != std::string::npos);
}

TEST_CASE("command: an unavailable entry ending in an underscore is exact, one ending in a dot is a prefix") {
    auto reg = make_registry();
    reg.mark_unavailable("zz_exact_", Feature::Video);
    reg.mark_unavailable("yy.", Feature::Video);
    CHECK(reg.find_unavailable("zz_exact_").has_value());
    CHECK(reg.find_unavailable("zz.exact.").has_value());  // MCP spelling of the same name
    CHECK_FALSE(reg.find_unavailable("zz_exact_more").has_value());
    CHECK_FALSE(reg.find_unavailable("zz.exact.more").has_value());
    CHECK(reg.find_unavailable("yy.more").has_value());
    CHECK(reg.find_unavailable("yy_more").has_value());
}

TEST_CASE("command: a command the profile leaves out answers the teaching error, with no near names") {
    auto reg = make_registry();
    reg.mark_unavailable("wfc.", Feature::DevCommands);
    reg.mark_unavailable("math.sub", Feature::Video);
    reg.mark_unavailable("math.add", Feature::Video);  // a command of that name is registered: not recorded
    REQUIRE(reg.unavailable().size() == 2);

    auto r = reg.call("wfc.generate", Json::object());  // a prefix record covers the group
    REQUIRE(!r.ok);
    CHECK(r.error["code"] == "feature_unavailable");
    const std::string message = r.error["message"].get<std::string>();
    const std::string hint = r.error["hint"].get<std::string>();
    CHECK(message == "wfc.generate is not in this player: the 'playable' profile has no " +
                         std::string(FeatureSet::doc(Feature::DevCommands)));
    // A development command is in no export: the hint does not send the author to the full web player.
    CHECK(hint.find("development command") != std::string::npos);
    CHECK(hint.find("Remove the call to wfc.generate") != std::string::npos);
    CHECK(hint.find("full web player") == std::string::npos);
    CHECK(hint.find("Did you mean") == std::string::npos);
    CHECK(hint.find("math.add") == std::string::npos);

    auto exact = reg.call("math.sub", Json::object());  // near "math.add", and still no suggestion
    REQUIRE(!exact.ok);
    CHECK(exact.error["code"] == "feature_unavailable");
    CHECK(exact.error["message"].get<std::string>().find(std::string(FeatureSet::doc(Feature::Video))) !=
          std::string::npos);
    CHECK(reg.find_unavailable("wfc_generate")->name == "wfc.");  // the MCP spelling
    CHECK(reg.call("wfc_generate", Json::object()).error["code"] == "feature_unavailable");

    CHECK_FALSE(reg.find_unavailable("math.add"));
    CHECK_FALSE(reg.find_unavailable("wfcx.generate"));                             // a prefix is the group "wfc." only
    CHECK(reg.call("math.ad", Json::object()).error["code"] == "unknown_command");  // other unknown names are unchanged
    CHECK(reg.call("math.add", Json::object({{"a", 1}})).ok);

    // The longest prefix wins, an exact record beats a prefix, and an unmarked name is unknown again.
    reg.mark_unavailable("wfc.deep.", Feature::Video);
    reg.mark_unavailable("wfc.exact", Feature::Mp3);
    CHECK(reg.find_unavailable("wfc.deep.x")->feature == Feature::Video);
    CHECK(reg.find_unavailable("wfc.exact")->feature == Feature::Mp3);
    CHECK(reg.find_unavailable("wfc.other")->feature == Feature::DevCommands);
    CHECK(reg.unmark_unavailable("wfc."));
    CHECK_FALSE(reg.unmark_unavailable("wfc."));
    CHECK(reg.call("wfc.generate", Json::object()).error["code"] == "unknown_command");

    // A command registered after its mark answers normally.
    reg.mark_unavailable("late.cmd", Feature::Video);
    CommandInfo late;
    late.name = "late.cmd";
    late.category = "late";
    reg.add(late, [](const Json&) { return Json::object(); });
    CHECK_FALSE(reg.find_unavailable("late.cmd"));
    CHECK(reg.call("late.cmd").ok);
}

TEST_CASE("command: a watch sees the outermost calls of its thread, and may refuse one") {
    CommandRegistry reg = make_registry();
    CommandInfo outer;
    outer.name = "test.outer";
    outer.readOnly = false;
    outer.category = "test";
    reg.add(outer, [&reg](const Json&) { return reg.call("math.add", {{"a", 1}}).result; });

    std::vector<std::string> seen;
    bool refuse = false;
    CommandWatch watch;
    watch.before = [&](std::string_view name, const Json&) -> std::optional<CommandResult> {
        if (!refuse) return std::nullopt;
        CommandResult r;
        r.error = Json::object({{"code", "folder_locked"}, {"message", std::string(name)}});
        return r;
    };
    watch.after = [&](std::string_view name, const Json&, const CommandResult& r) {
        seen.push_back(std::string(name) + (r.ok ? "" : " failed"));
    };
    {
        const CommandWatchScope watched(watch);
        CHECK(reg.call("test.outer").ok);  // the call its handler makes is part of it
        CHECK_FALSE(reg.call("test.fail").ok);
        refuse = true;
        const CommandResult r = reg.call("math.add", {{"a", 1}});
        CHECK_FALSE(r.ok);
        CHECK(r.error.value("code", "") == "folder_locked");
        std::thread([&reg] {
            CHECK(reg.call("math.add", {{"a", 1}}).ok);
        }).join();  // another thread's calls are its own
    }
    CHECK(reg.call("math.add", {{"a", 1}}).ok);
    CHECK(seen == std::vector<std::string>{"test.outer", "test.fail failed"});
}
