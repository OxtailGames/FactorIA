// The pixel operations image.paint and image.edit share with the editor's Image panel (fa/tooling/image_paint.h).
#include "fa/tooling/image_paint.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/tooling/image_tile.h"
#include "image_edit.h"
#include "image_frames.h"

namespace fa {

namespace {

constexpr double kPiD = 3.14159265358979323846;

std::uint8_t to_byte(double v) { return std::uint8_t(std::lround(std::clamp(v, 0.0, 255.0))); }

}  // namespace

std::optional<ImageSelection> read_image_selection(const std::string& projectDir, const std::string& rel,
                                                   const std::string& name, int canvasW, int canvasH) {
    if (name == "all") return ImageSelection(canvasW, canvasH, 255);
    if (!imgedit::valid_selection_name(name) || !imgedit::selection_exists(projectDir, rel, name)) return std::nullopt;
    try {
        return imgedit::load_selection(projectDir, rel, name, canvasW, canvasH, "image.select");
    } catch (const CommandError&) {
        return std::nullopt;
    }
}

Result<void> write_image_selection(const std::string& projectDir, const std::string& rel, const std::string& name,
                                   const ImageSelection& selection) {
    if (!imgedit::valid_selection_name(name))
        return make_error("'" + name + "' is not a selection name.", "A name is 1 to 40 letters, digits, '-' and '_'.");
    try {
        imgedit::Mask m;
        static_cast<ImageSelection&>(m) = selection;
        imgedit::save_selection(projectDir, rel, name, m);
    } catch (const CommandError& e) {
        return make_error(e.what(), e.hint);
    }
    return {};
}

void image_over_pixel(std::uint8_t* p, double r, double g, double b, double a) {
    if (a <= 0) return;
    const double da = p[3] / 255.0;
    const double oa = a + da * (1 - a);
    if (oa <= 0) return;
    p[0] = to_byte((r * a + p[0] * da * (1 - a)) / oa);
    p[1] = to_byte((g * a + p[1] * da * (1 - a)) / oa);
    p[2] = to_byte((b * a + p[2] * da * (1 - a)) / oa);
    p[3] = to_byte(oa * 255.0);
    if (p[3] == 0) p[0] = p[1] = p[2] = 0;
}

void ImagePixelRect::unite(const ImagePixelRect& o) {
    if (o.empty()) return;
    if (empty()) {
        *this = o;
        return;
    }
    const int x1 = std::max(x + w, o.x + o.w), y1 = std::max(y + h, o.y + o.h);
    x = std::min(x, o.x);
    y = std::min(y, o.y);
    w = x1 - x;
    h = y1 - y;
}

ImagePixelRect ImagePixelRect::clipped(int width, int height) const {
    const int x0 = std::max(0, x), y0 = std::max(0, y);
    const int x1 = std::min(width, x + w), y1 = std::min(height, y + h);
    return x1 > x0 && y1 > y0 ? ImagePixelRect{x0, y0, x1 - x0, y1 - y0} : ImagePixelRect{};
}

ImageStrokeRaster::ImageStrokeRaster(const Image& base, int originX, int originY, const ImageBrush& brush,
                                     const ImageSelection* selection, const TileGrid* tiles)
    : base_(base), originX_(originX), originY_(originY), brush_(brush), selection_(selection),
      tiles_(tiles && tiles->on ? tiles : nullptr) {
    spacing_ = std::max(0.25, brush.spacing > 0 ? brush.spacing : std::max(1.0, brush.size * 0.2));
    if (base.width > 0 && base.height > 0) cov_.assign(std::size_t(base.width) * base.height, 0.0f);
}

void ImageStrokeRaster::stamp_one(double cx, double cy, int clipX0, int clipY0, int clipX1, int clipY1, bool end) {
    const double r = brush_.size / 2, hardness = brush_.hardness, inner = r * hardness;
    const int x0 = std::max(clipX0, int(std::floor(cx - r - 1 - originX_))),
              x1 = std::min(clipX1, int(std::ceil(cx + r + 1 - originX_)));
    const int y0 = std::max(clipY0, int(std::floor(cy - r - 1 - originY_))),
              y1 = std::min(clipY1, int(std::ceil(cy + r + 1 - originY_)));
    if (x0 > x1 || y0 > y1) return;
    const ImagePixelRect box{x0, y0, x1 - x0 + 1, y1 - y0 + 1};
    dirty_.unite(box);
    if (end) endRect_.unite(box);
    // Well inside or well outside needs no square root: only the pixels near an edge are measured.
    const double full = std::max(0.0, inner - 1e-6) * std::max(0.0, inner - 1e-6);
    const double none = (r + 0.5 + 1e-6) * (r + 0.5 + 1e-6);
    for (int y = y0; y <= y1; ++y)
        for (int x = x0; x <= x1; ++x) {
            const double dx = originX_ + x + 0.5 - cx, dy = originY_ + y + 0.5 - cy;
            const double square = dx * dx + dy * dy;
            if (square > none) continue;
            double c = 1;
            if (square >= full) {
                const double dist = std::hypot(dx, dy);
                if (dist <= inner)
                    c = 1;
                else if (r + 0.5 - inner <= 1e-9)
                    c = 0;
                else
                    c = std::clamp((r + 0.5 - dist) / (r + 0.5 - inner), 0.0, 1.0);
                if (hardness >= 1 && dist > r + 0.5) c = 0;
            }
            const std::size_t i = std::size_t(y) * base_.width + x;
            if (c > cov_[i]) {
                if (end) endUndo_.push_back({i, cov_[i]});
                cov_[i] = float(c);
            }
        }
}

void ImageStrokeRaster::stamp(double cx, double cy, bool end) {
    if (!tiles_) return stamp_one(cx, cy, 0, 0, base_.width - 1, base_.height - 1, end);
    // the centre moves into the cell, then every copy of the cell around it is tried: a brush wider than a tile touches several
    const double r = brush_.size / 2;
    const double fx = std::fmod(cx - cellX_, double(tiles_->tw)), fy = std::fmod(cy - cellY_, double(tiles_->th));
    cx = cellX_ + (fx < 0 ? fx + tiles_->tw : fx);
    cy = cellY_ + (fy < 0 ? fy + tiles_->th : fy);
    const int clipX0 = std::max(0, cellX_ - originX_), clipY0 = std::max(0, cellY_ - originY_);
    const int clipX1 = std::min(base_.width - 1, cellX_ + tiles_->tw - 1 - originX_),
              clipY1 = std::min(base_.height - 1, cellY_ + tiles_->th - 1 - originY_);
    const int nx = int(std::ceil((r + 1) / tiles_->tw)), ny = int(std::ceil((r + 1) / tiles_->th));
    for (int j = -ny; j <= ny; ++j)
        for (int i = -nx; i <= nx; ++i)
            stamp_one(cx + i * tiles_->tw, cy + j * tiles_->th, clipX0, clipY0, clipX1, clipY1, end);
}

ImagePixelRect ImageStrokeRaster::add(const std::pair<double, double>* points, std::size_t count, Image& work) {
    if (count == 0 || cov_.empty() || work.width != base_.width || work.height != base_.height) return {};
    dirty_ = {};
    // the stamp at the old last point goes: the polyline does not end there any more
    if (ended_) {
        for (auto it = endUndo_.rbegin(); it != endUndo_.rend(); ++it) cov_[it->first] = it->second;
        dirty_ = endRect_;
        endUndo_.clear();
        endRect_ = {};
        ended_ = false;
    }
    std::size_t k = 0;
    if (count_ == 0) {
        first_ = last_ = points[0];
        // tile mode: the stroke wraps inside the tile that holds its first point
        if (tiles_) {
            cellX_ = tiles_->cell_x(int(std::floor(first_.first)));
            cellY_ = tiles_->cell_y(int(std::floor(first_.second)));
        }
        stamp(first_.first, first_.second, false);
        ++regular_;
        count_ = 1;
        k = 1;
    }
    for (; k < count; ++k) {
        const double sx = last_.first, sy = last_.second, ex = points[k].first, ey = points[k].second;
        const double len = std::hypot(ex - sx, ey - sy);
        double pos = spacing_ - carry_;
        for (; pos <= len + 1e-9; pos += spacing_) {
            stamp(sx + (ex - sx) * pos / len, sy + (ey - sy) * pos / len, false);
            ++regular_;
        }
        carry_ = len - (pos - spacing_);
        last_ = points[k];
        ++count_;
    }
    if (count_ > 1) {
        stamp(last_.first, last_.second, true);
        ended_ = true;
    }
    const double opacity = brush_.opacity;
    for (int y = dirty_.y; y < dirty_.y + dirty_.h; ++y)
        for (int x = dirty_.x; x < dirty_.x + dirty_.w; ++x) {
            const std::size_t i = std::size_t(y) * base_.width + x;
            float c = cov_[i];
            std::uint8_t* p = &work.rgba[i * 4];
            if (&work != &base_) std::copy_n(&base_.rgba[i * 4], 4, p);
            if (c <= 0) continue;
            if (selection_) c *= selection_->at(originX_ + x, originY_ + y) / 255.0f;
            if (c <= 0) continue;
            if (brush_.erase) {
                p[3] = to_byte(p[3] * (1 - c * opacity));
                if (!p[3]) p[0] = p[1] = p[2] = 0;
            } else {
                image_over_pixel(p, brush_.color.r * 255.0, brush_.color.g * 255.0, brush_.color.b * 255.0,
                                 c * opacity * brush_.color.a);
            }
        }
    return dirty_;
}

std::size_t paint_image_stroke(Image& img, int originX, int originY, const std::vector<std::pair<double, double>>& pts,
                               const ImageBrush& brush, const ImageSelection* selection, const TileGrid* tiles) {
    if (pts.empty() || img.width <= 0 || img.height <= 0) return 0;
    ImageStrokeRaster raster(img, originX, originY, brush, selection, tiles);
    raster.add(pts.data(), pts.size(), img);
    return raster.stamps();
}

std::size_t image_patch_draw_wrapped(Image& img, int originX, int originY, const ImagePatch& p, int fromX, int fromY,
                                     const TileGrid& tiles) {
    std::size_t dropped = 0;
    for (int y = 0; y < p.img.height; ++y)
        for (int x = 0; x < p.img.width; ++x) {
            const std::uint8_t* s = &p.img.rgba[(std::size_t(y) * p.img.width + x) * 4];
            if (!s[3]) continue;
            const int cx = tiles.cell_x(fromX + x), cy = tiles.cell_y(fromY + y);
            const int bx = tiles.wrap_x(p.x + x, cx) - originX, by = tiles.wrap_y(p.y + y, cy) - originY;
            if (bx < 0 || by < 0 || bx >= img.width || by >= img.height) {
                ++dropped;
                continue;
            }
            image_over_pixel(&img.rgba[(std::size_t(by) * img.width + bx) * 4], s[0], s[1], s[2], s[3] / 255.0);
        }
    return dropped;
}

ImagePatch image_patch_extract(const Image& img, int originX, int originY, const ImageSelection& sel) {
    ImagePatch p;
    int x0 = img.width, y0 = img.height, x1 = -1, y1 = -1;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x)
            if (sel.at(originX + x, originY + y) && img.rgba[(std::size_t(y) * img.width + x) * 4 + 3]) {
                x0 = std::min(x0, x);
                x1 = std::max(x1, x);
                y0 = std::min(y0, y);
                y1 = std::max(y1, y);
            }
    if (x1 < 0) return p;
    p.x = originX + x0;
    p.y = originY + y0;
    p.img.width = x1 - x0 + 1;
    p.img.height = y1 - y0 + 1;
    p.img.rgba.assign(std::size_t(p.img.width) * p.img.height * 4, 0);
    for (int y = 0; y < p.img.height; ++y)
        for (int x = 0; x < p.img.width; ++x) {
            const std::uint8_t* s = &img.rgba[(std::size_t(y + y0) * img.width + x + x0) * 4];
            std::uint8_t* d = &p.img.rgba[(std::size_t(y) * p.img.width + x) * 4];
            const double a = s[3] * (sel.at(p.x + x, p.y + y) / 255.0f);
            if (a < 0.5) continue;
            d[0] = s[0];
            d[1] = s[1];
            d[2] = s[2];
            d[3] = to_byte(a);
        }
    return p;
}

