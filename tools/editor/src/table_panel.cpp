#include "table_panel.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <optional>

#include "fa/core/types.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/tabs.h"
#include "fa/toolui/widgets/text.h"
#include "inspector_drawers.h"
#include "inspector_model.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;
using toolui::Ui;

namespace {

constexpr float kSide = 190.0f;          // the height of the details under the grid, logical units
constexpr std::size_t kShownText = 200;  // of a cell: no more is laid out
constexpr std::size_t kErrorLines = 6;   // of the entries a refusal names

toolui::Layout wrapping_row() {
    toolui::Layout layout;
    layout.direction = toolui::Direction::Row;
    layout.wrap = true;
    layout.align = toolui::Align::Center;
    layout.gap = toolui::Space::X6;
    layout.shrink = 0.0f;
    return layout;
}

toolui::Layout column_of(toolui::Space gap = toolui::Space::X6) {
    toolui::Layout layout;
    layout.direction = toolui::Direction::Column;
    layout.gap = gap;
    layout.shrink = 0.0f;
    return layout;
}

toolui::Layout filling() {
    toolui::Layout layout;
    layout.grow = 1.0f;
    layout.minWidth = layout.minHeight = 0.0f;
    return layout;
}

void text_line(Ui& ui, std::string_view key, const Text& text, bool bad = false, bool wrap = true) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.name = text;
    desc.text = text;
    desc.look.tabular = true;
    desc.look.wrap = wrap;
    desc.decor.ink = bad ? toolui::ColorRole::Danger : toolui::ColorRole::TextDim;
    desc.layout.shrink = wrap ? 0.0f : 1.0f;
    ui.leaf(key, desc);
}

// At most `bytes` of `text`, cut between characters.
std::string clipped(const std::string& text, std::size_t bytes = kShownText) {
    if (text.size() <= bytes) return text;
    std::size_t end = bytes;
    while (end > 0 && (static_cast<unsigned char>(text[end]) & 0xc0) == 0x80) --end;
    return text.substr(0, end) + "...";
}

float width_of(TableColumnType type) {
    switch (type) {
        case TableColumnType::Id: return 120.0f;
        case TableColumnType::Text: return 180.0f;
        case TableColumnType::Int:
        case TableColumnType::Number: return 90.0f;
        case TableColumnType::Bool: return 60.0f;
        case TableColumnType::Enum: return 110.0f;
        case TableColumnType::Color: return 130.0f;
        case TableColumnType::Asset: return 200.0f;
        case TableColumnType::Row: return 140.0f;
        case TableColumnType::List: return 160.0f;
        case TableColumnType::Computed: return 110.0f;
    }
    return 110.0f;
}

// A line for one entry of an error's `data` list (a reference, a cell, a use): the fields that say where it is.
std::string describe_entry(const Json& e) {
    if (e.is_string()) return e.get<std::string>();
    if (!e.is_object()) return e.dump();
    std::string out;
    for (const char* key : {"file", "table", "row", "column", "pointer", "why"}) {
        const auto it = e.find(key);
        if (it == e.end() || it->is_null()) continue;
        if (!out.empty()) out += ' ';
        out += it->is_string() ? it->get<std::string>() : it->dump();
    }
    return out.empty() ? e.dump() : out;
}

Color color_of(const Json& value) {
    float rgba[4] = {1.0f, 1.0f, 1.0f, 1.0f};
    if (value.is_string() && !table_color_to_rgba(value.get<std::string>(), rgba))
        rgba[0] = rgba[1] = rgba[2] = rgba[3] = 1.0f;
    return Color{rgba[0], rgba[1], rgba[2], rgba[3]};
}

// What a drag of the pointer makes of a number: `distance` logical units from where it was.
Json dragged_number(const TableValueSpec& spec, const Json& from, float distance, bool fine) {
    const bool isInt = spec.type == TableColumnType::Int;
    const double start = from.is_number() ? from.get<double>() : 0.0;
    const double lo = spec.min ? *spec.min : -1e15, hi = spec.max ? *spec.max : 1e15;
    double speed = isInt ? 0.2 : std::max(0.01, std::fabs(start) * 0.01);
    if (spec.min && spec.max) speed = std::max((hi - lo) / 300.0, isInt ? 0.1 : 0.001);
    if (fine) speed *= 0.1;
    const double value = std::clamp(start + double(distance) * speed, lo, hi);
    if (isInt) return static_cast<std::int64_t>(std::llround(std::clamp(value, -9e15, 9e15)));
    // Six significant digits: what the cell shows is what is written.
    const std::string shown = std::format("{:.6g}", value);
    return std::clamp(std::strtod(shown.c_str(), nullptr), lo, hi);
}

toolui::DropOption option(const std::string& key, Text name) {
    toolui::DropOption o;
    o.key = key;
    o.name = std::move(name);
    return o;
}

toolui::menus::Item menu_item(const std::string& label, const std::string& key) {
    toolui::menus::Item item;
    item.label = label;
    item.key = key;
    return item;
}

bool button_of(Ui& ui, std::string_view key, const Text& name, const Text& tip = {}, bool enabled = true,
               const Text& reason = {}, toolui::ButtonStyle style = toolui::ButtonStyle::Plain, bool bare = false,
               std::optional<toolui::Icon> icon = std::nullopt) {
    toolui::ButtonProps props;
    props.name = name;
    props.tooltip = tip;
    props.enabled = enabled;
    props.reason = reason;
    props.style = style;
    props.bare = bare;
    props.icon = icon;
    return toolui::button(ui, key, props).clicked;
}

}  // namespace

// --------------------------------------------------------------------------------------------- the model, as a grid --

class TableRows : public toolui::TableModel {
public:
    void show(std::shared_ptr<editor::TableModel> model, std::uint64_t generation, std::uint64_t marks) {
        model_ = std::move(model);
        generation_ = generation;
        marks_ = marks;
    }
    const editor::TableModel* model() const { return model_.get(); }
    int doc_row(std::size_t i) const {
        return model_ && model_->loaded() && i < model_->view().size() ? model_->view()[i] : -1;
    }

    std::size_t count() const override { return model_ && model_->loaded() ? model_->view().size() : 0; }
    std::string key(std::size_t i) const override {
        const int r = doc_row(i);
        return r < 0 ? std::string() : model_->doc().rows[std::size_t(r)].id;
    }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        if (!model_ || !model_->loaded()) return std::nullopt;
        const int r = model_->doc().row_index(key);
        if (r < 0) return std::nullopt;
        const int p = model_->view_position(r);
        return p < 0 ? std::nullopt : std::optional<std::size_t>(std::size_t(p));
    }
    std::string text(std::size_t i) const override { return key(i); }
    std::string tip(std::size_t i) const override {
        const int r = doc_row(i);
        if (r < 0 || !model_->row_has_problem(r)) return {};
        std::string out;
        for (int c = 0; c < model_->columns() && out.size() < 600; ++c)
            for (const TableMark& m : model_->marks(r, c)) {
                if (!out.empty()) out += '\n';
                out += model_->doc().columns[std::size_t(c)].name + ": " + m.message;
                if (!m.hint.empty()) out += " " + m.hint;
            }
        return out;
    }
    std::string cell(std::size_t i, std::string_view column) const override {
        const int r = doc_row(i), c = model_ ? model_->column_index(column) : -1;
        return r < 0 || c < 0 ? std::string() : model_->cell_text(r, c);
    }
    bool can_edit(std::size_t i, std::string_view column) const override {
        if (!editable_ || doc_row(i) < 0) return false;
        const int c = model_->column_index(column);
        if (c < 0) return false;
        const TableColumnType type = model_->doc().columns[std::size_t(c)].spec.type;
        return type == TableColumnType::Id || type == TableColumnType::Text || type == TableColumnType::Int ||
               type == TableColumnType::Number;
    }
    bool scrubs(std::size_t i, std::string_view column) const override {
        if (!editable_ || doc_row(i) < 0) return false;
        const int c = model_->column_index(column);
        if (c < 0) return false;
        const TableColumnType type = model_->doc().columns[std::size_t(c)].spec.type;
        return type == TableColumnType::Int || type == TableColumnType::Number;
    }
    std::uint64_t revision() const override {
        if (!model_) return 0;
        return (generation_ * 1000003u + model_->view_revision()) * 1000003u + marks_;
    }
    void set_editable(bool on) { editable_ = on; }

private:
    std::shared_ptr<editor::TableModel> model_;
    std::uint64_t generation_ = 0, marks_ = 0;
    bool editable_ = true;
};

// -------------------------------------------------------------------------------------------------------- the panel --

TablePanel::TablePanel() : rows_(std::make_unique<TableRows>()) {}
TablePanel::~TablePanel() = default;

std::string TablePanel::once(const char* key) { return std::string("tbl:") + key + ":" + std::to_string(++presses_); }

void TablePanel::opened() {
    selection_.clear();
    selection_.column.clear();
    selection_.anchorColumn.clear();
    state_ = {};
    filterText_.clear();
    reveal_.clear();
    columnsOf_ = ~std::uint64_t{0};
    give_up();
}

void TablePanel::give_up() {
    close_pop();
    error_ = {};
    note_ = {};
    errorData_ = Json();
    forceCommand_.clear();
    forceArgs_ = Json();
    drag_ = {};
}

void TablePanel::show_error(const std::string& error, const Json& data) {
    error_ = error.empty() ? toolui::Text() : toolui::literal_text(clipped(error, 2000));  // the engine's
    errorData_ = data;
    note_ = {};
    forceCommand_.clear();
    forceArgs_ = Json();
}

void TablePanel::open(Pop pop, std::string anchor, const std::string& row, const std::string& column) {
    pop_ = pop;
    popAnchor_ = std::move(anchor);
    popRow_ = row;
    popColumn_ = column;
    popFresh_ = true;
}

