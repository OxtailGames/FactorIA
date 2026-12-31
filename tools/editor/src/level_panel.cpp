#include "level_panel.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>

#include "fa/toolui/theme.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/pickers.h"
#include "panel_parts.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

constexpr float kRow = 26.0f;          // of a row of the group, slot and finding lists
constexpr float kBrushTable = 220.0f;  // the tallest the brush table gets
constexpr std::size_t kListed = 200;   // findings the panel lists (the viewport draws more)
constexpr float kLabel = 92.0f;        // the names at the left of the fields

struct ModeEntry {
    LevelToolMode mode;
    Text name, hint;
};

const ModeEntry* mode_entries() {
    static const ModeEntry kModes[kLevelToolModeCount] = {
        {LevelToolMode::Off, "editor.level.mode.off"_k, "editor.level.hint.off"_k},
        {LevelToolMode::Select, "editor.level.mode.select"_k, "editor.level.hint.select"_k},
        {LevelToolMode::Box, "editor.level.mode.box"_k, "editor.level.hint.box"_k},
        {LevelToolMode::Polygon, "editor.level.mode.polygon"_k, "editor.level.hint.polygon"_k},
        {LevelToolMode::Face, "editor.level.mode.face"_k, "editor.level.hint.face"_k},
        {LevelToolMode::Edge, "editor.level.mode.edge"_k, "editor.level.hint.edge"_k},
        {LevelToolMode::Vertex, "editor.level.mode.vertex"_k, "editor.level.hint.vertex"_k},
        {LevelToolMode::Move, "editor.level.mode.move"_k, "editor.level.hint.move"_k},
        {LevelToolMode::Rotate, "editor.level.mode.rotate"_k, "editor.level.hint.rotate"_k},
        {LevelToolMode::Clip, "editor.level.mode.clip"_k, "editor.level.hint.clip"_k},
        {LevelToolMode::Hollow, "editor.level.mode.hollow"_k, "editor.level.hint.hollow"_k}};
    return kModes;
}

std::string colour_hex(const LevelColor& c) {
    char buf[16];
    if (c.a == 255)
        std::snprintf(buf, sizeof buf, "#%02x%02x%02x", c.r, c.g, c.b);
    else
        std::snprintf(buf, sizeof buf, "#%02x%02x%02x%02x", c.r, c.g, c.b, c.a);
    return buf;
}

Color to_color(const LevelColor& c) {
    return Color{static_cast<float>(c.r) / 255.0f, static_cast<float>(c.g) / 255.0f, static_cast<float>(c.b) / 255.0f,
                 static_cast<float>(c.a) / 255.0f};
}

LevelColor to_level(const Color& c) {
    const auto byte = [](float f) {
        return static_cast<std::uint8_t>(static_cast<int>(std::clamp(f, 0.0f, 1.0f) * 255.0f + 0.5f));
    };
    LevelColor out;
    out.r = byte(c.r);
    out.g = byte(c.g);
    out.b = byte(c.b);
    out.a = byte(c.a);
    return out;
}

// True when the group, or one of its parents, is hidden.
bool group_hidden(const LevelDoc& doc, const std::string& id) {
    std::string at = id;
    for (std::size_t guard = 0; !at.empty() && guard <= doc.groups.size(); ++guard) {
        const int g = level_group_index(doc, at);
        if (g < 0) return false;
        if (!doc.groups[std::size_t(g)].visible) return true;
        at = doc.groups[std::size_t(g)].parent;
    }
    return false;
}

// An id that no brush or group of the document has: base, base2, base3...
std::string unique_id(const LevelDoc& doc, const std::string& base) {
    for (int n = 1; n < 100000; ++n) {
        const std::string id = n == 1 ? base : base + std::to_string(n);
        if (level_brush_index(doc, id) < 0 && level_group_index(doc, id) < 0) return id;
    }
    return base + "x";
}

// A label that is a valid slot or group id: letters, digits and _ - . (what the user typed, the rest dropped), at most 48
// characters.
std::string id_from_text(const std::string& text) {
    std::string out;
    for (const char c : text) {
        const bool ok = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' ||
                        c == '-' || c == '.';
        if (ok)
            out += c;
        else if (c == ' ')
            out += '_';
    }
    if (out.size() > 48) out.resize(48);
    return out;
}

Json strings_json(const std::vector<std::string>& v) {
    Json a = Json::array();
    for (const std::string& s : v) a.push_back(s);
    return a;
}

toolui::SectionProps section(const Text& name, bool open) {
    toolui::SectionProps p;
    p.name = name;
    p.defaultOpen = open;
    return p;
}

toolui::NumberFieldProps number_props(const Text& name, double value, double min, double max, bool editable,
                                      float width = 72.0f) {
    toolui::NumberFieldProps n;
    n.name = name;
    n.value = value;
    n.min = min;
    n.max = max;
    n.enabled = editable;
    n.reason = "editor.level.gameRuns"_k;
    n.layout.width = width;
    n.layout.shrink = 1.0f;
    n.layout.minWidth = 56.0f;  // the number stays readable in a narrow panel
    return n;
}

bool check_box(toolui::Ui& ui, const char* key, const Text& name, const Text& tip, bool& value, bool editable = true) {
    toolui::CheckboxProps c;
    c.name = name;
    c.tooltip = tip;
    c.value = value ? toolui::CheckState::On : toolui::CheckState::Off;
    c.enabled = editable;
    c.reason = "editor.level.gameRuns"_k;
    const toolui::CheckResult r = toolui::checkbox(ui, key, c);
    if (r.changed) value = r.checked;
    return r.changed;
}

}  // namespace

std::optional<std::size_t> LevelPanel::Brushes::index_of(std::string_view key) const {
    if (!indexed) {
        index.clear();
        for (std::size_t i = 0; i < count(); ++i) index.emplace(doc->brushes[i].id, i);
        indexed = true;
    }
    const auto it = index.find(std::string(key));
    if (it == index.end()) return std::nullopt;
    return it->second;
}

std::string LevelPanel::Brushes::text(std::size_t row) const {
    const LevelBrush& b = doc->brushes[row];
    return b.name.empty() ? b.id : b.name + " (" + b.id + ")";
}

std::string LevelPanel::Brushes::cell(std::size_t row, std::string_view column) const {
    const LevelBrush& b = doc->brushes[row];
    if (column == "name") return text(row);
    if (column == "kind") return level_kind_name(b.kind);
    if (column == "op") return level_mode_name(b.mode);
    if (column == "group") return b.group.empty() ? "-" : b.group;
    return {};
}

void LevelPanel::forget() {
    shownPath_.clear();
    brushes_.doc.reset();
    brushes_.indexed = false;
    brushSelection_.clear();
    shownSelected_.clear();
    listsVersion_ = ~std::uint64_t{0};
    groupSelection_.clear();
    slotSelection_.clear();
    findingSelection_.clear();
    findingsJob_ = nullptr;
    pickedFinding_ = shownFocus_ = -1;
    formSlot_.clear();
    nameGroup_.clear();
    later_.clear();
    lastList_.clear();
}

