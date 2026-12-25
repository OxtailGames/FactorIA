// The layout of a window's tree, in whole pixels of the device (docs/design/TOOLUI.md, "Layout"). The nodes are in the
// order of the declarations, a parent before its children, so a backwards pass measures every content and a forward
// pass places everything. Only what wraps is measured again at the width it got. Sizes are shared out with cumulative
// rounding, so no row or column drifts by a pixel.
#include <algorithm>
#include <cmath>

#include "fa/toolui/tree.h"

namespace fa::toolui {

namespace {

constexpr int kMaxPx = 1 << 20;  // of a size; positions saturate at a few times it

int saturate_px(long long v) { return int(std::clamp<long long>(v, 0, kMaxPx)); }

int size_px(float logical, float scale) {
    if (!std::isfinite(logical) || logical <= 0.0f) return 0;
    const float v = logical * scale;
    return v >= float(kMaxPx) ? kMaxPx : int(std::lround(v));
}

// -1 when the layout leaves it to the content.
int asked_px(float logical, float scale) {
    if (!std::isfinite(logical) || logical < 0.0f) return -1;
    return size_px(logical, scale);
}

bool scrolls_down(const Node& n) { return n.layout.scroll == ScrollAxis::Y || n.layout.scroll == ScrollAxis::Both; }

bool scrolls_sideways(const Node& n) { return n.layout.scroll == ScrollAxis::X || n.layout.scroll == ScrollAxis::Both; }

bool in_flow(const Node& n) { return n.shown && !n.overlay; }

int weight_of(float factor) {
    if (!std::isfinite(factor) || factor <= 0.0f) return 0;
    return int(std::lround(std::min(factor, 1000.0f) * 100.0f));
}

// One item of a row or column along it.
struct Item {
    NodeIndex node = 0;
    int base = 0, min = 0, max = kMaxPx;
    int grow = 0, shrink = 0;  // hundredths
    int size = 0;              // the result
};

// Gives the items `avail` pixels between them: the free ones go to the growing items by weight, the missing ones come out
// of the shrinking items by weight times size, none past its maximum or under its minimum. Exact to the pixel.
void share(std::vector<Item>& items, long long avail) {
    long long total = 0;
    for (Item& item : items) {
        item.size = item.base;
        total += item.base;
    }
    const long long free = avail - total;
    if (free == 0 || items.empty()) return;
    const bool growing = free > 0;
    struct Claim {
        std::size_t index;
        double cap, weight;
        double reach;  // how soon it gets to its limit
    };
    std::vector<Claim> claims;
    double weights = 0.0;
    for (std::size_t i = 0; i < items.size(); ++i) {
        const Item& item = items[i];
        const double cap = growing ? double(item.max - item.base) : double(item.base - item.min);
        const double weight = growing ? double(item.grow) : double(item.shrink) * double(item.base);
        if (cap <= 0.0 || weight <= 0.0) continue;
        claims.push_back({i, cap, weight, cap / weight});
        weights += weight;
    }
    if (claims.empty()) return;
    double left = double(growing ? free : -free);
    // The items that reach their limit first are given it; the others share what is left.
    std::stable_sort(claims.begin(), claims.end(), [](const Claim& a, const Claim& b) { return a.reach < b.reach; });
    std::size_t first = 0;
    for (; first < claims.size(); ++first) {
        const Claim& c = claims[first];
        if (!(c.cap * weights <= left * c.weight)) break;
        items[c.index].size += growing ? int(c.cap) : -int(c.cap);
        left -= c.cap;
        weights -= c.weight;
    }
    if (first == claims.size() || left <= 0.0) return;
    std::sort(claims.begin() + std::ptrdiff_t(first), claims.end(),
              [](const Claim& a, const Claim& b) { return a.index < b.index; });
    double cumulative = 0.0, given = 0.0;
    for (std::size_t k = first; k < claims.size(); ++k) {
        cumulative += claims[k].weight;
        const double upTo = k + 1 == claims.size() ? left : std::floor(left * cumulative / weights);
        const int part = int(upTo - given);
        given = upTo;
        items[claims[k].index].size += growing ? part : -part;
    }
}

struct Pass {
    Node* nodes;
    std::size_t count;
    const Theme& theme;
    float scale;
    render::UiTextCache& cache;
    const render::UiFont& font;