void TablePanel::close_pop() {
    pop_ = Pop::None;
    popRow_.clear();
    popColumn_.clear();
    listValue_ = listFrom_ = columnFrom_ = Json();
    choicesOf_.clear();
}

bool TablePanel::cell_of(const TableModel& model, const std::string& id, const std::string& column, int& row,
                         int& col) const {
    if (!model.loaded()) return false;
    row = model.doc().row_index(id);
    col = model.column_index(column);
    return row >= 0 && col >= 0;
}

void TablePanel::select_cell(Ui& ui, const std::string& id, const std::string& column) {
    selection_.select(id);
    selection_.column = selection_.anchorColumn = column;
    reveal_ = id;
    toGrid_ = true;
    ui.invalidate();
}

void TablePanel::sync_picks(const TableHost& host) {
    TableModel& m = *host.model;
    if (!m.loaded()) return;
    std::vector<int> picked;
    picked.reserve(selection_.size());
    for (const std::string& key : selection_.keys) {
        const int r = m.doc().row_index(key);
        if (r >= 0) picked.push_back(r);
    }
    int first = m.column_index(selection_.anchorColumn), last = m.column_index(selection_.column);
    if (first < 0) first = last;
    if (last < 0) last = first;
    if (first > last) std::swap(first, last);
    m.set_picks(picked, selection_.cursor.empty() ? -1 : m.doc().row_index(selection_.cursor), first, last);
}

std::vector<std::string> TablePanel::selected_ids(const TableModel& model) const {
    std::vector<std::string> ids;
    for (int r : model.target_rows()) ids.push_back(model.doc().rows[std::size_t(r)].id);
    return ids;
}

bool TablePanel::run(const TableHost& host, const std::string& key, const std::string& command, const Json& args) {
    ran_ = true;
    error_ = {};
    note_ = {};
    errorData_ = Json();
    forceCommand_.clear();
    forceArgs_ = Json();
    if (!host.edit) return false;
    const TableEditResult result = host.edit(key, command, args);
    if (result.ok) return true;
    if (!result.error.empty()) error_ = toolui::literal_text(clipped(result.error, 2000));
    errorData_ = result.data;
    // A removal that other rows refer to can be repeated with `force` (data.check then lists the references). A column
    // that a computed column of the same table reads cannot be removed at all: the table would be invalid.
    bool sameTableUse = false;
    if (errorData_.is_object() && errorData_.contains("uses") && errorData_["uses"].is_array() && host.model &&
        host.model->loaded())
        for (const Json& use : errorData_["uses"])
            if (use.is_object() && use.contains("table") && use["table"].is_string() &&
                use["table"].get<std::string>() == host.model->doc().name)
                sameTableUse = true;
    if ((command == "data.remove" || command == "data.remove_column") && errorData_.is_object() && !sameTableUse &&
        (errorData_.contains("references") || errorData_.contains("uses")) && !args.contains("force")) {
        forceCommand_ = command;
        forceArgs_ = args;
        forceArgs_["force"] = true;
    }
    return false;
}

// ------------------------------------------------------------------------------------------------------------ edits --

void TablePanel::set_cell(const TableHost& host, int row, int column, const Json& value) {
    TableModel& m = *host.model;
    const std::string id = m.doc().rows[std::size_t(row)].id, name = m.doc().columns[std::size_t(column)].name;
    const Json args = m.set_args(row, column, value);
    // Shown at once; the file is read again behind it.
    m.overlay_cell(row, column, value);
    if (!run(host, once(("cell:" + id + ":" + name).c_str()), "data.set", args)) {
        const int r = m.doc().row_index(id), c = m.column_index(name);
        if (r >= 0 && c >= 0) m.overlay_cell(r, c, m.cell_value(r, c));
    }
}

void TablePanel::type_cell(const TableHost& host, int row, int column, const std::string& text) {
    TableModel& m = *host.model;
    const TableColumn& col = m.doc().columns[std::size_t(column)];
    auto value = table_parse_cell(col, text);
    if (!value.ok()) {
        error_ = toolui::Text("editor.table_panel.say.rowColumnError"_k,
                              Json{{"row", m.doc().rows[std::size_t(row)].id},
                                   {"column", col.name},
                                   {"error", clipped(value.error().to_string(), 1800)}});
        return;
    }
    if (table_value_text(*value) == m.cell_text(row, column)) return;
    set_cell(host, row, column, *value);
}

void TablePanel::rename_row(const TableHost& host, const std::string& from, const std::string& to) {
    if (to.empty() || to == from) return;
    if (!run(host, once("rename"), "data.rename_row", host.model->rename_args(from, to))) return;
    selection_.select(to);
    reveal_ = to;
    note_ = toolui::Text("editor.table_panel.say.renamedRow"_k, Json{{"from", from}, {"to", to}});
}

void TablePanel::paste(const TableHost& host, const std::string& text) {
    TableModel& m = *host.model;
    if (!m.loaded() || !host.canEdit) return;
    sync_picks(host);
    int first = m.column_index(selection_.anchorColumn), last = m.column_index(selection_.column);
    if (first < 0) first = last;
    if (last < 0) last = first;
    if (first > last) std::swap(first, last);
    auto cells = table_plan_paste(m.doc(), m.view(), m.selected_rows(), first, last, text);
    if (!cells.ok()) {
        error_ = toolui::Text("editor.table_panel.say.pasteError"_k,
                              Json{{"error", clipped(cells.error().to_string(), 1900)}});
        return;
    }
    const std::size_t count = cells->size();
    const std::string table = m.doc().file.empty() ? m.doc().name : m.doc().file;
    if (run(host, once("paste"), "data.set", Json::object({{"table", table}, {"cells", std::move(*cells)}})))
        note_ = toolui::Text("editor.table_panel.say.pastedCells"_k, Json{{"count", count}});
}

void TablePanel::remove_rows(const TableHost& host) {
    TableModel& m = *host.model;
    if (!m.loaded()) return;
    sync_picks(host);
    const std::vector<std::string> ids = selected_ids(m);
    if (ids.empty()) return;
    if (run(host, once("remove"), "data.remove", m.remove_ids_args(ids, false))) {
        selection_.clear();
        note_ = toolui::Text("editor.table_panel.say.removedRows"_k, Json{{"count", ids.size()}});
    }
}

// Delete on the selection: the cells lose their value; on the id column alone the rows are removed.
void TablePanel::clear_cells(const TableHost& host) {
    TableModel& m = *host.model;
    if (!m.loaded() || !host.canEdit) return;
    sync_picks(host);
    const int id = 0;
    const int first = m.column_index(selection_.anchorColumn), last = m.column_index(selection_.column);
    if ((first == id || first < 0) && last == id) {
        remove_rows(host);
        return;
    }
    Json cells = Json::array();
    for (const TableCellRef& c : m.selected_cells()) {
        const TableColumn& col = m.doc().columns[std::size_t(c.column)];
        if (col.spec.type == TableColumnType::Computed || col.spec.type == TableColumnType::Id) continue;
        cells.push_back(Json::object(
            {{"row", m.doc().rows[std::size_t(c.row)].id}, {"column", col.name}, {"value", Json(nullptr)}}));
        if (cells.size() > kTableMaxPasteCells) {
            error_ = toolui::Text("editor.table_panel.say.clearMoreThanCellsAreSelected"_k,
                                  Json{{"kTableMaxPasteCells", kTableMaxPasteCells}});
            return;
        }
    }
    if (cells.empty()) return;
    const std::size_t count = cells.size();
    const std::string table = m.doc().file.empty() ? m.doc().name : m.doc().file;
    if (run(host, once("clear"), "data.set", Json::object({{"table", table}, {"cells", std::move(cells)}})))
        note_ = toolui::Text("editor.table_panel.say.clearedCells"_k, Json{{"count", count}});
}

void TablePanel::add_row(Ui& ui, const TableHost& host) {
    TableModel& m = *host.model;
    if (!m.loaded()) return;
    sync_picks(host);
    Json row = m.required_template();
    const std::string id = m.suggest_row_id("new_row");
    row[m.doc().columns[0].name] = id;
    const int at = m.primary_row();
    const std::string after = at >= 0 ? m.doc().rows[std::size_t(at)].id : std::string();
    if (!run(host, once("add"), "data.add", m.new_row_args(row, after))) return;
    selection_.select(id);
    reveal_ = id;
    note_ = toolui::Text("editor.table_panel.say.addedRow"_k, Json{{"id", id}});
    ui.invalidate();
}

void TablePanel::scrub(Ui& ui, const TableHost& host, const toolui::TableScrub& drag) {
    TableModel& m = *host.model;
    int row = -1, col = -1;
    if (!host.canEdit || !cell_of(m, drag.key, drag.column, row, col)) return;
    if (drag_.on && (drag_.row != drag.key || drag_.column != drag.column || drag_.generation != host.generation))
        end_drag(host);  // another cell, or the file was read again
    if (!drag_.on)
        drag_ = {.on = true,
                 .told = true,
                 .row = drag.key,
                 .column = drag.column,
                 .generation = host.generation,
                 .from = m.cell_value(row, col)};
    drag_.told = true;
    const TableValueSpec& spec = m.doc().columns[std::size_t(col)].spec;
    const Json value = dragged_number(spec, drag_.from.is_null() ? Json(0) : drag_.from, drag.distance, drag.fine);
    if (drag.phase == toolui::TableScrub::Phase::Move) {
        m.overlay_cell(row, col, value);
        ui.invalidate();
        return;
    }
    const bool write =
        drag.phase == toolui::TableScrub::Phase::End && table_value_text(value) != table_value_text(drag_.from);
    end_drag(host);
    if (write) set_cell(host, row, col, value);
    ui.invalidate();
}

