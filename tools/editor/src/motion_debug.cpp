// The motion matching debug view in the editor (docs/animation/ANIMATION_3D_MOTION.md, "Debug view"): a "Motion matching" section
// at the top of the Animation panel for the selected entity that has a MotionMatcher, and two paths in the viewport while the game
// plays, the one the matcher asked for (green) and the one of the row it plays (orange). Both read what anim3d.motion_debug
// returns (motion_match_debug), once per frame; the matcher itself is not touched. The text and the paths come from
// motion_debug_model.h, which has no ImGui and is covered by motion_debug_tests.cpp.
#include <algorithm>

#include "editor_internal.h"
#include "fa/scene/motion_match.h"
#include "motion_debug_model.h"

namespace fa::editor {

namespace {

constexpr ImU32 kDesiredColor = IM_COL32(90, 220, 120, 255);
constexpr ImU32 kMatchedColor = IM_COL32(255, 160, 40, 255);

}  // namespace

bool Editor::refresh_motion_debug(Entity sel) {
    if (sel.is_null() || !world().alive(sel) || !world().has<MotionMatcher>(sel)) return false;
    const int frame = ImGui::GetFrameCount();
    if (frame == motionDebugFrame_ && motionDebugEntity_ == sel) return true;
    motionDebugFrame_ = frame;
    motionDebugEntity_ = sel;
    const Result<Json> r = motion_match_debug(world(), sel);
    motionDebug_ = r.ok() ? r.value() : Json::object({{"error", r.error().message}});
    return true;
}

void Editor::draw_motion_debug_section(bool collapsedInEdit) {
    const Entity sel = selected();
    if (!refresh_motion_debug(sel)) return;
    // DefaultOpen only counts the first time ImGui sees the header, so a section born closed in Edit would stay closed when the game
    // plays: Play opens it and Stop closes it again, once per change (a click in between is the user's).
    const bool playing = play_ != PlayState::Edit;
    const ImGuiTreeNodeFlags flags = collapsedInEdit && !playing ? 0 : ImGuiTreeNodeFlags_DefaultOpen;
    if (collapsedInEdit && playing != motionDebugWasPlaying_) ImGui::SetNextItemOpen(playing, ImGuiCond_Always);
    motionDebugWasPlaying_ = playing;
    const bool open = ImGui::CollapsingHeader("Motion matching##md", flags);
    motionDebugOpen_ = open;
    at_track("md:header");
    if (!open) return;
    const std::vector<std::string> lines = motion_debug_lines(motionDebug_);
    for (std::size_t i = 0; i < lines.size(); ++i) {
        if (i == 0)
            ImGui::TextUnformatted(lines[i].c_str());
        else
            ImGui::TextWrapped("%s", lines[i].c_str());
        if (i == 0) at_track("md:title");
    }
    if (play_ == PlayState::Edit)
        ImGui::TextDisabled("The matcher runs while the game plays: press Play to see its choices.");
    ImGui::Checkbox("Show the paths in the viewport##md", &showMotionDebug_);
    at_track("md:show");
    if (ImGui::IsItemHovered())
        ImGui::SetTooltip(
            "Green: the path the matcher asked for (0.2, 0.4 and 0.6 s ahead). Orange: the path of the row it plays.");
    const std::vector<std::string> jumps = motion_debug_jump_lines(motionDebug_);
    if (!jumps.empty() && ImGui::TreeNode("Last jumps##md")) {
        for (const std::string& j : jumps) ImGui::TextUnformatted(j.c_str());
        ImGui::TreePop();
    }
    ImGui::Separator();
}

void Editor::draw_motion_debug_overlay(ImDrawList* dl, Vec3 eye, Vec3 forward,
                                       const std::function<ImVec2(Vec3)>& project_world) {
    if (!showMotionDebug_ || play_ == PlayState::Edit) return;
    if (!refresh_motion_debug(selected())) return;
    auto draw = [&](const MotionDebugPath& path, ImU32 col) {
        if (path.points.size() < 2) return;
        ImVec2 prev{};
        bool havePrev = false;
        for (std::size_t i = 0; i < path.points.size(); ++i) {
            const Vec3 p = path.points[i];
            const Vec3 d = p - eye;
            const bool front = d.x * forward.x + d.y * forward.y + d.z * forward.z > 0.0f;
            if (!front) {
                havePrev = false;
                continue;
            }
            const ImVec2 s = project_world(p);
            if (havePrev) dl->AddLine(prev, s, col, 2.5f);
            dl->AddCircleFilled(s, i == 0 ? 3.0f : 5.0f, col);
            if (i >
                0) {  // the facing at this sample: a short tick along the heading (0 deg is +z, as the entity's yaw)
                const float rad = path.facing[i] * 0.01745329252f;
                const Vec3 tip = p + Vec3{std::sin(rad), 0.0f, std::cos(rad)} * 0.25f;
                const Vec3 td = tip - eye;
                if (td.x * forward.x + td.y * forward.y + td.z * forward.z > 0.0f)
                    dl->AddLine(s, project_world(tip), col, 1.5f);
            }
            prev = s;
            havePrev = true;
        }
    };
    draw(motion_debug_path(motionDebug_, "matched"), kMatchedColor);
    draw(motion_debug_path(motionDebug_, "desired"), kDesiredColor);
}

}  // namespace fa::editor
