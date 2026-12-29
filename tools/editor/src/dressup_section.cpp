#include "dressup_section.h"

#include "editor_strings.h"

#include <algorithm>
#include <cmath>

#include "dressup_ui.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

std::optional<ToolThumbnail> swatch_of(const DressupHost& host, const std::string& item) {
    if (item.empty() || !host.picture) return std::nullopt;
    const std::optional<toolui::Thumbnail> t = host.picture(item);
    if (!t || t->view == 0) return std::nullopt;
    return ToolThumbnail{t->view, t->uv0, t->uv1};
}

const DressupChoice* choice_of(const DressupSlot& slot, const std::string& item) {
    for (const DressupChoice& c : slot.choices)
        if (c.id == item) return &c;
    return nullptr;
}

void say(DressupUi& u, const Error& error) {
    u.message = error.message + " " + error.hint;
    u.messageBad = true;
}

}  // namespace

// ---- the pieces of a slot ----------------------------------------------------------------------------------------------

void DressupSection::Pieces::set(const DressupSlot* slot, std::uint64_t serial) {
    slot_ = slot;
    if (!slot) return;
    if (serial == serial_ && slot->id == id_) return;
    serial_ = serial;
    id_ = slot->id;
    ++revision_;
    rows_.clear();
    for (std::size_t row = 0; row < count(); ++row) rows_[key(row)] = row;
}

const DressupChoice* DressupSection::Pieces::choice(std::size_t row) const {
    if (!slot_) return nullptr;
    if (slot_->canBeNone) {
        if (row == 0) return nullptr;
        --row;
    }
    return row < slot_->choices.size() ? &slot_->choices[row] : nullptr;
}

std::size_t DressupSection::Pieces::count() const {
    return slot_ ? slot_->choices.size() + (slot_->canBeNone ? 1 : 0) : 0;
}

std::string DressupSection::Pieces::key(std::size_t row) const {
    const DressupChoice* c = choice(row);
    return key_of(c ? c->id : std::string());
}

std::optional<std::size_t> DressupSection::Pieces::index_of(std::string_view key) const {
    const auto found = rows_.find(std::string(key));
    if (found == rows_.end()) return std::nullopt;
    return found->second;
}

std::string DressupSection::Pieces::text(std::size_t row) const {
    const DressupChoice* c = choice(row);
    return c ? c->id : std::string("none");
}

std::string DressupSection::Pieces::tip(std::size_t row) const {
    const DressupChoice* c = choice(row);
    return c ? c->doc : std::string();
}

std::optional<toolui::Thumbnail> DressupSection::thumbnail(const std::string& key) {
    if (!host_ || !host_->picture || !key.starts_with("i:")) return std::nullopt;
    return host_->picture(key.substr(2));
}

// ---- the section -------------------------------------------------------------------------------------------------------

void DressupSection::declare(toolui::Ui& ui, const DressupHost& host) {
    toolui::SectionProps head;
    head.name = "editor.dressup.title"_k;
    head.open = open_;
    tool_mark(ui, host.named, "dress:section", "tool");
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", head);
    if (section.changed) {
        open_ = section.open;
        ui.invalidate();
    }
    if (section.open) {
        DressupUi& u = *host.state;
        host_ = &host;
        if (host.playing) {
            tool_mark(ui, host.named, "dress:playing", "playing");
            panel_note(ui, "playing", "editor.dressup.playing"_k, true);
        }
        if (host.worn)
            declare_worn(ui, host);
        else
            declare_bare(ui, host);
        if (!u.message.empty()) {
            tool_mark(ui, host.named, "dress:message", "message");
            panel_note(ui, "message", literal_text(u.message), u.messageBad);
        }
        host_ = nullptr;
    }
    toolui::section_end(ui, section);
}

