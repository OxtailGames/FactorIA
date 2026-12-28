// The side column of the Model panel: the parameters of the picked node, the parts of the model, its knobs and the
// variants drawn from them. Every change is one model.edit call.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>

#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/pickers.h"
#include "fa/tooling/model_variants.h"
#include "modeler_panel_parts.h"
#include "modeler_panel_ui.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::Ui;
using toolui::operator""_k;
using model_ui::button_of;
using model_ui::line;
using model_ui::note;
using model_ui::section;
using model_ui::toned;
using model_ui::wide;

namespace {

double round6(double v) { return std::round(v * 1e6) / 1e6; }

std::string number_text(double v) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%.6g", v);
    return buf;
}

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

// A colour knob's value. `hex`: it is written "#rrggbb" (and goes back the same way); `n`: 3 or 4 numbers in a list.
bool read_colour(const Json& v, std::array<float, 4>& out, bool& hex, std::size_t& n) {
    out = {0.0f, 0.0f, 0.0f, 1.0f};
    hex = false;
    n = 3;
    if (v.is_string()) {
        const std::string s = v.get<std::string>();
        if (s.size() != 7 || s[0] != '#') return false;
        for (std::size_t i = 0; i < 3; ++i) {
            const int hi = hex_digit(s[1 + i * 2]), lo = hex_digit(s[2 + i * 2]);
            if (hi < 0 || lo < 0) return false;
            out[i] = static_cast<float>(hi * 16 + lo) / 255.0f;
        }
        hex = true;
        return true;
    }
    if (!v.is_array() || (v.size() != 3 && v.size() != 4)) return false;
    for (std::size_t i = 0; i < v.size(); ++i) {
        if (!v[i].is_number()) return false;
        out[i] = v[i].get<float>();
    }
    n = v.size();
    return true;
}

Json colour_json(const std::array<float, 4>& c, bool hex, std::size_t n) {
    if (hex) {
        char buf[16];
        const auto byte = [](float x) { return static_cast<int>(std::lround(std::clamp(x, 0.0f, 1.0f) * 255.0f)); };
        std::snprintf(buf, sizeof buf, "#%02x%02x%02x", byte(c[0]), byte(c[1]), byte(c[2]));
        return Json(std::string(buf));
    }
    Json a = Json::array();
    for (std::size_t i = 0; i < n && i < 4; ++i)
        a.push_back(std::round(static_cast<double>(c[i]) * 1e4) / 1e4);
    return a;
}

// Does a field of this type (as model.info lists it) take a knob of that type?
bool knob_fits(const std::string& fieldType, const std::string& knobType) {
    if (fieldType == "number" || fieldType == "integer" || fieldType == "vec3" || fieldType == "size3" ||
        fieldType == "count2" || fieldType == "count3")
        return knobType == "number";
    if (fieldType == "boolean") return knobType == "boolean";
    if (fieldType == "choice" || fieldType == "string") return knobType == "string";
    if (fieldType == "color") return knobType == "color";
    return false;
}

Text knob_tip(const ModelKnob& k) {
    if (k.uses.empty()) return Text("editor.model.knob_tip_unused"_k, Json{{"doc", k.doc}});
    return Text("editor.model.knob_tip_used"_k, Json{{"doc", k.doc},
                                                     {"n", k.uses.size()},
                                                     {"first", k.uses.front() + (k.uses.size() > 1 ? ", ..." : "")}});
}

bool is_number_list(const Json& v, std::size_t n) {
    if (!v.is_array() || v.size() != n) return false;
    return std::all_of(v.begin(), v.end(), [](const Json& e) { return e.is_number(); });
}

toolui::Layout grown_row() {
    toolui::Layout l = line();
    l.wrap = false;
    return l;
}

toolui::Layout filling() {
    toolui::Layout l;
    l.grow = 1.0f;
    l.shrink = 1.0f;
    l.minWidth = 0.0f;
    return l;
}

std::vector<toolui::DropOption> options_of(const std::vector<std::string>& keys) {
    std::vector<toolui::DropOption> out;
    out.reserve(keys.size());
    for (const std::string& key : keys) {
        toolui::DropOption o;
        o.key = key;
        o.name = literal_text(key);
        out.push_back(std::move(o));
    }
    return out;
}

}  // namespace

void ModelPanel::side(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    const bool usable = m.is_open() && m.valid();
    toolui::Layout out = model_ui::column(narrow_ ? 300.0f : 320.0f);
    ui.column("side", out);
    toolui::Layout area = filling();
    area.gap = toolui::Space::X4;
    area.minHeight = 0.0f;
    ui.scroll("scroll", area, "editor.model.side"_k);
    if (usable) {
        if (u_.painting && !u_.outline.on) paint_section(ui, host);
        if (u_.outline.on) outline_section(ui, host);
        params_section(ui, host);
        parts_section(ui, host);
        knobs_section(ui, host);
        compare_section(ui, host);
    }
    pair_section(ui, host);
    ui.close();
    ui.close();
}

// ---------------------------------------------------------------------------------------------------------- parameters --

