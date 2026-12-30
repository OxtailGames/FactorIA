#include "review_view.h"

#include <algorithm>
#include <cmath>
#include <memory>

#include "fa/core/fs.h"
#include "fa/toolui/canvas.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/tabs.h"
#include "fa/tooling/review.h"

namespace fa::editor {

namespace {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::ColorRole;
using toolui::Space;

constexpr float kListHeight = 130.0f;  // the list of sheets, before it scrolls
constexpr float kCompareHeight = 260.0f;
constexpr float kMinZoom = 0.05f, kMaxZoom = 4.0f, kZoomStep = 1.25f;
constexpr std::size_t kHiddenInTooltip = 20;

// A project-relative path from a manifest, or "" when it would leave its folder (a hand-edited manifest is not
// trusted).
std::string safe_rel(const std::string& rel) {
    if (rel.empty() || fs::is_absolute(rel)) return {};
    return fs::normalize(rel);
}

std::string picked_field(const Json& picked, const char* key) {
    if (!picked.is_object()) return {};
    const auto it = picked.find(key);
    return it != picked.end() && it->is_string() ? it->get<std::string>() : std::string();
}

toolui::Layout wrapped_row() {
    toolui::Layout row;
    row.direction = toolui::Direction::Row;
    row.gap = Space::X4;
    row.wrap = true;
    row.align = toolui::Align::Center;
    row.shrink = 0.0f;
    return row;
}

struct View {
    toolui::Ui& ui;
    ReviewState& state;
    const std::filesystem::path& project;
    const ReviewViewHost& host;
    ReviewNodes& nodes;

    void track(std::string name, std::string_view key) { nodes.emplace_back(std::move(name), ui.child_id(key)); }

    // Words on as many lines as they take.
    void line(std::string_view key, const toolui::Text& text, ColorRole ink = ColorRole::Text) {
        toolui::NodeDesc d;
        d.role = toolui::Role::Text;
        d.name = d.text = text;
        d.look.wrap = true;
        d.decor.ink = ink;
        d.layout.shrink = 0.0f;
        ui.leaf(key, d);
    }

    bool button(std::string_view key, const std::string& tracked, toolui::ButtonProps props) {
        if (!tracked.empty()) track(tracked, key);
        props.layout.shrink = 0.0f;
        return toolui::button(ui, key, props).clicked;
    }

    void list() {
        if (!state.listError.empty()) line("listError", literal_text(state.listError), ColorRole::Danger);
        if (state.rows.empty()) {
            if (state.listLoaded) line("none", "editor.ai.sheets.none"_k, ColorRole::TextDim);
            return;
        }
        toolui::ScrollAreaProps area;
        area.name = "editor.ai.sheets.list"_k;
        const float lines = float(state.rows.size()) + 2.0f;  // the two headings
        area.layout.height = std::min(kListHeight, lines * (ui.theme().size(toolui::Size::Control) + 4.0f));
        area.layout.shrink = 0.0f;
        toolui::scroll_area_begin(ui, "list", area);
        bool waiting = false, answered = false;
        for (const ReviewListRow& row : state.rows) {
            if (row.picked == 0 && !waiting) {
                line("waiting", "editor.ai.sheets.waiting"_k, ColorRole::TextDim);
                waiting = true;
            } else if (row.picked != 0 && !answered) {
                line("answered", "editor.ai.sheets.answered"_k, ColorRole::TextDim);
                answered = true;
            }
            const bool superseded = state.superseded.count(row.id) > 0;  // only unanswered sheets are in the map
            toolui::ButtonProps props;
            props.name = literal_text(row.id + (row.label.empty() ? std::string() : "  " + row.label));
            props.style = toolui::ButtonStyle::Toggle;
            props.on = row.id == state.sheetId;
            // One whole clause a fact, one under the other.
            const auto say = [this](const toolui::Text& text) { return std::string(ui.strings().resolve(text)); };
            std::string facts = say({"editor.review.say.items"_k, Json{{"count", row.count}}});
            if (row.kind == "assetCandidates") facts += "\n" + say("editor.review.say.kindAssets"_k);
            if (row.kind == "levelSeeds") facts += "\n" + say("editor.review.say.kindSeeds"_k);
            if (row.picked) facts += "\n" + say({"editor.review.say.picked"_k, Json{{"n", row.picked}}});
            if (superseded) facts += "\n" + say("editor.review.say.supersededNote"_k);
            if (!row.createdAt.empty()) facts += "\n" + row.createdAt;
            props.tooltip = literal_text(facts);
            if (button(row.id, "review:row:" + row.id, props) && host.show) host.show(row.id);
            if (superseded) line(row.id + ".old", "editor.ai.sheets.old"_k, ColorRole::TextDim);
        }
        toolui::scroll_area_end(ui);
    }

