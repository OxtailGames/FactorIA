// The outlines of the icons and their rasterizer (fa/toolui/icons.h). All of them are drawn for this engine.
#include "fa/toolui/icons.h"

#include <algorithm>
#include <array>
#include <cmath>

namespace fa::toolui {

namespace {

// An outline is a list of commands on a 16 x 16 grid (y down):
//   M x y, L x y, Q cx cy x y, C ax ay bx by x y, Z     a path, as in the usual vector formats
//   A cx cy r from to                                   an arc, degrees clockwise from the x axis
//   O cx cy r                                           a circle
//   R x y w h r                                         a rectangle with rounded corners
//   D cx cy r                                           a filled dot
//   G cx cy outer inner teeth                           a gear's edge
struct IconData {
    std::string_view name;
    const char* outline;
};

constexpr std::array<IconData, kIconCount> kIcons = {{
    {"play", "M5 3.2 L12.8 8 L5 12.8 Z"},
    {"pause", "M5.5 3.5 L5.5 12.5 M10.5 3.5 L10.5 12.5"},
    {"stop", "R 3.8 3.8 8.4 8.4 1.2"},
    {"step", "M3.5 3.5 L9.5 8 L3.5 12.5 Z M12.5 3.5 L12.5 12.5"},
    {"save", "M2.5 4 Q2.5 2.5 4 2.5 L11 2.5 L13.5 5 L13.5 12 Q13.5 13.5 12 13.5 L4 13.5 Q2.5 13.5 2.5 12 Z "
             "M5 2.5 L5 5.8 L10 5.8 L10 2.5 M4.8 13.5 L4.8 9.5 L11.2 9.5 L11.2 13.5"},
    {"folder", "M2 4.5 Q2 3 3.5 3 L6 3 L7.8 5 L12.5 5 Q14 5 14 6.5 L14 11.5 Q14 13 12.5 13 L3.5 13 Q2 13 2 11.5 Z"},
    {"folder-open", "M2 12.5 L2 3.5 L6 3.5 L7.8 5.5 L12.2 5.5 L12.2 7.5 M2 12.5 L4.5 7.5 L14.4 7.5 L12 12.5 Z"},
    {"file", "M3.5 2 L9.5 2 L12.5 5 L12.5 14 L3.5 14 Z M9.5 2 L9.5 5 L12.5 5"},
    {"file-new", "M3.5 2 L9.5 2 L12.5 5 L12.5 14 L3.5 14 Z M9.5 2 L9.5 5 L12.5 5 M5.8 9.5 L10.2 9.5 M8 7.3 L8 11.7"},
    {"undo", "M5.5 3 L2.5 6 L5.5 9 M2.5 6 L10 6 C14.7 6 14.7 13 10 13 L7 13"},
    {"redo", "M10.5 3 L13.5 6 L10.5 9 M13.5 6 L6 6 C1.3 6 1.3 13 6 13 L9 13"},
    {"search", "O 7 7 4.5 M10.3 10.3 L14 14"},
    {"add", "M8 3 L8 13 M3 8 L13 8"},
    {"remove", "M3 8 L13 8"},
    {"close", "M4 4 L12 12 M12 4 L4 12"},
    {"delete", "M2.5 4.5 L13.5 4.5 M6 4.5 L6 2.5 L10 2.5 L10 4.5 M4 4.5 L4.8 13.5 L11.2 13.5 L12 4.5 "
               "M6.5 7 L6.8 11 M9.5 7 L9.2 11"},
    {"copy", "R 5.5 5.5 8 8 1.5 M10.5 3.5 Q10.5 2.5 9.5 2.5 L3.5 2.5 Q2.5 2.5 2.5 3.5 L2.5 9.5 Q2.5 10.5 3.5 10.5"},
    {"duplicate", "R 5.5 5.5 8 8 1.5 M10.5 3.5 Q10.5 2.5 9.5 2.5 L3.5 2.5 Q2.5 2.5 2.5 3.5 L2.5 9.5 Q2.5 10.5 3.5 10.5 "
                  "M9.5 7.5 L9.5 11.5 M7.5 9.5 L11.5 9.5"},
    {"paste", "M5.5 3 L3.5 3 L3.5 14 L12.5 14 L12.5 3 L10.5 3 R 5.8 2 4.4 2.6 0.8 M6 8 L10 8 M6 11 L10 11"},
    {"cut", "O 4 4.5 2 O 4 11.5 2 M5.8 5.6 L14 11.5 M5.8 10.4 L14 4.5"},
    {"settings", "G 8 8 6.6 5 8 O 8 8 2.2"},
    {"refresh", "A 8 8 5.2 20 320 M12.4 2 L12 4.7 L9.3 4.4"},
    {"check", "M3 8.5 L6.5 12 L13 4.5"},
    {"warning", "M8 2.5 L14.5 13.5 L1.5 13.5 Z M8 6.5 L8 9.5 D 8 11.6 0.9"},
    {"error", "O 8 8 6 M5.8 5.8 L10.2 10.2 M10.2 5.8 L5.8 10.2"},
    {"info", "O 8 8 6 M8 7.5 L8 11.2 D 8 5 0.9"},
    {"help", "O 8 8 6 M6.2 6.3 C6.2 4 9.8 4 9.8 6.3 C9.8 7.8 8 7.8 8 9.4 D 8 11.5 0.9"},
    {"eye", "M1.5 8 C5 2.5 11 2.5 14.5 8 C11 13.5 5 13.5 1.5 8 Z O 8 8 2"},
    {"eye-off", "M1.5 8 C5 2.5 11 2.5 14.5 8 C11 13.5 5 13.5 1.5 8 Z O 8 8 2 M3 13.5 L13 2.5"},
    {"lock", "R 3.5 7 9 7 1.5 M5.5 7 L5.5 5 C5.5 1.7 10.5 1.7 10.5 5 L10.5 7"},
    {"unlock", "R 3.5 7 9 7 1.5 M5.5 7 L5.5 5 C5.5 1.7 10.5 1.7 10.5 4.5"},
    {"chevron-right", "M6 3.5 L10.5 8 L6 12.5"},
    {"chevron-down", "M3.5 6 L8 10.5 L12.5 6"},
    {"chevron-up", "M3.5 10 L8 5.5 L12.5 10"},
    {"chevron-left", "M10 3.5 L5.5 8 L10 12.5"},
    {"image", "R 2 3 12 10 1.5 O 5.5 6.3 1.2 M2.5 12 L6.5 8.5 L9 11 L11 9 L13.8 11.6"},
    {"sound", "M2.5 6 L4.5 6 L8 3 L8 13 L4.5 10 L2.5 10 Z A 8 8 3 -45 45 A 8 8 5.8 -45 45"},
    {"model", "M8 1.8 L13.8 5 L13.8 11 L8 14.2 L2.2 11 L2.2 5 Z M2.2 5 L8 8.2 L13.8 5 M8 8.2 L8 14.2"},
    {"script", "M5.5 4.5 L2 8 L5.5 11.5 M10.5 4.5 L14 8 L10.5 11.5 M9.2 3 L6.8 13"},
    {"scene", "M8 1.5 L14.5 4.8 L8 8.1 L1.5 4.8 Z M1.5 8 L8 11.3 L14.5 8 M1.5 11.2 L8 14.5 L14.5 11.2"},
    {"camera", "R 1.5 4 9 8 1.5 M10.5 7 L14.5 4.5 L14.5 11.5 L10.5 9"},
    {"light", "M6 11.2 L6 10 C2.2 7.8 3 2 8 2 C13 2 13.8 7.8 10 10 L10 11.2 Z M6.5 13.8 L9.5 13.8"},
    {"entity", "O 8 8 5.5 D 8 8 1.8"},
    {"move", "M8 1.5 L8 14.5 M1.5 8 L14.5 8 M6 3.5 L8 1.5 L10 3.5 M6 12.5 L8 14.5 L10 12.5 M3.5 6 L1.5 8 L3.5 10 "
             "M12.5 6 L14.5 8 L12.5 10"},
    {"rotate", "A 8 8 5.5 -60 240 M2.6 2.5 L5.2 3.2 L4.5 5.9"},
    {"scale", "R 2 8 6 6 0.8 M7 9 L13.5 2.5 M9 2.5 L13.5 2.5 L13.5 7"},
    {"select", "M3.5 2.5 L13 7.2 L8.8 8.8 L7.2 13 Z"},
    {"grid", "R 2 2 12 12 1.5 M8 2 L8 14 M2 8 L14 8"},
    {"screenshot",
     "M2 5.5 L2 3.5 Q2 2 3.5 2 L5.5 2 M10.5 2 L12.5 2 Q14 2 14 3.5 L14 5.5 M14 10.5 L14 12.5 Q14 14 12.5 14 "
     "L10.5 14 M5.5 14 L3.5 14 Q2 14 2 12.5 L2 10.5 O 8 8 2.5"},
    {"export", "M8 10 L8 2 M5 5 L8 2 L11 5 M2.5 9.5 L2.5 13.5 L13.5 13.5 L13.5 9.5"},
    {"import", "M8 2 L8 10 M5 7 L8 10 L11 7 M2.5 9.5 L2.5 13.5 L13.5 13.5 L13.5 9.5"},
    {"link", "M6.2 9.8 L9.8 6.2 M7.2 4.6 L8.6 3.2 C10 1.8 11.8 1.8 13 3 C14.2 4.2 14.2 6 12.8 7.4 L11.4 8.8 "
             "M8.8 11.4 L7.4 12.8 C6 14.2 4.2 14.2 3 13 C1.8 11.8 1.8 10 3.2 8.6 L4.6 7.2"},
    {"pin", "M5 2 L11 2 M6 2 L6 6.8 L4 9.8 L12 9.8 L10 6.8 L10 2 M8 9.8 L8 14.5"},
    {"more", "D 3.5 8 1.3 D 8 8 1.3 D 12.5 8 1.3"},
    {"menu", "M2.5 4 L13.5 4 M2.5 8 L13.5 8 M2.5 12 L13.5 12"},
    {"filter", "M2 3 L14 3 L9.5 8.5 L9.5 13.5 L6.5 12 L6.5 8.5 Z"},
    {"console", "R 1.5 2.5 13 11 1.5 M4 5.5 L6.5 8 L4 10.5 M8 10.5 L12 10.5"},
    {"assistant", "M8 2 Q8.9 7.1 14 8 Q8.9 8.9 8 14 Q7.1 8.9 2 8 Q7.1 7.1 8 2 Z"},
}};
static_assert(!kIcons.back().name.empty(), "one outline per icon");

struct Segment {
    Vec2 a, b;
    float half;  // half the width of the line, in grid units
};

constexpr float kDegrees = 3.14159265358979323846f / 180.0f;

// The segments of an outline, in grid units.
std::vector<Segment> segments_of(const char* at, float half) {
    std::vector<Segment> out;
    Vec2 pen, start;
    const auto skip = [&] {
        while (*at == ' ') ++at;
    };
    const auto number = [&] {
        skip();
        const bool minus = *at == '-';
        if (minus) ++at;
        float v = 0;
        for (; *at >= '0' && *at <= '9'; ++at) v = v * 10 + float(*at - '0');
        if (*at == '.') {
            float unit = 0.1f;
            for (++at; *at >= '0' && *at <= '9'; ++at, unit *= 0.1f) v += unit * float(*at - '0');
        }
        return minus ? -v : v;
    };
    const auto point = [&] {
        const float x = number();
        const float y = number();
        return Vec2(x, y);
    };
    const auto line_to = [&](Vec2 p) {
        out.push_back({pen, p, half});
        pen = p;
    };
    const auto arc = [&](Vec2 c, float r, float from, float to) {
        const int n = std::max(2, int(std::ceil(std::fabs(to - from) / 10.0f)));
        for (int k = 0; k <= n; ++k) {
            const float a = (from + (to - from) * float(k) / float(n)) * kDegrees;
            const Vec2 p = c + Vec2(std::cos(a), std::sin(a)) * r;
            if (k == 0)
                pen = p;
            else
                line_to(p);
        }
    };
    for (skip(); *at; skip()) {
        const char command = *at++;
        if (command == 'M') {
            pen = start = point();
        } else if (command == 'L') {
            line_to(point());
        } else if (command == 'Z') {
            line_to(start);
        } else if (command == 'Q' || command == 'C') {
            const Vec2 p0 = pen;
            const Vec2 c1 = point();
            const Vec2 c2 = command == 'C' ? point() : c1;
            const Vec2 p3 = point();
            // A quadratic is the cubic with control points two thirds of the way to its own.
            const Vec2 a = command == 'C' ? c1 : p0 + (c1 - p0) * (2.0f / 3.0f);
            const Vec2 b = command == 'C' ? c2 : p3 + (c1 - p3) * (2.0f / 3.0f);
            for (int k = 1; k <= 16; ++k) {
                const float t = float(k) / 16.0f;
                const float u = 1 - t;
                line_to(p0 * (u * u * u) + a * (3 * u * u * t) + b * (3 * u * t * t) + p3 * (t * t * t));
            }
        } else if (command == 'A') {
            const Vec2 c = point();
            const float r = number();
            const float from = number();
            const float to = number();
            arc(c, r, from, to);
        } else if (command == 'O') {
            const Vec2 c = point();
            arc(c, number(), 0, 360);
        } else if (command == 'R') {
            const Vec2 p = point();
            const Vec2 s = point();
            const float r = number();
            arc({p.x + r, p.y + r}, r, 180, 270);
            line_to({p.x + s.x - r, p.y});
            const auto corner = [&](Vec2 c, float from) {
                for (int k = 1; k <= 6; ++k) {
                    const float a = (from + 15.0f * float(k)) * kDegrees;
                    line_to(c + Vec2(std::cos(a), std::sin(a)) * r);
                }
            };
            corner({p.x + s.x - r, p.y + r}, 270);
            line_to({p.x + s.x, p.y + s.y - r});
            corner({p.x + s.x - r, p.y + s.y - r}, 0);
            line_to({p.x + r, p.y + s.y});
            corner({p.x + r, p.y + s.y - r}, 90);
            line_to({p.x, p.y + r});
        } else if (command == 'D') {
            const Vec2 c = point();
            const float r = number();
            out.push_back({c, c, r});
        } else if (command == 'G') {
            const Vec2 c = point();
            const float outer = number();
            const float inner = number();
            const int teeth = int(number());
            for (int k = 0; k < teeth * 4; ++k) {
                // Two points on the outer circle, two on the inner one, around each tooth.
                const float step = 360.0f / float(teeth);
                const float offset[4] = {-0.17f, 0.17f, 0.33f, 0.67f};
                const float a = (float(k / 4) + offset[k % 4]) * step * kDegrees;
                const Vec2 p = c + Vec2(std::cos(a), std::sin(a)) * (k % 4 < 2 ? outer : inner);
                if (k == 0)
                    pen = start = p;
                else
                    line_to(p);
            }
            line_to(start);
        }
    }
    return out;
}

float distance_to(Vec2 p, const Segment& s) {
    const Vec2 d = s.b - s.a;
    const float len2 = d.x * d.x + d.y * d.y;
    const Vec2 v = p - s.a;
    const float t = len2 > 0 ? std::clamp((v.x * d.x + v.y * d.y) / len2, 0.0f, 1.0f) : 0.0f;
    const float x = v.x - d.x * t;
    const float y = v.y - d.y * t;
    return std::sqrt(x * x + y * y);
}

}  // namespace

std::string_view icon_name(Icon icon) {
    return std::size_t(icon) < kIconCount ? kIcons[std::size_t(icon)].name : std::string_view();
}

std::optional<Icon> icon_from_name(std::string_view name) {
    for (std::size_t i = 0; i < kIconCount; ++i)
        if (kIcons[i].name == name) return Icon(i);
    return std::nullopt;
}

std::vector<std::string> icon_names() {
    std::vector<std::string> out;
    for (const IconData& d : kIcons) out.emplace_back(d.name);
    return out;
}

std::vector<std::uint8_t> rasterize_icon(Icon icon, int pixels, float lineWidth) {
    const int size = std::clamp(pixels, 1, kMaxIconPixels);
    std::vector<std::uint8_t> out(std::size_t(size) * std::size_t(size), 0);
    if (std::size_t(icon) >= kIconCount) return out;
    const float width = std::isfinite(lineWidth) ? std::clamp(lineWidth, 0.25f, 4.0f) : 1.5f;
    const float scale = float(size) / 16.0f;
    for (const Segment& s : segments_of(kIcons[std::size_t(icon)].outline, width * 0.5f)) {
        Segment seg{s.a * scale, s.b * scale, s.half * scale};
        const float reach = seg.half + 1.0f;
        const auto first = [&](float v) { return std::clamp(int(std::floor(v - reach)), 0, size); };
        const auto last = [&](float v) { return std::clamp(int(std::ceil(v + reach)), 0, size); };
        for (int y = first(std::min(seg.a.y, seg.b.y)); y < last(std::max(seg.a.y, seg.b.y)); ++y) {
            for (int x = first(std::min(seg.a.x, seg.b.x)); x < last(std::max(seg.a.x, seg.b.x)); ++x) {
                const float d = distance_to({float(x) + 0.5f, float(y) + 0.5f}, seg);
                const float cover = std::clamp(seg.half + 0.5f - d, 0.0f, 1.0f);
                std::uint8_t& p = out[std::size_t(y) * std::size_t(size) + std::size_t(x)];
                p = std::max(p, std::uint8_t(cover * 255.0f + 0.5f));
            }
        }
    }
    return out;
}

namespace {
constexpr int kWhiteSize = 4;
}

IconAtlas::IconAtlas(float lineWidth, bool keepPixels)
    : lineWidth_(lineWidth), page_(keepPixels ? std::size_t(kPageSize) * std::size_t(kPageSize) * 4 : 0, 0) {
    clear();
}

void IconAtlas::queue(Cell cell) {
    if (!page_.empty()) {
        const std::size_t row = std::size_t(cell.width) * 4;
        for (int y = 0; y < cell.height; ++y)
            std::copy_n(cell.rgba.begin() + std::ptrdiff_t(std::size_t(y) * row), row,
                        page_.begin() +
                            std::ptrdiff_t((std::size_t(cell.y + y) * kPageSize + std::size_t(cell.x)) * 4));
    }
    pending_.push_back(std::move(cell));
}

void IconAtlas::clear() {
    std::fill(page_.begin(), page_.end(), std::uint8_t(0));
    pending_.clear();
    // The white square and the clear pixels around it that are inside the picture.
    Cell white{0, 0, kWhiteSize + 1, kWhiteSize + 1, {}};
    white.rgba.assign(std::size_t(white.width) * std::size_t(white.height) * 4, 0);
    for (int y = 0; y < kWhiteSize; ++y)
        std::fill_n(white.rgba.begin() + std::ptrdiff_t(y * white.width * 4), kWhiteSize * 4, std::uint8_t(255));
    queue(std::move(white));
    slots_.clear();
    shelfX_ = kWhiteSize + 1;
    shelfY_ = 0;
    shelfHeight_ = kWhiteSize;
    full_ = false;
}

WhiteTexel IconAtlas::white() const {
    const float centre = float(kWhiteSize / 2) / float(kPageSize);
    return {view_, centre, centre};
}

void IconAtlas::begin_frame() {
    if (full_) clear();
}

IconSlot IconAtlas::slot(Icon icon, int side) {
    if (std::size_t(icon) >= kIconCount || side <= 0) return {};
    const int size = std::min(side, kMaxIconPixels);
    const std::uint32_t key = std::uint32_t(icon) * 256u + std::uint32_t(size);
    const auto found = std::lower_bound(slots_.begin(), slots_.end(), key,
                                        [](const auto& entry, std::uint32_t k) { return entry.first < k; });
    if (found != slots_.end() && found->first == key) return found->second;

    if (shelfX_ + size > kPageSize) {
        shelfY_ += shelfHeight_ + 1;
        shelfX_ = 0;
        shelfHeight_ = 0;
    }
    if (shelfY_ + size > kPageSize) {
        full_ = true;
        return {};
    }
    const std::vector<std::uint8_t> coverage = rasterize_icon(icon, size, lineWidth_);
    // The icon with the clear pixel to its right and below, where those are inside the picture.
    Cell cell{shelfX_, shelfY_, std::min(size + 1, kPageSize - shelfX_), std::min(size + 1, kPageSize - shelfY_), {}};
    cell.rgba.assign(std::size_t(cell.width) * std::size_t(cell.height) * 4, 0);
    for (int y = 0; y < size; ++y) {
        std::uint8_t* row = cell.rgba.data() + std::size_t(y) * std::size_t(cell.width) * 4;
        for (int x = 0; x < size; ++x) {
            row[x * 4 + 0] = row[x * 4 + 1] = row[x * 4 + 2] = 255;
            row[x * 4 + 3] = coverage[std::size_t(y) * std::size_t(size) + std::size_t(x)];
        }
    }
    queue(std::move(cell));
    IconSlot made;
    const float unit = 1.0f / float(kPageSize);
    made.uv0 = {float(shelfX_) * unit, float(shelfY_) * unit};
    made.uv1 = {float(shelfX_ + size) * unit, float(shelfY_ + size) * unit};
    made.pixels = size;
    shelfX_ += size + 1;
    shelfHeight_ = std::max(shelfHeight_, size);
    slots_.insert(found, {key, made});
    return made;
}

void IconAtlas::draw(DrawList& list, Icon icon, const Rect& box, int size, const Color& color) {
    if (!list.visible(box)) return;
    const IconSlot s = slot(icon, size);
    if (!s.valid()) return;
    const float x = std::floor(box.x + (box.w - float(s.pixels)) * 0.5f + 0.5f);
    const float y = std::floor(box.y + (box.h - float(s.pixels)) * 0.5f + 0.5f);
    list.image(view_, {x, y, float(s.pixels), float(s.pixels)}, s.uv0, s.uv1, color);
}

bool IconAtlas::create(render::UiPainter& painter, std::string* error) {
    if (texture_.valid()) return true;
    texture_ = painter.make_updatable_texture(kPageSize, kPageSize, error);
    if (!texture_.valid()) return false;
    view_ = texture_.view;
    return true;
}

bool IconAtlas::flush(render::UiPainter& painter, std::string* error) {
    if (!texture_.valid()) return true;
    for (const Cell& cell : pending_)
        if (!painter.update_texture(texture_, cell.x, cell.y, cell.width, cell.height, cell.rgba.data(), 0, error))
            return false;
    pending_ = {};  // the memory too: a tool rasterizes its icons once
    return true;
}

void IconAtlas::release(render::UiPainter& painter) {
    painter.destroy_texture(texture_);
    device_lost();
}

void IconAtlas::device_lost() {
    texture_ = {};
    view_ = 0;
    clear();
}

}  // namespace fa::toolui
