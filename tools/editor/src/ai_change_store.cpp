#include "ai_change_store.h"

#include <algorithm>
#include <utility>
#include <vector>

#include "fa/core/fs.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

namespace {

constexpr std::uintmax_t kMaxFile = 32u << 20;  // a longer file is not one of ours
constexpr const char* kMarksSuffix = ".marks.json";

// A checkpoint id names a file: letters, digits, '-' and '_' only.
bool usable(const std::string& id) {
    return !id.empty() && id.size() <= 80 && std::ranges::all_of(id, [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '-' || c == '_';
    });
}

stdfs::path model_file(const stdfs::path& dir, const std::string& id) { return dir / (id + ".json"); }
stdfs::path marks_file(const stdfs::path& dir, const std::string& id) { return dir / (id + kMarksSuffix); }

Json read_file(const stdfs::path& file) {
    std::error_code ec;
    const std::uintmax_t size = stdfs::file_size(file, ec);
    if (ec || size > kMaxFile) return Json();
    const Result<std::string> text = fs::read_text(fs::path_to_utf8(file));
    if (!text.ok()) return Json();
    Json j = Json::parse(text.value(), nullptr, false);
    return j.is_discarded() ? Json() : j;
}

// A failure leaves the file as it was: the change is then not listed after a restart, nothing else.
bool write_file(const stdfs::path& file, const Json& j) {
    const fs::UnflushedWrites unflushed;
    return fs::write_text(fs::path_to_utf8(file), j.dump(-1, ' ', false, Json::error_handler_t::replace)).ok();
}

}  // namespace

ChangeStore::~ChangeStore() {
    {
        std::lock_guard<std::mutex> lock(mutex_);
        quit_ = true;
        cancel_ = true;
    }
    cv_.notify_all();
    if (thread_.joinable()) thread_.join();
}

void ChangeStore::open(const stdfs::path& dir) {
    std::lock_guard<std::mutex> lock(mutex_);
    if (dir == dir_) return;
    dir_ = dir;
    ++generation_;
    ++revision_;
    entries_.clear();
    dropped_.clear();
    limit_ = kKeptModels;
    std::erase_if(jobs_, [](const Job& j) { return !j.writes; });
    if (running_) cancel_ = true;
}

void ChangeStore::post(std::function<void()> run, bool writes) {
    jobs_.push_back({std::move(run), writes});
    if (!thread_.joinable()) thread_ = std::thread([this] { loop(); });
    cv_.notify_all();
}

void ChangeStore::loop() {
    std::unique_lock<std::mutex> lock(mutex_);
    for (;;) {
        cv_.wait(lock, [this] { return quit_ || !jobs_.empty(); });
        if (jobs_.empty()) return;
        Job job = std::move(jobs_.front());
        jobs_.pop_front();
        if (quit_ && !job.writes) continue;
        running_ = true;
        if (!quit_) cancel_ = false;
        lock.unlock();
        try {
            job.run();
        } catch (const std::exception&) {  // out of memory, or a name no path can hold: that model is not made
        }
        job = {};
        lock.lock();
        running_ = false;
        idle_.notify_all();
    }
}

void ChangeStore::publish(const std::string& checkpoint, std::uint64_t generation,
                          std::shared_ptr<const ChangeModel> model, std::shared_ptr<const ChangeMarks> marks) {
    std::lock_guard<std::mutex> lock(mutex_);
    if (generation != generation_) return;
    Entry& e = entries_[checkpoint];
    e.view = {std::move(model), std::move(marks), false};
    e.used = ++clock_;
    ++revision_;
    // Only models count: that a run has none takes no memory, and forgetting it would read its file again.
    for (;;) {
        std::size_t held = 0;
        auto oldest = entries_.end();
        for (auto it = entries_.begin(); it != entries_.end(); ++it) {
            if (!it->second.view.model) continue;
            ++held;
            if (oldest == entries_.end() || it->second.used < oldest->second.used) oldest = it;
        }
        if (held <= limit_) break;
        dropped_.insert(oldest->first);
        entries_.erase(oldest);
    }
}

void ChangeStore::build(const std::string& checkpoint, Source source) {
    if (!usable(checkpoint)) return;
    std::lock_guard<std::mutex> lock(mutex_);
    if (dir_.empty()) return;
    entries_[checkpoint] = {{nullptr, nullptr, true}, ++clock_};
    ++revision_;
    post(
        [this, checkpoint, source = std::move(source), dir = dir_, generation = generation_] {
            const ChangeSource from = source(cancel_);
            auto model = std::make_shared<const ChangeModel>(build_change_model(from, {}, &cancel_));
            if (cancel_) return publish(checkpoint, generation, nullptr, nullptr);
            std::error_code ec;
            stdfs::remove(marks_file(dir, checkpoint), ec);
            write_file(model_file(dir, checkpoint), change_model_json(*model));
            prune(dir);
            publish(checkpoint, generation, std::move(model), std::make_shared<const ChangeMarks>());
        },
        false);
}

