// Unit tests for the editor's GPU-free pieces. The windowed end-to-end test is
// fa_editor_autotest (ctest label "gpu").
#include <atomic>
#include <chrono>
#include <thread>

#include "doctest.h"
#include "editor_internal.h"
#include "fa/scene/postprocess.h"

using namespace fa;
using namespace fa::editor;

TEST_CASE("case-insensitive filter") {
    CHECK(contains_ci("Main Camera", "cam"));
    CHECK(contains_ci("Main Camera", ""));
    CHECK_FALSE(contains_ci("Player", "enemy"));
}

TEST_CASE("MainThreadQueue runs worker-thread calls on the pumping thread") {
    MainThreadQueue q;
    std::atomic<bool> done{false};
    CommandResult result;
    std::thread::id workerId, runId;
    std::thread worker([&] {
        workerId = std::this_thread::get_id();
        result = q.call("x.y", Json::object({{"a", 1}}), nullptr);
        done = true;
    });
    int ran = 0;
    for (int i = 0; i < 400 && !done; ++i) {
        ran += q.pump([&](const std::string& name, const Json& args) {
            runId = std::this_thread::get_id();
            CommandResult r;
            r.ok = true;
            r.result = Json::object({{"name", name}, {"a", args.value("a", 0)}});
            return r;
        });
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    }
    worker.join();
    CHECK(ran == 1);
    CHECK(result.ok);
    CHECK(result.result["name"] == "x.y");
    CHECK(result.result["a"] == 1);
    CHECK(runId == std::this_thread::get_id());
    CHECK(runId != workerId);
}

namespace {
struct FixedHint final : CapabilityHintProvider {
    std::string hint(const CapabilityDenial&) const override { return "Ask the user."; }
};
}  // namespace

TEST_CASE("MainThreadQueue: a queued command keeps the caller, the capability set and the hint words of the thread "
          "that asked") {
    MainThreadQueue q;
    const CapabilitySet roleSet{Capability::Read, Capability::State};
    std::atomic<bool> done{false};
    CommandCaller callerSeen = CommandCaller::User;
    CapabilitySet setSeen = CapabilitySet::all();
    bool hintSeen = false;
    std::thread worker([&] {
        CommandCallerScope caller(CommandCaller::Mcp);
        CommandCapabilityScope caps(roleSet, std::make_shared<FixedHint>());
        q.call("x.y", Json::object(), nullptr);
        done = true;
    });
    // A loaded VM may take long to start the worker: wait up to 30 s, and close the queue before joining so nothing can hang.
    const auto limit = std::chrono::steady_clock::now() + std::chrono::seconds(30);
    while (!done && std::chrono::steady_clock::now() < limit) {
        q.pump([&](const std::string&, const Json&) {
            callerSeen = command_caller();
            setSeen = caller_capabilities();
            hintSeen = command_context().hint != nullptr;
            CommandResult r;
            r.ok = true;
            return r;
        });
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    }
    q.close();
    worker.join();
    CHECK(done);
    CHECK(callerSeen == CommandCaller::Mcp);
    CHECK(setSeen == roleSet);  // not the main thread's own set (a user's: everything)
    CHECK(hintSeen);
    // and the pumping thread is back to its own afterwards
    CHECK(command_caller() == CommandCaller::User);
    CHECK(caller_capabilities() == capability_sets::cli_user());
    CHECK(command_context().hint == nullptr);
}

TEST_CASE("MainThreadQueue pump stops at its time budget and keeps the rest queued") {
    MainThreadQueue q;
    std::atomic<int> done{0};
    std::vector<std::thread> workers;
    for (int i = 0; i < 3; ++i)
        workers.emplace_back([&, i] {
            q.call("job." + std::to_string(i), Json::object(), nullptr);
            ++done;
        });
    std::this_thread::sleep_for(std::chrono::milliseconds(150));  // let all three enqueue
    auto slow = [&](const std::string&, const Json&) -> std::optional<CommandResult> {
        std::this_thread::sleep_for(std::chrono::milliseconds(30));
        CommandResult r;
        r.ok = true;
        return r;
    };
    CHECK(q.pump(slow, 10.0) == 1);  // the first job overran the budget: the others wait for the next frame
    CHECK(q.pump(slow, 10.0) == 1);
    CHECK(q.pump(slow, 10.0) == 1);
    CHECK(q.pump(slow, 10.0) == 0);
    for (auto& w : workers) w.join();
    CHECK(done == 3);
}