    int step(const std::optional<Space>& space) const { return space ? px(theme.space(*space), scale) : 0; }
    int pad_x(const Node& n) const { return step(n.layout.paddingX); }
    int pad_y(const Node& n) const { return step(n.layout.paddingY); }
    int gap(const Node& n) const { return step(n.layout.gap); }

    Align align_of(const Node& parent, const Node& child) const {
        const Align own = child.layout.alignSelf != Align::Auto ? child.layout.alignSelf : parent.layout.align;
        return own == Align::Auto ? Align::Stretch : own;
    }

    bool has_flow(NodeIndex i) const {
        for (NodeIndex c = nodes[i].firstChild; c != kNoNode; c = nodes[c].nextSibling)
            if (in_flow(nodes[c])) return true;
        return false;
    }

    // ---- Texts --------------------------------------------------------------------------------------------------------
    render::UiTextStyle text_style(const Node& n) const {
        render::UiTextStyle style;
        style.font = font;
        style.size = theme.font(n.look.font) * scale;
        style.bold = n.look.bold;
        style.tabularFigures = n.look.tabular;
        return style;
    }

    std::shared_ptr<const render::UiTextLayout> lay_text(const Node& n, int width, bool wrap) const {
        render::UiTextBox box;
        box.width = float(width);
        box.wrap = wrap;
        box.align = n.look.align;
        if (n.look.wrap) {
            box.elide = wrap ? n.look.elide : render::UiTextElide::None;
            box.maxLines = wrap ? n.look.maxLines : 0;
        } else {
            // With an elide the text is one line, newlines as spaces.
            box.elide = n.look.elide;
        }
        return cache.layout(n.text, text_style(n), box);
    }

    static int ceil_px(float v) { return saturate_px(static_cast<long long>(std::ceil(v - 1.0f / 64.0f))); }

    // ---- Measure, from the last node to the first ---------------------------------------------------------------------
    void measure() {
        for (std::size_t i = count; i-- > 0;) measure_node(NodeIndex(i));
    }

    void measure_node(NodeIndex i) {
        Node& n = nodes[i];
        Node::Metrics& m = n.metrics;
        m = {};
        m.end = i + 1;
        for (NodeIndex c = n.firstChild; c != kNoNode; c = nodes[c].nextSibling)
            m.end = std::max(m.end, nodes[c].metrics.end);
        if (!n.shown) return;

        long long width = 0, height = 0, minWidth = 0, minHeight = 0;
        bool byWidth = false;
        const bool row = n.layout.direction == Direction::Row;
        int flowing = 0;
        for (NodeIndex c = n.firstChild; c != kNoNode; c = nodes[c].nextSibling) {
            const Node& child = nodes[c];
            if (!in_flow(child)) continue;
            ++flowing;
            const Node::Metrics& cm = child.metrics;
            byWidth = byWidth || cm.heightByWidth;
            const int childMinWidth = child.layout.minWidth >= 0 ? cm.explicitMinWidth : cm.minWidth;
            const int childMinHeight = child.layout.minHeight >= 0 ? cm.explicitMinHeight : cm.minHeight;
            if (row) {
                width += cm.prefWidth;
                height = std::max<long long>(height, cm.prefHeight);
                minWidth = n.layout.wrap ? std::max<long long>(minWidth, childMinWidth) : minWidth + childMinWidth;
                minHeight = std::max<long long>(minHeight, childMinHeight);
            } else {
                width = std::max<long long>(width, cm.prefWidth);
                height += cm.prefHeight;
                minWidth = std::max<long long>(minWidth, childMinWidth);
                minHeight = n.layout.wrap ? std::max<long long>(minHeight, childMinHeight) : minHeight + childMinHeight;
            }
        }
        if (flowing > 0) {
            const long long gaps = static_cast<long long>(gap(n)) * (flowing - 1);
            (row ? width : height) += gaps;
            if (!n.layout.wrap) (row ? minWidth : minHeight) += gaps;
            byWidth = byWidth || (row && n.layout.wrap);
        } else if (!n.text.empty()) {
            const auto one = lay_text(n, 0, false);
            width = ceil_px(one->width());
            height = ceil_px(one->height());
            const long long em = static_cast<long long>(std::ceil(theme.font(n.look.font) * scale));
            minWidth = n.look.wrap                                 ? std::min(width, 4 * em)
                       : n.look.elide != render::UiTextElide::None ? std::min(width, 2 * em)
                                                                   : width;
            minHeight = height;
            byWidth = n.look.wrap;
        }
        const int padX = 2 * pad_x(n), padY = 2 * pad_y(n);
        width += padX;
        minWidth += padX;
        height += padY;
        minHeight += padY;
        const bool sideways = scrolls_sideways(n), down = scrolls_down(n);
        if (sideways) minWidth = 0;
        if (down) minHeight = 0;
        m.contentWidth = saturate_px(width);
        m.contentHeight = saturate_px(height);

        // A size that was asked for is kept: what gives way takes its size from its content. A scroll area is made to be
        // smaller than what it holds.
        const auto resolve = [&](float asked, float least, float most, bool scrolls, int content, int contentMin,
                                 int& pref, int& min, int& explicitMin, int& max) {
            const int fixed = asked_px(asked, scale);
            explicitMin = std::max(0, asked_px(least, scale));
            const int limit = asked_px(most, scale);
            max = std::max(limit < 0 ? kMaxPx : limit, explicitMin);  // a minimum wins over a maximum
            pref = std::clamp(fixed >= 0 ? fixed : content, explicitMin, max);
            min = scrolls ? 0 : fixed >= 0 ? pref : std::min(contentMin, pref);
        };
        resolve(n.layout.width, n.layout.minWidth, n.layout.maxWidth, sideways, m.contentWidth, saturate_px(minWidth),
                m.prefWidth, m.minWidth, m.explicitMinWidth, m.maxWidth);
        resolve(n.layout.height, n.layout.minHeight, n.layout.maxHeight, down, m.contentHeight, saturate_px(minHeight),
                m.prefHeight, m.minHeight, m.explicitMinHeight, m.maxHeight);
        m.heightByWidth = byWidth && asked_px(n.layout.height, scale) < 0;
    }

