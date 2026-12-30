// The reader of Markdown (fa/toolui/widgets/markdown.h).
#include "fa/toolui/widgets/markdown.h"

#include <algorithm>
#include <cmath>
#include <unordered_map>
#include <vector>

#include "fa/platform/clipboard.h"
#include "fa/toolui/widgets/basic.h"
#include "widgets/widget.h"

namespace fa::toolui {
namespace {

// The heights of the blocks, measured or guessed, to go from a place to a block and back (a Fenwick tree).
class Heights {
public:
    void reset(std::vector<float> heights) {
        height_ = std::move(heights);
        tree_.assign(height_.size() + 1, 0.0);
        for (std::size_t i = 1; i <= height_.size(); ++i) {
            tree_[i] += double(height_[i - 1]);
            const std::size_t up = i + (i & (~i + 1));
            if (up <= height_.size()) tree_[up] += tree_[i];
        }
    }
    std::size_t size() const { return height_.size(); }
    float at(std::size_t i) const { return height_[i]; }
    void set(std::size_t i, float height) {
        const double by = double(height) - double(height_[i]);
        if (by == 0.0) return;
        height_[i] = height;
        for (std::size_t n = i + 1; n <= height_.size(); n += n & (~n + 1)) tree_[n] += by;
    }
    double before(std::size_t i) const {  // the sum of the first `i`
        double sum = 0.0;
        for (std::size_t n = std::min(i, height_.size()); n > 0; n &= n - 1) sum += tree_[n];
        return sum;
    }
    std::size_t block_at(double y) const {  // the one that covers `y`, the last one past the end
        std::size_t i = 0, step = 1;
        while (step * 2 <= height_.size()) step *= 2;
        double left = y;
        for (; step; step /= 2)
            if (i + step <= height_.size() && tree_[i + step] <= left) {
                i += step;
                left -= tree_[i];
            }
        return std::min(i, height_.empty() ? 0 : height_.size() - 1);
    }

private:
    std::vector<float> height_;
    std::vector<double> tree_;
};

// A text of a block, kept to mark matches in it: bytes [base, base + size) of the block's text.
struct Piece {
    std::shared_ptr<const render::UiTextLayout> layout;
    Vec2 at;
    std::uint32_t base = 0, size = 0;
};

struct LinkBox {
    Rect rect;
    std::uint32_t link = 0;
    std::string label;
};

struct Laid {
    int height = 0;
    std::shared_ptr<const Canvas> canvas;
    std::vector<Piece> pieces;
    std::vector<LinkBox> links;
    std::uint64_t used = 0;
};

struct Reader {
    std::shared_ptr<const MarkdownDoc> doc;
    int width = 0;
    std::uint64_t look = 0, builds = 0;
    Heights heights;
    std::unordered_map<std::uint32_t, Laid> laid;
    std::uint32_t anchor = 0;
    double offset = 0.0;  // pixels below the top of the anchor block
    float given = 0.0f;   // the scroll set at the last build, logical
    bool placed = false;
};

constexpr std::size_t kLinksPerBlock = 64;

struct Sizes {
    const Theme& theme;
    float s;
    int px(float logical) const { return static_cast<int>(std::lround(logical * s)); }
    int space(Space step) const { return px(theme.space(step)); }
};

int above(const Sizes& z, const MarkdownDoc& doc, std::size_t i) {
    const MarkdownBlock& b = doc.blocks()[i];
    if (!i) return z.space(Space::X8);
    const MarkdownBlock& before = doc.blocks()[i - 1];
    switch (b.kind) {
        case MarkdownKind::Heading: return z.space(b.level <= 2 ? Space::X24 : Space::X16);
        case MarkdownKind::Item: return z.space(before.kind == MarkdownKind::Item ? Space::X4 : Space::X8);
        case MarkdownKind::Row:
            return before.kind == MarkdownKind::Row && before.group == b.group ? 0 : z.space(Space::X12);
        case MarkdownKind::Code: return b.continued ? 0 : z.space(Space::X12);
        default: return b.continued ? 0 : z.space(Space::X8);
    }
}

// What a block is guessed to take until it is laid out.
float guess(const Sizes& z, const MarkdownDoc& doc, std::size_t i, int width) {
    const MarkdownBlock& b = doc.blocks()[i];
    const float body = z.theme.font(FontStep::Body) * z.s;
    const float line = body * 1.35f;
    const float perLine = std::max(8.0f, float(width) / (body * 0.5f));
    float height = float(above(z, doc, i));
    switch (b.kind) {
        case MarkdownKind::Code: {
            const auto lines = 1 + std::count(b.text.begin(), b.text.end(), '\n');
            height += float(lines) * line + float(z.space(Space::X16));
            if (!b.continued) height += float(z.px(z.theme.size(Size::Control)));
            break;
        }
        case MarkdownKind::Row: height += line + float(z.space(Space::X8)); break;
        case MarkdownKind::Rule: height += 1.0f; break;
        case MarkdownKind::Heading: height += line * 1.5f; break;
        default: height += std::max(1.0f, std::ceil(float(b.text.size()) / perLine)) * line; break;
    }
    return std::max(1.0f, std::round(height));
}

struct Painter {
    Ui& ui;
    const Sizes& z;
    const MarkdownDoc& doc;
    const MarkdownBlock& b;
    Canvas& canvas;
    Laid& out;

