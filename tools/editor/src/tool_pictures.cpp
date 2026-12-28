#include <algorithm>
#include <cmath>
#include <utility>

#include "fa/core/fs.h"
#include "tool_sections.h"

namespace fa::editor {

namespace {
// The side a picture is read at when it is wanted whole: the decoder's own caps (review_loader.h) stay far below it.
constexpr int kWhole = 1 << 30;
}  // namespace

ToolPictures::ToolPictures() { atlas_.width = atlas_.height = kTileCells * kThumbnailSide; }

const ToolTileset* ToolPictures::tileset(const std::string& projectDir, const std::string& path, std::uint64_t stamp) {
    if (path.empty()) return nullptr;
    if (path != tilesetPath_ || stamp != tilesetStamp_) {
        if (path != tilesetPath_) {
            tilesetPath_ = path;
            tilesetPicture_.reset();
            tilesetPixels_ = Image{};
            const std::uint64_t serial = tileset_.serial + 1;
            tileset_ = ToolTileset{};
            tileset_.serial = serial;
        }
        tilesetStamp_ = stamp;
        tileset_.loading = !tilesetPicture_;
        loader_.request_picture(projectDir, "tileset", fs::resolve(path), kWhole, false, ++tilesetGen_);
    }
    return &tileset_;
}

std::optional<ToolThumbnail> ToolPictures::albedo(const std::string& projectDir, const std::string& path,
                                                  std::uint64_t stamp) {
    if (path.empty()) return std::nullopt;
    if (thumbnails_.size() >= kThumbnails && thumbnails_.find(path) == thumbnails_.end()) thumbnails_.clear();
    Thumbnail& t = thumbnails_[path];
    if (t.stamp != stamp + 1) {
        t.stamp = stamp + 1;
        loader_.request_picture(projectDir, "albedo:" + path, fs::resolve(path), kThumbnailSide, false, 0);
    }
    if (!t.picture || t.picture->pending()) return std::nullopt;
    std::vector<ImagePicture::Piece> pieces;
    t.picture->pieces({0, 0, t.pixels.width, t.pixels.height}, pieces);
    if (pieces.empty()) return std::nullopt;
    return ToolThumbnail{
        pieces.front().view, {pieces.front().u0, pieces.front().v0}, {pieces.front().u1, pieces.front().v1}};
}

// The tile of `value` into cell `cell` of the atlas, turned and mirrored as it is drawn in the scene.
void ToolPictures::compose(const Tilemap& tm, int value, int cell) {
    const TilesetCut cut = tilemap_tileset_cut(tm, tilesetPixels_.width, tilesetPixels_.height);
    const int left = (cell % kTileCells) * kThumbnailSide, top = (cell / kTileCells) * kThumbnailSide;
    float x = 0, y = 0;
    const bool there = value >= 0 && tilemap_tileset_tile_origin(tm, cut, tilesetPixels_.width, tilesetPixels_.height,
                                                                 tile_index(value), x, y);
    Vec2 uv[4];  // of the screen's corners: top left, top right, bottom right, bottom left
    tilemap_tile_quad_uv(std::max(value, 0), {0.0f, 0.0f}, {1.0f, 1.0f}, uv);
    for (int j = 0; j < kThumbnailSide; ++j)
        for (int i = 0; i < kThumbnailSide; ++i) {
            std::uint8_t* out = atlas_.rgba.data() + (std::size_t(top + j) * atlas_.width + std::size_t(left + i)) * 4;
            if (!there) {
                std::fill(out, out + 4, std::uint8_t(0));
                continue;
            }
            const float u = (static_cast<float>(i) + 0.5f) / kThumbnailSide;
            const float v = (static_cast<float>(j) + 0.5f) / kThumbnailSide;
            const Vec2 s = uv[0] + (uv[1] - uv[0]) * u + (uv[3] - uv[0]) * v;
            const int sx = std::clamp(static_cast<int>(x + s.x * tm.tileSize.x), 0, tilesetPixels_.width - 1);
            const int sy = std::clamp(static_cast<int>(y + s.y * tm.tileSize.y), 0, tilesetPixels_.height - 1);
            const std::uint8_t* in =
                tilesetPixels_.rgba.data() + (std::size_t(sy) * tilesetPixels_.width + std::size_t(sx)) * 4;
            std::copy(in, in + 4, out);
        }
    atlasPicture_->mark({left, top, kThumbnailSide, kThumbnailSide});
}

std::optional<ToolThumbnail> ToolPictures::tile(const Tilemap& tm, int value, bool preview) {
    if (tilesetPixels_.empty() || value < 0) return std::nullopt;
    const int gap = tm.margin * 65536 + tm.spacing;
    if (!atlasPicture_ || atlasSerial_ != tileset_.serial || cutSize_ != tm.tileSize || cutGap_ != gap ||
        cutColumns_ != tm.columns) {
        atlasSerial_ = tileset_.serial;
        cutSize_ = tm.tileSize;
        cutGap_ = gap;
        cutColumns_ = tm.columns;
        cells_.clear();
        previewValue_ = -2;
        atlas_.rgba.assign(std::size_t(atlas_.width) * atlas_.height * 4, 0);
        if (!atlasPicture_) {
            atlasPicture_ = std::make_unique<ImagePicture>(store);
            atlasPicture_->resize(atlas_.width, atlas_.height);
        }
        atlasPicture_->mark_all();
    }
    int cell = 0;
    if (preview) {
        if (value != previewValue_) {
            previewValue_ = value;
            compose(tm, value, 0);
        }
    } else {
        const auto it = cells_.find(value);
        if (it != cells_.end()) {
            cell = it->second;
        } else {
            cell = static_cast<int>(cells_.size()) + 1;
            if (cell >= kTileCells * kTileCells) {  // full of tiles no longer shown: it starts again
                cells_.clear();
                atlasRestarted_ = true;
                cell = 1;
            }
            cells_.emplace(value, cell);
            compose(tm, value, cell);
        }
    }
    if (atlasPicture_->pending()) atlasPicture_->upload(atlas_, kUploadPixels);
    std::vector<ImagePicture::Piece> pieces;
    atlasPicture_->pieces({0, 0, atlas_.width, atlas_.height}, pieces);
    if (pieces.empty()) return std::nullopt;
    const ImagePicture::Piece& p = pieces.front();
    const auto u = [&](int px) { return p.u0 + (p.u1 - p.u0) * static_cast<float>(px) / static_cast<float>(p.rect.w); };
    const auto v = [&](int py) { return p.v0 + (p.v1 - p.v0) * static_cast<float>(py) / static_cast<float>(p.rect.h); };
    const int left = (cell % kTileCells) * kThumbnailSide, top = (cell / kTileCells) * kThumbnailSide;
    return ToolThumbnail{p.view, {u(left), v(top)}, {u(left + kThumbnailSide), v(top + kThumbnailSide)}};
}

bool ToolPictures::update() {
    bool changed = std::exchange(atlasRestarted_, false);
    for (ReviewLoaded& got : loader_.take()) {
        if (got.kind != ReviewLoaded::Kind::Picture) continue;
        if (got.key == "tileset") {
            if (got.gen != tilesetGen_) continue;
            changed = true;
            tileset_.loading = false;
            tileset_.problem = got.error;
            ++tileset_.serial;
            if (!got.error.empty()) {
                tilesetPicture_.reset();
                tilesetPixels_ = Image{};
            } else {
                tilesetPixels_ = std::move(got.picture);
                if (!tilesetPicture_) tilesetPicture_ = std::make_unique<ImagePicture>(store);
                tilesetPicture_->resize(tilesetPixels_.width, tilesetPixels_.height);
                tilesetPicture_->mark_all();
            }
        } else if (got.key.starts_with("albedo:")) {
            const auto it = thumbnails_.find(got.key.substr(7));
            if (it == thumbnails_.end()) continue;
            changed = true;
            Thumbnail& t = it->second;
            t.failed = !got.error.empty();
            if (t.failed) {
                t.picture.reset();
                continue;
            }
            t.pixels = std::move(got.picture);
            if (!t.picture) t.picture = std::make_unique<ImagePicture>(store);
            t.picture->resize(t.pixels.width, t.pixels.height);
            t.picture->mark_all();
        }
    }
    const auto send = [&](ImagePicture* picture, const Image& pixels) {
        if (!picture) return;
        picture->collect();
        if (picture->pending() && picture->upload(pixels, kUploadPixels) > 0) changed = true;
    };
    send(tilesetPicture_.get(), tilesetPixels_);
    for (auto& [path, t] : thumbnails_) send(t.picture.get(), t.pixels);
    send(atlasPicture_.get(), atlas_);
    tileset_.picture = tilesetPicture_.get();
    tileset_.pixels = tilesetPixels_.empty() ? nullptr : &tilesetPixels_;
    tileset_.width = tilesetPixels_.width;
    tileset_.height = tilesetPixels_.height;
    return changed;
}

bool ToolPictures::busy() const {
    if (loader_.busy() || atlasRestarted_) return true;  // a restart: what was built before it is built anew
    if (tilesetPicture_ && tilesetPicture_->pending()) return true;
    if (atlasPicture_ && atlasPicture_->pending()) return true;
    for (const auto& [path, t] : thumbnails_)
        if (t.picture && t.picture->pending()) return true;
    return false;
}

}  // namespace fa::editor
