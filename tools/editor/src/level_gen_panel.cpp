// The Level generator section of the Inspector (Panels > Level generator; on the level's row and on a Tilemap): make a
// level from an example you drew, try other seeds, keep one. The sample is the selected entity's Tilemap or an ASCII
// level file; the section builds the arguments of `tilemap.generate`, runs the generator in small pieces
// (`tilemap.generate_start` / `generate_step`, about 2 ms a frame, only while the section is on screen), shows the
// result as a plan of coloured cells and keeps it on request: Keep builds it in the open scene with `scene.import_ascii`
// (one undo step; spawn points, coins and enemies of the sample become entities), Save writes an ASCII level file
// `scene.ascii_edit` can edit. The model is level_gen_model.h; this file draws it.
#include <algorithm>
#include <cmath>
#include <format>
#include <string>

#include "editor_internal.h"
#include "fa/render/text_layout.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/text.h"
#include "inspector_drawers.h"
#include "level_gen_ui.h"
#include "panel_parts.h"
#include "tool_parts.h"
#include "ui_backend.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::Text;
using toolui::operator""_k;

namespace {

constexpr double kFrameBudgetMs = 2.0;
constexpr float kPreviewHeight = 360.0f;  // the plan is never taller, logical units
constexpr float kCellMost = 18.0f;
constexpr float kGlyphFrom = 9.0f;  // a marker's glyph is written from this cell size
constexpr std::size_t kMostGlyphs = 400;
constexpr std::size_t kTriesShown = 8;

void mix(std::size_t& into, std::size_t value) { into ^= value + 0x9E3779B9u + (into << 6) + (into >> 2); }

// Hue, saturation and value (all 0..1) as three bytes.
void hsv(float h, float s, float v, std::uint8_t* out) {
    const float k = h * 6.0f;
    const float f = k - std::floor(k);
    const float p = v * (1.0f - s), q = v * (1.0f - s * f), t = v * (1.0f - s * (1.0f - f));
    float r = v, g = t, b = p;
    switch (static_cast<int>(k) % 6) {
        case 1: r = q, g = v, b = p; break;
        case 2: r = p, g = v, b = t; break;
        case 3: r = p, g = q, b = v; break;
        case 4: r = t, g = p, b = v; break;
        case 5: r = v, g = p, b = q; break;
        default: break;
    }
    out[0] = static_cast<std::uint8_t>(r * 255.0f);
    out[1] = static_cast<std::uint8_t>(g * 255.0f);
    out[2] = static_cast<std::uint8_t>(b * 255.0f);
}

// A hue per tile number (the golden-ratio step keeps neighbours apart); solid tiles are brighter.
void tile_colour(int tile, bool solid, std::uint8_t* out) {
    if (tile < 0) {
        out[0] = 24, out[1] = 26, out[2] = 32;
        return;
    }
    const float hue = std::fmod(0.07f + static_cast<float>(tile % 100000) * 0.618034f, 1.0f);
    hsv(hue, solid ? 0.55f : 0.35f, solid ? 0.95f : 0.62f, out);
}

// The components of an entity as scene.get_entity reports them ({} when the entity does not exist).
Json entity_components_of(Engine& engine, const std::string& id) {
    if (id.empty()) return Json::object();
    CommandResult r = engine.commands().call("scene.get_entity", Json::object({{"id", id}}));
    if (!r.ok || !r.result.contains("components") || !r.result["components"].is_object()) return Json::object();
    return r.result["components"];
}

std::string command_error_message(const CommandResult& r) {
    if (r.error.is_object() && r.error.contains("message") && r.error["message"].is_string()) {
        std::string m = r.error["message"].get<std::string>();
        if (r.error.contains("hint") && r.error["hint"].is_string()) m += " " + r.error["hint"].get<std::string>();
        return m;
    }
    return "the command failed";
}

// The Tilemap fields a kept level copies from the sample: its entity's Tilemap, or the "tilemap" object of its level
// file.
Json sample_tilemap_fields(Engine& engine, const LevelGenOptions& o) {
    if (o.sampleFile.empty()) {
        const Json comps = entity_components_of(engine, o.sampleEntity);
        return comps.contains("Tilemap") ? level_gen_tilemap_fields(comps["Tilemap"]) : Json::object();
    }
    CommandResult fr = engine.commands().call("fs.read", Json::object({{"path", o.sampleFile}}));
    if (!fr.ok || !fr.result.contains("content") || !fr.result["content"].is_string()) return Json::object();
    Result<Json> doc = parse_json(fr.result["content"].get<std::string>(), o.sampleFile);
    if (doc.ok() && doc.value().is_object() && doc.value().contains("tilemap"))
        return level_gen_tilemap_fields(doc.value()["tilemap"]);
    return Json::object();
}

}  // namespace

