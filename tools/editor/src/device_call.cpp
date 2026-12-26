#include "device_call.h"

#include <chrono>
#include <condition_variable>
#include <memory>
#include <mutex>
#include <thread>

#include "fa/live/protocol.h"
#include "fa/platform/app.h"

namespace fa::editor {

bool command_runs_on_device(std::string_view name, const Json& args) {
    return args.is_object() && args.contains("device") && live::is_device_command(name);
}

Json run_waiting_for_device(const CommandHandler& handler, const Json& args, const std::atomic<bool>& stop) {
    const std::atomic<bool>* request = command_cancel_flag();
    const auto stopped = [&stop, request] { return stop.load() || (request && request->load()); };
    if (stopped()) throw CommandError("cancelled", "Not sent to the device: the run was stopped.");

    // The handler watches one flag (command_cancelled), so a second thread sets it when either of the two is set.
    std::atomic<bool> cancelled{false};
    std::mutex mutex;
    std::condition_variable wake;
    bool done = false;
    struct Watcher {
        std::thread thread;
        std::mutex& mutex;
        std::condition_variable& wake;
        bool& done;
        ~Watcher() {
            {
                const std::lock_guard<std::mutex> lock(mutex);
                done = true;
            }
            wake.notify_all();
            thread.join();
        }
    } watcher{std::thread([&] {
                  std::unique_lock<std::mutex> lock(mutex);
                  while (!wake.wait_for(lock, std::chrono::milliseconds(25), [&done] { return done; }))
                      if (stopped()) cancelled = true;
              }),
              mutex, wake, done};
    const CommandCancelScope scope(&cancelled);
    return handler(args);
}

void DeviceConsoleCalls::start(const CommandInfo& info, CommandHandler handler, Json args) {
    auto one = std::make_shared<CommandRegistry>();
    one->add(info, std::move(handler));
    calls_.emplace_back(info.name,
                        std::async(std::launch::async, [this, one, name = info.name, args = std::move(args)] {
                            const AppWakeOnExit wake("device console");
                            const CommandCancelScope scope(&stop_);
                            return one->call(name, args);
                        }));
}

std::vector<std::pair<std::string, CommandResult>> DeviceConsoleCalls::poll() {
    std::vector<std::pair<std::string, CommandResult>> out;
    for (auto it = calls_.begin(); it != calls_.end();) {
        if (it->second.wait_for(std::chrono::seconds(0)) != std::future_status::ready) {
            ++it;
            continue;
        }
        out.emplace_back(it->first, it->second.get());
        it = calls_.erase(it);
    }
    return out;
}

void DeviceConsoleCalls::cancel() {
    stop_ = true;
    calls_.clear();  // the future of std::async waits for its thread
    stop_ = false;
}

}  // namespace fa::editor
