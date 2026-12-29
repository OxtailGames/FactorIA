// The frame of the Model panel: its toolbar, "New tree", the tree of operations with what is under it, and what runs
// once a frame. The picture is modeler_panel_view.cpp, the parameters and knobs modeler_panel_side.cpp, the brush, the
// outline and the two comparisons modeler_panel_more.cpp.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <functional>

#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "modeler_panel.h"
#include "modeler_panel_parts.h"
#include "modeler_panel_ui.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::Ui;
using toolui::operator""_k;
using model_ui::bar;
using model_ui::button_of;
using model_ui::column;
using model_ui::line;
using model_ui::note;
using model_ui::toned;
using model_ui::wide;

namespace {

constexpr float kNarrow = 640.0f;  // logical: below it the side column takes the tree's place when asked for

std::string node_label(const ModelerRow& r) {
    std::string s = r.op;
    if (!r.id.empty()) s += "  " + r.id;
    return s;
}

// The operations the Add button offers: the ones that need a query are not here.
bool offered(const std::string& op, const std::string& kind) {
    if (kind != "primitive" && kind != "modifier" && kind != "group") return false;
    return !(kind == "modifier" &&
             (op == "extrude_faces" || op == "inset_faces" || op == "loop_cut" || op == "bevel_edges" ||
              op == "delete_faces" || op == "assign_faces" || op == "hair_cards"));
}

void mix(std::uint64_t& h, std::uint64_t v) { h = (h ^ v) * 1099511628211ULL; }
void mix(std::uint64_t& h, const std::string& s) { mix(h, std::hash<std::string>()(s)); }
void mix_real(std::uint64_t& h, double v) { mix(h, std::hash<double>()(v)); }

}  // namespace

struct ModelPanel::Tree final : toolui::TreeModel {
    std::vector<ModelerRow> rows;
    std::map<std::string, std::size_t, std::less<>> byPointer;
    std::map<std::string, std::vector<std::size_t>, std::less<>> under;  // "": the top level
    std::vector<std::size_t> parentOf;                                   // the row, or rows.size() at the top
    std::string path;
    std::uint64_t docRevision = 0, made = 0;

    void read(const ModelerModel& m) {
        if (made && path == m.path() && docRevision == m.doc_revision()) return;
        path = m.path();
        docRevision = m.doc_revision();
        ++made;
        rows = m.rows();
        byPointer.clear();
        under.clear();
        parentOf.assign(rows.size(), rows.size());
        std::vector<std::size_t> open;  // the chain of the row's ancestors
        for (std::size_t i = 0; i < rows.size(); ++i) {
            const std::size_t depth = std::min<std::size_t>(static_cast<std::size_t>(rows[i].depth), open.size());
            open.resize(depth);
            if (!open.empty()) parentOf[i] = open.back();
            under[open.empty() ? std::string() : rows[open.back()].pointer].push_back(i);
            byPointer[rows[i].pointer] = i;
            open.push_back(i);
        }
    }
    const ModelerRow* row(std::string_view key) const {
        const auto it = byPointer.find(key);
        return it == byPointer.end() ? nullptr : &rows[it->second];
    }
    std::size_t child_count(std::string_view key) const override {
        const auto it = under.find(key);
        return it == under.end() ? 0 : it->second.size();
    }
    std::string child(std::string_view key, std::size_t i) const override {
        const auto it = under.find(key);
        return it == under.end() || i >= it->second.size() ? std::string() : rows[it->second[i]].pointer;
    }
    std::optional<std::string> parent(std::string_view key) const override {
        const auto it = byPointer.find(key);
        if (it == byPointer.end()) return std::nullopt;
        const std::size_t p = parentOf[it->second];
        return p < rows.size() ? rows[p].pointer : std::string();
    }
    std::string text(std::string_view key) const override {
        const ModelerRow* r = row(key);
        return r ? node_label(*r) : std::string();
    }
    std::string tip(std::string_view key) const override {
        const ModelerRow* r = row(key);
        if (!r) return {};
        std::string s = r->pointer;
        if (!r->part.empty()) s += "\npart: " + r->part;
        s += "\n" + r->kind;
        if (r->container) s += ", " + std::to_string(r->childCount) + " children";
        return s;
    }
    std::uint64_t revision() const override { return made; }
};

