// Shared pieces of the level generators: see level_gen_common.h.
#include "level_gen_common.h"

namespace fa::level_gen_detail {

void bad_arg(const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", message, hint);
}

bool whole_number(const Json& v, long long& out) {
    if (v.is_number_integer() || v.is_number_unsigned()) {
        out = v.get<long long>();
        return true;
    }
    if (v.is_number_float()) {
        const double d = v.get<double>();
        if (d == std::floor(d) && std::fabs(d) < 9e15) {
            out = static_cast<long long>(d);
            return true;
        }
    }
    return false;
}

int int_arg(const Json& a, const char* key, int fallback, int lo, int hi, const std::string& hint) {
    if (!a.contains(key)) return fallback;
    long long v = 0;
    if (!whole_number(a[key], v))
        bad_arg(std::string("'") + key + "' must be a whole number, got " + describe_json_value(a[key]), hint);
    if (v < lo || v > hi)
        bad_arg(std::string("'") + key + "' is " + std::to_string(v) + " but it must be between " + std::to_string(lo) +
                    " and " + std::to_string(hi),
                hint);
    return int(v);
}

bool bool_arg(const Json& a, const char* key, bool fallback) {
    if (!a.contains(key)) return fallback;
    if (!a[key].is_boolean())
        bad_arg(std::string("'") + key + "' must be true or false, got " + describe_json_value(a[key]),
                std::string("Example: \"") + key + "\": true.");
    return a[key].get<bool>();
}

Json ascii_args_from(const Json& a, const Json& sample) {
    Json src = Json::object();
    if (sample.is_array()) {
        src["rows"] = sample;
    } else if (sample.is_object()) {
        src = sample;
    } else {  // a string with line breaks
        std::string text = sample.get<std::string>();
        Json rows = Json::array();
        std::size_t start = 0;
        while (start <= text.size()) {
            std::size_t nl = text.find('\n', start);
            std::string line = text.substr(start, nl == std::string::npos ? std::string::npos : nl - start);
            if (!line.empty() && line.back() == '\r') line.pop_back();
            if (nl == std::string::npos) {
                if (!line.empty()) rows.push_back(line);
                break;
            }
            rows.push_back(line);
            start = nl + 1;
        }
        src["rows"] = rows;
    }
    if (a.contains("legendFrom")) src["legendFrom"] = a["legendFrom"];
    if (a.contains("legend")) {
        if (!a["legend"].is_object())
            bad_arg("'legend' must be an object mapping one-character glyphs to a tile index or an object, got " +
                    describe_json_value(a["legend"]));
        Json merged = src.contains("legend") && src["legend"].is_object() ? src["legend"] : Json::object();
        for (auto it = a["legend"].begin(); it != a["legend"].end(); ++it) merged[it.key()] = it.value();
        src["legend"] = merged;
    }
    return src;
}

SampleData read_sample(Engine::Impl& I, const Json& a) {
    SampleData out;
    if (!a.contains("sample")) return out;
    const Json& s = a["sample"];
    out.present = true;
    const std::string hint = "`sample` is the id of an entity with a Tilemap, ASCII rows (an array of strings, or one "
                             "string with line breaks) with a `legend`, an object "
                             "{rows, legend?, legendFrom?} (the arguments of scene.place_ascii), or the path of a "
                             "JSON file with such an object.";

    Json asciiArgs;
    if (s.is_string()) {
        const std::string text = s.get<std::string>();
        if (text.empty()) bad_arg("'sample' is an empty string, so there is nothing to learn from", hint);
        if (text.find('\n') != std::string::npos) {
            asciiArgs = ascii_args_from(a, s);
            out.source = "the ASCII rows of `sample`";
        } else if (ends_with(to_lower(text), ".json")) {
            auto norm = fs::normalize_checked(text);
            if (!norm.ok()) bad_arg("'sample': " + norm.error().message, norm.error().hint);
            if (!fs::exists(norm.value())) {
                std::vector<std::string> jsons = fs::list("", true, ".json");
                throw CommandError(
                    "not_found",
                    "The sample file '" + norm.value() + "' does not exist. " + did_you_mean(norm.value(), jsons),
                    "It is a JSON file with scene.place_ascii arguments: {\"rows\": [...], \"legend\": {...}}.");
            }
            auto doc = load_json_file(norm.value());
            if (!doc.ok()) bad_arg("The sample file '" + norm.value() + "': " + doc.error().message, doc.error().hint);
            if (!doc->is_object() || !doc->contains("rows"))
                bad_arg("The sample file '" + norm.value() +
                            "' has no \"rows\": it is not a scene.place_ascii arguments file",
                        "Write {\"rows\": [\"#..#\", ...], \"legend\": {\"#\": 0}} in it.");
            asciiArgs = ascii_args_from(a, *doc);
            out.source = "the ASCII rows of '" + norm.value() + "'";
        } else {
            Entity e = I.world.find(text);
            if (!e) {
                std::vector<std::string> names;
                I.world.each<Tilemap>([&](Entity en, Tilemap&) { names.push_back(I.world.id_of(en)); });
                throw CommandError("not_found",
                                   "'sample' is '" + text + "': no entity has that id or name. " +
                                       did_you_mean(text, names),
                                   hint + " A single line of ASCII is not recognised as rows: pass an array [\"#..#\"] "
                                          "or add a line break.");
            }
            const Tilemap* tm = I.world.get<Tilemap>(e);
            if (!tm)
                bad_arg("Entity '" + text + "' has no Tilemap component, so it cannot be a sample",
                        "Pass the id of an entity with a Tilemap, or ASCII rows. " + hint);
            const TilemapGrid grid = tilemap_grid(*tm);
            if (grid.empty())
                bad_arg("The Tilemap of entity '" + text + "' is empty (0 x 0 tiles): there is nothing to learn from",
                        "Paint or import a small example level first (scene.place_ascii).");
            out.width = grid.width;
            out.height = grid.height;
            out.tiles = grid.tiles;
            out.terrains = tm->terrains;
            out.solidTiles = tm->solidTiles;
            out.source = "the Tilemap of entity '" + I.world.id_of(e) + "'";
            return out;
        }
    } else if (s.is_array() || s.is_object()) {
        asciiArgs = ascii_args_from(a, s);
        out.source = "the ASCII rows of `sample`";
    } else {
        bad_arg("'sample' must be an entity id, ASCII rows or an object, got " + describe_json_value(s), hint);
    }
    out.ascii = true;
    if (asciiArgs.is_object() && asciiArgs.contains("tilemap") && asciiArgs["tilemap"].is_object() &&
        asciiArgs["tilemap"].contains("solidTiles"))
        out.solidTiles = asciiArgs["tilemap"]["solidTiles"];
    out.glyphs = read_ascii_sample(asciiArgs);
    out.width = out.glyphs.width;
    out.height = out.glyphs.height;
    for (int g : out.glyphs.cells) out.tiles.push_back(out.glyphs.glyphs[std::size_t(g)].tile);
    return out;
}

std::string options_list(const ModelView& mv) {
    std::string out;
    int shown = 0;
    if (mv.glyph_symbols()) {
        for (const AsciiSampleGlyph& g : mv.sample->glyphs.glyphs) {
            if (g.placeOnly) continue;
            if (shown++ == 12) return out + ", ...";
            out += (out.empty() ? "'" : ", '") + g.glyph + "'";
        }
        return out;
    }
    std::set<int> tiles;
    for (int s = 0; s < mv.symbolCount; ++s) tiles.insert(mv.tile_of(s));
    for (int t : tiles) {
        if (shown++ == 12) return out + ", ...";
        out += (out.empty() ? "" : ", ") + std::to_string(t);
    }
    if (mv.tiled && mv.terrains) {
        std::string names;
        for (const Terrain& t : *mv.terrains) names += (names.empty() ? "'" : ", '") + t.name + "'";
        out += "; terrains " + names;
    }
    return out;
}

// `allowPlaceOnly`: a glyph that only the legend defines is accepted (for `constraints.place`); everywhere else it is refused, because the
// solver never produces it.
TileRefs resolve_refs(const ModelView& mv, const Json& v, const std::string& pointer, bool allowPlaceOnly) {
    TileRefs out;
    std::set<int> found;
    auto one = [&](const Json& r, const std::string& at) {
        std::vector<int> matched;
        std::string label;
        if (r.is_string()) {
            const std::string text = r.get<std::string>();
            if (mv.glyph_symbols()) {
                label = "'" + text + "'";
                std::vector<std::string> names;
                bool onlyInLegend = false;
                for (int s = 0; s < mv.symbolCount; ++s) {
                    if (mv.place_only(s) && !allowPlaceOnly) {
                        onlyInLegend = onlyInLegend || mv.sample->glyphs.glyphs[std::size_t(s)].glyph == text;
                        continue;  // not a name for the solver's tiles
                    }
                    names.push_back(mv.sample->glyphs.glyphs[std::size_t(s)].glyph);
                    if (names.back() == text) matched.push_back(s);
                }
                for (const AsciiSampleGlyph& g : mv.sample->glyphs.legendOnly)
                    onlyInLegend = onlyInLegend || g.glyph == text;
                if (matched.empty() && onlyInLegend)
                    bad_arg(at + ": the glyph '" + text +
                                "' is in the legend but the sample rows never draw it, so the solver never places it "
                                "and cannot count, fix or forbid it",
                            "Only `constraints.place` can put it in the level: {\"place\": [{\"tile\": \"" + text +
                                "\"}]}. To use it in the other constraints, draw it in the sample.");
                if (matched.empty())
                    bad_arg(at + ": the glyph '" + text +
                                "' is not in the sample, so the generated level never has it. " +
                                did_you_mean(text, names),
                            "Name a glyph of the sample (" + options_list(mv) + ") or a tile number.");
            } else if (mv.tiled && mv.terrains) {
                label = "terrain '" + text + "'";
                std::set<int> values;
                std::vector<std::string> names;
                for (const Terrain& t : *mv.terrains) {
                    names.push_back(t.name);
                    if (t.name != text) continue;
                    for (const auto& slot : t.slots)
                        for (int tv : slot) values.insert(tv);
                }
                for (int s = 0; s < mv.symbolCount; ++s)
                    if (values.count(mv.tile_of(s))) matched.push_back(s);
                if (matched.empty())
                    bad_arg(at + ": '" + text + "' is not a terrain of the rules. " + did_you_mean(text, names),
                            "Name a terrain (" + options_list(mv) + ") or a tile number.");
            } else {
                bad_arg(at + ": a glyph like '" + text +
                            "' only names a tile when the sample is ASCII rows; this model's tiles are numbers",
                        "Use the tile number (-1 = empty cell). Tiles: " + options_list(mv) + ".");
            }
        } else if (r.is_number_integer() || r.is_number_unsigned()) {
            const long long ref = r.get<long long>();
            label = ref < 0 ? "the empty tile" : "tile " + std::to_string(ref);
            // A plain index matches the tile however it is turned; a value with flip bits matches exactly that one.
            const bool exact = ref >= 0 && (ref & kTileFlagMask) != 0;
            for (int s = 0; s < mv.symbolCount; ++s) {
                if (mv.has_prefab(s)) continue;  // a glyph that spawns an object is named by its glyph
                if (mv.place_only(s) && !allowPlaceOnly) continue;
                const int t = mv.tile_of(s);
                const bool same =
                    ref < 0 ? t < 0 : (t >= 0 && (exact ? static_cast<long long>(t) == ref : tile_index(t) == ref));
                if (same) matched.push_back(s);
            }
            if (matched.empty())
                bad_arg(at + ": " + label + " is not in " + (mv.tiled ? "the tiled model" : "the sample") +
                            ", so the generated level never has it",
                        "Tiles here: " + options_list(mv) +
                            (mv.tiled
                                 ? ""
                                 : ". Draw it in the sample first (the generator only places what the sample shows)."));
        } else {
            bad_arg(at + ": a tile is a glyph (\"#\"), a tile number (3, -1 = empty)" +
                        std::string(mv.tiled ? " or a terrain name" : "") + ", got " + describe_json_value(r),
                    "Example: \"tile\": \"#\" for an ASCII sample, \"tile\": 3 for a tile number.");
        }
        found.insert(matched.begin(), matched.end());
        out.label += (out.label.empty() ? "" : "/") + label;
    };
    if (v.is_array()) {
        if (v.empty()) bad_arg(pointer + ": the list of tiles is empty", "List at least one tile, e.g. [\"#\"].");
        for (std::size_t i = 0; i < v.size(); ++i) one(v[i], pointer + "/" + std::to_string(i));
    } else {
        one(v, pointer);
    }
    out.symbols.assign(found.begin(), found.end());
    return out;
}

const char* where_name(PlaceRule::Where w) {
    return w == PlaceRule::Where::Farthest ? "farthest" : w == PlaceRule::Where::Nearest ? "nearest" : "random";
}

void unknown_keys(const Json& obj, const std::set<std::string>& known, const std::string& pointer) {
    std::vector<std::string> list(known.begin(), known.end());
    for (auto it = obj.begin(); it != obj.end(); ++it)
        if (!known.count(it.key()))
            bad_arg(pointer + ": unknown key '" + it.key() + "'. " + did_you_mean(it.key(), list),
                    "Keys here: " + join(list, ", ") + ".");
}

int cell_coord(const Json& v, const std::string& pointer, int lo, int hi, const char* what) {
    long long x = 0;
    if (!whole_number(v, x)) bad_arg(pointer + ": " + what + " must be a whole number, got " + describe_json_value(v));
    if (x < lo || x > hi)
        bad_arg(pointer + ": " + what + " is " + std::to_string(x) + " but the output has " + what + " 0.." +
                    std::to_string(hi),
                "Cells count from 0 at the top-left: x is the column, y the row.");
    return int(x);
}

void parse_cell(const Json& v, const std::string& pointer, int width, int height, int& x, int& y) {
    if (!v.is_array() || v.size() != 2)
        bad_arg(pointer + ": a cell is [x, y], got " + describe_json_value(v),
                "Example: [3, 0]. x is the column, y the row, from 0 at the top-left.");
    x = cell_coord(v[0], pointer + "/0", 0, width - 1, "x");
    y = cell_coord(v[1], pointer + "/1", 0, height - 1, "y");
}

Constraints parse_constraints(const Json& a, const ModelView& mv, int width, int height) {
    Constraints out;
    if (!a.contains("constraints")) return out;
    const Json& c = a["constraints"];
    const std::string base = "/constraints";
    if (!c.is_object())
        bad_arg(base + ": 'constraints' must be an object, got " + describe_json_value(c),
                "Example: "
                "{\"fixed\":[{\"at\":[1,1],\"tile\":\"@\"}],\"forbidden\":[\"%\"],\"required\":[\"$\"],\"counts\":[{"
                "\"tile\":\"E\",\"max\":3}],\"place\":[{\"tile\":\">\",\"where\":\"farthest\",\"from\":\"@\"}],"
                "\"border\":{\"tile\":\"#\"}}.");
    unknown_keys(c, {"fixed", "border", "forbidden", "required", "counts", "place", "repair"}, base);
    out.repair = bool_arg(c, "repair", true);
    auto list_of = [&](const char* key) -> const Json* {
        if (!c.contains(key)) return nullptr;
        if (!c[key].is_array()) bad_arg(base + "/" + key + ": must be an array, got " + describe_json_value(c[key]));
        return &c[key];
    };

    std::set<int> forbidden;
    std::vector<std::pair<std::set<int>, std::string>> forbiddenSources;
    if (const Json* f = list_of("forbidden"))
        for (std::size_t i = 0; i < f->size(); ++i) {
            const std::string at = base + "/forbidden/" + std::to_string(i);
            TileRefs r = resolve_refs(mv, (*f)[i], at);
            forbiddenSources.push_back({std::set<int>(r.symbols.begin(), r.symbols.end()), at});
            forbidden.insert(r.symbols.begin(), r.symbols.end());
        }
    auto forbidden_source = [&](int symbol) {
        for (const auto& src : forbiddenSources)
            if (src.first.count(symbol)) return src.second;
        return std::string();
    };

    // Fixed cells: the border first, explicit cells over it.
    struct Fixed {
        std::set<int> allowed;
        std::string pointer;
        std::string label;
        bool fromBorder = false;
    };
    std::map<int, Fixed> cells;  // output cell index -> what it may hold
    auto put = [&](int x, int y, const TileRefs& refs, const std::string& pointer, bool border) {
        const int index = y * width + x;
        auto it = cells.find(index);
        if (it == cells.end()) {
            if (cells.size() >= wfc::kMaxCellRules)
                bad_arg(pointer + ": more than " + std::to_string(wfc::kMaxCellRules) +
                            " cells are fixed (the limit of one level; each costs work on every attempt)",
                        "Fix only what the level needs (an entrance, an exit, a border or a small rect) and let the "
                        "sample fill the rest.");
            cells[index] = Fixed{std::set<int>(refs.symbols.begin(), refs.symbols.end()), pointer, refs.label, border};
            return;
        }
        if (it->second.fromBorder && !border) {  // an explicit cell replaces the border's
            it->second = Fixed{std::set<int>(refs.symbols.begin(), refs.symbols.end()), pointer, refs.label, false};
            return;
        }
        if (border) return;
        std::set<int> both;
        for (int s : refs.symbols)
            if (it->second.allowed.count(s)) both.insert(s);
        if (both.empty())
            bad_arg(pointer + ": the cell (" + std::to_string(x) + ", " + std::to_string(y) + ") is fixed to " +
                        refs.label + " here and to " + it->second.label + " at " + it->second.pointer +
                        ": no tile satisfies both",
                    "Give each cell one tile; a cell listed twice must share a tile.");
        it->second.allowed = both;
        it->second.pointer = pointer;
    };
    if (c.contains("border")) {
        const Json& b = c["border"];
        const std::string at = base + "/border";
        if (!b.is_object() || !b.contains("tile"))
            bad_arg(at + ": 'border' is {\"tile\": <tile>, \"thickness\": 1}, got " + describe_json_value(b),
                    "Example: \"border\": {\"tile\": \"#\"} walls in the edge of the level.");
        unknown_keys(b, {"tile", "thickness"}, at);
        TileRefs refs = resolve_refs(mv, b["tile"], at + "/tile");
        long long thickness = 1;
        if (b.contains("thickness") && !whole_number(b["thickness"], thickness))
            bad_arg(at + "/thickness: must be a whole number, got " + describe_json_value(b["thickness"]));
        if (thickness < 1 || thickness > std::min(width, height))
            bad_arg(at + "/thickness: is " + std::to_string(thickness) + " but it must be between 1 and " +
                    std::to_string(std::min(width, height)) + " for a " + std::to_string(width) + " x " +
                    std::to_string(height) + " level");
        for (int y = 0; y < height; ++y)
            for (int x = 0; x < width; ++x)
                if (x < thickness || y < thickness || x >= width - thickness || y >= height - thickness)
                    put(x, y, refs, at, true);
    }
    if (const Json* f = list_of("fixed"))
        for (std::size_t i = 0; i < f->size(); ++i) {
            const Json& e = (*f)[i];
            const std::string at = base + "/fixed/" + std::to_string(i);
            if (e.is_object()) unknown_keys(e, {"at", "rect", "tile"}, at);
            if (!e.is_object() || !e.contains("tile") || (e.contains("at") == e.contains("rect")))
                bad_arg(at +
                            ": a fixed entry is {\"at\": [x, y], \"tile\": <tile>} or {\"rect\": [x, y, width, "
                            "height], \"tile\": <tile>}, got " +
                            describe_json_value(e),
                        "Example: {\"at\":[1,1],\"tile\":\"@\"} puts the entrance at the top-left corner; give `at` or "
                        "`rect`, not both.");
            TileRefs refs = resolve_refs(mv, e["tile"], at + "/tile");
            if (e.contains("at")) {
                int x = 0, y = 0;
                parse_cell(e["at"], at + "/at", width, height, x, y);
                put(x, y, refs, at, false);
            } else {
                const Json& r = e["rect"];
                if (!r.is_array() || r.size() != 4)
                    bad_arg(at + "/rect: a rect is [x, y, width, height], got " + describe_json_value(r),
                            "Example: [0, 0, 8, 1] is the top row's first 8 cells.");
                int x = cell_coord(r[0], at + "/rect/0", 0, width - 1, "x");
                int y = cell_coord(r[1], at + "/rect/1", 0, height - 1, "y");
                long long w = 0, h = 0;
                if (!whole_number(r[2], w) || !whole_number(r[3], h) || w < 1 || h < 1 || x + w > width ||
                    y + h > height)
                    bad_arg(at + "/rect: the rect " + describe_json_value(r) +
                            " must have a width and height of at least 1 and stay inside the " + std::to_string(width) +
                            " x " + std::to_string(height) + " level");
                for (int yy = y; yy < y + int(h); ++yy)
                    for (int xx = x; xx < x + int(w); ++xx) put(xx, yy, refs, at, false);
            }
        }
    for (const auto& kv : cells) {
        const int x = kv.first % width, y = kv.first / width;
        std::vector<int> allowed;
        for (int s : kv.second.allowed)
            if (!forbidden.count(s)) allowed.push_back(s);
        if (allowed.empty()) {
            const std::string other = forbidden_source(*kv.second.allowed.begin());
            bad_arg(kv.second.pointer + ": the cell (" + std::to_string(x) + ", " + std::to_string(y) +
                        ") is fixed to " + kv.second.label + ", which is also forbidden" +
                        (other.empty() ? std::string() : " at " + other),
                    "Remove it from `forbidden` or fix the cell to another tile.");
        }
        out.cellRules.push_back({x, y, allowed, kv.second.pointer});
    }
    out.fixedCells = int(cells.size());
    out.forbidden.assign(forbidden.begin(), forbidden.end());

    // Counts: `required` is a minimum of one, `counts` says min and max.
    long long sumMin = 0;
    const long long cellsTotal = static_cast<long long>(width) * height;
    std::vector<std::pair<std::set<int>, std::string>> minSets;
    auto add_count = [&](const TileRefs& refs, long long mn, long long mx, const std::string& at) {
        std::vector<int> usable;
        for (int s : refs.symbols)
            if (!forbidden.count(s)) usable.push_back(s);
        if (usable.empty() && mn > 0)
            bad_arg(at + ": " + refs.label + " must appear at least " + std::to_string(mn) +
                        " time(s) but it is also forbidden at " + forbidden_source(refs.symbols.front()),
                    "Remove it from `forbidden`, or from `required` / `counts`.");
        wfc::CountRule rule;
        rule.symbols = refs.symbols;
        // Both fit the output (a minimum above it was refused by the caller); a maximum above it is the same as no maximum.
        rule.min = int(std::min(mn, cellsTotal));
        rule.max = mx < 0 ? -1 : int(std::min(mx, cellsTotal));
        rule.name = refs.label + " (" + at + ")";
        out.counts.push_back(rule);
        out.countLabels.push_back(refs.label);
        if (mn > 0) {
            sumMin += mn;
            minSets.push_back({std::set<int>(refs.symbols.begin(), refs.symbols.end()), at});
        }
    };
    if (const Json* r = list_of("required"))
        for (std::size_t i = 0; i < r->size(); ++i) {
            const std::string at = base + "/required/" + std::to_string(i);
            add_count(resolve_refs(mv, (*r)[i], at), 1, -1, at);
        }
    if (const Json* k = list_of("counts"))
        for (std::size_t i = 0; i < k->size(); ++i) {
            const Json& e = (*k)[i];
            const std::string at = base + "/counts/" + std::to_string(i);
            if (e.is_object()) unknown_keys(e, {"tile", "min", "max"}, at);
            if (!e.is_object() || !e.contains("tile") || (!e.contains("min") && !e.contains("max")))
                bad_arg(at + ": a count is {\"tile\": <tile>, \"min\": 1, \"max\": 3} with `min`, `max` or both, got " +
                            describe_json_value(e),
                        "Example: {\"tile\":\"E\",\"max\":3} allows at most 3 enemies; "
                        "{\"tile\":\"$\",\"min\":2,\"max\":5} wants 2 to 5 treasures.");
            long long mn = 0, mx = -1;
            if (e.contains("min") && (!whole_number(e["min"], mn) || mn < 0))
                bad_arg(at + "/min: must be a whole number of 0 or more, got " + describe_json_value(e["min"]));
            if (e.contains("max") && (!whole_number(e["max"], mx) || mx < 0))
                bad_arg(at + "/max: must be a whole number of 0 or more, got " + describe_json_value(e["max"]));
            if (mx >= 0 && mn > mx)
                bad_arg(at + ": min " + std::to_string(mn) + " is greater than max " + std::to_string(mx),
                        "Make min at most max.");
            if (mn > cellsTotal)
                bad_arg(at + "/min: " + std::to_string(mn) + " cells are required but the output has only " +
                            std::to_string(cellsTotal),
                        "Ask for a bigger `size` or a smaller min.");
            add_count(resolve_refs(mv, e["tile"], at + "/tile"), mn, mx, at);
        }
    // Minimums of tiles that exclude each other add up: they must fit in the output.
    bool disjoint = true;
    for (std::size_t i = 0; i < minSets.size() && disjoint; ++i)
        for (std::size_t j = i + 1; j < minSets.size() && disjoint; ++j)
            for (int s : minSets[i].first)
                if (minSets[j].first.count(s)) {
                    disjoint = false;
                    break;
                }
    if (disjoint && sumMin > cellsTotal)
        bad_arg(base + ": the minimums add up to " + std::to_string(sumMin) + " cells but the output has only " +
                    std::to_string(cellsTotal),
                "Ask for a bigger `size` or lower the minimums in `required` and `counts`.");

    // Place: markers put in the finished level, after the solver, by where they are.
    if (const Json* pl = list_of("place")) {
        const bool hasReach = a.contains("reachability") && a["reachability"].is_object();
        const bool reachFrom = hasReach && a["reachability"].contains("from");
        if (pl->size() > kMaxPlaceRules)
            bad_arg(base + "/place: " + std::to_string(pl->size()) + " entries, more than the limit of " +
                        std::to_string(kMaxPlaceRules),
                    "Give `count` to place several cells of one tile in one entry.");
        std::set<int> placedBefore;  // symbols an earlier entry writes: a later entry may name them in `from` / `on`
        for (std::size_t i = 0; i < pl->size(); ++i) {
            const Json& e = (*pl)[i];
            const std::string at = base + "/place/" + std::to_string(i);
            if (e.is_object()) unknown_keys(e, {"tile", "count", "where", "from", "on"}, at);
            if (!e.is_object() || !e.contains("tile"))
                bad_arg(at +
                            ": a place entry is {\"tile\": <tile>, \"count\": 1, \"where\": "
                            "\"farthest\"|\"nearest\"|\"random\", \"from\": <tile>, \"on\": <tiles>}, got " +
                            describe_json_value(e),
                        "Example: {\"tile\":\">\",\"where\":\"farthest\",\"from\":\"@\"} puts one exit as far (by "
                        "walking) from the entrance as the level allows.");
            PlaceRule rule;
            rule.pointer = at;
            TileRefs tile = resolve_refs(mv, e["tile"], at + "/tile", true);
            if (tile.symbols.size() != 1) {
                std::string names;
                for (int s : tile.symbols)
                    names += (names.empty() ? "" : ", ") +
                             (mv.glyph_symbols() ? "'" + mv.sample->glyphs.glyphs[std::size_t(s)].glyph + "'"
                                                 : std::to_string(mv.tile_of(s)));
                bad_arg(at + "/tile: " + tile.label + " names " + std::to_string(tile.symbols.size()) +
                            " tiles of the model (" + names + "), but a place entry writes exactly one",
                        "Name one glyph or tile number: the one the finished level should hold.");
            }
            rule.symbol = tile.symbols.front();
            rule.label = tile.label;
            if (e.contains("count")) {
                long long n = 0;
                if (!whole_number(e["count"], n) || n < 1 || n > kMaxPlaceCount)
                    bad_arg(at + "/count: must be a whole number between 1 and " + std::to_string(kMaxPlaceCount) +
                                ", got " + describe_json_value(e["count"]),
                            "Example: \"count\": 3.");
                if (n > cellsTotal)
                    bad_arg(at + "/count: " + std::to_string(n) + " cells are placed but the output has only " +
                                std::to_string(cellsTotal),
                            "Ask for a bigger `size` or a smaller count.");
                rule.count = int(n);
            }
            if (e.contains("where")) {
                const std::vector<std::string> options{"farthest", "nearest", "random"};
                if (!e["where"].is_string() ||
                    std::find(options.begin(), options.end(), e["where"].get<std::string>()) == options.end())
                    bad_arg(at + "/where: must be \"farthest\", \"nearest\" or \"random\", got " +
                                describe_json_value(e["where"]) +
                                (e["where"].is_string() ? ". " + did_you_mean(e["where"].get<std::string>(), options)
                                                        : std::string()),
                            "farthest / nearest: the walking distance from `from` (or reachability.from); random: any "
                            "qualifying cell, drawn from the level's seed.");
                const std::string w = e["where"].get<std::string>();
                rule.where = w == "farthest"  ? PlaceRule::Where::Farthest
                             : w == "nearest" ? PlaceRule::Where::Nearest
                                              : PlaceRule::Where::Random;
            }
            auto refs_of = [&](const char* key, std::vector<int>& symbols, std::string& label) {
                TileRefs r = resolve_refs(mv, e[key], at + "/" + key, true);
                for (int s : r.symbols)
                    if (mv.place_only(s) && !placedBefore.count(s))
                        bad_arg(at + "/" + key + ": '" + mv.sample->glyphs.glyphs[std::size_t(s)].glyph +
                                    "' is only in the legend, so no cell holds it unless an EARLIER place entry puts "
                                    "it there",
                                "Put the entry that places it before this one, or draw the glyph in the sample.");
                symbols = r.symbols;
                label = r.label;
            };
            if (e.contains("from")) {
                if (!hasReach)
                    bad_arg(at + "/from: distances are walked, which needs the level's walkable tiles",
                            "Add `reachability` (for instance {\"from\":[1,1],\"solidTiles\":[0]}).");
                refs_of("from", rule.fromSymbols, rule.fromLabel);
                rule.hasFromTile = true;
                if (std::find(rule.fromSymbols.begin(), rule.fromSymbols.end(), rule.symbol) != rule.fromSymbols.end())
                    bad_arg(at + "/from: " + rule.fromLabel + " includes the tile being placed (" + rule.label +
                                "): a marker cannot be measured from itself",
                            "Name the tile the distance starts at, e.g. the entrance.");
            }
            if (e.contains("on")) {
                refs_of("on", rule.onSymbols, rule.onLabel);
                rule.hasOn = true;
            }
            if (rule.where != PlaceRule::Where::Random && !hasReach)
                bad_arg(at + "/where: \"" + where_name(rule.where) +
                            "\" measures the walking distance, which needs `reachability` (it says which tiles block "
                            "the way)",
                        "Add \"reachability\": {\"from\":[1,1],\"solidTiles\":[0]}, or use \"where\": \"random\" with "
                        "`on`.");
            if (rule.where != PlaceRule::Where::Random && !rule.hasFromTile && !reachFrom)
                bad_arg(at + ": \"" + where_name(rule.where) + "\" needs a place to measure from",
                        "Add `from` (a tile, e.g. \"@\") to this entry, or \"from\": [x, y] to `reachability`.");
            if (!rule.hasOn && !hasReach)
                bad_arg(at + ": there is nothing to say which cells may be replaced",
                        "Add \"on\": [\"tile\", ...] (the tiles this marker may replace, e.g. the floor), or "
                        "`reachability` (then any walkable cell qualifies).");
            placedBefore.insert(rule.symbol);
            out.place.push_back(std::move(rule));
        }
    }
    return out;
}

ReachSpec parse_reachability(const Json& a, const ModelView& mv, const SampleData& sample, const Tilemap* into,
                             const Constraints& cons, int width, int height) {
    ReachSpec spec;
    if (!a.contains("reachability")) return spec;
    const Json& r = a["reachability"];
    const std::string base = "/reachability";
    if (!r.is_object())
        bad_arg(
            base + ": 'reachability' must be an object, got " + describe_json_value(r),
            "Example: {\"from\":[1,1],\"to\":[[30,18]],\"toTiles\":[\"$\"],\"allConnected\":true,\"solidTiles\":[0]}.");
    unknown_keys(r, {"from", "to", "toTiles", "allConnected", "solidTiles", "costs", "diagonals"}, base);
    spec.enabled = true;
    if (r.contains("from")) {
        parse_cell(r["from"], base + "/from", width, height, spec.fromX, spec.fromY);
        spec.hasFrom = true;
    }
    if (r.contains("to")) {
        const Json& t = r["to"];
        if (!t.is_array() || t.empty())
            bad_arg(base + "/to: must be one cell [x, y] or a list of cells [[x, y], ...], got " +
                    describe_json_value(t));
        auto push = [&](const Json& c, const std::string& at) {
            int x = 0, y = 0;
            parse_cell(c, at, width, height, x, y);
            spec.toCells.push_back({x, y});
        };
        if (t[0].is_number())
            push(t, base + "/to");
        else
            for (std::size_t i = 0; i < t.size(); ++i) push(t[i], base + "/to/" + std::to_string(i));
    }
    if (r.contains("toTiles")) {
        TileRefs refs = resolve_refs(mv, r["toTiles"], base + "/toTiles");
        spec.toSymbols = refs.symbols;
        spec.toLabel = refs.label;
    }
    spec.allConnected = bool_arg(r, "allConnected", false);
    spec.diagonals = bool_arg(r, "diagonals", false);
    if ((!spec.toCells.empty() || !spec.toSymbols.empty()) && !spec.hasFrom)
        bad_arg(base + ": `to` and `toTiles` need a start: add \"from\": [x, y]",
                "Example: {\"from\":[1,1],\"to\":[[30,18]]} checks that the exit can be reached from the entrance.");
    if (!spec.hasFrom && !spec.allConnected)
        bad_arg(base + ": it checks nothing: give `from` with `to` / `toTiles`, or \"allConnected\": true",
                "Example: {\"from\":[1,1],\"to\":[[30,18]]}.");

    // Which tiles block: the call's own list, else the Tilemap the level goes into, else the sample's.
    const Json* solid = nullptr;
    if (r.contains("solidTiles")) {
        if (!r["solidTiles"].is_array())
            bad_arg(base + "/solidTiles: must be a list of tile numbers, got " + describe_json_value(r["solidTiles"]),
                    "Example: \"solidTiles\": [0, 2].");
        solid = &r["solidTiles"];
    } else if (into && into->solidTiles.is_array() && !into->solidTiles.empty()) {
        solid = &into->solidTiles;
    } else if (sample.solidTiles.is_array() && !sample.solidTiles.empty()) {
        solid = &sample.solidTiles;
    }
    if (!solid)
        bad_arg(base + ": it needs to know which tiles block the way and none were found (no `solidTiles` here, in the "
                       "`into` Tilemap or in the sample)",
                "Add \"solidTiles\": [0] (the tile numbers that are walls) to `reachability`, or set "
                "Tilemap.solidTiles on `into`. Those are the rules nav.find_tile_path uses on the finished level too.");
    for (const Json& j : *solid) {
        long long v = 0;
        if (!whole_number(j, v)) bad_arg(base + "/solidTiles: tile numbers only, got " + describe_json_value(j));
        if (v < -1 || v > std::numeric_limits<int>::max())
            bad_arg(base + "/solidTiles: the tile number " + std::to_string(v) + " is out of range",
                    "Tile numbers are 0 or more (-1 is the empty cell).");
        spec.rules.solid.push_back(tile_index(int(v)));
    }
    if (r.contains("costs")) {
        const Json& c = r["costs"];
        if (!c.is_object())
            bad_arg(
                base + "/costs: must be {\"<tile>\": cost | null}, got " + describe_json_value(c),
                "Same as nav.find_tile_path: {\"3\": 2.5, \"7\": null}; null blocks, key \"-1\" is the empty cell.");
        for (auto it = c.begin(); it != c.end(); ++it) {
            long long key = 0;
            try {
                key = std::stoll(it.key());
            } catch (...) {
                bad_arg(base + "/costs: the key '" + it.key() + "' is not a tile number",
                        "Keys are tile numbers as text: {\"3\": 2.5}.");
            }
            if (key < -1 || key > kTileIndexMask)
                bad_arg(base + "/costs: the tile number " + it.key() + " is out of range");
            // null blocks; a cost is read as a double and must be a finite number of 0 or more that a float can hold (a negative one
            // blocks in nav.find_tile_path, here it is refused: say null)
            float v = -1.0f;
            if (!it.value().is_null()) {
                const std::string at = base + "/costs/" + it.key();
                if (!it.value().is_number())
                    bad_arg(at + ": a cost is a number of 0 or more, or null to block; got " +
                                describe_json_value(it.value()),
                            "Example: {\"3\": 2.5, \"7\": null}.");
                const double d = it.value().get<double>();
                if (!std::isfinite(d) || d < 0.0 || d > double(std::numeric_limits<float>::max()))
                    bad_arg(at + ": the cost " + describe_json_value(it.value()) +
                                " is not a finite number of 0 or more",
                            "Use null to block a tile, or a cost such as 2.5 (entering the tile counts that much, a "
                            "plain tile counts 1).");
                v = float(d);
            }
            spec.rules.costs.push_back({int(key), v});
        }
        spec.rules.sort_costs();
    }

    // A cell that is fixed to a blocking tile cannot be a start or a goal.
    if (!mv.tiled) {
        // Blocked as nav.find_tile_path sees it: a solid tile is walkable again when `costs` gives it a cost.
        auto fixed_solid = [&](int x, int y) {
            for (const wfc::CellRule& rule : cons.cellRules) {
                if (rule.x != x || rule.y != y) continue;
                for (int s : rule.allowed)
                    if (spec.rules.cost(tile_index(mv.tile_of(s))) >= 0.0f) return false;
                return true;
            }
            return false;
        };
        auto check = [&](int x, int y, const std::string& at) {
            if (fixed_solid(x, y))
                bad_arg(at + ": the cell (" + std::to_string(x) + ", " + std::to_string(y) +
                            ") is fixed to a tile that blocks the way, so nothing can stand or arrive there",
                        "Fix it to a walkable tile, or take the tile out of `solidTiles`.");
        };
        if (spec.hasFrom) check(spec.fromX, spec.fromY, base + "/from");
        for (std::size_t i = 0; i < spec.toCells.size(); ++i)
            check(spec.toCells[i].first, spec.toCells[i].second,
                  base + "/to" + (spec.toCells.size() > 1 ? "/" + std::to_string(i) : std::string()));
    }
    return spec;
}

// The glyphs `constraints.place` names that the legend defines but the sample rows do not draw join the sample's glyphs (as symbols no pattern
// holds), so the generated level can hold them. Only the ones named in a place entry: nothing else of the legend becomes a symbol.
void adopt_place_glyphs(SampleData& sample, const Json& a) {
    if (!sample.ascii || !a.contains("constraints") || !a["constraints"].is_object() ||
        !a["constraints"].contains("place") || !a["constraints"]["place"].is_array())
        return;
    std::set<std::string> named;
    auto take = [&](const Json& v) {
        if (v.is_string())
            named.insert(v.get<std::string>());
        else if (v.is_array())
            for (const Json& item : v)
                if (item.is_string()) named.insert(item.get<std::string>());
    };
    for (const Json& e : a["constraints"]["place"])
        if (e.is_object())
            for (const char* key : {"tile", "from", "on"})
                if (e.contains(key)) take(e[key]);
    for (const AsciiSampleGlyph& g : sample.glyphs.legendOnly) {
        if (!named.count(g.glyph)) continue;
        bool drawn = false;
        for (const AsciiSampleGlyph& d : sample.glyphs.glyphs) drawn = drawn || d.glyph == g.glyph;
        if (!drawn) sample.glyphs.glyphs.push_back(g);
    }
}

std::string cell_text(int x, int y) { return "(" + std::to_string(x) + ", " + std::to_string(y) + ")"; }

GridJudgement judge_filled_grid(std::vector<int>& cells, std::uint64_t seed, const Constraints& cons,
                                const ReachSpec& reach, int width, int height, int symbolCount,
                                std::function<int(int)> tileOf, std::function<void(std::vector<int>&)> retile,
                                std::function<std::string(int)> nameOf) {
    GridJudgement out;
    auto symbol_text = [&](int s) { return nameOf ? nameOf(s) : "symbol " + std::to_string(s); };
    const std::int64_t chunk = std::int64_t(1) << 16;
    const std::size_t cellCount = std::size_t(std::max(width, 0)) * std::size_t(std::max(height, 0));
    if (cells.size() != cellCount) {
        out.why = "the grid holds " + std::to_string(cells.size()) + " cells but " + std::to_string(width) + " x " +
                  std::to_string(height) + " are expected";
        return out;
    }
    for (int s : cells)
        FA_ASSERT(s >= 0 && s < symbolCount, "judge_filled_grid: a grid symbol is outside 0..symbolCount");
    if (!cons.place.empty()) {
        PlaceFinish finish(cons.place, reach, cons.cellRules, width, height, tileOf, retile);
        finish.begin(cells, seed);
        wfc::GridCheck::Verdict v = wfc::GridCheck::Verdict::More;
        while (v == wfc::GridCheck::Verdict::More) v = finish.step(chunk, out.why, out.work);
        out.placeReport = finish.report;
        if (v == wfc::GridCheck::Verdict::Refused) return out;
    }
    for (const wfc::CellRule& rule : cons.cellRules) {
        if (rule.x < 0 || rule.y < 0 || rule.x >= width || rule.y >= height) {
            out.why = (rule.label.empty() ? std::string("a cell rule") : rule.label) + ": cell " +
                      cell_text(rule.x, rule.y) + " is outside the " + std::to_string(width) + " x " +
                      std::to_string(height) + " grid";
            return out;
        }
        const int s = cells[std::size_t(rule.y) * std::size_t(width) + std::size_t(rule.x)];
        if (std::find(rule.allowed.begin(), rule.allowed.end(), s) == rule.allowed.end()) {
            out.why = (rule.label.empty() ? std::string("a cell rule") : rule.label) + ": cell " +
                      cell_text(rule.x, rule.y) + " holds " + symbol_text(s) + ", which it does not allow";
            return out;
        }
    }
    out.work += std::int64_t(cellCount);
    for (int s : cells) {
        if (std::find(cons.forbidden.begin(), cons.forbidden.end(), s) != cons.forbidden.end()) {
            out.why = "the grid holds " + symbol_text(s) + ", which is forbidden";
            return out;
        }
    }
    for (const wfc::CountRule& rule : cons.counts) {
        long long n = 0;
        for (int s : cells)
            if (std::find(rule.symbols.begin(), rule.symbols.end(), s) != rule.symbols.end()) ++n;
        out.work += std::int64_t(cellCount);
        std::string name = rule.name;  // the solver's own words (wfc.cpp counts_chunk)
        if (name.empty()) {
            name = "symbol";
            for (std::size_t i = 0; i < rule.symbols.size(); ++i)
                name += (i == 0 ? " " : ", ") + std::to_string(rule.symbols[i]);
        }
        if (n < rule.min) {
            out.why = "only " + std::to_string(n) + " cell(s) hold " + name + ", at least " + std::to_string(rule.min) +
                      " are required";
            return out;
        }
        if (rule.max >= 0 && n > rule.max) {
            out.why =
                std::to_string(n) + " cells hold " + name + ", at most " + std::to_string(rule.max) + " are allowed";
            return out;
        }
    }
    if (reach.enabled) {
        ReachCheck check(reach, width, height, tileOf, retile);
        check.begin(cells);
        wfc::GridCheck::Verdict v = wfc::GridCheck::Verdict::More;
        while (v == wfc::GridCheck::Verdict::More) v = check.step(chunk, out.why, out.work);
        out.reachReport = check.report;
        if (v == wfc::GridCheck::Verdict::Refused) return out;
    }
    out.accepted = true;
    return out;
}

}  // namespace fa::level_gen_detail
