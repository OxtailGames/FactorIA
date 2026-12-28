// The editor's side of "Compare" (ai_compare.h): the picture taken when a run starts, the camera the comparison puts
// and gives back, and the line over the viewport.
#include <algorithm>
#include <cmath>

#include "ai_panel_view.h"
#include "editor_internal.h"
#include "fa/render/renderer.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

bool same_view(const EditorCamera& a, const EditorCamera& b) {
    const ViewCamera x = a.view(), y = b.view();
    const auto near_to = [](double p, double q) { return std::fabs(p - q) < 1e-3; };
    return x.orthographic == y.orthographic && near_to(x.position.x, y.position.x) &&
           near_to(x.position.y, y.position.y) && near_to(x.position.z, y.position.z) &&
           near_to(x.rotation.x, y.rotation.x) && near_to(x.rotation.y, y.rotation.y) &&
           near_to(x.rotation.z, y.rotation.z) && near_to(x.rotation.w, y.rotation.w) && near_to(x.fov, y.fov) &&
           near_to(x.halfHeight, y.halfHeight);
}

}  // namespace

// Once, as the run starts: what the viewport shows, at a bounded size. A scene that is not in view gives no picture.
void Editor::ai_compare_take(const std::string& checkpoint) {
    Renderer* r = engine_ ? engine_->renderer() : nullptr;
    if (!r || checkpoint.empty() || play_ != PlayState::Edit || scenePath_.empty()) return;
    if (!r->game_target_texture().valid() || r->target_width() <= 0 || r->target_height() <= 0) return;
    if (!vpDrawnFrame_ || vpDrawnFrame_ + 1 < uiFrame_ || !aiCompare_.shown().empty()) return;
    const int tw = r->target_width(), th = r->target_height();
    const double scale = std::min(1.0, double(AiComparison::kSide) / double(std::max(tw, th)));
    const int w = std::max(1, static_cast<int>(std::lround(tw * scale)));
    const int h = std::max(1, static_cast<int>(std::lround(th * scale)));
    Image image;
    if (!r->capture_fitted(image, w, h, /*stretch=*/true)) return;
    AiBeforePicture picture;
    picture.width = image.width;
    picture.height = image.height;
    picture.rgba = std::move(image.rgba);
    for (std::size_t i = 3; i < picture.rgba.size(); i += 4) picture.rgba[i] = 255;
    picture.camera = viewCam_.free ? viewCam_.camera : view_camera_of_game(*r);
    picture.free = viewCam_.free;
    picture.hud = viewCam_.hud;
    picture.scene = scenePath_;
    aiCompare_.keep(checkpoint, std::move(picture));
}

// What a run's "Compare" button says: whether it is open, and why it cannot be.
AiCompareButton Editor::ai_compare_button(const ChatItem& run) {
    AiCompareButton out;
    out.open = !run.checkpointId.empty() && aiCompare_.shown() == run.checkpointId;
    if (out.open) return out;
    using toolui::operator""_k;
    const AiBeforePicture* picture = aiCompare_.find(run.checkpointId);
    if (!picture)
        out.reason = "editor.ai.changes.compareNone"_k;
    else if (play_ != PlayState::Edit)
        out.reason = "editor.ai.panel.gameRuns"_k;
    else if (picture->scene != scenePath_)
        out.reason = {"editor.ai.changes.compareScene"_k, Json{{"scene", picture->scene}}};
    return out;
}

void Editor::ai_compare_toggle(std::size_t item) {
    const AiChat& chat = chat_.current();
    if (!engine_ || item >= chat.items.size() || chat.items[item].kind != ChatItem::Kind::Run) return;
    const std::string checkpoint = chat.items[item].checkpointId;
    const bool was = !checkpoint.empty() && aiCompare_.shown() == checkpoint;
    ai_compare_close();
    const AiBeforePicture* picture = aiCompare_.find(checkpoint);
    if (was || !picture || play_ != PlayState::Edit || picture->scene != scenePath_) return;

    view_camera_save();  // the person's own, before another takes its place
    aiCompareWas_ = {viewCam_.camera, viewCam_.free, viewCam_.placed, viewCam_.hud};
    Renderer* r = engine_->renderer();
    // The game's camera then and now, from the same place: nothing to move.
    const bool stays = r && !picture->free && !viewCam_.free && same_view(view_camera_of_game(*r), picture->camera);
    if (!stays) {
        viewCam_.camera = picture->camera;
        viewCam_.free = viewCam_.placed = true;
        viewCam_.hud = !picture->free || picture->hud;
        ++viewCam_.cut;
    }
    aiCompare_.show(checkpoint);
    aiCompareProject_ = projectDir_;
    if (!ui::make_texture(picture->width, picture->height, picture->rgba.data(), aiCompareImage_, aiCompareView_))
        aiCompareImage_ = aiCompareView_ = 0;
    vpFocusNext_ = true;  // the arrows and Escape are the viewport's
    scenePicture_.touch();
    wake_in(0.0, "ai compare");
}

