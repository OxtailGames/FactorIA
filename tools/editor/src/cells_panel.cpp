// The Cells section of the Inspector (the level's row, a StreamedWorld or anything in a loaded cell) and the cell grid in
// the viewport: editing a streamed world (docs/BIG_WORLDS_STREAMING.md, "Editing a streamed world"). The model is
// cell_edit.h; this file is the UI. Edit mode only: Play streams by distance, and the cells the user loaded come back at
// Stop.
//
// The section lists the cells nearest the camera (and every loaded one) with their state (not loaded, loaded, unsaved),
// loads the cells around the camera or one picked cell, unloads (a cell with unsaved changes asks first), selects a
// cell's root entity and saves. "Around the view" is around what the viewport's free camera is looking at when it is on
// (editor_camera_ui.cpp), else around the game's camera.
#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstdio>
#include <format>
#include <functional>

#include "editor_internal.h"
#include "fa/scene/components.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/layout.h"
#include "inspector_drawers.h"
#include "tool_parts.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr std::size_t kMaxRows = 200;  // cells listed (and drawn in the viewport) at most
constexpr std::size_t kRowsInSight = 10;

std::string cell_widget(const char* what, const CellRow& r) {
    return std::string("cells:") + what + ":" + CellsModel::key_of(r);
}

ImU32 state_color(const CellRow& r, int alpha) {
    if (r.dirty) return IM_COL32(255, 160, 40, alpha);
    if (r.loaded) return IM_COL32(80, 220, 120, alpha);
    return IM_COL32(150, 150, 150, alpha);
}

}  // namespace

const Json& cells_strings() {
    static const Json table = Json::parse(R"json({"editor": {"cells": {
        "about": "Edit a streamed world cell by cell and save each one to its own file. Edit mode only",
        "playing": "The game is running: it streams the cells by distance. Stop it to edit cells (the ones you had loaded come back).",
        "indexError": "The streamed world's index cannot be read: {error}",
        "none": "This scene has no StreamedWorld. Add one (its `world` names a *.world.json) or cut a scene into cells with world.split_cells (docs/BIG_WORLDS_STREAMING.md, \"Editing a streamed world\").",
        "noneRereadTip": "Look for the scene's StreamedWorld and read its index again.",
        "header": "{path}: {dimension}, cells of {size} m, {count} in the index.",
        "dim2": "2D (cells on x and y)",
        "dim3": "3D (cells on x and z)",
        "counts": "Nothing streams here: only the cells you load are in the scene. {loaded} loaded, {dirty} with unsaved changes.",
        "countsTip": "Edit mode never loads a cell by distance. Play streams them as the game does and Stop puts the ones you loaded back.",
        "radius": "Cells out",
        "radiusTip": "How far around the camera 'Load around the view' goes, in cells (0 = the cell under the camera). The editor loads at most 64 cells at a time and 256 in all.",
        "around": "Load around the view",
        "aroundTip": "Load, as editable entities, the cells whose area is within that many cells of the camera, nearest first.",
        "follow": "Follow the view",
        "followTip": "While the free camera is on, load around it each time it stops. Cells stay loaded until you unload them.",
        "unloadClean": "Unload clean",
        "unloadCleanTip": "Unload every loaded cell that has no unsaved changes. The ones with changes stay.",
        "save": "Save cells",
        "saveTip": "Write each cell with unsaved changes to its own file (and the index when a cell was added or its height bounds grew). An entity whose position is now in another cell moves to that cell's file. Save in the toolbar does this too.",
        "saveClean": "No cell has unsaved changes.",
        "grid": "Show the grid",
        "gridTip": "Draw the cells in the viewport while this section is in sight: green loaded, orange with unsaved changes, grey not loaded.",
        "reread": "Read the index again",
        "rereadTip": "Read the index file again (a tool such as world.split_cells changed it). Loaded cells stay loaded.",
        "indexChanged": "The index has changes that are not written yet.",
        "list": "Cells",
        "listTip": "Enter or a double click loads a cell, or selects the root of a loaded one. Delete unloads it.",
        "empty": "The index lists no cell.",
        "noView": "There is no camera to take the view from.",
        "colCell": "Cell",
        "colState": "State",
        "colDistance": "Distance",
        "distance": "{m} m",
        "unsaved": "unsaved",
        "unsavedNew": "unsaved (new)",
        "rootGone": " (root deleted: Save writes it empty)",
        "loaded": {"one": "loaded, {count} entity", "other": "loaded, {count} entities"},
        "notLoaded": "not loaded",
        "load": "Load",
        "loadTip": "Load this cell as editable entities under its root entity.",
        "unload": "Unload",
        "unloadTip": "Remove this cell's entities from the scene. A cell with unsaved changes asks first.",
        "select": "Select",
        "selectTip": "Select this cell's root entity: the Hierarchy and the Inspector show it, and the grid marks it.",
        "selectGone": "The root entity of this cell was deleted, so there is nothing to select. Undo brings it back; Save writes the cell empty.",
        "askTitle": "Unsaved cell",
        "askMessage": "Cell {i},{j} has unsaved changes.",
        "askSave": "Save and unload",
        "askDiscard": "Discard changes and unload",
        "askCancel": "Cancel"
    }}})json");
    return table;
}