LevelGenPixels level_gen_pixels(const LevelGenPreview& p, const std::vector<int>& solidTiles) {
    LevelGenPixels out;
    if (!p.valid || p.width < 1 || p.height < 1 ||
        p.cells.size() != static_cast<std::size_t>(p.width) * static_cast<std::size_t>(p.height))
        return out;
    const int longest = std::max(p.width, p.height);
    out.skip = (longest + kLevelGenPictureSide - 1) / kLevelGenPictureSide;
    const int cols = (p.width + out.skip - 1) / out.skip, rows = (p.height + out.skip - 1) / out.skip;
    out.scale = std::clamp(kLevelGenPictureSide / std::max(cols, rows), 1, 8);
    out.width = cols * out.scale;
    out.height = rows * out.scale;
    out.rgba.assign(static_cast<std::size_t>(out.width) * static_cast<std::size_t>(out.height) * 4, 255);
    const float radius = static_cast<float>(out.scale) * 0.4f;
    for (int row = 0; row < rows; ++row) {
        for (int col = 0; col < cols; ++col) {
            const LevelGenCell& c =
                p.cells[static_cast<std::size_t>(row * out.skip) * static_cast<std::size_t>(p.width) +
                        static_cast<std::size_t>(col * out.skip)];
            const bool solid = c.tile >= 0 && std::find(solidTiles.begin(), solidTiles.end(), c.tile) != solidTiles.end();
            std::uint8_t colour[3];
            tile_colour(c.tile, solid, colour);
            for (int y = 0; y < out.scale; ++y) {
                for (int x = 0; x < out.scale; ++x) {
                    const float dx = static_cast<float>(x) + 0.5f - static_cast<float>(out.scale) * 0.5f;
                    const float dy = static_cast<float>(y) + 0.5f - static_cast<float>(out.scale) * 0.5f;
                    const bool mark = c.marker && (out.scale < 3 || dx * dx + dy * dy <= radius * radius);
                    std::uint8_t* at =
                        &out.rgba[(static_cast<std::size_t>(row * out.scale + y) * static_cast<std::size_t>(out.width) +
                                   static_cast<std::size_t>(col * out.scale + x)) *
                                  4];
                    at[0] = mark ? 255 : colour[0];
                    at[1] = mark ? 214 : colour[1];
                    at[2] = mark ? 64 : colour[2];
                }
            }
        }
    }
    return out;
}

const Json& level_gen_strings() {
    static const Json table = Json::parse(R"json({"editor": {"levelgen": {
        "about": "Make new levels that look like one you drew, try seeds and keep the one you like",
        "from": "Learning from the Tilemap of '{id}'.",
        "fromFile": "Learning from the level file '{file}'.",
        "noSample": "Nothing to learn from yet: select a drawn level (an entity with a Tilemap) or name a level file.",
        "use": "Use the selected Tilemap",
        "useTip": "The generated level is made only of the patterns of this Tilemap (and its legend of tiles).",
        "useNone": "Select an entity with a Tilemap in the Hierarchy or the Viewport first.",
        "file": "Level file to learn from",
        "fileHint": "or a level file: levels/sample.json",
        "fileTip": "A .json file in the format of scene.import_ascii: {\"rows\": [...], \"legend\": {...}}. With prefabs in the legend (spawn point, coins, enemies) the generated level carries those markers too, and Keep places them.",
        "size": "Size",
        "width": "Width in cells",
        "height": "Height in cells",
        "sizeTip": "Width and height of the new level in cells (1..2048). A few dozen cells generate in a blink.",
        "seed": "Seed",
        "seedTip": "Picks the level: the same sample, seed and options give the same level on every computer. Typing or stepping it generates it.",
        "prev": "Previous seed",
        "prevTip": "Generate the level with the previous seed",
        "next": "Next seed",
        "nextTip": "Generate the level with the next seed",
        "random": "Random seed",
        "randomTip": "Try a seed far from this one",
        "model": "Model",
        "modelTip": "overlapping learns the n x n windows of the sample; tiled reads which tiles may touch from the autotile rules of the sample's Tilemap (Tilemap.terrains).",
        "n": "Window n",
        "nTip": "Side of the pieces copied from the sample. Bigger n repeats larger shapes of the sample; smaller n mixes them more freely.",
        "symmetry": "Symmetry",
        "symmetryTip": "1 as drawn, 2 adds mirror images, 4 adds turns, 8 both. Use 1 for anything with an up (platforms, stairs).",
        "periodic": "Wraps around its edges",
        "periodicTip": "The generated level repeats without a seam, left to right and top to bottom.",
        "more": "More options (JSON)",
        "moreTip": "constraints, reachability, maxAttempts, maxWork... as in the command tilemap.generate; merged over the options above.",
        "extra": "Extra options (JSON)",
        "generate": "Generate",
        "generateTip": "Generate a level with these options. Same options, same level.",
        "cancel": "Cancel",
        "cancelTip": "Stop the generation.",
        "progress": "Generating",
        "sheet": "Sheet of seeds",
        "sheetTip": "Make the levels of this seed and the next ones (same options) as one numbered sheet and open it in the AI Assistant: pick the one you like and this section shows that seed.",
        "sheetNone": "Choose a sample first (a Tilemap or a level file).",
        "sheetCancelTip": "Stop making the sheet.",
        "sheetRunning": "Making a sheet of {count} seeds, it opens in the AI Assistant... {seconds} s",
        "count": "Seeds in the sheet",
        "countTip": "How many levels the sheet shows.",
        "stats": "Seed {seed}: {width} x {height} cells, {attempts} attempt(s), {contradictions} dead end(s), {work} units of work",
        "tried": "Tried:",
        "tryGood": "A level: {note}. Click to generate this seed again.",
        "tryBad": "No level: {note}. Click to generate this seed again.",
        "keepTitle": "Keep",
        "name": "Entity id",
        "nameTip": "The Tilemap entity that Keep builds in the open scene. Keeping again replaces it and its objects.",
        "keep": "Keep in the scene",
        "keepTip": "Build this level in the open scene with scene.import_ascii: the Tilemap, and an entity for every spawn point, coin and enemy of the sample. One undo step.",
        "keepPlaying": "Stop the game first: Keep edits the open scene.",
        "keepRunning": "Wait for the generation to finish (or cancel it): there is no level to keep yet.",
        "none": "Generate a level first.",
        "path": "Level file",
        "pathTip": "Project-relative path of the ASCII level file Save writes.",
        "save": "Save level file",
        "saveTip": "Write the rows and legend as a level file: `factoria call scene.import_ascii @<file>` builds it, scene.ascii_edit edits it.",
        "saveRunning": "Wait for the generation to finish (or cancel it): there is no level to save yet.",
        "askTitle": "Replace level file?",
        "askMessage": "Replace {path}? The file already exists; the level shown here would take its place.",
        "askSample": "Replace {path}? It is the sample this section learns from: replacing it changes every level made from it.",
        "askReplace": "Replace",
        "askCancel": "Cancel",
        "plan": "Level plan",
        "noLevel": "No level yet. Choose a sample and press Generate.",
        "noCells": "The level has no cells to draw.",
        "cell": "cell ({c}, {r})   glyph '{glyph}'   {tile}{marker}",
        "cellEmpty": "empty",
        "cellTile": "tile {n}",
        "cellMarker": "   marker (a prefab is placed here)"
    }}})json");
    return table;
}