void TablePanel::end_drag(const TableHost& host) {
    const Drag drag = std::exchange(drag_, {});
    int row = -1, col = -1;
    // After a reading the model shows the file already.
    if (drag.on && host.model && host.model->loaded() && drag.generation == host.generation &&
        cell_of(*host.model, drag.row, drag.column, row, col))
        host.model->overlay_cell(row, col, drag.from);
}

void TablePanel::run_later(Ui& ui) {
    const std::vector<std::function<void()>> acts = std::exchange(later_, {});
    const std::function<void()> rename = std::exchange(rename_, nullptr);
    if (acts.empty() && !rename) return;
    // An edit that fails is the last one: the next would take its message away.
    const toolui::Text before = std::exchange(error_, {});
    ran_ = false;
    for (const std::function<void()>& act : acts)
        if (error_.empty()) act();
    if (rename && error_.empty()) rename();
    if (!ran_ && error_.empty()) error_ = before;  // nothing was tried: the message stays
    ui.invalidate();
}

// ------------------------------------------------------------------------------------------------------- the widgets --

void TablePanel::declare(Ui& ui, const TableHost& host) {
    nodes_.clear();
    lists_.clear();
    menu_.clear();
    later_.clear();
    rename_ = nullptr;
    drag_.told = false;
    rootId_ = ui.child_id("table");
    if (host.path != path_) {
        path_ = host.path;
        opened();
    }
    // What is being typed in a cell belongs to this file: another one drops it.
    const std::string outer(ui.edit_target());
    ui.edit_target(host.path);
    rows_->show(host.model, host.generation, host.marksRevision);
    rows_->set_editable(host.canEdit);

    toolui::NodeDesc root;
    root.kind = "tablePanel";
    root.role = toolui::Role::Group;
    root.name = "editor.panel.table"_k;
    root.layout = filling();
    root.layout.gap = toolui::Space::X4;
    root.layout.padding(toolui::Space::X6);
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;  // a press on a button leaves the keys on the grid
    if ((wantsFocus_ || toGrid_) && !gridId_.empty() && ui.find(gridId_)) {
        ui.set_focus(gridId_);
        wantsFocus_ = toGrid_ = false;
    }
    ui.open("table", root);
    const std::string& focus = ui.focus();
    focused_ = focus == rootId_ ||
               (focus.size() > rootId_.size() && focus.starts_with(rootId_) && focus[rootId_.size()] == '/');

    if (!host.hasProject) {
        text_line(ui, "no-project", "editor.table.noProject"_k);
    } else if (!host.canEdit) {
        close_pop();
        text_line(ui, "running", "editor.table.gameRuns"_k);
    } else {
        const bool loaded = host.model && host.model->loaded();
        declare_toolbar(ui, host);
        if (loaded) declare_filters(ui, host);
        declare_error(ui, host);
        if (host.path.empty()) {
            text_line(ui, "help", "editor.table.help"_k);
        } else if (!host.loadError.empty()) {
            text_line(ui, "unreadable", "editor.table.unreadable"_k, true);
            text_line(ui, "load-error", literal_text(host.loadError), true);
            if (host.model) {
                std::size_t n = 0;
                for (const TableIssue& issue : host.model->load_issues()) {
                    if (n >= kErrorLines) break;
                    text_line(ui, "issue" + std::to_string(n++), literal_text(table_issue_text(issue)), true);
                }
            }
            text_line(ui, "unreadable-help", "editor.table.unreadableHelp"_k);
        } else if (!loaded) {
            text_line(ui, "reading", "editor.table.reading"_k);
        } else {
            if (!host.checkNote.empty()) text_line(ui, "check", literal_text(host.checkNote), true);
            if (details_) {
                const Rect last = ui.last_rect(rootId_);
                const float height = last.h > 0.0f ? last.h / ui.scale() : 600.0f;
                toolui::SplitterProps split;
                split.name = "editor.table.split"_k;
                split.direction = toolui::Direction::Column;
                split.size = std::max(96.0f, height - kSide - 90.0f);
                split.min = 72.0f;
                split.minOther = 64.0f;
                split.layout = filling();
                toolui::splitter(ui, "split", split, [&] { declare_grid(ui, host); }, [&] { declare_side(ui, host); });
            } else {
                // The same ids as under the splitter: the grid keeps the keyboard, the scroll and the columns' widths.
                toolui::NodeDesc half;
                half.layout = filling();
                ui.open("split", half);
                ui.open("first", half);
                declare_grid(ui, host);
                ui.close();
                ui.close();
            }
        }
        declare_popups(ui, host);
    }
    run_later(ui);
    if (drag_.on && !drag_.told) {  // its row left the screen, or the game runs
        end_drag(host);
        ui.invalidate();
    }
    ui.close();
    ui.edit_target(outer);
}

void TablePanel::declare_toolbar(Ui& ui, const TableHost& host) {
    ui.row("toolbar", wrapping_row());
    TableModel* m = host.model.get();
    const bool loaded = m && m->loaded() && host.loadError.empty();
    if (host.files && filesRevision_ != host.filesRevision) {
        fileOptions_.clear();
        for (const std::string& f : *host.files) fileOptions_.push_back(option(f, literal_text(f)));
        filesRevision_ = host.filesRevision;
    }
    toolui::DropDownProps which;
    which.name = "editor.table.open"_k;
    which.options = fileOptions_;
    which.revision = filesRevision_;
    which.value = host.path;
    which.tooltip = fileOptions_.empty() ? "editor.table.noTables"_k : "editor.table.openTip"_k;
    which.layout.width = 220.0f;
    const std::string openId = ui.child_id("open");
    node("tbl:file", openId);
    lists_.emplace_back("tbl:file:", openId + ".list");
    const toolui::DropDownResult picked = toolui::drop_down(ui, "open", which);
    if (picked.changed && picked.value != host.path && host.open)
        later([&host, value = picked.value] { host.open(value); });

    const bool ready = loaded && !host.reading;
    const bool any = !selection_.keys.empty();
    const Text waiting = loaded ? Text("editor.table.stillReading"_k) : Text("editor.table.help"_k);
    const bool has = static_cast<bool>(host.hasCommand);
    auto have = [&](const char* command) { return has && host.hasCommand(command); };
    node("tbl:add", ui.child_id("add"));
    if (button_of(ui, "add", "editor.table.addRow"_k, "editor.table.addRowTip"_k, ready && have("data.add"), waiting))
        later([this, &ui, &host] { add_row(ui, host); });
    node("tbl:remove", ui.child_id("remove"));
    if (button_of(ui, "remove", "editor.table.remove"_k, "editor.table.removeTip"_k,
                  ready && any && have("data.remove"), ready ? Text("editor.table.selectRows"_k) : waiting,
                  toolui::ButtonStyle::Danger))
        later([this, &host] { remove_rows(host); });
    node("tbl:rename", ui.child_id("rename"));
    if (button_of(ui, "rename", "editor.table.rename"_k, "editor.table.renameTip"_k,
                  ready && any && have("data.rename_row"), ready ? Text("editor.table.selectRow"_k) : waiting)) {
        const std::string anchor = ui.child_id("rename");
        renameTo_ = selection_.cursor;
        open(Pop::Rename, anchor, selection_.cursor);
    }
    node("tbl:bulk", ui.child_id("bulk"));
    if (button_of(ui, "bulk", "editor.table.bulk"_k, "editor.table.bulkTip"_k, ready && any && have("data.set"),
                  ready ? Text("editor.table.selectRows"_k) : waiting)) {
        bulkSeen_.clear();
        open(Pop::Bulk, ui.child_id("bulk"));
    }
    node("tbl:csv", ui.child_id("csv"));
    if (button_of(ui, "csv", "editor.table.csv"_k, "editor.table.csvTip"_k, ready, waiting)) {
        if (csvPath_.empty() && loaded) {
            std::string file = host.path;
            if (file.ends_with(kTableSuffix)) file.resize(file.size() - std::string_view(kTableSuffix).size());
            csvPath_ = file + ".csv";
        }
        open(Pop::Csv, ui.child_id("csv"));
    }
    ui.close();
}

void TablePanel::declare_filters(Ui& ui, const TableHost& host) {
    TableModel& m = *host.model;
    ui.row("filters", wrapping_row());
    toolui::TextFieldProps search;
    search.name = "editor.table.filter"_k;
    search.placeholder = "editor.table.filter"_k;
    search.tooltip = "editor.table.filterTip"_k;
    search.search = true;
    search.value = filterText_;
    search.layout.width = 200.0f;
    node("tbl:filter", ui.child_id("filter"));
    const toolui::TextFieldResult typed = toolui::text_field(ui, "filter", search);
    if (typed.value != filterText_) {
        filterText_ = typed.value;
        later([&m, text = filterText_] {
            TableFilter f = m.filter();
            f.text = text;
            m.set_filter(std::move(f));
        });
    } else if (m.filter().text != filterText_) {
        TableFilter f = m.filter();
        f.text = filterText_;
        m.set_filter(std::move(f));
    }
    toolui::CheckboxProps problems;
    problems.name = "editor.table.problemsOnly"_k;
    problems.tooltip = "editor.table.problemsOnlyTip"_k;
    problems.value = m.filter().problemsOnly ? toolui::CheckState::On : toolui::CheckState::Off;
    node("tbl:problems", ui.child_id("problems"));
    if (const toolui::CheckResult r = toolui::checkbox(ui, "problems", problems); r.changed)
        later([&m, on = r.checked] {
            TableFilter f = m.filter();
            f.problemsOnly = on;
            m.set_filter(std::move(f));
        });
    if (!m.filter().empty() || !m.sort().empty()) {
        node("tbl:resetview", ui.child_id("reset"));
        if (button_of(ui, "reset", "editor.table.resetView"_k, "editor.table.resetViewTip"_k))
            later([this, &m] {
                filterText_.clear();
                m.set_filter({});
                m.set_sort({});
            });
    }
    toolui::CheckboxProps details;
    details.name = "editor.table.details"_k;
    details.tooltip = "editor.table.detailsTip"_k;
    details.value = details_ ? toolui::CheckState::On : toolui::CheckState::Off;
    node("tbl:details", ui.child_id("details"));
    if (const toolui::CheckResult r = toolui::checkbox(ui, "details", details); r.changed) details_ = r.checked;
    ui.close();

    const Text status("editor.table.status"_k, Json{{"name", m.doc().name},
                                                    {"rows", m.rows()},
                                                    {"shown", m.view().size()},
                                                    {"selected", selection_.size()},
                                                    {"errors", m.error_count()},
                                                    {"warnings", m.warning_count()}});
    toolui::NodeDesc line;
    line.kind = "label";
    line.role = toolui::Role::Text;
    line.name = status;
    line.text = status;
    line.tooltip = "editor.table.statusTip"_k;
    line.input.hover = true;
    line.look.tabular = true;
    line.decor.ink = toolui::ColorRole::TextDim;
    line.layout.shrink = 0.0f;
    ui.leaf("status", line);
    if (!note_.empty()) text_line(ui, "note", note_);
}