void LevelPanel::take_keys(toolui::Ui& ui, std::string list) {
    lastList_ = std::move(list);
    ui.set_focus(lastList_);
}

void LevelPanel::mark(const char* name, std::string id) { nodes_.emplace_back(name, std::move(id)); }

void LevelPanel::run(const LevelHost& host, std::string command, Json args, std::function<void()> done) {
    later_.push_back([&host, command = std::move(command), args = std::move(args), done = std::move(done)] {
        if (host.run && host.run(command, args) && done) done();
    });
}

// An edit that writes the whole document: refused when the file changed since it was read. It is made of the document as it
// is when the command runs, so two edits of one build (a number given up by a press on a button) do not undo each other.
void LevelPanel::run_from(const LevelHost& host, std::function<LevelDoc(const LevelDoc&)> edit) {
    later_.push_back([&host, path = host.state->openPath, edit = std::move(edit)] {
        if (host.finishWrites) host.finishWrites();
        const std::shared_ptr<const LevelDoc> basis = host.state->doc;
        if (!host.runFrom || !basis || host.state->openPath != path) return;
        host.runFrom("level.restore", level_replace_args(path, edit(*basis)), *basis);
    });
}

void LevelPanel::set_slot(const LevelHost& host, const std::string& slot, const char* field, Json value) {
    run(host, "level.set_materials",
        Json::object({{"path", host.state->openPath},
                      {"materials", Json::object({{slot, Json::object({{field, std::move(value)}})}})}}));
}

bool LevelPanel::button(toolui::Ui& ui, const char* key, const char* node, const Text& name, const Text& tip,
                        bool enabled, const Text& reason, bool gives) {
    mark(node, ui.child_id(key));
    toolui::ButtonProps b;
    b.name = name;
    b.tooltip = tip;
    b.enabled = enabled;
    b.reason = reason;
    b.layout.shrink = gives ? 1.0f : 0.0f;
    if (gives) b.layout.minWidth = 0.0f;
    return toolui::button(ui, key, b).clicked;
}

void LevelPanel::declare(toolui::Ui& ui, const LevelHost& host) {
    nodes_.clear();
    later_.clear();
    guidesShown_ = false;
    LevelUi& u = *host.state;

    toolui::NodeDesc root;
    root.kind = "levelPanel";
    root.role = toolui::Role::Group;
    root.name = "editor.panel.level"_k;
    root.layout = panel_filling();
    root.layout.gap = toolui::Space::X4;
    root.layout.padding(toolui::Space::X6);
    root.input.focus = true;  // where a press on a button puts the keyboard; it goes back to the list below
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;
    const std::string rootId = ui.child_id("level");
    ui.open("level", root);

    declare_open(ui, host);
    // A command below replaces u.doc: this one stays valid for the whole build.
    const std::shared_ptr<const LevelDoc> held = u.doc;
    if (u.openPath != shownPath_) {
        forget();
        shownPath_ = u.openPath;
    }
    if (!held) {
        panel_note(ui, "empty", "editor.level.empty"_k);
        if (!u.error.empty()) {
            panel_note(ui, "error", literal_text(u.error), true);
            panel_note(ui, "fix", "editor.level.fix"_k);
        }
    } else {
        const LevelDoc& doc = *held;
        sync_lists(doc, u.docVersion);
        toolui::ScrollAreaProps body;
        body.name = "editor.panel.level"_k;
        body.layout = panel_filling();
        body.layout.direction = toolui::Direction::Column;
        body.layout.gap = toolui::Space::X4;
        mark("lev:body", ui.child_id("body"));
        toolui::scroll_area_begin(ui, "body", body);
        ui.edit_target(u.openPath);
        if (!host.editable) panel_note(ui, "running", "editor.level.gameRuns"_k);
        if (!u.noUndoNote.empty()) panel_note(ui, "no-undo", u.noUndoNote);
        panel_note(ui, "doc", literal_text(u.openPath));
        panel_note(ui, "size",
                   Text("editor.level.size"_k, Json{{"brushes", doc.brushes.size()},
                                                    {"groups", doc.groups.size()},
                                                    {"slots", doc.materials.size()},
                                                    {"cell", std::format("{:g}", doc.cellSize)}}));
        ui.row("scene-row", panel_line());
        if (button(ui, "add-to-scene", "lev:addToScene", "editor.level.addToScene"_k, "editor.level.addToSceneTip"_k,
                   host.editable, "editor.level.gameRuns"_k))
            later_.push_back([&host] {
                if (host.addToScene) host.addToScene();
            });
        ui.close();
        declare_tool(ui, host);
        declare_guides(ui, host, doc);
        declare_check(ui, host);
        declare_brushes(ui, host, doc);
        declare_groups(ui, host, doc);
        declare_materials(ui, host, doc);
        declare_edits(ui, host);
        toolui::scroll_area_end(ui);
    }
    ui.close();
    // A list that was clicked keeps the arrows and Delete after a press on one of the panel's buttons.
    if (!lastList_.empty() && ui.focus() == rootId && ui.find(lastList_)) ui.set_focus(lastList_);
    if (!later_.empty()) {
        std::vector<std::function<void()>> now;
        now.swap(later_);
        for (const auto& f : now) f();
        ui.invalidate();
    }
}

// The rows of the group and slot lists, made again when the document changes.
void LevelPanel::sync_lists(const LevelDoc& doc, std::uint64_t version) {
    if (listsVersion_ == version) return;
    listsVersion_ = version;
    groups_.items.clear();
    for (const LevelGroup& g : doc.groups)
        groups_.items.push_back({g.id, g.name.empty() ? g.id : g.name, std::nullopt});
    groups_.changed();
    slots_.items.clear();
    for (const LevelMaterial& m : doc.materials) slots_.items.push_back({m.name, m.name, std::nullopt});
    slots_.changed();
}

void LevelPanel::declare_open(toolui::Ui& ui, const LevelHost& host) {
    LevelUi& u = *host.state;
    ui.row("open-row", panel_line());
    mark("lev:path", ui.child_id("path"));
    toolui::TextFieldProps path;
    path.name = "editor.level.path"_k;
    path.value = u.path;
    path.placeholder = toolui::Text("editor.level.say.assetsLevelsHallLevelJson"_k);
    path.reportsEdits = false;
    path.layout.grow = 1.0f;
    path.layout.minWidth = 0.0f;
    const toolui::TextFieldResult typed = toolui::text_field(ui, "path", path);
    if (typed.changed || typed.committed) u.path = typed.value;
    const bool pressed =
        button(ui, "open", "lev:open", "editor.level.open"_k, {}, !u.path.empty(), "editor.level.typePath"_k);
    if ((pressed || typed.submitted) && !u.path.empty())
        later_.push_back([&host, p = u.path] {
            if (host.open) host.open(p);
        });
    if (button(ui, "reload", "lev:reload", "editor.level.reload"_k, {}, !u.openPath.empty(),
               "editor.level.nothingOpen"_k))
        later_.push_back([&host] {
            if (host.reload) host.reload();
        });
    ui.close();
    ui.row("more-row", panel_wrapping_row());
    if (button(ui, "from-selected", "lev:fromSelected", "editor.level.fromSelected"_k, "editor.level.fromSelectedTip"_k,
               !host.selectedDocument.empty(), "editor.level.noSelected"_k, true))
        later_.push_back([&host, p = host.selectedDocument] {
            if (host.open) host.open(p);
        });
    if (button(ui, "new", "lev:new", "editor.level.new"_k, "editor.level.newTip"_k, host.editable && !u.path.empty(),
               host.editable ? Text("editor.level.typePath"_k) : Text("editor.level.gameRuns"_k)))
        later_.push_back([&host, p = u.path] {
            if (host.create) host.create(p);
        });
    ui.close();
}

