#include "tilemap_section.h"

#include <algorithm>
#include <charconv>
#include <format>

#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/layout.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

bool has_logic(const Tilemap& tm) { return !tm.logic.empty() || (tm.rules.is_object() && !tm.rules.empty()); }

// A toggle that is only its icon (the eye and the lock of a layer).
bool icon_toggle(toolui::Ui& ui, std::string_view key, const Text& name, toolui::Icon icon, bool on,
                 const Text& tooltip) {
    toolui::ButtonProps props;
    props.name = name;
    props.icon = icon;
    props.bare = true;
    props.style = toolui::ButtonStyle::Toggle;
    props.on = on;
    props.tooltip = tooltip;
    return toolui::button(ui, key, props).clicked;
}

}  // namespace

void TilemapSection::declare(toolui::Ui& ui, const TilemapHost& host) {
    TilemapUi& t = *host.state;
    toolui::SectionProps head;
    head.name = "editor.tilemap.title"_k;
    head.open = open_;
    tool_mark(ui, host.named, "tm:section", "tool");
    const toolui::SectionResult section = toolui::section_begin(ui, "tool", head);
    if (section.changed) {
        open_ = section.open;
        ui.invalidate();
    }
    t.paletteHover = -1;
    if (section.open) {
        if (host.playing) {
            tool_mark(ui, host.named, "tm:playing", "playing");
            panel_note(ui, "playing", "editor.tilemap.playing"_k);
        } else if (!host.flat) {
            tool_mark(ui, host.named, "tm:notflat", "not-flat");
            panel_note(ui, "not-flat", "editor.tilemap.notFlat"_k, true);
        } else {
            const Tilemap& tm = *host.map;
            tilemap_palette_marks_update(t.paletteMarks, tm);  // parsed once per change, not once per build
            if (listsOf_ != host.id || listsRevision_ != host.revision) {
                listsOf_ = host.id;
                listsRevision_ = host.revision;
                logicNames_ = tilemap_logic_names(tm.rules);
                terrains_.clear();
                const int n = static_cast<int>(std::min<std::size_t>(t.paletteMarks.terrains.size(), kTerrainRows));
                for (int i = 0; i < n; ++i)
                    terrains_.push_back(
                        {std::to_string(i), literal_text(t.paletteMarks.terrains[static_cast<std::size_t>(i)].name)});
            }
            declare_layers(ui, host);
            if (t.editLogic && !has_logic(tm)) t.editLogic = false;
            if (t.locked.count(std::string(host.id)) != 0) {
                tool_mark(ui, host.named, "tm:locked", "locked");
                panel_note(ui, "locked", Text("editor.tilemap.locked"_k, Json{{"name", host.name}}), true);
            }
            declare_modes(ui, host, !terrains_.empty());
            if (t.mode == TilemapMode::Off) {
                panel_note(ui, "off", "editor.tilemap.offHint"_k);
            } else {
                tool_mark(ui, host.named, "tm:armed", "armed");
                panel_note(ui, "armed", "editor.tilemap.armed"_k, false, true, false);
            }
            declare_options(ui, host);
            if (t.editLogic)
                declare_logic(ui, host);
            else
                declare_tile(ui, host);
            if (t.mode == TilemapMode::Stamp || t.mode == TilemapMode::Select) declare_stamp(ui, host);
            declare_info(ui, host);
        }
    }
    toolui::section_end(ui, section);
}