void ModelPanel::Shown::drop() {
    if (texture) store->destroy(texture);
    texture = 0;
    width = height = 0;
}

bool ModelPanel::Shown::show(const Image& image) {
    if (image.width <= 0 || image.height <= 0) return false;
    if (image.width != width || image.height != height) {
        drop();
        texture = store->make(image.width, image.height);
        if (!texture) return false;
        width = image.width;
        height = image.height;
    }
    store->update(texture, 0, 0, width, height, image.rgba.data(), width * 4);
    return true;
}

ModelPanel::ModelPanel(ModelerUi& state, PictureStore& pictures, bool threaded)
    : u_(state), store_(pictures), picture_(threaded), panes_{ModelPictureMaker(threaded), ModelPictureMaker(threaded)},
      shown_(pictures), paneShown_{Shown(pictures), Shown(pictures)}, diff_(pictures), tree_(std::make_unique<Tree>()),
      parts_(std::make_unique<Parts>()) {}

ModelPanel::~ModelPanel() = default;

std::string ModelPanel::node(const std::string& name) const {
    for (const auto& [n, id] : nodes_)
        if (n == name) return id;
    return {};
}

bool ModelPanel::focused(const Ui& ui) const { return !root_.empty() && ui.focus().starts_with(root_); }

bool ModelPanel::drawing() const { return picture_.busy() || panes_[0].busy() || panes_[1].busy(); }

void ModelPanel::set_threaded(bool on) {
    picture_.set_threaded(on);
    panes_[0].set_threaded(on);
    panes_[1].set_threaded(on);
}

bool ModelPanel::can_edit(const ModelPanelHost& host) const {
    return host.editing() && !host.baking() && !(u_.paint && u_.paint->writing());
}

void ModelPanel::document_changed(const ModelPanelHost& host) {
    ++serial_;
    liveField_.clear();
    liveKnob_.clear();
    u_.bindKey.clear();
    if (host.model && host.model->has_live()) host.model->clear_live();
}

void ModelPanel::open_pair(const ModelPanelHost& host, const std::string& before, const std::string& after) {
    u_.pickBefore = before;
    u_.pickAfter = after;
    for (int i = 0; i < 2; ++i) {
        panes_[i].clear();
        paneShown_[i].drop();
        u_.paneRect[i] = Rect{};
    }
    u_.showPair = true;
    host.pair().open(before, after);
}

// -------------------------------------------------------------------------------------------------------------- frame --

void ModelPanel::refresh_options(const ModelFileLists& files) {
    if (files.revision != filesRevision_) {
        filesRevision_ = files.revision;
        const auto options = [](const std::vector<std::string>& paths) {
            std::vector<toolui::DropOption> out;
            out.reserve(paths.size());
            for (const std::string& rel : paths) {
                toolui::DropOption o;
                o.key = rel;
                o.name = literal_text(rel);
                out.push_back(std::move(o));
            }
            return out;
        };
        documentOptions_ = options(files.documents);
        pictureOptions_ = options(files.pictures);
        modelOptions_ = options(files.models);
    }
}