    // Lays out bytes [base, base + size) of the block at `at`, `width` wide, with its marks; returns its height.
    float text(std::uint32_t base, std::uint32_t size, Vec2 at, float width, const render::UiTextStyle& style,
               ColorRole ink, bool styled) {
        const std::string_view part = std::string_view(b.text).substr(base, size);
        if (part.empty()) return style.size * 1.35f;
        render::UiTextBox box;
        box.width = std::max(1.0f, width);
        box.wrap = true;
        const auto layout = ui.shape(part, style, box);
        const Theme& theme = z.theme;
        CanvasText run{layout, at, theme.color(ink), {}, {}};
        std::vector<CanvasText> thick;
        if (styled)
            for (const MarkdownSpan& span : b.spans) {
                if (span.begin < base || span.end > base + size) continue;
                const std::size_t from = span.begin - base, to = span.end - base;
                if (span.style & kMarkdownItalic)
                    run.spans.push_back({from, to, theme.color(ColorRole::TextDim).to_rgba8()});
                const std::vector<Rect> rects = layout->selection(from, to);
                for (Rect r : rects) {
                    r.x += at.x;
                    r.y += at.y;
                    if (span.style & kMarkdownCode)
                        canvas.under.push_back({r, theme.color(ColorRole::Sunken), theme.radius(Radius::Small) * z.s});
                    if (span.style & kMarkdownBold)
                        thick.push_back({layout, {at.x + std::max(0.5f, 0.5f * z.s), at.y}, run.color, {}, r});
                    if (!(span.style & kMarkdownLink) || span.link == kNoMarkdownIndex) continue;
                    canvas.under.push_back({{r.x, r.y + r.h - std::max(1.0f, z.s), r.w, std::max(1.0f, z.s)},
                                            theme.color(ColorRole::Focus)});
                    if (out.links.size() < kLinksPerBlock)
                        out.links.push_back({r, span.link, std::string(part.substr(from, to - from))});
                }
            }
        canvas.texts.push_back(std::move(run));
        canvas.texts.insert(canvas.texts.end(), thick.begin(), thick.end());
        out.pieces.push_back({layout, at, base, size});
        return std::ceil(layout->height());
    }
};

render::UiTextStyle style_of(const Ui& ui, const Sizes& z, FontStep step, bool mono, bool bold) {
    render::UiTextStyle style;
    style.font = mono ? ui.mono_font() : ui.font();
    style.size = z.theme.font(step) * z.s;
    style.bold = bold;
    return style;
}

void lay(Ui& ui, const Sizes& z, const MarkdownDoc& doc, std::size_t i, int width, Laid& out) {
    const MarkdownBlock& b = doc.blocks()[i];
    const Theme& theme = z.theme;
    auto canvas = std::make_shared<Canvas>();
    Painter paint{ui, z, doc, b, *canvas, out};
    const int top = above(z, doc, i);
    int indent = int(b.level) * z.space(Space::X16);
    if (b.kind == MarkdownKind::Heading) indent = 0;
    if (b.quote) indent += z.space(Space::X12);
    const float left = float(indent);
    const float w = float(std::max(z.px(40.0f), width - indent));
    float body = 0.0f;
    const render::UiTextStyle plain = style_of(ui, z, FontStep::Body, false, false);
    const auto size = static_cast<std::uint32_t>(b.text.size());
    switch (b.kind) {
        case MarkdownKind::Heading: {
            const FontStep step = b.level == 1 ? FontStep::Display : b.level == 2 ? FontStep::Title : FontStep::Strong;
            body =
                paint.text(0, size, {left, float(top)}, w, style_of(ui, z, step, false, true), ColorRole::Text, true);
            if (b.level <= 2) {
                const float at = float(top) + body + float(z.space(Space::X4));
                canvas->under.push_back({{left, at, w, std::max(1.0f, z.s)}, theme.color(ColorRole::Line)});
                body += float(z.space(Space::X4)) + std::max(1.0f, z.s);
            }
            break;
        }
        case MarkdownKind::Item: {
            const float gutter = float(z.space(Space::X16) + z.space(Space::X4));
            if (!b.marker.empty()) {
                render::UiTextStyle small = plain;
                canvas->texts.push_back({ui.shape(b.marker, small),
                                         {left + float(z.space(Space::X4)), float(top)},
                                         theme.color(ColorRole::TextDim),
                                         {},
                                         {}});
            }
            body = paint.text(0, size, {left + gutter, float(top)}, w - gutter, plain, ColorRole::Text, true);
            break;
        }
        case MarkdownKind::Code: {
            const float pad = float(z.space(Space::X8));
            const float head = b.continued ? 0.0f : float(z.px(theme.size(Size::Control)));
            const float y = float(top) + head + (b.continued ? 0.0f : pad / 2);
            body = paint.text(0, size, {left + pad, y}, w - 2 * pad, style_of(ui, z, FontStep::Small, true, false),
                              ColorRole::Text, false);
            const bool more = i + 1 < doc.blocks().size() && doc.blocks()[i + 1].kind == MarkdownKind::Code &&
                              doc.blocks()[i + 1].continued;
            body += head + (b.continued ? 0.0f : pad / 2) + (more ? 0.0f : pad);
            canvas->under.insert(canvas->under.begin(),
                                 {{left, float(top), w, body},
                                  theme.color(ColorRole::Sunken),
                                  more || b.continued ? 0.0f : theme.radius(Radius::Small) * z.s});
            if (!b.continued && !b.language.empty())
                canvas->texts.push_back({ui.shape(b.language, style_of(ui, z, FontStep::Small, false, false)),
                                         {left + pad, float(top) + pad / 2},
                                         theme.color(ColorRole::TextDim),
                                         {},
                                         {}});
            break;
        }
        case MarkdownKind::Row: {
            const MarkdownTable& table = doc.table(b.group);
            const float pad = float(z.space(Space::X8)), padY = float(z.space(Space::X4));
            float sum = 0.0f;
            for (const std::uint16_t c : table.width) sum += float(std::max<int>(c, 4));
            const float least = float(z.px(48.0f));
            float x = left;
            float tallest = plain.size * 1.35f;
            for (std::size_t c = 0; c < b.cells.size() && c < table.width.size(); ++c) {
                // The share of the characters its longest cell has, never narrower than a few of them.
                const float share = float(std::max<int>(table.width[c], 4)) / std::max(1.0f, sum);
                const float natural = float(std::max<int>(table.width[c], 4)) * plain.size * 0.6f + 2 * pad;
                const float cell = std::max(least, std::min(natural, share * w));
                const std::uint32_t from = b.cells[c];
                const std::uint32_t to = c + 1 < b.cells.size() ? b.cells[c + 1] : size;
                tallest = std::max(tallest,
                                   paint.text(from, to - from, {x + pad, float(top) + padY}, cell - 2 * pad,
                                              style_of(ui, z, FontStep::Body, false, b.header), ColorRole::Text, true));
                x += cell;
            }
            body = tallest + 2 * padY;
            if (b.header)
                canvas->under.insert(canvas->under.begin(),
                                     {{left, float(top), x - left, body}, theme.color(ColorRole::Sunken)});
            canvas->under.push_back({{left, float(top) + body - std::max(1.0f, z.s), x - left, std::max(1.0f, z.s)},
                                     theme.color(ColorRole::Line)});
            break;
        }
        case MarkdownKind::Rule:
            body = std::max(1.0f, z.s);
            canvas->under.push_back({{left, float(top), w, body}, theme.color(ColorRole::LineStrong)});
            break;
        case MarkdownKind::Notice: {
            const std::string said = ui.strings().resolve(Text("toolui.markdown.cut"_k));
            render::UiTextBox box;
            box.width = w;
            box.wrap = true;
            const auto layout = ui.shape(said, plain, box);
            canvas->texts.push_back({layout, {left, float(top)}, theme.color(ColorRole::TextDim), {}, {}});
            body = std::ceil(layout->height());
            break;
        }
        case MarkdownKind::Paragraph:
            body = paint.text(0, size, {left, float(top)}, w, plain, ColorRole::Text, true);
            break;
    }
    out.height = std::max(1, int(std::lround(float(top) + body)));
    if (b.quote)
        canvas->under.push_back(
            {{left - float(z.space(Space::X8)), float(top), std::max(1.0f, 2.0f * z.s), float(out.height - top)},
             theme.color(ColorRole::LineStrong)});
    canvas->width = float(width);
    canvas->height = float(out.height);
    out.canvas = std::move(canvas);
}

// The block's canvas with its matches marked.
std::shared_ptr<const Canvas> marked(const Theme& theme, float s, const Laid& laid,
                                     std::span<const MarkdownMatch> matches, std::size_t first, std::size_t last,
                                     std::size_t current) {
    auto canvas = std::make_shared<Canvas>(*laid.canvas);
    for (std::size_t m = first; m < last; ++m)
        for (const Piece& piece : laid.pieces) {
            const std::uint32_t from = std::max(matches[m].begin, piece.base);
            const std::uint32_t to = std::min(matches[m].end, piece.base + piece.size);
            if (from >= to) continue;
            for (Rect r : piece.layout->selection(from - piece.base, to - piece.base)) {
                r.x += piece.at.x;
                r.y += piece.at.y;
                canvas->under.push_back({r, theme.color(m == current ? ColorRole::Selected : ColorRole::Pressed),
                                         theme.radius(Radius::Small) * s});
                if (m == current) {
                    CanvasText over{piece.layout, piece.at, theme.color(ColorRole::OnSelected), {}, r};
                    canvas->texts.push_back(std::move(over));
                }
            }
        }
    return canvas;
}

NodeDesc gap(float height) {
    NodeDesc desc;
    desc.kind = "markdownGap";
    desc.layout.height = desc.layout.minHeight = height;
    desc.layout.shrink = 0.0f;
    return desc;
}

}  // namespace

MarkdownResult markdown(Ui& ui, std::string_view key, const MarkdownProps& props) {
    MarkdownResult result;
    const std::string id = ui.child_id(key);
    const Response response = ui.response(id);
    widget::note_response(result, response);
    widget::scroll_keys(ui, id, response);

    const Theme& theme = ui.theme();
    const float s = ui.scale();
    const Sizes z{theme, s};
    const Rect was = ui.last_rect(id);

    NodeDesc area;
    area.kind = "markdown";
    area.role = Role::ScrollArea;
    area.name = props.name;
    area.layout.scroll = ScrollAxis::Y;
    area.layout.paddingX = Space::X16;
    area.layout.grow = props.layout.height == kAuto ? 1.0f : 0.0f;
    area.input.focus = area.input.arrows = area.input.click = true;
    area.input.hover = widget::says_something(props);
    area.decor.ring = true;
    widget::apply_common(area, props);
    result.node = ui.open(key, area);

    Reader& state = ui.state<Reader>(id);
    ++state.builds;
    if (!props.doc || props.doc->blocks().empty() || !props.shown) {
        state.placed = false;
        ui.close();
        return result;
    }
    const MarkdownDoc& doc = *props.doc;
    if (was.w <= 0.0f || was.h <= 0.0f) ui.invalidate();  // its size is known after this build
    const int width =
        std::max(z.px(120.0f), int(std::lround((was.w > 0 ? was.w : 600.0f * s))) - 2 * z.space(Space::X16));
    const double view = was.h > 0 ? double(was.h) : 600.0 * double(s);
    const std::uint64_t look = (std::uint64_t(theme.color(ColorRole::Text).to_rgba8()) << 32) ^
                               std::uint64_t(std::lround(s * 1000.0f)) * 31 ^
                               std::uint64_t(std::lround(theme.font(FontStep::Body) * 100.0f));
    const std::size_t n = doc.blocks().size();
    if (state.doc != props.doc || state.width != width || state.look != look) {
        const bool same = state.doc == props.doc;
        state.doc = props.doc;
        state.width = width;
        state.look = look;
        state.laid.clear();
        std::vector<float> heights(n);
        for (std::size_t i = 0; i < n; ++i) heights[i] = guess(z, doc, i, width);
        state.heights.reset(std::move(heights));
        if (!same) {
            state.anchor = 0;
            state.offset = 0.0;
        }
        state.placed = false;
    }
    Heights& heights = state.heights;
    const float scrolled = ui.scroll_offset(id).y;
    if (props.place && props.place->jump) {
        state.anchor = static_cast<std::uint32_t>(std::min<std::size_t>(props.place->block, n - 1));
        state.offset = double(props.place->offset) * double(s);
        props.place->jump = false;
    } else if (state.placed && std::fabs(scrolled - state.given) > 0.5f) {
        const double at = std::max(0.0, double(scrolled) * double(s));
        state.anchor = static_cast<std::uint32_t>(heights.block_at(at));
        state.offset = at - heights.before(state.anchor);
    }
    state.anchor = static_cast<std::uint32_t>(std::min<std::size_t>(state.anchor, n - 1));

    const auto measure = [&](std::size_t i) -> Laid& {
        Laid& laid = state.laid[static_cast<std::uint32_t>(i)];
        if (!laid.canvas) {
            lay(ui, z, doc, i, width, laid);
            heights.set(i, float(laid.height));
            ui.note_work(1);
        }
        laid.used = state.builds;
        return laid;
    };
    const double over = 100.0 * double(s);
    std::size_t first = 0, last = 0;
    double top = 0.0;
    for (int pass = 0; pass < 2; ++pass) {  // laying out changes what is above and how much there is
        top = std::max(0.0, heights.before(state.anchor) + state.offset);
        double from = heights.before(state.anchor);
        std::size_t i = state.anchor;
        while (i < n && from < top + view + over) from += double(measure(i++).height);
        std::size_t up = state.anchor;
        from = heights.before(state.anchor);
        while (up > 0 && heights.before(up) > top - over) measure(--up);
        top = std::max(0.0, heights.before(state.anchor) + state.offset);
        const double most = std::max(0.0, heights.before(n) - view);
        top = std::min(top, most);
        state.anchor = static_cast<std::uint32_t>(heights.block_at(top));
        state.offset = top - heights.before(state.anchor);
        first = heights.block_at(std::max(0.0, top - over));
        last = heights.block_at(top + view + over);
    }
    for (std::size_t i = first; i <= last && i < n; ++i) measure(i);
    top = std::max(0.0, std::min(heights.before(state.anchor) + state.offset, heights.before(n) - view));
    last = heights.block_at(top + view + over);
    ui.set_scroll(id, {0.0f, float(top / double(s))});
    state.given = float(top / double(s));
    state.placed = true;
    if (props.place) {
        props.place->block = state.anchor;
        props.place->offset = float(state.offset / double(s));
    }

    ui.open("top", gap(float(heights.before(first) / double(s))));
    ui.close();
    const auto matches = props.matches;
    std::size_t m = static_cast<std::size_t>(
        std::lower_bound(matches.begin(), matches.end(), first,
                         [](const MarkdownMatch& a, std::size_t block) { return a.block < block; }) -
        matches.begin());
    for (std::size_t i = first; i <= last && i < n; ++i) {
        const MarkdownBlock& b = doc.blocks()[i];
        const Laid& laid = measure(i);
        const std::size_t begin = m;
        while (m < matches.size() && matches[m].block == i) ++m;
        NodeDesc node;
        node.kind = "markdownBlock";
        node.role = Role::Text;
        node.name = literal_text(b.text.substr(0, 200));
        node.canvas = m > begin ? marked(theme, s, laid, matches, begin, m, props.current) : laid.canvas;
        node.layout.width = float(width) / s;
        node.layout.height = node.layout.minHeight = float(laid.height) / s;
        node.layout.shrink = 0.0f;
        const std::string block = "b" + std::to_string(i);
        ui.open(block, node);
        for (std::size_t l = 0; l < laid.links.size(); ++l) {
            const LinkBox& link = laid.links[l];
            NodeDesc a;
            a.kind = "markdownLink";
            a.role = Role::Link;
            a.name = literal_text(link.label);
            a.tooltip = literal_text(std::string(doc.link(link.link)));
            a.input.click = a.input.focus = a.input.hover = true;
            a.decor.ring = true;
            a.layout.width = link.rect.w / s;
            a.layout.height = link.rect.h / s;
            a.placed = Placed{Vec2{link.rect.x, link.rect.y}, 1.0f};
            const std::string linkKey = "l" + std::to_string(l);
            const std::string linkId = ui.child_id(linkKey);
            ui.leaf(linkKey, a);
            if (ui.response(linkId).clicked() && props.enabled) result.link = std::string(doc.link(link.link));
        }
        if (b.kind == MarkdownKind::Code && !b.continued) {
            const int control = z.px(theme.size(Size::Control));
            const int button_w = z.px(80.0f);
            int indent = int(b.level) * z.space(Space::X16) + (b.quote ? z.space(Space::X12) : 0);
            NodeDesc holder;
            holder.kind = "markdownCopy";
            holder.layout.width = float(button_w) / s;
            holder.layout.height = float(control) / s;
            holder.layout.align = Align::End;
            holder.placed = Placed{Vec2{float(std::max(indent, width - button_w)), float(above(z, doc, i))}, 1.0f};
            ui.open("copyAt", holder);
            ButtonProps copy;
            copy.name = "toolui.markdown.copy"_k;
            copy.tooltip = "toolui.markdown.copyCode"_k;
            copy.style = ButtonStyle::Plain;
            if (button(ui, "copy", copy).clicked && props.enabled) {
                ui.clipboard().set(std::string(doc.code(b.group)));
                result.copied = true;
            }
            ui.close();
        }
        ui.close();
    }
    ui.open("bottom", gap(float(std::max(0.0, heights.before(n) - heights.before(last + 1)) / double(s))));
    ui.close();
    ui.close();

    // What has not been seen for a while is laid out again when it comes back.
    if (state.laid.size() > 400)
        for (auto it = state.laid.begin(); it != state.laid.end();)
            it = state.builds - it->second.used > 8 ? state.laid.erase(it) : std::next(it);
    return result;
}

}  // namespace fa::toolui
