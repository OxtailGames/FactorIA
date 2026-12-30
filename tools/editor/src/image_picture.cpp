#include "image_picture.h"

#include <algorithm>

namespace fa::editor {

void ImageTiles::resize(int width, int height) {
    w_ = std::max(0, width);
    h_ = std::max(0, height);
    cols_ = (w_ + kImageTile - 1) / kImageTile;
    rows_ = (h_ + kImageTile - 1) / kImageTile;
    tiles_.assign(std::size_t(cols_) * rows_, ImagePixelRect{});
    next_ = 0;
    count_ = 0;
}

void ImageTiles::mark(const ImagePixelRect& rect) {
    const ImagePixelRect r = rect.clipped(w_, h_);
    if (r.empty()) return;
    for (int ty = r.y / kImageTile; ty <= (r.y + r.h - 1) / kImageTile; ++ty)
        for (int tx = r.x / kImageTile; tx <= (r.x + r.w - 1) / kImageTile; ++tx) {
            const int x0 = std::max(r.x, tx * kImageTile), y0 = std::max(r.y, ty * kImageTile);
            const int x1 = std::min(r.x + r.w, (tx + 1) * kImageTile), y1 = std::min(r.y + r.h, (ty + 1) * kImageTile);
            ImagePixelRect& t = tiles_[std::size_t(ty) * cols_ + tx];
            if (t.empty()) ++count_;
            t.unite({x0, y0, x1 - x0, y1 - y0});
        }
}

void ImageTiles::merge(const ImageTiles& other) {
    if (other.w_ != w_ || other.h_ != h_) return;
    for (const ImagePixelRect& t : other.tiles_)
        if (!t.empty()) mark(t);
}

void ImageTiles::clear() {
    std::fill(tiles_.begin(), tiles_.end(), ImagePixelRect{});
    count_ = 0;
}

bool ImageTiles::take(ImagePixelRect& out) {
    if (count_ == 0) return false;
    for (std::size_t n = 0; n < tiles_.size(); ++n) {
        const std::size_t i = (next_ + n) % tiles_.size();
        if (tiles_[i].empty()) continue;
        out = tiles_[i];
        tiles_[i] = ImagePixelRect{};
        --count_;
        next_ = i + 1;
        return true;
    }
    return false;
}

ImagePicture::ImagePicture(PictureStore& store, int maxTexture)
    : store_(store), maxTexture_(std::max(kImageTile, maxTexture / kImageTile * kImageTile)) {}

ImagePicture::~ImagePicture() {
    for (const std::uint64_t t : textures_)
        if (t) store_.destroy(t);
    collect();
}

void ImagePicture::collect() {
    for (const std::uint64_t t : retired_) store_.destroy(t);
    retired_.clear();
}

void ImagePicture::resize(int width, int height) {
    if (width == w_ && height == h_) return;
    for (const std::uint64_t t : textures_)
        if (t) retired_.push_back(t);
    textures_.clear();
    w_ = std::max(0, width);
    h_ = std::max(0, height);
    chunkCols_ = (w_ + maxTexture_ - 1) / maxTexture_;
    const int chunkRows = (h_ + maxTexture_ - 1) / maxTexture_;
    for (int cy = 0; cy < chunkRows; ++cy)
        for (int cx = 0; cx < chunkCols_; ++cx)
            textures_.push_back(store_.make(std::min(maxTexture_, w_ - cx * maxTexture_),
                                            std::min(maxTexture_, h_ - cy * maxTexture_)));
    marked_.resize(w_, h_);
    sent_.assign(std::size_t((w_ + kImageTile - 1) / kImageTile) * ((h_ + kImageTile - 1) / kImageTile), 0);
}

std::size_t ImagePicture::upload(const Image& source, std::size_t maxPixels) {
    if (source.width != w_ || source.height != h_ || source.rgba.size() < std::size_t(w_) * h_ * 4) return 0;
    const int cols = (w_ + kImageTile - 1) / kImageTile;
    std::size_t sent = 0;
    ImagePixelRect r;
    while (sent < maxPixels && marked_.take(r)) {
        const std::size_t tile = std::size_t(r.y / kImageTile) * cols + r.x / kImageTile;
        // a tile shown for the first time goes whole: what was never sent has no pixels
        if (!sent_[tile]) {
            r.x = r.x / kImageTile * kImageTile;
            r.y = r.y / kImageTile * kImageTile;
            r.w = std::min(kImageTile, w_ - r.x);
            r.h = std::min(kImageTile, h_ - r.y);
            sent_[tile] = 1;
        }
        const std::uint64_t texture = textures_[std::size_t(r.y / maxTexture_) * chunkCols_ + r.x / maxTexture_];
        if (texture)
            store_.update(texture, r.x % maxTexture_, r.y % maxTexture_, r.w, r.h,
                          &source.rgba[(std::size_t(r.y) * w_ + r.x) * 4], w_ * 4);
        sent += std::size_t(r.w) * r.h;
    }
    return sent;
}

void ImagePicture::pieces(const ImagePixelRect& visible, std::vector<Piece>& out) const {
    const ImagePixelRect v = visible.clipped(w_, h_);
    if (v.empty()) return;
    const int cols = (w_ + kImageTile - 1) / kImageTile;
    for (int ty = v.y / kImageTile; ty <= (v.y + v.h - 1) / kImageTile; ++ty) {
        const int last = (v.x + v.w - 1) / kImageTile;
        for (int tx = v.x / kImageTile; tx <= last; ++tx) {
            if (!sent_[std::size_t(ty) * cols + tx]) continue;
            // the sent tiles that follow in the same texture make one piece
            const int x0 = tx * kImageTile, y0 = ty * kImageTile;
            const int chunkX = x0 / maxTexture_, chunkY = y0 / maxTexture_;
            while (tx < last && sent_[std::size_t(ty) * cols + tx + 1] && (tx + 1) * kImageTile / maxTexture_ == chunkX)
                ++tx;
            const std::uint64_t texture = textures_[std::size_t(chunkY) * chunkCols_ + chunkX];
            if (!texture) continue;
            Piece p;
            p.view = store_.view(texture);
            p.rect = {x0, y0, std::min(w_, (tx + 1) * kImageTile) - x0, std::min(h_, y0 + kImageTile) - y0};
            const float tw = float(std::min(maxTexture_, w_ - chunkX * maxTexture_));
            const float th = float(std::min(maxTexture_, h_ - chunkY * maxTexture_));
            const int left = x0 - chunkX * maxTexture_, top = y0 - chunkY * maxTexture_;
            p.u0 = float(left) / tw;
            p.v0 = float(top) / th;
            p.u1 = float(left + p.rect.w) / tw;
            p.v1 = float(top + p.rect.h) / th;
            out.push_back(p);
        }
    }
}

}  // namespace fa::editor
