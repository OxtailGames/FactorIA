#include "settings_memory_page.h"

#include <algorithm>

#include "panel_parts.h"

namespace fa::editor {

using namespace toolui;

std::optional<std::size_t> MemoryRows::index_of(std::string_view key) const {
    for (std::size_t i = 0; i < rows.size(); ++i)
        if (rows[i].key == key) return i;
    return std::nullopt;
}

float MemoryRows::height(std::size_t row) const {
    const Kind kind = rows[row].kind;
    return kind == Kind::Entry || kind == Kind::Removed ? line * 2.0f : line;
}

namespace {

constexpr std::size_t kListRows = 11;     // controls high
constexpr std::size_t kLineBytes = 400;   // of an entry's text in its row: it shows one line
constexpr double kLookAtFileEvery = 1.0;  // seconds, while the page is built anyway

std::string word(Ui& ui, const Text& text) { return std::string(ui.strings().resolve(text)); }

// The words of `key` with `with` as their {0}.
std::string filled(Ui& ui, TextKey key, std::string_view with) {
    return std::string(ui.strings().resolve(Text(key, Json{{"0", std::string(with)}})));
}

// The text on one line, cut at a whole UTF-8 sequence: what a row has room for.
std::string one_line(const std::string& text) {
    std::size_t end = std::min(text.size(), kLineBytes);
    while (end > 0 && end < text.size() && (static_cast<unsigned char>(text[end]) & 0xC0) == 0x80) --end;
    std::string out = text.substr(0, end);
    std::ranges::replace(out, '\n', ' ');
    return out;
}

Text kind_name(std::string_view kind) {
    if (kind == "decision") return "editor.settings.memory.decision"_k;
    if (kind == "preference") return "editor.settings.memory.preference"_k;
    return "editor.settings.memory.fact"_k;
}

Text group_name(std::string_view kind) {
    if (kind == "decision") return "editor.settings.memory.decisions"_k;
    if (kind == "preference") return "editor.settings.memory.preferences"_k;
    return "editor.settings.memory.facts"_k;
}

Text source_tip(std::string_view source) {
    if (source == "user") return "editor.settings.memory.sourceUser"_k;
    if (source == "savers") return "editor.settings.memory.sourceSavers"_k;
    return "editor.settings.memory.sourceAi"_k;
}

std::vector<Choice> kind_choices() {
    std::vector<Choice> out;
    for (const std::string& kind : memory_kinds_in_order()) {
        Choice c;
        c.key = kind;
        c.name = kind_name(kind);
        c.tooltip = kind == "fact"       ? Text("editor.settings.memory.factTip"_k)
                    : kind == "decision" ? Text("editor.settings.memory.decisionTip"_k)
                                         : Text("editor.settings.memory.preferenceTip"_k);
        out.push_back(std::move(c));
    }
    return out;
}

void kind_field(SettingsForm& form, std::string_view key, std::string mark, std::string& value) {
    ChoiceProps props;
    props.name = "editor.settings.memory.kind"_k;
    props.choices = kind_choices();
    props.value = value;
    const ChoiceResult r = segmented(form.ui, key, props);
    form.mark(std::move(mark), key);
    if (r.changed && !r.value.empty()) value = r.value;
}

// A button of a row of the list, or of a line of the page.
bool small_button(SettingsForm& form, std::string_view key, std::string mark, const Text& name,
                  ButtonStyle style = ButtonStyle::Plain, const Text& tooltip = {}, bool enabled = true,
                  const Text& reason = {}) {
    ButtonProps b;
    b.name = name;
    b.style = style;
    b.tooltip = tooltip;
    b.enabled = enabled;
    b.reason = reason;
    return form.button(key, std::move(mark), b);
}

NodeDesc line() {
    NodeDesc desc;
    desc.layout = panel_wrapping_row();
    return desc;
}

NodeDesc stack() {
    NodeDesc desc;
    desc.layout.gap = Space::X6;
    desc.layout.shrink = 0.0f;
    return desc;
}

void start_edit(MemoryPageState& state, const ai::MemoryEntry& e) {
    state.editId = e.id;
    state.editKind = e.kind;
    state.editText = state.editBase = state.editShown = e.text;
    ++state.editReset;
    state.editFocus = true;
    state.confirmDelete.clear();
    state.selection.select("e:" + e.id);
}

void make_rows(const AiMemoryModel& model, MemoryPageState& state) {
    std::string made = std::to_string(model.revision()) + '\n' + state.search + '\n' + (state.removedOpen ? "1" : "0");
    for (const std::string& kind : state.folded) made += kind;
    if (made == state.rowsFor) return;
    state.rowsFor = std::move(made);
    state.rows.rows.clear();
    ++state.rows.changes;
    const std::vector<ai::MemoryEntry>& entries = model.entries();
    for (const MemoryGroup& g : memory_groups(entries, state.search)) {
        state.rows.rows.push_back({MemoryRows::Kind::Group, "g:" + g.kind, g.entries.size()});
        if (state.folded.count(g.kind)) continue;
        for (const ai::MemoryEntry& e : g.entries)
            if (const ai::MemoryEntry* at = model.find(e.id))
                state.rows.rows.push_back({MemoryRows::Kind::Entry, "e:" + e.id, std::size_t(at - entries.data())});
    }
    if (model.removed().empty()) return;
    state.rows.rows.push_back({MemoryRows::Kind::RemovedHeader, "removed", model.removed().size()});
    if (!state.removedOpen) return;
    state.rows.rows.push_back({MemoryRows::Kind::RemovedNote, "note", 0});
    for (std::size_t i = 0; i < model.removed().size(); ++i)
        state.rows.rows.push_back({MemoryRows::Kind::Removed, "r:" + model.removed()[i].entry.id, i});
}

std::string meta_of(Ui& ui, const ai::MemoryEntry& e, long long now) {
    std::string out =
        e.id + "  [" + memory_source_label(e.source) + "]  " +
        filled(ui, "editor.settings.memory.seen"_k, ui.strings().resolve(memory_age_label(e.lastSeen, now)));
    if (!e.links.empty())
        out += "  " + filled(ui, "editor.settings.memory.linkCount"_k, std::to_string(e.links.size()));
    return out;
}

void declare_row(SettingsForm& form, AiMemoryModel& model, MemoryPageState& state, const std::string& listId,
                 const RowInfo& info, long long now) {
    Ui& ui = form.ui;
    if (info.row >= state.rows.rows.size()) return;
    const MemoryRows::Row row = state.rows.rows[info.row];
    const bool busy = model.tidy_running();
    switch (row.kind) {
        case MemoryRows::Kind::Group: {
            const std::string kind = row.key.substr(2);
            const bool folded = state.folded.count(kind) != 0;
            const std::string name = word(ui, group_name(kind)) + " (" + std::to_string(row.at) + ")";
            ButtonProps b;
            b.name = literal_text(name);
            b.icon = folded ? Icon::ChevronRight : Icon::ChevronDown;
            if (form.button("group", "mem:group:" + kind, b)) {
                if (folded)
                    state.folded.erase(kind);
                else
                    state.folded.insert(kind);
            }
            break;
        }
        case MemoryRows::Kind::RemovedHeader: {
            ButtonProps b;
            b.name = literal_text(word(ui, "editor.settings.memory.removed"_k) + " (" + std::to_string(row.at) + ")");
            b.icon = state.removedOpen ? Icon::ChevronDown : Icon::ChevronRight;
            if (form.button("removedHead", "mem:removed", b)) state.removedOpen = !state.removedOpen;
            break;
        }
        case MemoryRows::Kind::RemovedNote:
            panel_note(ui, "removedNote", "editor.settings.memory.removedNote"_k, false, false);
            break;
        case MemoryRows::Kind::Entry: {
            if (row.at >= model.entries().size()) return;
            const ai::MemoryEntry& e = model.entries()[row.at];
            ui.open("row", line());
            NodeDesc texts;
            texts.layout = panel_filling();
            texts.tooltip = literal_text(word(ui, source_tip(e.source)) + " " +
                                         filled(ui, "editor.settings.memory.created"_k, e.created) + " " +
                                         filled(ui, "editor.settings.memory.lastSeen"_k, e.lastSeen));
            // the text of the row, which a press picks: the middle of a narrow row is one of its buttons
            form.window.mark("mem:text:" + e.id, ui.child_id("texts"));
            ui.open("texts", texts);
            panel_note(ui, "text", literal_text(one_line(e.text)), false, false, false);
            panel_note(ui, "meta", literal_text(meta_of(ui, e, now)), false, false);
            ui.close();
            if (small_button(form, "edit", "mem:edit:" + e.id, "editor.settings.memory.edit"_k, ButtonStyle::Plain, {},
                             !busy, "editor.settings.memory.busy"_k))
                start_edit(state, e);
            if (small_button(form, "delete", "mem:delete:" + e.id, "editor.settings.memory.delete"_k,
                             ButtonStyle::Plain, {}, !busy, "editor.settings.memory.busy"_k)) {
                state.confirmDelete = e.id;
                state.editId.clear();
                state.selection.select(row.key);
            }
            ui.close();
            form.window.mark("mem:row:" + e.id, view_row_id(listId, info.key));
            break;
        }
        case MemoryRows::Kind::Removed: {
            if (row.at >= model.removed().size()) return;
            const ai::MemoryDeleted& d = model.removed()[row.at];
            ui.open("row", line());
            NodeDesc texts;
            texts.layout = panel_filling();
            texts.tooltip = literal_text(one_line(d.entry.text));
            ui.open("texts", texts);
            panel_note(ui, "text", literal_text(one_line(d.entry.text)), false, false, false);
            panel_note(ui, "meta",
                       literal_text(d.entry.id + "  " + word(ui, kind_name(d.entry.kind)) + "  " +
                                    ui.strings().resolve(memory_age_label(d.deletedAt, now)) + "  " + d.reason),
                       false, false);
            ui.close();
            if (small_button(form, "restore", "mem:restore:" + d.entry.id, "editor.settings.memory.restore"_k,
                             ButtonStyle::Plain, {}, !busy, "editor.settings.memory.busy"_k))
                model.restore(std::string(d.entry.id));
            ui.close();
            break;
        }
    }
}

// The entry of the row that is picked, in full, under the list: its text, what it links to, and editing or deleting it.
void declare_detail(SettingsForm& form, AiMemoryModel& model, MemoryPageState& state, const std::string& listId) {
    Ui& ui = form.ui;
    const bool busy = model.tidy_running();
    std::string id = state.editId;
    if (id.empty()) id = state.confirmDelete;
    if (id.empty() && state.selection.cursor.starts_with("e:")) id = state.selection.cursor.substr(2);
    const ai::MemoryEntry* found = id.empty() ? nullptr : model.find(id);
    if (!state.editId.empty() && !model.find(state.editId)) {
        // Removed by another program while it was edited: what was typed goes to the add field, not away.
        state.addText = state.editText;
        state.addKind = state.editKind;
        ++state.addReset;
        state.editId.clear();
        form.note("editGone", "editor.settings.memory.editGone"_k, true);
    }
    if (!state.confirmDelete.empty() && !model.find(state.confirmDelete)) state.confirmDelete.clear();
    if (!found) return;
    const ai::MemoryEntry e = *found;  // a change below reads the file again
    ui.open("detail:" + e.id, stack());

    if (state.editId == e.id) {
        kind_field(form, "editKind", "mem:edit:kind:" + e.id, state.editKind);
        TextAreaProps area;
        area.name = "editor.settings.memory.text"_k;
        area.value = state.editText;
        area.maxLength = ai::kMemoryMaxTextBytes;
        // A new edit is a new field: it starts from the text of its entry.
        const std::string areaKey = "editText" + std::to_string(state.editReset);
        const std::string areaId = ui.child_id(areaKey);
        const TextAreaResult typed = text_area(ui, areaKey, area);
        if (state.editFocus) {
            ui.set_focus(areaId);
            state.editFocus = false;
        }
        form.mark("mem:edit:text:" + e.id, areaKey);
        state.editText = typed.value;
        const Text problem = memory_text_problem(state.editText);
        if (!problem.empty())
            form.note("editProblem", problem, true);
        else if (memory_has_private(state.editText))
            form.note("editPrivate", "editor.settings.memory.private"_k);
        // A change nobody has seen yet: its warning comes first, and Save writes on the next press.
        const bool unseen = e.text != state.editShown;
        state.editShown = e.text;
        if (e.text != state.editBase)
            form.note("editChanged", literal_text(filled(ui, "editor.settings.memory.editChanged"_k, e.text)), true);
        form.note("editOwn", "editor.settings.memory.editOwn"_k);
        ui.open("buttons", line());
        const bool can = problem.empty() && !busy;
        const Text why = busy ? Text("editor.settings.memory.busy"_k) : problem;
        if (small_button(form, "save", "mem:edit:save:" + e.id, "editor.settings.memory.save"_k, ButtonStyle::Primary,
                         {}, can, why) ||
            (typed.submitted && can)) {
            if (model.changed_on_disk()) {
                model.refresh();
                ui.invalidate();
            }
            const ai::MemoryEntry* now = model.find(e.id);
            if (!unseen && (!now || now->text == e.text) && model.edit(e.id, state.editKind, state.editText))
                state.editId.clear();
        }
        if (small_button(form, "cancel", "mem:edit:cancel:" + e.id, "editor.settings.memory.cancel"_k))
            state.editId.clear();
        ui.close();
    } else {
        panel_note(ui, "full", literal_text(e.text), false, true, false);
        if (!e.links.empty()) {
            ui.open("links", line());
            std::size_t n = 0;
            for (const std::string& to : e.links) {
                const ai::MemoryEntry* target = model.find(to);
                if (!target) continue;
                const std::string key = "link" + std::to_string(n++);
                if (small_button(form, key, "mem:link:" + e.id + ":" + to, literal_text("-> " + to), ButtonStyle::Plain,
                                 literal_text(target->text))) {
                    state.folded.erase(target->kind);
                    state.search.clear();
                    state.selection.select("e:" + to);
                    ui.reveal(listId, "e:" + to);
                }
            }
            ui.close();
        }
        if (state.confirmDelete == e.id) {
            const std::size_t links = model.linked_from(e.id);
            std::string ask = filled(ui, "editor.settings.memory.confirm"_k, e.id);
            if (links) ask += " " + filled(ui, "editor.settings.memory.confirmLinks"_k, std::to_string(links));
            form.warning("ask", literal_text(std::move(ask)));
            ui.open("buttons", line());
            if (small_button(form, "yes", "mem:delete:confirm:" + e.id, "editor.settings.memory.deleteIt"_k,
                             ButtonStyle::Danger, {}, !busy, "editor.settings.memory.busy"_k)) {
                if (model.remove(e.id)) state.selection.clear();
                state.confirmDelete.clear();
            }
            if (small_button(form, "no", "mem:delete:cancel:" + e.id, "editor.settings.memory.keepIt"_k))
                state.confirmDelete.clear();
            ui.close();
        }
    }
    ui.close();
}

void declare_tidy(SettingsForm& form, AiMemoryModel& model, MemoryPageState& state) {
    Ui& ui = form.ui;
    if (model.tidy_running()) {
        NodeDesc busy;
        busy.kind = "label";
        busy.role = Role::Text;
        busy.text = "editor.settings.memory.tidying"_k;
        ui.leaf("tidyRunning", busy);
        form.mark("mem:tidy:running", "tidyRunning");
        return;
    }
    if (!model.tidy_report()) return;
    const MemoryTidyReport rep = *model.tidy_report();
    ui.open("tidy", stack());
    const bool changed = rep.ok && rep.result.value("changed", false);
    if (!rep.ok) {
        form.note("tidyError", Text("editor.settings.memory.tidyFailed"_k, Json{{"0", rep.error}}), true);
        form.mark("mem:tidy:error", "tidyError");
    } else {
        const Text head = rep.dryRun ? Text("editor.settings.memory.preview"_k) : "editor.settings.memory.tidied"_k;
        form.warning("tidySummary", literal_text(word(ui, head) + " " + rep.result.value("summary", std::string())));
        form.mark("mem:tidy:summary", "tidySummary");
        std::vector<toolui::VectorModel::Item>& items = state.tidyLines.items;
        if (state.tidyLinesReport != model.report_serial() || state.tidyLinesLanguage != ui.strings().generation()) {
            state.tidyLinesReport = model.report_serial();
            state.tidyLinesLanguage = ui.strings().generation();
            items.clear();
            for (const Text& line : memory_tidy_lines(rep.result))
                items.push_back({std::to_string(items.size()), ui.strings().resolve(line), std::nullopt});
            state.tidyLines.changed();
        }
        // All of them, before Apply is offered: a list that scrolls and declares only the rows in sight.
        if (!items.empty()) {
            ListProps list_props;
            list_props.name = "editor.settings.memory.preview"_k;
            list_props.model = &state.tidyLines;
            list_props.multiple = false;
            list_props.typeToFind = false;
            list_props.layout.height = ui.theme().size(Size::Control) * float(std::min(items.size(), kListRows));
            list_props.layout.shrink = 0.0f;
            (void)toolui::list(ui, "tidyLines", list_props);
            form.mark("mem:tidy:lines", "tidyLines");
        }
        const std::string modelNote = rep.result.value("modelNote", std::string());
        if (!modelNote.empty())
            form.note("modelNote", toolui::Text("editor.settings_memory.say.model"_k, Json{{"modelNote", modelNote}}));
        if (rep.dryRun && model.tidy_preview_stale()) {
            form.note("tidyStale", "editor.settings.memory.stale"_k, true);
            form.mark("mem:tidy:stale", "tidyStale");
        } else if (rep.dryRun && !changed) {
            form.note("tidyNothing", "editor.settings.memory.nothing"_k);
        } else if (rep.dryRun && rep.useModel) {
            form.note("tidyAgain", "editor.settings.memory.answerDiffers"_k);
        }
        const std::string backup = rep.dryRun ? std::string() : rep.result.value("backup", std::string());
        if (!backup.empty()) form.note("backup", literal_text(filled(ui, "editor.settings.memory.backup"_k, backup)));
    }
    ui.open("buttons", line());
    if (changed && rep.dryRun && !model.tidy_preview_stale() &&
        small_button(form, "apply", "mem:tidy:apply", "editor.settings.memory.apply"_k, ButtonStyle::Primary,
                     "editor.settings.memory.applyTip"_k))
        model.start_tidy(false, rep.useModel);
    if (small_button(form, "dismiss", "mem:tidy:dismiss", "editor.settings.memory.dismiss"_k)) model.dismiss_tidy();
    ui.close();
    ui.close();
}

}  // namespace

void declare_memory_page(SettingsForm& form, AiMemoryModel* model, MemoryPageState& state, long long nowEpoch) {
    Ui& ui = form.ui;
    form.note("intro", "editor.settings.memory.intro"_k);
    if (model && ui.now() - state.checkedAt >= kLookAtFileEvery) {
        state.checkedAt = ui.now();
        if (!model->tidy_running() && model->changed_on_disk()) model->refresh_aside();
    }
    const bool open = model != nullptr;
    const bool busy = open && model->tidy_running();
    const Text whyNot = !open ? Text("editor.settings.memory.noProject"_k) : "editor.settings.memory.busy"_k;

    form.row("memory.tidy", [&] {
        ui.open("tidyLine", line());
        const bool can = open && !busy && model->tidy_available();
        if (small_button(form, "tidy", "mem:tidy", "editor.settings.memory.tidy"_k, ButtonStyle::Plain,
                         "editor.settings.memory.tidyTip"_k, can, whyNot))
            model->start_tidy(true, state.tidyModel);
        CheckboxProps ask;
        ask.name = "editor.settings.memory.askModel"_k;
        ask.tooltip = "editor.settings.memory.askModelTip"_k;
        ask.value = state.tidyModel ? CheckState::On : CheckState::Off;
        ask.enabled = can;
        ask.reason = whyNot;
        const CheckResult checked = checkbox(ui, "model", ask);
        form.mark("mem:tidy:model", "model");
        if (checked.changed) state.tidyModel = checked.checked;
        ui.close();
    });
    if (open) declare_tidy(form, *model, state);

    form.block("memory.add", [&] {
        kind_field(form, "addKind", "mem:add:kind", state.addKind);
        ui.open("addLine", line());
        TextFieldProps field;
        field.name = "editor.settings.memory.addText"_k;
        field.placeholder = "editor.settings.memory.addText"_k;
        field.value = state.addText;
        field.maxLength = ai::kMemoryMaxTextBytes;
        field.reset = state.addReset;
        field.enabled = open && !busy;
        field.reason = whyNot;
        field.layout = panel_filling();
        const TextFieldResult typed = text_field(ui, "text", field);
        form.mark("mem:add:text", "text");
        if (open && !busy) state.addText = typed.value;
        const Text problem = state.addText.empty() ? Text() : memory_text_problem(state.addText);
        const bool can = open && !busy && !state.addText.empty() && problem.empty();
        const bool pressed = small_button(form, "add", "mem:add", "editor.settings.memory.add"_k, ButtonStyle::Plain,
                                          {}, can, !open || busy ? whyNot : Text("editor.settings.memory.typeFirst"_k));
        if ((pressed || typed.submitted) && can && model->add(state.addKind, state.addText)) {
            state.addText.clear();
            ++state.addReset;
        }
        ui.close();
        if (!problem.empty()) {
            form.note("addProblem", problem, true);
            form.mark("mem:add:problem", "addProblem");
        } else if (memory_has_private(state.addText)) {
            form.note("addPrivate", "editor.settings.memory.private"_k);
        }
    });

    form.block("memory.entries", [&] {
        ui.open("bar", line());
        TextFieldProps search;
        search.name = "editor.settings.memory.search"_k;
        search.placeholder = "editor.settings.memory.search"_k;
        search.value = state.search;
        search.search = true;
        search.reportsEdits = false;
        search.layout = panel_filling();
        const TextFieldResult typed = text_field(ui, "search", search);
        form.mark("mem:search", "search");
        state.search = typed.value;
        if (small_button(form, "refresh", "mem:refresh", "editor.settings.memory.refresh"_k, ButtonStyle::Plain, {},
                         open && !busy, whyNot))
            model->refresh_aside();
        const bool undo = open && !busy && model->can_undo();
        const Text what = open && model->can_undo()
                              ? Text("editor.settings.memory.undoTip"_k, Json{{"0", model->undo_label()}})
                              : Text();
        if (small_button(form, "undo", "mem:undo", "editor.settings.memory.undo"_k, ButtonStyle::Plain, what, undo,
                         !open || busy ? whyNot : Text("editor.settings.memory.nothingUndo"_k)))
            model->undo();
        ui.close();
        if (!open) {
            form.note("noProject", "editor.settings.memory.noProject"_k);
            return;
        }
        if (!model->error().empty()) {
            form.note("error", model->error(), true);
            form.mark("mem:error", "error");
        } else if (!model->notice().empty()) {
            form.note("notice", model->notice());
            form.mark("mem:notice", "notice");
        }

        state.rows.line = ui.theme().size(Size::Control);
        make_rows(*model, state);
        const bool nothing = state.rows.rows.empty() || state.rows.rows.front().kind == MemoryRows::Kind::RemovedHeader;
        if (nothing) {
            const Text empty = model->revision() == 0     ? Text("editor.settings.memory.reading"_k)
                               : model->unreadable()      ? Text("editor.settings.memory.unreadable"_k)
                               : model->entries().empty() ? Text("editor.settings.memory.empty"_k)
                                                          : "editor.settings.memory.noMatch"_k;
            form.note("empty", empty);
            form.mark("mem:empty", "empty");
        }
        if (state.rows.rows.empty()) return;
        const std::string listId = ui.child_id("list");
        ListProps list_props;
        list_props.name = "editor.settings.memory.entries"_k;
        list_props.model = &state.rows;
        list_props.selection = &state.selection;
        list_props.multiple = false;
        list_props.typeToFind = false;
        list_props.layout.height = state.rows.line * float(kListRows);
        list_props.layout.shrink = 0.0f;
        list_props.content = [&](Ui&, const RowInfo& info) {
            declare_row(form, *model, state, listId, info, nowEpoch);
        };
        const std::string before = state.selection.cursor;
        const ListResult result = toolui::list(ui, "list", list_props);
        form.mark("mem:list", "list");
        // Another row picked: what was asked about the one before is over.
        if (state.selection.cursor != before && state.selection.cursor != "e:" + state.confirmDelete)
            state.confirmDelete.clear();
        if (result.activated && result.activated->starts_with("e:") && !busy)
            if (const ai::MemoryEntry* e = model->find(result.activated->substr(2))) start_edit(state, *e);
        declare_detail(form, *model, state, listId);
    });
}

}  // namespace fa::editor
