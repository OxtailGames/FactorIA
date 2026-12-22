// Commands with `device` in the editor's AI and Console: off the calling UI thread, and ended by Stop.
#include <doctest.h>

#include <chrono>
#include <thread>

#include "device_call.h"

using namespace fa;
using namespace fa::editor;

namespace {

// What a command that waits for a device does: it returns once its request is cancelled or `answer` is set.
CommandHandler waits_for(std::atomic<bool>& answer, std::atomic<bool>& waiting) {
    return [&answer, &waiting](const Json&) -> Json {
        waiting = true;
        while (!answer && !command_cancelled()) std::this_thread::sleep_for(std::chrono::milliseconds(2));
        if (command_cancelled()) throw CommandError("cancelled", "cancelled", "");
        return Json::object({{"answered", true}});
    };
}

std::string code_of(const std::function<void()>& call) {
    try {
        call();
    } catch (const CommandError& e) {
        return e.code;
    }
    return "";
}

// The cap is a safety net far above what a loaded machine takes.
bool wait_until(const std::function<bool()>& done) {
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(120);
    while (!done()) {
        if (std::chrono::steady_clock::now() > deadline) return false;
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    return true;
}

}  // namespace

TEST_CASE("device commands in the editor: Stop and the request's cancel both end the wait, on the caller's thread") {
    CHECK(command_runs_on_device("game.state", Json::object({{"device", "any"}})));
    CHECK_FALSE(command_runs_on_device("game.state", Json::object({{"id", "x"}})));
    CHECK_FALSE(command_runs_on_device("game.state", Json()));
    CHECK_FALSE(command_runs_on_device("lightmap.bake", Json::object({{"device", "gpu"}})));  // the graphics card

    for (const bool byRequest : {false, true}) {
        CAPTURE(byRequest);
        std::atomic<bool> stop{false}, request{false}, answer{false}, waiting{false};
        std::thread presser([&] {
            wait_until([&] { return waiting.load(); });
            (byRequest ? request : stop) = true;
        });
        const CommandCancelScope scope(&request);
        CHECK(code_of([&] { run_waiting_for_device(waits_for(answer, waiting), Json::object(), stop); }) ==
              "cancelled");
        presser.join();
        CHECK(command_cancel_flag() == &request);
    }

    std::atomic<bool> stop{true}, answer{true}, waiting{false};
    CHECK(code_of([&] { run_waiting_for_device(waits_for(answer, waiting), Json::object(), stop); }) == "cancelled");
    CHECK_FALSE(waiting);  // nothing is sent for a run that was stopped
    stop = false;
    CHECK(run_waiting_for_device(waits_for(answer, waiting), Json::object(), stop)["answered"] == true);
}

TEST_CASE("device commands in the editor: the Console's run on their own threads and end with the project") {
    CommandInfo info;
    info.name = "game.state";
    info.inputSchema["properties"]["device"] = Json::object({{"type", "string"}});  // as the engine's command has
    std::atomic<bool> answer{false}, waiting{false};
    DeviceConsoleCalls calls;
    calls.start(info, waits_for(answer, waiting), Json::object({{"device", "any"}}));
    REQUIRE(wait_until([&] { return waiting.load(); }));
    CHECK(calls.poll().empty());  // start() and poll() come back while the command waits
    CHECK(calls.running() == 1);
    answer = true;
    std::vector<std::pair<std::string, CommandResult>> done;
    REQUIRE(wait_until([&] {
        done = calls.poll();
        return !done.empty();
    }));
    CHECK(done[0].first == "game.state");
    CHECK(done[0].second.ok);
    CHECK(calls.running() == 0);

    answer = false;
    waiting = false;
    calls.start(info, waits_for(answer, waiting), Json::object());
    REQUIRE(wait_until([&] { return waiting.load(); }));
    calls.cancel();  // returns once the thread ended
    CHECK(calls.running() == 0);
}