    // ---- Sizes that depend on the width -------------------------------------------------------------------------------
    int cross_width(const Node& parent, const Node& child, int available) const {
        const Node::Metrics& m = child.metrics;
        if (child.layout.width >= 0) return m.prefWidth;
        if (align_of(parent, child) == Align::Stretch) return std::clamp(available, m.explicitMinWidth, m.maxWidth);
        return std::clamp(std::min(m.prefWidth, available), m.explicitMinWidth, m.maxWidth);
    }

    // The items of a row, with their widths, or of a column, with their heights (`cross` is then the content width).
    Item item_of(const Node& parent, NodeIndex c, bool row, int cross) {
        const Node& child = nodes[c];
        const Node::Metrics& m = child.metrics;
        Item item;
        item.node = c;
        item.grow = weight_of(child.layout.grow);
        item.shrink = weight_of(child.layout.shrink);
        if (row) {
            item.base = m.prefWidth;
            item.min = child.layout.minWidth >= 0 ? m.explicitMinWidth : m.minWidth;
            item.max = m.maxWidth;
        } else {
            item.base = height_at(c, cross_width(parent, child, cross));
            item.min = child.layout.minHeight >= 0 ? m.explicitMinHeight : m.heightByWidth ? item.base : m.minHeight;
            item.max = m.maxHeight;
        }
        item.min = std::min(item.min, item.base);
        item.max = std::max(item.max, item.base);
        return item;
    }

    // The lines of a wrapping row or column (one line when it does not wrap).
    std::vector<std::vector<Item>> lines_of(NodeIndex i, int main, int cross) {
        const Node& n = nodes[i];
        const bool row = n.layout.direction == Direction::Row;
        std::vector<std::vector<Item>> lines(1);
        long long used = 0;
        for (NodeIndex c = n.firstChild; c != kNoNode; c = nodes[c].nextSibling) {
            if (!in_flow(nodes[c])) continue;
            const Item item = item_of(n, c, row, cross);
            const long long need = item.base + (lines.back().empty() ? 0 : gap(n));
            if (n.layout.wrap && !lines.back().empty() && used + need > main) {
                lines.emplace_back();
                used = item.base;
            } else {
                used += need;
            }
            lines.back().push_back(item);
        }
        return lines;
    }

    // The height of a node `width` pixels wide.
    int height_at(NodeIndex i, int width) {
        Node& n = nodes[i];
        Node::Metrics& m = n.metrics;
        if (!m.heightByWidth) return m.prefHeight;
        if (m.memoWidth == width) return m.memoHeight;
        const int inner = std::max(0, width - 2 * pad_x(n));
        const int height = std::clamp(saturate_px(static_cast<long long>(content_height(i, inner)) + 2 * pad_y(n)),
                                      m.explicitMinHeight, m.maxHeight);
        m.memoWidth = width;
        m.memoHeight = height;
        return height;
    }

