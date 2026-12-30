// The forms beside the diagram of the "Graph" view: what is selected (a state, a blend space, a transition, the level), the
// parameters, the layers and their bone masks, anim.check's findings and the running machine. Every change is one command
// call through the model, made when the edit of a field ends.
#include "anim_graph_panel.h"

#include <algorithm>
#include <cctype>
#include <charconv>
#include <chrono>
#include <cmath>
#include <format>
#include <limits>

#include "anim_graph_parts.h"
#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/scene/anim_blend.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_layers.h"
#include "fa/scene/components.h"
#include "fa/toolui/canvas.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
namespace menus = toolui::menus;
using animgraph::collect_names;
using animgraph::flag;
using animgraph::get;
using animgraph::note_line;
using animgraph::number;
using animgraph::row_layout;
using animgraph::text;

namespace {

constexpr int kMaxMaskRows = 2000;

toolui::Text tr(toolui::TextKey key, Json args) { return toolui::Text(key, std::move(args)); }

float rounded(float v) { return std::round(v * 1000.0f) / 1000.0f; }
double rounded(double v) { return std::round(v * 1000.0) / 1000.0; }

std::string joined(const Json& list) {
    std::string out;
    if (list.is_array())
        for (const Json& e : list)
            if (e.is_string()) out += (out.empty() ? "" : ", ") + e.get<std::string>();
    return out;
}
Json split_list(const std::string& s) {
    Json out = Json::array();
    std::size_t from = 0;
    while (from <= s.size()) {
        std::size_t to = s.find(',', from);
        if (to == std::string::npos) to = s.size();
        std::size_t a = s.find_first_not_of(" \t", from);
        std::size_t b = s.find_last_not_of(" \t", to == 0 ? 0 : to - 1);
        if (a != std::string::npos && a < to && b != std::string::npos && b >= a) out.push_back(s.substr(a, b - a + 1));
        from = to + 1;
    }
    return out;
}

// The triggers the conditions of this level and the machines in it name.
void collect_triggers(const Json& level, int depth, std::set<std::string>& out) {
    if (depth > 16) return;
    for (const Json& t : get(level, "transitions"))
        if (const std::string when = text(t, "when"); !when.empty()) collect_names(*compile_anim_condition(when), out);
    for (const Json& s : get(level, "states"))
        if (get(s, "states").is_object()) collect_triggers(s, depth + 1, out);
}

std::vector<toolui::DropOption> options_of(const std::vector<std::string>& names) {
    std::vector<toolui::DropOption> out;
    out.reserve(names.size());
    for (const std::string& n : names) out.push_back({n, literal_text(n)});
    return out;
}

}  // namespace

// One row of a form at a time: a name, a control and, where there is a default, the button that goes back to it. A call
// returns the new value when an edit of it ended, and nothing otherwise.
struct AnimGraphPanel::Form {
    AnimGraphPanel& p;
    toolui::Ui& ui;
    toolui::Text why;  // nothing can be edited: every control that edits says so

    bool can() const { return why.empty(); }
    void mark(const std::string& at, toolui::NodeIndex index) {
        if (!at.empty()) p.mark(at, ui, index);
    }
    void note(std::string_view key, const toolui::Text& what, bool dim = true) { note_line(ui, key, what, dim); }
    void heading(std::string_view key, const toolui::Text& what) {
        toolui::LabelProps l;
        l.text = what;
        l.bold = true;
        l.wrap = true;
        l.layout.shrink = 0.0f;
        toolui::label(ui, key, l);
    }

    // True when the reset button was pressed.
    template <class Control>
    bool row(std::string_view key, const toolui::Text& name, const toolui::Text& tip, bool changed, Control&& control) {
        toolui::FormRowProps props;
        props.name = name;
        props.tooltip = tip;
        props.changed = changed;
        props.resettable = changed && can();
        return toolui::form_row(ui, key, props, std::forward<Control>(control)).reset;
    }

    struct Number {
        double value = 0.0;
        double min = -std::numeric_limits<double>::infinity(), max = std::numeric_limits<double>::infinity();
        double step = 0.0;
        int decimals = 3;
        std::optional<double> fallback;  // what the reset button gives
        bool enabled = true;
    };
    std::optional<double> number_row(const std::string& key, const std::string& at, const toolui::Text& name,
                                     const toolui::Text& tip, const Number& how) {
        std::optional<double> out;
        const std::string draft = std::string(ui.edit_target()) + "#" + key;
        const bool changed = how.fallback && std::abs(how.value - *how.fallback) > 1e-6;
        const bool reset = row(key, name, tip, changed, [&] {
            toolui::NumberFieldProps f;
            f.name = name;
            f.value = p.draftKey_ == draft ? p.draft_ : how.value;
            f.min = how.min;
            f.max = how.max;
            f.step = how.step;
            f.decimals = how.decimals;
            f.tooltip = tip;
            f.enabled = can() && how.enabled;
            f.reason = why;
            const auto r = toolui::number_field(ui, "value", f);
            mark(at, r.node);
            if (r.cancelled) {
                p.draftKey_.clear();
                ui.invalidate();
            } else if (r.changed) {
                p.draftKey_ = draft;
                p.draft_ = r.value;
                ui.invalidate();
            }
            if (r.committed) {
                p.draftKey_.clear();
                if (std::isfinite(r.value)) out = std::clamp(r.value, how.min, how.max);
                ui.invalidate();
            }
        });
        if (reset) out = how.fallback;
        return out;
    }

    // A text field: the new text when Enter was pressed in it or the keyboard left it with another one.
    std::optional<std::string> text_row(const std::string& key, const std::string& at, const toolui::Text& name,
                                        const toolui::Text& tip, const std::string& stored,
                                        const toolui::Text& placeholder = {}, bool enabled = true) {
        std::optional<std::string> out;
        row(key, name, tip, false, [&] {
            toolui::TextFieldProps f;
            f.name = name;
            f.value = stored;
            f.placeholder = placeholder;
            f.tooltip = tip;
            f.enabled = can() && enabled;
            f.reason = why;
            const auto r = toolui::text_field(ui, "value", f);
            mark(at, r.node);
            if (r.committed && r.value != stored) out = r.value;
        });
        return out;
    }

    // A field whose text is kept in `buffer` for a button beside it.
    bool buffer_row(const std::string& key, const std::string& at, const toolui::Text& name, const toolui::Text& tip,
                    std::string& buffer, const toolui::Text& placeholder = {}) {
        bool submitted = false;
        row(key, name, tip, false, [&] {
            toolui::TextFieldProps f;
            f.name = name;
            f.value = buffer;
            f.placeholder = placeholder;
            f.tooltip = tip;
            f.enabled = can();
            f.reason = why;
            const auto r = toolui::text_field(ui, "value", f);
            mark(at, r.node);
            if (r.node != toolui::kNoNode && r.value != buffer) {
                buffer = r.value;
                ui.invalidate();
            }
            submitted = r.submitted;
        });
        return submitted;
    }

    // A drop down; `list` is the prefix of the names of its rows for the autotest.
    std::optional<std::string> pick_row(const std::string& key, const std::string& at, const std::string& list,
                                        const toolui::Text& name, const toolui::Text& tip,
                                        const std::vector<toolui::DropOption>& options, const std::string& value,
                                        bool enabled = true) {
        std::optional<std::string> out;
        row(key, name, tip, false, [&] {
            toolui::DropDownProps d;
            d.name = name;
            d.options = options;
            d.value = value;
            d.tooltip = tip;
            d.enabled = can() && enabled;
            d.reason = why;
            const auto r = toolui::drop_down(ui, "value", d);
            mark(at, r.node);
            if (!list.empty() && r.node != toolui::kNoNode) p.lists_.emplace_back(list, ui.node(r.node).id);
            if (r.changed && r.value != value) out = r.value;
        });
        return out;
    }

    // A few choices side by side, or one under the other when their words do not fit beside the label (`stacked`);
    // `marks` are the names of each for the autotest.
    std::optional<std::string> choice_row(const std::string& key, const std::string& at, const toolui::Text& name,
                                          const toolui::Text& tip, const std::vector<toolui::Choice>& choices,
                                          const std::string& value, const std::vector<std::string>& marks = {},
                                          bool stacked = false) {
        std::optional<std::string> out;
        row(key, name, tip, false, [&] {
            toolui::ChoiceProps c;
            c.name = name;
            std::vector<toolui::Choice> all = choices;
            for (toolui::Choice& one : all) {
                if (!can()) one.enabled = false, one.reason = why;
                if (one.tooltip.empty()) one.tooltip = tip;
            }
            c.choices = all;
            c.value = value;
            c.tooltip = tip;
            const auto r = stacked ? toolui::radio_group(ui, "value", c) : toolui::segmented(ui, "value", c);
            mark(at, r.node);
            if (r.node != toolui::kNoNode)
                for (std::size_t i = 0; i < marks.size() && i < all.size(); ++i)
                    if (!marks[i].empty())
                        p.nodes_.emplace_back(marks[i],
                                              std::string(ui.node(r.node).id) + "/" + menus::escaped_key(all[i].key));
            if (r.changed && r.value != value) out = r.value;
        });
        return out;
    }

    std::optional<bool> check_row(const std::string& key, const std::string& at, const toolui::Text& name,
                                  const toolui::Text& tip, bool value, bool enabled = true) {
        std::optional<bool> out;
        row(key, name, tip, false, [&] {
            toolui::CheckboxProps c;
            c.name = name;
            c.hideName = true;
            c.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
            c.tooltip = tip;
            c.enabled = can() && enabled;
            c.reason = why;
            const auto r = toolui::checkbox(ui, "value", c);
            mark(at, r.node);
            if (r.changed) out = r.checked;
        });
        return out;
    }

    bool button(const std::string& key, const std::string& at, const toolui::Text& name, const toolui::Text& tip,
                bool enabled = true, toolui::ButtonStyle style = toolui::ButtonStyle::Plain,
                const toolui::Text& reason = {}) {
        toolui::ButtonProps b;
        b.name = name;
        b.tooltip = tip;
        b.style = style;
        b.enabled = enabled;
        b.reason = why.empty() ? reason : why;
        const auto r = toolui::button(ui, key, b);
        mark(at, r.node);
        return r.clicked;
    }
};

// ------------------------------------------------------------------------------------------------------------- the side --
void AnimGraphPanel::declare_side(toolui::Ui& ui) {
    if (!model_ || !model_->loaded()) return;
    plotPoints_.clear();
    ui.row("tabs", row_layout());
    const auto tab = [&](const char* key, const char* at, Tab which, const toolui::Text& name,
                         const toolui::Text& tip) {
        toolui::ButtonProps b;
        b.name = name;
        b.tooltip = tip;
        b.style = toolui::ButtonStyle::Toggle;
        b.on = tab_ == which;
        const auto r = toolui::button(ui, key, b);
        mark(at, ui, r.node);
        if (r.clicked) show_tab(which);
    };
    tab("sel", "ag:tab:sel", Tab::Selection, "editor.animgraph.tabEdit"_k, "editor.animgraph.tabEditTip"_k);
    tab("params", "ag:tab:params", Tab::Parameters, "editor.animgraph.tabParams"_k, "editor.animgraph.tabParamsTip"_k);
    tab("layers", "ag:tab:layers", Tab::Layers, "editor.animgraph.tabLayers"_k, "editor.animgraph.tabLayersTip"_k);
    tab("check", "ag:tab:check", Tab::Check,
        findings_.empty() ? toolui::Text("editor.animgraph.tabCheck"_k)
                          : tr("editor.animgraph.tabCheckCount"_k, Json::object({{"count", findings_.size()}})),
        "editor.animgraph.tabCheckTip"_k);
    tab("live", "ag:tab:live", Tab::Live, "editor.animgraph.tabLive"_k, "editor.animgraph.tabLiveTip"_k);
    ui.close();

    // What the values below are of: another selection or another document drops an edit that is under way.
    std::string of = model_->graph() + "|" + model_->entity() + "|" + model_->layer() + "|" + model_->machine() + "|" +
                     std::to_string(external_);
    for (const std::string& k : selection_.keys) of += "|" + k;
    toolui::ScrollAreaProps area;
    area.name = "editor.animgraph.forms"_k;
    area.layout.grow = 1.0f;
    area.layout.minHeight = 0.0f;
    toolui::scroll_area(ui, "body", area, [&] {
        toolui::Layout column;
        column.gap = toolui::Space::X6;
        column.shrink = 0.0f;
        ui.column(std::format("form{}", int(tab_)), column);
        ui.edit_target(of);
        Form f{*this, ui, blocked()};
        switch (tab_) {
            case Tab::Selection: declare_selection_tab(f); break;
            case Tab::Parameters: declare_params(f); break;
            case Tab::Layers: declare_layers(f); break;
            case Tab::Check: declare_check(f); break;
            case Tab::Live: declare_live(f); break;
        }
        ui.close();
    });
}