void TilemapSection::declare_layers(toolui::Ui& ui, const TilemapHost& host) {
    TilemapUi& t = *host.state;
    panel_note(ui, "layers-title", "editor.tilemap.layers"_k);
    if (!host.layers) return;
    ui.column("layers", [] {
        toolui::Layout l;
        l.gap = toolui::Space::X2;
        return l;
    }());
    std::string key;
    for (std::size_t i = 0; i < host.layers->size(); ++i) {
        const TilemapLayerRow& layer = (*host.layers)[i];
        key = std::to_string(i);
        ui.row(key, panel_line());
        const bool visible = t.hidden.count(layer.id) == 0;
        if (host.named) host.named("tm:eye:" + key, ui.child_id("eye"));
        if (icon_toggle(ui, "eye", "editor.tilemap.visible"_k, visible ? toolui::Icon::Eye : toolui::Icon::EyeOff,
                        visible, "editor.tilemap.visibleTip"_k)) {
            if (visible)
                t.hidden.insert(layer.id);
            else
                t.hidden.erase(layer.id);
            ui.invalidate();
        }
        const bool locked = t.locked.count(layer.id) != 0;
        if (host.named) host.named("tm:lock:" + key, ui.child_id("lock"));
        if (icon_toggle(ui, "lock", "editor.tilemap.lock"_k, locked ? toolui::Icon::Lock : toolui::Icon::Unlock, locked,
                        "editor.tilemap.lockTip"_k))
            host.setLocked(layer.id, !locked);
        if (host.named) host.named("tm:layer:" + key, ui.child_id("layer"));
        toolui::ButtonProps pick;
        pick.name = literal_text(layer.label);
        pick.style = toolui::ButtonStyle::Toggle;
        pick.on = layer.id == host.id;
        pick.tooltip = "editor.tilemap.layerTip"_k;
        pick.layout = panel_filling();
        if (toolui::button(ui, "layer", pick).clicked && layer.id != host.id) host.selectLayer(layer.id);
        ui.close();
    }
    ui.close();
    const bool logicThere = has_logic(*host.map);
    tool_mark(ui, host.named, "tm:edit", "edit");
    toolui::ChoiceProps edit;
    edit.name = "editor.tilemap.edit"_k;
    edit.choices.push_back({"tiles", "editor.tilemap.tiles"_k, {}, true, {}});
    edit.choices.push_back({"logic",
                            "editor.tilemap.logic"_k,
                            {},
                            logicThere,
                            "editor.tilemap.noLogic"_k,
                            logicThere ? Text("editor.tilemap.logicTip"_k) : Text("editor.tilemap.noLogic"_k)});
    edit.value = t.editLogic && logicThere ? "logic" : "tiles";
    edit.reportsEdits = false;
    const toolui::ChoiceResult r = toolui::segmented(ui, "edit", edit);
    if (host.named) {
        host.named("tm:edit:tiles", ui.child_id("edit") + "/tiles");
        host.named("tm:edit:logic", ui.child_id("edit") + "/logic");
    }
    if (r.changed) host.setLogic(r.value == "logic");
}

void TilemapSection::declare_modes(toolui::Ui& ui, const TilemapHost& host, bool hasTerrains) {
    TilemapUi& t = *host.state;
    ui.row("modes", panel_wrapping_row());
    const auto mode = [&](const char* key, const char* name, TilemapMode m, const Text& label, const Text& tip,
                          bool enabled = true) {
        tool_mark(ui, host.named, name, key);
        const bool on = t.mode == m;
        if (tool_toggle(ui, key, label, on, tip, enabled)) host.setMode(on ? TilemapMode::Off : m);
    };
    mode("brush", "tm:mode:brush", TilemapMode::Brush, "editor.tilemap.brush"_k, "editor.tilemap.brushTip"_k);
    mode("line", "tm:mode:line", TilemapMode::Line, "editor.tilemap.line"_k, "editor.tilemap.lineTip"_k);
    mode("rect", "tm:mode:rect", TilemapMode::Rect, "editor.tilemap.rect"_k, "editor.tilemap.rectTip"_k);
    mode("fill", "tm:mode:fill", TilemapMode::Fill, "editor.tilemap.fill"_k, "editor.tilemap.fillTip"_k);
    mode("eraser", "tm:mode:eraser", TilemapMode::Eraser, "editor.tilemap.eraser"_k, "editor.tilemap.eraserTip"_k);
    mode("picker", "tm:mode:picker", TilemapMode::Picker, "editor.tilemap.picker"_k, "editor.tilemap.pickerTip"_k);
    mode("stamp", "tm:mode:stamp", TilemapMode::Stamp, "editor.tilemap.stamp"_k, "editor.tilemap.stampTip"_k);
    mode("select", "tm:mode:select", TilemapMode::Select, "editor.tilemap.select"_k, "editor.tilemap.selectTip"_k);
    mode("terrain", "tm:mode:terrain", TilemapMode::Terrain, "editor.tilemap.terrain"_k, "editor.tilemap.terrainTip"_k,
         hasTerrains && !t.editLogic);
    ui.close();
}