void TablePanel::declare_error(Ui& ui, const TableHost& host) {
    if (error_.empty()) return;
    node("tbl:error", ui.child_id("error"));
    text_line(ui, "error", error_, true);
    std::size_t listed = 0, total = 0;
    for (const char* key : {"references", "uses", "cells", "issues"}) {
        if (!errorData_.is_object()) break;
        const auto list = errorData_.find(key);
        if (list == errorData_.end() || !list->is_array()) continue;
        for (const Json& e : *list) {
            ++total;
            if (listed >= kErrorLines) continue;
            text_line(ui, "entry" + std::to_string(listed++), literal_text(clipped(describe_entry(e))));
        }
    }
    if (total > listed) text_line(ui, "more", Text("editor.table.more"_k, Json{{"count", total - listed}}));
    ui.row("error-actions", wrapping_row());
    if (!forceCommand_.empty()) {
        node("tbl:force", ui.child_id("force"));
        if (button_of(ui, "force", "editor.table.force"_k, "editor.table.forceTip"_k, true, {},
                      toolui::ButtonStyle::Danger))
            later(
                [this, &host, command = forceCommand_, args = forceArgs_] { run(host, once("force"), command, args); });
    }
    node("tbl:error:dismiss", ui.child_id("dismiss"));
    if (button_of(ui, "dismiss", "editor.table.dismiss"_k)) {
        error_ = {};
        errorData_ = Json();
        forceCommand_.clear();
        ui.invalidate();
    }
    ui.close();
}

void TablePanel::declare_grid(Ui& ui, const TableHost& host) {
    TableModel& m = *host.model;
    const TableDoc& doc = m.doc();
    ui.column("grid-side", filling());

    std::string sorted;
    for (const TableSortKey& k : m.sort()) sorted += k.column + (k.descending ? "<" : ">");
    const std::uint64_t of = host.generation * 2 + 1;
    if (of != columnsOf_ || sorted != columnsSort_) {
        columnsOf_ = of;
        columnsSort_ = sorted;
        grid_.columns.clear();
        for (const TableColumn& c : doc.columns) {
            toolui::TableColumn col;
            col.key = c.name;
            col.name = literal_text(c.spec.type == TableColumnType::Computed ? "= " + c.name : c.name);
            col.width = width_of(c.spec.type);
            col.minWidth = 40.0f;
            col.sortable = false;  // the model sorts, by several columns
            for (std::size_t i = 0; i < m.sort().size(); ++i) {
                if (m.sort()[i].column != c.name) continue;
                col.sorted = m.sort()[i].descending ? -1 : 1;
                if (m.sort().size() > 1) col.mark = std::to_string(i + 1);
            }
            std::string tip = ui.strings().resolve(
                Text(c.required ? "editor.table.headerRequired"_k : "editor.table.headerType"_k,
                     Json{{"name", c.name}, {"type", std::string(table_column_type_name(c.spec.type))}}));
            if (!c.doc.empty()) tip += "\n" + c.doc;
            if (!c.expr.empty()) tip += "\n= " + c.expr;
            tip += "\n" + ui.strings().resolve("editor.table.headerHelp"_k);
            col.tooltip = literal_text(std::move(tip));
            grid_.columns.push_back(std::move(col));
        }
    }
    grid_.name = "editor.table.grid"_k;
    grid_.model = rows_.get();
    grid_.state = &state_;
    grid_.selection = &selection_;
    grid_.frozen = 1;
    grid_.cells = true;
    grid_.edit = true;
    grid_.renamable = host.canEdit;
    grid_.panelKeys = true;
    grid_.layout = filling();
    grid_.cell = [this, &host](Ui& inCell, const toolui::CellInfo& cell) { declare_cell(inCell, host, cell); };
    gridId_ = ui.child_id("grid");
    if (!reveal_.empty() && rows_->index_of(reveal_)) {
        ui.reveal(gridId_, reveal_);  // the table below takes it in this build
        reveal_.clear();
    }
    const toolui::TableResult result = toolui::table(ui, "grid", grid_);
    grid_input(ui, host, result);
    if (m.rows() == 0) {
        node("tbl:norows", ui.child_id("norows"));
        text_line(ui, "norows", "editor.table.noRows"_k);
    } else if (m.view().empty()) {
        node("tbl:nomatch", ui.child_id("nomatch"));
        text_line(ui, "nomatch", "editor.table.noMatch"_k);
    }
    // What the cell of the cursor has to say (a tooltip on a cell would take its clicks).
    int row = -1, col = -1;
    if (cell_of(m, selection_.cursor, selection_.column, row, col)) {
        const TableColumn& c = doc.columns[std::size_t(col)];
        const std::vector<TableMark> marks = m.marks(row, col);
        for (std::size_t i = 0; i < marks.size() && i < 3; ++i)
            text_line(ui, "mark" + std::to_string(i),
                      literal_text(clipped(marks[i].message + " " + marks[i].hint, 400)), marks[i].error);
        if (c.spec.type == TableColumnType::Computed)
            text_line(ui, "computed", Text("editor.table.computed"_k, Json{{"expr", c.expr}}));
        else if (c.localized)
            text_line(ui, "localized", Text("editor.table.localized"_k, Json{{"key", m.localization_key(row, col)}}));
    }
    ui.close();
}

void TablePanel::grid_input(Ui& ui, const TableHost& host, const toolui::TableResult& r) {
    TableModel& m = *host.model;
    if (r.headerClicked) {
        const int c = m.column_index(r.headerClicked->column);
        if (c >= 0 && !m.is_list(c))
            later([&m, name = r.headerClicked->column, add = (r.headerClicked->modifiers & toolui::mods::kShift) != 0] {
                m.toggle_sort(name, add);
            });
    }
    if (r.headerContext && m.column_index(*r.headerContext) >= 0) {
        const int c = m.column_index(*r.headerContext);
        columnText_.clear();
        open(Pop::Column, toolui::table_header_id(gridId_, *r.headerContext, c == 0), {}, *r.headerContext);
        ui.invalidate();
    }
    if (r.layoutChanged && !state_.order.empty()) {
        // A column dragged elsewhere is a move in the file; the id stays first.
        std::vector<std::string> names;
        for (const TableColumn& c : m.doc().columns) names.push_back(c.name);
        std::vector<std::string> order = state_.order;
        state_.order.clear();
        for (std::size_t i = 1; i < order.size() && i < names.size(); ++i) {
            if (order[i] == names[i]) continue;
            // The column that moved is the one whose removal leaves both orders the same.
            const std::string moved =
                i + 1 < order.size() && i < names.size() && order[i + 1] == names[i] ? order[i] : names[i];
            const auto to = std::find(order.begin(), order.end(), moved) - order.begin();
            if (to > 0 && order[0] == names[0]) {
                const std::string table = m.doc().file.empty() ? m.doc().name : m.doc().file;
                later([this, &host, args = Json::object({{"table", table}, {"column", moved}, {"to", int(to)}})] {
                    run(host, once("movecol"), "data.move_column", args);
                });
            }
            break;
        }
    }
    if (r.renamed) {
        const std::string column = r.renamed->column.empty() ? m.doc().columns[0].name : r.renamed->column;
        int row = -1, col = -1;
        if (cell_of(m, r.renamed->key, column, row, col)) {
            if (col == 0)
                rename_ = [this, &host, from = r.renamed->key, to = r.renamed->value] { rename_row(host, from, to); };
            else
                later([this, &host, row, col, text = r.renamed->value] { type_cell(host, row, col, text); });
        }
    }
    if (r.pasted) later([this, &host, text = *r.pasted] { paste(host, text); });
    if (!r.remove.empty()) later([this, &host] { clear_cells(host); });
    if (r.scrub) later([this, &ui, &host, drag = *r.scrub] { scrub(ui, host, drag); });
    if (r.activated) {
        int row = -1, col = -1;
        const std::string column = selection_.column;
        if (!cell_of(m, *r.activated, column, row, col) || !host.canEdit) return;
        const TableColumnType type = m.doc().columns[std::size_t(col)].spec.type;
        const std::string cell = toolui::table_cell_id(gridId_, *r.activated, column, col == 0);
        if (type == TableColumnType::Bool) {
            const Json value = m.cell_value(row, col);
            const bool on = value.is_boolean() && value.get<bool>();
            later([this, &host, row, col, on] { set_cell(host, row, col, Json(!on)); });
        } else if (type == TableColumnType::Enum || type == TableColumnType::Asset || type == TableColumnType::Row) {
            open(Pop::Choice, cell, *r.activated, column);
            ui.invalidate();
        } else if (type == TableColumnType::List) {
            open(Pop::List, cell, *r.activated, column);
            listValue_ = listFrom_ = m.cell_value(row, col);
            if (!listValue_.is_array()) listValue_ = Json::array();
            ui.invalidate();
        }
    }
}