void AnimGraphPanel::declare_selection_tab(Form& f) {
    if (const int index = selected_transition(); index >= 0) {
        declare_transition_form(f, index);
        return;
    }
    const std::vector<std::string> names = selected();
    const std::string one = single_node();
    if (names.size() > 1) {
        f.heading("many", tr("editor.animgraph.manySelected"_k, Json::object({{"count", names.size()}})));
        f.ui.row("many-buttons", row_layout());
        if (f.button("duplicate", "ag:many:duplicate", "editor.animgraph.duplicate"_k,
                     "editor.animgraph.duplicateManyTip"_k, f.can()))
            duplicate();
        if (f.button("copy", "ag:many:copy", "editor.animgraph.copyNodes"_k, "editor.animgraph.copyTip"_k)) copy(f.ui);
        if (f.button("delete", "ag:many:delete", "editor.animgraph.delete"_k, "editor.animgraph.deleteManyTip"_k,
                     f.can(), toolui::ButtonStyle::Danger))
            delete_selection();
        f.ui.close();
        return;
    }
    const int i = one.empty() ? -1 : diagram_.node_of(one);
    if (i < 0) {
        declare_level_form(f);
        return;
    }
    const AnimViewNode node = diagram_.nodes()[std::size_t(i)];
    if (node.is_state()) {
        declare_state_form(f, node.name);
        return;
    }
    f.heading("special",
              literal_text(node.name == "*" ? f.ui.strings().resolve("editor.animgraph.anyState"_k) : node.name));
    f.note("about",
           node.kind == AnimNodeKind::Entry ? "editor.animgraph.aboutEntry"_k
           : node.kind == AnimNodeKind::Any ? "editor.animgraph.aboutAny"_k
                                            : "editor.animgraph.aboutExit"_k,
           false);
}

// ------------------------------------------------------------------------------------------------------------ a state --
void AnimGraphPanel::declare_state_form(Form& f, const std::string& name) {
    const Json* found = model_->state_def(model_->state_path(name));
    if (!found) {
        f.note("gone", "editor.animgraph.stateGone"_k);
        return;
    }
    const Json def = *found;  // a copy: an edit below reads the graph again
    const auto set = [&](const Json& fields) {
        if (commit(model_->set_state(name, fields))) sync_diagram();
    };
    toolui::Ui& ui = f.ui;
    if (const auto v =
            f.text_row("name", "ag:state:name", "editor.animgraph.name"_k, "editor.animgraph.nameTip"_k, name))
        if (!v->empty()) rename(name, *v);

    const Json& blend = get(def, "blend");
    const bool isMachine = get(def, "states").is_object(), isBlend = blend.is_object();
    const std::vector<std::string> numbers = param_names(true), clips = clip_names();
    const std::string firstClip = [&] {
        if (const std::string c = text(def, "clip"); !c.empty()) return c;
        for (const Json& p : get(blend, "points"))
            if (const std::string c = text(p, "clip"); !c.empty()) return c;
        return clips.empty() ? name : clips.front();
    }();
    const std::string kind = isMachine ? "machine" : isBlend ? "blend" : "clip";
    if (const auto v = f.choice_row("plays", "ag:state:kind", "editor.animgraph.plays"_k, "editor.animgraph.playsTip"_k,
                                    {{"clip", "editor.animgraph.kindClip"_k},
                                     {"blend", "editor.animgraph.kindBlend"_k},
                                     {"machine", "editor.animgraph.kindMachine"_k}},
                                    kind, {"ag:state:as-clip", "ag:state:as-blend", "ag:state:as-machine"})) {
        if (*v == "clip") {
            set(Json::object({{"clip", firstClip},
                              {"blend", nullptr},
                              {"states", nullptr},
                              {"transitions", nullptr},
                              {"entry", nullptr},
                              {"history", nullptr}}));
        } else if (*v == "blend") {
            if (numbers.empty())
                ed_.notify("editor.anim_graph_forms.say.aBlendSpaceNeedsA"_k, 1);
            else
                set(Json::object(
                    {{"blend",
                      Json::object({{"type", "1d"},
                                    {"x", numbers.front()},
                                    {"points", Json::array({Json::object({{"clip", firstClip}, {"at", 0}}),
                                                            Json::object({{"clip", firstClip}, {"at", 1}})})}})},
                     {"clip", nullptr},
                     {"states", nullptr},
                     {"transitions", nullptr},
                     {"entry", nullptr},
                     {"history", nullptr}}));
        } else {
            set(Json::object({{"states", Json::object({{"idle", Json::object({{"clip", firstClip}})}})},
                              {"entry", "idle"},
                              {"clip", nullptr},
                              {"blend", nullptr},
                              {"loop", nullptr}}));
        }
    }

    if (isMachine) {
        ui.row("machine", row_layout());
        if (f.button("open", "ag:state:open", "editor.animgraph.openMachine"_k, "editor.animgraph.openMachineTip"_k))
            enter_machine(name);
        ui.close();
    } else if (isBlend) {
        declare_blend_form(f, name, def);
    } else {
        const std::string clip = text(def, "clip");
        std::vector<std::string> choices = clips;
        if (!clip.empty() && std::find(choices.begin(), choices.end(), clip) == choices.end()) choices.push_back(clip);
        if (const auto v = f.pick_row("clip", "ag:state:clip", "ag:pick:", "editor.animgraph.clip"_k,
                                      "editor.animgraph.clipTip"_k, options_of(choices), clip))
            set(Json::object({{"clip", *v}}));
        if (const auto v = f.text_row("clipName", "ag:state:clipname", "editor.animgraph.otherClip"_k,
                                      "editor.animgraph.otherClipTip"_k, clip))
            if (!v->empty()) set(Json::object({{"clip", *v}}));
        const std::string file = clip_file(clip);
        if (!file.empty()) {
            const bool additive = clip_additive(file);
            f.note("file", additive ? tr("editor.animgraph.additiveFile"_k, Json::object({{"file", file}}))
                                    : literal_text(file));
            ui.row("clip-buttons", row_layout());
            if (f.button("openclip", "ag:state:openclip", "editor.animgraph.openClip"_k,
                         "editor.animgraph.openClipTip"_k))
                ed_.open_anim3d_clip(file, "");
            ui.close();
        }
    }
    if (!isMachine) {
        const Json& loop = get(def, "loop");
        if (const auto v =
                f.choice_row("loop", "ag:state:loop", "editor.animgraph.loop"_k, "editor.animgraph.loopTip"_k,
                             {{"clip", "editor.animgraph.loopClip"_k},
                              {"loop", "editor.animgraph.loops"_k},
                              {"once", "editor.animgraph.once"_k}},
                             !loop.is_boolean() ? "clip"
                             : loop.get<bool>() ? "loop"
                                                : "once",
                             {"", "ag:state:loops", "ag:state:once"}, true))
            set(Json::object({{"loop", *v == "clip" ? Json() : Json(*v == "loop")}}));

        const Json& speed = get(def, "speed");
        const std::string by = speed.is_string() ? "param" : speed.is_object() ? "scaled" : "number";
        const toolui::Text noNumbers = "editor.animgraph.needsNumber"_k;
        std::vector<toolui::Choice> ways{{"number", "editor.animgraph.speedNumber"_k},
                                         {"param", "editor.animgraph.speedParam"_k},
                                         {"scaled", "editor.animgraph.speedScaled"_k}};
        if (numbers.empty())
            for (std::size_t i = 1; i < ways.size(); ++i) ways[i].enabled = false, ways[i].reason = noNumbers;
        if (const auto v = f.choice_row("speedby", "ag:state:speedby", "editor.animgraph.speedBy"_k,
                                        "editor.animgraph.speedByTip"_k, ways, by, {}, true)) {
            if (*v == "number")
                set(Json::object({{"speed", nullptr}}));
            else if (!numbers.empty())
                set(Json::object(
                    {{"speed", *v == "param" ? Json(numbers.front()) : Json::object({{"param", numbers.front()}})}}));
        }
        if (by == "number") {
            const double now = speed.is_number() ? double(number(def, "speed", 1.0f)) : 1.0;
            if (const auto v =
                    f.number_row("speed", "ag:state:speed", "editor.animgraph.speed"_k, "editor.animgraph.speedTip"_k,
                                 {.value = now, .step = 0.01, .fallback = 1.0}))
                set(Json::object({{"speed", std::abs(*v - 1.0) < 1e-6 ? Json() : Json(rounded(*v))}}));
        } else if (by == "param") {
            if (const auto v =
                    f.pick_row("speedparam", "ag:state:speedparam", "ag:pick:", "editor.animgraph.parameter"_k,
                               "editor.animgraph.speedParamTip"_k, options_of(numbers), speed.get<std::string>()))
                set(Json::object({{"speed", *v}}));
        } else {
            const auto write = [&](const char* key, const Json& value) {
                Json next = speed;
                if (value.is_null())
                    next.erase(key);
                else
                    next[key] = value;
                set(Json::object({{"speed", next}}));
            };
            if (const auto v =
                    f.pick_row("speedparam", "ag:state:speedparam", "ag:pick:", "editor.animgraph.parameter"_k,
                               "editor.animgraph.speedFromTip"_k, options_of(numbers), text(speed, "param")))
                write("param", *v);
            for (const char* key : {"scale", "min", "max"}) {
                const bool scale = std::string_view(key) == "scale";
                const double none = scale ? 1.0 : std::string_view(key) == "min" ? 0.0 : 10.0;
                const bool set_ = get(speed, key).is_number();
                const toolui::Text label = scale                            ? "editor.animgraph.scale"_k
                                           : std::string_view(key) == "min" ? "editor.animgraph.min"_k
                                                                            : "editor.animgraph.max"_k;
                if (const auto v =
                        f.number_row(key, std::string("ag:state:") + key, label,
                                     scale ? "editor.animgraph.scaleTip"_k : "editor.animgraph.rangeTip"_k,
                                     {.value = set_ ? double(number(speed, key, 0.0f)) : none, .step = 0.01}))
                    write(key, rounded(*v));
            }
        }
    }
    for (const char* key : {"onEnter", "onExit"}) {
        const bool entering = std::string_view(key) == "onEnter";
        if (const auto v = f.text_row(key, entering ? "ag:state:onenter" : "ag:state:onexit",
                                      entering ? "editor.animgraph.onEnter"_k : "editor.animgraph.onExitEvent"_k,
                                      entering ? "editor.animgraph.onEnterTip"_k : "editor.animgraph.onExitEventTip"_k,
                                      text(def, key), "editor.animgraph.eventHint"_k))
            set(Json::object({{key, v->empty() ? Json() : Json(*v)}}));
    }

    ui.row("start-row", row_layout());
    const bool isStart = [&] {
        const Json& entry = model_->level_entry();
        return entry.is_string() && entry.get<std::string>() == name;
    }();
    if (f.button("start", "ag:state:start", "editor.animgraph.setStart"_k, "editor.animgraph.setStartTip"_k,
                 f.can() && !isStart, toolui::ButtonStyle::Plain, "editor.animgraph.isStart"_k))
        if (commit(model_->set_start(name))) sync_diagram();
    if (f.button("duplicate", "ag:state:duplicate", "editor.animgraph.duplicate"_k, "editor.animgraph.duplicateTip"_k,
                 f.can()))
        duplicate();
    if (f.button("delete", "ag:state:delete", "editor.animgraph.delete"_k, "editor.animgraph.deleteStateTip"_k, f.can(),
                 toolui::ButtonStyle::Danger))
        delete_selection();
    ui.close();
    std::vector<std::string> targets;
    for (const AnimViewNode& n : diagram_.nodes())
        if ((n.is_state() && n.name != name) || n.kind == AnimNodeKind::Exit) targets.push_back(n.name);
    if (const auto v = f.pick_row("newto", "ag:state:newto", "ag:to:", "editor.animgraph.newTransition"_k,
                                  "editor.animgraph.newTransitionTip"_k, options_of(targets), ""))
        finish_link(name, *v, false);
}

