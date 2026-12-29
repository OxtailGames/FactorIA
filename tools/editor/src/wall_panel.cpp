// The "My games" tab of the start window: one tile per project with its cover picture, name and the time it was last opened; a
// click on the picture opens the project, the Play button opens it and starts Play. The model is project_wall.h (pure, tested
// in tools/editor/tests/project_wall_tests.cpp); this file declares it and keeps the tiles' textures.
#include <algorithm>
#include <cmath>
#include <ctime>
#include <filesystem>

#include "app_dialogs.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/toolui/canvas.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/layout.h"
#include "recent_projects.h"
#include "ui_backend.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr std::size_t kWallMax = 36;  // tiles at most: the recent list (24) and the folders found by the scan
constexpr int kLoadsPerFrame = 1;     // pictures decoded and uploaded in one frame: the window opens without a hitch
constexpr int kPlayAfterOpenFrames = 3600;  // a project that never becomes ready (about a minute) is given up on
constexpr float kTileW = 180.0f, kPictureH = 101.0f;  // a tile's picture, 16:9

}  // namespace

// The pictures go to the retired ones: what the last build drew may still name them.
void Editor::wall_release_textures() {
    for (auto& [dir, t] : wallTiles_) {
        (void)dir;
        if (t.tex.view || t.tex.image) retiredTextures_.push_back({uiFrame_, t.tex.image, t.tex.view});
    }
    wallTiles_.clear();
    wallStale_ = true;
}

void Editor::wall_forget_tile(const std::string& dir) {
    auto it = wallTiles_.find(dir);
    if (it == wallTiles_.end()) return;
    if (it->second.tex.view || it->second.tex.image)
        retiredTextures_.push_back({uiFrame_, it->second.tex.image, it->second.tex.view});
    wallTiles_.erase(it);
    if (shell_) shell_->ui().invalidate();
}

void Editor::rebuild_wall() {
    wallStale_ = false;
    wall_ = build_wall(recentProjects_, detectedProjects_, recentTimes_, kWallMax);
    // A project that left the wall (deleted, or pushed out) gives its picture back.
    for (auto it = wallTiles_.begin(); it != wallTiles_.end();) {
        const std::string& dir = it->first;
        if (std::any_of(wall_.begin(), wall_.end(), [&](const WallEntry& e) { return e.dir == dir; })) {
            ++it;
            continue;
        }
        if (it->second.tex.view || it->second.tex.image)
            retiredTextures_.push_back({uiFrame_, it->second.tex.image, it->second.tex.view});
        it = wallTiles_.erase(it);
    }
}

void Editor::write_project_cover(bool always) {
    if (!engine_ || projectDir_.empty() || (autotest_ && !atCoverOn_)) return;
    if (!always && time_ - coverWrittenAt_ < 60.0) return;
    Image frame;
    std::string err;
    if (!engine_->capture_frame(
            frame, &err)) {  // the picture at the held render scale; no renderer (headless): no cover this time
        FA_DEBUG("editor", "cover picture not taken: {}", err);
        return;
    }
    switch (write_cover(projectDir_, frame, &err)) {
        case CoverWrite::Written:
            coverWrittenAt_ = time_;
            wall_forget_tile(normalize_project_path(projectDir_));  // the tile reads the new picture
            break;
        case CoverWrite::Blank: break;  // nothing drawn yet: the old cover (or a fallback) stays
        case CoverWrite::Failed: FA_WARN("editor", "cover picture not written: {}", err); break;
    }
}

void Editor::poll_play_after_open() {
    if (!pendingOpen_.empty() || pendingWelcome_) return;  // the open itself still waits for the next frame start
    if (!engine_ || ++playAfterOpenFrames_ > kPlayAfterOpenFrames || trustShown_ || play_ != PlayState::Edit ||
        normalize_project_path(projectDir_) != normalize_project_path(playAfterOpen_)) {
        playAfterOpen_
            .clear();  // another project opened meanwhile, it failed to open, or it asks for trust first: no Play
        return;
    }
    if (trustChecking_) return;  // the check of what the project would run ends first
    playAfterOpen_.clear();
    showProjectDialog_ = false;
    play();
}

