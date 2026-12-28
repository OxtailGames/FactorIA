#include "settings_icons.h"

#include <algorithm>
#include <filesystem>
#include <iterator>
#include <vector>

#include "fa/core/fs.h"
#include "fa/tooling/export_settings.h"

namespace fa::editor {

namespace {

constexpr int kPictureSide = 192;  // of what is kept to be drawn
constexpr std::size_t kMostEntries = 32;

}  // namespace

void IconViews::drop(Entry& entry) {
    if ((entry.image || entry.view.view) && drop_) drop_(entry.image, entry.view.view);
    entry.image = 0;
    entry.view.view = 0;
    entry.view.size = Vec2{};
}

const IconViews::View& IconViews::get(const std::string& projectDir, const std::string& rel, int recommended,
                                      std::uint64_t revision) {
    const std::string path = clean_project_path(rel);
    if (path.empty()) {
        none_.known = true;
        return none_;
    }
    const std::string key = path + "|" + std::to_string(recommended);
    // A path being typed asks for one file per keystroke: the cache starts over past a count the pages never reach.
    if (entries_.size() >= kMostEntries && !entries_.contains(key)) clear();
    Entry& entry = entries_[key];
    if ((!entry.asked || entry.revision != revision) && !entry.job.running() && !entry.job.ready()) {
        entry.asked = true;
        entry.revision = revision;
        entry.job.start("settings", [projectDir, path, recommended, known = entry.mtime,
                                     limits = limits_](const std::atomic<bool>& cancel) {
            Loaded out;
            const std::filesystem::path file = fs::path_from_utf8(projectDir) / fs::path_from_utf8(path);
            out.mtime = fs::host_modified_time(file);
            if (out.mtime == known) {
                out.same = true;
                return out;
            }
            out.check = check_icon(projectDir, path, recommended);
            if (!out.check.loaded || cancel.load()) return out;
            fs::ReadStream in(file, std::ios::binary);
            const std::vector<std::uint8_t> bytes((std::istreambuf_iterator<char>(in)),
                                                  std::istreambuf_iterator<char>());
            Result<Image> image = decode_image(bytes.data(), bytes.size(), limits, path);
            if (!image.ok() || image->empty()) return out;
            const int longSide = std::max(image->width, image->height);
            out.shrunk = longSide > kPictureSide
                             ? resize_image(*image, std::max(1, image->width * kPictureSide / longSide),
                                            std::max(1, image->height * kPictureSide / longSide))
                             : std::move(*image);
            return out;
        });
    }
    return entry.view;
}

bool IconViews::poll() {
    bool changed = false;
    for (auto& [key, entry] : entries_) {
        if (!entry.job.ready()) continue;
        Loaded loaded = entry.job.take();
        if (loaded.same) continue;
        changed = true;
        drop(entry);
        entry.mtime = loaded.mtime;
        entry.view.check = std::move(loaded.check);
        entry.view.known = true;
        std::uint32_t view = 0;
        if (!loaded.shrunk.empty() && make_ && make_(loaded.shrunk, entry.image, view)) {
            entry.view.view = view;
            entry.view.size = Vec2{static_cast<float>(loaded.shrunk.width), static_cast<float>(loaded.shrunk.height)};
        }
    }
    return changed;
}

bool IconViews::loading() const {
    return std::any_of(entries_.begin(), entries_.end(), [](const auto& e) { return e.second.job.running(); });
}

void IconViews::clear() {
    for (auto& [key, entry] : entries_) {
        entry.job.cancel();
        drop(entry);
    }
    entries_.clear();
}

}  // namespace fa::editor
