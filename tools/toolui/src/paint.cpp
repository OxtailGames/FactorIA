// How the nodes are drawn (fa/toolui/paint.h). Every colour and size is a role or a step of the theme.
#include "fa/toolui/paint.h"

#include <algorithm>
#include <cmath>
#include <string>

#include "fa/render/text_layout.h"
#include "input_state.h"

namespace fa::toolui {

namespace {

constexpr float kScrollInset = 2.0f;  // logical: the bar's thumb inside its track

struct Painter {
    const Ui& ui;
    DrawList& list;
    IconAtlas& icons;
    render::UiGlyphAtlas& glyphs;
    std::vector<render::UiGlyphQuad>& scratch;
    const Theme& theme;
    std::span<const Node> nodes;
    float scale;
    std::vector<Vec2> points = {};  // of a line of a canvas, where it is

    Color color(ColorRole role) const { return theme.color(role); }
    float pixels(float logical) const { return float(px(logical, scale)); }
    Radii radii(Radius step) const { return Radii(pixels(theme.radius(step))); }
    float line() const { return std::max(1.0f, theme.lineWidth); }

    // The node whose state a part shows: itself or the nearest one around it that is pressed, typed in or focused.
    const Node& owner(const Node& node) const {
        for (const Node* n = &node;; n = &nodes[n->parent]) {
            if (n->input.click || n->input.drag || n->input.focus || n->input.text || n->input.arrows) return *n;
            if (n->parent == kNoNode) return node;
        }
    }

    bool hidden(const Node& node) const {
        for (const Node* n = &node;; n = &nodes[n->parent]) {
            if (n->decor.skin == Skin::Ghost) return true;
            if (n->parent == kNoNode) return false;
        }
    }

    static Rect centred(const Rect& in, float width, float height) {
        return {in.x + std::floor((in.w - width) * 0.5f), in.y + std::floor((in.h - height) * 0.5f), width, height};
    }

    // ---- Shapes -----------------------------------------------------------------------------------------------------

    void button(const Node& node, const Node& own) {
        const Radii r = radii(Radius::Medium);
        const bool on = node.decor.skin == Skin::Toggle && own.selected;
        if (node.decor.skin == Skin::Primary) {
            if (!own.enabled) {
                list.rounded_rect(node.rect, r, color(ColorRole::Raised));
                return;
            }
            const float mix = own.pressed ? 0.24f : own.hot ? 0.12f : 0.0f;
            list.rounded_rect(node.rect, r, lerp(color(ColorRole::Play), color(ColorRole::Text), mix));
            return;
        }
        if (on && own.enabled) {
            const float mix = own.pressed ? 0.2f : own.hot ? 0.1f : 0.0f;
            list.rounded_rect(node.rect, r, lerp(color(ColorRole::Selected), color(ColorRole::OnSelected), mix));
            return;
        }
        ColorRole fill = ColorRole::Raised;
        if (own.enabled && own.pressed)
            fill = ColorRole::Pressed;
        else if (own.enabled && own.hot)
            fill = ColorRole::Hover;
        else if (on)
            fill = ColorRole::Pressed;
        list.rounded_rect(node.rect, r, color(fill));
        // A light surface and a raised one are nearly the same, and on a popup or a dialog the dark fill is the panel's
        // own: a thin line keeps the button's shape.
        if (!theme.dark || node.layer > 0) list.border(node.rect, r, color(ColorRole::Line), line());
    }

    void field(const Node& node, const Node& own) {
        const Radii r = radii(Radius::Small);
        list.rounded_rect(node.rect, r, color(ColorRole::Sunken));
        ColorRole edge = ColorRole::Line;
        float width = line();
        if (node.decor.error) {
            edge = ColorRole::Danger;
        } else if (own.enabled && own.focused) {
            edge = ColorRole::Focus;
        } else if (own.enabled && own.hot) {
            edge = ColorRole::LineStrong;
        }
        if (own.focused && own.focusVisible) width = pixels(theme.focusWidth);
        list.border(node.rect, r, color(edge), width);
    }

