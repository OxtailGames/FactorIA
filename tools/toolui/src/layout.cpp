// The layout of a window's tree, in whole pixels of the device (docs/design/TOOLUI.md, "Layout"). The nodes are in the
// order of the declarations, a parent before its children, so a backwards pass measures every content and a forward
// pass places everything. Only what wraps is measured again at the width it got. Sizes are shared out with cumulative
// rounding, so no row or column drifts by a pixel.
#include <algorithm>
#include <cmath>
#include <span>

#include "fa/toolui/tree.h"

namespace fa::toolui {

// Working memory kept from build to build, so that rows and columns do not allocate at every one.
struct LayoutScratch {
    // One item of a row or column along it.
    struct Item {
        NodeIndex node = 0;
        int base = 0, min = 0, max = 1 << 20;
        int grow = 0, shrink = 0;  // hundredths
        int size = 0;              // the result
        bool first = false;        // it starts a line
        int cross = 0;             // of the first item of a line: the size of the line across
    };
    struct Claim {
        std::size_t index;
        double cap, weight;
        double reach;  // how soon it gets to its limit
    };
    std::vector<Item> items;  // a stack: the lines of the containers being worked on
    std::vector<Claim> claims;
    std::vector<NodeIndex> overlays;
    std::vector<NodeIndex> tooltips;  // placed, and so painted, after every other overlay
    std::vector<NodeIndex> dialogs, held;
};

namespace {

using Item = LayoutScratch::Item;
using Claim = LayoutScratch::Claim;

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

bool in_flow(const Node& n) { return n.shown && !n.overlay && !n.placedAt; }

int weight_of(float factor) {
    if (!std::isfinite(factor) || factor <= 0.0f) return 0;
    return int(std::lround(std::min(factor, 1000.0f) * 100.0f));
}

// Gives the items `avail` pixels between them: the free ones go to the growing items by weight, the missing ones come out
// of the shrinking items by weight times size, none past its maximum or under its minimum. Exact to the pixel.
void share(std::span<Item> items, long long avail, std::vector<Claim>& claims) {
    long long total = 0;
    for (Item& item : items) {
        item.size = item.base;
        total += item.base;
    }
    const long long free = avail - total;
    if (free == 0 || items.empty()) return;
    const bool growing = free > 0;
    claims.clear();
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
    std::sort(claims.begin(), claims.end(), [](const Claim& a, const Claim& b) {
        return a.reach < b.reach || (!(b.reach < a.reach) && a.index < b.index);
    });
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
    LayoutScratch& scratch;

    float scale_of(const Node& n) const { return scale * n.zoom; }
    int step(const Node& n, const std::optional<Space>& space) const {
        return space ? px(theme.space(*space), scale_of(n)) : 0;
    }
    int pad_x(const Node& n) const { return step(n, n.layout.paddingX); }
    int pad_y(const Node& n) const { return step(n, n.layout.paddingY); }
    int gap(const Node& n) const { return step(n, n.layout.gap); }

    Align align_of(const Node& parent, const Node& child) const {
        const Align own = child.layout.alignSelf != Align::Auto ? child.layout.alignSelf : parent.layout.align;
        return own == Align::Auto ? Align::Stretch : own;
    }

    bool has_flow(NodeIndex i) const {
        for (NodeIndex c = nodes[i].firstChild; c != kNoNode; c = nodes[c].nextSibling)
            if (in_flow(nodes[c])) return true;
        return false;
    }

    bool scrolls_within_sideways(NodeIndex i) const {
        for (NodeIndex k = i; k < nodes[i].metrics.end; ++k)
            if (nodes[k].shown && scrolls_sideways(nodes[k])) return true;
        return false;
    }

    // ---- Texts --------------------------------------------------------------------------------------------------------
    render::UiTextStyle text_style(const Node& n) const {
        render::UiTextStyle style;
        style.font = font;
        style.size = theme.font(n.look.font) * scale_of(n);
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

    // Never under the size: a text given less than it takes would wrap or be cut.
    static int ceil_px(float v) { return saturate_px(static_cast<long long>(std::ceil(v))); }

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
            const long long em = static_cast<long long>(std::ceil(theme.font(n.look.font) * scale_of(n)));
            minWidth = n.look.wrap                                 ? std::min(width, 4 * em)
                       : n.look.elide != render::UiTextElide::None ? std::min(width, 2 * em)
                                                                   : width;
            minHeight = height;
            byWidth = n.look.wrap;
        }
        // With a height of its own a wrapping column knows where it breaks: it is as wide as all its columns.
        if (!row && n.layout.wrap && flowing > 0 && !scrolls_down(n)) {
            const int columns = columns_width(n);
            if (columns >= 0) width = minWidth = columns;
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
            const int fixed = asked_px(asked, scale_of(n));
            explicitMin = std::max(0, asked_px(least, scale_of(n)));
            const int limit = asked_px(most, scale_of(n));
            max = std::max(limit < 0 ? kMaxPx : limit, explicitMin);  // a minimum wins over a maximum
            pref = std::clamp(fixed >= 0 ? fixed : content, explicitMin, max);
            min = scrolls ? 0 : fixed >= 0 ? pref : std::min(contentMin, pref);
        };
        resolve(n.layout.width, n.layout.minWidth, n.layout.maxWidth, sideways, m.contentWidth, saturate_px(minWidth),
                m.prefWidth, m.minWidth, m.explicitMinWidth, m.maxWidth);
        resolve(n.layout.height, n.layout.minHeight, n.layout.maxHeight, down, m.contentHeight, saturate_px(minHeight),
                m.prefHeight, m.minHeight, m.explicitMinHeight, m.maxHeight);
        m.heightByWidth = byWidth && asked_px(n.layout.height, scale_of(n)) < 0;
    }