LevelGenCaller Editor::level_gen_caller() {
    return [this](const std::string& name, const Json& args) {
        return engine_ ? engine_->commands().call(name, args) : CommandResult{};
    };
}

bool Editor::level_gen_fits(Entity e) {
    return engine_ && !e.is_null() && world().get<Tilemap>(e) != nullptr;
}

void Editor::level_gen_refresh_sample() {
    if (!engine_) return;
    LevelGenUi& u = levelGenUi_;
    // The selection and the sample's Tilemap are read again when the selection changes, after a command that changed the
    // project or the scene (after_command), an undo or a redo, or when the section changed its own sample: never on a
    // timer, because scene.get_entity builds the whole component JSON of an entity.
    if (selected_id() == u.selId && !u.sampleStale) return;
    u.selId = selected_id();
    u.sampleStale = false;
    u.selTilemap = level_gen_fits(selected());
    u.solid.clear();
    if (u.options.sampleFile.empty() && u.options.sampleEntity.empty()) return;
    const Json fields = sample_tilemap_fields(*engine_, u.options);
    if (fields.contains("solidTiles") && fields["solidTiles"].is_array())
        for (const Json& t : fields["solidTiles"])
            if (t.is_number_integer()) u.solid.push_back(t.get<int>());
}

void Editor::level_gen_keep() {
    LevelGenUi& u = levelGenUi_;
    u.message.clear();
    u.messageBad = false;
    const LevelGenPreview& p = u.session.preview();
    if (!p.valid || !engine_) return;
    const std::string name = level_gen_safe_name(u.keepName);
    if (name.empty()) {
        u.message = "Give the kept level an entity id made of letters, digits, _ or -.";
        u.messageBad = true;
        return;
    }
    const Json fields = sample_tilemap_fields(*engine_, u.options);
    double x = 0, y = 0;
    if (u.options.sampleFile.empty()) {
        // To the right of the sample, level with it: both are visible in the viewport.
        const Json comps = entity_components_of(*engine_, u.options.sampleEntity);
        if (comps.contains("Transform") && comps["Transform"].contains("position") &&
            comps["Transform"]["position"].is_array() && comps["Transform"]["position"].size() >= 2) {
            x = comps["Transform"]["position"][0].get<double>();
            y = comps["Transform"]["position"][1].get<double>();
        }
        if (comps.contains("Tilemap")) {
            const Json& tm = comps["Tilemap"];
            const Json ts = tm.value("tileSize", Json::array({16, 16}));
            const double tw = ts.is_array() && !ts.empty() && ts[0].is_number() ? ts[0].get<double>() : 16.0;
            x += (double(tm.value("width", 0)) + 2.0) * tw;
        }
    }
    std::string error;
    const CommandResult r = edit_command("levelgen:keep:" + std::to_string(uiFrame_), "scene.import_ascii",
                                         level_gen_keep_arguments(p, name, fields, x, y), &error);
    if (!r.ok) {
        u.message = "Keep failed: " + (error.empty() ? command_error_message(r) : error);
        u.messageBad = true;
        return;
    }
    const int spawned =
        r.result.contains("spawned") && r.result["spawned"].is_array() ? int(r.result["spawned"].size()) : 0;
    u.message = "Kept as the entity '" + name + "' (seed " + std::to_string(p.seed) + ", " + std::to_string(spawned) +
                " object(s) placed). Ctrl+Z takes it back; keeping again replaces it.";
    select_id(name);
    notify(u.message);
}

void Editor::level_gen_save() {
    LevelGenUi& u = levelGenUi_;
    u.message.clear();
    u.messageBad = false;
    const LevelGenPreview& p = u.session.preview();
    if (!p.valid || !engine_) return;
    const std::string path = u.savePath;
    if (path.size() < 6 || path.compare(path.size() - 5, 5, ".json") != 0 || path.find("..") != std::string::npos ||
        path.front() == '/' || path.front() == '\\' || path.find(':') != std::string::npos) {
        u.message = "The level file must be a project-relative .json path, like levels/generated.json.";
        u.messageBad = true;
        return;
    }
    u.saveTarget = path;
    u.saveContent = level_gen_file_text(p, level_gen_safe_name(u.keepName), sample_tilemap_fields(*engine_, u.options));
    level_gen_write(false);
}

