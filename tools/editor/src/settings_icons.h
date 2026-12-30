// The pictures of the icons the platform pages of Settings show, and what is wrong with each: the file is read,
// checked, decoded and made small on a job, so that a big or slow picture never holds the window.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <string>

#include "background_job.h"
#include "fa/core/image.h"
#include "fa/toolui/tree.h"
#include "platform_settings.h"

namespace fa::editor {

class IconViews {
public:
    struct View {
        IconCheck check;
        std::uint32_t view = 0;  // the texture's, 0 none
        Vec2 size{};
        bool known = false;  // false while the file is being read for the first time
    };
    using Make = std::function<bool(const Image&, std::uint32_t& image, std::uint32_t& view)>;
    using Drop = std::function<void(std::uint32_t image, std::uint32_t view)>;

    IconViews() = default;
    IconViews(const IconViews&) = delete;
    IconViews& operator=(const IconViews&) = delete;
    ~IconViews() { clear(); }

    void set_textures(Make make, Drop drop) {
        make_ = std::move(make);
        drop_ = std::move(drop);
    }
    void set_limits(const ImportLimits& limits) { limits_ = limits; }
    // The picture of `rel` (project-relative, as factoria.json names it) for an icon recommended at `recommended`
    // pixels. The file is looked at again when `revision` is another one than at the last call.
    const View& get(const std::string& projectDir, const std::string& rel, int recommended, std::uint64_t revision);
    // Takes what the jobs brought; true when what a view says changed.
    bool poll();
    bool loading() const;
    void clear();

private:
    struct Loaded {
        bool same = false;  // the file is as it was
        std::int64_t mtime = -1;
        IconCheck check;
        Image shrunk;
    };
    struct Entry {
        View view;
        std::uint32_t image = 0;
        std::int64_t mtime = -2;
        std::uint64_t revision = 0;
        bool asked = false;
        BackgroundJob<Loaded> job;
    };
    void drop(Entry& entry);

    std::map<std::string, Entry> entries_;
    ImportLimits limits_;
    Make make_;
    Drop drop_;
    View none_;
};

}  // namespace fa::editor
