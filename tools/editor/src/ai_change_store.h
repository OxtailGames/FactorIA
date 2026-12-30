#pragma once
// The models of what runs changed (ai_changes.h) and the person's marks on them: made, read and written on one worker
// thread, so the editor's thread never waits for them. Kept in one folder, a file per run; the oldest are dropped.

#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <deque>
#include <filesystem>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <set>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "ai_changes.h"

namespace fa::editor {

struct ChangeView {
    std::shared_ptr<const ChangeModel> model;  // null while it is made or read (`pending`), or when there is none
    std::shared_ptr<const ChangeMarks> marks;  // never null beside a model
    bool pending = false;
};

class ChangeStore {
public:
    using Source = std::function<ChangeSource(const std::atomic<bool>& cancel)>;  // called on the worker

    static constexpr std::size_t kKeptFiles = 60;  // runs whose changes stay on disk
    // Held in memory. One that was let go and is asked for again raises it, up to kKeptFiles: what a conversation shows at once
    // is never read over and over.
    static constexpr std::size_t kKeptModels = 32;

    ChangeStore() = default;
    ~ChangeStore();  // stops the model in the making; marks asked for are still written
    ChangeStore(const ChangeStore&) = delete;
    ChangeStore& operator=(const ChangeStore&) = delete;

    // The folder the models are kept in. Another folder forgets what is held.
    void open(const std::filesystem::path& dir);
    void build(const std::string& checkpoint, Source source);
    ChangeView get(const std::string& checkpoint);  // asks the worker for it the first time
    void set_marks(const std::string& checkpoint, ChangeMarks marks);
    // Some entries' marks, whether or not the model is held: an undo step can outlive it.
    void patch_marks(const std::string& checkpoint, std::vector<std::pair<std::size_t, ChangeMark>> marks);
    std::uint64_t revision() const;  // goes up when a model arrives or marks change
    bool busy() const;               // a job waits or runs
    void wait();                     // until none does (tests)

private:
    struct Entry {
        ChangeView view;
        std::uint64_t used = 0;
    };
    struct Job {
        std::function<void()> run;
        bool writes = false;  // done even while closing
    };
    void post(std::function<void()> run, bool writes);  // with mutex_ held
    void loop();
    void publish(const std::string& checkpoint, std::uint64_t generation, std::shared_ptr<const ChangeModel> model,
                 std::shared_ptr<const ChangeMarks> marks);
    static void prune(const std::filesystem::path& dir);

    mutable std::mutex mutex_;
    std::condition_variable cv_, idle_;
    std::deque<Job> jobs_;
    std::map<std::string, Entry> entries_;
    std::filesystem::path dir_;
    std::size_t limit_ = kKeptModels;
    std::set<std::string> dropped_;  // let go since the folder was opened
    std::uint64_t generation_ = 0, revision_ = 0, clock_ = 0;
    std::atomic<bool> cancel_{false};
    bool running_ = false, quit_ = false;
    std::thread thread_;
};

}  // namespace fa::editor