void ModelPanel::params_section(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    toolui::SectionProps head;
    head.name = "editor.model.parameters"_k;
    section(ui, "params", head, nullptr, [&] {
        if (u_.selected.empty()) {
            note(ui, "pick", "editor.model.params_pick"_k);
            note(ui, "how", "editor.model.params_how"_k);
            return;
        }
        const Json* shownPtr = m.shown_node(u_.selected);
        if (!shownPtr) {
            note(ui, "gone", "editor.model.params_gone"_k);
            return;
        }
        // A copy: an edit in the loop below replaces the document the pointer points into.
        const Json shown = *shownPtr;
        const std::string op = shown.value("op", std::string());
        const std::string pointer = u_.selected;
        ui.row("node", line());
        {
            toolui::LabelProps p;
            p.text = literal_text(op);
            p.bold = true;
            toolui::label(ui, "op", p);
            note(ui, "pointer", literal_text(pointer));
        }
        ui.close();
        if (const Json* info = m.op_info(op)) note(ui, "doc", literal_text(info->value("doc", std::string())));
        const std::vector<Json> fields = m.fields_of(op);
        ui.column("fields", toolui::Layout{});
        // what is typed here belongs to this node of this document
        ui.edit_target(m.path() + pointer + "#" + std::to_string(serial_));
        for (const Json& f : fields) {
            const std::string key = f.value("key", std::string());
            if (key == "id" || key == "children" || key == "op" || key == "enabled") continue;
            ui.column(key, toolui::Layout{});
            parameter(ui, host, f, shown);
            ui.close();
        }
        ui.close();
    });
}