// Writes the level file Save asked about. Without `overwrite` an existing file is left alone and the "Replace" question
// opens: Save must never replace factoria.json, a scene, assets.json or the sample itself on a click.
void Editor::level_gen_write(bool overwrite) {
    LevelGenUi& u = levelGenUi_;
    if (!engine_ || u.saveTarget.empty()) return;
    const std::string path = u.saveTarget;
    const LevelGenPreview& p = u.session.preview();
    const Json args = Json::object({{"path", path}, {"content", u.saveContent}, {"overwrite", overwrite}});
    const CommandResult r = engine_->commands().call("fs.write", args);
    if (!r.ok && !overwrite && r.error.is_object() && r.error.value("code", std::string()) == "exists") {
        u.askReplace = true;
        return;
    }
    after_command("fs.write", args, r);  // the Project panel lists the new file
    if (!r.ok) {
        u.message = "Could not write " + path + ": " + command_error_message(r);
        u.messageBad = true;
        return;
    }
    u.message = "Wrote " + path + " (seed " + std::to_string(p.seed) + "). `factoria call scene.import_ascii @" + path +
                "` builds it, scene.ascii_edit edits it.";
    notify(u.message);
}

void Editor::level_gen_drop_picture() {
    LevelGenPicture& picture = levelGenUi_.picture;
    if (picture.view != 0) ui::destroy_texture(picture.image, picture.view);
    picture = LevelGenPicture{};
}

// Another project (or none): the job belonged to the engine that is gone, so there is nothing to cancel.
void Editor::level_gen_reset() {
    LevelGenUi& u = levelGenUi_;
    u.session.clear({});
    u.options.sampleEntity.clear();
    u.options.sampleFile.clear();
    u.message.clear();
    u.messageBad = false;
    u.askReplace = false;
    u.selId.clear();
    u.sampleStale = true;
    u.selTilemap = false;
    u.solid.clear();
    level_gen_drop_picture();
}