    // The box of a checkbox, the circle of a radio and the track of a switch.
    void mark(const Node& node, const Node& own) {
        const Skin skin = node.decor.skin;
        const bool mixed = own.value.is_string();
        const bool on = own.selected || mixed || (own.value.is_boolean() && own.value.get<bool>());
        const float height = pixels(theme.size(Size::Box));
        const float width = skin == Skin::Switch ? pixels(theme.size(Size::Switch)) : height;
        const Rect box = centred(node.rect, width, height);
        const Radii r = skin == Skin::Check ? radii(Radius::Small) : Radii(height * 0.5f);
        ColorRole ink = ColorRole::OnSelected;
        if (on && own.enabled) {
            list.rounded_rect(box, r, color(ColorRole::Selected));
        } else {
            list.rounded_rect(box, r, color(on ? ColorRole::Pressed : ColorRole::Sunken));
            const ColorRole edge = !own.enabled ? ColorRole::Line
                                   : own.hot    ? ColorRole::TextDim
                                                : ColorRole::LineStrong;
            list.border(box, r, color(edge), line());
            ink = ColorRole::TextOff;
        }
        if (skin == Skin::Check) {
            if (mixed) {
                const float thick = pixels(2.0f);
                list.rect(centred(box, box.w - 2.0f * pixels(3.0f), thick), color(ink));
            } else if (on) {
                const float size = box.h - 2.0f * pixels(1.0f);
                icons.draw(list, Icon::Check, centred(box, size, size), int(size), color(ink));
            }
        } else if (skin == Skin::Radio) {
            if (on) list.circle({box.x + box.w * 0.5f, box.y + box.h * 0.5f}, pixels(3.0f), color(ink));
        } else {
            const float radius = box.h * 0.5f - pixels(3.0f);
            const float x = on ? box.x + box.w - box.h * 0.5f : box.x + box.h * 0.5f;
            const ColorRole knob = !own.enabled ? ColorRole::TextOff : on ? ColorRole::OnSelected : ColorRole::TextDim;
            list.circle({x, box.y + box.h * 0.5f}, radius, color(knob));
        }
    }

    // A line down or across the middle of the strip that is dragged.
    void grip(const Node& node, const Node& own) {
        const bool held = own.enabled && (own.hot || own.pressed);
        const bool focused = own.focused && own.focusVisible;
        if (node.decor.skin == Skin::Grip && !held && !focused) return;
        const float width = focused || held ? pixels(theme.focusWidth) : line();
        const Color ink = color(focused ? ColorRole::Focus : held ? ColorRole::LineStrong : ColorRole::Line);
        if (node.rect.h >= node.rect.w)
            list.rect(centred(node.rect, width, node.rect.h), ink);
        else
            list.rect(centred(node.rect, node.rect.w, width), ink);
    }

    void popup(const Node& node) {
        const Radii r = radii(Radius::Medium);
        list.shadow(node.rect, r, pixels(theme.shadowBlur), {0.0f, pixels(4.0f)}, color(ColorRole::Shadow));
        list.rounded_rect(node.rect, r, color(ColorRole::Raised));
        list.border(node.rect, r, color(ColorRole::Line), line());
    }

    // The row of a menu: filled harder under the keyboard than under the pointer, so that it is seen.
    void choice(const Node& node, const Node& own) {
        const bool keys = own.focused && own.focusVisible;
        const bool on = node.decor.lit || own.hot || own.focused;
        if (!own.enabled && !keys) return;
        if (on)
            list.rounded_rect(node.rect, radii(Radius::Small),
                              color(keys || own.pressed ? ColorRole::Pressed : ColorRole::Hover));
    }