void ModelPanel::parameter(Ui& ui, const ModelPanelHost& host, const Json& field, const Json& shown) {
    ModelerModel& m = *host.model;
    const std::string key = field.value("key", std::string());
    const std::string type = field.value("type", std::string());
    const std::string pointer = u_.selected;
    const bool present = shown.contains(key);
    const Json fallback = field.contains("default") ? field["default"] : Json();
    const Json value = present ? shown[key] : fallback;
    const double lo = field.value("min", -1000.0), hi = field.value("max", 1000.0);
    const std::vector<ModelerBinding> bound = modeler_bindings(present ? shown[key] : Json(), key);
    const bool canEdit = can_edit(host);
    const std::string id = "mod:param:" + key;

    ui.row("head", grown_row());
    {
        toolui::LabelProps p;
        p.text = literal_text(key);
        p.tooltip = literal_text(field.value("doc", std::string()));
        p.layout = filling();
        toolui::label(ui, "name", p);
        if (present) {
            track("mod:reset:" + key, ui.child_id("reset"));
            toolui::ButtonProps reset =
                button_of("editor.model.reset"_k, canEdit, "editor.model.reset_tip"_k);
            reset.bare = true;
            if (toolui::button(ui, "reset", reset).clicked) {
                host.edited(m.set_values(pointer, Json::object({{key, Json()}}), "Reset " + key));
                ui.invalidate();
            }
        }
        if (bound.empty()) bind_button(ui, host, field, shown);
    }
    ui.close();
    if (bound.empty() && u_.bindKey == pointer + "#" + key) bind_form(ui, host, field, shown);
    if (!bound.empty()) {  // a knob drives (part of) this field: read-only here, Unbind makes it a plain value
        bound_parameter(ui, host, key, value, bound);
        return;
    }

    // The range of a slider: a very wide one is cut around the file's value, so that it stays usable. Typing takes any
    // number. The file's value, not the dragged one: the track must not move under the pointer.
    Json written;
    if (const Json* node = m.node(pointer); node && node->contains(key)) written = (*node)[key];
    const auto range = [&](double current, double def) {
        double a = lo, b = hi;
        if (b - a > 100.0) b = std::min(hi, std::max({10.0, std::fabs(current) * 3.0, std::fabs(def) * 4.0}));
        if (a < -100.0) a = std::max(lo, -b);
        return std::pair<double, double>{a, std::max(a, b)};
    };
    const std::string live = pointer + "#" + key;
    const auto commit = [&](const Json& v) {
        if (liveField_ == live) liveField_.clear();
        host.edited(m.set_values(pointer, Json::object({{key, v}})));
        ui.invalidate();
    };
    const auto commit_live = [&](const Json& v) {
        m.set_live(pointer, Json::object({{key, v}}));
        liveField_ = live;
        liveSeen_ = true;
        ui.invalidate();
    };
    // What a slider or a field did with the value: written when let go, shown while it goes, put back when given up.
    const auto apply = [&](const toolui::WidgetResult& r, const Json& v) {
        if (liveField_ == live) liveSeen_ = true;
        if (r.cancelled) {
            if (liveField_ == live) {
                m.clear_live();
                liveField_.clear();
                ui.invalidate();
            }
        } else if (r.committed) {
            commit(v);
        } else if (r.changed) {
            commit_live(v);
        }
    };

    if (type == "number" || type == "integer") {
        const bool whole = type == "integer";
        const double now = value.is_number() ? value.get<double>() : std::clamp(0.0, lo, hi);
        const double def = fallback.is_number() ? fallback.get<double>() : 0.0;
        const auto [a, b] = range(written.is_number() ? written.get<double>() : def, def);
        toolui::SliderProps p;
        p.name = literal_text(key);
        p.value = now;
        p.min = a;
        p.max = b;
        p.step = whole ? 1.0 : 0.0;
        p.decimals = whole ? 0 : 3;
        p.limitsTyped = false;
        p.enabled = canEdit;
        track(id, ui.child_id("value"));
        const toolui::NumberFieldResult r = toolui::slider(ui, "value", p);
        const Json v = whole ? Json(static_cast<std::int64_t>(std::llround(std::clamp(r.value, -1e9, 1e9))))
                             : Json(round6(r.value));
        apply(r, v);
    } else if (type == "boolean") {
        toolui::CheckboxProps p;
        p.name = literal_text(key);
        p.hideName = true;
        p.value = value.is_boolean() && value.get<bool>() ? toolui::CheckState::On : toolui::CheckState::Off;
        p.enabled = canEdit;
        track(id, ui.child_id("value"));
        const toolui::CheckResult r = toolui::checkbox(ui, "value", p);
        if (r.changed) commit(Json(r.checked));
    } else if (type == "vec3" || type == "size3" || type == "count3" || type == "count2") {
        const bool whole = type == "count3" || type == "count2";
        const int n = type == "count2" ? 2 : 3;
        std::array<double, 4> v{};
        if (type == "size3" || whole) v = {1, 1, 1, 0};
        const auto read = [n](const Json& from, std::array<double, 4>& to) {
            if (is_number_list(from, static_cast<std::size_t>(n)))
                for (int i = 0; i < n; ++i)
                    to[static_cast<std::size_t>(i)] = from[static_cast<std::size_t>(i)].get<double>();
            else if (from.is_number())
                to[0] = to[1] = to[2] = from.get<double>();
        };
        read(value, v);
        toolui::VectorFieldProps p;
        p.name = literal_text(key);
        p.values = v;
        p.count = n;
        p.enabled = canEdit;
        p.limitsTyped = false;
        if (whole) {
            p.min = lo;
            p.max = std::max(lo, std::min(hi, 64.0));
            p.step = 1.0;
            p.decimals = 0;
        } else {
            std::array<double, 4> base = v;
            read(written, base);
            const auto [a, b] = range(std::max({std::fabs(base[0]), std::fabs(base[1]), std::fabs(base[2])}), 1.0);
            p.min = a;
            p.max = b;
            p.decimals = 3;
        }
        track(id, ui.child_id("value"));
        const toolui::VectorFieldResult r = toolui::vector_field(ui, "value", p);
        Json list = Json::array();
        for (int i = 0; i < n; ++i) {
            const double x = r.values[static_cast<std::size_t>(i)];
            if (whole)
                list.push_back(static_cast<std::int64_t>(std::llround(std::clamp(x, -1e9, 1e9))));
            else
                list.push_back(round6(x));
        }
        apply(r, list);
    } else if (type == "choice" && field.contains("choices")) {
        std::vector<std::string> names;
        for (const Json& c : field["choices"])
            if (c.is_string()) names.push_back(c.get<std::string>());
        const std::string current = value.is_string() ? value.get<std::string>() : std::string();
        std::vector<toolui::DropOption> options = options_of(names);
        if (current.empty()) {
            toolui::DropOption none;
            none.key = "(default)";
            none.name = "editor.model.default"_k;
            options.insert(options.begin(), std::move(none));
        }
        toolui::DropDownProps p;
        p.name = literal_text(key);
        p.options = options;
        p.value = current.empty() ? std::string("(default)") : current;
        p.enabled = canEdit;
        track(id, ui.child_id("value"));
        const toolui::DropDownResult r = toolui::drop_down(ui, "value", p);
        if (r.changed && r.value != current && r.value != "(default)") commit(Json(r.value));
    } else if (type == "string") {
        toolui::TextFieldProps p;
        p.name = literal_text(key);
        p.value = value.is_string() ? value.get<std::string>() : std::string();
        p.enabled = canEdit;
        track(id, ui.child_id("value"));
        const toolui::TextFieldResult r = toolui::text_field(ui, "value", p);
        if (r.committed) commit(r.value.empty() && present ? Json() : Json(r.value));
    } else {
        // points, rings, faces queries, colours, children: edited with model.edit, shown as the JSON in the document
        if (shown.value("op", std::string()) == "outline" && (key == "points" || key == "holes")) {
            track("mod:outline:edit:" + key, ui.child_id("edit"));
            if (toolui::button(ui, "edit",
                               button_of("editor.model.edit_in_view"_k, canEdit, "editor.model.edit_in_view_tip"_k))
                    .clicked) {
                u_.outline.on = true;
                u_.painting = false;
                ui.invalidate();
            }
        }
        toolui::LabelProps p;
        std::string said = present ? value.dump() : std::string();
        if (said.size() > 120) {
            std::size_t cut = 120;
            while (cut > 0 && (static_cast<unsigned char>(said[cut]) & 0xC0) == 0x80) --cut;  // not inside a character
            said.resize(cut);
        }
        p.text = present ? literal_text(said) : Text("editor.model.not_set"_k);
        p.dim = true;
        p.wrap = true;
        p.tooltip = Text("editor.model.json_field_tip"_k,
                         Json{{"type", type}, {"target", pointer}, {"field", key}});
        p.layout.minWidth = 0.0f;
        toolui::label(ui, "value", p);
    }
}