    // The height of what a node holds, its content `width` pixels wide (without the padding).
    int content_height(NodeIndex i, int width) {
        const Node& n = nodes[i];
        if (!has_flow(i)) {
            if (n.text.empty()) return 0;
            if (!n.look.wrap || width <= 0) return std::max(0, n.metrics.contentHeight - 2 * pad_y(n));
            return ceil_px(lay_text(n, width, true)->height());
        }
        long long total = 0;
        if (n.layout.direction == Direction::Column) {
            int shown = 0;
            for (NodeIndex c = n.firstChild; c != kNoNode; c = nodes[c].nextSibling) {
                if (!in_flow(nodes[c])) continue;
                total += height_at(c, cross_width(n, nodes[c], width));
                ++shown;
            }
            total += static_cast<long long>(gap(n)) * std::max(0, shown - 1);
        } else {
            bool first = true;
            for (std::vector<Item>& line : lines_of(i, width, 0)) {
                if (line.empty()) continue;
                share(line, static_cast<long long>(width) - static_cast<long long>(gap(n)) * (int(line.size()) - 1));
                int tallest = 0;
                for (const Item& item : line) tallest = std::max(tallest, height_at(item.node, item.size));
                total += tallest + (first ? 0 : gap(n));
                first = false;
            }
        }
        return saturate_px(total);
    }

    // ---- Arrange ------------------------------------------------------------------------------------------------------
    static int shifted(long long v) { return int(std::clamp<long long>(v, -8LL * kMaxPx, 8LL * kMaxPx)); }

    // Places the children of `i` in its rect; `scrollAt` is the offset kept by a scroll area, in pixels, and is moved
    // back inside the content.
    void arrange(NodeIndex i, Vec2& scrollAt) {
        Node& n = nodes[i];
        const int rw = int(n.rect.w), rh = int(n.rect.h);
        if (!has_flow(i)) {
            text_at(n);
            if (n.layout.scroll != ScrollAxis::None) {
                n.contentSize = {n.rect.w, n.rect.h};
                scrollAt = {};
            }
            return;
        }
        long long x = static_cast<long long>(n.rect.x) + pad_x(n), y = static_cast<long long>(n.rect.y) + pad_y(n);
        int width = std::max(0, rw - 2 * pad_x(n)), height = std::max(0, rh - 2 * pad_y(n));
        if (n.layout.scroll != ScrollAxis::None) {
            const bool sideways = scrolls_sideways(n), down = scrolls_down(n);
            if (sideways) width = std::max(width, n.metrics.contentWidth - 2 * pad_x(n));
            if (down) height = std::max(height, content_height(i, width));
            const int allWidth = sideways ? width + 2 * pad_x(n) : rw;
            const int allHeight = down ? height + 2 * pad_y(n) : rh;
            n.contentSize = {float(allWidth), float(allHeight)};
            scrollAt.x = std::clamp(scrollAt.x, 0.0f, float(std::max(0, allWidth - rw)));
            scrollAt.y = std::clamp(scrollAt.y, 0.0f, float(std::max(0, allHeight - rh)));
            n.scroll = scrollAt;
            x -= static_cast<long long>(scrollAt.x);
            y -= static_cast<long long>(scrollAt.y);
        }

        const bool row = n.layout.direction == Direction::Row;
        const bool scrollsMain =
            n.layout.scroll == ScrollAxis::Both || n.layout.scroll == (row ? ScrollAxis::X : ScrollAxis::Y);
        int mainAvail = row ? width : height;
        const int crossAvail = row ? height : width;
        std::vector<std::vector<Item>> lines = lines_of(i, scrollsMain && !row ? kMaxPx : mainAvail, width);
        // A scroll area that scrolls along its items holds them all: it grows with them, never shrinks them.
        if (scrollsMain) {
            for (const std::vector<Item>& line : lines) {
                long long sum = static_cast<long long>(gap(n)) * std::max(0, int(line.size()) - 1);
                for (const Item& item : line) sum += item.base;
                mainAvail = std::max(mainAvail, saturate_px(sum));
            }
        }
        const Rect childClip = intersect(n.clip, n.rect);
        long long crossAt = 0;
        for (std::vector<Item>& line : lines) {
            if (line.empty()) continue;
            const int items = int(line.size());
            share(line, static_cast<long long>(mainAvail) - static_cast<long long>(gap(n)) * (items - 1));
            int lineCross = crossAvail;
            if (n.layout.wrap) {
                lineCross = 0;
                for (const Item& item : line) {
                    const Node& child = nodes[item.node];
                    lineCross = std::max(lineCross, row ? height_at(item.node, item.size) : child.metrics.prefWidth);
                }
            }
            long long used = static_cast<long long>(gap(n)) * (items - 1);
            for (const Item& item : line) used += item.size;
            const long long extra = std::max<long long>(0, mainAvail - used);
            long long at = 0;
            if (n.layout.justify == Justify::Center) at = extra / 2;
            if (n.layout.justify == Justify::End) at = extra;
            const bool between = n.layout.justify == Justify::SpaceBetween && items > 1;
            for (int k = 0; k < items; ++k) {
                const Item& item = line[std::size_t(k)];
                Node& child = nodes[item.node];
                const Align align = align_of(n, child);
                int across;
                if (!row) {
                    across = cross_width(n, child, lineCross);
                } else if (child.layout.height < 0 && align == Align::Stretch) {
                    across = std::clamp(lineCross, child.metrics.explicitMinHeight, child.metrics.maxHeight);
                } else {
                    across = height_at(item.node, item.size);
                    if (child.layout.height < 0)
                        across = std::max(std::min(across, lineCross), child.metrics.explicitMinHeight);
                }
                long long crossOffset = 0;
                if (align == Align::Center) crossOffset = std::max(0, lineCross - across) / 2;
                if (align == Align::End) crossOffset = std::max(0, lineCross - across);
                const long long spread = between ? extra * k / (items - 1) : 0;
                const long long mainPos = at + spread;
                const int cx = shifted(x + (row ? mainPos : crossAt + crossOffset));
                const int cy = shifted(y + (row ? crossAt + crossOffset : mainPos));
                child.rect = {float(cx), float(cy), float(row ? item.size : across), float(row ? across : item.size)};
                child.clip = childClip;
                at += item.size + gap(n);
            }
            crossAt += lineCross + gap(n);
        }
    }