// --------------------------------------------------------------------------------------------------------- blend space --
void AnimGraphPanel::declare_blend_form(Form& f, const std::string& name, const Json& def) {
    toolui::Ui& ui = f.ui;
    const Json blend = get(def, "blend");
    const bool twoD = text(blend, "type") == "2d", grid = twoD && text(blend, "space") == "grid";
    const std::vector<std::string> numbers = param_names(true), clips = clip_names();
    const Json points = get(blend, "points").is_array() ? get(blend, "points") : Json::array();
    const auto write = [&](const Json& next) {
        if (commit(model_->set_state(name, Json::object({{"blend", next}})))) sync_diagram();
    };
    const auto at_of = [&](const Json& point, int axis) {
        const Json& at = get(point, "at");
        if (at.is_number()) return axis == 0 ? at.get<double>() : 0.0;
        if (at.is_array() && at.size() > std::size_t(axis) && at[std::size_t(axis)].is_number())
            return at[std::size_t(axis)].get<double>();
        return 0.0;
    };

    if (const auto v =
            f.choice_row("kind", "ag:blend:kind", "editor.animgraph.blendKind"_k, "editor.animgraph.blendKindTip"_k,
                         {{"1d", "editor.animgraph.blend1d"_k}, {"2d", "editor.animgraph.blend2d"_k}},
                         twoD ? "2d" : "1d", {"", "ag:blend:2d"})) {
        Json next = blend;
        next["type"] = *v;
        if (*v == "1d") {
            next.erase("y");
            next.erase("space");
            std::vector<Json> sorted(points.begin(), points.end());
            std::stable_sort(sorted.begin(), sorted.end(),
                             [&](const Json& a, const Json& b) { return at_of(a, 0) < at_of(b, 0); });
            double last = -std::numeric_limits<double>::infinity();
            Json list = Json::array();
            for (Json point : sorted) {
                double x = rounded(std::clamp(at_of(point, 0), -1.0e9, 1.0e9));
                if (x <= last) x = last + 1.0;
                last = x;
                point["at"] = x;
                list.push_back(std::move(point));
            }
            next["points"] = list;
        } else {
            std::string y;
            for (const std::string& n : numbers)
                if (n != text(blend, "x")) {
                    y = n;
                    break;
                }
            next["y"] = y.empty() ? text(blend, "x") : y;
            Json list = points;
            for (std::size_t i = 0; i < list.size(); ++i)
                if (list[i].is_object()) list[i]["at"] = Json::array({at_of(list[i], 0), int(i % 2)});
            next["points"] = list;
        }
        write(next);
    }
    if (const auto v =
            f.pick_row("x", "ag:blend:x", "ag:pick:", twoD ? "editor.animgraph.axisX"_k : "editor.animgraph.by"_k,
                       "editor.animgraph.axisXTip"_k, options_of(numbers), text(blend, "x"))) {
        Json next = blend;
        next["x"] = *v;
        write(next);
    }
    if (twoD) {
        if (const auto v = f.pick_row("y", "ag:blend:y", "ag:pick:", "editor.animgraph.axisY"_k,
                                      "editor.animgraph.axisYTip"_k, options_of(numbers), text(blend, "y"))) {
            Json next = blend;
            next["y"] = *v;
            write(next);
        }
        const std::string space = text(blend, "space").empty() ? "cartesian" : text(blend, "space");
        if (const auto v = f.pick_row("space", "ag:blend:space", "ag:blend:space:", "editor.animgraph.space"_k,
                                      "editor.animgraph.spaceTip"_k,
                                      {{"cartesian", "editor.animgraph.cartesian"_k},
                                       {"directional", "editor.animgraph.directional"_k},
                                       {"grid", "editor.animgraph.grid"_k}},
                                      space)) {
            Json next = blend;
            if (*v == "cartesian")
                next.erase("space");
            else
                next["space"] = *v;
            write(next);
        }
    }
    if (const auto v = f.check_row("sync", "ag:blend:sync", "editor.animgraph.syncPhases"_k,
                                   "editor.animgraph.syncPhasesTip"_k, flag(blend, "sync"))) {
        Json next = blend;
        if (*v)
            next["sync"] = true;
        else
            next.erase("sync");
        write(next);
    }

    declare_blend_plot(f, name, blend);

    for (std::size_t i = 0; i < points.size() && i < kMaxBlendPoints; ++i) {
        const Json point = points[i];
        const std::string n = std::to_string(i);
        ui.column("point" + n, [] {
            toolui::Layout l;
            l.gap = toolui::Space::X4;
            l.shrink = 0.0f;
            return l;
        }());
        f.heading("title", tr("editor.animgraph.pointN"_k, Json::object({{"n", i + 1}})));
        const auto change = [&](const char* key, const Json& value) {
            Json next = blend;
            if (value.is_null())
                next["points"][i].erase(key);
            else
                next["points"][i][key] = value;
            write(next);
        };
        const std::string clip = text(point, "clip");
        std::vector<std::string> choices = clips;
        if (!clip.empty() && std::find(choices.begin(), choices.end(), clip) == choices.end()) choices.push_back(clip);
        if (const auto v = f.pick_row("clip", "ag:blend:clip" + n, "ag:pick:", "editor.animgraph.clip"_k,
                                      "editor.animgraph.pointClipTip"_k, options_of(choices), clip))
            change("clip", *v);
        if (const auto v = f.number_row("x", "ag:blend:x" + n, "editor.animgraph.axisX"_k,
                                        "editor.animgraph.pointXTip"_k, {.value = at_of(point, 0), .step = 0.05}))
            change("at", twoD ? Json::array({rounded(*v), rounded(at_of(point, 1))}) : Json(rounded(*v)));
        if (twoD)
            if (const auto v = f.number_row("y", "ag:blend:y" + n, "editor.animgraph.axisY"_k,
                                            "editor.animgraph.pointYTip"_k, {.value = at_of(point, 1), .step = 0.05}))
                change("at", Json::array({rounded(at_of(point, 0)), rounded(*v)}));
        if (const auto v = f.number_row("speed", "ag:blend:speed" + n, "editor.animgraph.speed"_k,
                                        "editor.animgraph.pointSpeedTip"_k,
                                        {.value = double(number(point, "speed", 1.0f)),
                                         .min = 0.01,
                                         .max = 100.0,
                                         .step = 0.01,
                                         .fallback = 1.0}))
            change("speed", std::abs(*v - 1.0) < 1e-6 ? Json() : Json(rounded(*v)));
        ui.row("remove-row", row_layout());
        if (f.button("remove", "ag:blend:remove" + n, "editor.animgraph.removePoint"_k,
                     "editor.animgraph.removePointTip"_k, f.can() && points.size() > 1, toolui::ButtonStyle::Danger,
                     "editor.animgraph.lastPoint"_k)) {
            Json next = blend;
            next["points"].erase(i);
            write(next);
        }
        ui.close();
        ui.close();
    }
    ui.row("add-point", row_layout());
    const bool room = points.size() < kMaxBlendPoints;
    const toolui::Text full = "editor.animgraph.blendFull"_k;
    if (grid) {
        for (int axis = 0; axis < 2; ++axis)
            if (f.button(axis == 0 ? "column" : "row", axis == 0 ? "ag:blend:addcolumn" : "ag:blend:addrow",
                         axis == 0 ? "editor.animgraph.addColumn"_k : "editor.animgraph.addRow"_k,
                         "editor.animgraph.addLineTip"_k, f.can() && room, toolui::ButtonStyle::Plain, full)) {
                std::set<double> across;
                double top = 0.0;
                for (const Json& p : points) {
                    across.insert(at_of(p, 1 - axis));
                    top = std::max(top, at_of(p, axis));
                }
                if (across.empty()) across.insert(0.0);
                Json next = blend;
                if (!next["points"].is_array()) next["points"] = Json::array();
                for (const double other : across) {
                    if (next["points"].size() >= kMaxBlendPoints) break;
                    const double x = axis == 0 ? top + 1.0 : other, y = axis == 0 ? other : top + 1.0;
                    next["points"].push_back(
                        Json::object({{"clip", clips.empty() ? name : clips.front()}, {"at", Json::array({x, y})}}));
                }
                write(next);
            }
    } else if (f.button("add", "ag:blend:add", "editor.animgraph.addPoint"_k, "editor.animgraph.addPointTip"_k,
                        f.can() && room, toolui::ButtonStyle::Plain, full)) {
        double top = 0.0;
        for (const Json& p : points) top = std::max(top, at_of(p, 0));
        Json next = blend;
        if (!next["points"].is_array()) next["points"] = Json::array();
        next["points"].push_back(Json::object({{"clip", clips.empty() ? name : clips.front()},
                                               {"at", twoD ? Json(Json::array({top + 1.0, 0.0})) : Json(top + 1.0)}}));
        write(next);
    }
    ui.close();
}