void ModelPanel::bound_parameter(Ui& ui, const ModelPanelHost& host, const std::string& key, const Json&,
                                 const std::vector<ModelerBinding>& bindings) {
    ModelerModel& m = *host.model;
    const std::string pointer = u_.selected;
    const Json r = m.resolved_field(pointer, key);
    std::string said = r.is_null() ? std::string() : r.dump();
    if (said.size() > 80) {
        std::size_t cut = 80;
        while (cut > 0 && (static_cast<unsigned char>(said[cut]) & 0xC0) == 0x80) --cut;
        said = said.substr(0, cut) + "...";
    }
    toolui::LabelProps p;
    p.text = r.is_null() ? Text("editor.model.not_readable"_k) : literal_text("= " + said);
    p.dim = true;
    p.wrap = true;
    p.tooltip = "editor.model.bound_value_tip"_k;
    p.layout.minWidth = 0.0f;
    toolui::label(ui, "resolved", p);
    for (const ModelerBinding& b : bindings) {
        ui.row("bound" + b.param, line());
        note(ui, "what", Text("editor.model.bound"_k, Json{{"param", b.param}, {"knob", modeler_binding_text(b)}}));
        track("mod:unbind:" + b.param, ui.child_id("unbind"));
        const bool unbind =
            toolui::button(ui, "unbind",
                           button_of("editor.model.unbind"_k, can_edit(host), "editor.model.unbind_tip"_k))
                .clicked;
        ui.close();
        if (unbind) {
            host.edited(m.unbind_param(pointer, b.param));
            ui.invalidate();
            break;
        }
    }
}

// The "bind" button of a field; bind_form is what it asks for under it.
void ModelPanel::bind_button(Ui& ui, const ModelPanelHost& host, const Json& field, const Json& shown) {
    ModelerModel& m = *host.model;
    const std::vector<ModelKnob>* declared = m.knobs();
    if (!declared || declared->empty()) return;
    const std::string key = field.value("key", std::string());
    const std::string type = field.value("type", std::string());
    if (std::none_of(declared->begin(), declared->end(),
                     [&](const ModelKnob& k) { return knob_fits(type, k.type); }))
        return;
    const std::string pointer = u_.selected;
    const std::string mine = pointer + "#" + key;
    toolui::ButtonProps toggle =
        button_of("editor.model.bind"_k, can_edit(host), "editor.model.bind_tip"_k);
    toggle.style = toolui::ButtonStyle::Toggle;
    toggle.bare = true;
    toggle.on = u_.bindKey == mine;
    track("mod:bind:" + key, ui.child_id("bind"));
    if (toolui::button(ui, "bind", toggle).clicked) {
        u_.bindKey = u_.bindKey == mine ? std::string() : mine;
        ui.invalidate();
    }
}

// Which entry of a list, scale, offset, and the knob.
void ModelPanel::bind_form(Ui& ui, const ModelPanelHost& host, const Json& field, const Json& shown) {
    ModelerModel& m = *host.model;
    const std::vector<ModelKnob>* declared = m.knobs();
    if (!declared || declared->empty() || !can_edit(host)) return;
    const std::string key = field.value("key", std::string());
    const std::string type = field.value("type", std::string());
    const std::string pointer = u_.selected;
    ui.column("binding", toolui::Layout{});
    const std::vector<ModelKnob> list = *declared;  // a copy: the bind reads the document again
    const bool entries = shown.contains(key) && shown[key].is_array() && !shown[key].empty();
    int index = -1;
    if (entries) {
        static constexpr toolui::TextKey kAxes[] = {"editor.model.entry_x"_k, "editor.model.entry_y"_k,
                                                    "editor.model.entry_z"_k, "editor.model.entry_w"_k};
        const int n = static_cast<int>(std::min<std::size_t>(shown[key].size(), 4));
        u_.bindIndex = std::clamp(u_.bindIndex, 0, n - 1);
        note(ui, "which", "editor.model.bind_entry"_k);
        ui.row("entries", line());
        for (int i = 0; i < n; ++i) {
            toolui::ButtonProps p = button_of(kAxes[i]);
            p.style = toolui::ButtonStyle::Toggle;
            p.on = u_.bindIndex == i;
            const std::string k = "entry" + std::to_string(i);
            track("mod:bind:entry:" + std::to_string(i), ui.child_id(k));
            if (toolui::button(ui, k, p).clicked) {
                u_.bindIndex = i;
                ui.invalidate();
            }
        }
        ui.close();
        index = u_.bindIndex;
    }
    const auto number = [&](const char* k, const Text& name, double& value, const Text& tooltip) {
        ui.row(k, line());
        note(ui, "name", name);
        toolui::NumberFieldProps p;
        p.name = name;
        p.value = value;
        p.decimals = 4;
        p.tooltip = tooltip;
        p.layout = wide(100.0f);
        const toolui::NumberFieldResult r = toolui::number_field(ui, "value", p);
        if (r.committed || r.changed) value = r.value;
        ui.close();
    };
    number("scale", "editor.model.bind_scale"_k, u_.bindScale, "editor.model.bind_scale_tip"_k);
    number("offset", "editor.model.bind_offset"_k, u_.bindOffset, {});
    ui.row("knobs", line());
    for (const ModelKnob& k : list) {
        if (!knob_fits(type, k.type)) continue;
        track("mod:bind:knob:" + k.name, ui.child_id(k.name));
        if (toolui::button(ui, k.name, button_of(literal_text(k.name), true, literal_text(k.doc))).clicked) {
            std::optional<double> scale, offset;
            if (k.type == "number") {
                if (u_.bindScale != 1.0) scale = u_.bindScale;
                if (u_.bindOffset != 0.0) offset = u_.bindOffset;
            }
            const std::string param = index >= 0 ? key + "/" + std::to_string(index) : key;
            host.edited(m.bind_param(pointer, param, k.name, scale, offset));
            u_.bindKey.clear();
            ui.invalidate();
        }
    }
    ui.close();
    ui.close();
}