    // -1 when neither its height nor a maximum says how tall it is.
    int columns_width(const Node& n) {
        const int fixed = asked_px(n.layout.height, scale_of(n)), most = asked_px(n.layout.maxHeight, scale_of(n));
        int tall = fixed >= 0 && most >= 0 ? std::min(fixed, most) : std::max(fixed, most);
        if (tall < 0) return -1;
        tall = std::max(tall, asked_px(n.layout.minHeight, scale_of(n)));
        const long long room = std::max(0, tall - 2 * pad_y(n));
        long long before = 0, used = 0;
        int widest = 0;
        bool first = true;
        for (NodeIndex c = n.firstChild; c != kNoNode; c = nodes[c].nextSibling) {
            if (!in_flow(nodes[c])) continue;
            const Node::Metrics& m = nodes[c].metrics;
            const int high = height_at(c, m.prefWidth);  // a text with a maximum width takes several lines
            if (!first && used + gap(n) + high > room) {
                before += static_cast<long long>(widest) + gap(n);
                widest = 0;
                first = true;
            }
            used = first ? high : used + gap(n) + high;
            widest = std::max(widest, m.prefWidth);
            first = false;
        }
        return saturate_px(before + widest);
    }

    // ---- Sizes that depend on the width -------------------------------------------------------------------------------
    int cross_width(const Node& parent, const Node& child, int available) const {
        const Node::Metrics& m = child.metrics;
        // A width asked for with a smaller minimum gives way across as it does along a row, instead of being cut.
        if (child.layout.width >= 0 && child.layout.minWidth < 0) return m.prefWidth;
        if (child.layout.width >= 0)
            return std::clamp(std::min(m.prefWidth, available), m.explicitMinWidth, m.maxWidth);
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
            item.min = min_height_at(c, cross_width(parent, child, cross));
            item.max = m.maxHeight;
        }
        item.min = std::min(item.min, item.base);
        item.max = std::max(item.max, item.base);
        return item;
    }

    // Pushes the items of the flow of `i` on the scratch stack, in lines: one unless it wraps. The caller pops them.
    void push_lines(NodeIndex i, int main, int cross) {
        const Node& n = nodes[i];
        const bool row = n.layout.direction == Direction::Row;
        const std::size_t from = scratch.items.size();
        long long used = 0;
        for (NodeIndex c = n.firstChild; c != kNoNode; c = nodes[c].nextSibling) {
            if (!in_flow(nodes[c])) continue;
            Item item = item_of(n, c, row, cross);  // uses the stack above, and leaves it as it was
            item.first = scratch.items.size() == from || (n.layout.wrap && used + gap(n) + item.base > main);
            used = item.first ? item.base : used + gap(n) + item.base;
            scratch.items.push_back(item);
        }
    }