std::string CellsModel::state_text(const CellRow& r) const {
    if (!strings) return {};
    if (r.dirty) {
        std::string s = strings->resolve(r.inIndex ? "editor.cells.unsaved"_k : "editor.cells.unsavedNew"_k);
        if (r.rootGone) s += strings->resolve("editor.cells.rootGone"_k);
        return s;
    }
    if (r.loaded) return strings->resolve(toolui::Text("editor.cells.loaded"_k, Json{{"count", r.entities}}));
    return strings->resolve("editor.cells.notLoaded"_k);
}

std::optional<std::size_t> CellsModel::index_of(std::string_view rowKey) const {
    for (std::size_t i = 0; i < count(); ++i)
        if (key_of((*rows)[i]) == rowKey) return i;
    return std::nullopt;
}

std::string CellsModel::text(std::size_t row) const {
    const CellRow& r = (*rows)[row];
    return std::to_string(r.i) + "," + std::to_string(r.j);
}

std::string CellsModel::cell(std::size_t row, std::string_view column) const {
    const CellRow& r = (*rows)[row];
    if (column == "cell") return text(row);
    if (column == "state") return state_text(r);
    if (column == "distance" && strings)
        return strings->resolve(toolui::Text("editor.cells.distance"_k, Json{{"m", std::llround(r.distance)}}));
    return {};
}

bool Editor::cells_fits(Entity e) {
    if (!engine_ || e.is_null() || !world().alive(e)) return false;
    if (world().has<StreamedWorld>(e) || world().info(e).streamedCell) return true;
    std::int32_t i = 0, j = 0;
    return cells_.has_index() && cells_.cell_of_entity(world(), e, i, j);
}

// The camera's position on the world's plane, in absolute metres: what "around the view" means. The free camera's pivot (what it
// looks at) when it is on. Else the renderer's main camera when there is
// one (its eye is in the engine's local space, so the floating origin is added back), else the first Camera entity.
bool Editor::cells_view_point(double& a, double& b) {
    if (!engine_ || !cells_.has_index()) return false;
    DVec3 abs{0, 0, 0};
    bool have = false;
    if (viewCam_.free && play_ == PlayState::Edit) {
        abs = viewCam_.camera.pivot;
        have = true;
    } else if (Renderer* r = engine_->renderer(); r && r->initialized() && r->target_width() > 0) {
        Vec3 eye, forward;
        r->view_screen_ray(Vec2{float(r->target_width()) * 0.5f, float(r->target_height()) * 0.5f}, eye, forward);
        abs = world().origin() + DVec3{double(eye.x), double(eye.y), double(eye.z)};
        have = true;
    }
    if (!have) {
        world().each<Camera>([&](Entity e, Camera&) {
            if (!have) {
                abs = world().absolute_position(e);
                have = true;
            }
        });
    }
    if (!have) return false;
    cells_.plane_of(abs, a, b);
    return true;
}