void ModelPanel::declare(Ui& ui, const ModelPanelHost& host) {
    nodes_.clear();
    if (!host.model) return;
    ModelerModel& m = *host.model;
    scale_ = std::max(ui.scale(), 0.01f);
    if (m.path() != shownPath_) {  // another document: nothing of the last one stays in sight
        shownPath_ = m.path();
        ++serial_;
        picture_.clear();
        shown_.drop();
        u_.hasPicture = false;
        u_.viewRect = Rect{};
        liveField_.clear();
        liveKnob_.clear();
        u_.bindKey.clear();
        atlases_ = {};
        atlas_.reset();
        atlasRevision_ = ~std::uint64_t{0};
    }

    toolui::NodeDesc root;
    root.role = toolui::Role::Group;
    root.name = "editor.model.panel"_k;
    root.layout.grow = 1.0f;
    root.layout.minHeight = 0.0f;
    root.layout.minWidth = 0.0f;
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;
    root_ = ui.child_id("model");
    const float width = ui.last_rect(root_).w / scale_;
    narrow_ = width > 0.0f && width < kNarrow;
    // the two columns beside the view follow the panel's width, between a readable size and a wide one
    treeWidth_ = width > 0.0f ? std::round(std::clamp(width * 0.24f, 180.0f, 260.0f)) : 260.0f;
    sideWidth_ = width > 0.0f ? std::round(std::clamp(width * (narrow_ ? 0.5f : 0.32f), 240.0f, 320.0f)) : 320.0f;
    ui.open("model", root);
    ui.edit_target(m.path() + "#" + std::to_string(serial_));
    refresh_options(host.files());
    toolbar(ui, host);
    tree_bar(ui, host);

    const bool usable = m.is_open() && m.valid();
    if (!m.is_open() && !u_.showPair) {
        ui.column("empty", column(toolui::kAuto));
        note(ui, "what", "editor.model.empty"_k);
        note(ui, "make", "editor.model.empty_make"_k);
        if (!u_.openError.empty()) toned(ui, "error", literal_text(u_.openError), toolui::ColorRole::Danger);
        ui.close();
    } else if (m.is_open() && !m.valid() && !u_.showPair) {
        ui.column("invalid", column(toolui::kAuto));
        toned(ui, "what", "editor.model.invalid"_k, toolui::ColorRole::Danger);
        note(ui, "error", literal_text(m.error()));
        note(ui, "fix", "editor.model.invalid_fix"_k);
        ui.close();
    }
    if (usable && !host.editing()) {
        ui.row("running", bar());
        toned(ui, "warning", "editor.model.running"_k, toolui::ColorRole::Danger);
        ui.close();
    }
    if (usable && !u_.selected.empty() && !m.node(u_.selected)) u_.selected.clear();
    if (usable) outline_sync(m);

    liveSeen_ = false;
    toolui::Layout body;
    body.direction = toolui::Direction::Row;
    body.grow = 1.0f;
    body.minHeight = 0.0f;
    body.align = toolui::Align::Stretch;
    ui.row("body", body);
    if (usable && !(narrow_ && u_.sideOpen)) tree_column(ui, host);
    view_column(ui, host);
    if (!narrow_ || u_.sideOpen) side(ui, host);
    ui.close();
    ui.close();
    // A value was being dragged in a control that is not there any more: the model goes back to the file.
    if ((!liveField_.empty() || !liveKnob_.empty()) && !liveSeen_) {
        m.clear_live();
        liveField_.clear();
        liveKnob_.clear();
    }
}