void Editor::declare_level_gen_section(toolui::Ui& ui, InspectorHost& host) {
    if (!engine_) return;
    LevelGenUi& u = levelGenUi_;
    LevelGenOptions& o = u.options;
    const auto named = [&](std::string_view name, const std::string& node, bool enabled = true) {
        host.named(std::string(name), node, enabled);
    };
    const auto mark = [&](std::string_view name, std::string_view key, bool enabled = true) {
        named(name, ui.child_id(key), enabled);
    };
    const auto press = [&](std::string_view key, std::string_view agent, const Text& name, const Text& tip,
                           bool enabled = true, const Text& reason = {}) {
        toolui::ButtonProps p;
        p.name = name;
        p.tooltip = tip;
        p.enabled = enabled;
        p.reason = reason;
        mark(agent, key, enabled);
        return toolui::button(ui, key, p).clicked;
    };
    const auto integer = [&](std::string_view key, std::string_view agent, const Text& name, double value, double lo,
                             double hi, const Text& tip) {
        toolui::NumberFieldProps p;
        p.name = name;
        p.value = value;
        p.min = lo;
        p.max = hi;
        p.step = 1.0;
        p.decimals = 0;
        p.tooltip = tip;
        p.layout = tool_field_layout();
        p.layout.minWidth = 56.0f;
        mark(agent, key);
        return toolui::number_field(ui, key, p);
    };
    const auto whole = [](double v, std::int64_t lo, std::int64_t hi) {
        if (!std::isfinite(v)) return lo;
        return std::clamp<std::int64_t>(std::llround(std::clamp(v, static_cast<double>(lo), static_cast<double>(hi))),
                                        lo, hi);
    };
    const auto text = [&](std::string_view key, std::string_view agent, const Text& name, std::string& value,
                          const Text& placeholder, const Text& tip) {
        toolui::TextFieldProps p;
        p.name = name;
        p.value = value;
        p.placeholder = placeholder;
        p.tooltip = tip;
        p.layout = tool_field_layout();
        mark(agent, key);
        const toolui::TextFieldResult r = toolui::text_field(ui, key, p);
        if (r.value != value) {
            value = r.value;
            return true;
        }
        return false;
    };

    toolui::SectionProps head;
    head.name = "editor.panel.levelGen"_k;
    head.tooltip = "editor.levelgen.about"_k;
    head.open = u.sectionOpen;
    named("levelgen:section", ui.child_id("fold") + "/header");
    const toolui::SectionResult section = toolui::section_begin(ui, "fold", head);
    if (section.changed) u.sectionOpen = section.open, ui.invalidate();
    if (!section.open) {
        level_gen_drop_picture();
        toolui::section_end(ui, section);
        return;
    }
    const LevelGenCaller call = level_gen_caller();
    const bool editing = play_ == PlayState::Edit;
    const bool running = u.session.running();
    bool regenerate = false;  // Previous / Next / Random / a tried seed / a typed seed show their level at once

    // --- the sample
    if (o.sampleFile.empty() && !o.sampleEntity.empty())
        panel_note(ui, "from", Text("editor.levelgen.from"_k, Json{{"id", o.sampleEntity}}));
    else if (!o.sampleFile.empty())
        panel_note(ui, "from", Text("editor.levelgen.fromFile"_k, Json{{"file", o.sampleFile}}));
    else
        panel_note(ui, "from", "editor.levelgen.noSample"_k);
    if (press("use", "levelgen:use-selected", "editor.levelgen.use"_k, "editor.levelgen.useTip"_k, u.selTilemap,
              "editor.levelgen.useNone"_k)) {
        o.sampleEntity = selected_id();
        o.sampleFile.clear();
        u.session.clear(level_gen_caller());
        u.sampleStale = true;  // read the sample's solid tiles now
        ui.invalidate();
    }
    if (text("file", "levelgen:file", "editor.levelgen.file"_k, o.sampleFile, "editor.levelgen.fileHint"_k,
             "editor.levelgen.fileTip"_k)) {
        u.session.clear(call);
        u.sampleStale = true;
        ui.invalidate();
    }

    // --- the options
    tool_row(ui, "size", "editor.levelgen.size"_k);
    {
        const auto w = integer("width", "levelgen:size", "editor.levelgen.width"_k, o.width, 1, 2048,
                               "editor.levelgen.sizeTip"_k);
        if (w.changed || w.cancelled) o.width = static_cast<int>(whole(w.value, 1, 2048));
        const auto h = integer("height", "levelgen:size-h", "editor.levelgen.height"_k, o.height, 1, 2048,
                               "editor.levelgen.sizeTip"_k);
        if (h.changed || h.cancelled) o.height = static_cast<int>(whole(h.value, 1, 2048));
    }
    ui.close();
    tool_row(ui, "seed-row", "editor.levelgen.seed"_k);
    {
        const auto r = integer("seed", "levelgen:seed", "editor.levelgen.seed"_k, static_cast<double>(o.seed), 0,
                               static_cast<double>(kLevelGenMaxSeed), "editor.levelgen.seedTip"_k);
        if (r.changed || r.cancelled) o.seed = whole(r.value, 0, kLevelGenMaxSeed);
        if (r.committed) regenerate = true;
    }
    ui.close();
    ui.row("seeds-step", panel_wrapping_row());
    if (press("prev", "levelgen:prev", "editor.levelgen.prev"_k, "editor.levelgen.prevTip"_k)) {
        o.seed = o.seed > 0 ? o.seed - 1 : kLevelGenMaxSeed;
        regenerate = true;
    }
    if (press("next", "levelgen:next", "editor.levelgen.next"_k, "editor.levelgen.nextTip"_k)) {
        o.seed = o.seed < kLevelGenMaxSeed ? o.seed + 1 : 0;
        regenerate = true;
    }
    if (press("random", "levelgen:random", "editor.levelgen.random"_k, "editor.levelgen.randomTip"_k)) {
        // A new seed from the old one (a fixed mix, no clock): pressing it again walks a long, repeatable chain.
        o.seed = std::int64_t((std::uint64_t(o.seed) * 6364136223846793005ull + 1442695040888963407ull) >> 33) %
                 (kLevelGenMaxSeed + 1);
        regenerate = true;
    }
    ui.close();
    const auto drop = [&](std::string_view key, std::string_view agent, const Text& name,
                          const std::vector<toolui::DropOption>& options, const std::string& value, const Text& tip) {
        tool_row(ui, std::string(key) + "-row", name);
        toolui::DropDownProps p;
        p.name = name;
        p.options = options;
        p.value = value;
        p.tooltip = tip;
        p.layout = tool_field_layout();
        mark(agent, key);
        const toolui::DropDownResult r = toolui::drop_down(ui, key, p);
        ui.close();
        return r;
    };
    {
        std::vector<toolui::DropOption> models;
        for (const char* m : {"overlapping", "tiled"}) models.push_back({.key = m, .name = literal_text(m)});
        const auto r =
            drop("model", "levelgen:model", "editor.levelgen.model"_k, models, o.model, "editor.levelgen.modelTip"_k);
        if (r.changed) o.model = r.value, ui.invalidate();
    }
    if (o.model == "overlapping") {
        tool_row(ui, "n-row", "editor.levelgen.n"_k);
        const auto n = integer("n", "levelgen:n", "editor.levelgen.n"_k, o.n, 2, 5, "editor.levelgen.nTip"_k);
        if (n.changed || n.cancelled) o.n = static_cast<int>(whole(n.value, 2, 5));
        ui.close();
        std::vector<toolui::DropOption> symmetries;
        for (const char* s : {"1", "2", "4", "8"}) symmetries.push_back({.key = s, .name = literal_text(s)});
        const auto r = drop("symmetry", "levelgen:symmetry", "editor.levelgen.symmetry"_k, symmetries,
                            std::to_string(o.symmetry), "editor.levelgen.symmetryTip"_k);
        if (r.changed) o.symmetry = r.value == "8" ? 8 : r.value == "4" ? 4 : r.value == "2" ? 2 : 1;
    }
    mark("levelgen:periodic", "periodic");
    tool_check(ui, "periodic", "editor.levelgen.periodic"_k, o.periodic, "editor.levelgen.periodicTip"_k);
    {
        toolui::SectionProps more;
        more.name = "editor.levelgen.more"_k;
        more.tooltip = "editor.levelgen.moreTip"_k;
        more.open = u.moreOpen;
        named("levelgen:more", ui.child_id("more") + "/header");
        const toolui::SectionResult m = toolui::section_begin(ui, "more", more);
        if (m.changed) u.moreOpen = m.open, ui.invalidate();
        if (m.open) {
            if (u.extra.text() != o.extra) u.extra.set_text(o.extra);  // set elsewhere (a pick of a sheet of seeds)
            toolui::TextEditorProps json;
            json.name = "editor.levelgen.extra"_k;
            json.lineNumbers = false;
            json.find = false;
            json.wrap = true;
            json.rows = 4;
            json.maxRows = 8;
            named("levelgen:extra", ui.child_id("json") + "/view");
            const toolui::TextEditorResult r = toolui::text_editor(ui, "json", u.extra, json);
            if (r.changed) o.extra = u.extra.text();
        }
        toolui::section_end(ui, m);
    }

    // --- run
    if (running) {
        ui.row("run", panel_wrapping_row());
        if (press("cancel", "levelgen:cancel", "editor.levelgen.cancel"_k, "editor.levelgen.cancelTip"_k))
            u.session.cancel(call), ui.invalidate();
        toolui::ProgressProps bar;
        bar.name = "editor.levelgen.progress"_k;
        bar.value = static_cast<float>(std::clamp(u.session.progress(), 0.0, 1.0));
        bar.layout = tool_field_layout();
        toolui::progress(ui, "progress", bar);
        ui.close();
    } else if (press("generate", "levelgen:generate", "editor.levelgen.generate"_k, "editor.levelgen.generateTip"_k)) {
        regenerate = true;
    }
    // A sheet of N seeds: the levels of this seed and the next ones side by side in the review sheets view; picking one
    // comes back here.
    ui.row("sheet", panel_wrapping_row());
    if (reviewSeedsJob_.running()) {
        if (press("seeds-cancel", "levelgen:seeds-cancel", "editor.levelgen.cancel"_k,
                  "editor.levelgen.sheetCancelTip"_k))
            reviewSeedsJob_.cancel();
        mark("levelgen:seeds-running", "seeds-running");
        const auto seconds = static_cast<int>(std::clamp(reviewSeedsJob_.elapsed_seconds(), 0.0, 1e9));
        panel_note(ui, "seeds-running",
                   Text("editor.levelgen.sheetRunning"_k,
                        Json{{"count", review_.seedsCount}, {"seconds", seconds}}),
                   false, true, false);
    } else {
        const bool haveSample = !o.sampleFile.empty() || !o.sampleEntity.empty();
        if (press("seeds-sheet", "levelgen:seeds-sheet", "editor.levelgen.sheet"_k, "editor.levelgen.sheetTip"_k,
                  haveSample, "editor.levelgen.sheetNone"_k))
            start_level_seeds_sheet(), ui.invalidate();
        const auto r = integer("seeds-count", "levelgen:seeds-count", "editor.levelgen.count"_k, review_.seedsCount,
                               kReviewSeedsMin, kReviewSeedsMax, "editor.levelgen.countTip"_k);
        if (r.changed || r.cancelled)
            review_.seedsCount = static_cast<int>(whole(r.value, kReviewSeedsMin, kReviewSeedsMax));
    }
    ui.close();
    if (regenerate) {
        u.session.start(o, call);
        ui.invalidate();
    }
    if (!u.session.notice().empty()) {
        mark("levelgen:notice", "notice");
        panel_note(ui, "notice", literal_text(u.session.notice()));
    }
    if (u.session.state() == LevelGenSession::State::Failed) {
        mark("levelgen:error", "error");
        panel_note(ui, "error", literal_text(u.session.error()), true);
        if (!u.session.hint().empty()) panel_note(ui, "hint", literal_text(u.session.hint()), false, true, false);
    }

    // --- the result
    const LevelGenPreview& p = u.session.preview();
    if (p.valid) {
        mark("levelgen:stats", "stats");
        const auto stat = [&](const char* key, long long fallback) {
            const auto found = p.stats.find(key);
            return found != p.stats.end() && found->is_number_integer() ? found->get<long long>() : fallback;
        };
        panel_note(ui, "stats",
                   Text("editor.levelgen.stats"_k, Json{{"seed", p.seed},
                                                        {"width", p.width},
                                                        {"height", p.height},
                                                        {"attempts", stat("attempts", 1)},
                                                        {"contradictions", stat("contradictions", 0)},
                                                        {"work", stat("work", 0)}}),
                   false, true, false);
        std::size_t i = 0;
        for (const std::string& w : p.warnings) panel_note(ui, "warning" + std::to_string(i++), literal_text(w));
    }

    // --- the seeds tried
    if (!u.session.tries().empty()) {
        ui.row("tried", panel_wrapping_row());
        panel_label(ui, "editor.levelgen.tried"_k, "label", 44.0f);
        const auto& tries = u.session.tries();
        std::int64_t again = -1;
        std::size_t shown = 0;
        for (std::size_t i = tries.size(); i-- > 0 && shown < kTriesShown; ++shown) {
            const LevelGenTry& t = tries[i];
            const std::string key = "try" + std::to_string(shown);
            toolui::ButtonProps b;
            b.name = literal_text(std::to_string(t.seed) + (t.ok ? "" : " x"));
            b.bare = true;
            b.tooltip = Text(t.ok ? "editor.levelgen.tryGood"_k : "editor.levelgen.tryBad"_k, Json{{"note", t.note}});
            mark("levelgen:" + key, key);
            if (toolui::button(ui, key, b).clicked) again = t.seed;
        }
        ui.close();
        if (again >= 0) {
            o.seed = again;
            u.session.start(o, call);
            ui.invalidate();
        }
    }

    // --- keep
    panel_note(ui, "keep-title", "editor.levelgen.keepTitle"_k, false, false, false);
    tool_row(ui, "name-row", "editor.levelgen.name"_k);
    text("name", "levelgen:name", "editor.levelgen.name"_k, u.keepName, {}, "editor.levelgen.nameTip"_k);
    ui.close();
    const bool canKeep = p.valid && editing && !u.session.running();
    if (press("keep", "levelgen:keep", "editor.levelgen.keep"_k, "editor.levelgen.keepTip"_k, canKeep,
              !editing ? "editor.levelgen.keepPlaying"_k
              : u.session.running() ? "editor.levelgen.keepRunning"_k
                                    : "editor.levelgen.none"_k)) {
        level_gen_keep();
        ui.invalidate();
    }
    tool_row(ui, "path-row", "editor.levelgen.path"_k);
    text("path", "levelgen:path", "editor.levelgen.path"_k, u.savePath, {}, "editor.levelgen.pathTip"_k);
    ui.close();
    if (press("save", "levelgen:save", "editor.levelgen.save"_k, "editor.levelgen.saveTip"_k,
              p.valid && !u.session.running(),
              u.session.running() ? "editor.levelgen.saveRunning"_k : "editor.levelgen.none"_k)) {
        level_gen_save();
        ui.invalidate();
    }
    if (!u.message.empty()) {
        mark("levelgen:message", "message");
        panel_note(ui, "message", literal_text(u.message), u.messageBad, true, false);
    }

    declare_level_gen_plan(ui, host);

    if (u.askReplace) {
        toolui::DialogProps props;
        props.title = "editor.levelgen.askTitle"_k;
        props.message = Text(u.saveTarget == o.sampleFile ? "editor.levelgen.askSample"_k : "editor.levelgen.askMessage"_k,
                             Json{{"path", u.saveTarget}});
        props.buttons = {{"cancel", "editor.levelgen.askCancel"_k, false, true},
                         {"replace", "editor.levelgen.askReplace"_k, false, false, true}};
        toolui::DialogResult result = toolui::dialog_begin(ui, "replace", props);
        toolui::dialog_end(ui, props, result);
        if (result.node != toolui::kNoNode) {
            const auto nodes = ui.nodes();
            for (std::size_t i = std::size_t(result.node); i < nodes.size(); ++i) {
                if (nodes[i].id.ends_with("/buttons/cancel"))
                    named("levelgen:replace-cancel", std::string(nodes[i].id));
                if (nodes[i].id.ends_with("/buttons/replace")) named("levelgen:replace", std::string(nodes[i].id));
            }
        }
        if (result.chosen == "replace") {
            u.askReplace = false;
            level_gen_write(true);
            ui.invalidate();
        } else if (result.chosen == "cancel") {
            u.askReplace = false;
            u.message = "Kept the existing " + u.saveTarget + "; nothing was written.";
            u.messageBad = false;
            ui.invalidate();
        }
    }
    toolui::section_end(ui, section);
}