void Editor::cells_refresh_rows() {
    double a = 0, b = 0;
    if (!cells_view_point(a, b)) {
        if (!cellsUi_.rows.empty()) ++cellsUi_.model.changes;
        cellsUi_.rows.clear();
        cellsUi_.rowsKey = INT64_MIN;
        return;
    }
    std::int64_t vi = 0, vj = 0;
    cells_.index().cell_of(a, b, vi, vj);
    // The list is rebuilt only when it can differ: another cell under the camera, a cell loaded or unloaded, a mark changed, or an edit.
    std::int64_t key = vi * 1000003 + vj;
    key = key * 31 + cells_.loaded_count();
    key = key * 31 + cells_.dirty_count();
    key = key * 31 + std::int64_t(cells_.index().cells.size());
    key = key * 31 + std::int64_t(world().entity_count());
    key = key * 31 + (cells_.any_dirty() ? 1 : 0);
    if (key == cellsUi_.rowsKey) return;
    cellsUi_.rowsKey = key;
    cellsUi_.rows = cells_.rows(world(), a, b, kMaxRows);
    ++cellsUi_.model.changes;
}

bool Editor::cells_load_around_view(std::string* message) {
    double a = 0, b = 0;
    if (!cells_view_point(a, b)) {
        if (message) *message = "There is no camera to take the view from: load a cell from the list.";
        return false;
    }
    const double radius = double(std::clamp(cellsUi_.radiusCells, 0, 8)) * cells_.index().cellSize;
    int loaded = 0, left = 0;
    std::string err;
    const bool ok = cells_.load_around(world(), a, b, radius, CellEdit::kMaxAround, &loaded, &left, &err);
    std::string text = "Loaded " + std::to_string(loaded) + " cell" + (loaded == 1 ? "" : "s") + " around the camera";
    if (left > 0)
        text += "; " + std::to_string(left) + " more in range (the editor loads at most " +
                std::to_string(CellEdit::kMaxAround) + " at a time)";
    if (!ok) text += ". " + err;
    if (message) *message = text;
    cells_.note_edit(world());
    cellsUi_.rowsKey = INT64_MIN;
    if (!cells_.warnings().empty()) notify(cells_.warnings(), 1);
    return ok;
}

bool Editor::cells_save(bool only, std::int32_t i, std::int32_t j) {
    if (play_ != PlayState::Edit) {
        notify("Stop the game before saving cells (play-mode changes are temporary).", 1);
        return false;
    }
    fx_preview_stop();
    timeline_unpose();  // the cell files take the entities' own values, not a timeline preview's
    tod_unpose();       // nor a Time of day preview's
    const CellSaveReport rep = cells_.save(world(), only, i, j);
    cellsUi_.rowsKey = INT64_MIN;
    if (!rep.ok) {
        cellsUi_.status = "Save failed: " + rep.error;
        notify(cellsUi_.status, 2);
        return false;
    }
    if (rep.moved > 0)
        notify(std::to_string(rep.moved) + " entit" + (rep.moved == 1 ? "y" : "ies") +
               " moved to the cell of their position (the cell files and the index say so now).");
    for (const std::string& note : rep.notes)
        notify(note, 1);  // e.g. the index on disk was unreadable and was overwritten
    if (!rep.written.empty()) {
        cellsUi_.status = "Saved " + std::to_string(rep.written.size()) + " cell file" +
                          (rep.written.size() == 1 ? "" : "s") + (rep.indexWritten ? " and the index" : "") + ".";
        notify(cellsUi_.status);
    }
    return true;
}

void Editor::cells_inspector_lines(Entity e, std::string& line, std::string& warning) {
    line.clear();
    warning.clear();
    std::int32_t i = 0, j = 0;
    if (!cells_.cell_of_entity(world(), e, i, j)) return;
    const bool isRoot = world().info(e).streamedCell;
    line = std::format("{} {},{}{}", isRoot ? "Cell root of" : "Cell", i, j,
                       cells_.is_dirty(i, j) ? " (unsaved changes)" : "");
    std::int32_t ti = 0, tj = 0;
    if (!isRoot && cells_.destination_of(world(), e, ti, tj) && (ti != i || tj != j))
        warning = std::format("Its position is in cell {},{}: Save moves it there.", ti, tj);
}