TEST_CASE("MainThreadQueue fails pending calls when closed or cancelled") {
    MainThreadQueue q;
    std::atomic<bool> cancel{false};
    CommandResult r1, r2;
    std::thread t1([&] { r1 = q.call("a.b", Json::object(), &cancel); });
    std::this_thread::sleep_for(std::chrono::milliseconds(60));
    cancel = true;
    t1.join();
    CHECK_FALSE(r1.ok);
    std::thread t2([&] { r2 = q.call("a.b", Json::object(), nullptr); });
    std::this_thread::sleep_for(std::chrono::milliseconds(60));
    q.close();
    t2.join();
    CHECK_FALSE(r2.ok);
    CommandResult r3 = q.call("a.b", Json::object(), nullptr);  // closed queue rejects immediately
    CHECK_FALSE(r3.ok);
    CHECK(r3.error["code"] == "unavailable");
}

TEST_CASE("MainThreadQueue: the calling request's cancel drops a job the main thread has not started") {
    MainThreadQueue q;
    std::atomic<bool> request{false};
    CommandResult r;
    std::thread t([&] {
        CommandCancelScope scope(&request);  // what the MCP server installs for a request (notifications/cancelled)
        r = q.call("a.b", Json::object(), nullptr);
    });
    while (q.size() == 0) std::this_thread::sleep_for(std::chrono::milliseconds(5));
    request = true;
    t.join();
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"] == "cancelled");
    int ran = q.pump([](const std::string&, const Json&) -> std::optional<CommandResult> { return CommandResult{}; });
    CHECK(ran == 0);  // the abandoned job is skipped, not run
}