void Editor::declare_wall_tab() {
    if (wallStale_) rebuild_wall();
    toolui::Ui& ui = shell_->ui();
    if (wall_.empty()) {
        name_node("wall:empty", dialog_line(ui, "wall-empty", "editor.app.wall.empty"_k));
        return;
    }
    // The picture of a tile: the first of cover, icon and session picture that decodes (a damaged one gives way to the next
    // kind), else none, and the generated tile is drawn.
    auto load_tile = [](const std::string& dir, WallTile& t) {
        t.resolved = true;
        CoverKind from = CoverKind::Cover;
        for (;;) {
            t.pick = find_cover(dir, from);
            if (t.pick.kind == CoverKind::Generated) return;
            const Image img = load_cover_picture(t.pick.path);
            if (!img.empty() && ui::make_texture(img.width, img.height, img.rgba.data(), t.tex.image, t.tex.view)) {
                t.tex.w = img.width;
                t.tex.h = img.height;
                return;
            }
            from = static_cast<CoverKind>(static_cast<int>(t.pick.kind) + 1);
        }
    };

    toolui::ScrollAreaProps area;
    area.name = "editor.app.wall.list"_k;
    area.layout.height = 330.0f;
    const std::string areaId = ui.child_id("wall-list");
    const Rect seen = ui.last_rect(areaId);
    toolui::scroll_area_begin(ui, "wall-list", area);
    toolui::NodeDesc grid;
    grid.layout.direction = toolui::Direction::Row;
    grid.layout.wrap = true;
    grid.layout.gap = toolui::Space::X8;
    grid.layout.shrink = 0.0f;
    ui.open("tiles", grid);
    const std::int64_t now = std::int64_t(std::time(nullptr));
    const std::string openDir = engine_ && !projectDir_.empty() ? normalize_project_path(projectDir_) : std::string();
    const float scale = std::max(ui.scale(), 0.01f);
    int loadsLeft = kLoadsPerFrame;
    bool waiting = false;  // a picture in sight is still to be looked for
    if (const float at = ui.scroll_offset(areaId).y; at != wallScroll_) {
        wallScroll_ = at;  // the places below are those of before it moved
        waiting = true;
    }
    std::string chosen;
    bool start = false;
    for (std::size_t i = 0; i < wall_.size(); ++i) {
        const WallEntry& e = wall_[i];
        const std::string folder = fs::path_to_utf8(fs::path_from_utf8(e.dir).filename());
        const bool isOpen = e.dir == openDir;
        toolui::NodeDesc tile;
        tile.layout.direction = toolui::Direction::Column;
        tile.layout.gap = toolui::Space::X2;
        tile.layout.width = kTileW;
        tile.layout.shrink = 0.0f;
        ui.open(std::to_string(i) + ":" + folder, tile);  // a path has slashes, which an id cannot

        const std::string pictureId = ui.child_id("open");
        const toolui::Response pressed = ui.response(pictureId);
        const Rect last = ui.last_rect(pictureId);
        WallTile& held = wallTiles_[e.dir];
        const bool inSight = last.w > 0.0f && last.y < seen.y + seen.h && last.y + last.h > seen.y;
        if (!held.resolved && inSight) {
            if (loadsLeft > 0) {
                --loadsLeft;
                load_tile(e.dir, held);
            } else {
                waiting = true;
            }
        }
        if (last.w <= 0.0f && !held.resolved) waiting = true;  // its place is known after this build

        const float w = last.w > 0.0f ? last.w : std::round(kTileW * scale);
        const float h = last.h > 0.0f ? last.h : std::round(kPictureH * scale);
        auto picture = std::make_shared<toolui::Canvas>();
        picture->width = w;
        picture->height = h;
        GeneratedTile generated;
        if (held.tex.view) {
            toolui::CanvasImage image;
            image.rect = Rect{0.0f, 0.0f, w, h};
            image.view = held.tex.view;
            picture->images.push_back(image);
        } else {
            generated = generated_tile(e.name);
            picture->under.push_back(
                {Rect{0.0f, 0.0f, w, h}, Color::rgba8(generated.r, generated.g, generated.b), 3.0f * scale});
        }
        if (pressed.hovered)
            for (const Rect& edge : {Rect{0.0f, 0.0f, w, scale}, Rect{0.0f, h - scale, w, scale},
                                     Rect{0.0f, 0.0f, scale, h}, Rect{w - scale, 0.0f, scale, h}})
                picture->over.push_back({edge, ui.theme().color(toolui::ColorRole::Text), 0.0f});

        toolui::NodeDesc open;
        open.role = toolui::Role::Button;
        open.name = toolui::literal_text(e.name);
        open.input.click = open.input.focus = open.input.hover = true;
        open.decor.ring = true;
        open.tooltip = toolui::Text(isOpen ? "editor.app.wall.openNowTip"_k : "editor.app.wall.openTip"_k,
                                    Json::object({{"dir", e.dir}}));
        open.layout.direction = toolui::Direction::Column;
        open.layout.width = kTileW;
        open.layout.height = kPictureH;
        open.layout.align = toolui::Align::Center;
        open.layout.justify = toolui::Justify::Center;
        open.canvas = std::move(picture);
        const toolui::NodeIndex node = ui.open("open", open);
        if (!held.tex.view) {
            toolui::TextLook look;
            look.font = toolui::FontStep::Display;
            look.bold = true;
            ui.text("initials", toolui::literal_text(generated.initials), look);
        }
        ui.close();
        name_node("wall:tile:" + folder, node);

        toolui::LabelProps name;
        name.text = toolui::literal_text(e.name);
        toolui::label(ui, "name", name);
        open_row(ui, "foot");
        toolui::LabelProps age;
        age.text =
            isOpen ? toolui::Text("editor.app.wall.openNow"_k) : toolui::literal_text(wall_age_text(now, e.lastOpened));
        age.dim = true;
        age.layout.grow = 1.0f;
        toolui::label(ui, "age", age);
        toolui::ButtonProps play;
        play.name = "editor.app.wall.play"_k;
        play.tooltip = "editor.app.wall.playTip"_k;
        const toolui::ToggleResult played = toolui::button(ui, "play", play);
        name_node("wall:play:" + folder, played.node);
        ui.close();  // foot
        ui.close();  // the tile
        if (pressed.clicks > 0 || played.clicked) {
            chosen = e.dir;
            start = played.clicked;
        }
    }
    ui.close();  // tiles
    toolui::scroll_area_end(ui);
    dialog_line(ui, "wall-footer", "editor.app.wall.footer"_k, toolui::ColorRole::TextDim);
    if (waiting) {  // one picture a frame: the next one takes the next
        ui.invalidate();
        wake_in(0.0, "panels");
    }
    if (chosen.empty()) return;
    dlgOpenPath_ = chosen;
    dlgError_.clear();
    if (chosen == openDir) {  // already open: no reload (it would drop unsaved work), just close the window and play
        showProjectDialog_ = false;
        dlgScanned_ = false;
        if (start) this->play();
    } else {
        if (start) {
            playAfterOpen_ = chosen;
            playAfterOpenFrames_ = 0;
        } else {
            playAfterOpen_.clear();
        }
        open_project(chosen);
    }
    ui.invalidate();
}

}  // namespace fa::editor