    void shape(const Node& node, const Node& own) {
        switch (node.decor.skin) {
            case Skin::Panel: list.rect(node.rect, color(ColorRole::Surface)); break;
            case Skin::Button:
            case Skin::Primary:
            case Skin::Danger:
            case Skin::Toggle: button(node, own); break;
            case Skin::Field: field(node, own); break;
            case Skin::Check:
            case Skin::Radio:
            case Skin::Switch: mark(node, own); break;
            case Skin::Segments: list.rounded_rect(node.rect, radii(Radius::Medium), color(ColorRole::Sunken)); break;
            case Skin::Segment:
                if (own.selected)
                    list.rounded_rect(node.rect, radii(Radius::Small),
                                      color(own.enabled ? ColorRole::Selected : ColorRole::Pressed));
                else if (own.enabled && own.hot)
                    list.rounded_rect(node.rect, radii(Radius::Small), color(ColorRole::Hover));
                break;
            case Skin::Separator: list.rect(node.rect, color(ColorRole::Line)); break;
            case Skin::Splitter:
            case Skin::Grip: grip(node, own); break;
            case Skin::Mark:
                list.circle({node.rect.x + node.rect.w * 0.5f, node.rect.y + node.rect.h * 0.5f}, node.rect.w * 0.5f,
                            color(ColorRole::TextDim));
                break;
            case Skin::Header:
            case Skin::Quiet:
                if (own.enabled && (own.hot || own.pressed))
                    list.rounded_rect(node.rect, radii(Radius::Small),
                                      color(own.pressed ? ColorRole::Pressed : ColorRole::Hover));
                break;
            case Skin::Row: row(node, own); break;
            case Skin::Guides: guides(node); break;
            case Skin::Thumb: {
                const float inset = pixels(kScrollInset);
                const Rect thumb{node.rect.x + inset, node.rect.y + inset, std::max(1.0f, node.rect.w - 2.0f * inset),
                                 std::max(1.0f, node.rect.h - 2.0f * inset)};
                list.rounded_rect(thumb, Radii(std::min(thumb.w, thumb.h) * 0.5f), color(ColorRole::LineStrong));
                break;
            }
            case Skin::DropMark: list.rect(node.rect, color(ColorRole::Focus)); break;
            case Skin::DropFrame:
                list.border(node.rect, radii(Radius::Small), color(ColorRole::Focus), pixels(theme.focusWidth));
                break;
            case Skin::Picture:
                list.rounded_rect(node.rect, radii(Radius::Medium), color(ColorRole::Raised));
                list.border(node.rect, radii(Radius::Medium), color(ColorRole::LineStrong), line());
                break;
            case Skin::Dialog:
                list.rect(node.clip, color(ColorRole::Shadow));
                popup(node);
                break;
            case Skin::Popup: popup(node); break;
            case Skin::Slider: slider(node, own); break;
            case Skin::Tabs:
                list.rect({node.rect.x, node.rect.y + node.rect.h - line(), node.rect.w, line()},
                          color(ColorRole::Line));
                break;
            case Skin::Tab: tab(node, own); break;
            case Skin::Progress: {
                const Radii round(node.rect.h * 0.5f);
                list.rounded_rect(node.rect, round, color(ColorRole::LineStrong));
                const float filled = std::floor(std::clamp(node.decor.fraction, 0.0f, 1.0f) * node.rect.w);
                if (filled > 0.0f)
                    list.rounded_rect({node.rect.x, node.rect.y, filled, node.rect.h}, round, color(ColorRole::Text));
                break;
            }
            case Skin::Busy: busy(node); break;
            case Skin::Badge:
                list.rounded_rect(node.rect, Radii(node.rect.h * 0.5f), color(ColorRole::Raised));
                list.border(node.rect, Radii(node.rect.h * 0.5f), color(ColorRole::LineStrong), line());
                break;
            case Skin::Choice: choice(node, own); break;
            case Skin::Emblem:   // only its icon, larger
            case Skin::Checked:  // painted with its picture
            case Skin::Plain:
            case Skin::Link:
            case Skin::Ghost: break;
        }
    }

    void slider(const Node& node, const Node& own) {
        const float knob = pixels(theme.size(Size::Box));
        const float bar = pixels(theme.size(Size::Bar) * 0.5f);
        const Rect track{node.rect.x, node.rect.y + std::floor((node.rect.h - bar) * 0.5f), node.rect.w, bar};
        list.rounded_rect(track, Radii(bar * 0.5f), color(ColorRole::LineStrong));
        if (node.decor.fraction < 0.0f) return;
        const float room = std::max(0.0f, node.rect.w - knob);
        const float x = track.x + std::floor(std::min(node.decor.fraction, 1.0f) * room);
        list.rounded_rect({track.x, track.y, x - track.x + knob * 0.5f, bar}, Radii(bar * 0.5f),
                          color(own.enabled ? ColorRole::TextDim : ColorRole::TextOff));
        const float grown = own.enabled && (own.hot || own.pressed) ? pixels(1.0f) : 0.0f;
        list.circle({x + knob * 0.5f, node.rect.y + node.rect.h * 0.5f}, knob * 0.5f - pixels(1.0f) + grown,
                    color(own.enabled ? ColorRole::Text : ColorRole::TextOff));
    }