// --------------------------------------------------------------------------------------------------------------- parts --

void ModelPanel::parts_section(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    toolui::SectionProps head;
    head.name = "editor.model.parts"_k;
    section(ui, "parts", head, nullptr, [&] {
        Parts& parts = *parts_;
        if (!parts.made || parts.path != m.path() || parts.build != m.build_revision()) {
            parts.path = m.path();
            parts.build = m.build_revision();
            ++parts.made;
            parts.keys = {"(none)"};
            parts.texts = {ui.strings().resolve("editor.model.part_none"_k)};
            parts.tips = {std::string()};
            const ModelerBuildPtr build = m.build();
            std::map<std::string, std::size_t> triangles;
            if (build)
                for (const ModelPartInfo& info : build->parts) triangles[info.part] += info.triangles;
            for (const std::string& name : m.part_names()) {
                parts.keys.push_back(name);
                parts.texts.push_back(name);
                parts.tips.push_back(ui.strings().resolve(
                    Text("editor.model.part_tip"_k, Json{{"triangles", triangles[name]}})));
            }
            parts.rows.clear();
            for (std::size_t i = 0; i < parts.keys.size(); ++i) parts.rows[parts.keys[i]] = i;
        }
        if (parts.keys.size() == 1) {
            note(ui, "none", "editor.model.no_parts"_k);
            return;
        }
        const std::string wanted = u_.highlight.empty() ? std::string("(none)") : u_.highlight;
        if (!partsSelection_.contains(wanted)) partsSelection_.select(wanted);
        toolui::ListProps p;
        p.name = "editor.model.parts"_k;
        p.model = &parts;
        p.selection = &partsSelection_;
        p.multiple = false;
        p.layout.height = std::min(180.0f, static_cast<float>(parts.keys.size()) * 24.0f + 4.0f);
        p.layout.shrink = 0.0f;
        p.content = [this](Ui& u, const toolui::RowInfo& row) {
            track("mod:part:" + (row.key == "(none)" ? std::string("none") : std::string(row.key)),
                  std::string(u.scope()));
            toolui::LabelProps l;
            l.text = literal_text(row.text);
            l.layout.grow = 1.0f;
            l.layout.minWidth = 0.0f;
            toolui::label(u, "name", l);
        };
        const toolui::ListResult r = toolui::list(ui, "list", p);
        if (r.changed && !partsSelection_.keys.empty()) {
            const std::string now = *partsSelection_.keys.begin();
            u_.highlight = now == "(none)" ? std::string() : now;
            ui.invalidate();
        }
    });
}

// --------------------------------------------------------------------------------------------------------------- knobs --

void ModelPanel::knobs_section(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    const std::vector<ModelKnob>* declared = m.knobs();
    if (!declared) return;
    const std::vector<ModelKnob> list = *declared;  // a copy: an edit reads the document again and replaces the vector
    toolui::SectionProps head;
    head.name = Text("editor.model.knobs"_k, Json{{"n", list.size()}});
    head.tooltip = "editor.model.knobs_tip"_k;
    const std::string header = section(ui, "knobs", head, nullptr, [&] {
        ui.column("list", toolui::Layout{});
        ui.edit_target(m.path() + "#knobs" + std::to_string(serial_));
        if (list.empty()) note(ui, "none", "editor.model.no_knobs"_k);
        bool removed = false;
        for (const ModelKnob& k : list) {
            ui.column(k.name, toolui::Layout{});
            ui.row("head", grown_row());
            toolui::LabelProps name;
            name.text = literal_text(k.name);
            name.tooltip = knob_tip(k);
            name.layout = filling();
            toolui::label(ui, "name", name);
            toolui::ButtonProps remove = button_of("editor.model.knob_remove"_k, can_edit(host),
                                                   "editor.model.knob_remove_tip"_k);
            remove.bare = true;
            track("mod:knob:remove:" + k.name, ui.child_id("remove"));
            const bool now = toolui::button(ui, "remove", remove).clicked;
            ui.close();
            if (now && !removed) {
                removed = true;  // the rest of this build shows the list as it was
                host.edited(m.remove_knob(k.name));
                ui.invalidate();
            }
            knob_value(ui, host, k);
            ui.close();
        }
        ui.close();
        knob_form(ui, host);
        variants_form(ui, host);
    });
    track("mod:knobs:header", header);
}