void ModelPanel::toolbar(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    ui.row("toolbar", bar());
    {
        toolui::DropDownProps p;
        p.name = "editor.model.document"_k;
        p.options = documentOptions_;
        p.revision = filesRevision_ + 1;
        p.value = m.path();
        p.enabled = !documentOptions_.empty();
        p.reason = "editor.model.no_documents"_k;
        p.layout = wide(260.0f);
        p.layout.shrink = 1.0f;
        p.layout.minWidth = 120.0f;
        track("mod:doc", ui.child_id("doc"));
        const toolui::DropDownResult r = toolui::drop_down(ui, "doc", p);
        if (r.changed && !r.value.empty() && r.value != m.path()) host.open(r.value);
    }
    if (m.is_open()) {
        toolui::ButtonProps save = button_of("editor.model.save"_k, m.valid() && host.editing() && !host.commandBusy(),
                                             "editor.model.save_tip"_k);
        if (u_.overwriteBaked) save.style = toolui::ButtonStyle::Danger;  // it may replace a file of someone else's
        track("mod:save", ui.child_id("save"));
        if (toolui::button(ui, "save", save).clicked) host.save();
        toolui::CheckboxProps over;
        over.name = "editor.model.overwrite"_k;
        over.value = u_.overwriteBaked ? toolui::CheckState::On : toolui::CheckState::Off;
        over.tooltip = "editor.model.overwrite_tip"_k;
        track("mod:overwrite", ui.child_id("overwrite"));
        const toolui::CheckResult checked = toolui::checkbox(ui, "overwrite", over);
        if (checked.changed) {
            u_.overwriteBaked = checked.checked;
            ui.invalidate();
        }
        track("mod:reload", ui.child_id("reload"));
        if (toolui::button(ui, "reload",
                           button_of("editor.model.reload"_k, !host.baking() && !(u_.paint && u_.paint->writing()),
                                     "editor.model.reload_tip"_k))
                .clicked) {
            m.reload();
            document_changed(host);
            ui.invalidate();
        }
        if (m.busy()) note(ui, "evaluating", "editor.model.evaluating"_k);
        if (!m.status().empty()) note(ui, "status", literal_text(m.status()));
    }
    if (narrow_) {
        ui.spacer("space");
        toolui::ButtonProps p = button_of("editor.model.side"_k, true, "editor.model.side_tip"_k);
        p.style = toolui::ButtonStyle::Toggle;
        p.on = u_.sideOpen;
        track("mod:side", ui.child_id("side"));
        if (toolui::button(ui, "side", p).clicked) {
            u_.sideOpen = !u_.sideOpen;
            ui.invalidate();
        }
    }
    ui.close();
}

void ModelPanel::tree_bar(Ui& ui, const ModelPanelHost& host) {
    const std::vector<std::string>& presets = modeler_tree_presets();
    u_.treePreset = std::clamp(u_.treePreset, 0, static_cast<int>(presets.size()) - 1);
    const bool canEdit = host.editing() && !u_.treeRunning;
    ui.row("tree", bar());
    {
        toolui::LabelProps label;
        label.text = "editor.model.tree"_k;
        label.tooltip = "editor.model.tree_tip"_k;
        toolui::label(ui, "label", label);

        std::vector<toolui::DropOption> options;
        options.reserve(presets.size());
        for (const std::string& preset : presets) {
            toolui::DropOption o;
            o.key = preset;
            o.name = literal_text(preset);
            options.push_back(std::move(o));
        }
        toolui::DropDownProps kind;
        kind.name = "editor.model.tree_preset"_k;
        kind.options = options;
        kind.value = presets[static_cast<std::size_t>(u_.treePreset)];
        kind.tooltip = "editor.model.tree_preset_tip"_k;
        kind.enabled = canEdit;
        kind.layout = wide(100.0f);
        track("mod:tree:preset", ui.child_id("preset"));
        const toolui::DropDownResult chosen = toolui::drop_down(ui, "preset", kind);
        if (chosen.changed)
            for (std::size_t i = 0; i < presets.size(); ++i)
                if (presets[i] == chosen.value) u_.treePreset = static_cast<int>(i);

        toolui::NumberFieldProps seed;
        seed.name = "editor.model.tree_seed"_k;
        seed.value = u_.treeSeed;
        seed.min = 0.0;
        seed.max = 2147483647.0;
        seed.decimals = 0;
        seed.tooltip = "editor.model.tree_seed_tip"_k;
        seed.enabled = canEdit;
        seed.layout = wide(90.0f);
        note(ui, "seed_label", "editor.model.tree_seed"_k);
        track("mod:tree:seed", ui.child_id("seed"));
        const toolui::NumberFieldResult typed = toolui::number_field(ui, "seed", seed);
        if (typed.committed) u_.treeSeed = static_cast<int>(std::clamp(typed.value, 0.0, 2147483647.0));

        track("mod:tree:dice", ui.child_id("dice"));
        if (toolui::button(ui, "dice", button_of("editor.model.tree_dice"_k, canEdit, "editor.model.tree_dice_tip"_k))
                .clicked) {
            u_.treeSeed = static_cast<int>(modeler_dice_seed(u_.treeRng));
            ui.invalidate();
        }

        toolui::NumberFieldProps height;
        height.name = "editor.model.tree_height"_k;
        height.value = static_cast<double>(u_.treeHeight);
        height.min = 0.0;
        height.max = 100.0;
        height.decimals = 2;
        height.unit = "m";
        height.tooltip = "editor.model.tree_height_tip"_k;
        height.enabled = canEdit;
        height.layout = wide(80.0f);
        note(ui, "height_label", "editor.model.tree_height"_k);
        track("mod:tree:height", ui.child_id("height"));
        const toolui::NumberFieldResult tall = toolui::number_field(ui, "height", height);
        if (tall.committed) u_.treeHeight = static_cast<float>(std::clamp(tall.value, 0.0, 100.0));

        toolui::CheckboxProps impostor;
        impostor.name = "editor.model.tree_impostor"_k;
        impostor.value = u_.treeImpostor ? toolui::CheckState::On : toolui::CheckState::Off;
        impostor.tooltip = "editor.model.tree_impostor_tip"_k;
        impostor.enabled = canEdit;
        track("mod:tree:impostor", ui.child_id("impostor"));
        const toolui::CheckResult ticked = toolui::checkbox(ui, "impostor", impostor);
        if (ticked.changed) u_.treeImpostor = ticked.checked;

        track("mod:tree:create", ui.child_id("create"));
        if (toolui::button(ui, "create",
                           button_of("editor.model.tree_create"_k, canEdit, "editor.model.tree_create_tip"_k))
                .clicked) {
            host.startTree();
            ui.invalidate();
        }
        if (u_.treeRunning) {
            track("mod:tree:cancel", ui.child_id("cancel"));
            if (toolui::button(ui, "cancel", button_of("editor.model.cancel"_k)).clicked) {
                host.cancelTree();
                ui.invalidate();
            }
            track("mod:tree:running", ui.child_id("running"));
            note(ui, "running",
                 Text("editor.model.tree_growing"_k,
                      Json{{"doc", u_.treeDoc}, {"seconds", std::floor(host.treeSeconds())}}));
        }
    }
    ui.close();
    if (!u_.treeMessage.empty()) {
        ui.row("tree_message", bar());
        track("mod:tree:message", ui.child_id("message"));
        toned(ui, "message", literal_text(u_.treeMessage),
              u_.treeBad ? toolui::ColorRole::Danger : toolui::ColorRole::Ok);
        ui.close();
    }
}