void image_patch_erase(Image& img, int originX, int originY, const ImageSelection& sel) {
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * img.width + x) * 4];
            const float s = sel.at(originX + x, originY + y) / 255.0f;
            if (s <= 0 || !p[3]) continue;
            p[3] = to_byte(p[3] * (1 - s));
            if (!p[3]) p[0] = p[1] = p[2] = 0;
        }
}

std::size_t image_patch_draw(Image& img, int originX, int originY, const ImagePatch& p) {
    std::size_t dropped = 0;
    for (int y = 0; y < p.img.height; ++y)
        for (int x = 0; x < p.img.width; ++x) {
            const std::uint8_t* s = &p.img.rgba[(std::size_t(y) * p.img.width + x) * 4];
            if (!s[3]) continue;
            const int bx = p.x + x - originX, by = p.y + y - originY;
            if (bx < 0 || by < 0 || bx >= img.width || by >= img.height) {
                ++dropped;
                continue;
            }
            image_over_pixel(&img.rgba[(std::size_t(by) * img.width + bx) * 4], s[0], s[1], s[2], s[3] / 255.0);
        }
    return dropped;
}

Result<ImagePatch> image_patch_transform(const ImagePatch& p, const ImageTransform& t) {
    const double sx = t.scaleX, sy = t.scaleY, pvx = t.pivotX, pvy = t.pivotY;
    const double th = t.rotate * kPiD / 180.0, c = std::cos(th), s = std::sin(th);
    const double fx = t.flipH ? -1 : 1, fy = t.flipV ? -1 : 1;
    auto fwd = [&](double px, double py, double& ox, double& oy) {
        double x = (px - pvx) * fx * sx, y = (py - pvy) * fy * sy;
        ox = pvx + x * c - y * s;
        oy = pvy + x * s + y * c;
    };
    double minx = 1e18, miny = 1e18, maxx = -1e18, maxy = -1e18;
    const double cx[4] = {double(p.x), double(p.x + p.img.width), double(p.x), double(p.x + p.img.width)};
    const double cy[4] = {double(p.y), double(p.y), double(p.y + p.img.height), double(p.y + p.img.height)};
    for (int k = 0; k < 4; ++k) {
        double ox, oy;
        fwd(cx[k], cy[k], ox, oy);
        minx = std::min(minx, ox);
        maxx = std::max(maxx, ox);
        miny = std::min(miny, oy);
        maxy = std::max(maxy, oy);
    }
    ImagePatch out;
    out.x = int(std::floor(minx + 1e-9));
    out.y = int(std::floor(miny + 1e-9));
    const int w = int(std::ceil(maxx - 1e-9)) - out.x, h = int(std::ceil(maxy - 1e-9)) - out.y;
    if (w <= 0 || h <= 0 || std::int64_t(w) * h > 64'000'000)
        return make_error(std::format("the transformed selection would be {}x{} pixels.", w, h),
                          "Use a smaller scale (the limit is 64 million pixels).");
    out.img.width = w;
    out.img.height = h;
    out.img.rgba.assign(std::size_t(w) * h * 4, 0);
    const auto& src = p.img;
    auto fetch = [&](int ix, int iy, double& r, double& g, double& b, double& a) {
        if (ix < 0 || iy < 0 || ix >= src.width || iy >= src.height) {
            r = g = b = a = 0;
            return;
        }
        const std::uint8_t* q = &src.rgba[(std::size_t(iy) * src.width + ix) * 4];
        a = q[3] / 255.0;
        r = q[0] * a;
        g = q[1] * a;
        b = q[2] * a;
    };
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            // the destination pixel's centre, back to the source
            const double dx = out.x + x + 0.5 - pvx, dy = out.y + y + 0.5 - pvy;
            const double ux = dx * c + dy * s, uy = -dx * s + dy * c;
            const double u = pvx + ux / (sx * fx) - p.x, v = pvy + uy / (sy * fy) - p.y;
            std::uint8_t* d = &out.img.rgba[(std::size_t(y) * w + x) * 4];
            if (t.nearest) {
                const int ix = int(std::floor(u)), iy = int(std::floor(v));
                if (ix < 0 || iy < 0 || ix >= src.width || iy >= src.height) continue;
                std::copy_n(&src.rgba[(std::size_t(iy) * src.width + ix) * 4], 4, d);
            } else {
                if (u < -0.5 || v < -0.5 || u > src.width + 0.5 || v > src.height + 0.5) continue;
                const double gx = u - 0.5, gy = v - 0.5;
                const int ix = int(std::floor(gx)), iy = int(std::floor(gy));
                const double tx = gx - ix, ty = gy - iy;
                double acc[4] = {0, 0, 0, 0};
                for (int j = 0; j < 2; ++j)
                    for (int i = 0; i < 2; ++i) {
                        double r, g, b, a;
                        fetch(ix + i, iy + j, r, g, b, a);
                        const double wgt = (i ? tx : 1 - tx) * (j ? ty : 1 - ty);
                        acc[0] += r * wgt;
                        acc[1] += g * wgt;
                        acc[2] += b * wgt;
                        acc[3] += a * wgt;
                    }
                if (acc[3] <= 1e-6) continue;
                d[0] = to_byte(acc[0] / acc[3]);
                d[1] = to_byte(acc[1] / acc[3]);
                d[2] = to_byte(acc[2] / acc[3]);
                d[3] = to_byte(acc[3] * 255);
                if (!d[3]) d[0] = d[1] = d[2] = 0;
            }
        }
    return out;
}