void ModelPanel::knob_value(Ui& ui, const ModelPanelHost& host, const ModelKnob& k) {
    ModelerModel& m = *host.model;
    const Json cur = m.shown_knob_default(k.name);
    const std::string path = "/knobs/" + k.name;
    const std::string id = "mod:knob:" + k.name;
    const bool canEdit = can_edit(host);
    const Text tip = knob_tip(k);
    const auto commit = [&](const Json& v) {
        if (liveKnob_ == k.name) liveKnob_.clear();
        host.edited(m.set_knob(k.name, Json::object({{"default", v}}), "Set knob " + k.name));
        ui.invalidate();
    };
    const auto apply = [&](const toolui::WidgetResult& r, const Json& v) {
        if (liveKnob_ == k.name) liveSeen_ = true;
        if (r.cancelled) {
            if (liveKnob_ == k.name) {
                m.clear_live();
                liveKnob_.clear();
                ui.invalidate();
            }
        } else if (r.committed) {
            commit(v);
        } else if (r.changed) {
            m.set_live(path, Json::object({{"default", v}}));
            liveKnob_ = k.name;
            liveSeen_ = true;
            ui.invalidate();
        }
    };
    // Choices of any type are listed by the text of each.
    const auto choose = [&](const std::string& current, const std::vector<std::string>& names,
                            const std::vector<Json>& values) {
        const std::vector<toolui::DropOption> options = options_of(names);
        toolui::DropDownProps p;
        p.name = literal_text(k.name);
        p.options = options;
        p.value = current;
        p.tooltip = tip;
        p.enabled = canEdit;
        track(id, ui.child_id("value"));
        const toolui::DropDownResult r = toolui::drop_down(ui, "value", p);
        if (!r.changed || r.value == current) return;
        for (std::size_t i = 0; i < names.size(); ++i)
            if (names[i] == r.value) {
                commit(values[i]);
                break;
            }
    };
    std::vector<std::string> names;
    std::vector<Json> values;
    for (const Json& c : k.choices) {
        if (k.type == "number" && !c.is_number()) continue;
        names.push_back(c.is_number() ? number_text(c.get<double>())
                        : c.is_string() ? c.get<std::string>()
                                        : c.dump());
        values.push_back(c);
    }

    if (k.type == "number") {
        const double now = cur.is_number() ? cur.get<double>() : k.def.is_number() ? k.def.get<double>() : 0.0;
        if (!names.empty()) {
            choose(number_text(now), names, values);
            return;
        }
        toolui::NumberFieldResult r;
        const double step = k.step && *k.step > 0 ? *k.step : 0.0;
        if (k.min && k.max) {
            toolui::SliderProps p;
            p.name = literal_text(k.name);
            p.value = now;
            p.min = *k.min;
            p.max = std::max(*k.min, *k.max);
            p.step = step;
            p.decimals = 3;
            p.tooltip = tip;
            p.enabled = canEdit;
            track(id, ui.child_id("value"));
            r = toolui::slider(ui, "value", p);
        } else {
            toolui::NumberFieldProps p;
            p.name = literal_text(k.name);
            p.value = now;
            if (k.min) p.min = *k.min;
            if (k.max) p.max = *k.max;
            p.step = step;
            p.decimals = 3;
            p.tooltip = tip;
            p.enabled = canEdit;
            track(id, ui.child_id("value"));
            r = toolui::number_field(ui, "value", p);
        }
        apply(r, Json(round6(r.value)));
    } else if (k.type == "boolean") {
        toolui::CheckboxProps p;
        p.name = literal_text(k.name);
        p.hideName = true;
        p.value = cur.is_boolean() && cur.get<bool>() ? toolui::CheckState::On : toolui::CheckState::Off;
        p.tooltip = tip;
        p.enabled = canEdit;
        track(id, ui.child_id("value"));
        const toolui::CheckResult r = toolui::checkbox(ui, "value", p);
        if (r.changed) commit(Json(r.checked));
    } else if (k.type == "string") {
        const std::string current = cur.is_string() ? cur.get<std::string>() : std::string();
        if (!names.empty()) {
            choose(current, names, values);
            return;
        }
        toolui::TextFieldProps p;
        p.name = literal_text(k.name);
        p.value = current;
        p.tooltip = tip;
        p.enabled = canEdit;
        track(id, ui.child_id("value"));
        const toolui::TextFieldResult r = toolui::text_field(ui, "value", p);
        if (r.committed && !r.value.empty()) commit(Json(r.value));
    } else if (k.type == "color") {
        std::array<float, 4> c{};
        bool hex = false;
        std::size_t n = 3;
        if (!names.empty()) {
            choose(cur.dump(), names, values);
        } else if (read_colour(cur, c, hex, n)) {
            toolui::ColorFieldProps p;
            p.name = literal_text(k.name);
            p.value = Color(c[0], c[1], c[2], c[3]);
            p.alpha = n == 4;
            p.dropper = host.dropper;
            p.tooltip = tip;
            p.enabled = canEdit;
            track(id, ui.child_id("value"));
            const toolui::ColorFieldResult r = toolui::color_field(ui, "value", p);
            apply(r, colour_json({r.value.r, r.value.g, r.value.b, r.value.a}, hex, n));
        } else {
            note(ui, "value", literal_text(cur.dump()));
        }
    } else {
        note(ui, "value", literal_text(cur.dump()));
    }
}