    void tabs() {
        const toolui::TabItem items[] = {{"sheet", "editor.ai.sheets.sheet"_k},
                                         {"compare", "editor.ai.sheets.compare"_k},
                                         {"history", "editor.ai.sheets.history"_k}};
        static constexpr const char* kKeys[] = {"sheet", "compare", "history"};
        static constexpr const char* kTracks[] = {"review:tab:Sheet", "review:tab:Compare", "review:tab:History"};
        toolui::TabsProps props;
        props.name = "editor.ai.sheets.views"_k;
        props.tabs = items;
        props.value = kKeys[std::clamp(state.tab, 0, 2)];
        props.layout.shrink = 0.0f;
        const std::string strip = ui.child_id("tabs");
        for (int i = 0; i < 3; ++i) nodes.emplace_back(kTracks[i], strip + "/strip/tab:" + kKeys[i]);
        const toolui::TabsResult result = toolui::tabs(ui, "tabs", props);
        if (result.changed)
            for (int i = 0; i < 3; ++i)
                if (result.value == kKeys[i] && state.tab != i) {
                    state.tab = i;
                    ui.invalidate();
                }
    }

    // ---- The sheet ----------------------------------------------------------------------------------------------------

    void header(const ReviewSheetView& s) {
        line("title", literal_text(s.id + (s.label.empty() ? std::string() : "  " + s.label)));
        if (s.kind == "assetCandidates")
            line("assets", {"editor.ai.sheets.assets"_k, Json{{"slot", s.slot.empty() ? "-" : s.slot}}},
                 ColorRole::TextDim);
        if (const std::string newest = review_superseded_by(state.superseded, s); !newest.empty()) {
            track("review:superseded", "superseded");
            line("superseded", {"editor.ai.sheets.superseded"_k, Json{{"newest", newest}, {"slot", s.slot}}},
                 ColorRole::Danger);
        }
        track("review:status", "status");
        if (s.is_picked()) {
            const ReviewItemView* p = s.item(s.picked_n());
            std::string who = picked_field(s.picked, "who"), at = picked_field(s.picked, "at");
            const std::string by =
                (who.empty() ? std::string() : who) + (at.empty() ? std::string() : (who.empty() ? "" : ", ") + at);
            line("status",
                 {"editor.ai.sheets.picked"_k,
                  Json{{"n", s.picked_n()}, {"label", p ? p->label : std::string()}, {"by", by.empty() ? "-" : by}}},
                 ColorRole::Ok);
        } else {
            line("status", {"editor.ai.sheets.waitingAnswer"_k, Json{{"count", s.items.size()}, {"when", s.createdAt}}},
                 ColorRole::TextDim);
        }
        int i = 0;
        for (const std::string& w : s.warnings)
            line("warning" + std::to_string(i++), literal_text(w), ColorRole::Danger);
    }

    void zoom_row() {
        ui.row("zoom", wrapped_row());
        const auto zoomed = [&](float to) {
            state.zoom = to;
            ui.invalidate();
        };
        const float from = state.zoom > 0 ? state.zoom : 0.5f;
        toolui::ButtonProps fit;
        fit.name = "editor.ai.sheets.fit"_k;
        fit.tooltip = "editor.ai.sheets.fitTip"_k;
        if (button("fit", "review:zoom-fit", fit)) zoomed(0);
        toolui::ButtonProps smaller;
        smaller.name = "editor.ai.sheets.smaller"_k;
        if (button("smaller", "review:zoom-out", smaller)) zoomed(std::max(kMinZoom, from / kZoomStep));
        toolui::ButtonProps bigger;
        bigger.name = "editor.ai.sheets.bigger"_k;
        if (button("bigger", "review:zoom-in", bigger)) zoomed(std::min(kMaxZoom, from * kZoomStep));
        toolui::ButtonProps actual;
        actual.name = "editor.ai.sheets.actual"_k;
        actual.tooltip = "editor.ai.sheets.actualTip"_k;
        if (button("actual", "review:zoom-actual", actual)) zoomed(1.0f);
        if (state.zoom > 0)
            line("percent",
                 {"editor.ai.sheets.percent"_k, Json{{"percent", int(std::lround(double(state.zoom) * 100.0))}}},
                 ColorRole::TextDim);
        ui.close();
    }