void Editor::declare_cells_section(toolui::Ui& ui, InspectorHost& host, const std::string& entity) {
    if (!engine_) return;
    CellsUi& u = cellsUi_;
    u.shownFor = entity;
    const auto named = [&](std::string_view name, const std::string& node, bool enabled = true) {
        host.named(std::string(name), node, enabled);
    };

    toolui::SectionProps head;
    head.name = "editor.panel.cells"_k;
    head.tooltip = "editor.cells.about"_k;
    head.open = u.sectionOpen;
    named("cells:section", ui.child_id("fold") + "/header");
    const toolui::SectionResult section = toolui::section_begin(ui, "fold", head);
    if (section.changed) {
        u.sectionOpen = section.open;
        ui.invalidate();
    }
    if (!section.open) {
        toolui::section_end(ui, section);
        return;
    }

    const auto press = [&](const char* key, const char* name, const toolui::Text& label, const toolui::Text& tip,
                           bool enabled = true, const toolui::Text& reason = {}) {
        toolui::ButtonProps p;
        p.name = label;
        p.tooltip = tip;
        p.enabled = enabled;
        p.reason = reason;
        named(name, ui.child_id(key), enabled);
        return toolui::button(ui, key, p).clicked;
    };
    enum class Act { None, Load, Unload, Select, Around, UnloadClean, Reread, Save };
    Act act = Act::None;
    CellRow picked;  // the row of a Load, an Unload or a Select

    if (play_ != PlayState::Edit) {
        panel_note(ui, "playing", "editor.cells.playing"_k);
    } else if (!cells_.has_index()) {
        if (cells_.error().empty())
            panel_note(ui, "none", "editor.cells.none"_k);
        else
            panel_note(ui, "error", toolui::Text("editor.cells.indexError"_k, Json{{"error", cells_.error()}}), true);
        if (press("reread", "cells:reread", "editor.cells.reread"_k, "editor.cells.noneRereadTip"_k)) act = Act::Reread;
    } else {
        cells_refresh_rows();
        const WorldIndex& idx = cells_.index();
        panel_note(ui, "header",
                   toolui::Text("editor.cells.header"_k,
                                Json{{"path", cells_.index_path()},
                                     {"dimension", ui.strings().resolve(idx.dimension == WorldDimension::D3
                                                                            ? "editor.cells.dim3"_k
                                                                            : "editor.cells.dim2"_k)},
                                     {"size", std::format("{:.4g}", idx.cellSize)},
                                     {"count", idx.cells.size()}}));
        panel_note(ui, "counts",
                   toolui::Text("editor.cells.counts"_k,
                                Json{{"loaded", cells_.loaded_count()}, {"dirty", cells_.dirty_count()}}));

        tool_row(ui, "radiusrow", "editor.cells.radius"_k);
        float radius = static_cast<float>(u.radiusCells);
        named("cells:radius", ui.child_id("radius"));
        if (tool_slider(ui, "radius", "editor.cells.radius"_k, radius, 0.0f, 8.0f, 1.0, 0, "editor.cells.radiusTip"_k))
            u.radiusCells = static_cast<int>(std::lround(radius));
        ui.close();

        ui.row("load", panel_wrapping_row());
        if (press("around", "cells:around", "editor.cells.around"_k, "editor.cells.aroundTip"_k)) act = Act::Around;
        if (press("unloadclean", "cells:unloadclean", "editor.cells.unloadClean"_k, "editor.cells.unloadCleanTip"_k))
            act = Act::UnloadClean;
        ui.close();

        ui.row("files", panel_wrapping_row());
        if (press("save", "cells:save", "editor.cells.save"_k, "editor.cells.saveTip"_k, cells_.any_dirty(),
                  "editor.cells.saveClean"_k))
            act = Act::Save;
        if (press("reread", "cells:reread", "editor.cells.reread"_k, "editor.cells.rereadTip"_k)) act = Act::Reread;
        ui.close();

        ui.row("options", panel_wrapping_row());
        named("cells:follow", ui.child_id("follow"));
        tool_check(ui, "follow", "editor.cells.follow"_k, u.follow, "editor.cells.followTip"_k);
        named("cells:grid", ui.child_id("grid"));
        tool_check(ui, "grid", "editor.cells.grid"_k, u.overlay, "editor.cells.gridTip"_k);
        ui.close();

        if (!u.status.empty()) panel_note(ui, "status", toolui::literal_text(u.status));
        if (cells_.index_changed()) panel_note(ui, "changed", "editor.cells.indexChanged"_k, true);

        u.model.rows = &u.rows;
        u.model.strings = &ui.strings();
        u.listId = ui.child_id("list");
        u.listWidth = ui.last_rect(u.listId).w / ui.scale();  // logical units, as the columns are
        const float height = ui.theme().size(toolui::Size::Control);
        toolui::TableProps table;
        table.name = "editor.cells.list"_k;
        table.tooltip = "editor.cells.listTip"_k;
        table.placeholder = idx.cells.empty() ? "editor.cells.empty"_k : "editor.cells.noView"_k;
        table.model = &u.model;
        table.selection = &u.picked;
        table.multiple = false;
        table.panelKeys = true;
        const auto column = [&](const char* key, const toolui::Text& name, float width) {
            toolui::TableColumn c;
            c.key = key;
            c.name = name;
            c.width = width;
            c.minWidth = 24.0f;
            c.sortable = false;
            table.columns.push_back(std::move(c));
        };
        constexpr float kCellWidth = 48.0f, kDistanceWidth = 64.0f, kActionsWidth = 66.0f, kBar = 14.0f;
        const float left = (u.listWidth > 0.0f ? u.listWidth : 300.0f) - kCellWidth - kDistanceWidth - kActionsWidth;
        // (A table keeps the widths it was first given: the state column's is set in its state.)
        const float stateWidth = std::max(56.0f, left - kBar);
        u.table.width["state"] = stateWidth;
        table.state = &u.table;
        column("cell", "editor.cells.colCell"_k, kCellWidth);
        column("state", "editor.cells.colState"_k, stateWidth);
        column("distance", "editor.cells.colDistance"_k, kDistanceWidth);
        column("actions", toolui::literal_text(""), kActionsWidth);
        table.cell = [&](toolui::Ui& in, const toolui::CellInfo& info) {
            const std::optional<std::size_t> at = u.model.index_of(info.key);
            if (info.column != "actions" || !at) {
                toolui::LabelProps label;
                label.text = toolui::literal_text(info.text);
                label.dim = at && !u.rows[*at].loaded && !u.rows[*at].dirty;
                label.bold = info.column == "state" && at && u.rows[*at].dirty;
                label.layout.grow = 1.0f;
                label.layout.minWidth = 0.0f;
                toolui::label(in, "label", label);
                return;
            }
            const CellRow& r = u.rows[*at];
            const auto icon = [&](const char* key, const char* what, toolui::Icon picture, const toolui::Text& name,
                                  const toolui::Text& tip, bool enabled, const toolui::Text& reason) {
                toolui::ButtonProps p;
                p.name = name;
                p.icon = picture;
                p.bare = true;
                p.tooltip = tip;
                p.enabled = enabled;
                p.reason = reason;
                named(cell_widget(what, r), in.child_id(key), enabled);
                return toolui::button(in, key, p).clicked;
            };
            if (!r.loaded) {
                if (icon("load", "load", toolui::Icon::Add, "editor.cells.load"_k, "editor.cells.loadTip"_k, true, {}))
                    act = Act::Load, picked = r;
                return;
            }
            if (icon("unload", "unload", toolui::Icon::Remove, "editor.cells.unload"_k, "editor.cells.unloadTip"_k,
                     true, {}))
                act = Act::Unload, picked = r;
            if (icon("select", "select", toolui::Icon::Select, "editor.cells.select"_k, "editor.cells.selectTip"_k,
                     !r.rootGone, "editor.cells.selectGone"_k))
                act = Act::Select, picked = r;
        };
        table.layout.height =
            height * static_cast<float>(std::clamp<std::size_t>(u.rows.size(), 1, kRowsInSight) + 1) + 4.0f;
        table.layout.shrink = 0.0f;
        named("cells:list", u.listId);
        const toolui::TableResult rows = toolui::table(ui, "list", table);
        if (rows.changed) ui.invalidate();
        // The keys of a row: Enter loads it or selects its root, Delete unloads it.
        if (rows.activated) {
            if (const std::optional<std::size_t> at = u.model.index_of(*rows.activated)) {
                picked = u.rows[*at];
                if (!picked.loaded)
                    act = Act::Load;
                else if (!picked.rootGone)
                    act = Act::Select;
            }
        }
        if (!rows.remove.empty()) {
            if (const std::optional<std::size_t> at = u.model.index_of(rows.remove.front()); at && u.rows[*at].loaded)
                act = Act::Unload, picked = u.rows[*at];
        }
    }

    // The question before a cell with unsaved changes goes.
    std::string answer;
    if (u.ask) {
        toolui::DialogProps props;
        props.title = "editor.cells.askTitle"_k;
        props.message = toolui::Text("editor.cells.askMessage"_k, Json{{"i", u.askI}, {"j", u.askJ}});
        props.buttons = {{"cancel", "editor.cells.askCancel"_k, false, true},
                         {"discard", "editor.cells.askDiscard"_k, false, false, true},
                         {"save", "editor.cells.askSave"_k, true}};
        toolui::DialogResult result = toolui::dialog_begin(ui, "cellsAsk", props);
        toolui::dialog_end(ui, props, result);
        if (result.node != toolui::kNoNode) {
            const auto nodes = ui.nodes();
            for (std::size_t i = std::size_t(result.node); i < nodes.size(); ++i) {
                if (nodes[i].id.ends_with("/buttons/cancel")) named("cells:ask_cancel", std::string(nodes[i].id));
                if (nodes[i].id.ends_with("/buttons/discard")) named("cells:ask_discard", std::string(nodes[i].id));
                if (nodes[i].id.ends_with("/buttons/save")) named("cells:ask_save", std::string(nodes[i].id));
            }
        }
        answer = result.chosen;
    }
    toolui::section_end(ui, section);

    // Done last: everything above was declared from the state it was read from.
    if (!answer.empty()) {
        u.ask = false;
        if (answer == "save" && cells_save(true, u.askI, u.askJ)) {
            std::string err;
            if (!cells_.unload(world(), u.askI, u.askJ, false, &err)) u.status = err;
        } else if (answer == "discard") {
            cells_.unload(world(), u.askI, u.askJ, true, nullptr);
        }
        u.rowsKey = INT64_MIN;
        ui.invalidate();
        return;
    }
    if (act == Act::None) return;
    std::string err;
    switch (act) {
        case Act::Load:
            if (!cells_.load(world(), picked.i, picked.j, &err)) {
                u.status = err;
                notify(err, 2);
            } else if (!cells_.warnings().empty()) {
                notify(cells_.warnings(), 1);
            }
            break;
        case Act::Unload:
            if (picked.dirty) {
                u.askI = picked.i;
                u.askJ = picked.j;
                u.ask = true;
            } else if (!cells_.unload(world(), picked.i, picked.j, false, &err)) {
                u.status = err;
            }
            break;
        case Act::Select:
            select_id("cell_" + CellsModel::key_of(picked));
            u.focusI = picked.i;
            u.focusJ = picked.j;
            u.hasFocus = true;
            break;
        case Act::Around:
            cells_load_around_view(&err);
            u.status = err;
            break;
        case Act::UnloadClean: {
            const int n = cells_.unload_clean(world());
            u.status = "Unloaded " + std::to_string(n) + " cell" + (n == 1 ? "" : "s") + " without changes.";
            break;
        }
        case Act::Reread: cells_.refresh(world(), true); break;
        case Act::Save: cells_save(false, 0, 0); break;
        case Act::None: break;
    }
    u.rowsKey = INT64_MIN;
    ui.invalidate();
    wake_in(0.0, "inspector");
}