void TablePanel::declare_cell(Ui& ui, const TableHost& host, const toolui::CellInfo& cell) {
    TableModel& m = *host.model;
    const int row = rows_->doc_row(cell.row), col = m.column_index(cell.column);
    if (row < 0 || col < 0) return;
    const TableColumn& column = m.doc().columns[std::size_t(col)];
    const TableMark* mark = m.first_mark(row, col);
    if (mark) {
        toolui::NodeDesc icon;
        icon.kind = "mark";
        icon.role = toolui::Role::Image;
        icon.name = literal_text(clipped(mark->message, 400));
        icon.decor.icon = mark->error ? toolui::Icon::Error : toolui::Icon::Warning;
        icon.decor.ink = mark->error ? toolui::ColorRole::Danger : toolui::ColorRole::TextDim;
        icon.layout.width = icon.layout.height = ui.theme().size(toolui::Size::Box);
        icon.layout.shrink = 0.0f;
        ui.leaf("mark", icon);
    }
    auto words = [&](std::string_view key, const std::string& text, toolui::ColorRole ink) {
        toolui::NodeDesc desc;
        desc.kind = "cellText";
        desc.role = toolui::Role::Text;
        desc.text = literal_text(clipped(text));
        desc.look.tabular = true;
        desc.decor.ink = ink;
        desc.layout.grow = 1.0f;
        desc.layout.minWidth = 0.0f;
        ui.leaf(key, desc);
    };
    const toolui::ColorRole ink = mark && mark->error                             ? toolui::ColorRole::Danger
                                  : column.spec.type == TableColumnType::Computed ? toolui::ColorRole::TextDim
                                                                                  : toolui::ColorRole::Text;
    auto pick = [this, &cell] {
        selection_.select(cell.key);
        selection_.column = selection_.anchorColumn = cell.column;
    };
    if (column.spec.type == TableColumnType::Bool) {
        const Json value = m.cell_value(row, col);
        toolui::CheckboxProps box;
        box.name = literal_text(column.name);
        box.hideName = true;
        box.value = value.is_boolean() && value.get<bool>() ? toolui::CheckState::On : toolui::CheckState::Off;
        box.enabled = host.canEdit;
        if (const toolui::CheckResult r = toolui::checkbox(ui, "check", box); r.changed) {
            pick();
            later([this, &host, row, col, on = r.checked] { set_cell(host, row, col, Json(on)); });
        }
        return;
    }
    if (column.spec.type == TableColumnType::Color) {
        const Json value = m.cell_value(row, col);
        toolui::ColorFieldProps field;
        field.name = literal_text(column.name);
        field.value = color_of(value);
        field.enabled = host.canEdit;
        field.reportsEdits = false;
        field.dropper = host.dropper;
        field.layout.grow = 1.0f;
        field.layout.minWidth = 0.0f;
        const toolui::ColorFieldResult r = toolui::color_field(ui, "color", field);
        if (r.changed || r.committed) {
            pick();
            const float rgba[4] = {r.value.r, r.value.g, r.value.b, r.value.a};
            const bool alpha = (value.is_string() && value.get<std::string>().size() > 7) || r.value.a < 1.0f;
            const Json next = table_rgba_to_color(rgba, alpha);
            if (r.committed)
                later([this, &host, row, col, next] { set_cell(host, row, col, next); });
            else
                m.overlay_cell(row, col, next);
        }
        return;
    }
    if (column.spec.type == TableColumnType::Asset) {
        // A file dragged from the Project panel.
        const std::string id = toolui::table_cell_id(gridId_, cell.key, cell.column, false);
        if (const toolui::DropHover over = ui.drop_target(id); over.data && over.data->kind == "asset") {
            const std::string path = over.data->data.is_string() ? over.data->data.get<std::string>() : std::string();
            if (host.canEdit && asset_file_matches(column.spec.assetType, path)) {
                ui.drop_verdict(toolui::drop_accept());
                if (over.dropped) {
                    pick();
                    later([this, &host, row, col, path] { set_cell(host, row, col, Json(path)); });
                }
            } else {
                ui.drop_verdict(
                    toolui::drop_refuse(Text("editor.table.takesFiles"_k, Json{{"type", column.spec.assetType}})));
            }
        }
    }
    words("text", cell.text, ink);
    if (column.localized && !cell.text.empty()) {
        toolui::NodeDesc tag;
        tag.kind = "tag";
        tag.role = toolui::Role::Text;
        tag.text = literal_text("L");
        tag.decor.ink = toolui::ColorRole::TextDim;
        tag.layout.shrink = 0.0f;
        ui.leaf("localized", tag);
    }
}

void TablePanel::declare_side(Ui& ui, const TableHost& host) {
    TableModel& m = *host.model;
    ui.column("side", filling());
    const std::size_t count = std::size_t(m.error_count() + m.warning_count());
    static const std::string kProblems = "problems", kUsedBy = "usedby";
    std::vector<toolui::TabItem> items(2);
    items[0].key = kProblems;
    items[0].name = Text("editor.table.problems"_k, Json{{"count", count}});
    items[1].key = kUsedBy;
    items[1].name = host.scan == TableHost::Scan::Done && host.usedBy
                        ? Text("editor.table.usedByCount"_k, Json{{"count", host.usedBy->size()}})
                        : Text("editor.table.usedBy"_k);
    toolui::TabsProps tabs;
    tabs.name = "editor.table.details"_k;
    tabs.tabs = items;
    tabs.value = tab_;
    node("tbl:tabs", ui.child_id("tabs"));
    const toolui::TabsResult picked = toolui::tabs(ui, "tabs", tabs);
    if (!picked.value.empty() && picked.value != tab_) {
        tab_ = picked.value;
        ui.invalidate();
    }
    if (tab_ == kProblems) {
        const std::uint64_t seen = (host.generation * 1000003u + host.marksRevision) * 1000003u + m.view_revision();
        if (seen != problemsSeen_) {
            problemsSeen_ = seen;
            problems_ = m.problems();
            problemRows_.items.clear();
            for (std::size_t i = 0; i < problems_.size(); ++i) {
                const TableModel::Problem& p = problems_[i];
                std::string line;
                if (p.row >= 0) {
                    line += "row '" + m.doc().rows[std::size_t(p.row)].id + "'";
                    if (p.column >= 0) line += ", column '" + m.doc().columns[std::size_t(p.column)].name + "'";
                    line += ": ";
                }
                line += p.mark.message;
                if (!p.mark.hint.empty()) line += " " + p.mark.hint;
                if (p.row >= 0 && m.view_position(p.row) < 0)
                    line += " (" + ui.strings().resolve("editor.table.hiddenRow"_k) + ")";
                problemRows_.items.push_back({std::to_string(i), clipped(line, 500),
                                              p.mark.error ? toolui::Icon::Error : toolui::Icon::Warning});
            }
            problemRows_.changed();
            problemSelection_.clear();
        }
        if (!host.checkNote.empty()) text_line(ui, "check", literal_text(host.checkNote), true);
        if (problems_.empty()) {
            text_line(ui, "none", "editor.table.noProblems"_k);
        } else {
            toolui::ListProps list;
            list.name = "editor.table.problemList"_k;
            list.model = &problemRows_;
            list.selection = &problemSelection_;
            list.multiple = false;
            list.layout = filling();
            const std::string listId = ui.child_id("list");
            node("tbl:problem-list", listId);
            const toolui::ListResult r = toolui::list(ui, "list", list);
            if ((r.clicked || r.activated) && !problemSelection_.cursor.empty()) {
                const std::size_t i = std::size_t(std::strtoul(problemSelection_.cursor.c_str(), nullptr, 10));
                if (i < problems_.size() && problems_[i].row >= 0) {
                    const TableModel::Problem& p = problems_[i];
                    const std::string column = m.doc().columns[std::size_t(std::max(p.column, 0))].name;
                    select_cell(ui, m.doc().rows[std::size_t(p.row)].id, column);
                }
            }
        }
    } else {
        if (host.scan == TableHost::Scan::NotAsked && host.scanUsedBy) host.scanUsedBy(false);
        node("tbl:usedby:refresh", ui.child_id("refresh"));
        if (button_of(ui, "refresh", "editor.table.refresh"_k,
                      Text("editor.table.refreshTip"_k, Json{{"path", host.path}}),
                      host.scan != TableHost::Scan::Running, "editor.table.scanning"_k) &&
            host.scanUsedBy)
            later([&host] { host.scanUsedBy(true); });
        if (host.scan == TableHost::Scan::Running || host.scan == TableHost::Scan::NotAsked) {
            text_line(ui, "scanning", "editor.table.scanning"_k);
        } else if (host.scan == TableHost::Scan::Failed) {
            text_line(ui, "failed", "editor.table.scanFailed"_k, true);
        } else if (!host.usedBy || host.usedBy->empty()) {
            text_line(ui, "none", "editor.table.noUse"_k);
        } else {
            if (usedBySeen_ != host.usedByRevision) {
                usedBySeen_ = host.usedByRevision;
                usedByRows_.items.clear();
                for (std::size_t i = 0; i < host.usedBy->size(); ++i)
                    usedByRows_.items.push_back({std::to_string(i), (*host.usedBy)[i], std::nullopt});
                usedByRows_.changed();
                usedBySelection_.clear();
            }
            toolui::ListProps list;
            list.name = "editor.table.usedByList"_k;
            list.model = &usedByRows_;
            list.selection = &usedBySelection_;
            list.layout = filling();
            toolui::list(ui, "used", list);
        }
    }
    ui.close();
}

// ----------------------------------------------------------------------------------------------------------- popups --