void TilemapSection::declare_options(toolui::Ui& ui, const TilemapHost& host) {
    TilemapUi& t = *host.state;
    if (t.mode == TilemapMode::Brush || t.mode == TilemapMode::Eraser || t.mode == TilemapMode::Terrain) {
        tool_row(ui, "size-row", "editor.tilemap.size"_k);
        tool_mark(ui, host.named, "tm:size", "size");
        float size = static_cast<float>(t.brushSize);
        if (tool_slider(ui, "size", "editor.tilemap.size"_k, size, 1.0f, static_cast<float>(kTilemapMaxBrush), 1.0, 0,
                        "editor.tilemap.sizeTip"_k))
            t.brushSize = static_cast<int>(size);
        ui.close();
        tool_mark(ui, host.named, "tm:round", "round");
        tool_check(ui, "round", "editor.tilemap.round"_k, t.roundBrush, "editor.tilemap.roundTip"_k);
    }
    if (t.mode == TilemapMode::Rect) {
        tool_mark(ui, host.named, "tm:filled", "filled");
        tool_check(ui, "filled", "editor.tilemap.filled"_k, t.rectFilled, "editor.tilemap.filledTip"_k);
    }
    if (t.mode == TilemapMode::Fill) {
        tool_mark(ui, host.named, "tm:diagonal", "diagonal");
        tool_check(ui, "diagonal", "editor.tilemap.diagonal"_k, t.fillDiagonal, "editor.tilemap.diagonalTip"_k);
    }
    if (t.mode == TilemapMode::Terrain && !terrains_.empty()) {
        t.terrain = std::clamp(t.terrain, 0, static_cast<int>(terrains_.size()) - 1);
        tool_row(ui, "terrain-row", "editor.tilemap.terrain"_k);
        tool_mark(ui, host.named, "tm:terrain", "terrain-pick");
        toolui::DropDownProps terrain;
        terrain.name = "editor.tilemap.terrain"_k;
        terrain.options = terrains_;
        terrain.value = std::to_string(t.terrain);
        terrain.layout = tool_field_layout();
        const toolui::DropDownResult r = toolui::drop_down(ui, "terrain-pick", terrain);
        if (r.changed) {
            std::from_chars(r.value.data(), r.value.data() + r.value.size(), t.terrain);
            ui.invalidate();
        }
        ui.close();
    }
}

void TilemapSection::declare_tile(toolui::Ui& ui, const TilemapHost& host) {
    TilemapUi& t = *host.state;
    const ToolTileset* tileset = host.tileset;
    const TilesetCut cut =
        tileset && tileset->picture ? tilemap_tileset_cut(*host.map, tileset->width, tileset->height) : TilesetCut{};
    if (cut.count > 0) {
        palette_.declare(ui, host);
    } else {
        tool_mark(ui, host.named, "tm:notileset", "no-tileset");
        if (!tileset)
            panel_note(ui, "no-tileset", "editor.tilemap.noTileset"_k);
        else if (tileset->loading)
            panel_note(ui, "no-tileset", "editor.tilemap.loading"_k);
        else
            panel_note(
                ui, "no-tileset",
                Text("editor.tilemap.badTileset"_k,
                     Json{{"path", host.map->tileset},
                          {"why", tileset->problem.empty()
                                      ? std::string("tileSize cuts it into no tiles, or into more than 16,777,216")
                                      : tileset->problem}}),
                true);
        // no picture to click on: the index by hand
        tool_row(ui, "tile-row", "editor.tilemap.tileIndex"_k);
        tool_mark(ui, host.named, "tm:tile", "tile");
        float index = static_cast<float>(tile_index(t.tile));
        if (tool_number(ui, "tile", "editor.tilemap.tileIndex"_k, index, 0.0f, 16'777'215.0f, 0,
                        "editor.tilemap.tileIndexTip"_k))
            t.tile = static_cast<int>(index) | tile_flags(t.tile);
        ui.close();
    }

    // ---- the flips and the turn of the current pick, and the pick as it will be drawn
    ui.row("flips", panel_wrapping_row());
    const auto flag = [&](const char* key, const char* name, const Text& label, int bit) {
        bool on = (t.tile & bit) != 0;
        tool_mark(ui, host.named, name, key);
        if (tool_check(ui, key, label, on, "editor.tilemap.flipsTip"_k)) t.tile = on ? (t.tile | bit) : (t.tile & ~bit);
    };
    flag("flipx", "tm:flipx", "editor.tilemap.flipX"_k, kTileFlipX);
    flag("flipy", "tm:flipy", "editor.tilemap.flipY"_k, kTileFlipY);
    flag("transpose", "tm:transpose", "editor.tilemap.transpose"_k, kTileTranspose);
    ui.close();
    ui.row("turn-row", panel_wrapping_row());
    tool_mark(ui, host.named, "tm:turn", "turn");
    if (tool_button(ui, "turn", "editor.tilemap.turn"_k, "editor.tilemap.turnTip"_k)) {
        t.tile = tilemap_tile_turned(t.tile);
        ui.invalidate();
    }
    if (cut.count > 0 && host.tileImage) {
        tool_mark(ui, host.named, "tm:preview", "preview");
        tool_swatch(ui, "preview", host.tileImage(t.tile), 56.0f);
    }
    ui.close();

    // ---- the terrains of the map, as brushes
    if (terrains_.empty()) return;
    panel_note(ui, "terrains-title", "editor.tilemap.terrains"_k);
    ui.column("terrains", [] {
        toolui::Layout l;
        l.gap = toolui::Space::X2;
        return l;
    }());
    std::string key;
    for (std::size_t i = 0; i < terrains_.size() && i < t.paletteMarks.terrains.size(); ++i) {
        const Terrain& terrain = t.paletteMarks.terrains[i];
        key = std::to_string(i);
        ui.row(key, panel_line());
        std::optional<ToolThumbnail> thumbnail;
        if (cut.count > 0 && host.tileImage && !terrain.slots.empty() && !terrain.slots[0].empty())
            thumbnail = host.tileImage(terrain.slots[0][0]);
        tool_swatch(ui, "icon", thumbnail, 20.0f);
        if (host.named) host.named("tm:terrain:" + key, ui.child_id("pick"));
        toolui::ButtonProps pick;
        pick.name = literal_text(terrain.name);
        pick.style = toolui::ButtonStyle::Toggle;
        pick.on = t.mode == TilemapMode::Terrain && t.terrain == static_cast<int>(i);
        pick.tooltip = "editor.tilemap.terrainTip"_k;
        pick.layout = panel_filling();
        if (toolui::button(ui, "pick", pick).clicked) host.pickTerrain(static_cast<int>(i));
        ui.close();
    }
    if (terrains_.size() > static_cast<std::size_t>(kTerrainRows))
        panel_note(ui, "more", Text("editor.tilemap.moreTerrains"_k, Json{{"count", kTerrainRows}}));
    ui.close();
}