// --------------------------------------------------------------------------------------------------------------- tree --

void ModelPanel::tree_column(Ui& ui, const ModelPanelHost& host) {
    ui.column("left", column(treeWidth_));
    note(ui, "title", "editor.model.operations"_k);
    operations(ui, host);
    findings(ui, host);
    ui.close();
}

void ModelPanel::operations(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    (void)m.catalog();  // the kinds of the rows are looked up once the catalog is loaded
    tree_->read(m);
    const bool canEdit = can_edit(host);
    if (u_.selected != seenSelected_ || (!u_.selected.empty() && !selection_.contains(u_.selected))) {
        seenSelected_ = u_.selected;
        if (u_.selected.empty())
            selection_.clear();
        else
            selection_.select(u_.selected);
    }
    std::optional<std::pair<std::string, bool>> enable;
    toolui::TreeProps props;
    props.name = "editor.model.operations"_k;
    props.model = tree_.get();
    props.selection = &selection_;
    props.startOpen = true;
    props.multiple = false;
    props.placeholder = "editor.model.no_nodes"_k;
    props.layout.grow = 1.0f;
    props.layout.minHeight = 80.0f;
    props.content = [this](Ui& u, const toolui::RowInfo& row) {
        const auto it = tree_->byPointer.find(row.key);
        if (it == tree_->byPointer.end()) return;
        track("mod:node:" + std::to_string(it->second), u.child_id("name"));
        toolui::LabelProps p;
        p.text = literal_text(row.text);
        p.dim = !tree_->rows[it->second].enabled;
        p.layout.grow = 1.0f;
        p.layout.minWidth = 0.0f;
        toolui::label(u, "name", p);
    };
    props.tail = [this, canEdit, &enable](Ui& u, const toolui::RowInfo& row) {
        const auto it = tree_->byPointer.find(row.key);
        if (it == tree_->byPointer.end()) return;
        const ModelerRow& r = tree_->rows[it->second];
        toolui::CheckboxProps p;
        p.name = Text("editor.model.enabled"_k, Json{{"node", node_label(r)}});
        p.hideName = true;
        p.value = r.enabled ? toolui::CheckState::On : toolui::CheckState::Off;
        p.tooltip = "editor.model.enabled_tip"_k;
        p.enabled = canEdit;
        track("mod:enabled:" + std::to_string(it->second), u.child_id("on"));
        const toolui::CheckResult c = toolui::checkbox(u, "on", p);
        if (c.changed) enable = {r.pointer, c.checked};
    };
    const toolui::ListResult result = toolui::tree(ui, "tree", props);
    if (result.changed) {
        const std::string now = selection_.keys.empty() ? std::string() : *selection_.keys.begin();
        if (!now.empty() && now != u_.selected) {
            u_.selected = seenSelected_ = now;
            const std::string part = m.part_of(now);
            if (!part.empty()) u_.highlight = part;
            ui.invalidate();
        }
    }
    if (enable) {
        host.edited(m.set_enabled(enable->first, enable->second));
        ui.invalidate();
    }

    // Add and Remove
    if (newOpOptions_.empty()) {
        for (const Json& o : m.catalog()["operations"]) {
            const std::string op = o.value("op", std::string());
            if (!offered(op, o.value("kind", std::string()))) continue;
            toolui::DropOption option;
            option.key = op;
            option.name = literal_text(op);
            option.tooltip = literal_text(o.value("doc", std::string()));
            newOpOptions_.push_back(std::move(option));
        }
    }
    ui.row("add", line());
    toolui::DropDownProps op;
    op.name = "editor.model.new_op"_k;
    op.options = newOpOptions_;
    op.revision = 1;
    op.value = u_.newOp;
    op.layout = wide(120.0f);
    op.layout.shrink = 1.0f;
    op.layout.grow = 1.0f;
    op.layout.minWidth = 60.0f;
    track("mod:newop", ui.child_id("op"));
    const toolui::DropDownResult chosen = toolui::drop_down(ui, "op", op);
    if (chosen.changed && !chosen.value.empty()) u_.newOp = chosen.value;
    track("mod:add", ui.child_id("new"));
    if (toolui::button(ui, "new", button_of("editor.model.add"_k, canEdit, "editor.model.add_tip"_k)).clicked) {
        // Into the picked group or modifier, else at the top level.
        std::string parent;
        if (const ModelerRow* r = tree_->row(u_.selected); r && r->container)
            parent = r->id.empty() ? r->pointer : r->id;
        if (u_.newOp == "outline") {  // an outline has no default points: it is drawn
            u_.outline.on = true;
            u_.painting = false;
            u_.selected.clear();
        } else {
            const ModelerEditOutcome out = m.add_node(parent, Json::object({{"op", u_.newOp}}));
            host.edited(out);
            if (out.ok && out.result.contains("edit") && out.result["edit"].contains("pointer"))
                u_.selected = out.result["edit"]["pointer"].get<std::string>();
        }
        ui.invalidate();
    }
    track("mod:remove", ui.child_id("remove"));
    if (toolui::button(ui, "remove",
                       button_of("editor.model.remove"_k, canEdit && !u_.selected.empty(), "editor.model.remove_tip"_k))
            .clicked) {
        host.edited(m.remove_node(u_.selected));
        u_.selected.clear();
        ui.invalidate();
    }
    ui.close();
}