// The plan of the level: one picture of its cells, the glyphs of the markers when the cells are big enough, and a
// tooltip with what the pointer is over.
void Editor::declare_level_gen_plan(toolui::Ui& ui, InspectorHost& host) {
    LevelGenUi& u = levelGenUi_;
    const LevelGenPreview& p = u.session.preview();
    if (!p.valid) {
        panel_note(ui, "plan-note", "editor.levelgen.noLevel"_k);
        return;
    }
    if (p.width < 1 || p.height < 1 ||
        p.cells.size() != static_cast<std::size_t>(p.width) * static_cast<std::size_t>(p.height)) {
        panel_note(ui, "plan-note", "editor.levelgen.noCells"_k);
        return;
    }
    const std::string node = ui.child_id("plan");
    u.planId = node;
    const toolui::Response response = ui.response(node);
    const Rect last = ui.last_rect(node);
    const float scale = ui.scale();
    const float width = last.w > 0.0f ? last.w / scale : 260.0f;
    u.previewWidth = width;
    const float cell = std::min({width / static_cast<float>(p.width), kPreviewHeight / static_cast<float>(p.height),
                                 kCellMost});

    std::size_t of = static_cast<std::size_t>(u.session.revision());
    for (const int tile : u.solid) mix(of, static_cast<std::size_t>(tile));
    if (u.picture.of != of || u.picture.view == 0) {
        level_gen_drop_picture();
        const LevelGenPixels pixels = level_gen_pixels(p, u.solid);
        if (!pixels.rgba.empty() && ui::make_texture(pixels.width, pixels.height, pixels.rgba.data(), u.picture.image,
                                                     u.picture.view)) {
            u.picture.scale = pixels.scale;
            u.picture.of = of;
            u.picture.markers = static_cast<std::size_t>(
                std::count_if(p.cells.begin(), p.cells.end(), [](const LevelGenCell& c) { return c.marker; }));
        }
    }

    toolui::NodeDesc desc;
    desc.kind = "canvas";
    desc.role = toolui::Role::Canvas;
    desc.name = "editor.levelgen.plan"_k;
    desc.value = Json{{"width", p.width}, {"height", p.height}};
    desc.layout.height = cell * static_cast<float>(p.height);
    desc.layout.shrink = 0.0f;
    desc.layout.minWidth = 0.0f;
    desc.input.hover = true;
    desc.input.motion = true;

    auto canvas = std::make_shared<toolui::Canvas>();
    canvas->width = last.w;
    canvas->height = last.h;
    const float side = cell * scale;
    if (u.picture.view != 0) {
        toolui::CanvasImage image;
        image.rect = Rect{0.0f, 0.0f, side * static_cast<float>(p.width), side * static_cast<float>(p.height)};
        image.view = u.picture.view;
        image.nearest = side >= static_cast<float>(u.picture.scale);
        canvas->images.push_back(image);
    }
    // (From this cell size on there are at most 40 rows of 30 cells in sight.)
    if (cell >= kGlyphFrom && u.picture.markers <= kMostGlyphs) {
        render::UiTextStyle style;
        style.font = ui.mono_font();
        style.size = side * 0.7f;
        style.bold = true;
        for (int row = 0; row < p.height; ++row) {
            for (int col = 0; col < p.width; ++col) {
                const LevelGenCell c = level_gen_cell(p, col, row);
                if (!c.marker) continue;
                canvas->texts.push_back({ui.shape(level_gen_glyph_text(c), style),
                                         Vec2{(static_cast<float>(col) + 0.28f) * side,
                                              (static_cast<float>(row) + 0.08f) * side},
                                         Color{0.08f, 0.08f, 0.08f, 1.0f},
                                         {},
                                         {}});
            }
        }
    }
    int hoverCol = -1, hoverRow = -1;
    if (response.hovered && cell > 0.0f) {
        const float x = response.pointer.x / cell, y = response.pointer.y / cell;
        if (x >= 0.0f && y >= 0.0f && x < static_cast<float>(p.width) && y < static_cast<float>(p.height)) {
            hoverCol = static_cast<int>(x);
            hoverRow = static_cast<int>(y);
            const LevelGenCell c = level_gen_cell(p, hoverCol, hoverRow);
            const std::string glyph = c.glyph == 0 || c.glyph == U' ' ? std::string("_") : level_gen_glyph_text(c);
            const Text tile = c.tile < 0 ? Text("editor.levelgen.cellEmpty"_k)
                                         : Text("editor.levelgen.cellTile"_k, Json{{"n", c.tile}});
            desc.tooltip = Text("editor.levelgen.cell"_k,
                                Json{{"c", hoverCol},
                                     {"r", hoverRow},
                                     {"glyph", glyph},
                                     {"tile", ui.strings().resolve(tile)},
                                     {"marker", c.marker ? ui.strings().resolve("editor.levelgen.cellMarker"_k)
                                                         : std::string()}});
        }
    }
    if (hoverCol != u.hoverCol || hoverRow != u.hoverRow) {
        u.hoverCol = hoverCol;
        u.hoverRow = hoverRow;
        ui.invalidate();
    }
    desc.canvas = std::move(canvas);
    host.named("levelgen:preview", node, true);
    ui.leaf("plan", desc);
    if (last.w <= 0.0f) ui.invalidate();  // a canvas with no size yet is drawn at the next build
}