Result<ImageEditBuffer> open_image_edit_buffer(const std::string& projectDir, const std::string& rel,
                                               const Json& document, const std::string& layerPath, int frame) {
    try {
        Json doc = document;
        Json args = Json::object();
        if (frame > 0 || imgedit::json_animated(doc)) args["frame"] = frame;
        imgedit::FrameScope scope(projectDir, rel, doc, args, "image.paint");
        imgedit::LayerRef ref = imgedit::find_layer(doc, Json(layerPath), "image.paint");
        imgedit::Work w = imgedit::open_work(projectDir, doc, ref, "image.paint", true, false);
        ImageEditBuffer out;
        out.img = std::move(w.img);
        out.ox = w.ox;
        out.oy = w.oy;
        out.fixedRect = w.fixedRect;
        out.kind = w.kind;
        return out;
    } catch (const CommandError& e) {
        return make_error(e.what(), e.hint);
    }
}

// ---- the comparison of an edit -------------------------------------------------------------------------------------

namespace {
thread_local int gComparisonOff = 0;
}

ImageComparisonOff::ImageComparisonOff() { ++gComparisonOff; }
ImageComparisonOff::~ImageComparisonOff() { --gComparisonOff; }
bool ImageComparisonOff::active() { return gComparisonOff > 0; }

}  // namespace fa