void ModelPanel::knob_form(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    const bool canEdit = can_edit(host);
    toolui::SectionProps head;
    head.name = "editor.model.knob_new"_k;
    head.tooltip = "editor.model.knob_new_tip"_k;
    const std::string header = section(ui, "new", head, &u_.knobNewOpen, [&] {
        ui.column("form", toolui::Layout{});
        ui.edit_target(m.path() + "#newknob" + std::to_string(serial_));
        const auto text = [&](const char* key, const char* id, const Text& name, std::string& value) {
            toolui::TextFieldProps p;
            p.name = name;
            p.placeholder = name;
            p.value = value;
            p.enabled = canEdit;
            track(id, ui.child_id(key));
            const toolui::TextFieldResult r = toolui::text_field(ui, key, p);
            if (r.changed || r.committed) value = r.value;
        };
        const auto number = [&](const char* key, const Text& name, double& value, double step) {
            ui.row(key, line());
            note(ui, "name", name);
            toolui::NumberFieldProps p;
            p.name = name;
            p.value = value;
            p.step = step;
            p.decimals = 3;
            p.enabled = canEdit;
            p.layout = wide(110.0f);
            const toolui::NumberFieldResult r = toolui::number_field(ui, "value", p);
            if (r.changed || r.committed) value = r.value;
            ui.close();
        };
        const auto box = [&](const char* key, const char* id, const Text& name, bool& value) {
            toolui::CheckboxProps p;
            p.name = name;
            p.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
            p.enabled = canEdit;
            track(id, ui.child_id(key));
            const toolui::CheckResult r = toolui::checkbox(ui, key, p);
            if (r.changed) {
                value = r.checked;
                ui.invalidate();
            }
        };
        text("name", "mod:knob:new:name", "editor.model.knob_name"_k, u_.knobNewName);
        {
            static constexpr toolui::TextKey kTypes[] = {
                "editor.model.knob_number"_k, "editor.model.knob_switch"_k, "editor.model.knob_colour"_k,
                "editor.model.knob_text"_k};
            std::vector<toolui::DropOption> options;
            for (int i = 0; i < 4; ++i) {
                toolui::DropOption o;
                o.key = std::to_string(i);
                o.name = kTypes[i];
                options.push_back(std::move(o));
            }
            toolui::DropDownProps p;
            p.name = "editor.model.knob_type"_k;
            p.options = options;
            u_.knobNewType = std::clamp(u_.knobNewType, 0, 3);
            p.value = std::to_string(u_.knobNewType);
            p.enabled = canEdit;
            track("mod:knob:new:type", ui.child_id("type"));
            const toolui::DropDownResult r = toolui::drop_down(ui, "type", p);
            if (r.changed && r.value.size() == 1 && r.value[0] >= '0' && r.value[0] <= '3') {
                u_.knobNewType = r.value[0] - '0';
                ui.invalidate();
            }
        }
        if (u_.knobNewType == 0) {
            number("default", "editor.model.knob_default"_k, u_.knobNewDefault, 0.1);
            box("range", "mod:knob:new:range", "editor.model.knob_range"_k, u_.knobNewRange);
            if (u_.knobNewRange) {
                number("min", "editor.model.knob_min"_k, u_.knobNewMin, 0.0);
                number("max", "editor.model.knob_max"_k, u_.knobNewMax, 0.0);
            }
        } else if (u_.knobNewType == 1) {
            box("on", "mod:knob:new:on", "editor.model.knob_on"_k, u_.knobNewBool);
        } else if (u_.knobNewType == 2) {
            toolui::ColorFieldProps p;
            p.name = "editor.model.knob_default"_k;
            p.value = Color(u_.knobNewColour[0], u_.knobNewColour[1], u_.knobNewColour[2]);
            p.alpha = false;
            p.dropper = host.dropper;
            p.enabled = canEdit;
            const toolui::ColorFieldResult r = toolui::color_field(ui, "colour", p);
            if (r.changed || r.cancelled) u_.knobNewColour = {r.value.r, r.value.g, r.value.b};
        } else {
            text("text", "mod:knob:new:text", "editor.model.knob_default_text"_k, u_.knobNewText);
        }
        text("doc", "mod:knob:new:doc", "editor.model.knob_doc"_k, u_.knobNewDoc);
        track("mod:knob:new:add", ui.child_id("add"));
        if (toolui::button(ui, "add", button_of("editor.model.knob_add"_k, canEdit)).clicked) {
            ui.invalidate();
            if (u_.knobNewName.empty() || u_.knobNewDoc.empty()) {
                u_.knobFormError = ui.strings().resolve("editor.model.knob_needs"_k);
            } else {
                Json values = Json::object({{"doc", u_.knobNewDoc}});
                if (u_.knobNewType == 0) {
                    values["default"] = u_.knobNewDefault;
                    if (u_.knobNewRange) {
                        values["min"] = u_.knobNewMin;
                        values["max"] = u_.knobNewMax;
                    }
                } else if (u_.knobNewType == 1) {
                    values["default"] = u_.knobNewBool;
                } else if (u_.knobNewType == 2) {
                    values["default"] = colour_json(
                        {u_.knobNewColour[0], u_.knobNewColour[1], u_.knobNewColour[2], 1.0f}, false, 3);
                } else {
                    values["default"] = u_.knobNewText;
                }
                const ModelerEditOutcome out = m.set_knob(u_.knobNewName, values, "Add knob " + u_.knobNewName);
                if (out.ok) {
                    host.edited(out);
                    u_.knobFormError.clear();
                    u_.knobNewName.clear();
                    u_.knobNewDoc.clear();
                } else {
                    u_.knobFormError = out.error;
                }
            }
        }
        if (!u_.knobFormError.empty())
            toned(ui, "error", literal_text(u_.knobFormError), toolui::ColorRole::Danger);
        ui.close();
    });
    track("mod:knob:newform", header);
}