void ModelPanel::findings(Ui& ui, const ModelPanelHost& host) {
    ModelerModel& m = *host.model;
    ui.row("check", line());
    track("mod:check", ui.child_id("run"));
    if (toolui::button(ui, "run", button_of("editor.model.check"_k, !host.commandBusy(), "editor.model.check_tip"_k))
            .clicked) {
        host.check();
        ui.invalidate();
    }
    if (u_.check.is_object() && u_.checkRev != m.doc_revision()) note(ui, "stale", "editor.model.check_stale"_k);
    ui.close();
    if (!u_.checkError.empty()) toned(ui, "check_error", literal_text(u_.checkError), toolui::ColorRole::Danger);
    if (!u_.check.is_object() || !u_.check.contains("findings") || !u_.check["findings"].is_array()) return;
    const Json& list = u_.check["findings"];
    if (list.empty()) {
        toned(ui, "clean", "editor.model.check_clean"_k, toolui::ColorRole::Ok);
        return;
    }
    toolui::Layout area;
    area.shrink = 1.0f;
    area.minHeight = 60.0f;
    area.maxHeight = 220.0f;
    area.gap = toolui::Space::X4;
    ui.scroll("findings", area, "editor.model.findings"_k);
    for (std::size_t i = 0; i < list.size() && i < 100; ++i) {
        const Json& f = list[i];
        const std::string severity = f.value("severity", std::string());
        const std::string key = std::to_string(i);
        ui.row("row" + key, line());
        toned(ui, "severity", literal_text(severity),
              severity == "error"     ? toolui::ColorRole::Danger
              : severity == "warning" ? toolui::ColorRole::Text
                                      : toolui::ColorRole::TextDim);
        toolui::LabelProps p;
        p.text = literal_text(f.value("message", std::string()));
        p.tooltip = literal_text(f.value("hint", std::string()));
        p.wrap = true;
        p.link = true;
        p.layout.grow = 1.0f;
        p.layout.shrink = 1.0f;
        p.layout.minWidth = 120.0f;
        track("mod:finding:" + key, ui.child_id("message"));
        if (toolui::label(ui, "message", p).clicked && f.contains("parts") && f["parts"].is_array() &&
            !f["parts"].empty() && f["parts"][0].is_string()) {
            u_.highlight = f["parts"][0].get<std::string>();
            ui.invalidate();
        }
        ui.close();
    }
    ui.close();
}