// Gives the person's camera back.
void Editor::ai_compare_close() {
    if (aiCompare_.shown().empty()) return;
    const AiBeforePicture* picture = aiCompare_.find(aiCompare_.shown());
    aiCompare_.hide();
    // Another scene's camera has been read since: that one stays.
    if (picture && (viewCam_.scene.empty() || viewCam_.scene == picture->scene)) {
        viewCam_.camera = aiCompareWas_.camera;
        viewCam_.free = aiCompareWas_.free;
        viewCam_.placed = aiCompareWas_.placed;
        viewCam_.hud = aiCompareWas_.hud;
        viewCam_.unsaved = false;
        ++viewCam_.cut;
    }
    if (aiCompareImage_ || aiCompareView_)
        retiredTextures_.push_back({uiFrame_, aiCompareImage_, aiCompareView_});  // this frame may still draw it
    aiCompareImage_ = aiCompareView_ = 0;
    scenePicture_.touch();
    wake_in(0.0, "ai compare");
}

// What was compared is no longer what is open: closed.
void Editor::ai_compare_poll() {
    if (aiCompare_.shown().empty()) return;
    const AiBeforePicture* picture = aiCompare_.find(aiCompare_.shown());
    bool listed = false;
    for (const ChatItem& item : chat_.current().items)
        listed = listed || (item.kind == ChatItem::Kind::Run && item.checkpointId == aiCompare_.shown() &&
                            item.revertedBy.empty());
    if (!picture || !listed || play_ != PlayState::Edit || picture->scene != scenePath_ ||
        aiCompareProject_ != projectDir_)
        ai_compare_close();
}

// Over the viewport's picture while a run is compared. The pointer and the keys are the comparison's: nothing is
// selected or moved under it.
void Editor::draw_ai_compare(ImVec2 min, ImVec2 size) {
    const float split = aiCompare_.split();
    const float x = std::floor(min.x + size.x * split);
    const ImVec2 max(min.x + size.x, min.y + size.y);
    ImDrawList* dl = ImGui::GetWindowDrawList();
    const AiBeforePicture* picture = aiCompare_.find(aiCompare_.shown());
    if (picture && aiCompareView_) {
        // The picture in the same place as the live one (a viewport of another shape since then crops nothing).
        const float fit = std::min(size.x / float(picture->width), size.y / float(picture->height));
        const ImVec2 sz(float(picture->width) * fit, float(picture->height) * fit);
        const ImVec2 at(min.x + (size.x - sz.x) * 0.5f, min.y + (size.y - sz.y) * 0.5f);
        dl->PushClipRect(min, ImVec2(x, max.y), true);
        dl->AddRectFilled(min, max, IM_COL32_BLACK);
        dl->AddImage(ImTextureRef(ImTextureID(ui::texture_from_view(aiCompareView_, true))), at,
                     ImVec2(at.x + sz.x, at.y + sz.y));
        dl->PopClipRect();
    }
    const float unit = ImGui::GetFontSize();
    const ImU32 ink = ImGui::GetColorU32(ImGuiCol_Text), back = ImGui::GetColorU32(ImGuiCol_PopupBg);
    dl->AddLine(ImVec2(x, min.y), ImVec2(x, max.y), back, std::max(3.0f, unit * 0.25f));
    dl->AddLine(ImVec2(x, min.y), ImVec2(x, max.y), ink, 1.0f);
    dl->AddCircleFilled(ImVec2(x, min.y + size.y * 0.5f), unit * 0.5f, back);
    dl->AddCircle(ImVec2(x, min.y + size.y * 0.5f), unit * 0.5f, ink);
    const auto label = [&](const char* text, float left) {
        const ImVec2 s = ImGui::CalcTextSize(text);
        const ImVec2 at(left, min.y + unit * 0.5f);
        dl->AddRectFilled(ImVec2(at.x - unit * 0.3f, at.y - unit * 0.15f),
                          ImVec2(at.x + s.x + unit * 0.3f, at.y + s.y + unit * 0.15f), back, unit * 0.25f);
        dl->AddText(at, ink, text);
    };
    label("Before", min.x + unit * 0.8f);
    label("Now", max.x - unit * 0.8f - ImGui::CalcTextSize("Now").x);

    // The last item is the viewport's hit area: a press or a drag anywhere on the picture moves the line.
    if (ImGui::IsItemActive() && size.x > 0.0f) aiCompare_.set_split((ImGui::GetIO().MousePos.x - min.x) / size.x);
    if (ImGui::IsItemHovered() || ImGui::IsItemActive()) ImGui::SetMouseCursor(ImGuiMouseCursor_ResizeEW);
    ImGui::SetItemTooltip("Drag, or the left and right arrows. Escape closes the comparison.");
    if (!ImGui::GetIO().WantTextInput) {
        const bool focused = ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows);
        if (focused && ImGui::IsKeyPressed(ImGuiKey_LeftArrow, true))
            aiCompare_.set_split(aiCompare_.split() - AiComparison::kStep);
        if (focused && ImGui::IsKeyPressed(ImGuiKey_RightArrow, true))
            aiCompare_.set_split(aiCompare_.split() + AiComparison::kStep);
        if (ImGui::IsKeyPressed(ImGuiKey_Escape, false)) ai_compare_close();
    }
    // The line is drawn where it was at the top of this frame: one more shows where it went.
    if (aiCompare_.split() != split) wake_in(0.0, "ai compare");
}

}  // namespace fa::editor