    // sheet.png with a button over each thumbnail; the selected one and the picked one are framed.
    void picture(const ReviewSheetView& s, std::string_view body) {
        const std::filesystem::path sheetDir = project / fs::path_from_utf8(std::string(kReviewDir) + "/" + s.id);
        const std::string rel = safe_rel(s.picture);
        const ReviewPicture p =
            host.picture("sheet", rel.empty() ? sheetDir / "sheet.png" : project / fs::path_from_utf8(rel),
                         kReviewSheetMaxSide, false, true);
        if (!p.error.empty()) {
            line("failed", {"editor.ai.sheets.failed"_k, Json{{"why", p.error}}}, ColorRole::Danger);
            return;
        }
        if (p.view == 0) {
            line("loading", "editor.ai.sheets.loading"_k, ColorRole::TextDim);
            return;
        }
        const int w = s.width > 0 ? s.width : int(p.width), h = s.height > 0 ? s.height : int(p.height);
        const float uiScale = std::max(0.25f, ui.scale());
        const Rect room = ui.last_rect(body);
        if (room.w <= 0) ui.invalidate();                                   // the next build knows its room
        const float margin = 2.0f * ui.theme().space(Space::X8) * uiScale;  // the frames and a scrollbar
        const float scale = state.zoom > 0 ? state.zoom
                                           : review_fit_scale(w, h, room.w > 0 ? room.w - margin : 300.0f,
                                                              room.h > 0 ? room.h - margin : 300.0f);
        const float width = float(w) * scale, height = float(h) * scale;

        // The canvas is as big as the node it frames ends up (the layout snaps to whole pixels).
        auto canvas = std::make_shared<toolui::Canvas>();
        const Rect was = ui.last_rect(ui.child_id("picture"));
        canvas->width = std::abs(was.w - width) < 2.0f ? was.w : width;
        canvas->height = std::abs(was.h - height) < 2.0f ? was.h : height;
        const float thick = 3.0f * uiScale;
        const auto frame = [&](const ReviewItemView& it, ColorRole role, float out) {
            const float x = float(it.x) * scale - out, y = float(it.y) * scale - out;
            const float fw = float(it.w) * scale + 2 * out, fh = float(it.h) * scale + 2 * out;
            const Color color = ui.theme().color(role);
            canvas->over.push_back({{x, y, fw, thick}, color});
            canvas->over.push_back({{x, y + fh - thick, fw, thick}, color});
            canvas->over.push_back({{x, y, thick, fh}, color});
            canvas->over.push_back({{x + fw - thick, y, thick, fh}, color});
        };
        if (const ReviewItemView* it = s.item(s.picked_n())) frame(*it, ColorRole::Ok, 0.0f);
        if (const ReviewItemView* it = s.item(state.selected)) frame(*it, ColorRole::SelectedLine, thick);

        toolui::NodeDesc image;
        image.role = toolui::Role::Group;
        image.name = "editor.ai.sheets.picture"_k;
        image.decor.picture = p.view;
        image.decor.pictureSize = {p.width, p.height};
        image.decor.nearest = scale * float(w) / std::max(1.0f, p.width) >= 1.0f;  // blown up: sharp pixels
        image.canvas = canvas;
        image.layout.width = width / uiScale;
        image.layout.height = height / uiScale;
        image.layout.shrink = 0.0f;
        track("review:picture", "picture");
        ui.open("picture", image);
        const int count = int(s.items.size());
        std::vector<std::string> ids(std::size_t(count) + 1);
        for (const ReviewItemView& it : s.items)
            if (it.n >= 1 && it.n <= count) ids[std::size_t(it.n)] = ui.child_id("i" + std::to_string(it.n));
        for (const ReviewItemView& it : s.items) {
            if (it.w <= 0 || it.h <= 0 || it.n < 1 || it.n > count) continue;
            const std::string key = "i" + std::to_string(it.n);
            toolui::NodeDesc item;
            item.kind = "aiSheetItem";
            item.role = toolui::Role::Button;
            item.name = literal_text("#" + std::to_string(it.n) + " " + it.label);
            std::string tip = "#" + std::to_string(it.n) + " " + it.label + "\n" + it.info;
            if (!it.ok)
                tip += "\n" + std::string(ui.strings().resolve(
                                  toolui::Text("editor.review.say.couldNotBeDrawn"_k, Json{{"why", it.error}})));
            item.tooltip = literal_text(tip);
            item.selected = it.n == state.selected;
            item.input.click = item.input.focus = item.input.hover = item.input.arrows = true;
            if (it.n <= 9) item.input.shortcut = toolui::parse_shortcut(std::to_string(it.n)).value();
            item.decor.skin = toolui::Skin::Plain;
            item.placed = toolui::Placed{{float(it.x) * scale, float(it.y) * scale}, 1.0f};
            item.layout.width = std::max(1.0f, float(it.w) * scale / uiScale);
            item.layout.height = std::max(1.0f, float(it.h) * scale / uiScale);
            track("review:item:" + std::to_string(it.n), key);
            ui.leaf(key, item);
            press(s, it.n, ids);
        }
        ui.close();
        if (state.focus) {
            const int to = state.selected >= 1 && state.selected <= count ? state.selected : 1;
            if (to <= count) ui.set_focus(ids[std::size_t(to)]);
            state.focus = false;
            ui.invalidate();
        }
    }