void TilemapSection::declare_logic(toolui::Ui& ui, const TilemapHost& host) {
    TilemapUi& t = *host.state;
    toolui::ScrollAreaProps area;
    area.name = "editor.tilemap.logic"_k;
    area.layout.maxHeight = 150.0f;
    area.layout.shrink = 0.0f;
    toolui::scroll_area_begin(ui, "values", area);
    const std::size_t shown = std::min<std::size_t>(logicNames_.size(), kLogicRows);
    std::string key;
    for (std::size_t n = 0; n <= shown; ++n) {
        const int value = n == 0 ? 0 : logicNames_[n - 1].first;
        key = std::to_string(value);
        // (two names may have one value: the row's key is its place)
        ui.row(std::to_string(n), panel_line());
        toolui::NodeDesc colour;
        colour.kind = "canvas";
        colour.layout.width = colour.layout.height = 16.0f;
        colour.layout.shrink = 0.0f;
        colour.decor.measured = true;
        auto picture = std::make_shared<toolui::Canvas>();
        const Rect last = ui.last_rect(ui.child_id("colour"));
        picture->width = last.w;
        picture->height = last.h;
        toolui::CanvasOp box;
        box.kind = value == 0 ? toolui::CanvasOp::Kind::Border : toolui::CanvasOp::Kind::Box;
        box.width = std::max(1.0f, ui.scale());
        box.color =
            value == 0 ? ui.theme().color(toolui::ColorRole::TextDim) : tool_color(tilemap_logic_colour(value, 255));
        box.p[0] = {0.0f, 0.0f};
        box.p[1] = {last.w, last.h};
        picture->ops.push_back(box);
        colour.canvas = std::move(picture);
        ui.leaf("colour", colour);
        if (host.named) host.named("tm:logic:" + key, ui.child_id("pick"));
        toolui::ButtonProps pick;
        pick.name = n == 0 ? Text("editor.tilemap.empty"_k)
                           : literal_text(std::format("{} {}", value, logicNames_[n - 1].second));
        pick.style = toolui::ButtonStyle::Toggle;
        pick.on = t.logicValue == value;
        pick.layout = panel_filling();
        if (toolui::button(ui, "pick", pick).clicked) {
            t.logicValue = value;
            ui.invalidate();
        }
        ui.close();
    }
    toolui::scroll_area_end(ui);
    if (logicNames_.empty()) panel_note(ui, "no-names", "editor.tilemap.noNames"_k);
    panel_note(ui, "names-from", "editor.tilemap.namesFrom"_k);
    tool_row(ui, "number-row", "editor.tilemap.number"_k);
    tool_mark(ui, host.named, "tm:logicnumber", "number");
    float number = static_cast<float>(t.logicValue);
    if (tool_number(ui, "number", "editor.tilemap.number"_k, number, 0.0f, 65535.0f, 0, "editor.tilemap.numberTip"_k))
        t.logicValue = static_cast<int>(number);
    ui.close();
}