TEST_CASE("commands that only write files do not count as scene edits") {
    Editor ed{EditorOptions{}};
    CHECK_FALSE(ed.command_edits_scene("prefab.save", Json::object()));
    CHECK_FALSE(ed.command_edits_scene("scene.format", Json::object()));
    CHECK_FALSE(ed.command_edits_scene("scene.ascii_edit", Json::parse(R"({"file":"levels/1.json","ops":[]})")));
    CHECK_FALSE(ed.command_edits_scene("scene.import_ascii",
                                       Json::parse(R"({"path":"scenes/x.scene.json","rows":["#"],"legend":{"#":0}})")));
    CHECK(ed.command_edits_scene("scene.import_ascii",
                                 Json::parse(R"({"rows":["#"],"legend":{"#":0}})")));  // the running world
    CHECK(ed.command_edits_scene("scene.spawn", Json::object()));
    CHECK(ed.command_edits_scene("scene.set_component", Json::object()));
    // a dry run only lists what it would reset: no undo step, no scene save
    CHECK_FALSE(ed.command_edits_scene("ui.reset_layout_positions", Json::parse(R"({"dryRun":true})")));
    CHECK(ed.command_edits_scene("ui.reset_layout_positions", Json::parse(R"({"dryRun":false})")));
    CHECK(ed.command_edits_scene("ui.reset_layout_positions", Json::object()));
    // animator.*: a graph file is not the scene, an Animator of an entity is; the running game's commands edit nothing
    const Json file = Json::parse(R"({"graph":"anim/hero.animgraph.json"})");
    const Json entity = Json::parse(R"({"entity":"hero"})");
    for (const char* name : {"animator.create", "animator.set_state", "animator.remove_state", "animator.set_transition",
                             "animator.set_layer", "animator.set_param", "animator.set_layout"}) {
        CHECK_FALSE_MESSAGE(ed.command_edits_scene(name, file), name);
        CHECK_MESSAGE(ed.command_edits_scene(name, entity), name);
    }
    CHECK(ed.command_edits_scene("animator.extract", entity));
    CHECK(ed.command_edits_scene("animator.inline", entity));
    CHECK(ed.command_edits_scene("animator.create",
                                 Json::parse(R"({"graph":"anim/hero.animgraph.json","entity":"hero"})")));
    CHECK_FALSE(ed.command_edits_scene("animator.set_state", Json::parse(R"({"entity":"hero","dryRun":true})")));
    for (const char* name :
         {"animator.set", "animator.trigger", "animator.scrub", "animator.state", "animator.get"})
        CHECK_FALSE_MESSAGE(ed.command_edits_scene(name, entity), name);
    CHECK_FALSE(ed.command_edits_scene(
        "animator.restore", Json::parse(R"({"files":[{"path":"anim/hero.animgraph.json","text":null}]})")));
    CHECK(ed.command_edits_scene("animator.restore",
                                 Json::parse(R"({"entities":[{"entity":"hero","remove":true}]})")));
}

// The AI reads these registrations (api.components) and writes through the same patch_component call as scene.set_component.
TEST_CASE("reflected fields: PostProcess bloom, Shape2D diamond and Tilemap columns have docs, ranges and defaults") {
    World w;  // registers the built-in components
    const TypeInfo* cam = TypeRegistry::global().find("PostProcess");
    REQUIRE(cam);
    auto field = [](const TypeInfo& t, const char* name) -> const FieldInfo& {
        for (const FieldInfo& f : t.fields)
            if (f.name == name) return f;
        FAIL("no field " << name << " on " << t.name);
        return t.fields.front();
    };
    CHECK(field(*cam, "bloomEnabled").kind == FieldKind::Bool);
    const FieldInfo& threshold = field(*cam, "bloomThreshold");
    const FieldInfo& intensity = field(*cam, "bloomIntensity");
    const FieldInfo& radius = field(*cam, "bloomRadius");
    CHECK(threshold.kind == FieldKind::Float);
    CHECK(threshold.minValue == 0.0f);
    CHECK(threshold.maxValue == 20.0f);
    CHECK(intensity.minValue == 0.0f);
    CHECK(intensity.maxValue == 10.0f);
    CHECK(radius.minValue == 1.0f);
    CHECK(radius.maxValue == 128.0f);
    CHECK(field(*cam, "bloomScreenSpace").kind == FieldKind::Bool);
    for (const char* n : {"bloomEnabled", "bloomThreshold", "bloomIntensity", "bloomRadius", "bloomScreenSpace"}) {
        CAPTURE(n);
        CHECK(field(*cam, n).doc.size() > 40);  // the doc string is what the AI reads
    }

    const TypeInfo* shape = TypeRegistry::global().find("Shape2D");
    REQUIRE(shape);
    const FieldInfo& kind = field(*shape, "shape");
    CHECK(kind.kind == FieldKind::Enum);
    CHECK(std::find(kind.enumNames.begin(), kind.enumNames.end(), "diamond") != kind.enumNames.end());

    const TypeInfo* tilemap = TypeRegistry::global().find("Tilemap");
    REQUIRE(tilemap);
    const FieldInfo& columns = field(*tilemap, "columns");
    CHECK(columns.kind == FieldKind::Int);
    CHECK(columns.minValue == 0.0f);  // 0 = derived from the tileset image
    CHECK(columns.maxValue == 4096.0f);
    CHECK(columns.doc.find("0 (the default) derives") != std::string::npos);

    // Writing through patch_component: in range works, out of range is refused with a teaching message and leaves the value alone.
    Entity e = w.create("cam", "cam");
    REQUIRE(patch_component(w, e, *cam, Json::object({{"bloomEnabled", true}, {"bloomIntensity", 3.5}})).ok());
    CHECK(w.get<PostProcess>(e)->bloomEnabled);
    CHECK(w.get<PostProcess>(e)->bloomIntensity == doctest::Approx(3.5f));
    auto bad = patch_component(w, e, *cam, Json::object({{"bloomRadius", 500}}));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().to_string().find("128") != std::string::npos);
    CHECK(w.get<PostProcess>(e)->bloomRadius == doctest::Approx(20.0f));
    REQUIRE(patch_component(w, e, *shape, Json::object({{"shape", "diamond"}})).ok());
    CHECK(w.get<Shape2D>(e)->shape == ShapeType::Diamond);
    REQUIRE(patch_component(w, e, *tilemap, Json::object({{"columns", 0}})).ok());
    CHECK_FALSE(patch_component(w, e, *tilemap, Json::object({{"columns", 5000}})).ok());
    CHECK(w.get<Tilemap>(e)->columns == 0);
}