// The widget keys of the mode buttons, by LevelToolMode: the same in every language.
constexpr const char* kModeKeys[] = {"Off",    "Select", "Draw box", "Draw polygon", "Face",  "Edge",
                                     "Vertex", "Move",   "Rotate",   "Clip",         "Hollow"};
static_assert(sizeof kModeKeys / sizeof kModeKeys[0] == kLevelToolModeCount);

void LevelPanel::declare_tool(toolui::Ui& ui, const LevelHost& host) {
    LevelUi& u = *host.state;
    mark("lev:tool", ui.child_id("tool"));
    const toolui::SectionResult open = toolui::section_begin(ui, "tool", section("editor.level.viewportTool"_k, true));
    if (open.open) {
        const ModeEntry* modes = mode_entries();
        mark("lev:mode", ui.child_id("mode"));
        ui.row("mode", panel_wrapping_row());
        for (int i = 0; i < kLevelToolModeCount; ++i) {
            const ModeEntry& entry = modes[i];
            toolui::ButtonProps mode;
            mode.name = entry.name;
            mode.style = toolui::ButtonStyle::Toggle;
            mode.on = u.toolMode == entry.mode;
            mode.tooltip = i == 0 ? entry.hint
                                  : Text("editor.level.keyTip"_k,
                                         Json{{"key", i % 10}, {"hint", ui.strings().resolve(entry.hint)}});
            mode.enabled = host.editable;
            mode.reason = "editor.level.gameRuns"_k;
            mode.layout.shrink = 0.0f;
            if (toolui::button(ui, kModeKeys[static_cast<std::size_t>(entry.mode)], mode).clicked) {
                u.toolMode = mode.on ? LevelToolMode::Off : entry.mode;  // a press on the mode in use leaves it
                u.toolStatus = {};
                ui.invalidate();
            }
        }
        ui.close();
        ui.row("snap-row", panel_line());
        mark("lev:snap", ui.child_id("snap"));
        check_box(ui, "snap", "editor.level.snap"_k, "editor.level.snapTip"_k, u.snap);
        ui.close();
        for (int i = 0; i < kLevelToolModeCount; ++i)
            if (modes[i].mode == u.toolMode) panel_note(ui, "hint", modes[i].hint);
        panel_note(ui, "keys", "editor.level.keysHint"_k);
        if (!u.toolStatus.empty()) panel_note(ui, "tool-status", u.toolStatus, false, true, false);
    }
    toolui::section_end(ui, open);
}

void LevelPanel::declare_guides(toolui::Ui& ui, const LevelHost& host, const LevelDoc& doc) {
    LevelUi& u = *host.state;
    mark("lev:guides", ui.child_id("guides"));
    const toolui::SectionResult open = toolui::section_begin(ui, "guides", section("editor.level.guides"_k, false));
    if (open.open) {
        guidesShown_ = true;
        const LevelBody body = host.body ? host.body() : LevelBody{};
        ui.row("grid-row", panel_line());
        panel_label(ui, "editor.level.gridSize"_k, "label", kLabel);
        mark("lev:gridSize", ui.child_id("grid"));
        toolui::NumberFieldProps grid =
            number_props("editor.level.gridSize"_k, doc.gridSize, 0.001, 100.0, host.editable);
        grid.tooltip = "editor.level.gridSizeTip"_k;
        const toolui::NumberFieldResult typed = toolui::number_field(ui, "grid", grid);
        const float size = static_cast<float>(std::clamp(typed.value, 0.001, 100.0));
        if (typed.committed && size != doc.gridSize) {
            run_from(host, [size](const LevelDoc& now) {
                LevelDoc copy = now;
                copy.gridSize = size;
                return copy;
            });
        }
        ui.close();

        const auto row = [&](const char* which, const char* node, const Text& name, const Text& tip, float value,
                             LevelBodySource from, bool optional, const char* unit, double lo, double hi) {
            ui.row(which, panel_wrapping_row());
            panel_label(ui, name, "label", kLabel);
            mark(node, ui.child_id("value"));
            toolui::NumberFieldProps n = number_props(name, value, lo, hi, host.editable);
            n.tooltip = tip;
            n.unit = unit;
            n.limitsTyped = false;  // a number outside is set to the nearest one, and said so
            const toolui::NumberFieldResult r = toolui::number_field(ui, "value", n);
            const float given = static_cast<float>(r.value);
            if (r.committed && given != value) {
                if (!(r.value >= lo && r.value <= hi) && host.warn)
                    host.warn(std::format("{} {:.4g} is outside {:g} to {:g}: it was set to {:g}.", which, given, lo,
                                          hi, std::clamp(r.value, lo, hi)));
                run_from(host, [which, given](const LevelDoc& now) { return level_set_guide(now, which, given); });
            }
            panel_note(ui, "source", literal_text(level_body_source_text(body, from)));
            if (optional && from == LevelBodySource::Document &&
                button(ui, "clear", (std::string("lev:clear-") + which).c_str(), "editor.level.clear"_k,
                       "editor.level.clearTip"_k, host.editable, "editor.level.gameRuns"_k))
                run_from(host, [which](const LevelDoc& now) { return level_set_guide(now, which, std::nullopt); });
            ui.close();
        };
        row("height", "lev:height", "editor.level.height"_k, "editor.level.heightTip"_k, body.height, body.heightFrom,
            true, "m", 0.01, 100.0);
        row("radius", "lev:radius", "editor.level.radius"_k, "editor.level.radiusTip"_k, body.radius, body.radiusFrom,
            true, "m", 0.01, 50.0);
        row("stepHeight", "lev:stepHeight", "editor.level.stepHeight"_k, "editor.level.stepHeightTip"_k,
            body.stepHeight, body.stepHeightFrom, true, "m", 0.01, 50.0);
        row("slopeLimit", "lev:slopeLimit", "editor.level.slopeLimit"_k, "editor.level.slopeLimitTip"_k,
            body.slopeLimit, body.slopeLimitFrom, true, "deg", 0.1, 89.0);
        row("jumpHeight", "lev:jumpHeight", "editor.level.jumpHeight"_k, "editor.level.jumpHeightTip"_k,
            body.jumpHeight, body.jumpHeightFrom, false, "m", 0.0, 20.0);
        row("reach", "lev:reach", "editor.level.reach"_k, "editor.level.reachTip"_k, body.reach, body.reachFrom, false,
            "m", 0.0, 100.0);
        ui.row("clear-row", panel_line());
        if (button(ui, "clear-guides", "lev:clearGuides", "editor.level.clearGuides"_k, "editor.level.clearGuidesTip"_k,
                   host.editable && doc.guides.has_value(),
                   host.editable ? Text("editor.level.noGuides"_k) : Text("editor.level.gameRuns"_k))) {
            run_from(host, [](const LevelDoc& now) {
                LevelDoc copy = now;
                copy.guides.reset();
                return copy;
            });
        }
        ui.close();
        mark("lev:capsule", ui.child_id("capsule"));
        check_box(ui, "capsule", "editor.level.capsule"_k, "editor.level.capsuleTip"_k, u.guideCapsule);
        check_box(ui, "step", "editor.level.stepMark"_k, "editor.level.stepMarkTip"_k, u.guideStep);
        check_box(ui, "jump", "editor.level.jump"_k, "editor.level.jumpTip"_k, u.guideJump);
        check_box(ui, "reach-circle", "editor.level.reachCircle"_k, "editor.level.reachCircleTip"_k, u.guideReach);
        check_box(ui, "slope", "editor.level.slope"_k, "editor.level.slopeTip"_k, u.guideSlope);
        panel_note(ui, "where", host.inScene ? Text("editor.level.pointMouse"_k) : Text("editor.level.noEntity"_k));
    }
    toolui::section_end(ui, open);
}