void TablePanel::declare_popups(Ui& ui, const TableHost& host) {
    TableModel* m = host.model.get();
    if (pop_ == Pop::None) return;
    // Taken before the popup is built: an entry of it may open another one, which is fresh in the next build.
    fresh_ = std::exchange(popFresh_, false);
    if (!m || !m->loaded() || (!popRow_.empty() && m->doc().row_index(popRow_) < 0) ||
        (!popColumn_.empty() && m->column_index(popColumn_) < 0)) {
        close_pop();  // what it was about is gone
        return;
    }
    const std::string table = m->doc().file.empty() ? m->doc().name : m->doc().file;
    const int column = popColumn_.empty() ? -1 : m->column_index(popColumn_);
    const int row = popRow_.empty() ? -1 : m->doc().row_index(popRow_);
    // The file was read again and holds another value: applying what was typed over the one before would undo it.
    if ((pop_ == Pop::List && m->cell_value(row, column) != listFrom_) ||
        (pop_ == Pop::EditColumn && m->column_json(column) != columnFrom_)) {
        close_pop();
        note_ = toolui::Text("editor.table_panel.say.theFileChangedOpenItAgain"_k);
        ui.invalidate();
        return;
    }
    auto done = [this] {
        close_pop();
        toGrid_ = true;
    };
    auto popover = [&](std::string_view key, const Text& name, float width, auto&& content) {
        toolui::PopoverProps props;
        props.name = name;
        props.anchor = popAnchor_;
        props.layout.width = width;
        const toolui::PopoverResult result = toolui::popover_begin(ui, key, props);
        if (result.node != toolui::kNoNode) content();
        toolui::popover_end(ui, result);
        if (result.closed) done();
    };
    // The keyboard goes to the first field of a popup that opens.
    auto first_field = [&](std::string_view key) {
        if (fresh_) ui.set_focus(ui.child_id(key));
    };
    switch (pop_) {
        case Pop::None: break;
        case Pop::Rename:
            popover("rename-pop", "editor.table.rename"_k, 300.0f, [&] {
                text_line(ui, "title", Text("editor.table.renameTitle"_k, Json{{"id", popRow_}}));
                toolui::TextFieldProps field;
                field.name = "editor.table.newId"_k;
                field.value = renameTo_;
                node("tbl:rename:to", ui.child_id("to"));
                first_field("to");
                const toolui::TextFieldResult r = toolui::text_field(ui, "to", field);
                renameTo_ = r.value;
                node("tbl:rename:apply", ui.child_id("apply"));
                const bool apply =
                    button_of(ui, "apply", "editor.table.renameApply"_k, {}, !renameTo_.empty() && renameTo_ != popRow_,
                              "editor.table.newId"_k, toolui::ButtonStyle::Primary);
                if (apply || (r.submitted && renameTo_ != popRow_)) {
                    rename_ = [this, &host, from = popRow_, to = renameTo_] { rename_row(host, from, to); };
                    done();
                }
            });
            break;
        case Pop::Bulk: popover("bulk-pop", "editor.table.bulk"_k, 300.0f, [&] { declare_bulk(ui, host); }); break;
        case Pop::Csv: popover("csv-pop", "editor.table.csv"_k, 360.0f, [&] { declare_csv(ui, host); }); break;
        case Pop::Column:
            popover("column-pop", Text("editor.table.columnMenu"_k, Json{{"name", popColumn_}}), 240.0f,
                    [&] { declare_column_menu(ui, host, column); });
            break;
        case Pop::RenameColumn:
            popover("renamecol-pop", "editor.table.renameColumn"_k, 300.0f, [&] {
                text_line(ui, "title", Text("editor.table.renameColumnTitle"_k, Json{{"name", popColumn_}}));
                toolui::TextFieldProps field;
                field.name = "editor.table.columnName"_k;
                field.value = columnText_;
                first_field("name");
                const toolui::TextFieldResult r = toolui::text_field(ui, "name", field);
                columnText_ = r.value;
                node("tbl:renamecol:apply", ui.child_id("apply"));
                const bool apply = button_of(ui, "apply", "editor.table.apply"_k, {},
                                             !columnText_.empty() && columnText_ != popColumn_,
                                             "editor.table.columnName"_k, toolui::ButtonStyle::Primary);
                if (apply || (r.submitted && columnText_ != popColumn_ && !columnText_.empty())) {
                    const Json args = Json::object({{"table", table}, {"column", popColumn_}, {"to", columnText_}});
                    later([this, &host, args] { run(host, once("renamecol"), "data.rename_column", args); });
                    done();
                }
            });
            break;
        case Pop::AddColumn:
        case Pop::EditColumn: {
            const bool adding = pop_ == Pop::AddColumn;
            popover(
                "column-json-pop", adding ? Text("editor.table.addColumn"_k) : Text("editor.table.editColumn"_k),
                420.0f, [&] {
                    text_line(ui, "title",
                              adding ? Text("editor.table.newColumnTitle"_k) : Text("editor.table.editColumnTitle"_k));
                    text_line(ui, "help",
                              adding ? Text("editor.table.newColumnHelp"_k,
                                            Json{{"keys",
                                                  "{name, type, min, max, values, assetType, table, of, expr, result, "
                                                  "default, required, unique, localized, doc}"}})
                                     : Text("editor.table.editColumnHelp"_k));
                    toolui::TextEditorProps json;
                    json.name = "editor.table.columnJson"_k;
                    json.lineNumbers = false;
                    json.find = false;
                    json.wrap = true;
                    json.rows = 8;
                    json.maxRows = 16;
                    node("tbl:column:json", ui.child_id("json") + "/view");
                    if (fresh_) ui.set_focus(ui.child_id("json") + "/view");
                    toolui::text_editor(ui, "json", columnEditor_, json);
                    if (!adding) {
                        toolui::CheckboxProps box;
                        box.name = "editor.table.convert"_k;
                        box.tooltip = "editor.table.convertTip"_k;
                        box.value = convert_ ? toolui::CheckState::On : toolui::CheckState::Off;
                        if (const toolui::CheckResult r = toolui::checkbox(ui, "convert", box); r.changed)
                            convert_ = r.checked;
                    }
                    node("tbl:column:apply", ui.child_id("apply"));
                    if (!button_of(ui, "apply", adding ? Text("editor.table.add"_k) : Text("editor.table.apply"_k), {},
                                   true, {}, toolui::ButtonStyle::Primary))
                        return;
                    const std::string what = adding ? "Add column" : "Edit column";
                    const Json parsed = Json::parse(columnEditor_.text(), nullptr, false);
                    if (parsed.is_discarded() || !parsed.is_object()) {
                        error_ = toolui::Text("editor.table_panel.say.theTextIsNotAJson"_k, Json{{"what", what}});
                        ui.invalidate();
                        return;
                    }
                    if (adding) {
                        Json args = Json::object({{"table", table}, {"column", parsed}});
                        if (column >= 0) args["after"] = popColumn_;
                        later([this, &host, args] {
                            if (run(host, once("addcol"), "data.add_column", args)) {
                                close_pop();
                                toGrid_ = true;
                            }
                        });
                        return;
                    }
                    Json after = parsed;
                    after.erase("name");
                    Json before = m->column_json(column);
                    if (before.is_object()) before.erase("name");
                    const Json diff = table_column_edit_spec(before, after);
                    if (!diff.is_object() || diff.empty()) {
                        error_ = toolui::Text("editor.table_panel.say.editColumnNothingChanged"_k);
                        ui.invalidate();
                        return;
                    }
                    const Json args =
                        Json::object({{"table", table}, {"column", popColumn_}, {"spec", diff}, {"convert", convert_}});
                    later([this, &host, args] {
                        if (run(host, once("editcol"), "data.set_column", args)) {
                            close_pop();
                            toGrid_ = true;
                        }
                    });
                });
            break;
        }
        case Pop::RemoveColumn: {
            toolui::DialogProps props;
            props.title = Text("editor.table.removeColumnTitle"_k, Json{{"name", popColumn_}});
            props.message = "editor.table.removeColumnBody"_k;
            toolui::DialogButton remove;
            remove.key = "remove";
            remove.name = "editor.table.removeColumnOk"_k;
            remove.danger = true;
            toolui::DialogButton cancel;
            cancel.key = "cancel";
            cancel.name = "editor.table.cancel"_k;
            cancel.cancel = true;
            props.buttons = {remove, cancel};
            const std::string id = ui.child_id("removecol");
            node("tbl:removecol:confirm", id + "/buttons/remove");
            const toolui::DialogResult r = toolui::dialog(ui, "removecol", props);
            if (r.chosen == "remove") {
                const Json args = Json::object({{"table", table}, {"column", popColumn_}});
                later([this, &host, args] { run(host, once("removecol"), "data.remove_column", args); });
                done();
            } else if (!r.chosen.empty()) {
                done();
            }
            break;
        }
        case Pop::Choice: declare_choice(ui, host, row, column); break;
        case Pop::List:
            popover("list-pop", "editor.table.apply"_k, 340.0f, [&] { declare_list(ui, host, row, column); });
            break;
    }
}