    // The items are read by index, and copied before anything that may push more: the stack moves when it grows.
    std::size_t line_end(std::size_t from, std::size_t to) const {
        std::size_t end = from + 1;
        while (end < to && !scratch.items[end].first) ++end;
        return end;
    }

    void share_line(const Node& n, std::size_t from, std::size_t to, long long avail) {
        share(std::span<Item>(scratch.items).subspan(from, to - from),
              avail - static_cast<long long>(gap(n)) * (static_cast<long long>(to - from) - 1), scratch.claims);
    }

    // The height of a node `width` pixels wide.
    int height_at(NodeIndex i, int width) {
        Node& n = nodes[i];
        Node::Metrics& m = n.metrics;
        if (!m.heightByWidth) return m.prefHeight;
        if (m.memoWidth == width) return m.memoHeight;
        const int inner = std::max(0, width - 2 * pad_x(n));
        const int height =
            std::clamp(saturate_px(static_cast<long long>(content_height(i, inner, false)) + 2 * pad_y(n)),
                       m.explicitMinHeight, m.maxHeight);
        m.memoWidth = width;
        m.memoHeight = height;
        return height;
    }

    // The smallest height of a node `width` pixels wide: a scroll area gives up all it holds, and what holds others
    // gives up what they do. Kept by node and width, so a build works it out once.
    int min_height_at(NodeIndex i, int width) {
        Node& n = nodes[i];
        Node::Metrics& m = n.metrics;
        if (n.layout.minHeight >= 0) return m.explicitMinHeight;
        if (!m.heightByWidth) return m.minHeight;
        if (scrolls_down(n)) return 0;
        if (m.leastWidth == width) return m.leastHeight;
        int least = height_at(i, width);
        if (has_flow(i)) {
            const int inner = std::max(0, width - 2 * pad_x(n));
            const long long held = static_cast<long long>(content_height(i, inner, true)) + 2 * pad_y(n);
            least = std::min(least, saturate_px(held));
        }
        m.leastWidth = width;
        m.leastHeight = least;
        return least;
    }

    // The height of what a node holds, its content `width` pixels wide (without the padding); with `least`, everything
    // in it at its smallest.
    int content_height(NodeIndex i, int width, bool least) {
        const Node& n = nodes[i];
        if (!has_flow(i)) {
            if (n.text.empty()) return 0;
            if (!n.look.wrap || width <= 0) return std::max(0, n.metrics.contentHeight - 2 * pad_y(n));
            return ceil_px(lay_text(n, width, true)->height());
        }
        const auto of = [&](NodeIndex c, int w) { return least ? min_height_at(c, w) : height_at(c, w); };
        long long total = 0;
        if (n.layout.direction == Direction::Column) {
            int shown = 0;
            for (NodeIndex c = n.firstChild; c != kNoNode; c = nodes[c].nextSibling) {
                if (!in_flow(nodes[c])) continue;
                const int height = of(c, cross_width(n, nodes[c], width));
                // At its smallest a wrapping column is one column for each child: as tall as the tallest.
                total = least && n.layout.wrap ? std::max<long long>(total, height) : total + height;
                ++shown;
            }
            if (!(least && n.layout.wrap)) total += static_cast<long long>(gap(n)) * std::max(0, shown - 1);
        } else {
            const std::size_t from = scratch.items.size();
            push_lines(i, width, 0);
            const std::size_t to = scratch.items.size();
            for (std::size_t a = from; a < to;) {
                const std::size_t b = line_end(a, to);
                share_line(n, a, b, width);
                int tallest = 0;
                for (std::size_t k = a; k < b; ++k) {
                    const Item item = scratch.items[k];
                    tallest = std::max(tallest, of(item.node, item.size));
                }
                total += tallest + (a == from ? 0 : gap(n));
                a = b;
            }
            scratch.items.resize(from);
        }
        return saturate_px(total);
    }