void LevelPanel::declare_check(toolui::Ui& ui, const LevelHost& host) {
    LevelUi& u = *host.state;
    mark("lev:check-section", ui.child_id("check"));
    const toolui::SectionResult open = toolui::section_begin(ui, "check", section("editor.level.check"_k, true));
    if (open.open) {
        ui.row("check-row", panel_line());
        if (button(ui, "run", "lev:check",
                   host.checkRunning ? Text("editor.level.checking"_k) : Text("editor.level.checkLevel"_k),
                   "editor.level.checkTip"_k, !host.checkRunning, "editor.level.checkRunning"_k))
            later_.push_back([&host] {
                if (host.check) host.check();
            });
        ui.close();
        const LevelCheckJob* job = u.checkJob.get();
        if (host.checkRunning) panel_note(ui, "running", "editor.level.checking"_k);
        if (job && !host.checkRunning && job->done.load(std::memory_order_acquire)) {
            if (!job->ok) {
                panel_note(ui, "failed", Text("editor.level.checkFailed"_k, Json{{"error", job->error}}), true);
            } else {
                const LevelCheckReport& rep = job->report;
                if (host.checkStale) panel_note(ui, "stale", "editor.level.outOfDate"_k, false, true, false);
                panel_note(ui, "counts",
                           Text("editor.level.counts"_k,
                                Json{{"errors", rep.errors}, {"warnings", rep.warnings}, {"notes", rep.infos}}),
                           false, true, false);
                const auto g = [](float v) { return std::format("{:.3g}", v); };
                panel_note(ui, "measured",
                           Text("editor.level.measured"_k, Json{{"height", g(job->body.height)},
                                                                {"radius", g(job->body.radius)},
                                                                {"step", g(job->body.stepHeight)},
                                                                {"slope", g(job->body.slopeLimit)},
                                                                {"jump", g(job->body.jumpHeight)},
                                                                {"reach", g(job->body.reach)}}));
                mark("lev:show", ui.child_id("show"));
                check_box(ui, "show", "editor.level.show"_k, "editor.level.showTip"_k, u.checkShow);
                if (!u.checkNote.empty()) panel_note(ui, "note", literal_text(u.checkNote), false, true, false);
                const std::size_t shown = std::min(rep.findings.size(), kListed);
                if (findingsJob_ != job) {
                    findingsJob_ = job;
                    findings_.items.clear();
                    for (std::size_t i = 0; i < shown; ++i) {
                        const LevelFinding& f = rep.findings[i];
                        findings_.items.push_back({"f" + std::to_string(i),
                                                   f.severity + " " + level_check_kind_name(f.kind) + ": " + f.message,
                                                   std::nullopt});
                    }
                    findings_.changed();
                    findingSelection_.clear();
                    pickedFinding_ = shownFocus_ = -1;
                }
                if (shownFocus_ != u.checkFocus) {
                    shownFocus_ = u.checkFocus;
                    if (u.checkFocus >= 0 && u.checkFocus < static_cast<int>(shown)) {
                        pickedFinding_ = u.checkFocus;
                        const std::string key = "f" + std::to_string(u.checkFocus);
                        findingSelection_.select(key);
                        ui.reveal(ui.child_id("findings"), key);
                    }
                }
                if (rep.findings.empty()) {
                    panel_note(ui, "nothing", "editor.level.nothing"_k);
                } else {
                    mark("lev:findings", ui.child_id("findings"));
                    toolui::ListProps list;
                    list.name = "editor.level.findings"_k;
                    list.model = &findings_;
                    list.selection = &findingSelection_;
                    list.multiple = false;
                    list.typeToFind = false;
                    list.layout.height = kRow * static_cast<float>(std::min<std::size_t>(shown, 6)) + 4.0f;
                    list.layout.shrink = 0.0f;
                    list.content = [&rep](toolui::Ui& row, const toolui::RowInfo& info) {
                        const std::size_t i = info.row;
                        if (i >= rep.findings.size()) return;
                        const LevelFinding& f = rep.findings[i];
                        toolui::NodeDesc word;
                        word.kind = "label";
                        word.role = toolui::Role::Text;
                        word.text = literal_text(f.severity + " " + level_check_kind_name(f.kind));
                        word.decor.ink = f.severity == "error"     ? toolui::ColorRole::Danger
                                         : f.severity == "warning" ? toolui::ColorRole::Text
                                                                   : toolui::ColorRole::TextDim;
                        word.layout.shrink = 0.0f;
                        row.leaf("severity", word);
                        panel_note(row, "message", literal_text(f.message), false, false);
                    };
                    const toolui::ListResult picked = toolui::list(ui, "findings", list);
                    if (picked.clicked || picked.changed) take_keys(ui, ui.child_id("findings"));
                    if (picked.changed && !findingSelection_.cursor.empty())
                        pickedFinding_ = static_cast<int>(findings_.index_of(findingSelection_.cursor).value_or(0));
                    const auto focus = [&](int i) {
                        later_.push_back([&host, i] {
                            if (host.focusFinding) host.focusFinding(i);
                        });
                    };
                    if (picked.activated && !host.checkStale)
                        if (const auto i = findings_.index_of(*picked.activated)) focus(static_cast<int>(*i));
                    if (pickedFinding_ >= 0 && pickedFinding_ < static_cast<int>(shown)) {
                        const LevelFinding& f = rep.findings[static_cast<std::size_t>(pickedFinding_)];
                        panel_note(ui, "message", literal_text(f.message), false, true, false);
                        if (!f.hint.empty()) panel_note(ui, "hint", literal_text(f.hint));
                        ui.row("focus-row", panel_line());
                        if (button(ui, "focus", "lev:focus", "editor.level.focus"_k, "editor.level.focusTip"_k,
                                   !host.checkStale, "editor.level.staleResult"_k))
                            focus(pickedFinding_);
                        ui.close();
                    }
                    if (rep.findings.size() > shown)
                        panel_note(
                            ui, "more",
                            Text("editor.level.more"_k, Json{{"rest", rep.findings.size() - shown}, {"shown", shown}}));
                }
            }
        }
    }
    toolui::section_end(ui, open);
}