void DressupSection::declare_bare(toolui::Ui& ui, const DressupHost& host) {
    DressupUi& u = *host.state;
    tool_mark(ui, host.named, "dress:nothing", "nothing");
    panel_note(ui, "nothing", Text("editor.dressup.wearsNothing"_k, Json{{"id", std::string(host.id)}}), false, true,
               false);
    panel_note(ui, "needs", "editor.dressup.needs"_k);

    static const std::vector<std::string> kNone;
    const std::vector<std::string>& kits = host.kits ? *host.kits : kNone;
    if (kits.empty()) {
        panel_note(ui, "noKits", "editor.dressup.noKits"_k);
    } else {
        std::vector<toolui::DropOption> options;
        options.reserve(kits.size());
        for (const std::string& kit : kits) options.push_back({kit, literal_text(kit)});
        tool_row(ui, "kit-row", "editor.dressup.kit"_k);
        toolui::DropDownProps pick;
        pick.name = "editor.dressup.kit"_k;
        pick.options = options;
        pick.value = std::find(kits.begin(), kits.end(), u.newKit) != kits.end() ? u.newKit : std::string();
        pick.tooltip = "editor.dressup.kitTip"_k;
        pick.layout = tool_field_layout();
        tool_mark(ui, host.named, "dress:kitpick", "kit");
        const std::string node = host.named ? ui.child_id("kit") : std::string();
        const toolui::DropDownResult picked = toolui::drop_down(ui, "kit", pick);
        if (picked.open && host.named)
            for (const std::string& kit : kits) host.named("dress:kitpick:" + kit, node + ".list/rows/o:" + kit);
        if (picked.changed) u.newKit = picked.value;
        ui.close();
    }
    tool_row(ui, "path-row", "editor.dressup.kitPath"_k);
    toolui::TextFieldProps path;
    path.name = "editor.dressup.kitPath"_k;
    path.value = u.newKit;
    path.placeholder = "editor.dressup.kitPathHint"_k;
    path.tooltip = "editor.dressup.kitPathTip"_k;
    path.maxLength = 512;
    path.reportsEdits = false;
    path.layout = tool_field_layout();
    tool_mark(ui, host.named, "dress:newkit", "path");
    const toolui::TextFieldResult typed = toolui::text_field(ui, "path", path);
    if (typed.changed) u.newKit = typed.value;
    ui.close();
    tool_mark(ui, host.named, "dress:add", "add");
    if (tool_button(ui, "add", "editor.dressup.dress"_k, "editor.dressup.dressTip"_k,
                    !u.newKit.empty() && !host.playing))
        host.dress(u.newKit);
}

void DressupSection::declare_worn(toolui::Ui& ui, const DressupHost& host) {
    DressupUi& u = *host.state;
    const CharacterAppearance cur = *host.worn;  // a write moves the component under us
    tool_mark(ui, host.named, "dress:wears", "wears");
    panel_note(ui, "wears", Text("editor.dressup.wears"_k, Json{{"id", std::string(host.id)}, {"kit", cur.kit}}));
    bool dressed = cur.enabled;
    tool_mark(ui, host.named, "dress:enabled", "enabled");
    if (tool_check(ui, "enabled", "editor.dressup.dressed"_k, dressed, "editor.dressup.dressedTip"_k, !host.playing))
        (void)host.write("enabled", Json{{"enabled", dressed}}, false);

    if (!u.viewValid) return;
    if (!u.view.ok) {
        tool_mark(ui, host.named, "dress:kiterror", "kitError");
        panel_note(ui, "kitError", Text("editor.dressup.kitError"_k, Json{{"error", u.view.error}}), true);
        if (!u.view.hint.empty()) panel_note(ui, "kitHint", literal_text(u.view.hint));
        panel_note(ui, "fix", "editor.dressup.fixKit"_k);
        return;
    }
    if (!u.view.kitDoc.empty()) panel_note(ui, "kitDoc", literal_text(u.view.kitDoc));
    if (u.view.mode == KitMode::Rig) panel_note(ui, "rig", "editor.dressup.rig"_k);

    ui.row("random-row", panel_wrapping_row());
    tool_mark(ui, host.named, "dress:random", "random");
    const bool random =
        tool_button(ui, "random", "editor.dressup.random"_k, "editor.dressup.randomTip"_k, !host.playing && u.kit);
    tool_mark(ui, host.named, "dress:seed", "seed");
    panel_note(ui, "seed", Text("editor.dressup.seed"_k, Json{{"seed", cur.seed}}), false, false);
    ui.close();

    declare_slots(ui, host, cur);
    for (const std::string& problem : u.view.problems) {
        ui.keyed(problem);
        tool_mark(ui, host.named, "dress:problem", "problem");
        panel_note(ui, "problem", literal_text(problem), true);
        ui.close();
    }
    declare_bake(ui, host, cur);

    // Asked last: the write moves the component and marks the view stale.
    if (random && u.kit) {
        const std::int64_t seed = dressup_next_seed(cur);
        if (host.write("random", dressup_random_fields(*u.kit, seed), false)) {
            ++u.randoms;
            u.message = "Random character, seed " + std::to_string(seed) + ".";
            u.messageBad = false;
            ui.invalidate();
        }
    }
}