// The points on a ruler (1d) or a plane (2d). A point is dragged to move it, and written once when let go; a press on
// the empty plot, or an arrow, tries a value: each circle grows with the weight its clip would have there.
void AnimGraphPanel::declare_blend_plot(Form& f, const std::string& name, const Json& blend) {
    toolui::Ui& ui = f.ui;
    AnimBlendDef def;
    const std::vector<AnimGraphIssue> issues = read_anim_blend(blend, "", def);
    const bool twoD = def.twoD;
    if (plotState_ != model_->state_path(name)) {
        plotState_ = model_->state_path(name);
        plotDrag_ = -1;
        previewSet_ = false;
        previewX_ = previewY_ = 0.0;
    }
    std::vector<Vec2> stored;
    for (const AnimBlendPoint& p : def.points) stored.push_back(Vec2{p.x, p.y});
    if (plotDrag_ >= int(stored.size())) plotDrag_ = -1;

    // The range stays that of the stored points while one is dragged.
    Vec2 lo{0.0f, 0.0f}, hi{0.0f, 0.0f};
    for (const Vec2 p : stored) {
        lo = Vec2{std::min(lo.x, p.x), std::min(lo.y, p.y)};
        hi = Vec2{std::max(hi.x, p.x), std::max(hi.y, p.y)};
    }
    const float padX = std::max(0.5f, (hi.x - lo.x) * 0.12f), padY = std::max(0.5f, (hi.y - lo.y) * 0.12f);
    lo = Vec2{lo.x - padX, lo.y - padY};
    hi = Vec2{hi.x + padX, hi.y + padY};

    const std::string id = ui.child_id("plot");
    const toolui::Response response = ui.response(id);
    const Rect rect = ui.last_rect(id);
    const float scale = ui.scale();
    const float inset = 8.0f * scale;
    const float w = std::max(1.0f, rect.w - 2.0f * inset), h = std::max(1.0f, rect.h - 2.0f * inset);
    const auto to_px = [&](Vec2 v) {
        const float x = inset + (v.x - lo.x) / (hi.x - lo.x) * w;
        const float y = twoD ? inset + (hi.y - v.y) / (hi.y - lo.y) * h : rect.h * 0.5f;
        return Vec2{x, y};
    };
    const auto value_at = [&](Vec2 px) {
        const float x = lo.x + std::clamp((px.x - inset) / w, 0.0f, 1.0f) * (hi.x - lo.x);
        const float y = twoD ? hi.y - std::clamp((px.y - inset) / h, 0.0f, 1.0f) * (hi.y - lo.y) : 0.0f;
        return Vec2{std::round(x * 20.0f) / 20.0f, std::round(y * 20.0f) / 20.0f};
    };
    const auto preview = [&](Vec2 v) {
        previewSet_ = true;
        previewX_ = double(v.x);
        previewY_ = double(v.y);
        ui.invalidate();
    };

    for (const toolui::FieldInput& in : response.input) {
        if (in.kind == toolui::FieldInput::Kind::Press) {
            const Vec2 at = in.at * scale;
            plotDrag_ = -1;
            float best = 10.0f * scale;
            for (std::size_t i = 0; i < stored.size(); ++i) {
                const Vec2 d = to_px(stored[i]) - at;
                const float dist = std::sqrt(d.x * d.x + d.y * d.y);
                if (dist < best) {
                    best = dist;
                    plotDrag_ = int(i);
                }
            }
            plotPress_ = at;
            plotMoved_ = false;
            plotPlaces_ = stored;
            if (plotDrag_ < 0) preview(value_at(at));
        } else if (in.kind == toolui::FieldInput::Kind::Key && in.modifiers == 0) {
            const float stepX = (hi.x - lo.x) / 20.0f, stepY = (hi.y - lo.y) / 20.0f;
            Vec2 v{float(previewX_), float(previewY_)};
            if (in.key == toolui::UiKey::Left) v.x -= stepX;
            if (in.key == toolui::UiKey::Right) v.x += stepX;
            if (in.key == toolui::UiKey::Up && twoD) v.y += stepY;
            if (in.key == toolui::UiKey::Down && twoD) v.y -= stepY;
            preview(Vec2{rounded(std::clamp(v.x, lo.x, hi.x)), rounded(std::clamp(v.y, lo.y, hi.y))});
        }
    }
    if (response.dragCancelled) {
        plotDrag_ = -1;
        ui.invalidate();
    }
    if (plotDrag_ >= 0 && f.can() && (response.dragging || response.dragEnded)) {
        const Vec2 px = response.pointer * scale;
        const Vec2 d = px - plotPress_;
        plotMoved_ = plotMoved_ || std::abs(d.x) > 3.0f * scale || std::abs(d.y) > 3.0f * scale;
        if (plotMoved_ && plotPlaces_.size() == stored.size()) {
            const Vec2 to = value_at(px), from = stored[std::size_t(plotDrag_)];
            plotPlaces_ = stored;
            if (def.grid) {  // the whole column and the whole row go along
                for (Vec2& p : plotPlaces_) {
                    if (std::abs(p.x - from.x) < 1e-4f) p.x = to.x;
                    if (std::abs(p.y - from.y) < 1e-4f) p.y = to.y;
                }
            } else {
                plotPlaces_[std::size_t(plotDrag_)] = to;
            }
            ui.invalidate();
        }
    }
    if (plotDrag_ >= 0 && !response.pressed) {
        if (plotMoved_ && f.can() && plotPlaces_ != stored && plotPlaces_.size() == def.points.size()) {
            const Json raw = get(blend, "points").is_array() ? get(blend, "points") : Json::array();
            std::vector<std::pair<Vec2, Json>> moved;
            std::size_t k = 0;
            for (const Json& point : raw) {
                if (k >= plotPlaces_.size()) break;
                Json next = point;
                next["at"] = twoD ? Json::array({rounded(plotPlaces_[k].x), rounded(plotPlaces_[k].y)})
                                  : Json(rounded(plotPlaces_[k].x));
                moved.emplace_back(plotPlaces_[k], std::move(next));
                ++k;
            }
            if (!twoD)
                std::stable_sort(moved.begin(), moved.end(),
                                 [](const auto& a, const auto& b) { return a.first.x < b.first.x; });
            Json next = blend;
            next["points"] = Json::array();
            for (const auto& [place, point] : moved) next["points"].push_back(point);
            if (raw.size() == moved.size() && commit(model_->set_state(name, Json::object({{"blend", next}}))))
                sync_diagram();
        }
        plotDrag_ = -1;
        ui.invalidate();
    }

    const std::vector<Vec2>& places = plotDrag_ >= 0 && plotMoved_ ? plotPlaces_ : stored;
    // Where the weights are read: the running value of each parameter, else the value being tried.
    Vec2 here{float(previewX_), float(previewY_)};
    if (const Json& values = get(live_, "params"); values.is_object() && ed_.play_ != PlayState::Edit) {
        here.x = number(values, def.x, here.x);
        if (twoD) here.y = number(values, def.y, here.y);
    }
    std::vector<float> weights(def.points.size(), 0.0f);
    if (!def.points.empty()) anim_blend_weights(def, here.x, here.y, weights.data());

    const float height = twoD ? std::min(ui.last_rect(id).w / scale, 220.0f) : 64.0f;
    toolui::NodeDesc pad;
    pad.kind = "blendPlot";
    pad.role = toolui::Role::Slider;
    pad.name = "editor.animgraph.plot"_k;
    pad.tooltip = "editor.animgraph.plotTip"_k;
    pad.value = Json::object({{"x", rounded(here.x)}, {"y", rounded(here.y)}, {"points", def.points.size()}});
    pad.layout.height = height > 0.0f ? height : 160.0f;
    pad.layout.shrink = 0.0f;
    pad.input.presses = pad.input.drag = pad.input.focus = pad.input.arrows = pad.input.hover = true;
    pad.decor.ring = true;

    std::string key = std::format("{} {} {} {} {} {}", rect.w, rect.h, scale, here.x, here.y, blend.dump());
    for (const Vec2 p : places) key += std::format(" {} {}", p.x, p.y);
    if (!plotCanvas_ || plotKey_ != key) {
        plotKey_ = key;
        auto made = std::make_shared<toolui::Canvas>();
        made->width = rect.w;
        made->height = rect.h;
        const toolui::Theme& theme = ui.theme();
        const auto line = [&](Vec2 a, Vec2 b, toolui::ColorRole role) {
            made->lines.push_back({{a, b}, theme.color(role), std::max(1.0f, scale)});
        };
        made->under.push_back({{0.0f, 0.0f, rect.w, rect.h}, theme.color(toolui::ColorRole::Sunken), 4.0f * scale});
        line({to_px({0.0f, 0.0f}).x, 0.0f}, {to_px({0.0f, 0.0f}).x, rect.h}, toolui::ColorRole::Line);
        line({0.0f, to_px({0.0f, 0.0f}).y}, {rect.w, to_px({0.0f, 0.0f}).y}, toolui::ColorRole::Line);
        if (def.grid)
            for (const Vec2 p : places) {
                line({to_px(p).x, 0.0f}, {to_px(p).x, rect.h}, toolui::ColorRole::Line);
                line({0.0f, to_px(p).y}, {rect.w, to_px(p).y}, toolui::ColorRole::Line);
            }
        for (std::size_t i = 0; i < places.size() && i < weights.size(); ++i) {
            const Vec2 c = to_px(places[i]);
            const float r = (4.0f + 6.0f * weights[i]) * scale;
            made->over.push_back({{c.x - r, c.y - r, 2.0f * r, 2.0f * r},
                                  theme.color(weights[i] > 0.0f ? toolui::ColorRole::Text : toolui::ColorRole::TextDim),
                                  r});
        }
        const Vec2 c = to_px(here);
        const float d = 5.0f * scale;
        line({c.x - d, c.y}, {c.x, c.y - d}, toolui::ColorRole::SelectedLine);
        line({c.x, c.y - d}, {c.x + d, c.y}, toolui::ColorRole::SelectedLine);
        line({c.x + d, c.y}, {c.x, c.y + d}, toolui::ColorRole::SelectedLine);
        line({c.x, c.y + d}, {c.x - d, c.y}, toolui::ColorRole::SelectedLine);
        plotCanvas_ = std::move(made);
    }
    pad.canvas = plotCanvas_;
    const toolui::NodeIndex drawn = ui.leaf("plot", pad);
    mark("ag:blend:plot", ui, drawn);
    if (drawn != toolui::kNoNode) {
        plotId_ = std::string(ui.node(drawn).id);
        for (std::size_t i = 0; i < places.size(); ++i) {
            const Vec2 c = to_px(places[i]);
            plotPoints_.emplace_back("ag:blend:point" + std::to_string(i),
                                     Rect{rect.x + c.x - 3.0f, rect.y + c.y - 3.0f, 6.0f, 6.0f});
        }
    }
    if (ui.last_rect(id).w <= 0.0f) ui.invalidate();  // its size is known from the frame after
    for (std::size_t i = 0; i < def.points.size() && i < weights.size(); ++i)
        if (weights[i] > 0.0f)
            f.note("weight" + std::to_string(i),
                   literal_text(std::format("{} {:.0f}%", def.points[i].clip, double(weights[i]) * 100.0)));
    f.note("previewAt",
           twoD ? tr("editor.animgraph.previewAt2"_k,
                     Json::object({{"x", std::format("{:.2f}", here.x)}, {"y", std::format("{:.2f}", here.y)}}))
                : tr("editor.animgraph.previewAt"_k, Json::object({{"x", std::format("{:.2f}", here.x)}})));
    for (std::size_t i = 0; i < issues.size() && i < 8; ++i)
        f.note("issue" + std::to_string(i), literal_text(issues[i].pointer + ": " + issues[i].message), false);
}

// -------------------------------------------------------------------------------------------------------- a transition --
void AnimGraphPanel::declare_transition_form(Form& f, int index) {
    toolui::Ui& ui = f.ui;
    const Json& list = model_->level_transitions();
    if (!list.is_array() || std::size_t(index) >= list.size()) return;
    const Json t = list[std::size_t(index)];  // a copy: an edit below reads the graph again
    const std::string from = text(t, "from"), to = text(t, "to");
    const bool onExit = flag(t, "onExit");
    const auto set = [&](const Json& fields) {
        if (commit(model_->set_transition(index, fields))) {
            sync_diagram();
            stamp_selection();
        }
    };
    f.heading("head",
              literal_text((from == "*" ? ui.strings().resolve("editor.animgraph.anyState"_k) : from) + " -> " + to));
    if (onExit) f.note("exits", tr("editor.animgraph.takenOnExit"_k, Json::object({{"machine", from}})));
    int order = 0, count = 0;
    for (std::size_t i = 0; i < list.size(); ++i)
        if (text(list[i], "from") == from && flag(list[i], "onExit") == onExit) {
            ++count;
            if (int(i) < index) ++order;
        }
    f.note("order", tr("editor.animgraph.triedOrder"_k, Json::object({{"i", order + 1}, {"n", count}})));
    const auto neighbour = [&](int step) {
        for (int i = index + step; i >= 0 && i < int(list.size()); i += step)
            if (text(list[std::size_t(i)], "from") == from && flag(list[std::size_t(i)], "onExit") == onExit) return i;
        return -1;
    };
    ui.row("order-row", row_layout());
    const toolui::Text none = "editor.animgraph.noOther"_k;
    const int before = neighbour(-1), after = neighbour(1);
    if (f.button("up", "ag:trans:up", "editor.animgraph.tryEarlier"_k, "editor.animgraph.tryEarlierTip"_k,
                 f.can() && before >= 0, toolui::ButtonStyle::Plain, none))
        if (commit(model_->move_transition(index, before))) {
            sync_diagram();
            select_transition(before);
        }
    if (f.button("down", "ag:trans:down", "editor.animgraph.tryLater"_k, "editor.animgraph.tryLaterTip"_k,
                 f.can() && after >= 0, toolui::ButtonStyle::Plain, none))
        if (commit(model_->move_transition(index, after))) {
            sync_diagram();
            select_transition(after);
        }
    ui.close();

    std::vector<std::string> targets;
    for (const AnimViewNode& n : diagram_.nodes())
        if (n.is_state() || n.kind == AnimNodeKind::Exit) targets.push_back(n.name);
    if (!model_->machine().empty() && std::find(targets.begin(), targets.end(), "exit") == targets.end())
        targets.push_back("exit");
    if (std::find(targets.begin(), targets.end(), to) == targets.end() && !to.empty()) targets.push_back(to);
    if (const auto v = f.pick_row("to", "ag:trans:to", "ag:to:", "editor.animgraph.to"_k, "editor.animgraph.toTip"_k,
                                  options_of(targets), to))
        set(Json::object({{"to", *v}}));
    if (!model_->machine().empty())
        if (const auto v =
                f.text_row("path", "ag:trans:path", "editor.animgraph.toPath"_k, "editor.animgraph.toTip"_k, to))
            if (!v->empty()) set(Json::object({{"to", *v}}));

    const std::string stored = text(t, "when");
    // the buffer is filled again when the arrow on screen or what it holds is another
    const std::string key = std::string(ui.edit_target()) + "#" + std::to_string(index) + "\n" + stored;
    if (editKey_ != key) {
        editKey_ = key;
        whenBuf_ = stored;
        whenError_.clear();
    }
    bool submitted = false;
    if (declare_condition(ui, "ag:when", whenBuf_, stored, submitted) && f.can()) {
        const AnimGraphEdit e =
            model_->set_transition(index, Json::object({{"when", whenBuf_.empty() ? Json() : Json(whenBuf_)}}));
        if (!e.ok) {
            whenError_ = e.error;
        } else if (commit(e)) {
            sync_diagram();
            stamp_selection();
        }
    }

    if (const auto v = f.check_row("finish", "ag:trans:finish", "editor.animgraph.onFinishName"_k,
                                   "editor.animgraph.onFinishTip"_k, flag(t, "onFinish")))
        set(Json::object({{"onFinish", *v ? Json(true) : Json()}}));
    const bool timed = get(t, "exitTime").is_number();
    if (const auto v = f.check_row("exittime", "ag:trans:exittime", "editor.animgraph.exitTime"_k,
                                   "editor.animgraph.exitTimeTip"_k, timed))
        set(Json::object({{"exitTime", *v ? Json(1.0) : Json()}}));
    if (timed)
        if (const auto v = f.number_row(
                "exitvalue", "ag:trans:exitvalue", "editor.animgraph.cycles"_k, "editor.animgraph.cyclesTip"_k,
                {.value = double(number(t, "exitTime", 1.0f)), .min = 0.0, .max = 100.0, .step = 0.01}))
            set(Json::object({{"exitTime", rounded(*v)}}));

    const Json& fade = get(t, "fade");
    const bool object = fade.is_object();
    const double seconds = object ? double(number(fade, "time", 0.2f)) : double(number(t, "fade", 0.2f));
    const bool frozen = object && text(fade, "from") == "frozen";
    std::string curve = text(t, "curve");
    if (curve.empty()) curve = text(fade, "curve");
    if (curve.empty()) curve = "linear";
    const auto set_fade = [&](double s, const std::string& shape, bool hold) {
        const Json value = hold ? Json(Json::object({{"time", rounded(s)}, {"from", "frozen"}})) : Json(rounded(s));
        set(Json::object({{"fade", value}, {"curve", shape == "linear" ? Json() : Json(shape)}}));
    };
    if (const auto v = f.number_row("fade", "ag:trans:fade", "editor.animgraph.fade"_k, "editor.animgraph.fadeTip"_k,
                                    {.value = seconds, .min = 0.0, .max = 60.0, .step = 0.01, .fallback = 0.2}))
        set_fade(*v, curve, frozen);
    const std::vector<std::string>& eases = clip_ease_names();
    if (const auto v = f.pick_row("curve", "ag:trans:curve", "ag:curve:", "editor.animgraph.curve"_k,
                                  "editor.animgraph.curveTip"_k, options_of(eases), curve))
        set_fade(seconds, *v, frozen);
    if (const auto it = std::find(eases.begin(), eases.end(), curve); it != eases.end()) {
        const std::string id = ui.child_id("curveplot");
        const Rect rect = ui.last_rect(id);
        const float scale = ui.scale();
        auto made = std::make_shared<toolui::Canvas>();
        made->width = rect.w;
        made->height = rect.h;
        const toolui::Theme& theme = ui.theme();
        made->under.push_back({{0.0f, 0.0f, rect.w, rect.h}, theme.color(toolui::ColorRole::Sunken), 4.0f * scale});
        toolui::CanvasLine line;
        line.color = theme.color(toolui::ColorRole::Text);
        line.width = std::max(1.0f, scale);
        for (int i = 0; i <= 32; ++i) {
            const float x = float(i) / 32.0f;
            const float y = std::clamp(clip_ease(int(it - eases.begin()), x), -0.2f, 1.2f);
            line.points.push_back({x * rect.w, rect.h - (y + 0.2f) / 1.4f * rect.h});
        }
        made->lines.push_back(std::move(line));
        toolui::NodeDesc node;
        node.kind = "easeCurve";
        node.role = toolui::Role::Image;
        node.name = "editor.animgraph.curveShape"_k;
        node.value = curve;
        node.layout.height = 40.0f;
        node.layout.shrink = 0.0f;
        node.canvas = std::move(made);
        ui.leaf("curveplot", node);
        if (rect.w <= 0.0f) ui.invalidate();
    }
    if (const auto v = f.check_row("frozen", "ag:trans:frozen", "editor.animgraph.frozen"_k,
                                   "editor.animgraph.frozenTip"_k, frozen))
        set_fade(seconds, curve, *v);
    const bool sync = flag(t, "sync");
    if (const auto v =
            f.check_row("sync", "ag:trans:sync", "editor.animgraph.sync"_k, "editor.animgraph.syncTip"_k, sync))
        set(Json::object({{"sync", *v ? Json(true) : Json()}}));
    if (const auto v =
            f.number_row("offset", "ag:trans:offset", "editor.animgraph.offset"_k, "editor.animgraph.offsetTip"_k,
                         {.value = double(number(t, "offset", 0.0f)),
                          .min = 0.0,
                          .max = 100.0,
                          .step = 0.01,
                          .fallback = 0.0,
                          .enabled = !sync}))
        set(Json::object({{"offset", *v == 0.0 ? Json() : Json(rounded(*v))}}));
    const std::string cut = text(t, "interrupt").empty() ? "destination" : text(t, "interrupt");
    if (const auto v = f.pick_row("interrupt", "ag:trans:interrupt", "ag:interrupt:", "editor.animgraph.cutBy"_k,
                                  "editor.animgraph.cutByTip"_k,
                                  {{"destination", "editor.animgraph.cutDestination"_k},
                                   {"source", "editor.animgraph.cutSource"_k},
                                   {"any", "editor.animgraph.cutAny"_k},
                                   {"none", "editor.animgraph.cutNone"_k}},
                                  cut))
        set(Json::object({{"interrupt", *v == "destination" ? Json() : Json(*v)}}));
    ui.row("delete-row", row_layout());
    if (f.button("delete", "ag:trans:delete", "editor.animgraph.deleteTransition"_k,
                 "editor.animgraph.deleteTransitionTip"_k, f.can(), toolui::ButtonStyle::Danger))
        delete_selection();
    ui.close();
}