    // A press selects; a press of the selected one (Enter on it, a double click) asks to pick. The arrows move.
    void press(const ReviewSheetView& s, int n, const std::vector<std::string>& ids) {
        const toolui::Response r = ui.response(ids[std::size_t(n)]);
        const int count = int(s.items.size());
        if (r.clicked()) {
            if (state.selected == n) {
                if (host.pick) host.pick(n);
            } else {
                state.selected = n;
                ui.set_focus(ids[std::size_t(n)]);
            }
            ui.invalidate();
        }
        for (const toolui::FieldInput& in : r.input) {
            if (in.kind != toolui::FieldInput::Kind::Key) continue;
            std::optional<ReviewMove> move;
            if (in.key == toolui::UiKey::Left) move = ReviewMove::Left;
            if (in.key == toolui::UiKey::Right) move = ReviewMove::Right;
            if (in.key == toolui::UiKey::Up) move = ReviewMove::Up;
            if (in.key == toolui::UiKey::Down) move = ReviewMove::Down;
            if (!move) continue;
            state.selected = review_move_selection(state.selected, count, s.columns, *move);
            if (state.selected >= 1 && state.selected <= count) ui.set_focus(ids[std::size_t(state.selected)]);
            ui.invalidate();
        }
    }

    void sheet_tab(const ReviewSheetView& s) {
        toolui::ScrollAreaProps area;
        area.name = "editor.ai.sheets.sheet"_k;
        area.axis = toolui::ScrollAxis::Both;
        area.layout.grow = 1.0f;
        area.layout.minHeight = 0.0f;
        const std::string body = ui.child_id("body");
        toolui::scroll_area_begin(ui, "body", area);
        header(s);
        zoom_row();
        picture(s, body);
        toolui::scroll_area_end(ui);

        // The selection and the pick stay in sight under it.
        const ReviewItemView* sel = s.item(state.selected);
        track("review:selection", "selection");
        if (sel)
            line("selection", literal_text("#" + std::to_string(sel->n) + " " + sel->label + "   " + sel->info));
        else
            line("selection", "editor.ai.sheets.choose"_k, ColorRole::TextDim);
        ui.row("pickRow", wrapped_row());
        const toolui::Text refusal = sel && host.refusal ? host.refusal(sel->n) : toolui::Text();
        toolui::ButtonProps pick;
        pick.name = sel ? toolui::Text("editor.ai.sheets.pick"_k, Json{{"n", sel->n}})
                        : toolui::Text("editor.ai.sheets.pickNone"_k);
        pick.style = toolui::ButtonStyle::Primary;
        pick.enabled = sel && refusal.empty();
        pick.tooltip = "editor.ai.sheets.pickTip"_k;
        pick.reason = sel ? refusal : toolui::Text("editor.ai.sheets.choose"_k);
        if (button("pick", "review:pick", pick) && sel && host.pick) host.pick(sel->n);
        line("keys", "editor.ai.sheets.keys"_k, ColorRole::TextDim);
        ui.close();
        outcome();
    }