void LevelPanel::declare_brushes(toolui::Ui& ui, const LevelHost& host, const LevelDoc& doc) {
    LevelUi& u = *host.state;
    mark("lev:brushes-section", ui.child_id("brushes"));
    const toolui::SectionResult open = toolui::section_begin(ui, "brushes", section("editor.level.brushes"_k, true));
    if (open.open) {
        static const std::vector<std::string> kKinds = level_kind_names(), kModes = level_mode_names();
        static const auto options = [](const std::vector<std::string>& names) {
            std::vector<toolui::DropOption> out;
            for (const std::string& n : names) out.push_back({n, literal_text(n)});
            return out;
        };
        static const std::vector<toolui::DropOption> kKindOptions = options(kKinds), kModeOptions = options(kModes);
        ui.row("add-row", panel_wrapping_row());
        const auto drop = [&](const char* key, const char* node, const Text& name,
                              const std::vector<toolui::DropOption>& all, const std::vector<std::string>& names,
                              int& value) {
            mark(node, ui.child_id(key));
            toolui::DropDownProps d;
            d.name = name;
            d.options = all;
            d.revision = 1;
            d.value = names[static_cast<std::size_t>(std::clamp(value, 0, static_cast<int>(names.size()) - 1))];
            d.layout.width = 108.0f;
            d.layout.shrink = 0.0f;
            const toolui::DropDownResult r = toolui::drop_down(ui, key, d);
            if (r.changed) {
                const auto at = std::find(names.begin(), names.end(), r.value);
                if (at != names.end()) value = static_cast<int>(at - names.begin());
            }
        };
        drop("kind", "lev:kind", "editor.level.kind"_k, kKindOptions, kKinds, u.addKind);
        drop("op", "lev:operation", "editor.level.operation"_k, kModeOptions, kModes, u.addMode);
        if (button(ui, "add", "lev:addBrush", "editor.level.addBrush"_k, "editor.level.addBrushTip"_k, host.editable,
                   "editor.level.gameRuns"_k)) {
            LevelBrush b = level_default_brush(LevelBrushKind(u.addKind), LevelBrushMode(u.addMode), doc.gridSize);
            b.id = unique_id(doc, level_kind_name(b.kind));
            run(host, "level.add_brush", level_brush_args(u.openPath, b), [&u, id = b.id] { u.selected = {id}; });
        }
        const auto remove = [&](std::vector<std::string> ids) {
            run(host, "level.remove_brush", Json::object({{"path", u.openPath}, {"ids", strings_json(ids)}}),
                [&u] { u.selected.clear(); });
        };
        if (button(ui, "delete", "lev:delete", "editor.level.delete"_k, "editor.level.deleteTip"_k,
                   host.editable && !u.selected.empty(),
                   host.editable ? Text("editor.level.nothingSelected"_k) : Text("editor.level.gameRuns"_k)))
            remove(u.selected);
        ui.close();

        if (brushes_.doc != u.doc || brushes_.version != u.docVersion) {
            brushes_.doc = u.doc;
            brushes_.version = u.docVersion;
            brushes_.indexed = false;
        }
        const std::string tableId = ui.child_id("table");
        mark("lev:brushes", tableId);
        if (shownSelected_ != u.selected) {  // picked in the viewport, by a command or by Focus: show it
            shownSelected_ = u.selected;
            brushSelection_.clear();
            for (const std::string& id : u.selected) brushSelection_.keys.insert(id);
            if (!u.selected.empty()) {
                brushSelection_.cursor = brushSelection_.anchor = u.selected.back();
                ui.reveal(tableId, u.selected.back());
            }
        }
        toolui::TableProps table;
        table.name = "editor.level.brushes"_k;
        table.model = &brushes_;
        table.selection = &brushSelection_;
        table.state = &brushState_;
        table.columns = {{"name", "editor.level.columnName"_k, 108.0f, 60.0f, false},
                         {"lock", "editor.level.columnLock"_k, 52.0f, 40.0f, false},
                         {"kind", "editor.level.columnKind"_k, 64.0f, 40.0f, false},
                         {"op", "editor.level.columnOp"_k, 60.0f, 40.0f, false},
                         {"group", "editor.level.columnGroup"_k, 72.0f, 40.0f, false},
                         {"hidden", "editor.level.columnHidden"_k, 68.0f, 40.0f, false}};
        table.placeholder = "editor.level.noBrushes"_k;
        table.tooltip = "editor.level.selectHint"_k;
        table.layout.height =
            std::min(kBrushTable, kRow * static_cast<float>(std::max<std::size_t>(doc.brushes.size(), 2) + 2));
        table.layout.shrink = 0.0f;
        table.cell = [this, &host, &doc](toolui::Ui& cell, const toolui::CellInfo& info) {
            const auto row = brushes_.index_of(info.key);
            if (!row || *row >= doc.brushes.size()) return;
            const LevelBrush& b = doc.brushes[*row];
            if (info.column == "lock") {
                toolui::CheckboxProps lock;
                lock.name = "editor.level.lock"_k;
                lock.tooltip = "editor.level.lockTip"_k;
                lock.hideName = true;
                lock.value = b.locked ? toolui::CheckState::On : toolui::CheckState::Off;
                lock.enabled = host.editable;
                lock.reason = "editor.level.gameRuns"_k;
                const toolui::CheckResult r = toolui::checkbox(cell, "lock", lock);
                if (r.changed)
                    run(host, "level.set_brush",
                        Json::object({{"path", host.state->openPath}, {"id", b.id}, {"locked", r.checked}}));
            } else if (info.column == "hidden") {
                if (!b.group.empty() && group_hidden(doc, b.group))
                    panel_note(cell, "text", "editor.level.yes"_k, false, false);
            } else {
                panel_note(cell, "text", literal_text(info.text), false, false, false);
            }
        };
        const toolui::TableResult picked = toolui::table(ui, "table", table);
        if (picked.clicked || picked.changed) take_keys(ui, tableId);
        if (picked.changed) {
            const std::string cursor = brushSelection_.cursor;
            const std::uint8_t held =
                cursor.empty() ? std::uint8_t{0} : ui.response(toolui::view_row_id(tableId, cursor)).modifiers;
            std::vector<std::string> now(brushSelection_.keys.begin(), brushSelection_.keys.end());
            // A plain click (or a move with the arrows) picks the brush and its group; Alt only the brush.
            const std::uint8_t others = toolui::mods::kShift | toolui::mods::kCtrl | toolui::mods::kSuper;
            if (now.size() == 1 && (held & others) == 0) {
                if (const auto row = brushes_.index_of(now.front())) {
                    now.clear();
                    for (const std::size_t k : level_select_for_click(doc, *row, (held & toolui::mods::kAlt) != 0))
                        now.push_back(doc.brushes[k].id);
                    brushSelection_.keys.clear();
                    for (const std::string& id : now) brushSelection_.keys.insert(id);
                }
            }
            u.selected = now;
            shownSelected_ = std::move(now);
            ui.invalidate();
        }
        if (!picked.remove.empty() && host.editable) remove(picked.remove);
        panel_note(ui, "selected", Text("editor.level.selected"_k, Json{{"n", u.selected.size()}}));
    }
    toolui::section_end(ui, open);
}