// ------------------------------------------------------------------------------------------------------------ the level --
void AnimGraphPanel::declare_level_form(Form& f) {
    toolui::Ui& ui = f.ui;
    const Json& states = model_->level_states();
    const Json entry = model_->level_entry();
    const std::string machine = model_->machine();
    std::vector<std::string> names;
    if (states.is_object())
        for (auto it = states.begin(); it != states.end(); ++it) names.push_back(it.key());
    f.heading("level", !machine.empty() ? tr("editor.animgraph.machineNamed"_k, Json::object({{"name", machine}}))
                       : model_->layer().empty()
                           ? toolui::Text("editor.animgraph.baseMachine"_k)
                           : tr("editor.animgraph.layerNamed"_k, Json::object({{"name", model_->layer()}})));
    f.note("counts", tr("editor.animgraph.counts"_k,
                        Json::object({{"states", names.size()}, {"transitions", model_->level_transitions().size()}})));
    const auto set_machine = [&](const Json& fields) {
        if (commit(model_->set_machine(fields))) sync_diagram();
    };
    if (!machine.empty() && entry.is_array()) {
        f.heading("choices", "editor.animgraph.entryChoices"_k);
        for (std::size_t i = 0; i < entry.size() && i < 64; ++i) {
            const Json choice = entry[i];
            ui.column("choice" + std::to_string(i), [] {
                toolui::Layout l;
                l.gap = toolui::Space::X4;
                l.shrink = 0.0f;
                return l;
            }());
            const std::string n = std::to_string(i);
            if (const auto v = f.text_row("when", "ag:level:when" + n, "editor.animgraph.when"_k,
                                          "editor.animgraph.choiceWhenTip"_k, text(choice, "when"),
                                          "editor.animgraph.otherwise"_k)) {
                Json next = entry;
                if (v->empty())
                    next[i].erase("when");
                else
                    next[i]["when"] = *v;
                set_machine(Json::object({{"entry", next}}));
            }
            if (const auto v = f.pick_row("to", "ag:level:to" + n, "ag:to:", "editor.animgraph.to"_k,
                                          "editor.animgraph.choiceToTip"_k, options_of(names), text(choice, "to"))) {
                Json next = entry;
                next[i]["to"] = *v;
                set_machine(Json::object({{"entry", next}}));
            }
            ui.row("remove-row", row_layout());
            if (f.button("remove", "ag:level:remove" + n, "editor.animgraph.removeChoice"_k,
                         "editor.animgraph.removeChoiceTip"_k, f.can(), toolui::ButtonStyle::Danger)) {
                Json next = entry;
                next.erase(i);
                if (next.size() == 1 && !next[0].contains("when"))
                    next = get(next[0], "to");
                else if (next.empty())
                    next = Json();
                set_machine(Json::object({{"entry", next}}));
            }
            ui.close();
            ui.close();
        }
        ui.row("add-choice", row_layout());
        if (f.button("choice", "ag:level:addchoice", "editor.animgraph.addChoice"_k, "editor.animgraph.addChoiceTip"_k,
                     f.can() && !names.empty())) {
            const std::vector<std::string> params = param_names(false);
            Json next = entry;
            next.insert(next.begin(), Json::object({{"when", params.empty() ? std::string("go") : params.front()},
                                                    {"to", names.front()}}));
            set_machine(Json::object({{"entry", next}}));
        }
        ui.close();
    } else if (!names.empty()) {
        const std::string start = entry.is_string() ? entry.get<std::string>() : std::string();
        if (const auto v = f.pick_row("start", "ag:level:start", "ag:to:",
                                      machine.empty() ? "editor.animgraph.start"_k : "editor.animgraph.entry"_k,
                                      "editor.animgraph.startTip"_k, options_of(names), start))
            if (commit(model_->set_start(*v))) sync_diagram();
        if (!machine.empty() && !start.empty()) {
            ui.row("conditions-row", row_layout());
            if (f.button("conditions", "ag:level:conditions", "editor.animgraph.byConditions"_k,
                         "editor.animgraph.byConditionsTip"_k, f.can())) {
                const std::vector<std::string> params = param_names(false);
                set_machine(Json::object(
                    {{"entry", Json::array({Json::object({{"when", params.empty() ? std::string("go") : params.front()},
                                                          {"to", start}}),
                                            Json::object({{"to", start}})})}}));
            }
            ui.close();
        }
    }
    if (!machine.empty()) {
        const Json* def = model_->state_def(machine);
        const bool history = def && flag(*def, "history");
        if (const auto v = f.check_row("history", "ag:level:history", "editor.animgraph.history"_k,
                                       "editor.animgraph.historyTip"_k, history))
            set_machine(Json::object({{"history", *v ? Json(true) : Json()}}));
        ui.row("up-row", row_layout());
        if (f.button("up", "ag:level:up", "editor.animgraph.upOne"_k, "editor.animgraph.upOneTip"_k)) go_up();
        ui.close();
    }
    ui.row("add-row", row_layout());
    if (f.button("clip", "ag:level:clip", "editor.animgraph.addClipState"_k, "editor.animgraph.addClipStateTip"_k,
                 f.can()))
        add_state(AnimNodeKind::Clip, {});
    if (f.button("blend", "ag:level:blend", "editor.animgraph.addBlend"_k, "editor.animgraph.addBlendTip"_k, f.can()))
        add_state(AnimNodeKind::Blend, {});
    if (f.button("machine", "ag:level:machine", "editor.animgraph.addMachine"_k, "editor.animgraph.addMachineTip"_k,
                 f.can()))
        add_state(AnimNodeKind::Machine, {});
    ui.close();

    const std::string entity = live_entity();
    if (!model_->entity().empty()) {
        if (extractPath_.empty()) {
            std::string stem;
            if (const Entity e = ed_.world().find_by_id(model_->entity()); !e.is_null())
                for (const char c : ed_.world().info(e).name)
                    stem += std::isalnum(static_cast<unsigned char>(c))
                                ? static_cast<char>(std::tolower(static_cast<unsigned char>(c)))
                                : '_';
            extractPath_ = "anim/" + (stem.empty() ? std::string("entity") : stem) + ".animgraph.json";
        }
        f.note("inline", "editor.animgraph.inlineShare"_k);
        f.buffer_row("extractPath", "ag:extract:path", "editor.animgraph.newFile"_k, "editor.animgraph.newFileTip"_k,
                     extractPath_);
        ui.row("extract-row", row_layout());
        if (f.button("extract", "ag:extract", "editor.animgraph.extract"_k, "editor.animgraph.extractTip"_k,
                     f.can() && !extractPath_.empty())) {
            const std::string id = model_->entity(), path = extractPath_;
            if (commit(model_->run("animator.extract", Json::object({{"entity", id}, {"graph", path}})))) {
                extractPath_.clear();
                open(path, "", id);
            }
        }
        ui.close();
    } else if (!entity.empty()) {
        ui.row("inline-row", row_layout());
        if (f.button("inline", "ag:level:inline", "editor.animgraph.editInline"_k, "editor.animgraph.editInlineTip"_k))
            open("", entity);
        ui.close();
    }
}

// ----------------------------------------------------------------------------------------------------------- parameters --
void AnimGraphPanel::declare_params(Form& f) {
    toolui::Ui& ui = f.ui;
    const Json params = get(model_->doc(), "params").is_object() ? get(model_->doc(), "params") : Json::object();
    const bool running = ed_.play_ != PlayState::Edit && live_.is_object();
    const Json values = running ? get(live_, "params") : Json::object();
    const std::string entity = running ? live_entity() : std::string();
    if (params.empty()) f.note("none", "editor.animgraph.noParams"_k);
    const auto run_live = [&](const char* command, Json args) {
        const CommandResult r = ed_.engine_->commands().call(command, args);
        if (!r.ok) status_ = command_error_text(r.error);
        livePolledAt_ = -100.0;
        ui.invalidate();
    };
    int shownRows = 0;
    for (auto it = params.begin(); it != params.end() && shownRows < 256; ++it, ++shownRows) {
        const std::string name = it.key();
        const std::string at = "ag:param:" + name, key = "p:" + menus::escaped_key(name);
        if (running) {
            const Json& v = get(values, name);
            // the running game's value, not the file's: it is not saved, so a graph that cannot be edited still takes it
            Form live{f.p, f.ui, {}};
            if (v.is_boolean() || (v.is_null() && it->is_boolean())) {
                if (const auto next = live.check_row(key, at, literal_text(name), "editor.animgraph.liveValueTip"_k,
                                                     v.is_boolean() && v.get<bool>()))
                    run_live("animator.set", Json::object({{"entity", entity}, {"name", name}, {"value", *next}}));
            } else {
                if (const auto next =
                        live.number_row(key, at, literal_text(name), "editor.animgraph.liveValueTip"_k,
                                        {.value = v.is_number() ? rounded(v.get<double>()) : 0.0, .step = 0.01}))
                    run_live("animator.set",
                             Json::object({{"entity", entity}, {"name", name}, {"value", rounded(*next)}}));
            }
            continue;
        }
        const Json def = *it;
        const auto write = [&](const Json& value) {
            if (commit(model_->set_param(name, value))) sync_diagram();
        };
        if (def.is_boolean()) {
            if (const auto v =
                    f.check_row(key, at, literal_text(name), "editor.animgraph.startValueTip"_k, def.get<bool>()))
                write(*v);
        } else {
            if (const auto v = f.number_row(key, at, literal_text(name), "editor.animgraph.startValueTip"_k,
                                            {.value = def.is_number() ? def.get<double>() : 0.0, .step = 0.01}))
                write(rounded(*v));
        }
        ui.row("x:" + menus::escaped_key(name), row_layout());
        if (f.button("remove", "ag:param:remove:" + name,
                     tr("editor.animgraph.removeNamed"_k, Json::object({{"name", name}})),
                     "editor.animgraph.removeParamTip"_k, f.can(), toolui::ButtonStyle::Danger))
            if (commit(model_->remove_param(name))) sync_diagram();
        ui.close();
    }
    if (running) {
        std::set<std::string> triggers;
        collect_triggers(model_->doc(), 0, triggers);
        for (auto it = params.begin(); it != params.end(); ++it) triggers.erase(it.key());
        if (!triggers.empty()) {
            f.heading("triggers", "editor.animgraph.triggers"_k);
            ui.row("trigger-row", row_layout());
            int n = 0;
            for (const std::string& t : triggers) {
                if (++n > 64) break;
                toolui::ButtonProps b;
                b.name = literal_text(t);
                b.tooltip = "editor.animgraph.triggerTip"_k;
                const auto r = toolui::button(ui, "t:" + menus::escaped_key(t), b);
                mark("ag:trigger:" + t, ui, r.node);
                if (r.clicked) run_live("animator.trigger", Json::object({{"entity", entity}, {"name", t}}));
            }
            ui.close();
        }
        return;
    }
    f.heading("newhead", "editor.animgraph.addParamHead"_k);
    const bool submitted = f.buffer_row("new", "ag:param:name", "editor.animgraph.newParam"_k,
                                        "editor.animgraph.newParamTip"_k, newParam_);
    if (const auto v = f.check_row("bool", "ag:param:bool", "editor.animgraph.boolean"_k,
                                   "editor.animgraph.booleanTip"_k, newParamBool_)) {
        newParamBool_ = *v;
        ui.invalidate();
    }
    const bool can = f.can() && !newParam_.empty() && !params.contains(newParam_);
    ui.row("add-row", row_layout());
    if (f.button("add", "ag:param:add", "editor.animgraph.add"_k, "editor.animgraph.addParamTip"_k, can,
                 toolui::ButtonStyle::Plain, "editor.animgraph.newName"_k) ||
        (submitted && can))
        if (commit(model_->set_param(newParam_, newParamBool_ ? Json(false) : Json(0.0)))) {
            newParam_.clear();
            sync_diagram();
            ui.invalidate();
        }
    ui.close();
}