    // What the last pick did.
    void outcome() {
        if (state.pickMessage.empty()) return;
        track("review:pick-message", "message");
        line("message", state.pickMessage, state.pickBad ? ColorRole::Danger : ColorRole::Ok);
        for (std::size_t i = 0; i < state.pickLines.size() && i < kReviewPickLinesShown; ++i)
            line("line" + std::to_string(i), state.pickLines[i], ColorRole::TextDim);
        if (state.pickLines.size() <= kReviewPickLinesShown) return;
        // The warnings of a pick are not kept in the sheet's manifest, so History cannot show them: the line that says
        // how many are hidden carries them in its tooltip.
        std::string rest;
        for (std::size_t i = kReviewPickLinesShown;
             i < state.pickLines.size() && i < kReviewPickLinesShown + kHiddenInTooltip; ++i)
            rest += std::string(rest.empty() ? "" : "\n") + std::string(ui.strings().resolve(state.pickLines[i]));
        if (state.pickLines.size() > kReviewPickLinesShown + kHiddenInTooltip) rest += "\n...";
        toolui::NodeDesc more;
        more.role = toolui::Role::Text;
        more.name =
            more.text = {"editor.ai.sheets.more"_k, Json{{"count", state.pickLines.size() - kReviewPickLinesShown}}};
        more.tooltip = literal_text(rest);
        more.decor.ink = ColorRole::TextDim;
        more.input.hover = true;
        track("review:pick-more", "more");
        ui.leaf("more", more);
    }

    // ---- Compare ------------------------------------------------------------------------------------------------------

    void numbers(const ReviewSheetView& s, std::string_view key, const toolui::Text& label, int& value, char side) {
        ui.row(key, wrapped_row());
        line("label", label, ColorRole::TextDim);
        for (const ReviewItemView& it : s.items) {
            toolui::ButtonProps props;
            props.name = literal_text(std::to_string(it.n));
            props.style = toolui::ButtonStyle::Toggle;
            props.on = value == it.n;
            props.tooltip = literal_text("#" + std::to_string(it.n) + " " + it.label);
            const std::string name = std::string("review:cmp-") + side + ":" + std::to_string(it.n);
            if (button(std::to_string(it.n), name, props) && value != it.n) {
                value = it.n;
                ui.invalidate();
            }
        }
        ui.close();
    }

