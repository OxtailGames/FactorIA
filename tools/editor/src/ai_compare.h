// "Compare" on a run's changes: the viewport as it was when the run started, beside it as it is now, with a line between
// them that is dragged. This is the plain part (the pictures, the line): no ImGui and no renderer, so tests call it. The
// editor's side (taking the picture, the camera, drawing) is ai_compare.cpp.
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "editor_camera_model.h"

namespace fa::editor {

struct AiBeforePicture {
    int width = 0, height = 0;
    std::vector<std::uint8_t> rgba;  // RGBA8, top row first, opaque
    EditorCamera camera;             // where the viewport looked from
    bool free = false;               // with its own camera, not the game's
    bool hud = true;                 // the game's HUD drawn over that camera's view
    std::string scene;               // project-relative
};

class AiComparison {
public:
    static constexpr std::size_t kKept = 6;  // runs whose picture is held
    static constexpr int kSide = 1280;       // of a picture's longer side, pixels
    static constexpr float kStep = 0.02f;    // one press of an arrow

    // The oldest picture goes when there are more than kKept.
    void keep(std::string checkpoint, AiBeforePicture picture) {
        std::erase_if(pictures_, [&](const auto& p) { return p.first == checkpoint; });
        pictures_.emplace_back(std::move(checkpoint), std::move(picture));
        while (pictures_.size() > kKept) pictures_.pop_front();
    }
    const AiBeforePicture* find(std::string_view checkpoint) const {
        for (const auto& [id, picture] : pictures_)
            if (id == checkpoint) return &picture;
        return nullptr;
    }
    void clear() {
        pictures_.clear();
        shown_.clear();
    }
    const std::string& shown() const { return shown_; }  // the run compared ("" = none)
    void show(std::string checkpoint) {
        shown_ = std::move(checkpoint);
        split_ = 0.5f;
    }
    void hide() { shown_.clear(); }
    float split() const { return split_; }  // 0..1 of the width: the picture of before is left of it
    void set_split(float at) { split_ = at > 0.0f ? (at < 1.0f ? at : 1.0f) : 0.0f; }  // (a NaN is 0)

private:
    std::deque<std::pair<std::string, AiBeforePicture>> pictures_;
    std::string shown_;
    float split_ = 0.5f;
};

}  // namespace fa::editor