// -------------------------------------------------------------------------------------------------------------- update --

std::uint64_t ModelPanel::stamp(const ModelPanelHost& host) const {
    const ModelerModel& m = *host.model;
    std::uint64_t h = 1469598103934665603ULL;
    mix(h, m.path());
    mix(h, m.doc_revision());
    mix(h, m.build_revision());
    mix(h, m.view_mode_revision());
    mix(h, m.status());
    mix(h, m.error());
    mix(h, m.eval_error());
    mix(h, (m.busy() ? 1u : 0u) | (m.is_open() ? 2u : 0u) | (m.valid() ? 4u : 0u) | (m.has_live() ? 8u : 0u));
    mix(h, u_.selected);
    mix(h, u_.highlight);
    mix(h, u_.openError);
    mix(h, u_.newOp);
    mix(h, u_.bindKey);
    for (const double v : {static_cast<double>(u_.yaw), static_cast<double>(u_.pitch), static_cast<double>(u_.zoom),
                           static_cast<double>(u_.outline.zoom), static_cast<double>(u_.outline.center.x),
                           static_cast<double>(u_.outline.center.y), static_cast<double>(u_.outline.center.z)})
        mix_real(h, v);
    std::uint64_t flags = 0;
    int bit = 0;
    for (const bool f : {u_.shaded,         u_.wireframe,   u_.orthographic, u_.ground,          u_.figure,
                         u_.showPair,       u_.sideOpen,    u_.painting,     u_.paintPicking,    u_.paintPlacing,
                         u_.overwriteBaked, u_.outline.on,  u_.knobNewOpen,  u_.variantsOpen,    u_.compareOpen,
                         u_.compareRunning, u_.treeRunning, host.editing(),  host.commandBusy(), host.baking()})
        flags |= static_cast<std::uint64_t>(f ? 1 : 0) << bit++;
    mix(h, flags);
    mix(h, static_cast<std::uint64_t>(u_.outline.view));
    mix(h, static_cast<std::uint64_t>(u_.outline.step));
    mix(h, static_cast<std::uint64_t>(u_.variantsStage));
    mix(h, u_.checkRev);
    mix(h, u_.check.is_object() ? 1u : 0u);
    mix(h, u_.checkError);
    mix(h, u_.treeCount);
    mix(h, u_.treeMessage);
    mix(h, u_.variantsMessage);
    mix(h, u_.compareCount);
    mix(h, u_.compareMessage);
    mix(h, u_.compareDiffSerial);
    if (u_.treeRunning) mix(h, static_cast<std::uint64_t>(host.treeSeconds()));
    if (u_.variantsStage) mix(h, static_cast<std::uint64_t>(host.variantsSeconds()));
    if (u_.compareRunning) mix(h, static_cast<std::uint64_t>(host.compareSeconds()));
    mix(h, host.files().revision);
    if (u_.paint) {
        const ModelPaintTool& t = *u_.paint;
        mix(h, t.revision());
        mix(h, (t.ready() ? 1u : 0u) | (t.loading() ? 2u : 0u) | (t.pending() ? 4u : 0u) | (t.writing() ? 8u : 0u) |
                   (t.stroking() ? 16u : 0u));
        mix(h, t.message());
        mix(h, t.error());
    }
    if (u_.pair) {
        mix(h, static_cast<std::uint64_t>(u_.pair->state()));
        mix(h, u_.pair->revision());
    }
    return h;
}

