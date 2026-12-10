// The "My games" tab of the start window: one tile per project with its cover picture, name and the time it was last opened; a
// click on the picture opens the project, the Play button opens it and starts Play. The model is project_wall.h (pure, tested
// in tools/editor/tests/project_wall_tests.cpp); this file draws it and keeps the tiles' textures.
#include <algorithm>
#include <cfloat>
#include <ctime>
#include <filesystem>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "imgui_internal.h"
#include "recent_projects.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

constexpr std::size_t kWallMax = 36;  // tiles at most: the recent list (24) and the folders found by the scan
constexpr int kLoadsPerFrame = 1;     // pictures decoded and uploaded in one frame: the window opens without a hitch
constexpr int kPlayAfterOpenFrames = 3600;  // a project that never becomes ready (about a minute) is given up on

}  // namespace

void Editor::wall_release_textures() {
    for (auto& [dir, t] : wallTiles_) {
        (void)dir;
        if (t.tex.view || t.tex.image) ui::destroy_texture(t.tex.image, t.tex.view);
    }
    wallTiles_.clear();
    wallStale_ = true;
}

void Editor::wall_forget_tile(const std::string& dir) {
    auto it = wallTiles_.find(dir);
    if (it == wallTiles_.end()) return;
    if (it->second.tex.view || it->second.tex.image) ui::destroy_texture(it->second.tex.image, it->second.tex.view);
    wallTiles_.erase(it);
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
        if (it->second.tex.view || it->second.tex.image) ui::destroy_texture(it->second.tex.image, it->second.tex.view);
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

void Editor::draw_wall_tab() {
    if (wallStale_) rebuild_wall();
    if (wall_.empty()) {
        ImGui::TextWrapped(
            "The games you open or create appear here, each with a picture of where you left it. Open a project "
            "folder or create one in the Projects tab, or start from an example in the Examples tab.");
        at_track("wall:empty");
        return;
    }
    constexpr float kTileW = 180.0f, kPicH = kTileW * 9.0f / 16.0f, kGap = 8.0f;
    const float lineH = ImGui::GetTextLineHeight();
    const float playW = ImGui::CalcTextSize("Play").x + ImGui::GetStyle().FramePadding.x * 2.0f;
    const std::int64_t now = std::int64_t(std::time(nullptr));
    int loadsLeft = kLoadsPerFrame;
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

    ImGui::BeginChild("##wall", ImVec2(0, 330), ImGuiChildFlags_Borders);
    const float avail = ImGui::GetContentRegionAvail().x;
    const int cols = std::max(1, int((avail + kGap) / (kTileW + kGap)));
    const std::string openDir = engine_ && !projectDir_.empty() ? normalize_project_path(projectDir_) : std::string();
    for (std::size_t i = 0; i < wall_.size(); ++i) {
        const WallEntry& e = wall_[i];
        if (i % std::size_t(cols) != 0) ImGui::SameLine(0.0f, kGap);
        ImGui::PushID(int(i));
        ImGui::BeginGroup();
        const ImVec2 p0 = ImGui::GetCursorScreenPos();
        const ImVec2 p1(p0.x + kTileW, p0.y + kPicH);
        const std::string folder = fs::path_to_utf8(fs::path_from_utf8(e.dir).filename());
        const bool isOpen = e.dir == openDir;

        const bool clicked = ImGui::InvisibleButton("##open", ImVec2(kTileW, kPicH));
        at_track("wall:tile:" + folder);
        const bool hovered = ImGui::IsItemHovered();
        ImGui::SetItemTooltip("%s\n%s", e.dir.c_str(), isOpen ? "Open now." : "Click to open this game.");

        WallTile& tile = wallTiles_[e.dir];
        if (!tile.resolved && loadsLeft > 0 && ImGui::IsRectVisible(p0, p1)) {
            --loadsLeft;
            load_tile(e.dir, tile);
        }
        ImDrawList* dl = ImGui::GetWindowDrawList();
        if (tile.tex.view) {
            dl->AddImage(ImTextureRef(ImTextureID(ui::texture_from_view(tile.tex.view, true))), p0, p1);
        } else {
            const GeneratedTile g = generated_tile(e.name);
            dl->AddRectFilled(p0, p1, IM_COL32(g.r, g.g, g.b, 255), 3.0f);
            const float size = ImGui::GetFontSize() * 2.6f;
            const ImVec2 ts = ImGui::GetFont()->CalcTextSizeA(size, FLT_MAX, 0.0f, g.initials.c_str());
            dl->AddText(ImGui::GetFont(), size, ImVec2(p0.x + (kTileW - ts.x) * 0.5f, p0.y + (kPicH - ts.y) * 0.5f),
                        IM_COL32(255, 255, 255, 230), g.initials.c_str());
        }
        dl->AddRect(p0, p1, hovered ? IM_COL32(120, 170, 255, 255) : IM_COL32(90, 90, 100, 255), 3.0f, 0,
                    hovered ? 2.0f : 1.0f);

        const float y = p0.y + kPicH + 3.0f;
        ImGui::SetCursorScreenPos(ImVec2(p0.x, y));
        ImGui::PushClipRect(ImVec2(p0.x, y), ImVec2(p0.x + kTileW, y + lineH), true);
        ImGui::TextUnformatted(e.name.c_str());
        ImGui::PopClipRect();
        ImGui::SetCursorScreenPos(ImVec2(p0.x, y + lineH + 1.0f));
        const std::string age = isOpen ? std::string("open now") : wall_age_text(now, e.lastOpened);
        ImGui::TextDisabled("%s", age.c_str());
        ImGui::SetCursorScreenPos(ImVec2(p0.x + kTileW - playW, y + lineH + 1.0f));
        const bool play = ImGui::SmallButton("Play");
        at_track("wall:play:" + folder);
        ImGui::SetItemTooltip("Open this game and start it.");
        ImGui::SetCursorScreenPos(ImVec2(p0.x, y + 2.0f * lineH + 4.0f));
        ImGui::Dummy(ImVec2(kTileW, 4.0f));  // the group ends below the text lines
        ImGui::EndGroup();
        ImGui::PopID();

        if (clicked || play) {
            dlgOpenPath_ = e.dir;
            dlgError_.clear();
            if (isOpen) {  // already open: no reload (it would drop unsaved work), just close the window and play
                showProjectDialog_ = false;
                dlgScanned_ = false;
                if (play) this->play();
            } else {
                if (play) {
                    playAfterOpen_ = e.dir;
                    playAfterOpenFrames_ = 0;
                } else {
                    playAfterOpen_.clear();
                }
                open_project(e.dir);
            }
        }
    }
    ImGui::EndChild();
    ImGui::TextDisabled("Click a game to open it. Play opens it and starts it.");
}

}  // namespace fa::editor