void TablePanel::declare_choice(Ui& ui, const TableHost& host, int row, int column) {
    TableModel& m = *host.model;
    if (row < 0 || column < 0) return close_pop();
    const TableColumn& col = m.doc().columns[std::size_t(column)];
    const std::string current = m.cell_text(row, column);
    auto take = [this, &host, row, column](const Json& value) {
        later([this, &host, row, column, value] { set_cell(host, row, column, value); });
        close_pop();
        toGrid_ = true;
    };
    if (col.spec.type == TableColumnType::Enum) {
        toolui::PopupMenuProps menu;
        menu.name = "editor.table.choose"_k;
        for (const std::string& v : col.spec.values) {
            toolui::menus::Item item = menu_item(v, v);
            item.checked = v == current;
            item.atName = "tbl:rowpick:" + v;
            menu.items.push_back(std::move(item));
        }
        menu_ = menu.items;
        menu.where.anchor = popAnchor_;
        menu.keyboard = true;
        const toolui::MenuResult r = toolui::popup_menu(ui, "choice", menu);
        if (!r.chosen.empty()) {
            take(Json(r.chosen));
        } else if (r.closed) {
            close_pop();
            toGrid_ = true;
        }
        return;
    }
    const bool asset = col.spec.type == TableColumnType::Asset;
    const std::string of = asset ? col.spec.assetType : col.spec.table;
    std::uint64_t revision = 0;
    std::span<const toolui::DropOption> files;
    const std::vector<std::string>* ids = nullptr;
    if (asset && host.assets) files = host.assets(of, true, revision);
    if (!asset && host.rowIds) ids = &host.rowIds(of);
    const std::size_t size = asset ? files.size() : ids ? ids->size() + 1 : 0;
    const std::string stamp = popColumn_ + "|" + std::to_string(revision) + "|" + std::to_string(size);
    if (stamp != choicesOf_) {
        choicesOf_ = stamp;
        ++choicesRevision_;
        choices_.clear();
        choices_.reserve(size);
        auto entry = [&](const std::string& key, Text name) {
            toolui::SearchEntry e;
            e.key = key;
            e.name = std::move(name);
            choices_.push_back(std::move(e));
        };
        if (asset) {
            for (const toolui::DropOption& o : files) entry(o.key, o.name);
        } else {
            entry(std::string(kInspectorNoFile), "editor.table.none"_k);
            if (ids)
                for (const std::string& id : *ids) entry(id, literal_text(id));
        }
    }
    toolui::PopoverProps pop;
    pop.name = asset ? Text("editor.table.chooseFile"_k) : Text("editor.table.chooseRow"_k);
    pop.anchor = popAnchor_;
    pop.layout.width = 320.0f;
    const toolui::PopoverResult result = toolui::popover_begin(ui, "choice-pop", pop);
    std::string chosen;
    if (result.node != toolui::kNoNode) {
        if (choices_.size() <= 1)
            text_line(ui, "empty",
                      asset ? Text("editor.table.noFiles"_k, Json{{"type", of}})
                            : Text("editor.table.noRefRows"_k, Json{{"table", of}}));
        toolui::SearchBoxProps search;
        search.name = asset ? Text("editor.table.searchFiles"_k) : Text("editor.table.searchIds"_k);
        search.placeholder = search.name;
        search.entries = choices_;
        search.revision = choicesRevision_;
        search.inlineResults = true;
        search.visibleRows = 10;
        const std::string id = ui.child_id("search");
        lists_.emplace_back("tbl:rowpick:", id + ".results");
        node("tbl:rowsearch", id);
        if (fresh_) ui.set_focus(id);
        chosen = toolui::search_box(ui, "search", search).chosen;
    }
    toolui::popover_end(ui, result);
    if (!chosen.empty()) {
        take(chosen == kInspectorNoFile ? Json(nullptr) : Json(chosen));
    } else if (result.closed) {
        close_pop();
        toGrid_ = true;
    }
}

void TablePanel::declare_list(Ui& ui, const TableHost& host, int row, int column) {
    TableModel& m = *host.model;
    if (row < 0 || column < 0) return;
    const TableColumn& col = m.doc().columns[std::size_t(column)];
    if (!listValue_.is_array()) listValue_ = Json::array();
    text_line(ui, "title",
              Text("editor.table.listTitle"_k, Json{{"name", col.name},
                                                    {"type", std::string(table_column_type_name(col.item.type))},
                                                    {"count", listValue_.size()}}));
    toolui::Layout area = column_of(toolui::Space::X4);
    area.height = std::min(240.0f, 26.0f * float(listValue_.size()) + 4.0f);
    toolui::ScrollAreaProps scroll;
    scroll.name = "editor.table.apply"_k;
    scroll.layout = area;
    std::optional<std::size_t> remove;
    toolui::scroll_area(ui, "entries", scroll, [&] {
        for (std::size_t i = 0; i < listValue_.size(); ++i) {
            toolui::Layout line = wrapping_row();
            line.wrap = false;
            ui.row("e" + std::to_string(i), line);
            Json& value = listValue_[i];
            const Text name("editor.table.entry"_k, Json{{"number", i + 1}});
            switch (col.item.type) {
                case TableColumnType::Int:
                case TableColumnType::Number: {
                    toolui::NumberFieldProps field;
                    field.name = name;
                    field.value = value.is_number() ? value.get<double>() : 0.0;
                    if (col.item.min) field.min = *col.item.min;
                    if (col.item.max) field.max = *col.item.max;
                    field.decimals = col.item.type == TableColumnType::Int ? 0 : -1;
                    field.layout.grow = 1.0f;
                    field.reportsEdits = false;
                    const toolui::NumberFieldResult r = toolui::number_field(ui, "value", field);
                    if (r.changed || r.committed) {
                        if (col.item.type == TableColumnType::Int)
                            value = static_cast<std::int64_t>(std::llround(std::clamp(r.value, -9e15, 9e15)));
                        else
                            value = r.value;
                    }
                    break;
                }
                case TableColumnType::Bool: {
                    toolui::CheckboxProps box;
                    box.name = name;
                    box.value =
                        value.is_boolean() && value.get<bool>() ? toolui::CheckState::On : toolui::CheckState::Off;
                    box.layout.grow = 1.0f;
                    if (const toolui::CheckResult r = toolui::checkbox(ui, "value", box); r.changed) value = r.checked;
                    break;
                }
                default: {
                    toolui::TextFieldProps field;
                    field.name = name;
                    field.value = value.is_string() ? value.get<std::string>() : table_value_text(value);
                    field.layout.grow = 1.0f;
                    field.layout.minWidth = 0.0f;
                    const toolui::TextFieldResult r = toolui::text_field(ui, "value", field);
                    if (r.changed || r.committed) value = r.value;
                    break;
                }
            }
            if (button_of(ui, "x", "editor.table.removeEntry"_k, {}, true, {}, toolui::ButtonStyle::Plain, true,
                          toolui::Icon::Close))
                remove = i;
            ui.close();
        }
    });
    if (remove) {
        listValue_.erase(listValue_.begin() + std::ptrdiff_t(*remove));
        ui.invalidate();
    }
    if (button_of(ui, "add-entry", "editor.table.addEntry"_k, {}, listValue_.size() < kTableMaxListLength,
                  "editor.table.listFull"_k)) {
        listValue_.push_back(table_zero_value(col.item));
        ui.invalidate();
    }
    ui.row("list-actions", wrapping_row());
    node("tbl:list:apply", ui.child_id("apply"));
    if (button_of(ui, "apply", "editor.table.apply"_k, {}, true, {}, toolui::ButtonStyle::Primary)) {
        later([this, &host, row, column, value = listValue_] { set_cell(host, row, column, value); });
        close_pop();
        toGrid_ = true;
    }
    if (button_of(ui, "cancel", "editor.table.cancel"_k)) {
        close_pop();
        toGrid_ = true;
    }
    ui.close();
}

void TablePanel::declare_column_menu(Ui& ui, const TableHost& host, int column) {
    TableModel& m = *host.model;
    if (column < 0) return;
    const std::string name = popColumn_;
    const bool isId = column == 0;
    const bool list = m.is_list(column);
    const std::string table = m.doc().file.empty() ? m.doc().name : m.doc().file;
    auto close = [this] {
        close_pop();
        toGrid_ = true;
    };
    auto sort_item = [&](const char* key, const Text& text, std::optional<bool> descending) {
        if (!button_of(ui, key, text, {}, !list, {}, toolui::ButtonStyle::Plain, true)) return;
        later([&m, name, descending] {
            std::vector<TableSortKey> keys;
            if (descending) keys.push_back({name, *descending});
            m.set_sort(std::move(keys));
        });
        close();
    };
    sort_item("asc", "editor.table.sortAsc"_k, false);
    sort_item("desc", "editor.table.sortDesc"_k, true);
    sort_item("nosort", "editor.table.sortNone"_k, std::nullopt);
    toolui::TextFieldProps only;
    only.name = "editor.table.onlyValue"_k;
    only.placeholder = "editor.table.onlyValue"_k;
    only.tooltip = "editor.table.onlyValueTip"_k;
    const auto held = m.filter().columns.find(name);
    only.value = held == m.filter().columns.end() ? std::string() : held->second;
    const std::string before = only.value;
    node("tbl:colmenu:filter", ui.child_id("only"));
    const toolui::TextFieldResult typed = toolui::text_field(ui, "only", only);
    if (typed.value != before) {
        TableFilter f = m.filter();
        if (typed.value.empty())
            f.columns.erase(name);
        else
            f.columns[name] = typed.value;
        later([&m, f = std::move(f)] { m.set_filter(f); });
    }
    auto item = [&](const char* key, const Text& text, const char* command, bool allowed, toolui::ButtonStyle style) {
        const bool have = host.hasCommand && host.hasCommand(command);
        node(std::string("tbl:colmenu:") + key, ui.child_id(key));
        return button_of(ui, key, text, {}, have && allowed && !host.reading,
                         !have      ? Text("editor.table.notInBuild"_k, Json{{"command", command}})
                         : !allowed ? Text("editor.table.notForId"_k)
                                    : Text("editor.table.stillReading"_k),
                         style, true);
    };
    auto move = [&](int to) {
        const Json args = Json::object({{"table", table}, {"column", name}, {"to", to}});
        later([this, &host, args] { run(host, once("movecol"), "data.move_column", args); });
        close();
    };
    const std::string anchor = popAnchor_;
    if (item("addcol", "editor.table.addColumn"_k, "data.add_column", true, toolui::ButtonStyle::Plain)) {
        columnEditor_.set_text("{\n  \"name\": \"newColumn\",\n  \"type\": \"number\"\n}");
        open(Pop::AddColumn, anchor, {}, name);
        ui.invalidate();
    }
    if (item("renamecol", "editor.table.renameColumn"_k, "data.rename_column", true, toolui::ButtonStyle::Plain)) {
        columnText_ = name;
        open(Pop::RenameColumn, anchor, {}, name);
        ui.invalidate();
    }
    if (item("editcol", "editor.table.editColumn"_k, "data.set_column", !isId, toolui::ButtonStyle::Plain)) {
        Json spec = m.column_json(column);
        if (spec.is_object()) spec.erase("name");
        columnEditor_.set_text(spec.dump(2));
        convert_ = true;
        open(Pop::EditColumn, anchor, {}, name);
        columnFrom_ = m.column_json(column);
        ui.invalidate();
    }
    if (item("left", "editor.table.moveLeft"_k, "data.move_column", column > 1, toolui::ButtonStyle::Plain))
        move(column - 1);
    if (item("right", "editor.table.moveRight"_k, "data.move_column", !isId && column + 1 < m.columns(),
             toolui::ButtonStyle::Plain))
        move(column + 1);
    if (item("removecol", "editor.table.removeColumn"_k, "data.remove_column", !isId, toolui::ButtonStyle::Danger)) {
        open(Pop::RemoveColumn, anchor, {}, name);
        ui.invalidate();
    }
}

