// The memory overlay (fa/core/fs_overlay.h). fs.cpp reaches it through detail::g_overlay, which only this file sets: a program
// that never calls the functions below does not link this object.
#include "fa/core/fs_overlay.h"

#include <algorithm>
#include <chrono>
#include <map>
#include <mutex>
#include <set>
#include <utility>

#include "fa/core/fs.h"
#include "fs_internal.h"

namespace fa::fs {
namespace {

class MemoryOverlay final : public detail::Overlay {
public:
    struct Entry {
        std::shared_ptr<const std::vector<std::uint8_t>> bytes;  // null: deleted
        std::int64_t modified = 0;
    };

    Hit find(const std::string& path) const override {
        std::lock_guard<std::mutex> lock(mutex);
        Hit hit;
        auto it = files.find(path);
        if (it != files.end()) {
            hit.kind = it->second.bytes ? Kind::File : Kind::Deleted;
            hit.bytes = it->second.bytes;
            hit.modified = it->second.modified;
            return hit;
        }
        const std::string prefix = path.empty() ? std::string() : path + "/";
        for (auto below = files.lower_bound(prefix);
             below != files.end() && below->first.compare(0, prefix.size(), prefix) == 0; ++below) {
            if (!below->second.bytes) continue;
            hit.kind = Kind::Folder;
            hit.modified = std::max(hit.modified, below->second.modified);
        }
        return hit;
    }

    void merge_list(const std::string& dir, bool recursive, const std::string& wantExt,
                    std::vector<std::string>& out) const override {
        std::lock_guard<std::mutex> lock(mutex);
        const std::string prefix = dir.empty() || dir.back() == '/' ? dir : dir + "/";
        std::set<std::string> merged(out.begin(), out.end());
        for (auto it = files.lower_bound(prefix); it != files.end() && it->first.compare(0, prefix.size(), prefix) == 0;
             ++it) {
            const std::string& path = it->first;
            if (!recursive && path.find('/', prefix.size()) != std::string::npos) continue;
            if (!wantExt.empty() && extension(path) != wantExt) continue;
            if (it->second.bytes)
                merged.insert(path);
            else
                merged.erase(path);
        }
        out.assign(merged.begin(), merged.end());
    }

    void wrote(const std::string& path, const void* data, std::size_t size) override {
        const auto* begin = static_cast<const std::uint8_t*>(data);
        std::lock_guard<std::mutex> lock(mutex);
        if (files.count(path)) set_locked(path, std::make_shared<const std::vector<std::uint8_t>>(begin, begin + size));
    }

    bool removed(const std::string& path) override {
        std::lock_guard<std::mutex> lock(mutex);
        const auto it = files.find(path);
        if (it == files.end() || !it->second.bytes) return false;
        set_locked(path, nullptr);
        return true;
    }

    void removed_below(const std::string& dir) override {
        const std::string prefix = dir + "/";
        std::lock_guard<std::mutex> lock(mutex);
        for (auto it = files.lower_bound(prefix); it != files.end() && it->first.compare(0, prefix.size(), prefix) == 0;
             ++it)
            if (it->second.bytes) set_locked(it->first, nullptr);  // the key exists: the map does not move
    }

    void set(const std::string& path, std::shared_ptr<const std::vector<std::uint8_t>> bytes) {
        std::lock_guard<std::mutex> lock(mutex);
        set_locked(path, std::move(bytes));
    }

    void set_locked(const std::string& path, std::shared_ptr<const std::vector<std::uint8_t>> bytes) {
        using namespace std::chrono;
        const std::int64_t now = duration_cast<nanoseconds>(system_clock::now().time_since_epoch()).count();
        last = std::max(now, last + 1);  // never the same twice, so a change is always seen
        Entry& e = files[path];
        if (e.bytes) total -= e.bytes->size();
        if (bytes) total += bytes->size();
        e.bytes = std::move(bytes);
        e.modified = last;
    }

    mutable std::mutex mutex;
    std::map<std::string, Entry> files;
    std::uint64_t total = 0;
    std::int64_t last = 0;
};

// Never destroyed: a loader thread may still be reading while the process exits.
MemoryOverlay& overlay_store() {
    static MemoryOverlay* store = new MemoryOverlay();
    return *store;
}

Result<std::string> overlay_path(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return n.error();
    if (n.value().empty() || is_absolute(n.value()))
        return make_error("The memory overlay takes project-relative file paths, not '" + std::string(path) + "'",
                          "Use a path inside the project, like \"scripts/player.js\".");
    return n.value();
}

Result<void> overlay_set(std::string_view path, std::shared_ptr<const std::vector<std::uint8_t>> bytes) {
    auto n = overlay_path(path);
    if (!n) return n.error();
    MemoryOverlay& store = overlay_store();
    store.set(n.value(), std::move(bytes));
    detail::g_overlay.store(&store, std::memory_order_release);
    return {};
}

}  // namespace

Result<void> overlay_put(std::string_view path, std::vector<std::uint8_t> bytes) {
    return overlay_set(path, std::make_shared<const std::vector<std::uint8_t>>(std::move(bytes)));
}

Result<void> overlay_remove(std::string_view path) { return overlay_set(path, nullptr); }

void overlay_clear() {
    MemoryOverlay& store = overlay_store();
    detail::g_overlay.store(nullptr, std::memory_order_release);
    std::lock_guard<std::mutex> lock(store.mutex);
    store.files.clear();
    store.total = 0;
}

bool overlay_active() { return detail::g_overlay.load(std::memory_order_acquire) != nullptr; }

std::vector<OverlayFile> overlay_files() {
    MemoryOverlay& store = overlay_store();
    std::lock_guard<std::mutex> lock(store.mutex);
    std::vector<OverlayFile> out;
    out.reserve(store.files.size());
    for (const auto& [path, e] : store.files) out.push_back({path, e.bytes ? e.bytes->size() : 0, !e.bytes});
    return out;
}

std::uint64_t overlay_bytes() {
    MemoryOverlay& store = overlay_store();
    std::lock_guard<std::mutex> lock(store.mutex);
    return store.total;
}

}  // namespace fa::fs