// --------------------------------------------------------------------------------------------------------------- layers --
void AnimGraphPanel::declare_layers(Form& f) {
    toolui::Ui& ui = f.ui;
    const Json layers = get(model_->doc(), "layers").is_array() ? get(model_->doc(), "layers") : Json::array();
    f.note("order", "editor.animgraph.layersOrder"_k);
    const auto show = [&](const std::string& name) {
        if (!model_->show_layer(name)) return;
        forget_selection();
        fitPending_ = true;
        checkWanted_ = false;
        marksKey_ = 0;
        sync_diagram();
        ui.invalidate();
    };
    const auto pick = [&](const std::string& key, const std::string& at, const toolui::Text& label,
                          const toolui::Text& tip, bool on) {
        toolui::ButtonProps b;
        b.name = label;
        b.tooltip = tip;
        b.style = toolui::ButtonStyle::Toggle;
        b.on = on;
        b.layout.alignSelf = toolui::Align::Stretch;
        const auto r = toolui::button(ui, key, b);
        mark(at, ui, r.node);
        return r.clicked;
    };
    if (pick("base", "ag:layer:base", "editor.animgraph.base"_k, "editor.animgraph.baseTip"_k, model_->layer().empty()))
        show("");
    std::vector<std::string> names;
    for (std::size_t i = 0; i < layers.size() && i < 64; ++i) {
        const Json layer = layers[i];
        const std::string name = text(layer, "name").empty() ? "layer" + std::to_string(i) : text(layer, "name");
        names.push_back(name);
        const Json& weight = get(layer, "weight");
        const Json& mask = get(layer, "mask");
        const std::string label = std::format(
            "{}  [{}, {}, {}]", name, text(layer, "mode").empty() ? "override" : text(layer, "mode"),
            weight.is_string() ? weight.get<std::string>() : std::format("{:.2f}", number(layer, "weight", 1.0f)),
            mask.is_string() ? mask.get<std::string>()
            : mask.is_null() ? ui.strings().resolve("editor.animgraph.allBones"_k)
                             : ui.strings().resolve("editor.animgraph.ownMask"_k));
        ui.column("layer:" + menus::escaped_key(name), [] {
            toolui::Layout l;
            l.gap = toolui::Space::X4;
            l.shrink = 0.0f;
            return l;
        }());
        if (pick("show", "ag:layer:" + name, literal_text(label), "editor.animgraph.showLayerTip"_k,
                 model_->layer() == name))
            show(name);
        ui.row("layer-buttons", row_layout());
        const toolui::Text edge = "editor.animgraph.noOther"_k;
        if (f.button("up", "ag:layer:up:" + name, "editor.animgraph.earlier"_k, "editor.animgraph.earlierTip"_k,
                     f.can() && i > 0, toolui::ButtonStyle::Plain, edge))
            commit(model_->move_layer(name, int(i) - 1));
        if (f.button("down", "ag:layer:down:" + name, "editor.animgraph.later"_k, "editor.animgraph.laterTip"_k,
                     f.can() && i + 1 < layers.size(), toolui::ButtonStyle::Plain, edge))
            commit(model_->move_layer(name, int(i) + 1));
        if (f.button("remove", "ag:layer:remove:" + name, "editor.animgraph.removeLayer"_k,
                     "editor.animgraph.removeLayerTip"_k, f.can(), toolui::ButtonStyle::Danger))
            if (commit(model_->remove_layer(name))) {
                forget_selection();
                sync_diagram();
            }
        ui.close();
        ui.close();
    }
    const bool submitted = f.buffer_row("newLayer", "ag:layer:name", "editor.animgraph.newLayer"_k,
                                        "editor.animgraph.newLayerTip"_k, newLayer_);
    const bool can = f.can() && !newLayer_.empty() && std::find(names.begin(), names.end(), newLayer_) == names.end();
    ui.row("add-row", row_layout());
    if (f.button("add", "ag:layer:add", "editor.animgraph.addLayer"_k, "editor.animgraph.addLayerTip"_k, can,
                 toolui::ButtonStyle::Plain, "editor.animgraph.newName"_k) ||
        (submitted && can)) {
        const std::vector<std::string> clips = clip_names();
        const std::string name = newLayer_;
        if (commit(model_->set_layer(name, Json::object({{"clip", clips.empty() ? name : clips.front()}})))) {
            newLayer_.clear();
            show(name);
        }
    }
    ui.close();
    if (!model_->layer().empty()) {
        const Json def = model_->layer_def();
        if (def.is_object()) declare_layer(f, def);
    }
}

void AnimGraphPanel::declare_layer(Form& f, const Json& layer) {
    toolui::Ui& ui = f.ui;
    const std::string name = model_->layer();
    const auto set = [&](const Json& fields) {
        if (commit(model_->set_layer(name, fields))) sync_diagram();
    };
    ui.column("layer-form", [] {
        toolui::Layout l;
        l.gap = toolui::Space::X6;
        l.shrink = 0.0f;
        return l;
    }());
    f.heading("head", literal_text(name));
    if (const auto v =
            f.text_row("name", "ag:layer:rename", "editor.animgraph.name"_k, "editor.animgraph.layerNameTip"_k, name))
        if (!v->empty()) {
            const std::string next = *v;
            if (commit(model_->set_layer(name, Json::object({{"name", next}})))) {
                model_->show_layer(next);
                sync_diagram();
            }
        }
    if (const auto v =
            f.choice_row("mode", "ag:layer:mode", "editor.animgraph.mode"_k, "editor.animgraph.modeTip"_k,
                         {{"override", "editor.animgraph.override"_k}, {"additive", "editor.animgraph.additive"_k}},
                         text(layer, "mode").empty() ? "override" : text(layer, "mode"),
                         {"ag:layer:mode:override", "ag:layer:mode:additive"}))
        set(Json::object({{"mode", *v == "override" ? Json() : Json(*v)}}));
    if (const auto v =
            f.choice_row("space", "ag:layer:space", "editor.animgraph.layerSpace"_k, "editor.animgraph.layerSpaceTip"_k,
                         {{"local", "editor.animgraph.local"_k}, {"model", "editor.animgraph.modelSpace"_k}},
                         text(layer, "space").empty() ? "local" : text(layer, "space")))
        set(Json::object({{"space", *v == "local" ? Json() : Json(*v)}}));
    const Json& weight = get(layer, "weight");
    std::vector<toolui::DropOption> by{{"", "editor.animgraph.aNumber"_k}};
    for (const std::string& p : param_names(true)) by.push_back({p, literal_text(p)});
    if (const auto v = f.pick_row("weightby", "ag:layer:weightby", "ag:pick:", "editor.animgraph.weightBy"_k,
                                  "editor.animgraph.weightByTip"_k, by,
                                  weight.is_string() ? weight.get<std::string>() : std::string()))
        set(Json::object({{"weight", v->empty() ? Json(1.0) : Json(*v)}}));
    if (!weight.is_string())
        if (const auto v =
                f.number_row("weight", "ag:layer:weight", "editor.animgraph.weight"_k, "editor.animgraph.weightTip"_k,
                             {.value = double(number(layer, "weight", 1.0f)),
                              .min = 0.0,
                              .max = 1.0,
                              .step = 0.01,
                              .fallback = 1.0}))
            set(Json::object({{"weight", rounded(*v)}}));
    if (const auto v =
            f.number_row("speed", "ag:layer:speed", "editor.animgraph.speed"_k, "editor.animgraph.layerSpeedTip"_k,
                         {.value = double(number(layer, "speed", 1.0f)), .step = 0.01, .fallback = 1.0}))
        set(Json::object({{"speed", std::abs(*v - 1.0) < 1e-6 ? Json() : Json(rounded(*v))}}));
    std::vector<toolui::DropOption> others{{"", "editor.animgraph.ownTime"_k}, {"base", "editor.animgraph.base"_k}};
    for (const Json& l : get(model_->doc(), "layers"))
        if (const std::string n = text(l, "name"); !n.empty() && n != name) others.push_back({n, literal_text(n)});
    if (const auto v = f.pick_row("sync", "ag:layer:sync", "ag:pick:", "editor.animgraph.syncTo"_k,
                                  "editor.animgraph.syncToTip"_k, others, text(layer, "sync")))
        set(Json::object({{"sync", v->empty() ? Json() : Json(*v)}}));
    const bool isMachine = get(layer, "states").is_object(), isBlend = get(layer, "blend").is_object();
    if (!isMachine && !isBlend) {
        const std::string clip = text(layer, "clip");
        std::vector<std::string> choices = clip_names();
        if (!clip.empty() && std::find(choices.begin(), choices.end(), clip) == choices.end()) choices.push_back(clip);
        std::vector<toolui::DropOption> options{{"", "editor.animgraph.noClip"_k}};
        for (const std::string& c : choices) options.push_back({c, literal_text(c)});
        if (const auto v = f.pick_row("clip", "ag:layer:clip", "ag:pick:", "editor.animgraph.clip"_k,
                                      "editor.animgraph.layerClipTip"_k, options, clip))
            set(Json::object({{"clip", v->empty() ? Json() : Json(*v)}}));
        if (const std::string file = clip_file(clip); !file.empty() && clip_additive(file))
            f.note("additive", "editor.animgraph.additiveClip"_k);
        ui.row("machine-row", row_layout());
        if (f.button("machine", "ag:layer:machine", "editor.animgraph.makeMachine"_k,
                     "editor.animgraph.makeMachineTip"_k, f.can())) {
            const std::vector<std::string> clips = clip_names();
            const std::string plays = !clip.empty() ? clip : clips.empty() ? name : clips.front();
            set(Json::object(
                {{"states", Json::object({{"idle", Json::object({{"clip", plays}})}})}, {"clip", nullptr}}));
        }
        ui.close();
    } else {
        f.note("kind", isMachine ? "editor.animgraph.onDiagram"_k : "editor.animgraph.playsBlend"_k);
    }
    const Json& loop = get(layer, "loop");
    if (const auto v = f.check_row("loop", "ag:layer:loop", "editor.animgraph.loop"_k,
                                   "editor.animgraph.layerLoopTip"_k, !loop.is_boolean() || loop.get<bool>()))
        set(Json::object({{"loop", *v}}));
    if (const auto v = f.check_row("root", "ag:layer:root", "editor.animgraph.rootMotion"_k,
                                   "editor.animgraph.rootMotionTip"_k, flag(layer, "root")))
        set(Json::object({{"root", *v ? Json(true) : Json()}}));
    declare_mask(f, layer);
    ui.close();
}