void TilemapSection::declare_stamp(toolui::Ui& ui, const TilemapHost& host) {
    TilemapUi& t = *host.state;
    tool_mark(ui, host.named, "tm:stampinfo", "stamp-info");
    if (t.stamp.tiles.empty()) {
        panel_note(ui, "stamp-info", "editor.tilemap.noBlock"_k);
    } else {
        const bool swap = t.stampTurns % 2 != 0;
        std::string how = std::format("{} degrees", ((t.stampTurns % 4) + 4) % 4 * 90);
        if (t.stampFlipX) how += ", mirrored X";
        if (t.stampFlipY) how += ", mirrored Y";
        panel_note(ui, "stamp-info",
                   Text(t.stampIsLogic ? "editor.tilemap.blockLogic"_k : "editor.tilemap.blockTiles"_k,
                        Json{{"w", swap ? t.stamp.h : t.stamp.w}, {"h", swap ? t.stamp.w : t.stamp.h}, {"how", how}}),
                   false, true, false);
    }
    ui.row("stamp-row", panel_wrapping_row());
    const auto act = [&](const char* key, const char* name, const Text& label) {
        tool_mark(ui, host.named, name, key);
        const bool pressed = tool_button(ui, key, label, label);
        if (pressed) ui.invalidate();
        return pressed;
    };
    if (act("rotate", "tm:stamp:rotate", "editor.tilemap.rotate"_k)) t.stampTurns = (t.stampTurns + 1) % 4;
    if (act("flipx", "tm:stamp:flipx", "editor.tilemap.flipX"_k)) t.stampFlipX = !t.stampFlipX;
    if (act("flipy", "tm:stamp:flipy", "editor.tilemap.flipY"_k)) t.stampFlipY = !t.stampFlipY;
    ui.close();
    tool_mark(ui, host.named, "tm:stamp:current", "current");
    if (tool_button(ui, "current", "editor.tilemap.fromCurrent"_k, "editor.tilemap.fromCurrentTip"_k)) {
        t.stamp = TileBlock{1, 1, {t.editLogic ? t.logicValue : t.tile}};
        t.stampIsLogic = t.editLogic;
        t.stampTurns = 0;
        t.stampFlipX = t.stampFlipY = false;
        host.setMode(TilemapMode::Stamp);
    }
}

void TilemapSection::declare_info(toolui::Ui& ui, const TilemapHost& host) {
    TilemapUi& t = *host.state;
    const Tilemap& tm = *host.map;
    const TilemapSize size = tilemap_size(tm);
    Json map{{"w", size.width},
             {"h", size.height},
             {"kind", tilemap_isometric(tm) ? "isometric" : "orthogonal"},
             {"tw", std::format("{:g}", tm.tileSize.x)},
             {"th", std::format("{:g}", tm.tileSize.y)}};
    panel_note(ui, "map", Text("editor.tilemap.map"_k, std::move(map)));
    tool_mark(ui, host.named, "tm:status", "cell");
    if (t.hasCell)
        panel_note(ui, "cell",
                   Text(t.cellInside ? "editor.tilemap.cell"_k : "editor.tilemap.cellOutside"_k,
                        Json{{"col", t.cell.col}, {"row", t.cell.row}}));
    else
        panel_note(ui, "cell", "editor.tilemap.noCell"_k);
    panel_note(ui, "one-step", "editor.tilemap.oneStep"_k);
    if (!t.notice.empty()) {
        tool_mark(ui, host.named, "tm:notice", "notice");
        panel_note(ui, "notice", literal_text(t.notice), false, true, false);
    }
    if (!t.rulesWarning.empty()) {
        tool_mark(ui, host.named, "tm:rules_warning", "rules");
        toolui::LabelProps warning;
        warning.text = literal_text(t.rulesWarning);
        warning.tooltip = "editor.tilemap.rulesTip"_k;
        warning.wrap = true;
        toolui::label(ui, "rules", warning);
    }
    if (!t.error.empty()) {
        tool_mark(ui, host.named, "tm:error", "error");
        panel_note(ui, "error", literal_text(t.error), true);
    }
}

}  // namespace fa::editor