// Every frame: whether the section is in sight (the grid is drawn while it is), and when it must be built again.
void Editor::update_cells_section() {
    if (!engine_) return;
    CellsUi& u = cellsUi_;
    bool inSight = u.sectionOpen && u.shownFor && showInspector_ && shell_ && shell_->shown("inspector");
    if (inSight) {
        if (u.shownFor->empty()) {
            inSight = level_selected();
        } else {
            inSight =
                selection_peek().size() == 1 && selection_peek().primary() == *u.shownFor && cells_fits(selected());
        }
    }
    if (inSight != u.inSight) {
        u.inSight = inSight;
        wake_in(0.0, "cells");  // the grid comes or goes
    }
    if (!inSight) {
        u.ask = false;
        return;
    }
    if (play_ == PlayState::Edit && cells_.has_index()) cells_refresh_rows();
    std::size_t shown = 0;
    const auto mix = [&shown](std::size_t value) { shown ^= value + 0x9E3779B9u + (shown << 6) + (shown >> 2); };
    mix(static_cast<std::size_t>(u.model.changes));
    mix(static_cast<std::size_t>(play_));
    mix(static_cast<std::size_t>((cells_.has_index() ? 1 : 0) | (cells_.index_changed() ? 2 : 0) |
                                 (cells_.any_dirty() ? 4 : 0) | (u.ask ? 8 : 0)));
    mix(std::hash<std::string>{}(cells_.error()));
    mix(std::hash<std::string>{}(u.status));
    mix(static_cast<std::size_t>(files_revision()));
    if (!u.listId.empty())
        mix(std::hash<float>{}(shell_->ui().last_rect(u.listId).w / shell_->ui().scale() - u.listWidth));
    if (shown != u.shown) {
        u.shown = shown;
        shell_->ui().invalidate();
        wake_in(0.0, "inspector");
    }
}