// ------------------------------------------------------------------------------------------------------------ bone mask --
// The bones of a model, parents over children, with how many of each subtree the mask takes.
struct AnimGraphBones : toolui::TreeModel {
    std::shared_ptr<const SkeletonAsset> skeleton;
    std::vector<std::vector<int>> children;
    std::vector<int> roots, in, total;
    std::vector<float> weights;
    toolui::OpenKeys open;
    std::uint64_t version = 1;
    std::string madeFor;

    int bone(std::string_view key) const {
        int i = -1;
        std::from_chars(key.data(), key.data() + key.size(), i);
        return i >= 0 && std::size_t(i) < children.size() ? i : -1;
    }
    std::size_t child_count(std::string_view key) const override {
        if (key.empty()) return roots.size();
        const int i = bone(key);
        return i < 0 ? 0 : children[std::size_t(i)].size();
    }
    std::string child(std::string_view key, std::size_t k) const override {
        const std::vector<int>& list = key.empty() ? roots : children[std::size_t(std::max(0, bone(key)))];
        return k < list.size() ? std::to_string(list[k]) : std::string();
    }
    std::optional<std::string> parent(std::string_view key) const override {
        const int i = bone(key);
        if (i < 0) return std::nullopt;
        const int p = skeleton->nodes[std::size_t(i)].parent;
        return p >= 0 && std::size_t(p) < children.size() ? std::to_string(p) : std::string();
    }
    std::string text(std::string_view key) const override {
        const int i = bone(key);
        return i < 0 ? std::string() : skeleton->nodes[std::size_t(i)].name;
    }
    std::uint64_t revision() const override { return version; }

    void build(std::shared_ptr<const SkeletonAsset> asset) {
        skeleton = std::move(asset);
        const std::size_t count = std::min<std::size_t>(skeleton->nodes.size(), kMaxMaskRows);
        children.assign(count, {});
        roots.clear();
        std::vector<int> depth(count, 0);
        for (std::size_t i = 0; i < count; ++i) {
            const int p = skeleton->nodes[i].parent;
            if (p >= 0 && std::size_t(p) < count)
                children[std::size_t(p)].push_back(int(i));
            else
                roots.push_back(int(i));
        }
        std::vector<std::pair<int, int>> stack;
        for (const int r : roots) stack.emplace_back(r, 0);
        while (!stack.empty()) {
            const auto [i, d] = stack.back();
            stack.pop_back();
            if (d < 3 && !children[std::size_t(i)].empty()) open.set(std::to_string(i), true, false);
            if (d < 256)
                for (const int c : children[std::size_t(i)]) stack.emplace_back(c, d + 1);
        }
        ++version;
        madeFor.clear();
    }
    // The nodes under `i`, with it.
    std::vector<int> subtree(int i) const {
        std::vector<int> out{i};
        for (std::size_t k = 0; k < out.size() && out.size() <= children.size(); ++k)
            for (const int c : children[std::size_t(out[k])]) out.push_back(c);
        return out;
    }
    void weigh(const Json& mask, const std::string& key) {
        if (madeFor == key) return;
        madeFor = key;
        AnimMaskDef def;
        read_anim_mask(mask, "", def);
        weights.clear();
        anim_mask_weights(*skeleton, def, "", weights);
        weights.resize(children.size(), 0.0f);
        in.assign(children.size(), 0);
        total.assign(children.size(), 0);
        for (const int r : roots) {
            const std::vector<int> all = subtree(r);
            for (auto it = all.rbegin(); it != all.rend(); ++it) {
                const std::size_t at = std::size_t(*it);
                total[at] = 1;
                in[at] = weights[at] > 0 ? 1 : 0;
                for (const int c : children[at]) {
                    total[at] += total[std::size_t(c)];
                    in[at] += in[std::size_t(c)];
                }
            }
        }
    }
};

void AnimGraphPanel::declare_mask(Form& f, const Json& layer) {
    toolui::Ui& ui = f.ui;
    const std::string name = model_->layer();
    const Json masks = get(model_->doc(), "masks").is_object() ? get(model_->doc(), "masks") : Json::object();
    const Json value = get(layer, "mask");
    const std::string named = value.is_string() ? value.get<std::string>() : std::string();
    f.heading("maskhead", "editor.animgraph.boneMask"_k);
    // "" every bone, "own" this layer's, "=name" a named one.
    std::vector<toolui::DropOption> options{{"every", "editor.animgraph.everyBone"_k},
                                            {"own", "editor.animgraph.layersOwn"_k}};
    for (auto it = masks.begin(); it != masks.end(); ++it) options.push_back({"=" + it.key(), literal_text(it.key())});
    const std::string current = value.is_null() ? "every" : named.empty() ? "own" : "=" + named;
    if (const auto v = f.pick_row("mask", "ag:mask", "ag:mask:", "editor.animgraph.mask"_k,
                                  "editor.animgraph.maskTip"_k, options, current)) {
        Json next;
        if (*v == "own")
            next = named.empty() ? Json::object() : get(masks, named);
        else if (*v != "every")
            next = v->substr(1);
        if (commit(model_->set_layer(name, Json::object({{"mask", next}})))) sync_diagram();
        return;
    }
    Json mask = !named.empty() ? get(masks, named) : value;
    if (mask.is_null()) mask = Json::object();
    if (mask.is_array()) mask = Json::object({{"bones", mask}});
    if (!mask.is_object()) return;
    const auto write = [&](const Json& next) {
        if (commit(!named.empty() ? model_->set_mask(named, next)
                                  : model_->set_layer(name, Json::object({{"mask", next}}))))
            sync_diagram();
    };
    if (!named.empty()) f.note("shared", "editor.animgraph.sharedMask"_k);
    declare_bones(f, mask, named);

    if (const auto v =
            f.number_row("feather", "ag:mask:feather", "editor.animgraph.feather"_k, "editor.animgraph.featherTip"_k,
                         {.value = double(std::clamp(number(mask, "feather", 0.0f), 0.0f, 64.0f)),
                          .min = 0.0,
                          .max = 16.0,
                          .step = 1.0,
                          .decimals = 0,
                          .fallback = 0.0})) {
        Json next = mask;
        next["feather"] = int(std::lround(std::clamp(*v, 0.0, 16.0)));
        write(next);
    }
    if (const auto v = f.check_row("children", "ag:mask:children", "editor.animgraph.children"_k,
                                   "editor.animgraph.childrenTip"_k, flag(mask, "children", true))) {
        Json next = mask;
        next["children"] = *v;
        write(next);
    }
    for (const char* key : {"bones", "without", "morphs"}) {
        const std::string_view k = key;
        const toolui::Text label = k == "bones"     ? "editor.animgraph.bones"_k
                                   : k == "without" ? "editor.animgraph.without"_k
                                                    : "editor.animgraph.morphs"_k;
        if (const auto v = f.text_row(key, std::string("ag:mask:") + key, label,
                                      k == "morphs" ? "editor.animgraph.morphsTip"_k : "editor.animgraph.bonesTip"_k,
                                      joined(get(mask, key)),
                                      k == "bones" ? "editor.animgraph.everyNode"_k : "editor.animgraph.noneHint"_k)) {
            Json next = mask;
            const Json list = split_list(*v);
            if (list.empty())
                next.erase(key);
            else
                next[key] = list;
            write(next);
        }
    }
    if (named.empty() && !value.is_null() && !model_->graph().empty()) {
        f.buffer_row("maskName", "ag:mask:name", "editor.animgraph.maskName"_k, "editor.animgraph.maskNameTip"_k,
                     maskName_);
        ui.row("name-row", row_layout());
        if (f.button("nameit", "ag:mask:nameit", "editor.animgraph.nameIt"_k, "editor.animgraph.nameItTip"_k,
                     f.can() && !maskName_.empty() && !masks.contains(maskName_), toolui::ButtonStyle::Plain,
                     "editor.animgraph.newName"_k))
            if (commit(model_->name_mask(name, maskName_, mask))) {
                maskName_.clear();
                sync_diagram();
            }
        ui.close();
    }
}

void AnimGraphPanel::declare_bones(Form& f, const Json& mask, const std::string& named) {
    toolui::Ui& ui = f.ui;
    const std::string name = model_->layer();
    // the model whose bones are listed: the watched entity's, else one picked here
    std::string rig;
    if (const std::string id = live_entity(); !id.empty()) {
        World& w = ed_.world();
        const Entity e = w.find_by_id(id);
        const Animator* a = w.get<Animator>(e);
        if (a && !a->model.empty()) rig = a->model;
        if (rig.empty() && a) rig = a->rt.skeletonPath;
        if (const MeshRenderer* mesh = w.get<MeshRenderer>(e); rig.empty() && mesh)
            if (mesh->mesh.ends_with(".glb") || mesh->mesh.ends_with(".gltf")) rig = mesh->mesh;
    }
    if (rig.empty()) {
        if (rigListedAt_ != ed_.files_revision()) {
            rigListedAt_ = ed_.files_revision();
            rigFiles_ = project_files({".glb", ".gltf"});
        }
        if (const auto v = f.pick_row("rig", "ag:rig", "ag:rig:", "editor.animgraph.rig"_k, "editor.animgraph.rigTip"_k,
                                      options_of(rigFiles_), skeletonPath_)) {
            skeletonPath_ = *v;
            skeleton_.reset();
            skeletonError_.clear();
            ui.invalidate();
        }
        rig = skeletonPath_;
    }
    if (rig.empty()) {
        f.note("pickrig", "editor.animgraph.pickRig"_k);
        return;
    }
    if (rig != skeletonPath_) {
        skeletonPath_ = rig;
        skeleton_.reset();
        skeletonError_.clear();
    }
    // Read on a worker: a big model takes longer than a frame.
    if (skeletonLoad_.valid() && skeletonLoad_.wait_for(std::chrono::seconds(0)) == std::future_status::ready) {
        auto [path, loaded] = skeletonLoad_.get();
        if (path == skeletonPath_) {
            if (loaded.ok())
                skeleton_ = loaded.value();
            else
                skeletonError_ = loaded.error().to_string();
        }
    }
    if (!skeleton_ && skeletonError_.empty() && !skeletonLoad_.valid()) {
        if (auto safe = fs::normalize_checked(rig); safe.ok()) {
            skeletonLoad_ = std::async(std::launch::async, [path = rig, file = safe.value()] {
                return std::make_pair(path, load_skeleton(file));
            });
        } else {
            skeletonError_ = safe.error().to_string();
        }
    }
    if (!skeletonError_.empty()) {
        f.note("rigerror", literal_text(skeletonError_), false);
        return;
    }
    if (!skeleton_) {
        f.note("loading", "editor.animgraph.loadingRig"_k);
        ui.wake_in(0.05);  // look again soon; nothing else asks for a frame meanwhile
        return;
    }
    if (!bones_) bones_ = std::make_shared<AnimGraphBones>();
    AnimGraphBones& bones = *bones_;
    if (bones.skeleton != skeleton_) bones.build(skeleton_);
    bones.weigh(mask, mask.dump(-1, ' ', false, Json::error_handler_t::replace));

    const auto write = [&](const Json& next) {
        if (commit(!named.empty() ? model_->set_mask(named, next)
                                  : model_->set_layer(name, Json::object({{"mask", next}}))))
            sync_diagram();
    };
    const auto toggle = [&](int i, bool include) {
        std::set<std::string> under;
        for (const int b : bones.subtree(i)) under.insert(bones.skeleton->nodes[std::size_t(b)].name);
        const std::string bone = bones.skeleton->nodes[std::size_t(i)].name;
        const auto without_names = [&](const Json& list) {
            Json out = Json::array();
            if (list.is_array())
                for (const Json& e : list)
                    if (!e.is_string() || !under.contains(e.get<std::string>())) out.push_back(e);
            return out;
        };
        const auto weight_of = [&](const Json& candidate) {
            AnimMaskDef d;
            read_anim_mask(candidate, "", d);
            std::vector<float> w;
            anim_mask_weights(*bones.skeleton, d, "", w);
            return std::size_t(i) < w.size() ? w[std::size_t(i)] : 0.0f;
        };
        const auto add = [&](Json& next, const char* key) {
            if (!next.contains(key) || !next[key].is_array()) next[key] = Json::array();
            if (flag(mask, "children", true))
                next[key].push_back(bone);
            else
                for (const std::string& n : under) next[key].push_back(n);
        };
        Json next = mask;
        if (include) {
            if (next.contains("without")) next["without"] = without_names(next["without"]);
            if (weight_of(next) <= 0) add(next, "bones");
            if (weight_of(next) <= 0)
                ed_.notify(toolui::Text("editor.anim_graph_forms.say.isStillLeftOutBy"_k, Json{{"bone", bone}}), 1);
        } else {
            if (next.contains("bones")) {
                const Json left = without_names(next["bones"]);
                if (!left.empty()) next["bones"] = left;  // an empty list would mean every bone
            }
            if (next.contains("weights") && next["weights"].is_object())
                for (const std::string& n : under) next["weights"].erase(n);
            if (weight_of(next) > 0) add(next, "without");
        }
        for (const char* key : {"bones", "without"})
            if (next.contains(key) && next[key].empty()) next.erase(key);
        write(next);
    };

    std::optional<std::pair<int, bool>> toggled;
    toolui::TreeProps tree;
    tree.name = "editor.animgraph.boneTree"_k;
    tree.tooltip = "editor.animgraph.boneTreeTip"_k;
    tree.model = &bones;
    tree.open = &bones.open;
    tree.multiple = false;
    tree.layout.height = 240.0f;
    tree.layout.shrink = 0.0f;
    tree.content = [&](toolui::Ui& u, const toolui::RowInfo& row) {
        const int i = bones.bone(row.key);
        if (i < 0) return;
        const std::size_t at = std::size_t(i);
        const std::string& bone = bones.skeleton->nodes[at].name;
        const bool all = bones.total[at] > 0 && bones.in[at] == bones.total[at];
        const bool some = bones.in[at] > 0 && !all;
        toolui::CheckboxProps c;
        c.name = literal_text(bone);
        c.hideName = true;
        c.value = all ? toolui::CheckState::On : some ? toolui::CheckState::Mixed : toolui::CheckState::Off;
        c.tooltip = "editor.animgraph.boneCheckTip"_k;
        c.enabled = f.can();
        c.reason = f.why;
        const auto r = toolui::checkbox(u, "in", c);
        mark("ag:bone:" + bone, u, r.node);
        if (r.changed) toggled = std::make_pair(i, !all);
        toolui::LabelProps l;
        l.text = literal_text(std::format("{}  {:.2f}", bone, bones.weights[at]));
        toolui::label(u, "name", l);
    };
    toolui::Selection picked;
    if (!maskBone_.empty())
        for (std::size_t i = 0; i < bones.children.size(); ++i)
            if (bones.skeleton->nodes[i].name == maskBone_) picked.select(std::to_string(i));
    tree.selection = &picked;
    const auto listed = toolui::tree(ui, "bones", tree);
    mark("ag:mask:tree", ui, listed.node);
    if (listed.changed && picked.size() == 1) {
        const int i = bones.bone(*picked.keys.begin());
        if (i >= 0) maskBone_ = bones.skeleton->nodes[std::size_t(i)].name;
        ui.invalidate();
    }
    if (toggled) toggle(toggled->first, toggled->second);
    if (!maskBone_.empty()) {
        const Json& own = get(mask, "weights");
        if (const auto v = f.number_row(
                "boneweight", "ag:mask:weight", literal_text(maskBone_), "editor.animgraph.boneWeightTip"_k,
                {.value = double(number(own, maskBone_, 1.0f)), .min = 0.0, .max = 1.0, .step = 0.01})) {
            Json next = mask;
            next["weights"][maskBone_] = rounded(float(*v));
            write(next);
        }
        if (own.is_object() && own.contains(maskBone_)) {
            ui.row("clear-row", row_layout());
            if (f.button("clear", "ag:mask:clear", "editor.animgraph.clearWeight"_k,
                         "editor.animgraph.clearWeightTip"_k, f.can())) {
                Json next = mask;
                next["weights"].erase(maskBone_);
                if (next["weights"].empty()) next.erase("weights");
                write(next);
            }
            ui.close();
        }
    }
    AnimMaskDef def;
    std::vector<AnimGraphIssue> issues = read_anim_mask(mask, "", def);
    std::vector<float> unused;
    for (AnimGraphIssue& issue : anim_mask_weights(*bones.skeleton, def, "", unused)) issues.push_back(issue);
    for (std::size_t i = 0; i < issues.size() && i < 8; ++i)
        f.note("maskissue" + std::to_string(i), literal_text(issues[i].message), false);
}