    // The lines of a wrapping row that has less height than they take give it up like the items of a column.
    void squeeze_lines(const Node& n, std::size_t from, std::size_t to, int avail) {
        long long taken = -static_cast<long long>(gap(n));
        for (std::size_t a = from; a < to; a = line_end(a, to)) taken += scratch.items[a].cross + gap(n);
        if (taken <= avail) return;
        for (std::size_t a = from; a < to;) {
            const std::size_t b = line_end(a, to);
            Item line;
            line.base = line.max = scratch.items[a].cross;
            line.shrink = 100;
            for (std::size_t k = a; k < b; ++k) {
                const Item item = scratch.items[k];
                line.min = std::max(line.min, min_height_at(item.node, item.size));
                // One that does not shrink keeps the height of its content, and with it its line.
                if (item.shrink == 0) line.min = std::max(line.min, height_at(item.node, item.size));
            }
            line.min = std::min(line.min, line.base);
            scratch.items.push_back(line);
            a = b;
        }
        share_line(n, to, scratch.items.size(), avail);
        std::size_t at = to;
        for (std::size_t a = from; a < to; a = line_end(a, to)) scratch.items[a].cross = scratch.items[at++].size;
        scratch.items.resize(to);
    }

    // ---- Arrange ------------------------------------------------------------------------------------------------------
    static int shifted(long long v) { return int(std::clamp<long long>(v, -8LL * kMaxPx, 8LL * kMaxPx)); }

    // Places the children of `i` in its rect; `scrollAt` is the offset kept by a scroll area, in pixels, and is moved
    // back inside the content.
    void arrange(NodeIndex i, Vec2& scrollAt) {
        arrange_flow(i, scrollAt);
        arrange_placed(nodes[i]);
    }

    // The placed children: where they say, as large as they ask to be.
    void arrange_placed(Node& n) {
        const auto sane = [](float v) { return std::isfinite(v) ? std::clamp(std::round(v), -1e7f, 1e7f) : 0.0f; };
        for (NodeIndex c = n.firstChild; c != kNoNode; c = nodes[c].nextSibling) {
            Node& child = nodes[c];
            if (!child.shown || !child.placedAt || child.overlay) continue;
            const int width = child.metrics.prefWidth;
            const int height = height_at(c, width);
            child.rect = {n.rect.x + sane(child.placedAt->x), n.rect.y + sane(child.placedAt->y), float(width),
                          float(height)};
            child.clip = intersect(n.clip, n.rect);
        }
    }