bool ModelPanel::update(Ui& ui, const ModelPanelHost& host) {
    if (!host.model) return false;
    // before the tick that opens a session: only a panel that is painting keeps copies of its picture
    if (u_.painting)
        host.paint().want_copies(true);
    else if (u_.paint)
        u_.paint->want_copies(false);
    host.tick();
    ModelerModel& m = *host.model;
    u_.focused = focused(ui);
    bool changed = false;
    if (picture_.pump()) {
        const ModelPicture& p = *picture_.picture();
        if (shown_.show(p.image)) {
            u_.hasPicture = true;
            u_.pictureWidth = p.image.width;
            u_.renderMs = p.ms;
            ++u_.renderCount;
            changed = true;
        }
    }
    for (int i = 0; i < 2; ++i) {
        if (!panes_[i].pump()) continue;
        const ModelPicture& p = *panes_[i].picture();
        if (!paneShown_[i].show(p.image)) continue;
        ++u_.paneRenders[i];
        if (p.key == paneWanted_[i]) u_.paneRevision[i] = paneWantedRevision_[i];
        if (u_.hashPanes) {
            std::uint64_t hash = 1469598103934665603ULL;
            for (const std::uint8_t byte : p.image.rgba) mix(hash, byte);
            u_.paneHash[i] = hash;
        }
        changed = true;
    }
    const std::uint64_t now = stamp(host);
    if (now != stamp_) {
        stamp_ = now;
        changed = true;
    }
    // what has no way of waking the editor when it is done is looked at again shortly, and only while it runs
    if (m.busy()) ui.wake_in(m.evaluating() ? 0.03 : 0.0);
    if (u_.paint && (u_.paint->loading() || u_.paint->pending() || u_.paint->writing())) ui.wake_in(0.03);
    if (u_.pair && u_.pair->busy()) ui.wake_in(0.05);
    if (u_.treeRunning || u_.variantsStage != 0 || u_.compareRunning) ui.wake_in(0.25);
    if (host.commandBusy()) ui.wake_in(0.03);
    if (wheeled_ >= 0.0) ui.wake_in(0.0);
    return changed;
}

void ModelPanel::idle(const ModelPanelHost& host) {
    u_.focused = false;
    u_.dragging = false;
    u_.paneDragging = false;
    orbiting_ = panning_ = false;
    wheeled_ = -1.0;
    if (pressed_) u_.outline.tool.abandon();
    pressed_ = false;
    u_.paintArmed = false;
    if (u_.paint && u_.paint->stroking()) u_.paint->cancel();
    if (host.model && host.model->has_live()) host.model->clear_live();
    liveField_.clear();
    liveKnob_.clear();
    pointerOn_ = false;
}

}  // namespace fa::editor