// ---------------------------------------------------------------------------------------------------------------- check --
void AnimGraphPanel::declare_check(Form& f) {
    toolui::Ui& ui = f.ui;
    ui.row("check-row", row_layout());
    if (f.button("now", "ag:check:now", "editor.animgraph.checkNow"_k, "editor.animgraph.checkNowTip"_k)) run_check();
    ui.close();
    if (!checked_) {
        f.note("notyet", "editor.animgraph.notChecked"_k);
        return;
    }
    if (findings_.empty()) f.note("nothing", "editor.animgraph.nothingFound"_k);
    for (std::size_t i = 0; i < findings_.size() && i < 100; ++i) {
        const Json finding = findings_[i];
        const std::string n = std::to_string(i);
        ui.column("finding" + n, [] {
            toolui::Layout l;
            l.gap = toolui::Space::X4;
            l.shrink = 0.0f;
            return l;
        }());
        const bool error = text(finding, "severity") == "error";
        const std::string part = text(finding, "part"), kind = text(finding, "kind");
        f.heading("head", tr(error ? "editor.animgraph.errorAt"_k : "editor.animgraph.warningAt"_k,
                             Json::object({{"part", part}})));
        f.note("message", literal_text(text(finding, "message")), false);
        if (const std::string hint = text(finding, "hint"); !hint.empty()) f.note("hint", literal_text(hint));
        ui.row("buttons", row_layout());
        if (f.button("show", "ag:finding:show" + n, "editor.animgraph.show"_k, "editor.animgraph.showTip"_k)) {
            if (kind == "param_never_set")
                show_tab(Tab::Parameters);
            else
                go_to(part);
        }
        const Json& fix = get(finding, "fix");
        const std::string command = text(fix, "command");
        const Json args = get(fix, "args");
        const std::string shownArgs = args.dump(-1, ' ', false, Json::error_handler_t::replace);
        if (!command.empty() && shownArgs.find("<the clip") == std::string::npos) {
            const toolui::Text tip =
                tr(command.starts_with("animator.") ? "editor.animgraph.fixTip"_k : "editor.animgraph.fixFileTip"_k,
                   Json::object({{"command", command}, {"args", shownArgs}}));
            if (f.button("fix", "ag:finding:fix" + n, "editor.animgraph.fix"_k, tip, f.can())) {
                if (commit(model_->run(command, args))) {
                    sync_diagram();
                    drop_stale_selection();
                    run_check();
                }
            }
        }
        ui.close();
        ui.close();
    }
}

// ------------------------------------------------------------------------------------------------------------------ live --
void AnimGraphPanel::declare_live(Form& f) {
    toolui::Ui& ui = f.ui;
    const auto sources = [&](const Json& list, std::string_view key) {
        int n = 0;
        for (const Json& s : list) {
            if (++n > 16) break;
            std::string line = std::format("{} {:.0f}%", text(s, "clip"), double(number(s, "weight", 0.0f)) * 100.0);
            if (flag(s, "frozen")) line += " " + ui.strings().resolve("editor.animgraph.frozenMark"_k);
            f.note(std::string(key) + std::to_string(n), literal_text(line));
        }
    };
    if (ed_.play_ == PlayState::Edit) {
        f.note("stopped", "editor.animgraph.pressPlay"_k);
    } else if (!live_.is_object()) {
        f.note("nobody", "editor.animgraph.noRunning"_k);
    } else {
        const std::string id = live_entity();
        const Entity e = ed_.world().find_by_id(id);
        f.heading("watching", tr("editor.animgraph.watching"_k,
                                 Json::object({{"name", e.is_null() ? id : ed_.world().info(e).name}})));
        if (const std::string problem = text(live_, "problem"); !problem.empty())
            f.note("problem", literal_text(problem), false);
        f.note("state", tr("editor.animgraph.liveState"_k, Json::object({{"state", text(live_, "state")}})), false);
        if (const std::string clip = text(live_, "clip"); !clip.empty())
            f.note("clip",
                   tr("editor.animgraph.liveClip"_k,
                      Json::object(
                          {{"clip", clip}, {"time", std::format("{:.2f}", double(number(live_, "time", 0.0f)))}})),
                   false);
        sources(get(live_, "sources"), "source");
        if (const Json& fade = get(live_, "fading"); fade.is_number() || fade.is_object()) {
            const float t = fade.is_number() ? number(live_, "fading", 0.0f) : number(fade, "progress", 0.0f);
            f.note("fading",
                   tr("editor.animgraph.fading"_k,
                      Json::object({{"percent", int(std::lround(std::clamp(t, 0.0f, 1.0f) * 100.0f))}})),
                   false);
        }
        int n = 0;
        for (const Json& l : get(live_, "layers")) {
            if (++n > 32) break;
            f.note("layer" + std::to_string(n), literal_text(std::format("{}: {:.0f}% {} {}", text(l, "name"),
                                                                         double(number(l, "weight", 0.0f)) * 100.0,
                                                                         text(l, "state"), text(l, "clip"))));
        }
        const Json& log = get(live_, "transitions");
        if (log.is_array() && !log.empty()) {
            f.heading("loghead", "editor.animgraph.lastTransitions"_k);
            for (std::size_t i = 0; i < log.size() && i < 12; ++i) {
                const Json& t = log[log.size() - 1 - i];
                const std::string layer = text(t, "layer");
                f.note(
                    "log" + std::to_string(i),
                    toolui::Text("editor.anim_graph_forms.say.step"_k,
                                 Json{{"t", static_cast<long long>(std::clamp(number(t, "step", 0.0f), 0.0f, 1.0e9f))},
                                      {"layer", layer.empty() ? "" : " " + layer},
                                      {"t2", text(t, "from")},
                                      {"t3", text(t, "to")},
                                      {"t4", text(t, "reason")}}));
            }
        }
    }
    declare_scrub(f);
}

void AnimGraphPanel::declare_scrub(Form& f) {
    toolui::Ui& ui = f.ui;
    f.heading("scrubhead", "editor.animgraph.scrub"_k);
    const std::string id = live_entity();
    if (id.empty()) {
        f.note("noentity", "editor.animgraph.noEntity"_k);
        return;
    }
    Form look{f.p, f.ui, {}};  // nothing of it is written
    std::vector<std::string> paths;
    const Json& known = get(model_->doc(), "statePaths");
    if (known.is_array())
        for (const Json& p : known) {
            if (paths.size() >= 2000) break;
            if (p.is_string()) paths.push_back(p.get<std::string>());
        }
    bool changedValue = false;
    if (const auto v = look.pick_row("scrubstate", "ag:scrub:state", "ag:pick:", "editor.animgraph.state"_k,
                                     "editor.animgraph.scrubStateTip"_k, options_of(paths), scrubState_)) {
        scrubState_ = *v;
        changedValue = true;
    }
    if (const auto v =
            look.number_row("scrubtime", "ag:scrub:time", "editor.animgraph.seconds"_k, "editor.animgraph.secondsTip"_k,
                            {.value = scrubTime_, .min = 0.0, .max = 600.0, .step = 0.01})) {
        scrubTime_ = *v;
        changedValue = true;
    }
    for (const std::string& param : param_names(true)) {
        const auto it = scrubValues_.find(param);
        if (const auto v = look.number_row("v:" + menus::escaped_key(param), "ag:scrub:value:" + param,
                                           literal_text(param), "editor.animgraph.tryValueTip"_k,
                                           {.value = it != scrubValues_.end() ? it->second : 0.0, .step = 0.01})) {
            scrubValues_[param] = *v;
            changedValue = true;
        }
    }
    if (changedValue && !scrubState_.empty()) follow_ = true;
    if (const auto v = look.check_row("follow", "ag:scrub:follow", "editor.animgraph.markIt"_k,
                                      "editor.animgraph.markItTip"_k, follow_)) {
        follow_ = *v;
        changedValue = *v;
        if (!follow_) apply_live();
        ui.invalidate();
    }
    if (follow_ && changedValue && !scrubState_.empty()) {
        Json values = Json::object();
        for (const auto& [name, value] : scrubValues_) values[name] = value;
        const CommandResult r = ed_.engine_->commands().call(
            "animator.scrub",
            Json::object({{"entity", id}, {"state", scrubState_}, {"time", scrubTime_}, {"values", values}}));
        scrubResult_ = r.ok ? r.result : Json::object({{"problem", command_error_text(r.error)}});
        apply_live();
        ui.invalidate();
    }
    if (scrubResult_.is_object()) {
        if (const std::string problem = text(scrubResult_, "problem"); !problem.empty())
            f.note("scrubproblem", literal_text(problem), false);
        if (const std::string clip = text(scrubResult_, "clip"); !clip.empty())
            f.note("scrubclip",
                   tr("editor.animgraph.playsAt"_k,
                      Json::object({{"clip", clip},
                                    {"time", std::format("{:.2f}", double(number(scrubResult_, "time", 0.0f)))}})),
                   false);
        int n = 0;
        for (const Json& s : get(scrubResult_, "sources")) {
            if (++n > 16) break;
            f.note("scrubsource" + std::to_string(n),
                   literal_text(std::format("{} {:.0f}%", text(s, "clip"), double(number(s, "weight", 0.0f)) * 100.0)));
        }
    }
}

}  // namespace fa::editor