void ModelPanel::variants_form(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    const std::vector<ModelKnob>* declared = m.knobs();
    if (!declared) return;
    const std::vector<ModelKnob> list = *declared;
    const bool canEdit = can_edit(host);
    toolui::SectionProps head;
    head.name = "editor.model.variants"_k;
    head.tooltip = "editor.model.variants_tip"_k;
    const std::string header = section(ui, "variants", head, &u_.variantsOpen, [&] {
        if (list.empty()) {
            note(ui, "need", "editor.model.variants_need_knobs"_k);
            return;
        }
        const auto number = [&](const char* key, const char* id, const Text& name, const Text& tooltip, int& value,
                                int lo, int hi) {
            ui.row(key, line());
            note(ui, "name", name);
            toolui::NumberFieldProps p;
            p.name = name;
            p.value = value;
            p.min = lo;
            p.max = hi;
            p.step = 1.0;
            p.decimals = 0;
            p.tooltip = tooltip;
            p.enabled = canEdit;
            p.layout = wide(110.0f);
            track(id, ui.child_id("value"));
            const toolui::NumberFieldResult r = toolui::number_field(ui, "value", p);
            if (r.committed) value = static_cast<int>(std::llround(std::clamp(r.value, static_cast<double>(lo),
                                                                              static_cast<double>(hi))));
            ui.close();
        };
        number("count", "mod:variants:count", "editor.model.variants_count"_k,
               Text("editor.model.variants_count_tip"_k, Json{{"max", kModelVariantsMax}}), u_.variantsCount, 1,
               kModelVariantsMax);
        number("seed", "mod:variants:seed", "editor.model.variants_seed"_k, "editor.model.variants_seed_tip"_k,
               u_.variantsSeed, 0, 2147483647);
        note(ui, "vary_title", "editor.model.variants_vary"_k);
        std::vector<std::string> vary;
        ui.row("vary", line());
        for (const ModelKnob& k : list) {
            const bool unvaried = k.type == "string" && k.choices.empty();
            const auto found = u_.variantsVary.find(k.name);
            const bool on = found != u_.variantsVary.end() ? found->second : (k.type != "boolean" && !unvaried);
            toolui::CheckboxProps p;
            p.name = literal_text(k.name);
            p.value = on ? toolui::CheckState::On : toolui::CheckState::Off;
            p.tooltip = k.type == "boolean" ? Text("editor.model.vary_switch"_k)
                        : unvaried          ? Text("editor.model.vary_text"_k)
                                            : Text("editor.model.vary_range"_k);
            p.enabled = canEdit;
            track("mod:variants:vary:" + k.name, ui.child_id(k.name));
            const toolui::CheckResult r = toolui::checkbox(ui, k.name, p);
            if (r.changed) {
                u_.variantsVary[k.name] = r.checked;
                ui.invalidate();
            }
            if (on) vary.push_back(k.name);
        }
        ui.close();
        toolui::CheckboxProps over;
        over.name = "editor.model.variants_overwrite"_k;
        over.value = u_.variantsOverwrite ? toolui::CheckState::On : toolui::CheckState::Off;
        over.tooltip = "editor.model.variants_overwrite_tip"_k;
        over.enabled = canEdit;
        track("mod:variants:overwrite", ui.child_id("overwrite"));
        const toolui::CheckResult checked = toolui::checkbox(ui, "overwrite", over);
        if (checked.changed) {
            u_.variantsOverwrite = checked.checked;
            ui.invalidate();
        }
        if (u_.variantsStage != 0) {
            ui.row("running", line());
            track("mod:variants:cancel", ui.child_id("cancel"));
            if (toolui::button(ui, "cancel", button_of("editor.model.cancel"_k)).clicked) {
                host.cancelVariants();
                ui.invalidate();
            }
            track("mod:variants:running", ui.child_id("what"));
            note(ui, "what",
                 Text(u_.variantsStage == 1 ? "editor.model.variants_drawing"_k : "editor.model.variants_sheet"_k,
                      Json{{"seconds", std::floor(host.variantsSeconds())}}));
            ui.close();
        } else {
            toolui::ButtonProps run = button_of(
                "editor.model.variants_run"_k, canEdit && m.valid() && !vary.empty(),
                vary.empty() ? Text("editor.model.variants_run_none"_k) : Text("editor.model.variants_run_tip"_k));
            if (u_.variantsOverwrite) run.style = toolui::ButtonStyle::Danger;  // it replaces the files of a run
            track("mod:variants:run", ui.child_id("run"));
            if (toolui::button(ui, "run", run).clicked) {
                host.startVariants(vary);
                ui.invalidate();
            }
        }
        if (!u_.variantsMessage.empty()) {
            track("mod:variants:message", ui.child_id("message"));
            toned(ui, "message", literal_text(u_.variantsMessage),
                  u_.variantsBad ? toolui::ColorRole::Danger : toolui::ColorRole::Ok);
        }
    });
    track("mod:variants", header);
}

}  // namespace fa::editor