void DressupSection::declare_slots(toolui::Ui& ui, const DressupHost& host, const CharacterAppearance& cur) {
    DressupUi& u = *host.state;
    const std::vector<DressupSlot>& slots = u.view.slots;
    if (slots.empty()) return;
    const DressupSlot* chosen = nullptr;
    for (const DressupSlot& slot : slots)
        if (slot.id == u.slot) chosen = &slot;
    if (!chosen) chosen = &slots.front();

    for (const DressupSlot& slot : slots) {
        ui.row("slot:" + slot.id, panel_wrapping_row());
        tool_swatch(ui, "swatch", swatch_of(host, slot.item), kSwatch);
        const std::string shown = slot.id + (slot.required ? " *" : "");
        toolui::ButtonProps pick;
        pick.name = slot.item.empty() ? Text("editor.dressup.slotNone"_k, Json{{"slot", shown}})
                                      : Text("editor.dressup.slot"_k, Json{{"slot", shown}, {"item", slot.item}});
        pick.style = toolui::ButtonStyle::Toggle;
        pick.on = &slot == chosen;
        const Text about = described(ui.strings(), "slot", slot.id, slot.doc);
        pick.tooltip = slot.required
                           ? Text("editor.dressup.requiredTip"_k, Json{{"doc", ui.strings().resolve(about)}})
                           : about;
        tool_mark(ui, host.named, "dress:slot:" + slot.id, "pick");
        if (toolui::button(ui, "pick", pick).clicked) {
            u.slot = slot.id;
            ui.invalidate();
        }
        if (slot.hidden) {
            toolui::NodeDesc note;
            note.kind = "label";
            note.role = toolui::Role::Text;
            note.text = Text("editor.dressup.hiddenBy"_k, Json{{"slot", slot.hiddenBy}});
            note.tooltip = "editor.dressup.hiddenTip"_k;
            note.decor.ink = toolui::ColorRole::TextDim;
            tool_mark(ui, host.named, "dress:hidden:" + slot.id, "hidden");
            ui.leaf("hidden", note);
        }
        ui.close();
    }
    declare_pieces(ui, host, cur, *chosen);
}