    void tab(const Node& node, const Node& own) {
        if (own.enabled && (own.hot || own.pressed) && !own.selected)
            list.rounded_rect(node.rect, radii(Radius::Small),
                              color(own.pressed ? ColorRole::Pressed : ColorRole::Hover));
        const float bar = pixels(2.0f);
        if (own.selected)
            list.rect({node.rect.x, node.rect.y + node.rect.h - bar, node.rect.w, bar},
                      color(own.enabled ? ColorRole::Selected : ColorRole::LineStrong));
        if (node.decor.lit) list.rect({node.rect.x, node.rect.y, bar, node.rect.h}, color(ColorRole::Focus));
        if (node.decor.fraction >= 1.0f)
            list.rect({node.rect.x + node.rect.w - bar, node.rect.y, bar, node.rect.h}, color(ColorRole::Focus));
    }

    // Three quarters of a ring, a turn every 0.9 seconds in steps of the frames it asks for.
    void busy(const Node& node) {
        constexpr float kTurn = 6.2831853f;
        const double step = std::floor(ui.now() * kSpinSteps);
        const float from =
            ui.input_settings().reduceMotion ? 0.0f : kTurn * float(std::fmod(step / (kSpinSteps * 0.9), 1.0));
        const float width = pixels(2.0f);
        const float radius = std::min(node.rect.w, node.rect.h) * 0.5f - width;
        const Vec2 centre{node.rect.x + node.rect.w * 0.5f, node.rect.y + node.rect.h * 0.5f};
        list.arc(centre, radius, from, from + kTurn * 0.75f, color(ColorRole::TextDim), width);
    }

    // A row or a tile of a list. Amber while it is selected; the cursor of the list that has the keyboard is outlined.
    void row(const Node& node, const Node& own) {
        const Radii r = radii(Radius::Small);
        if (own.selected)
            list.rounded_rect(node.rect, r, color(own.enabled ? ColorRole::Selected : ColorRole::Pressed));
        else if (own.enabled && own.hot)
            list.rounded_rect(node.rect, r, color(ColorRole::Hover));
        if (node.decor.cursor)
            list.border(node.rect, r, color(own.selected ? ColorRole::OnSelected : ColorRole::Focus),
                        pixels(theme.focusWidth));
    }

    // One line down the middle of each level of the rect.
    void guides(const Node& node) {
        const float step = pixels(theme.space(Space::X16));
        if (step < 1.0f) return;
        for (float x = node.rect.x; x + step * 0.5f <= node.rect.x + node.rect.w + 0.5f; x += step)
            list.rect({std::floor(x + (step - line()) * 0.5f), node.rect.y, line(), node.rect.h},
                      color(ColorRole::Line));
    }

    // The selected row a part is in: what is drawn on amber takes its ink. A field and a badge have a ground of their
    // own, and keep theirs.
    bool on_selected_row(const Node& node) const {
        for (const Node* n = &node;; n = &nodes[n->parent]) {
            if (n->decor.skin == Skin::Field || n->decor.skin == Skin::Badge) return false;
            if (n->decor.skin == Skin::Row) return n->selected && n->enabled;
            if (n->parent == kNoNode) return false;
        }
    }

    void picture(const Node& node) {
        const Decor& decor = node.decor;
        Vec2 size = decor.pictureSize.x > 0.0f && decor.pictureSize.y > 0.0f ? decor.pictureSize
                                                                             : Vec2{node.rect.w, node.rect.h};
        const float fit = std::min(node.rect.w / size.x, node.rect.h / size.y);
        const Rect in = centred(node.rect, std::floor(size.x * fit), std::floor(size.y * fit));
        if (decor.skin == Skin::Checked)
            list.checkerboard(in, pixels(theme.size(Size::Grip)), color(ColorRole::CheckerA),
                              color(ColorRole::CheckerB));
        list.image(decor.picture, in, decor.uv0, decor.uv1, Color::white(), decor.nearest);
    }

    // ---- What is in it ----------------------------------------------------------------------------------------------

    ColorRole ink(const Node& node, const Node& own) const {
        if (!own.enabled || !node.enabled) return ColorRole::TextOff;
        if (on_selected_row(node)) return ColorRole::OnSelected;
        switch (own.decor.skin) {
            case Skin::Primary: return ColorRole::OnPlay;
            case Skin::Danger: return ColorRole::Danger;
            case Skin::Toggle:
            case Skin::Segment:
                if (own.selected) return ColorRole::OnSelected;
                break;
            default: break;
        }
        return node.decor.ink;
    }

