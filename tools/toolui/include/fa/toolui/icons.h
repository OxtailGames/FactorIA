// The icons of the developer tools' own interface: outlines on a 16 px grid with a 1.5 px line, written as data in
// src/icons.cpp, rasterized at the size they are shown and kept in one atlas picture (docs/design/TOOLUI_DRAWING.md).
// The atlas also holds the white pixel every untextured shape samples, so shapes and icons draw in the same commands.
#pragma once

#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/toolui/draw_list.h"

namespace fa::toolui {

enum class Icon : std::uint8_t {
    Play,
    Pause,
    Stop,
    Step,
    Save,
    Folder,
    FolderOpen,
    File,
    FileNew,
    Undo,
    Redo,
    Search,
    Add,
    Remove,
    Close,
    Delete,
    Copy,
    Duplicate,
    Paste,
    Cut,
    Settings,
    Refresh,
    Check,
    Warning,
    Error,
    Info,
    Help,
    Eye,
    EyeOff,
    Lock,
    Unlock,
    ChevronRight,
    ChevronDown,
    ChevronUp,
    ChevronLeft,
    Image,
    Sound,
    Model,
    Script,
    Scene,
    Camera,
    Light,
    Entity,
    Move,
    Rotate,
    Scale,
    Select,
    Grid,
    Screenshot,
    Export,
    Import,
    Link,
    Pin,
    More,
    Menu,
    Filter,
    Console,
    Assistant,
    Count
};
inline constexpr std::size_t kIconCount = std::size_t(Icon::Count);
inline constexpr int kMaxIconPixels = 128;

// The name of an icon ("folder-open"), and back. did_you_mean over icon_names() for a wrong one.
std::string_view icon_name(Icon icon);
std::optional<Icon> icon_from_name(std::string_view name);
std::vector<std::string> icon_names();

// The coverage (0 to 255, rows top to bottom) of an icon drawn `pixels` x `pixels`, with a line `lineWidth` wide on the
// 16 px grid. `pixels` is clamped to 1..kMaxIconPixels.
std::vector<std::uint8_t> rasterize_icon(Icon icon, int pixels, float lineWidth = 1.5f);

struct IconSlot {
    Vec2 uv0, uv1;
    int pixels = 0;  // 0: there was no room for it
    bool valid() const { return pixels > 0; }
};

// The picture the icons are cached in. Each frame: begin_frame(), slot() or draw() while the DrawList is filled, flush()
// before the painter uploads the frame.
class IconAtlas {
public:
    static constexpr int kPageSize = 512;

    // With `keepPixels` a copy of the picture stays in memory for pixels() (tests without a GPU).
    explicit IconAtlas(float lineWidth = 1.5f, bool keepPixels = false);

    // Makes the texture once. Needs the painter's graphics context.
    bool create(render::UiPainter& painter, std::string* error = nullptr);
    // Writes the icons rasterized since the last flush, and lets their pixels go.
    bool flush(render::UiPainter& painter, std::string* error = nullptr);
    void release(render::UiPainter& painter);
    // The graphics context is gone and the texture with it: create() again. The icons are forgotten with it, and
    // rasterized again when they are next asked for.
    void device_lost();
    // The view the atlas is drawn with, for a user that owns the texture itself (tests).
    void attach(std::uint32_t viewId) { view_ = viewId; }
    std::uint32_t view() const { return view_; }
    WhiteTexel white() const;

    // Empties the page when an icon found no room since the last call (never in the middle of a frame).
    void begin_frame();
    // An icon found no room this frame and was not drawn: the next begin_frame() makes room, so a tool that draws only when
    // something changes has to ask for another frame.
    bool full() const { return full_; }
    // The icon at `side` x `side` pixels, rasterized the first time it is asked for.
    IconSlot slot(Icon icon, int side);
    // The icon centred in `box` (framebuffer pixels), `size` pixels wide, on whole pixels.
    void draw(DrawList& list, Icon icon, const Rect& box, int size, const Color& color);

    // kPageSize x kPageSize RGBA8 with keepPixels; null without it.
    const std::uint8_t* pixels() const { return page_.empty() ? nullptr : page_.data(); }
    std::size_t cached() const { return slots_.size(); }

private:
    // Pixels flush() still has to write.
    struct Cell {
        int x = 0, y = 0, width = 0, height = 0;
        std::vector<std::uint8_t> rgba;
    };

    void clear();
    void queue(Cell cell);

    float lineWidth_;
    std::vector<std::uint8_t> page_;  // only with keepPixels
    std::vector<Cell> pending_;
    std::vector<std::pair<std::uint32_t, IconSlot>> slots_;  // by icon and size, sorted
    int shelfX_ = 0, shelfY_ = 0, shelfHeight_ = 0;
    bool full_ = false;
    std::uint32_t view_ = 0;
    render::UiTexture texture_;
};

}  // namespace fa::toolui