    void arrange_flow(NodeIndex i, Vec2& scrollAt) {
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
            if (down) height = std::max(height, content_height(i, width, false));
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
        const std::size_t from = scratch.items.size();
        push_lines(i, scrollsMain && !row ? kMaxPx : mainAvail, width);
        const std::size_t to = scratch.items.size();
        // A scroll area that scrolls along its items holds them all: it grows with them, never shrinks them.
        if (scrollsMain) {
            for (std::size_t a = from; a < to;) {
                const std::size_t b = line_end(a, to);
                long long sum = static_cast<long long>(gap(n)) * (static_cast<long long>(b - a) - 1);
                for (std::size_t k = a; k < b; ++k) sum += scratch.items[k].base;
                mainAvail = std::max(mainAvail, saturate_px(sum));
                a = b;
            }
        }
        // The sizes along each line, then the size of each line across.
        for (std::size_t a = from; a < to;) {
            const std::size_t b = line_end(a, to);
            share_line(n, a, b, mainAvail);
            int lineCross = crossAvail;
            if (n.layout.wrap) {
                lineCross = 0;
                for (std::size_t k = a; k < b; ++k) {
                    const Item item = scratch.items[k];
                    const Node& child = nodes[item.node];
                    lineCross = std::max(lineCross, row ? height_at(item.node, item.size) : child.metrics.prefWidth);
                }
            }
            scratch.items[a].cross = lineCross;
            a = b;
        }
        if (row && n.layout.wrap) squeeze_lines(n, from, to, crossAvail);
        const Rect childClip = intersect(n.clip, n.rect);
        long long crossAt = 0;
        for (std::size_t a = from; a < to;) {
            const std::size_t b = line_end(a, to);
            const int items = int(b - a);
            const int lineCross = scratch.items[a].cross;
            long long used = static_cast<long long>(gap(n)) * (items - 1);
            for (std::size_t k = a; k < b; ++k) used += scratch.items[k].size;
            const long long extra = std::max<long long>(0, mainAvail - used);
            long long at = 0;
            if (n.layout.justify == Justify::Center) at = extra / 2;
            if (n.layout.justify == Justify::End) at = extra;
            const bool between = n.layout.justify == Justify::SpaceBetween && items > 1;
            for (int k = 0; k < items; ++k) {
                const Item item = scratch.items[a + std::size_t(k)];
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
            a = b;
        }
        scratch.items.resize(from);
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
    if (!scratch_) scratch_ = std::make_shared<LayoutScratch>();
    Pass pass{nodes_.data(), count_, theme_, scale_, cache_, font_, *scratch_};
    pass.measure();

    const float windowWidth = float(frame_.width), windowHeight = float(frame_.height);
    const Rect all{0.0f, 0.0f, windowWidth, windowHeight};
    nodes_[0].rect = all;
    nodes_[0].clip = all;

    std::vector<NodeIndex>& overlays = scratch_->overlays;
    overlays.clear();
    std::vector<NodeIndex>& tooltips = scratch_->tooltips;
    tooltips.clear();
    std::vector<NodeIndex>& dialogs = scratch_->dialogs;
    dialogs.clear();
    std::vector<NodeIndex>& held = scratch_->held;
    held.clear();
    std::uint32_t order = 0;
    // Places a subtree (the content, or one overlay), leaving the overlays inside it for later.
    const auto place = [&](NodeIndex from) {
        const NodeIndex to = nodes_[from].metrics.end;
        for (NodeIndex i = from; i < to;) {
            Node& n = nodes_[i];
            if (!n.shown || (n.overlay && i != from)) {
                if (n.shown)
                    (n.role == Role::Tooltip ? tooltips : n.role == Role::Dialog ? dialogs : overlays).push_back(i);
                i = n.metrics.end;
                continue;
            }
            n.order = order++;
            if (n.visible()) paint_.push_back(i);
            if (n.layout.scroll != ScrollAxis::None) {
                Entry& entry = *entries_[i];
                const float scale = scale_ * n.zoom;
                Vec2 at{float(size_px(entry.scroll.x, scale)), float(size_px(entry.scroll.y, scale))};
                const Vec2 asked = at;
                pass.arrange(i, at);
                // Only a clamp writes back: a change of scale alone leaves the offset as it was.
                if (at.x != asked.x) entry.scroll.x = at.x / scale;
                if (at.y != asked.y) entry.scroll.y = at.y / scale;
            } else {
                Vec2 none{};
                pass.arrange(i, none);
            }
            ++i;
        }
    };
    place(0);

    // The queue grows while it runs: the overlays nested in one follow those declared beside it. A dialog waits until
    // all that is open before it is placed, nested ones included, so it lies over them; one that is anchored to
    // something in a dialog waits for it. A tooltip waits until the end, so that it can explain anything.
    std::size_t nextDialog = 0;
    for (std::size_t q = 0;; ++q) {
        if (q == overlays.size()) {
            if (nextDialog < dialogs.size()) {
                overlays.push_back(dialogs[nextDialog++]);
                overlays.insert(overlays.end(), held.begin(), held.end());
                held.clear();
            } else {
                if (tooltips.empty()) break;
                overlays.insert(overlays.end(), tooltips.begin(), tooltips.end());
                tooltips.clear();
            }
        }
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
            if (!target) target = find(std::string(nodes_[0].id) + "/" + where.anchor);
            // Not placed yet: itself, something inside it or an overlay that comes after it.
            if (target && target->shown && target->order == kNotPainted && nextDialog < dialogs.size()) {
                bool inDialog = false;
                for (NodeIndex p = NodeIndex(target - nodes_.data()); p != 0 && p != kNoNode; p = nodes_[p].parent)
                    inDialog = inDialog || nodes_[p].role == Role::Dialog;
                if (inDialog) {
                    held.push_back(i);
                    continue;
                }
            }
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
        const int gapPx = pass.step(n, where.offset);
        int width = m.prefWidth;
        if (where.matchWidth) width = std::clamp(std::max(width, int(anchor.w)), m.explicitMinWidth, m.maxWidth);
        width = std::min(width, screenWidth);
        int height = std::min(pass.height_at(i, width), screenHeight);
        const int ax = int(anchor.x), ay = int(anchor.y), aw = int(anchor.w), ah = int(anchor.h);
        const auto along = [&](int start, int length, int size) {
            if (where.align == Align::Center) return start + (length - size) / 2;
            if (where.align == Align::End) return start + length - size;
            return start;
        };
        Side side = where.side;
        int x = 0, y = 0;
        // A panel that scrolls keeps room for a few controls, over its anchor when there is no other place.
        const int controls = size_px(theme_.size(Size::Control) * 4.0f, scale_);
        const auto least = [&](int natural) {
            return n.layout.scroll == ScrollAxis::None ? 0 : std::min({natural, controls, screenHeight});
        };
        if (where.inside && (side == Side::Right || side == Side::Left)) {
            width = std::min(width, aw);
            height = std::min(ah, screenHeight);
            x = side == Side::Right ? ax + aw - width : ax;
            y = ay;
        } else if (where.inside && side != Side::Center) {
            width = std::min(aw, screenWidth);
            height = std::min(height, ah);
            x = ax;
            y = side == Side::Below ? ay + ah - height : ay;
        } else if (side == Side::Below || side == Side::Above) {
            const int below = screenHeight - (ay + ah + gapPx), above = ay - gapPx;
            if (side == Side::Below && height > below && above > below) side = Side::Above;
            if (side == Side::Above && height > above && below > above) side = Side::Below;
            const int room = side == Side::Below ? below : above;
            // It gives up what a scroll area inside it can, however deep, and never goes under its smallest.
            if (room > 0)
                height = std::max(
                    {std::min(height, room), std::min(pass.min_height_at(i, width), screenHeight), least(height)});
            x = along(ax, aw, width);
            y = side == Side::Below ? ay + ah + gapPx : ay - gapPx - height;
        } else if (side == Side::Right || side == Side::Left) {
            const int right = screenWidth - (ax + aw + gapPx), left = ax - gapPx;
            if (side == Side::Right && width > right && left > right) side = Side::Left;
            if (side == Side::Left && width > left && right > left) side = Side::Right;
            const int room = side == Side::Right ? right : left;
            if (room > 0 && pass.scrolls_within_sideways(i)) {
                const int narrowest = n.layout.minWidth >= 0 ? m.explicitMinWidth : m.minWidth;
                width = std::max(std::min(width, room), std::min(narrowest, screenWidth));
            }
            height = std::min(pass.height_at(i, width), screenHeight);
            x = side == Side::Right ? ax + aw + gapPx : ax - gapPx - width;
            y = along(ay, ah, height);
        } else {
            x = ax + (aw - width) / 2;
            y = ay + (ah - height) / 2;
        }
        x = std::clamp(x, 0, std::max(0, screenWidth - width));
        y = std::clamp(y, 0, std::max(0, screenHeight - height));
        n.clip = all;
        if (where.avoidAnchor && x < ax + aw && x + width > ax && y < ay + ah && y + height > ay) {
            const int below = screenHeight - (ay + ah + gapPx), above = ay - gapPx;
            const int right = screenWidth - (ax + aw + gapPx), left = ax - gapPx;
            if (width <= std::max(right, left)) {  // beside it
                x = right >= left ? ax + aw + gapPx : ax - gapPx - width;
                y = std::clamp(ay, 0, std::max(0, screenHeight - height));
            } else {  // under or over it, whichever has more room, and no more of it than fits there
                height = std::max(std::min(height, std::max(0, std::max(below, above))), least(height));
                y = std::clamp(below >= above ? ay + ah + gapPx : ay - gapPx - height, 0,
                               std::max(0, screenHeight - height));
                n.clip = {float(x), float(y), float(width), float(height)};
            }
        }
        n.rect = {float(x), float(y), float(width), float(height)};
        place(i);
    }
}

}  // namespace fa::toolui