ChangeView ChangeStore::get(const std::string& checkpoint) {
    if (!usable(checkpoint)) return {};
    std::lock_guard<std::mutex> lock(mutex_);
    if (dir_.empty()) return {};
    auto [it, fresh] = entries_.try_emplace(checkpoint);
    it->second.used = ++clock_;
    if (fresh) {
        it->second.view.pending = true;
        if (dropped_.erase(checkpoint) > 0 && limit_ < kKeptFiles) ++limit_;
        post(
            [this, checkpoint, dir = dir_, generation = generation_] {
                const Json j = read_file(model_file(dir, checkpoint));
                if (!j.is_object()) return publish(checkpoint, generation, nullptr, nullptr);
                auto model = std::make_shared<const ChangeModel>(change_model_from_json(j));
                auto marks = std::make_shared<const ChangeMarks>(
                    change_marks_from_json(read_file(marks_file(dir, checkpoint)), model->changes.size()));
                publish(checkpoint, generation, std::move(model), std::move(marks));
            },
            false);
    }
    return it->second.view;
}

void ChangeStore::set_marks(const std::string& checkpoint, ChangeMarks marks) {
    std::lock_guard<std::mutex> lock(mutex_);
    const auto it = entries_.find(checkpoint);
    if (it == entries_.end() || !it->second.view.model) return;
    auto kept = std::make_shared<const ChangeMarks>(std::move(marks));
    it->second.view.marks = kept;
    ++revision_;
    post([file = marks_file(dir_, checkpoint), kept] { write_file(file, change_marks_json(*kept)); }, true);
}

void ChangeStore::patch_marks(const std::string& checkpoint, std::vector<std::pair<std::size_t, ChangeMark>> marks) {
    if (!usable(checkpoint) || marks.empty()) return;
    std::lock_guard<std::mutex> lock(mutex_);
    if (dir_.empty()) return;
    const auto it = entries_.find(checkpoint);
    if (it != entries_.end() && it->second.view.model) {
        ChangeMarks now = *it->second.view.marks;
        for (const auto& [entry, mark] : marks) now.set(entry, mark);
        auto kept = std::make_shared<const ChangeMarks>(std::move(now));
        it->second.view.marks = kept;
        ++revision_;
        post([file = marks_file(dir_, checkpoint), kept] { write_file(file, change_marks_json(*kept)); }, true);
        return;
    }
    // Not held: the file is rewritten, and a load that was waiting before this one is corrected.
    post(
        [this, checkpoint, marks = std::move(marks), file = marks_file(dir_, checkpoint), generation = generation_] {
            std::size_t most = 0;
            for (const auto& m : marks) most = std::max(most, m.first + 1);
            const Json j = read_file(file);
            ChangeMarks now = change_marks_from_json(j, std::max<std::size_t>(most, 1u << 20));
            for (const auto& [entry, mark] : marks) now.set(entry, mark);
            write_file(file, change_marks_json(now));
            std::lock_guard<std::mutex> inner(mutex_);
            const auto held = entries_.find(checkpoint);
            if (generation == generation_ && held != entries_.end() && held->second.view.model) {
                held->second.view.marks = std::make_shared<const ChangeMarks>(std::move(now));
                ++revision_;
            }
        },
        true);
}

std::uint64_t ChangeStore::revision() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return revision_;
}

bool ChangeStore::busy() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return running_ || !jobs_.empty();
}

void ChangeStore::wait() {
    std::unique_lock<std::mutex> lock(mutex_);
    idle_.wait(lock, [this] { return !running_ && jobs_.empty(); });
}

void ChangeStore::prune(const stdfs::path& dir) {
    std::vector<std::pair<stdfs::file_time_type, stdfs::path>> models;
    std::error_code ec;
    for (stdfs::directory_iterator it(dir, ec), end; !ec && it != end; it.increment(ec)) {
        const std::u8string name = it->path().filename().u8string();
        if (!name.ends_with(u8".json") || name.ends_with(u8".marks.json")) continue;
        std::error_code age;
        const stdfs::file_time_type when = stdfs::last_write_time(it->path(), age);
        if (!age) models.emplace_back(when, it->path());
    }
    if (models.size() <= kKeptFiles) return;
    std::ranges::sort(models);
    for (std::size_t i = 0; i + kKeptFiles < models.size(); ++i) {
        stdfs::path marks = models[i].second;
        marks.replace_extension();
        marks += kMarksSuffix;
        stdfs::remove(models[i].second, ec);
        stdfs::remove(marks, ec);
    }
}

}  // namespace fa::editor