void DressupSection::declare_pieces(toolui::Ui& ui, const DressupHost& host, const CharacterAppearance& cur,
                                    const DressupSlot& slot) {
    DressupUi& u = *host.state;
    pieces_.set(&slot, u.serial);
    const std::string worn = Pieces::key_of(slot.item);
    if (picked_.cursor != worn || picked_.size() != 1) picked_.select(worn);

    panel_note(ui, "pieces-title", Text("editor.dressup.pieces"_k, Json{{"slot", slot.id}}), false, true, false);
    const std::string gridId = ui.child_id("pieces");
    const std::string now = slot.id + "|" + worn;
    if (now != revealed_) {  // another slot, or a piece picked by Random or Undo: show it
        revealed_ = now;
        ui.reveal(gridId, worn);
    }
    bool held = false;  // an arrow key that repeats goes on with the step its press made
    for (const toolui::FieldInput& in : ui.response(gridId).input)
        held = held || (in.kind == toolui::FieldInput::Kind::Key && in.repeat);

    toolui::GridProps grid;
    grid.name = "editor.dressup.piecesName"_k;
    grid.model = &pieces_;
    grid.selection = &picked_;
    grid.thumbnails = this;
    grid.tile = kTile;
    grid.multiple = false;
    grid.dropInto = false;
    grid.panelKeys = true;  // a press on a piece gives the grid the arrows
    grid.enabled = !host.playing;
    grid.reason = "editor.dressup.playing"_k;
    // As tall as its lines, up to kPieces.
    const float pad = ui.theme().space(toolui::Space::X4), gap = ui.theme().space(toolui::Space::X8);
    const float wide = ui.last_rect(gridId).w / std::max(ui.scale(), 0.01f);
    const float tile = kTile + 2.0f * pad;
    const float room = wide > 0.0f ? (wide - 12.0f + gap) / (tile + gap) : 4.0f;
    const std::size_t columns = static_cast<std::size_t>(std::max(1.0f, std::floor(room)));
    const std::size_t lines = std::max<std::size_t>((pieces_.count() + columns - 1) / columns, 1);
    const float line = kTile + ui.theme().size(toolui::Size::Control) + 2.0f * pad;
    grid.layout.height = std::min(kPieces, static_cast<float>(lines) * (line + gap) + 4.0f);
    grid.layout.shrink = 0.0f;
    tool_mark(ui, host.named, "dress:pieces", "pieces");
    const toolui::ListResult result = toolui::grid(ui, "pieces", grid);
    if (host.named) {
        const std::string name = "dress:item:" + slot.id + ":";
        if (slot.canBeNone) host.named(name + "none", toolui::view_row_id(gridId, Pieces::key_of({})));
        for (const DressupChoice& c : slot.choices)
            host.named(name + c.id, toolui::view_row_id(gridId, Pieces::key_of(c.id)));
    }

    // The colours of the worn piece.
    const DressupChoice* current = choice_of(slot, slot.item);
    std::optional<std::string> ramp;  // pressed in this build
    if (current && !current->ramps.empty()) {
        ui.row("ramps:" + slot.id, panel_wrapping_row());
        tool_mark(ui, host.named, "dress:ramp:" + slot.id, "label");
        panel_label(ui, "editor.dressup.ramp"_k, "label", 84.0f);
        tool_mark(ui, host.named, "dress:ramp:" + slot.id + ":none", "none");
        if (tool_toggle(ui, "none", "editor.dressup.asDrawn"_k, slot.ramp.empty(), "editor.dressup.rampTip"_k,
                        !host.playing))
            ramp = std::string();
        for (const std::string& name : current->ramps) {
            const std::string key = "r:" + name;
            tool_mark(ui, host.named, "dress:ramp:" + slot.id + ":" + name, key);
            if (tool_toggle(ui, key, literal_text(name), slot.ramp == name, "editor.dressup.rampTip"_k, !host.playing))
                ramp = name;
        }
        ui.close();
    }

    if (!u.kit || host.playing) return;
    if (result.changed && !picked_.cursor.empty() && picked_.cursor != worn) {
        const std::string item = picked_.cursor.starts_with("i:") ? picked_.cursor.substr(2) : std::string();
        const Result<Json> fields = dressup_item_fields(*u.kit, cur, slot.id, item);
        if (!fields.ok())
            say(u, fields.error());
        else if (host.write("item:" + slot.id, fields.value(), held))
            u.message.clear();
        ui.invalidate();
    } else if (ramp && *ramp != slot.ramp) {
        const Result<Json> fields = dressup_ramp_fields(*u.kit, cur, slot.id, *ramp);
        if (!fields.ok())
            say(u, fields.error());
        else if (host.write("ramp:" + slot.id, fields.value(), false))
            u.message.clear();
        ui.invalidate();
    }
}