    void text(const Node& node, const Node& own) {
        if (!node.textLayout) return;
        const Decor& decor = node.decor;
        const Vec2 at = text_origin(node, theme, scale);
        const Color drawn = color(ink(node, own));
        // A text with a caret slides inside its box: what leaves it is not drawn.
        const bool clipped = node.textShift > 0.0f || decor.caret >= 0;
        if (clipped) list.push_clip(node.rect);

        std::vector<render::UiColorSpan> spans;
        if (decor.selectTo > decor.selectFrom) {
            for (Rect r : node.textLayout->selection(std::size_t(decor.selectFrom), std::size_t(decor.selectTo))) {
                r.x += at.x;
                r.y += at.y;
                list.rect(r, color(ColorRole::Selected));
            }
            spans.push_back(
                {std::size_t(decor.selectFrom), std::size_t(decor.selectTo), color(ColorRole::OnSelected).to_rgba8()});
        }
        scratch.clear();
        glyphs.add(*node.textLayout, at.x, at.y, drawn.to_rgba8(), scratch, spans.empty() ? nullptr : &spans);
        list.glyphs(std::span<const render::UiGlyphQuad>(scratch), [&](int page) { return glyphs.view(page); });

        const float height = std::ceil(node.textLayout->height());
        if (decor.skin == Skin::Link)
            list.rect({at.x, at.y + height - line(), std::ceil(node.textLayout->width()), line()}, drawn);
        if (decor.composeTo > decor.composeFrom) {
            for (const Rect& r :
                 node.textLayout->selection(std::size_t(decor.composeFrom), std::size_t(decor.composeTo)))
                list.rect({at.x + r.x, at.y + r.y + r.h - line(), r.w, line()}, drawn);
        }
        if (decor.caret >= 0 && own.enabled && ui.caret_visible()) {
            const render::UiCaret caret = node.textLayout->caret(std::size_t(decor.caret));
            list.rect({std::floor(at.x + caret.x), at.y + caret.y, std::max(1.0f, std::floor(scale)), caret.height},
                      color(ColorRole::Text));
        }
        if (clipped) list.pop_clip();
    }

    void canvas(const Node& node, const Node& own) {
        if (!node.canvas) return;
        const Vec2 at{node.rect.x, node.rect.y};
        list.push_clip(node.rect);
        const Rect& clip = node.canvas->clip;
        const bool cut = clip.w > 0.0f;
        if (cut) list.push_clip({at.x + clip.x, at.y + clip.y, clip.w, clip.h});
        if (node.canvas->below) picture_of(*node.canvas->below, at, own);
        picture_of(*node.canvas, at, own);
        if (cut) list.pop_clip();
        list.pop_clip();
    }