void LevelPanel::declare_groups(toolui::Ui& ui, const LevelHost& host, const LevelDoc& doc) {
    LevelUi& u = *host.state;
    mark("lev:groups-section", ui.child_id("groups"));
    const toolui::SectionResult open = toolui::section_begin(ui, "groups", section("editor.level.groups"_k, false));
    if (open.open) {
        if (doc.groups.empty()) {
            panel_note(ui, "none", "editor.level.noGroups"_k);
        } else {
            const std::string listId = ui.child_id("list");
            mark("lev:groups", listId);
            if (u.selectedGroup.empty())
                groupSelection_.clear();
            else
                groupSelection_.select(u.selectedGroup);
            toolui::ListProps list;
            list.name = "editor.level.groups"_k;
            list.model = &groups_;
            list.selection = &groupSelection_;
            list.multiple = false;
            list.typeToFind = false;
            list.renamable = host.editable;
            list.layout.height = kRow * static_cast<float>(std::min<std::size_t>(doc.groups.size(), 6)) + 4.0f;
            list.layout.shrink = 0.0f;
            list.content = [this, &host, &doc](toolui::Ui& row, const toolui::RowInfo& info) {
                const int at = level_group_index(doc, info.key);
                if (at < 0) return;
                const LevelGroup& g = doc.groups[static_cast<std::size_t>(at)];
                toolui::NodeDesc name;
                name.kind = "label";
                name.role = toolui::Role::Text;
                name.text = literal_text(info.text);
                name.layout.grow = 1.0f;
                name.layout.minWidth = 0.0f;
                row.leaf("name", name);
                const auto toggle = [&](const char* key, const Text& label, const Text& tip, const char* field,
                                        bool value) {
                    bool v = value;
                    if (check_box(row, key, label, tip, v, host.editable))
                        run(host, "level.group",
                            Json::object({{"path", host.state->openPath}, {"group", g.id}, {field, v}}));
                };
                toggle("visible", "editor.level.visible"_k, "editor.level.visibleTip"_k, "visible", g.visible);
                toggle("locked", "editor.level.groupLocked"_k, "editor.level.groupLockedTip"_k, "locked", g.locked);
            };
            const toolui::ListResult picked = toolui::list(ui, "list", list);
            if (picked.clicked || picked.changed) take_keys(ui, listId);
            if (picked.changed) u.selectedGroup = groupSelection_.cursor;
            if (picked.renamed && !picked.renamed->value.empty())
                run(host, "level.group",
                    Json::object(
                        {{"path", u.openPath}, {"group", picked.renamed->key}, {"name", picked.renamed->value}}));
        }
        if (const int at = level_group_index(doc, nameGroup_.empty() ? u.selectedGroup : nameGroup_); at >= 0) {
            const LevelGroup& g = doc.groups[static_cast<std::size_t>(at)];
            const std::string fieldId = ui.child_id("name-row") + "/name";
            ui.row("name-row", panel_line());
            panel_label(ui, "editor.level.groupName"_k);
            mark("lev:groupName", ui.child_id("name"));
            toolui::TextFieldProps name;
            name.name = "editor.level.groupName"_k;
            name.value = g.name.empty() ? g.id : g.name;
            name.enabled = host.editable;
            name.reason = "editor.level.gameRuns"_k;
            name.layout.grow = 1.0f;
            name.layout.minWidth = 0.0f;
            const toolui::TextFieldResult typed = toolui::text_field(ui, "name", name);
            ui.close();
            if (typed.committed && !typed.value.empty() && typed.value != name.value)
                run(host, "level.group", Json::object({{"path", u.openPath}, {"group", g.id}, {"name", typed.value}}));
            // The field keeps the group it showed while it is typed in: a press on another one takes the keyboard from
            // it, and what was typed is about the first.
            const std::string next = ui.focus() == fieldId ? g.id : std::string();
            if (next != nameGroup_) {
                nameGroup_ = next;
                ui.invalidate();
            }
        } else {
            nameGroup_.clear();
        }
        ui.row("new-row", panel_line());
        panel_label(ui, "editor.level.newGroup"_k);
        mark("lev:newGroup", ui.child_id("new-name"));
        toolui::TextFieldProps fresh;
        fresh.name = "editor.level.newGroup"_k;
        fresh.value = u.newGroupName;
        fresh.placeholder = "editor.level.newGroupHint"_k;
        fresh.reportsEdits = false;
        fresh.layout.grow = 1.0f;
        fresh.layout.minWidth = 0.0f;
        const toolui::TextFieldResult typed = toolui::text_field(ui, "new-name", fresh);
        if (typed.changed || typed.committed) u.newGroupName = typed.value;
        ui.close();
        ui.row("group-buttons", panel_wrapping_row());
        const bool canGroup = host.editable && !u.selected.empty();
        const bool group =
            button(ui, "group", "lev:group", "editor.level.group"_k, "editor.level.groupTip"_k, canGroup,
                   host.editable ? Text("editor.level.nothingSelected"_k) : Text("editor.level.gameRuns"_k));
        if ((group || typed.submitted) && canGroup) {
            std::string id = id_from_text(u.newGroupName);
            if (id.empty()) id = "group";
            id = unique_id(doc, id);
            Json args = Json::object({{"path", u.openPath}, {"group", id}, {"ids", strings_json(u.selected)}});
            if (!u.newGroupName.empty()) args["name"] = u.newGroupName;
            run(host, "level.group", std::move(args), [&u, id] {
                u.selectedGroup = id;
                u.newGroupName.clear();
            });
        }
        if (button(ui, "ungroup", "lev:ungroup", "editor.level.ungroup"_k, "editor.level.ungroupTip"_k,
                   host.editable && !u.selectedGroup.empty(),
                   host.editable ? Text("editor.level.noGroupPicked"_k) : Text("editor.level.gameRuns"_k)))
            run(host, "level.group",
                Json::object({{"path", u.openPath}, {"group", u.selectedGroup}, {"ungroup", true}}),
                [&u] { u.selectedGroup.clear(); });
        ui.close();
    }
    toolui::section_end(ui, open);
}