    void column(const ReviewSheetView& s, std::string_view key, int n, char side) {
        toolui::Layout col;
        col.grow = 1.0f;
        col.minWidth = 0.0f;
        col.gap = Space::X4;
        ui.column(key, col);
        const ReviewItemView* it = s.item(n);
        if (!it) {
            line("none", "editor.ai.sheets.noNumber"_k, ColorRole::TextDim);
            ui.close();
            return;
        }
        const std::string tail(1, side);
        track("review:cmp-title-" + tail, "title");
        line("title", literal_text("#" + std::to_string(it->n) + " " + it->label));
        // The candidate's own picture when asked and readable, else its thumbnail.
        ReviewPicture shown;
        bool have = false;
        const std::string src = it->type == "image" ? safe_rel(it->source) : std::string();
        if (state.compareSource && !src.empty()) {
            // While a pick waits or runs it may move this file: no new read (Windows cannot move a file that is open);
            // a picture already on the GPU is still shown.
            shown = host.picture("src:" + std::to_string(n), project / fs::path_from_utf8(src), kReviewCompareMaxSide,
                                 true, !state.pickBusy);
            have = shown.error.empty() && (shown.view != 0 || !state.pickBusy);
        }
        const std::string thumb = safe_rel(it->thumb);
        if (!have && !thumb.empty()) {
            shown = host.picture("thumb:" + std::to_string(n),
                                 project / fs::path_from_utf8(std::string(kReviewDir) + "/" + s.id) /
                                     fs::path_from_utf8(thumb),
                                 kReviewThumbMaxSide, false, true);
            have = true;
        }
        if (!have) {
            line("picture", "editor.ai.sheets.noPicture"_k, ColorRole::TextDim);
        } else if (!shown.error.empty()) {
            line("picture", shown.error, ColorRole::Danger);
        } else if (shown.view == 0) {
            line("picture", "editor.ai.sheets.loading"_k, ColorRole::TextDim);
        } else {
            toolui::NodeDesc image;
            image.role = toolui::Role::Group;
            image.name = literal_text("#" + std::to_string(it->n) + " " + it->label);
            image.decor.picture = shown.view;
            image.decor.pictureSize = {shown.width, shown.height};
            image.decor.nearest = shown.width < kCompareHeight;  // small pictures are blown up: sharp pixels
            image.layout.height = kCompareHeight;
            image.layout.shrink = 0.0f;
            track("review:cmp-picture-" + tail, "picture");
            ui.leaf("picture", image);
        }
        line("info", literal_text(it->info), ColorRole::TextDim);
        if (!it->ok) line("broken", {"editor.ai.sheets.broken"_k, Json{{"why", it->error}}}, ColorRole::Danger);
        const toolui::Text refusal = host.refusal ? host.refusal(n) : toolui::Text();
        toolui::ButtonProps pick;
        pick.name = {"editor.ai.sheets.pick"_k, Json{{"n", n}}};
        pick.enabled = refusal.empty();
        pick.tooltip = "editor.ai.sheets.pickTip"_k;
        pick.reason = refusal;
        if (button("pick", "review:cmp-pick-" + tail, pick) && host.pick) {
            state.selected = n;
            host.pick(n);
        }
        ui.close();
    }

    void compare_tab(const ReviewSheetView& s) {
        if (s.items.empty()) {
            line("empty", "editor.ai.sheets.empty"_k, ColorRole::TextDim);
            return;
        }
        toolui::ScrollAreaProps area;
        area.name = "editor.ai.sheets.compare"_k;
        area.layout.grow = 1.0f;
        area.layout.minHeight = 0.0f;
        toolui::scroll_area_begin(ui, "body", area);
        numbers(s, "left", "editor.ai.sheets.left"_k, state.compareA, 'a');
        numbers(s, "right", "editor.ai.sheets.right"_k, state.compareB, 'b');
        toolui::CheckboxProps own;
        own.name = "editor.ai.sheets.source"_k;
        own.tooltip = "editor.ai.sheets.sourceTip"_k;
        own.value = state.compareSource ? toolui::CheckState::On : toolui::CheckState::Off;
        track("review:cmp-source", "source");
        if (const auto r = toolui::checkbox(ui, "source", own); r.changed) {
            state.compareSource = r.checked;
            ui.invalidate();
        }
        toolui::Layout sides;
        sides.direction = toolui::Direction::Row;
        sides.gap = Space::X8;
        sides.shrink = 0.0f;
        ui.row("sides", sides);
        column(s, "a", state.compareA, 'a');
        column(s, "b", state.compareB, 'b');
        ui.close();
        toolui::scroll_area_end(ui);
        outcome();
    }

    // ---- History ------------------------------------------------------------------------------------------------------