    // `depth`: of a picture kept in a picture, which keeps none of its own.
    void picture_of(const Canvas& c, Vec2 at, const Node& own, int depth = 0) {
        const auto box = [&](const CanvasBox& b) {
            const Rect r{at.x + b.rect.x, at.y + b.rect.y, b.rect.w, b.rect.h};
            if (b.radius > 0.0f)
                list.rounded_rect(r, Radii(b.radius), b.color);
            else
                list.rect(r, b.color);
        };
        const auto run = [&](const CanvasText& t) {
            if (!t.layout) return;
            const bool clipped = t.clip.w > 0.0f;
            if (clipped) list.push_clip({at.x + t.clip.x, at.y + t.clip.y, t.clip.w, t.clip.h});
            scratch.clear();
            glyphs.add(*t.layout, at.x + t.at.x, at.y + t.at.y, t.color.to_rgba8(), scratch,
                       t.spans.empty() ? nullptr : &t.spans);
            list.glyphs(std::span<const render::UiGlyphQuad>(scratch), [&](int page) { return glyphs.view(page); });
            if (clipped) list.pop_clip();
        };
        const auto moved = [&](Vec2 p) { return Vec2{at.x + p.x, at.y + p.y}; };
        for (const CanvasChecker& k : c.checkers)
            list.checkerboard({at.x + k.rect.x, at.y + k.rect.y, k.rect.w, k.rect.h}, k.cell, k.a, k.b);
        for (const CanvasImage& i : c.images)
            list.image(i.view, {at.x + i.rect.x, at.y + i.rect.y, i.rect.w, i.rect.h}, i.uv0, i.uv1, i.tint, i.nearest);
        for (const CanvasOp& op : c.ops) {
            const Rect r{at.x + op.p[0].x, at.y + op.p[0].y, op.p[1].x, op.p[1].y};
            switch (op.kind) {
                case CanvasOp::Kind::Box:
                    box({Rect{op.p[0].x, op.p[0].y, op.p[1].x, op.p[1].y}, op.color, op.radius});
                    break;
                case CanvasOp::Kind::Border: list.border(r, Radii(op.radius), op.color, op.width); break;
                case CanvasOp::Kind::Line: list.line(moved(op.p[0]), moved(op.p[1]), op.color, op.width); break;
                case CanvasOp::Kind::Curve:
                    list.cubic(moved(op.p[0]), moved(op.p[1]), moved(op.p[2]), moved(op.p[3]), op.color, op.width);
                    break;
                case CanvasOp::Kind::Dot: list.circle(moved(op.p[0]), op.radius, op.color); break;
                case CanvasOp::Kind::Path:
                case CanvasOp::Kind::Loop:
                case CanvasOp::Kind::Fill: {
                    if (std::size_t(op.run) + op.count > c.points.size()) break;
                    points.clear();  // kept: no allocation in a frame like the one before
                    for (std::uint32_t k = 0; k < op.count; ++k) points.push_back(moved(c.points[op.run + k]));
                    if (op.kind == CanvasOp::Kind::Fill)
                        list.fill_convex(points, op.color);
                    else
                        list.polyline(points, op.color, op.width, op.kind == CanvasOp::Kind::Loop);
                    break;
                }
                case CanvasOp::Kind::Segments:
                    if (std::size_t(op.run) + op.count > c.points.size()) break;
                    list.segments({c.points.data() + op.run, op.count}, at, op.color, op.width);
                    break;
                case CanvasOp::Kind::Triangles:
                    if (std::size_t(op.run) + op.count > c.points.size()) break;
                    list.triangles({c.points.data() + op.run, op.count}, at, op.color);
                    break;
                case CanvasOp::Kind::Ring:
                    list.arc(moved(op.p[0]), op.radius, 0.0f, 6.2831855f, op.color, op.width);
                    break;
                case CanvasOp::Kind::ImageQuad: {
                    if (op.run >= c.imageQuads.size()) break;
                    const CanvasImageQuad& q = c.imageQuads[op.run];
                    list.image_quad(q.view, {moved(q.at[0]), moved(q.at[1]), moved(q.at[2]), moved(q.at[3])}, q.uv,
                                    op.color);
                    break;
                }
                case CanvasOp::Kind::Kept:
                    if (depth == 0 && op.run < c.kept.size() && c.kept[op.run]) picture_of(*c.kept[op.run], at, own, 1);
                    break;
                case CanvasOp::Kind::Run:
                    if (op.run < c.runs.size()) run(c.runs[op.run]);
                    break;
                case CanvasOp::Kind::Icon: {
                    if (op.run >= kIconCount) break;
                    const Vec2 corner = moved(op.p[0]);
                    icons.draw(list, Icon(op.run), Rect{corner.x, corner.y, op.radius, op.radius},
                               int(std::lround(op.radius)), op.color);
                    break;
                }
            }
        }
        for (const CanvasBox& b : c.under) box(b);
        for (const CanvasQuad& q : c.quads)
            list.shade({at + q.at[0], at + q.at[1], at + q.at[2], at + q.at[3]}, q.color);
        for (const CanvasLine& l : c.lines) {
            points.clear();
            for (const Vec2 p : l.points) points.push_back(at + p);
            list.polyline(points, l.color, l.width);
        }
        for (const CanvasText& t : c.texts) run(t);
        for (const CanvasBox& b : c.over) box(b);
        if (own.enabled && own.focused && ui.caret_visible())
            for (const CanvasBox& b : c.carets) box(b);
    }