void DressupSection::declare_bake(toolui::Ui& ui, const DressupHost& host, const CharacterAppearance& cur) {
    DressupUi& u = *host.state;
    const bool enabled = !host.playing && !host.baking;
    panel_note(ui, "bake-title", "editor.dressup.bakeTitle"_k, false, true, false);
    toolui::ChoiceProps as;
    as.name = "editor.dressup.bakeAs"_k;
    as.choices.push_back({"sheet", "editor.dressup.sheet"_k, {}, true, {}, "editor.dressup.sheetTip"_k});
    as.choices.push_back({"prefab", "editor.dressup.prefab"_k, {}, true, {}, "editor.dressup.prefabTip"_k});
    as.value = u.bakeAs == 1 ? "prefab" : "sheet";
    as.enabled = enabled;
    as.reportsEdits = false;
    if (host.named) {
        const std::string node = ui.child_id("as");
        for (const char* key : {"sheet", "prefab"}) host.named(std::string("dress:as:") + key, node + "/" + key);
    }
    const toolui::ChoiceResult chosen = toolui::segmented(ui, "as", as);
    if (chosen.changed) {
        u.bakeAs = chosen.value == "prefab" ? 1 : 0;
        ui.invalidate();
    }

    const DressupBakeAs what = u.bakeAs == 0 ? DressupBakeAs::Sheet : DressupBakeAs::Prefab;
    if (!u.bakeOutEdited) u.bakeOut = dressup_default_out(cur.kit, std::string(host.id), what);
    tool_row(ui, "out-row", "editor.dressup.out"_k);
    toolui::TextFieldProps out;
    out.name = "editor.dressup.out"_k;
    out.value = u.bakeOut;
    out.placeholder = "editor.dressup.outHint"_k;
    out.tooltip = "editor.dressup.outTip"_k;
    out.maxLength = 512;
    out.enabled = enabled;
    out.reportsEdits = false;
    out.layout = tool_field_layout();
    tool_mark(ui, host.named, "dress:out", "out");
    const toolui::TextFieldResult typed = toolui::text_field(ui, "out", out);
    if (typed.changed) {
        u.bakeOut = typed.value;
        u.bakeOutEdited = !typed.value.empty();
    }
    ui.close();
    tool_mark(ui, host.named, "dress:overwrite", "overwrite");
    tool_check(ui, "overwrite", "editor.dressup.overwrite"_k, u.bakeOverwrite, "editor.dressup.overwriteTip"_k,
               enabled);

    ui.row("bake-row", panel_wrapping_row());
    // Another name while it replaces: that one is the person's to press (agent_ui_person.cpp).
    const char* key = u.bakeOverwrite ? "bake-replace" : "bake";
    tool_mark(ui, host.named, u.bakeOverwrite ? "dress:bake-replace" : "dress:bake", key);
    const bool bake = tool_button(ui, key, "editor.dressup.bake"_k, "editor.dressup.bakeTip"_k, enabled && u.kit);
    bool cancel = false;
    if (host.baking) {
        toolui::BusyProps busy;
        busy.name = host.cancelling ? "editor.dressup.cancelling"_k : "editor.dressup.baking"_k;
        busy.showName = true;
        tool_mark(ui, host.named, "dress:baking", "busy");
        toolui::busy(ui, "busy", busy);
        tool_mark(ui, host.named, "dress:cancel", "cancel");
        cancel = tool_button(ui, "cancel", "editor.dressup.cancel"_k, "editor.dressup.cancelTip"_k, !host.cancelling);
    }
    ui.close();
    if (bake && host.bake) host.bake();
    if (cancel && host.cancelBake) host.cancelBake();
}

}  // namespace fa::editor
