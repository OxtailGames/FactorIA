// Commands with `device` in the editor (docs/LIVE_EDITS.md, "Commands on a device"). They wait for a game on a linked
// device, from seconds to minutes, and change nothing of the scene open here: they never run on the UI thread.
#pragma once

#include <atomic>
#include <cstddef>
#include <future>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/command.h"

namespace fa::editor {

// Whether this call goes to a linked device. `device` alone does not say it: lightmap.bake has an argument of that name.
bool command_runs_on_device(std::string_view name, const Json& args);

// The AI's: runs `handler` on the calling thread, an agent's. `stop` (the run's Stop) and the request's own cancel
// (command_cancel_flag) both end the wait.
Json run_waiting_for_device(const CommandHandler& handler, const Json& args, const std::atomic<bool>& stop);

// The Console's: each command runs on a thread of its own, and poll() hands over the answers that have arrived.
class DeviceConsoleCalls {
public:
    DeviceConsoleCalls() = default;
    ~DeviceConsoleCalls() { cancel(); }
    DeviceConsoleCalls(const DeviceConsoleCalls&) = delete;
    DeviceConsoleCalls& operator=(const DeviceConsoleCalls&) = delete;

    // `info` and `handler` are copies of the engine's: the thread reads no registry the UI thread may change.
    void start(const CommandInfo& info, CommandHandler handler, Json args);
    std::vector<std::pair<std::string, CommandResult>> poll();
    void cancel();  // ends every call and waits for it (closing the project or the editor)
    std::size_t running() const { return calls_.size(); }

private:
    std::atomic<bool> stop_{false};
    std::vector<std::pair<std::string, std::future<CommandResult>>> calls_;
};

}  // namespace fa::editor