    // The ring of the widget a part belongs to, drawn while the keyboard is on it.
    void ring(const Node& node, const Node& own) {
        if (!node.decor.ring || !own.focused || !own.focusVisible) return;
        const Skin skin = node.decor.skin;
        if (skin == Skin::Field || skin == Skin::Grip || skin == Skin::Splitter) return;  // their line shows it
        const float width = pixels(theme.focusWidth);
        Radius step = Radius::Small;
        if (skin == Skin::Button || skin == Skin::Primary || skin == Skin::Danger || skin == Skin::Toggle)
            step = Radius::Medium;
        float radius = pixels(theme.radius(step));
        if (skin == Skin::Radio || skin == Skin::Switch) radius = pixels(theme.size(Size::Box)) * 0.5f;
        Rect box = node.rect;
        if (skin == Skin::Check || skin == Skin::Radio || skin == Skin::Switch)
            box = centred(node.rect, node.rect.w, pixels(theme.size(Size::Box)));
        if (node.layout.scroll != ScrollAxis::None) {  // inside: the window may end where it does
            list.border(box, Radii(radius), color(ColorRole::Focus), width);
            return;
        }
        const Rect around{box.x - width, box.y - width, box.w + 2.0f * width, box.h + 2.0f * width};
        const Rect clip{node.clip.x - width, node.clip.y - width, node.clip.w + 2.0f * width,
                        node.clip.h + 2.0f * width};
        list.pop_clip();
        list.push_clip(clip);
        list.border(around, Radii(radius + width), color(ColorRole::Focus), width);
    }

    void scroll_bars(const Node& node) {
        list.push_clip(node.clip);
        for (const bool vertical : {true, false}) {
            Rect thumb = scroll_thumb(node, theme, scale, vertical);
            if (thumb.w <= 0.0f || thumb.h <= 0.0f) continue;
            const float inset = pixels(kScrollInset);
            thumb = {thumb.x + inset, thumb.y + inset, std::max(1.0f, thumb.w - 2.0f * inset),
                     std::max(1.0f, thumb.h - 2.0f * inset)};
            list.rounded_rect(thumb, Radii(std::min(thumb.w, thumb.h) * 0.5f), color(ColorRole::LineStrong));
        }
        list.pop_clip();
    }

    void node(const Node& n) {
        const Node& own = owner(n);
        list.push_clip(n.clip);
        shape(n, own);
        if (n.decor.picture != 0 && n.rect.w > 0.0f && n.rect.h > 0.0f) picture(n);
        if (n.decor.icon) {
            const float size = pixels(n.decor.skin == Skin::Emblem ? theme.iconSize * 2.0f : theme.iconSize);
            icons.draw(list, *n.decor.icon, centred(n.rect, size, size), int(size), color(ink(n, own)));
        }
        text(n, own);
        canvas(n, own);
        ring(n, own);
        list.pop_clip();
    }
};

}  // namespace

void paint(const Ui& ui, DrawList& list, IconAtlas& icons, render::UiGlyphAtlas& glyphs,
           std::vector<render::UiGlyphQuad>& scratch) {
    Painter painter{ui, list, icons, glyphs, scratch, ui.theme(), ui.nodes(), ui.scale()};
    const std::span<const Node> nodes = ui.nodes();
    // The bars of a scroll area are drawn over what it holds: once the order has left it.
    std::vector<NodeIndex> scrolling;
    const auto inside = [&](NodeIndex node, NodeIndex of) {
        if (nodes[node].layer != nodes[of].layer) return false;
        while (node != kNoNode && node != of) node = nodes[node].parent;
        return node == of;
    };
    const auto close = [&](NodeIndex next) {
        while (!scrolling.empty() && (next == kNoNode || !inside(next, scrolling.back()))) {
            const Node& area = nodes[scrolling.back()];
            list.set_layer(area.layer == 0 ? Layer::Content : Layer::Overlay);
            painter.scale = ui.scale() * area.zoom;
            painter.scroll_bars(area);
            scrolling.pop_back();
        }
    };
    for (const NodeIndex index : ui.paint_order()) {
        const Node& node = nodes[index];
        close(index);
        if (painter.hidden(node)) continue;
        list.set_layer(node.layer == 0 ? Layer::Content : Layer::Overlay);
        painter.scale = ui.scale() * node.zoom;
        painter.node(node);
        if (node.layout.scroll != ScrollAxis::None) scrolling.push_back(index);
    }
    close(kNoNode);
    list.set_layer(Layer::Content);
}

}  // namespace fa::toolui