    void history_tab() {
        if (state.history.empty()) {
            line("empty",
                 state.listLoaded ? toolui::Text("editor.ai.sheets.noHistory"_k)
                                  : toolui::Text("editor.ai.sheets.reading"_k),
                 ColorRole::TextDim);
            return;
        }
        toolui::ScrollAreaProps area;
        area.name = "editor.ai.sheets.history"_k;
        area.layout.grow = 1.0f;
        area.layout.minHeight = 0.0f;
        toolui::scroll_area_begin(ui, "body", area);
        for (const ReviewHistoryRow& h : state.history) {
            toolui::Layout col;
            col.gap = Space::X2;
            col.shrink = 0.0f;
            col.paddingY = Space::X4;
            ui.column(h.id, col);
            line("title", literal_text(h.id + (h.label.empty() ? std::string() : "  " + h.label)));
            std::string by = h.who;
            if (!h.at.empty()) by += (by.empty() ? "" : ", ") + h.at;
            track("review:history:" + h.id, "picked");
            line("picked", {"editor.ai.sheets.historyLine"_k,
                            Json{{"n", h.n}, {"label", h.pickedLabel}, {"count", h.count}, {"by", by}}});
            if (!h.note.empty()) line("note", {"editor.ai.sheets.historyNote"_k, Json{{"note", h.note}}});
            int i = 0;
            for (const ReviewDroppedLine& d : h.dropped) {
                toolui::NodeDesc file;
                file.role = toolui::Role::Text;
                file.name = file.text = literal_text("#" + std::to_string(d.n) + " " + d.label + ": " + d.from +
                                                     " -> " + d.to + " (" + d.status + ")");
                file.look.wrap = true;
                file.decor.ink = d.status == "moved" ? ColorRole::TextDim : ColorRole::Danger;
                file.tooltip = d.status == "moved"     ? toolui::Text("editor.ai.sheets.moved"_k)
                               : d.status == "expired" ? toolui::Text("editor.ai.sheets.expired"_k)
                                                       : toolui::Text("editor.ai.sheets.gone"_k);
                file.input.hover = true;
                ui.leaf("d" + std::to_string(i++), file);
            }
            if (h.dropped.empty()) line("noFiles", "editor.ai.sheets.noFiles"_k, ColorRole::TextDim);
            toolui::ButtonProps open;
            open.name = "editor.ai.sheets.open"_k;
            open.tooltip = "editor.ai.sheets.openTip"_k;
            open.layout.alignSelf = toolui::Align::Start;
            if (button("open", "review:history-open:" + h.id, open) && host.show) {
                host.show(h.id);
                state.tab = 0;
            }
            ui.close();
        }
        toolui::scroll_area_end(ui);
    }