void LevelPanel::declare_materials(toolui::Ui& ui, const LevelHost& host, const LevelDoc& doc) {
    LevelUi& u = *host.state;
    mark("lev:materials", ui.child_id("materials"));
    const toolui::SectionResult open =
        toolui::section_begin(ui, "materials", section("editor.level.materials"_k, false));
    if (open.open) {
        mark("lev:slots", ui.child_id("list"));
        slotSelection_.select(u.selectedSlot);
        toolui::ListProps list;
        list.name = "editor.level.slot"_k;
        list.model = &slots_;
        list.selection = &slotSelection_;
        list.multiple = false;
        list.typeToFind = false;
        list.layout.height = kRow * static_cast<float>(std::min<std::size_t>(doc.materials.size(), 5)) + 4.0f;
        list.layout.shrink = 0.0f;
        const toolui::ListResult picked = toolui::list(ui, "list", list);
        if (picked.clicked || picked.changed) take_keys(ui, ui.child_id("list"));
        if (picked.changed && !slotSelection_.cursor.empty()) u.selectedSlot = slotSelection_.cursor;

        const std::string formId = ui.child_id("form");
        const bool typing = ui.focus().starts_with(formId + "/");
        if (!typing) formSlot_ = u.selectedSlot;
        const LevelMaterial* slot = nullptr;
        for (const LevelMaterial& m : doc.materials)
            if (m.name == formSlot_) slot = &m;
        toolui::Layout form;
        form.direction = toolui::Direction::Column;
        form.gap = toolui::Space::X4;
        form.shrink = 0.0f;
        ui.open("form", toolui::NodeDesc{.layout = form});
        if (slot) {
            ui.edit_target(u.openPath + "#" + slot->name);
            ui.row("colour-row", panel_line());
            panel_label(ui, "editor.level.colour"_k);
            mark("lev:colour", ui.child_id("colour"));
            toolui::ColorFieldProps colour;
            colour.name = "editor.level.colour"_k;
            colour.value = to_color(slot->color);
            colour.enabled = host.editable;
            colour.reason = "editor.level.gameRuns"_k;
            colour.layout.grow = 1.0f;
            const toolui::ColorFieldResult picker = toolui::color_field(ui, "colour", colour);
            if (picker.committed && !(to_level(picker.value) == slot->color))
                set_slot(host, slot->name, "color", colour_hex(to_level(picker.value)));
            ui.close();
            const auto path = [&](const char* key, const char* node, const Text& name, const Text& tip,
                                  const std::string& value, const char* field) {
                ui.row(key, panel_line());
                panel_label(ui, name);
                mark(node, ui.child_id("value"));
                toolui::TextFieldProps text;
                text.name = name;
                text.value = value;
                text.enabled = host.editable;
                text.reason = "editor.level.gameRuns"_k;
                text.layout.grow = 1.0f;
                text.layout.minWidth = 0.0f;
                const toolui::TextFieldResult typed = toolui::text_field(ui, "value", text);
                if (typed.committed && typed.value != value)
                    set_slot(host, slot->name, field, typed.value.empty() ? Json(nullptr) : Json(typed.value));
                ui.close();
                panel_note(ui, std::string(key) + "-tip", tip);
            };
            path("texture", "lev:texture", "editor.level.texture"_k, "editor.level.textureTip"_k, slot->texture,
                 "texture");
            path("material", "lev:material", "editor.level.material"_k, "editor.level.materialTip"_k, slot->material,
                 "material");
            ui.row("metres-row", panel_line());
            panel_label(ui, "editor.level.metres"_k);
            mark("lev:metres", ui.child_id("metres"));
            toolui::NumberFieldProps metres =
                number_props("editor.level.metres"_k, slot->metresPerTile, 0.01, 1000.0, host.editable);
            metres.tooltip = "editor.level.metresTip"_k;
            const toolui::NumberFieldResult r = toolui::number_field(ui, "metres", metres);
            const float tile = static_cast<float>(std::clamp(r.value, 0.01, 1000.0));
            if (r.committed && tile != slot->metresPerTile)
                set_slot(host, slot->name, "metresPerTile", Json(static_cast<double>(tile)));
            ui.close();
            ui.edit_target(u.openPath);
        }
        ui.close();
        ui.row("assign-row", panel_line());
        if (button(ui, "assign", "lev:assign", "editor.level.assign"_k, "editor.level.assignTip"_k,
                   host.editable && !u.selected.empty(),
                   host.editable ? Text("editor.level.nothingSelected"_k) : Text("editor.level.gameRuns"_k)))
            run(host, "level.set_material",
                Json::object({{"path", u.openPath}, {"ids", strings_json(u.selected)}, {"slot", u.selectedSlot}}));
        if (button(ui, "remove-slot", "lev:removeSlot", "editor.level.removeSlot"_k, "editor.level.removeSlotTip"_k,
                   host.editable && u.selectedSlot != "default",
                   host.editable ? Text("editor.level.defaultSlot"_k) : Text("editor.level.gameRuns"_k)))
            run(host, "level.set_materials",
                Json::object({{"path", u.openPath},
                              {"materials", Json::object({{u.selectedSlot, Json(nullptr)}})},
                              {"replaceWith", "default"}}));
        ui.close();
        ui.row("new-slot-row", panel_line());
        panel_label(ui, "editor.level.newSlot"_k);
        mark("lev:newSlot", ui.child_id("new-name"));
        toolui::TextFieldProps fresh;
        fresh.name = "editor.level.newSlot"_k;
        fresh.value = u.newSlotName;
        fresh.placeholder = "editor.level.newSlotHint"_k;
        fresh.reportsEdits = false;
        fresh.layout.grow = 1.0f;
        fresh.layout.minWidth = 0.0f;
        const toolui::TextFieldResult typed = toolui::text_field(ui, "new-name", fresh);
        if (typed.changed || typed.committed) u.newSlotName = typed.value;
        const std::string name = id_from_text(u.newSlotName);
        const bool add = button(ui, "add-slot", "lev:addSlot", "editor.level.addSlot"_k, "editor.level.addSlotTip"_k,
                                host.editable && !name.empty(),
                                host.editable ? Text("editor.level.typeSlot"_k) : Text("editor.level.gameRuns"_k));
        if ((add || typed.submitted) && host.editable && !name.empty())
            run(host, "level.set_materials",
                Json::object({{"path", u.openPath}, {"materials", Json::object({{name, Json::object()}})}}),
                [&u, name] {
                    u.selectedSlot = name;
                    u.newSlotName.clear();
                });
        ui.close();
    }
    toolui::section_end(ui, open);
}