// The cells' areas on the world's plane (XZ for 3D, XY for 2D) in the viewport, in the colours of the list. The areas are absolute: each
// corner goes through World::to_local, so the grid sits on the entities whatever the floating origin is.
void Editor::draw_cells_overlay(ImDrawList* dl, Renderer& r, const std::function<ImVec2(Vec3)>& project) {
    if (!cellsUi_.inSight || !cellsUi_.overlay || play_ != PlayState::Edit || !cells_.has_index()) return;
    cells_refresh_rows();
    if (cellsUi_.rows.empty()) return;
    const WorldIndex& idx = cells_.index();
    const bool d3 = idx.dimension == WorldDimension::D3;
    const float tw = float(r.target_width()), th = float(r.target_height());
    Vec3 eye, forward;
    r.view_screen_ray(Vec2{tw * 0.5f, th * 0.5f}, eye, forward);
    const bool ortho = !view_is_perspective();
    std::int32_t selI = 0, selJ = 0;
    const bool hasSel = !selected().is_null() && cells_.cell_of_entity(world(), selected(), selI, selJ);
    for (const CellRow& row : cellsUi_.rows) {
        const double a0 = idx.originA + double(row.i) * idx.cellSize, b0 = idx.originB + double(row.j) * idx.cellSize;
        const double a1 = a0 + idx.cellSize, b1 = b0 + idx.cellSize;
        double y = 0;
        if (d3)
            if (const WorldCell* c = idx.find(row.i, row.j)) y = c->boundsMin.y;
        const double ca[4] = {a0, a1, a1, a0}, cb[4] = {b0, b0, b1, b1};
        ImVec2 p[4];
        bool front[4];
        for (int k = 0; k < 4; ++k) {
            const Vec3 local = world().to_local(d3 ? DVec3{ca[k], y, cb[k]} : DVec3{ca[k], cb[k], 0.0});
            front[k] = ortho || dot(Vec3{local.x - eye.x, local.y - eye.y, local.z - eye.z}, forward) > 0.05f;
            p[k] = project(local);
        }
        const bool focus = (hasSel && row.i == selI && row.j == selJ) ||
                           (cellsUi_.hasFocus && row.i == cellsUi_.focusI && row.j == cellsUi_.focusJ);
        const float thick = focus ? 3.0f : (row.loaded ? 2.0f : 1.0f);
        if ((front[0] && front[1] && front[2] && front[3]) && (row.loaded || row.dirty))
            dl->AddConvexPolyFilled(p, 4, state_color(row, 28));
        for (int k = 0; k < 4; ++k)
            if (front[k] && front[(k + 1) % 4])
                dl->AddLine(p[k], p[(k + 1) % 4], state_color(row, row.loaded ? 230 : 110), thick);
        if (front[0] && front[1] && front[2] && front[3] && (row.loaded || focus)) {
            const ImVec2 c((p[0].x + p[2].x) * 0.5f, (p[0].y + p[2].y) * 0.5f);
            char label[48];
            std::snprintf(label, sizeof label, "%d,%d%s", row.i, row.j, row.dirty ? " *" : "");
            dl->AddText(c, state_color(row, 255), label);
        }
    }
}

}  // namespace fa::editor