    void declare() {
        toolui::Layout root;
        root.grow = 1.0f;
        root.minHeight = 0.0f;
        root.gap = Space::X4;
        root.paddingX = root.paddingY = Space::X8;
        toolui::NodeDesc scope;
        scope.role = toolui::Role::Group;
        scope.name = "editor.ai.sheets.title"_k;
        scope.layout = root;
        scope.input.shortcutScope = true;  // 1-9 press the thumbnails while the keyboard is in here
        track("review:window", "sheets");
        ui.open("sheets", scope);
        ui.row("top", wrapped_row());
        toolui::ButtonProps back;
        back.name = "editor.ai.panel.back"_k;
        back.icon = toolui::Icon::ChevronLeft;
        back.tooltip = "editor.ai.panel.backTip"_k;
        if (button("back", "review:back", back) && host.back) host.back();
        toolui::ButtonProps refresh;
        refresh.name = "editor.ai.sheets.refresh"_k;
        refresh.icon = toolui::Icon::Refresh;
        refresh.tooltip = "editor.ai.sheets.refreshTip"_k;
        if (button("refresh", "review:refresh", refresh) && host.refresh) host.refresh();
        if (state.listLoading) line("busy", "editor.ai.sheets.reading"_k, ColorRole::TextDim);
        ui.close();
        list();
        tabs();
        if (state.tab != 0 || (!state.sheet && !state.sheetError.empty()))
            state.focus = false;  // nothing to give it to
        if (state.tab == 2)
            history_tab();
        else if (!state.sheet) {
            if (state.sheetLoading)
                line("sheetState", "editor.ai.sheets.reading"_k, ColorRole::TextDim);
            else if (!state.sheetError.empty())
                line("sheetState", literal_text(state.sheetError), ColorRole::Danger);
            else if (!state.rows.empty())
                line("sheetState", "editor.ai.sheets.chooseSheet"_k, ColorRole::TextDim);
        } else if (state.tab == 1) {
            compare_tab(*state.sheet);
        } else {
            sheet_tab(*state.sheet);
        }
        ui.close();
    }
};

}  // namespace

void declare_review(toolui::Ui& ui, ReviewState& state, const std::filesystem::path& project,
                    const ReviewViewHost& host, ReviewNodes& nodes) {
    View{ui, state, project, host, nodes}.declare();
}

ReviewPickChoice declare_review_pick(toolui::Ui& ui, const ReviewSheetView& sheet, int n, const ReviewPickPlan& plan,
                                     bool& keepFiles, std::string& note, ReviewNodes& nodes) {
    toolui::DialogProps props;
    props.title = "editor.ai.sheets.confirmTitle"_k;
    const ReviewItemView* it = sheet.item(n);
    props.message = {"editor.ai.sheets.confirmLead"_k,
                     Json{{"n", n}, {"label", it ? it->label : std::string()}, {"id", sheet.id}}};
    props.layout.width = 560.0f;
    props.buttons.push_back({.key = "cancel", .name = "editor.ai.sheets.cancel"_k, .cancel = true});
    toolui::DialogButton go;
    go.key = "pick";
    go.name = {"editor.ai.sheets.confirm"_k, Json{{"n", n}}};
    go.primary = true;
    go.enabled = plan.error.empty();
    go.reason = plan.error;
    props.buttons.push_back(go);
    std::string keepId, noteId, movesId;
    const toolui::DialogResult result = toolui::dialog(ui, "ai-review-pick", props, [&](toolui::DialogResult& r) {
        ReviewState unused;
        const std::filesystem::path none;
        const ReviewViewHost host;
        View view{ui, unused, none, host, nodes};
        if (plan.command == "assets.pick")
            view.line("assets", {"editor.ai.sheets.assetsPick"_k, Json{{"slot", sheet.slot}}});
        if (!plan.error.empty()) view.line("error", plan.error, ColorRole::Danger);
        if (plan.moves.empty()) {
            view.line("still",
                      keepFiles ? toolui::Text("editor.ai.sheets.noMove"_k)
                                : toolui::Text("editor.ai.sheets.noCandidates"_k),
                      ColorRole::TextDim);
        } else {
            view.track("review:confirm-moves", "moves");
            view.line("moves", {"editor.ai.sheets.moves"_k, Json{{"count", plan.moves.size()},
                                                                 {"dir", sheet.dropDir},
                                                                 {"id", sheet.id},
                                                                 {"days", kReviewDroppedDays}}});
            ui.column("files", toolui::Layout{.gap = Space::X2});
            for (std::size_t i = 0; i < plan.moves.size(); ++i) {
                const ReviewMoveLine& m = plan.moves[i];
                view.line(std::to_string(i), literal_text("#" + std::to_string(m.n) + " " + m.label + "   " + m.from));
            }
            ui.close();
        }
        if (plan.canKeepFiles) {
            toolui::CheckboxProps keep;
            keep.name = "editor.ai.sheets.keep"_k;
            keep.tooltip = "editor.ai.sheets.keepTip"_k;
            keep.value = keepFiles ? toolui::CheckState::On : toolui::CheckState::Off;
            view.track("review:keep-files", "keep");
            if (const auto c = toolui::checkbox(ui, "keep", keep); c.changed) {
                keepFiles = c.checked;
                ui.invalidate();
            }
        }
        // The commands refuse a longer note: it is cut on a character boundary as it is typed or pasted.
        toolui::TextFieldProps field;
        field.name = "editor.ai.sheets.note"_k;
        field.value = note;
        field.placeholder = "editor.ai.sheets.noteHint"_k;
        field.tooltip = {"editor.ai.sheets.noteTip"_k, Json{{"bytes", kReviewNoteMaxBytes}}};
        view.track("review:note", "note");
        const toolui::TextFieldResult typed = toolui::text_field(ui, "note", field);
        if (typed.changed) {
            note = review_cut_note(typed.value);
            ui.invalidate();
        }
        if (typed.submitted) r.submit = true;
    });
    if (result.node != toolui::kNoNode) {
        const std::string id(ui.node(result.node).id);
        nodes.emplace_back("review:cancel", id + "/buttons/cancel");
        nodes.emplace_back("review:confirm", id + "/buttons/pick");
        // The keyboard starts on Pick, not on the check box, so that Enter confirms as the question reads.
        if (go.enabled) ui.set_initial_focus(id + "/buttons/pick");
    }
    if (result.chosen == "pick") return ReviewPickChoice::Pick;
    return result.chosen.empty() ? ReviewPickChoice::None : ReviewPickChoice::Cancel;
}

}  // namespace fa::editor