// Every frame: the generation moves on while the section is on screen, and what the section says builds it again when
// it changed.
void Editor::update_level_gen_section() {
    if (!engine_ || !shell_) return;
    LevelGenUi& u = levelGenUi_;
    const bool shown = showInspector_ && shell_->shown("inspector");
    const bool fits = level_selected() || (selection_.size() == 1 && level_gen_fits(selected()));
    const bool inSight = u.sectionOpen && shown && fits;
    toolui::Ui& ui = shell_->ui();
    if (inSight != u.inSight) {
        u.inSight = inSight;
        if (!inSight) {
            // Nothing runs it out of sight: the job must not stay in the engine holding its solver memory.
            if (u.session.running()) u.session.cancel(level_gen_caller());
            u.askReplace = false;
        }
        ui.invalidate();
        wake_in(0.0, "inspector");
    }
    if (!shown) level_gen_drop_picture();
    if (!inSight) return;
    if (u.session.running()) {
        u.session.tick(level_gen_caller(), kFrameBudgetMs);
        if (!u.session.running()) u.sampleStale = true;  // finished: the solid tiles the plan colours with
        wake_in(0.0, "inspector");
    }
    level_gen_refresh_sample();
    if (reviewSeedsJob_.running()) wake_in(0.5, "inspector");

    std::size_t said = 1;
    const auto text = [&](const std::string& s) { mix(said, std::hash<std::string>{}(s)); };
    mix(said, static_cast<std::size_t>(u.session.state()));
    mix(said, static_cast<std::size_t>(u.session.revision()));
    mix(said, static_cast<std::size_t>(std::clamp(u.session.progress(), 0.0, 1.0) * 1000.0));
    mix(said, u.session.tries().size());
    text(u.session.notice());
    text(u.session.error());
    text(u.message);
    mix(said, static_cast<std::size_t>((u.messageBad ? 1 : 0) | (u.askReplace ? 2 : 0) | (u.selTilemap ? 4 : 0)));
    text(u.options.sampleEntity);
    text(u.options.sampleFile);
    text(u.options.model);
    text(u.options.extra);
    text(u.keepName);
    text(u.savePath);
    mix(said, static_cast<std::size_t>(u.options.width));
    mix(said, static_cast<std::size_t>(u.options.height));
    mix(said, static_cast<std::size_t>(u.options.seed));
    mix(said, static_cast<std::size_t>(u.options.n * 16 + u.options.symmetry * 2 + (u.options.periodic ? 1 : 0)));
    mix(said, static_cast<std::size_t>(play_));
    mix(said, static_cast<std::size_t>(review_.seedsCount));
    if (reviewSeedsJob_.running())
        mix(said, static_cast<std::size_t>(std::clamp(reviewSeedsJob_.elapsed_seconds(), 0.0, 1e9)) + 2);
    // The plan is as wide as the Inspector: another width is another size of cell.
    const float planWidth = ui.last_rect(u.planId).w / ui.scale();
    if (planWidth > 0.0f && std::fabs(planWidth - u.previewWidth) > 0.5f) ui.invalidate(), wake_in(0.0, "inspector");
    for (const int tile : u.solid) mix(said, static_cast<std::size_t>(tile));
    if (said != u.shown) {
        u.shown = said;
        ui.invalidate();
        wake_in(0.0, "inspector");
    }
}

}  // namespace fa::editor