void LevelPanel::declare_edits(toolui::Ui& ui, const LevelHost& host) {
    LevelUi& u = *host.state;
    mark("lev:edits", ui.child_id("edits"));
    const toolui::SectionResult open = toolui::section_begin(ui, "edits", section("editor.level.edits"_k, true));
    if (open.open) {
        const bool one = u.selected.size() == 1, any = !u.selected.empty();
        const std::string first = any ? u.selected.front() : std::string();
        const bool editable = host.editable;
        const Text gameRuns = "editor.level.gameRuns"_k;
        const Text needOne = editable ? Text("editor.level.oneBrush"_k) : gameRuns;
        const Text needAny = editable ? Text("editor.level.nothingSelected"_k) : gameRuns;
        const auto number = [&](const char* key, const char* node, const Text& name, float& value, double min,
                                double max) {
            ui.row(std::string(key) + "-pair", panel_line());  // the name wraps with its field
            panel_label(ui, name, "label", 56.0f);
            mark(node, ui.child_id(key));
            const toolui::NumberFieldResult r =
                toolui::number_field(ui, key, number_props(name, value, min, max, editable, 64.0f));
            if (r.changed || r.committed) value = static_cast<float>(std::clamp(r.value, min, max));
            ui.close();
        };
        const auto vector = [&](const char* key, const char* node, const Text& name, float (&value)[3]) {
            ui.row(std::string(key) + "-row", panel_wrapping_row());
            panel_label(ui, name, "label", kLabel);
            mark(node, ui.child_id(key));
            toolui::VectorFieldProps v;
            v.name = name;
            v.count = 3;
            v.values = {value[0], value[1], value[2], 0.0};
            v.enabled = editable;
            v.reason = gameRuns;
            v.layout.grow = 1.0f;
            v.layout.minWidth = 180.0f;  // under its name when the three boxes would not fit beside it
            const toolui::VectorFieldResult r = toolui::vector_field(ui, key, v);
            if (r.changed || r.committed)
                for (std::size_t i = 0; i < 3; ++i) value[i] = static_cast<float>(r.values[i]);
            ui.close();
        };

        ui.row("hollow-row", panel_wrapping_row());
        number("thickness", "lev:thickness", "editor.level.thickness"_k, u.hollowThickness, 0.001, 1000.0);
        mark("lev:openTop", ui.child_id("open-top"));
        check_box(ui, "open-top", "editor.level.openTop"_k, {}, u.hollowOpenTop, editable);
        if (button(ui, "hollow", "lev:hollow", "editor.level.hollow"_k, "editor.level.hollowTip"_k, editable && one,
                   needOne)) {
            Json args = Json::object(
                {{"path", u.openPath}, {"id", first}, {"thickness", static_cast<double>(u.hollowThickness)}});
            if (u.hollowOpenTop) args["open"] = Json::array({"+y"});
            run(host, "level.hollow", std::move(args));
        }
        ui.close();

        static const char* kAxes[] = {"x", "y", "z"};
        ui.row("mirror-row", panel_wrapping_row());
        mark("lev:axis", ui.child_id("axis"));
        toolui::ChoiceProps axis;
        axis.name = "editor.level.axis"_k;
        axis.reportsEdits = false;
        axis.enabled = editable;
        axis.reason = gameRuns;
        axis.layout.direction = toolui::Direction::Row;
        axis.layout.gap = toolui::Space::X6;
        for (const char* a : kAxes) axis.choices.push_back({a, literal_text(a), std::nullopt, true, Text{}, Text{}});
        axis.value = kAxes[std::clamp(u.mirrorAxis, 0, 2)];
        const toolui::ChoiceResult chosen = toolui::segmented(ui, "axis", axis);
        if (chosen.changed)
            for (int i = 0; i < 3; ++i)
                if (chosen.value == kAxes[i]) u.mirrorAxis = i;
        number("at", "lev:at", "editor.level.at"_k, u.mirrorAt, -1.0e6, 1.0e6);
        check_box(ui, "keep-original", "editor.level.keepOriginal"_k, {}, u.mirrorKeep, editable);
        if (button(ui, "mirror", "lev:mirror", "editor.level.mirror"_k, "editor.level.mirrorTip"_k, editable && any,
                   needAny))
            run(host, "level.mirror",
                Json::object({{"path", u.openPath},
                              {"ids", strings_json(u.selected)},
                              {"axis", kAxes[std::clamp(u.mirrorAxis, 0, 2)]},
                              {"at", static_cast<double>(u.mirrorAt)},
                              {"keepOriginal", u.mirrorKeep}}));
        ui.close();

        ui.row("array-row", panel_wrapping_row());
        panel_label(ui, "editor.level.count"_k, "count-label", 56.0f);
        mark("lev:count", ui.child_id("count"));
        toolui::NumberFieldProps count = number_props("editor.level.count"_k, u.arrayCount, 1.0,
                                                      static_cast<double>(kLevelMaxArrayCount), editable, 64.0f);
        count.decimals = 0;
        count.step = 1.0;
        const toolui::NumberFieldResult n = toolui::number_field(ui, "count", count);
        if (n.changed || n.committed)
            u.arrayCount = static_cast<int>(std::clamp(n.value, 1.0, static_cast<double>(kLevelMaxArrayCount)));
        ui.close();
        vector("step", "lev:step", "editor.level.step"_k, u.arrayStep);
        ui.row("array-button-row", panel_line());
        if (button(ui, "array", "lev:array", "editor.level.array"_k, "editor.level.arrayTip"_k, editable && any,
                   needAny))
            run(host, "level.array",
                Json::object({{"path", u.openPath},
                              {"ids", strings_json(u.selected)},
                              {"count", u.arrayCount},
                              {"translate",
                               Json::array({static_cast<double>(u.arrayStep[0]), static_cast<double>(u.arrayStep[1]),
                                            static_cast<double>(u.arrayStep[2])})}}));
        ui.close();

        vector("normal", "lev:normal", "editor.level.normal"_k, u.clipNormal);
        static const char* kKeeps[] = {"below", "above", "both"};
        ui.row("clip-row", panel_wrapping_row());
        number("offset", "lev:offset", "editor.level.offset"_k, u.clipOffset, -1.0e6, 1.0e6);
        mark("lev:keep", ui.child_id("keep"));
        toolui::ChoiceProps keep;
        keep.name = "editor.level.keep"_k;
        keep.reportsEdits = false;
        keep.enabled = editable;
        keep.reason = gameRuns;
        keep.layout.direction = toolui::Direction::Row;
        keep.layout.gap = toolui::Space::X6;
        const Text kKeepNames[] = {"editor.level.below"_k, "editor.level.above"_k, "editor.level.both"_k};
        for (int i = 0; i < 3; ++i)
            keep.choices.push_back({kKeeps[i], kKeepNames[i], std::nullopt, true, Text{}, Text{}});
        keep.value = kKeeps[std::clamp(u.clipKeep, 0, 2)];
        const toolui::ChoiceResult kept = toolui::segmented(ui, "keep", keep);
        if (kept.changed)
            for (int i = 0; i < 3; ++i)
                if (kept.value == kKeeps[i]) u.clipKeep = i;
        if (button(ui, "clip", "lev:clip", "editor.level.clip"_k, "editor.level.clipTip"_k, editable && one, needOne)) {
            const float len = std::sqrt(u.clipNormal[0] * u.clipNormal[0] + u.clipNormal[1] * u.clipNormal[1] +
                                        u.clipNormal[2] * u.clipNormal[2]);
            if (len < 1.0e-4f) {
                if (host.warn)
                    host.warn("level.clip: the normal is zero. Give the direction the plane faces, e.g. 0 1 0.");
            } else {
                run(host, "level.clip",
                    Json::object({{"path", u.openPath},
                                  {"id", first},
                                  {"normal", Json::array({static_cast<double>(u.clipNormal[0] / len),
                                                          static_cast<double>(u.clipNormal[1] / len),
                                                          static_cast<double>(u.clipNormal[2] / len)})},
                                  {"offset", static_cast<double>(u.clipOffset)},
                                  {"keep", kKeeps[std::clamp(u.clipKeep, 0, 2)]}}));
            }
        }
        ui.close();
        if (!any) panel_note(ui, "select", "editor.level.selectToEdit"_k);
    }
    toolui::section_end(ui, open);
}

}  // namespace fa::editor