    static Rect intersect(const Rect& a, const Rect& b) {
        const float x0 = std::max(a.x, b.x), y0 = std::max(a.y, b.y);
        const float x1 = std::min(a.x + a.w, b.x + b.w), y1 = std::min(a.y + a.h, b.y + b.h);
        if (x1 <= x0 || y1 <= y0) return {x0, y0, 0.0f, 0.0f};
        return {x0, y0, x1 - x0, y1 - y0};
    }

    // The text of a leaf at the width it got.
    void text_at(Node& n) const {
        n.textLayout.reset();
        if (n.text.empty()) return;
        const int width = int(n.rect.w) - 2 * pad_x(n);
        if (width <= 0) return;
        const bool narrow = width < n.metrics.contentWidth - 2 * pad_x(n);
        if (n.look.wrap)
            n.textLayout = lay_text(n, width, true);
        else if (narrow || n.look.align != render::UiTextAlign::Start)
            n.textLayout = lay_text(n, width, false);
        else
            n.textLayout = lay_text(n, 0, false);
    }
};

}  // namespace

bool Node::visible() const {
    return shown && rect.w > 0 && rect.h > 0 && clip.w > 0 && clip.h > 0 && rect.overlaps(clip);
}

void Ui::lay_out() {
    Pass pass{nodes_.data(), count_, theme_, scale_, cache_, font_};
    pass.measure();

    const float windowWidth = float(frame_.width), windowHeight = float(frame_.height);
    const Rect all{0.0f, 0.0f, windowWidth, windowHeight};
    nodes_[0].rect = all;
    nodes_[0].clip = all;

    std::vector<NodeIndex> overlays;
    std::uint32_t order = 0;
    // Places a subtree (the content, or one overlay), leaving the overlays inside it for later.
    const auto place = [&](NodeIndex from) {
        const NodeIndex to = nodes_[from].metrics.end;
        for (NodeIndex i = from; i < to;) {
            Node& n = nodes_[i];
            if (!n.shown || (n.overlay && i != from)) {
                if (n.shown) overlays.push_back(i);
                i = n.metrics.end;
                continue;
            }
            n.order = order++;
            if (n.visible()) paint_.push_back(i);
            if (n.layout.scroll != ScrollAxis::None) {
                Entry& entry = *entries_[i];
                Vec2 at{float(size_px(entry.scroll.x, scale_)), float(size_px(entry.scroll.y, scale_))};
                const Vec2 asked = at;
                pass.arrange(i, at);
                // Only a clamp writes back: a change of scale alone leaves the offset as it was.
                if (at.x != asked.x) entry.scroll.x = at.x / scale_;
                if (at.y != asked.y) entry.scroll.y = at.y / scale_;
            } else {
                Vec2 none{};
                pass.arrange(i, none);
            }
            ++i;
        }
    };
    place(0);

    for (std::size_t q = 0; q < overlays.size(); ++q) {  // grows while it runs
        const NodeIndex i = overlays[q];
        Node& n = nodes_[i];
        const Overlay& where = *n.overlay;
        Rect anchor = nodes_[n.parent].rect;
        if (where.rect) {
            anchor = *where.rect;
            const auto sane = [](float v) { return std::isfinite(v) ? std::clamp(std::round(v), -1e6f, 1e6f) : 0.0f; };
            anchor = {sane(anchor.x), sane(anchor.y), std::max(0.0f, sane(anchor.w)), std::max(0.0f, sane(anchor.h))};
        } else if (!where.anchor.empty()) {
            const Node* target = find(where.anchor);
            if (!target) target = find(window_ + "/" + where.anchor);
            // Not placed yet: itself, something inside it or an overlay that comes after it.
            if (!target || !target->shown || target->order == kNotPainted) {
                add_error(std::string(n.id), {},
                          "the overlay is anchored to '" + where.anchor + "', which has no place on screen yet",
                          "Anchor it to the id of a node that is declared and shown, in the content or in an overlay "
                          "before this one, or leave the anchor empty (the parent).");
                for (NodeIndex k = i; k < n.metrics.end; ++k) nodes_[k].shown = false;
                continue;
            }
            anchor = target->rect;
        }
        const Node::Metrics& m = n.metrics;
        const int screenWidth = frame_.width, screenHeight = frame_.height;
        const int gapPx = pass.step(where.offset);
        int width = m.prefWidth;
        if (where.matchWidth) width = std::clamp(std::max(width, int(anchor.w)), m.explicitMinWidth, m.maxWidth);
        width = std::min(width, screenWidth);
        // What can shrink to the room there is: a scroll area, itself or among its children.
        bool shrinksDown = scrolls_down(n), shrinksSideways = scrolls_sideways(n);
        for (NodeIndex c = n.firstChild; c != kNoNode; c = nodes_[c].nextSibling) {
            shrinksDown = shrinksDown || scrolls_down(nodes_[c]);
            shrinksSideways = shrinksSideways || scrolls_sideways(nodes_[c]);
        }
        int height = std::min(pass.height_at(i, width), screenHeight);
        const int ax = int(anchor.x), ay = int(anchor.y), aw = int(anchor.w), ah = int(anchor.h);
        const auto along = [&](int start, int length, int size) {
            if (where.align == Align::Center) return start + (length - size) / 2;
            if (where.align == Align::End) return start + length - size;
            return start;
        };
        Side side = where.side;
        int x = 0, y = 0;
        if (side == Side::Below || side == Side::Above) {
            const int below = screenHeight - (ay + ah + gapPx), above = ay - gapPx;
            if (side == Side::Below && height > below && above > below) side = Side::Above;
            if (side == Side::Above && height > above && below > above) side = Side::Below;
            const int room = side == Side::Below ? below : above;
            if (shrinksDown && room > 0) height = std::min(height, room);
            x = along(ax, aw, width);
            y = side == Side::Below ? ay + ah + gapPx : ay - gapPx - height;
        } else if (side == Side::Right || side == Side::Left) {
            const int right = screenWidth - (ax + aw + gapPx), left = ax - gapPx;
            if (side == Side::Right && width > right && left > right) side = Side::Left;
            if (side == Side::Left && width > left && right > left) side = Side::Right;
            const int room = side == Side::Right ? right : left;
            if (shrinksSideways && room > 0) width = std::min(width, room);
            height = std::min(pass.height_at(i, width), screenHeight);
            x = side == Side::Right ? ax + aw + gapPx : ax - gapPx - width;
            y = along(ay, ah, height);
        } else {
            x = ax + (aw - width) / 2;
            y = ay + (ah - height) / 2;
        }
        x = std::clamp(x, 0, std::max(0, screenWidth - width));
        y = std::clamp(y, 0, std::max(0, screenHeight - height));
        n.rect = {float(x), float(y), float(width), float(height)};
        n.clip = all;
        place(i);
    }
}

}  // namespace fa::toolui
