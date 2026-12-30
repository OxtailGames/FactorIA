// The textures of a toolkit panel's pictures, in the painter that draws the editor.
#pragma once

#include <cstdint>
#include <functional>
#include <map>

#include "image_picture.h"
#include "ui_backend.h"

namespace fa::editor {

// A frame may still name a texture that goes: `retire` takes it.
class PainterPictures final : public PictureStore {
public:
    std::function<void(std::uint32_t image, std::uint32_t view)> retire;

    std::uint64_t make(int width, int height) override {
        render::UiPainter* painter = ui::painter();
        if (!painter) return 0;
        const render::UiTexture texture = painter->make_updatable_texture(width, height);
        if (!texture.valid()) return 0;
        textures_[++last_] = texture;
        return last_;
    }
    void update(std::uint64_t texture, int x, int y, int width, int height, const std::uint8_t* rgba,
                int bytesPerRow) override {
        render::UiPainter* painter = ui::painter();
        const auto it = textures_.find(texture);
        if (painter && it != textures_.end())
            painter->update_texture(it->second, x, y, width, height, rgba, bytesPerRow);
    }
    void destroy(std::uint64_t texture) override {
        const auto it = textures_.find(texture);
        if (it == textures_.end()) return;
        if (retire) retire(it->second.image, it->second.view);
        textures_.erase(it);
    }
    std::uint32_t view(std::uint64_t texture) const override {
        const auto it = textures_.find(texture);
        return it == textures_.end() ? 0 : it->second.view;
    }

private:
    std::map<std::uint64_t, render::UiTexture> textures_;
    std::uint64_t last_ = 0;
};

}  // namespace fa::editor