void TablePanel::declare_bulk(Ui& ui, const TableHost& host) {
    TableModel& m = *host.model;
    text_line(ui, "title", "editor.table.bulkTitle"_k);
    std::vector<toolui::DropOption> columns;
    bool held = false;
    for (int c = 1; c < m.columns(); ++c) {
        if (m.is_computed(c)) continue;
        const std::string& name = m.doc().columns[std::size_t(c)].name;
        held = held || name == bulkColumn_;
        columns.push_back(option(name, literal_text(name)));
    }
    if (columns.empty()) {
        text_line(ui, "none", "editor.table.bulkNone"_k);
        return;
    }
    if (!held) bulkColumn_ = columns.front().key;
    toolui::DropDownProps pick;
    pick.name = "editor.table.bulkColumn"_k;
    pick.options = columns;
    pick.revision = std::uint64_t(columns.size());
    pick.value = bulkColumn_;
    const std::string pickId = ui.child_id("column");
    node("tbl:bulk:column", pickId);
    lists_.emplace_back("tbl:bulk:column:", pickId + ".list");
    if (const toolui::DropDownResult r = toolui::drop_down(ui, "column", pick); r.changed) bulkColumn_ = r.value;
    const int c = m.column_index(bulkColumn_);
    const TableColumn& col = m.doc().columns[std::size_t(c)];
    if (bulkSeen_ != bulkColumn_) {
        bulkSeen_ = bulkColumn_;
        bulkValue_ = table_zero_value(col.spec);
        bulkText_ = col.spec.type == TableColumnType::List ? bulkValue_.dump() : table_value_text(bulkValue_);
        bulkClear_ = false;
    }
    if (col.spec.type == TableColumnType::Bool) {
        toolui::CheckboxProps box;
        box.name = "editor.table.bulkValue"_k;
        box.value =
            bulkValue_.is_boolean() && bulkValue_.get<bool>() ? toolui::CheckState::On : toolui::CheckState::Off;
        box.enabled = !bulkClear_;
        node("tbl:bulk:value", ui.child_id("flag"));
        if (const toolui::CheckResult r = toolui::checkbox(ui, "flag", box); r.changed) bulkValue_ = r.checked;
    } else {
        toolui::TextFieldProps field;
        field.name = "editor.table.bulkValue"_k;
        field.value = bulkText_;
        field.enabled = !bulkClear_;
        if (col.spec.type == TableColumnType::List) field.tooltip = "editor.table.bulkList"_k;
        node("tbl:bulk:value", ui.child_id("value"));
        const toolui::TextFieldResult r = toolui::text_field(ui, "value", field);
        bulkText_ = r.value;
    }
    toolui::CheckboxProps clear;
    clear.name = "editor.table.bulkClear"_k;
    clear.tooltip = "editor.table.bulkClearTip"_k;
    clear.value = bulkClear_ ? toolui::CheckState::On : toolui::CheckState::Off;
    if (const toolui::CheckResult r = toolui::checkbox(ui, "clear", clear); r.changed) bulkClear_ = r.checked;
    toolui::ChoiceProps target;
    target.name = "editor.table.bulkTarget"_k;
    toolui::Choice rows, cells;
    rows.key = "rows";
    rows.name = "editor.table.bulkRows"_k;
    cells.key = "cells";
    cells.name = "editor.table.bulkCells"_k;
    target.choices = {rows, cells};
    target.value = bulkCells_ ? "cells" : "rows";
    target.reportsEdits = false;
    if (const toolui::ChoiceResult r = toolui::segmented(ui, "target", target); r.changed)
        bulkCells_ = r.value == "cells";
    const std::size_t count =
        bulkCells_
            ? selection_.size() *
                  std::size_t(std::abs(m.column_index(selection_.column) - m.column_index(selection_.anchorColumn)) + 1)
            : selection_.size();
    node("tbl:bulk:apply", ui.child_id("apply"));
    if (!button_of(ui, "apply", Text("editor.table.bulkApply"_k, Json{{"count", count}}), {}, count > 0,
                   "editor.table.selectRows"_k, toolui::ButtonStyle::Primary))
        return;
    later([this, &host] {
        TableModel& model = *host.model;
        const int at = model.column_index(bulkColumn_);
        if (at < 0) return;
        const TableColumn& into = model.doc().columns[std::size_t(at)];
        Json value = nullptr;
        if (!bulkClear_) {
            if (into.spec.type == TableColumnType::Bool) {
                value = bulkValue_;
            } else if (into.spec.type == TableColumnType::List) {
                const Json parsed = Json::parse(bulkText_, nullptr, false);
                if (parsed.is_discarded() || !parsed.is_array()) {
                    error_ = toolui::Text("editor.table_panel.say.bulkSetTheListMustBe"_k);
                    return;
                }
                value = parsed;
            } else {
                auto parsed = table_parse_cell(into, bulkText_);
                if (!parsed.ok()) {
                    error_ =
                        toolui::Text("editor.table_panel.say.bulkSet"_k, Json{{"error", parsed.error().to_string()}});
                    return;
                }
                value = *parsed;
            }
        }
        sync_picks(host);
        auto args = bulkCells_ ? model.cells_set_args(value) : model.bulk_set_args(bulkColumn_, value);
        if (!args.ok()) {
            error_ = toolui::Text("editor.table_panel.say.bulkSet"_k, Json{{"error", args.error().to_string()}});
            return;
        }
        const std::size_t cellCount = (*args)["cells"].size();
        if (run(host, once("bulk"), "data.set", *args)) {
            note_ = toolui::Text("editor.table_panel.say.setCells"_k, Json{{"count", cellCount}});
            close_pop();
            toGrid_ = true;
        }
    });
}

void TablePanel::declare_csv(Ui& ui, const TableHost& host) {
    TableModel& m = *host.model;
    toolui::TextFieldProps path;
    path.name = "editor.table.csvPath"_k;
    path.tooltip = "editor.table.csvPath"_k;
    path.value = csvPath_;
    node("tbl:csv:path", ui.child_id("path"));
    if (fresh_) ui.set_focus(ui.child_id("path"));
    csvPath_ = toolui::text_field(ui, "path", path).value;
    if (button_of(ui, "browse", "editor.table.browse"_k) && host.pickCsv)
        later([this, &host] {
            if (std::string picked = host.pickCsv(); !picked.empty()) csvPath_ = std::move(picked);
        });
    toolui::ChoiceProps mode;
    mode.name = "editor.table.importMode"_k;
    mode.tooltip = "editor.table.importModeTip"_k;
    toolui::Choice replace, merge;
    replace.key = "replace";
    replace.name = "editor.table.replace"_k;
    merge.key = "merge";
    merge.name = "editor.table.merge"_k;
    mode.choices = {replace, merge};
    mode.value = csvReplace_ ? "replace" : "merge";
    mode.reportsEdits = false;
    node("tbl:csv:mode", ui.child_id("mode"));
    if (const toolui::ChoiceResult r = toolui::segmented(ui, "mode", mode); r.changed) {
        csvReplace_ = r.value == "replace";
        ui.invalidate();
    }
    const std::string table = m.doc().file.empty() ? m.doc().name : m.doc().file;
    ui.row("csv-actions", wrapping_row());
    // Another node for a replacing import: a person alone presses it (agent_ui_person.cpp).
    const std::string_view import = csvReplace_ ? "import-replace" : "import";
    node("tbl:csv:import", ui.child_id(import));
    if (button_of(ui, import, "editor.table.import"_k, "editor.table.importModeTip"_k, !csvPath_.empty(),
                  "editor.table.csvPath"_k, csvReplace_ ? toolui::ButtonStyle::Danger : toolui::ButtonStyle::Plain)) {
        const Json args =
            Json::object({{"table", table}, {"file", csvPath_}, {"mode", csvReplace_ ? "replace" : "merge"}});
        later([this, &host, args, file = csvPath_] {
            if (run(host, once("import"), "data.import_csv", args))
                note_ = toolui::Text("editor.table_panel.say.imported"_k, Json{{"file", file}});
        });
        close_pop();
        toGrid_ = true;
    }
    node("tbl:csv:export", ui.child_id("export"));
    if (button_of(ui, "export", "editor.table.export"_k, "editor.table.exportTip"_k, !csvPath_.empty(),
                  "editor.table.csvPath"_k)) {
        const Json args = Json::object({{"table", table}, {"file", csvPath_}});
        later([this, &host, args, file = csvPath_] {
            if (run(host, once("export"), "data.export_csv", args))
                note_ = toolui::Text("editor.table_panel.say.wrote"_k, Json{{"file", file}});
        });
        close_pop();
        toGrid_ = true;
    }
    ui.close();
}

}  // namespace fa::editor
