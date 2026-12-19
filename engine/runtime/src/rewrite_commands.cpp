// tilemap.rewrite: a grid of logic values rewritten by the rules of a factoria.rewrite/1 document (fa/scene/tile_rewrite.h).
// This file reads the arguments (the rules inline or from a project file, the grid as ASCII rows or from the logic layer of a
// Tilemap), checks them with errors that teach, runs the program to its end and returns the rows (and the filmstrip) and/or
// writes the result into the logic layer of a Tilemap. The rewriting itself, and its determinism rules, live in the scene module.
#include <algorithm>
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <vector>

#include "engine_impl.h"
#include "level_gen_common.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/core/utf8.h"
#include "fa/scene/tile_rewrite.h"
#include "fa/scene/tilemap.h"

namespace fa {

using namespace level_gen_detail;

namespace {

constexpr long long kMaxWorkLimit = 100'000'000'000;
constexpr int kMaxCommandFrames = 64;  // `frames`: a filmstrip is meant to be looked at

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

// The names a Tilemap gives to logic values (Tilemap.rules.values) that are numbers; anything else is left for
// tilemap.check_rules to report.
std::map<std::string, int> tilemap_value_names(const Tilemap& tm) {
    std::map<std::string, int> out;
    if (!tm.rules.is_object() || !tm.rules.contains("values") || !tm.rules["values"].is_object()) return out;
    for (auto it = tm.rules["values"].begin(); it != tm.rules["values"].end(); ++it) {
        long long n = 0;
        if (it.value().is_number() && whole_number(it.value(), n))
            out[it.key()] = int(std::clamp<long long>(n, -1, 1 << 30));
    }
    return out;
}

// One argument of the form "an entity with a Tilemap": returns the entity and its Tilemap.
Tilemap& tilemap_arg(Engine::Impl& I, const Json& a, const char* key, Entity& e) {
    if (!a[key].is_string())
        bad_arg(std::string("'") + key + "' must be the id of an entity with a Tilemap, got " +
                    describe_json_value(a[key]),
                "Example: \"" + std::string(key) + "\": \"tilemap\" (scene.place_ascii names its entity 'tilemap').");
    e = need_entity(I.world, a, key);
    Tilemap* tm = I.world.get<Tilemap>(e);
    if (!tm)
        bad_arg("Entity '" + a[key].get<std::string>() + "' (argument '" + key + "') has no Tilemap component",
                "Pass the id of the entity that holds the Tilemap.");
    return *tm;
}

// The rewrite document: `rules` (inline) or `file` (a project path of a *.rewrite.json). `where` says in messages what the
// pointers of the document are relative to.
struct Document {
    Json json;
    std::string where;  // "/rules" for inline rules, "'rules/cave.rewrite.json'" for a file
    bool inlineRules = true;
};

Document read_document(const Json& a) {
    const bool hasRules = a.contains("rules"), hasFile = a.contains("file");
    if (hasRules == hasFile)
        bad_arg(
            hasRules ? "Give `rules` OR `file`, not both" : "Missing the rewrite rules: give `rules` or `file`",
            "`rules` is the document itself ({\"rules\": {...}, \"program\": [...]}); `file` is the project path of "
            "a rewrite document, e.g. \"rules/cave.rewrite.json\". Example: {\"rules\": {\"rules\": {\"grow\": "
            "{\"from\": [\"water .\"], \"to\": [\"water water\"], \"rotate\": true}}, \"program\": [{\"apply\": "
            "\"grow\", \"times\": 10}]}, \"grid\": [\".....\", \"..~..\"], \"legend\": {\"~\": 1}, \"seed\": 7}.");
    Document d;
    if (hasRules) {
        if (!a["rules"].is_object())
            bad_arg("/rules must be a rewrite document (an object with \"rules\" and \"program\"), got " +
                        describe_json_value(a["rules"]),
                    "To read a document from a file pass `file` instead.");
        d.json = a["rules"];
        d.where = "/rules";
        return d;
    }
    if (!a["file"].is_string())
        bad_arg("/file must be the project path of a *.rewrite.json file, got " + describe_json_value(a["file"]),
                "Example: \"file\": \"rules/cave.rewrite.json\".");
    auto norm = fs::normalize_checked(a["file"].get<std::string>());
    if (!norm.ok()) bad_arg("/file: " + norm.error().message, norm.error().hint);
    if (!fs::exists(norm.value())) {
        std::vector<std::string> names;
        for (const std::string& f : fs::list("", true, ".json"))
            if (ends_with(to_lower(f), ".rewrite.json")) names.push_back(f);
        throw CommandError(
            "not_found",
            "/file: the rewrite file '" + norm.value() + "' does not exist. " + did_you_mean(norm.value(), names),
            "Rewrite documents are named <name>.rewrite.json (format \"factoria.rewrite/1\"; docs: `factoria docs "
            "ai-guide-tilemaps-generate`, \"Rewrite rules\").");
    }
    auto doc = load_json_file(norm.value());
    if (!doc.ok()) bad_arg("/file: '" + norm.value() + "': " + doc.error().message, doc.error().hint);
    d.json = std::move(doc.value());
    d.where = "'" + norm.value() + "'";
    d.inlineRules = false;
    return d;
}

// An error of parse_rewrite() or of the run says where it is as a pointer into the document: put it in front of the
// document's own name, so that it reads as a pointer into the ARGUMENTS for inline rules.
std::string located(const Document& d, const std::string& message) {
    if (!message.empty() && message[0] == '/') return d.inlineRules ? d.where + message : d.where + " " + message;
    return d.where + ": " + message;
}

// The glyphs of the ASCII form: the legend's, then the first letter of a value's name, then a palette.
class Glyphs {
public:
    explicit Glyphs(const std::map<std::string, int>& legend) {
        for (const auto& kv : legend) {
            reserved_.insert(kv.first);
            if (!byValue_.count(kv.second)) byValue_[kv.second] = kv.first;
        }
        if (!byValue_.count(0) && !reserved_.count(".")) {
            byValue_[0] = ".";
            reserved_.insert(".");
        }
    }
    const std::string& of(int value, const std::map<std::string, int>& names) {
        auto it = byValue_.find(value);
        if (it != byValue_.end()) return it->second;
        std::string g;
        for (const auto& kv : names) {  // the first name (by name) of this value, if its first character is free
            if (kv.second != value || kv.first.empty()) continue;
            const char c = kv.first[0];
            const std::string cand(1, c);
            if (((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')) &&
                !reserved_.count(cand)) {
                g = cand;
                break;
            }
        }
        if (g.empty()) g = next_palette();
        reserved_.insert(g);
        return byValue_.emplace(value, g).first->second;
    }
    // glyph -> value of everything handed out (and the legend's entries that were used)
    const std::map<int, std::string>& used() const { return byValue_; }

private:
    std::string next_palette() {
        static const std::string kFirst =
            "#%=+*~^@&$:;-_|!?<>/ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        for (;;) {
            const std::string g = paletteIndex_ < kFirst.size()
                                      ? std::string(1, kFirst[paletteIndex_])
                                      : utf8_encode(char32_t(0x100 + (paletteIndex_ - kFirst.size())));
            ++paletteIndex_;
            if (!reserved_.count(g)) return g;
        }
    }
    std::set<std::string> reserved_;
    std::map<int, std::string> byValue_;
    std::size_t paletteIndex_ = 0;
};

// legend: glyph (one character) -> a number 0..65535 or the name of a value of the document.
std::map<std::string, int> read_legend(const Json& a, const std::map<std::string, int>& names) {
    std::map<std::string, int> out;
    if (!a.contains("legend")) return out;
    const std::string hint =
        "Example: \"legend\": {\"#\": 2, \"~\": \"water\"} (a number 0..65535, or a name from the document's "
        "\"values\"). '.' is 0 unless the legend says otherwise.";
    if (!a["legend"].is_object())
        bad_arg("/legend must be an object {glyph: value}, got " + describe_json_value(a["legend"]), hint);
    for (auto it = a["legend"].begin(); it != a["legend"].end(); ++it) {
        const std::string at = "/legend/" + it.key();
        if (utf8_decode(it.key()).size() != 1) bad_arg(at + ": a glyph is ONE character, got '" + it.key() + "'", hint);
        long long n = 0;
        if (it.value().is_number()) {
            if (!whole_number(it.value(), n) || n < 0 || n > 65535)
                bad_arg(at + " is " + describe_json_value(it.value()) + ", not a value from 0 to 65535", hint);
        } else if (it.value().is_string()) {
            const std::string name = it.value().get<std::string>();
            auto f = names.find(name);
            if (f == names.end()) {
                std::vector<std::string> list;
                for (const auto& kv : names) list.push_back(kv.first);
                bad_arg(at + ": '" + name + "' is not a value name. " + did_you_mean(name, list),
                        "Name the values in the rewrite document's \"values\" (or the Tilemap's rules.values), or "
                        "write the number.");
            }
            n = f->second;
        } else {
            bad_arg(at + " is " + describe_json_value(it.value()) + ", not a value", hint);
        }
        out[it.key()] = int(n);
    }
    return out;
}

RewriteGrid grid_from_rows(const Json& a, const std::map<std::string, int>& legend) {
    const std::string hint =
        "`grid` is ASCII rows (an array of strings, or one string with line breaks), every row the same length, with a "
        "`legend` {glyph: value}. Example: \"grid\": [\"....\", \".~..\"], \"legend\": {\"~\": 1}.";
    std::vector<std::string> rows;
    const Json& g = a["grid"];
    if (g.is_string()) {
        std::string cur;
        for (char c : g.get<std::string>()) {
            if (c == '\r') continue;
            if (c == '\n') {
                rows.push_back(cur);
                cur.clear();
            } else {
                cur += c;
            }
        }
        if (!cur.empty()) rows.push_back(cur);
    } else if (g.is_array()) {
        for (std::size_t i = 0; i < g.size(); ++i) {
            if (!g[i].is_string())
                bad_arg("/grid/" + std::to_string(i) + " must be a string (a row), got " + describe_json_value(g[i]),
                        hint);
            rows.push_back(g[i].get<std::string>());
        }
    } else {
        bad_arg("/grid must be ASCII rows, got " + describe_json_value(g), hint);
    }
    if (rows.empty()) bad_arg("/grid has no rows", hint);
    RewriteGrid out;
    out.height = int(rows.size());
    std::vector<std::u32string> decoded;
    decoded.reserve(rows.size());
    for (const std::string& r : rows) decoded.push_back(utf8_decode(r));
    out.width = int(decoded[0].size());
    if (out.width == 0) bad_arg("/grid/0 is an empty row", hint);
    if (std::uint64_t(out.width) * std::uint64_t(out.height) > std::uint64_t(kMaxRewriteGridCells))
        bad_arg("/grid is " + std::to_string(out.width) + " x " + std::to_string(out.height) +
                    " cells; the most a rewrite takes is " + std::to_string(kMaxRewriteGridCells),
                "Use a smaller grid.");
    std::vector<std::string> glyphs;
    for (const auto& kv : legend) glyphs.push_back(kv.first);
    out.cells.reserve(std::size_t(out.width) * std::size_t(out.height));
    for (std::size_t y = 0; y < decoded.size(); ++y) {
        if (int(decoded[y].size()) != out.width)
            bad_arg("/grid/" + std::to_string(y) + " has " + std::to_string(decoded[y].size()) +
                        " characters but /grid/0 has " + std::to_string(out.width),
                    "Every row has the same length. " + hint);
        for (std::size_t x = 0; x < decoded[y].size(); ++x) {
            const std::string glyph = utf8_encode(decoded[y][x]);
            auto it = legend.find(glyph);
            if (it != legend.end()) {
                out.cells.push_back(it->second);
            } else if (glyph == "." || glyph == " ") {
                out.cells.push_back(0);
            } else {
                bad_arg("/grid/" + std::to_string(y) + " column " + std::to_string(x) + ": the glyph '" + glyph +
                            "' is not in the legend. " + did_you_mean(glyph, glyphs),
                        "Add it to `legend`, e.g. \"legend\": {\"" + glyph +
                            "\": 1}. '.' and ' ' are 0 (empty) by default.");
            }
        }
    }
    return out;
}

RewriteGrid grid_from_tilemap(const Tilemap& tm) {
    const TilemapSize size = tilemap_size(tm);
    RewriteGrid g;
    g.width = size.width;
    g.height = size.height;
    if (std::int64_t(g.width) * g.height > kMaxRewriteGridCells)
        bad_arg("The Tilemap is " + std::to_string(g.width) + " x " + std::to_string(g.height) +
                    " cells; the most a rewrite takes is " + std::to_string(kMaxRewriteGridCells),
                "Rewrite a smaller map.");
    g.cells.reserve(std::size_t(g.width) * std::size_t(g.height));
    for (int y = 0; y < g.height; ++y)
        for (int x = 0; x < g.width; ++x) g.cells.push_back(tilemap_logic_at(tm, size, x, y));
    return g;
}

Json rows_of(const RewriteGrid& g, Glyphs& glyphs, const std::map<std::string, int>& names) {
    Json rows = Json::array();
    for (int y = 0; y < g.height; ++y) {
        std::string row;
        for (int x = 0; x < g.width; ++x)
            row += glyphs.of(g.cells[std::size_t(y) * std::size_t(g.width) + std::size_t(x)], names);
        rows.push_back(row);
    }
    return rows;
}

Json warnings_json(const std::vector<TilemapIssue>& issues, const Document& d) {
    Json out = Json::array();
    for (const TilemapIssue& i : issues)
        out.push_back(Json::object({{"pointer", d.inlineRules ? d.where + i.pointer : i.pointer},
                                    {"file", d.inlineRules ? Json() : Json(d.where)},
                                    {"message", i.message},
                                    {"hint", i.hint}}));
    return out;
}

Json run_rewrite(Engine::Impl& I, const Json& a) {
    const Document doc = read_document(a);

    const bool hasGrid = a.contains("grid"), hasFrom = a.contains("from");
    if (hasGrid == hasFrom)
        bad_arg(hasGrid ? "Give `grid` OR `from`, not both" : "Missing the grid to rewrite: give `grid` or `from`",
                "`grid` is ASCII rows with a `legend`; `from` is the id of an entity whose Tilemap logic layer is the "
                "grid. Example: \"from\": \"tilemap\", \"into\": \"tilemap\" rewrites a map in place.");
    if (!a.contains("seed"))
        bad_arg("Missing 'seed'",
                "The same rules, grid and seed give the same result on every machine. From a script pass the game's "
                "random generator: tilemap.rewrite({..., seed: rng.int(0, 2147483647)}). Example: \"seed\": 12345.");
    long long seedValue = 0;
    if (!whole_number(a["seed"], seedValue))
        bad_arg("'seed' must be a whole number, got " + describe_json_value(a["seed"]), "Example: \"seed\": 12345.");
    // A seed from 2^63 up is a valid unsigned number: it is used as given and echoed as given, never as a negative one.
    const bool seedUnsigned = a["seed"].is_number_unsigned();
    const std::uint64_t seed = seedUnsigned ? a["seed"].get<std::uint64_t>() : std::uint64_t(seedValue);

    long long maxWork = static_cast<long long>(kDefaultRewriteWork);
    if (a.contains("maxWork")) {
        if (!whole_number(a["maxWork"], maxWork) || maxWork < 1 || maxWork > kMaxWorkLimit)
            bad_arg(
                "'maxWork' must be a whole number from 1 to " + std::to_string(kMaxWorkLimit) + ", got " +
                    describe_json_value(a["maxWork"]),
                "It is the cap of work units (one unit tests one pattern cell against one grid cell); the default is " +
                    std::to_string(kDefaultRewriteWork) + ". The same input stops at the same place on every machine.");
    }
    const int frames =
        int_arg(a, "frames", 0, 0, kMaxCommandFrames,
                "`frames` is how many snapshots of the run to return as rows (a filmstrip): 0 (none), or 2 to " +
                    std::to_string(kMaxCommandFrames) + ".");
    if (frames == 1)
        bad_arg(
            "'frames' 1 would only be the final grid, which `rows` already is",
            "Use 0 for none, or 2 or more: the first is the start, the last the result, the others are evenly spaced.");
    if (a.contains("into") && !a["into"].is_string())
        bad_arg("'into' must be the id of an entity with a Tilemap, got " + describe_json_value(a["into"]),
                "Example: \"into\": \"tilemap\".");
    const bool hasInto = a.contains("into");
    const bool wantRows = bool_arg(a, "rows", !hasInto);

    // The Tilemaps named by `from` / `into` (their rules.values name logic values for the document).
    Entity fromEntity, intoEntity;
    const Tilemap* fromTm = nullptr;
    Tilemap* intoTm = nullptr;
    if (hasFrom) fromTm = &tilemap_arg(I, a, "from", fromEntity);
    if (hasInto) intoTm = &tilemap_arg(I, a, "into", intoEntity);
    std::map<std::string, int> callerNames;
    if (fromTm)
        callerNames = tilemap_value_names(*fromTm);
    else if (intoTm)
        callerNames = tilemap_value_names(*intoTm);

    auto program = parse_rewrite(doc.json, callerNames);
    if (!program.ok()) {
        throw CommandError("invalid_argument", located(doc, program.error().message), program.error().hint);
    }

    RewriteGrid grid;
    std::map<std::string, int> legend;
    if (hasGrid) {
        legend = read_legend(a, program->values);
        grid = grid_from_rows(a, legend);
    } else {
        if (a.contains("legend")) legend = read_legend(a, program->values);  // glyphs for the rows of the answer
        grid = grid_from_tilemap(*fromTm);
        if (grid.width <= 0 || grid.height <= 0)
            bad_arg("The Tilemap of '" + a["from"].get<std::string>() + "' is empty (0 x 0)", "Give it a size first.");
    }
    if (intoTm) {
        const TilemapSize size = tilemap_size(*intoTm);
        if (size.width != grid.width || size.height != grid.height)
            bad_arg("'into' is a " + std::to_string(size.width) + " x " + std::to_string(size.height) +
                        " Tilemap but the grid is " + std::to_string(grid.width) + " x " + std::to_string(grid.height),
                    "The result is written into the logic layer cell by cell, so the sizes must match: pass `from` the "
                    "same "
                    "entity as `into`, or a `grid` of the Tilemap's size.");
    }

    // The snapshots are kept in memory: refuse a filmstrip that is too big here, on `frames`, before anything runs.
    if (frames >= 2) {
        const std::uint64_t cells = std::uint64_t(grid.width) * std::uint64_t(grid.height);
        if ((std::uint64_t(frames) + 1) * cells > std::uint64_t(kMaxRewriteFrameCells)) {
            const std::uint64_t fits = std::uint64_t(kMaxRewriteFrameCells) / cells;
            bad_arg("'frames' " + std::to_string(frames) + " of a " + std::to_string(grid.width) + " x " +
                        std::to_string(grid.height) + " grid would hold " +
                        std::to_string((std::uint64_t(frames) + 1) * cells) + " cells; the limit is " +
                        std::to_string(kMaxRewriteFrameCells),
                    fits >= 3 ? "Ask for at most " + std::to_string(fits - 1) +
                                    " frames, or omit `frames` for the final grid only."
                              : "Omit `frames` (the final grid only) or use a smaller grid.");
        }
    }

    // Warnings: what the parser finds that is not an error, and the rules that cannot match the start grid.
    std::vector<TilemapIssue> found;
    for (TilemapIssue& i : rewrite_issues(doc.json, callerNames))
        if (!i.error) found.push_back(std::move(i));
    for (TilemapIssue& i : rewrite_never_match_issues(*program, grid.cells)) found.push_back(std::move(i));

    RewriteRun run(*program, std::move(grid), seed, std::uint64_t(maxWork));
    auto result = run.run_all(frames >= 2 ? frames : 1);
    if (!result.ok()) {
        const std::string message = located(doc, result.error().message);
        const bool budget = result.error().message.find("work limit") != std::string::npos;
        throw CommandError(budget ? "budget_exceeded" : "invalid_argument", message, result.error().hint);
    }

    Json out = Json::object();
    out["width"] = result->grid.width;
    out["height"] = result->grid.height;
    if (seedUnsigned)
        out["seed"] = seed;
    else
        out["seed"] = seedValue;
    out["rewrites"] = result->rewrites;
    Json perRule = Json::object();
    for (std::size_t i = 0; i < program->rules.size() && i < result->ruleRewrites.size(); ++i)
        perRule[program->rules[i].name] = result->ruleRewrites[i];
    out["ruleRewrites"] = perRule;
    out["work"] = result->work;
    out["finished"] = true;
    Json notes = Json::array();
    for (const RewriteNote& n : result->notes)
        notes.push_back(Json::object({{"pointer", doc.inlineRules ? doc.where + n.pointer : n.pointer},
                                      {"message", n.message},
                                      {"times", n.times}}));
    out["notes"] = notes;
    if (!found.empty()) out["warnings"] = warnings_json(found, doc);

    // The ASCII form: the legend's glyphs, then names, then a palette.
    Glyphs glyphs(legend);
    std::map<int, std::uint64_t> counts;
    for (int v : result->grid.cells) ++counts[v];
    if (wantRows) out["rows"] = rows_of(result->grid, glyphs, program->values);
    if (frames >= 2) {
        Json film = Json::array();
        for (std::size_t i = 0; i < result->frames.size(); ++i)
            film.push_back(Json::object(
                {{"rewrite", result->frameRewrite[i]}, {"rows", rows_of(result->frames[i], glyphs, program->values)}}));
        out["frames"] = film;
    }
    Json counted = Json::object();
    for (const auto& kv : counts) counted[glyphs.of(kv.first, program->values)] = kv.second;
    out["counts"] = counted;
    Json legendOut = Json::object();
    for (const auto& kv : glyphs.used()) legendOut[kv.second] = kv.first;
    out["legend"] = legendOut;
    Json names = Json::object();
    for (const auto& kv : program->values) names[kv.first] = kv.second;
    out["values"] = names;

    if (intoTm) {
        // Only the cells that changed are written (the logic layer keeps an edit log of them).
        const TilemapSize size = tilemap_size(*intoTm);
        std::uint64_t written = 0;
        for (int y = 0; y < size.height; ++y)
            for (int x = 0; x < size.width; ++x) {
                const int v = result->grid.cells[std::size_t(y) * std::size_t(size.width) + std::size_t(x)];
                if (tilemap_logic_at(*intoTm, size, x, y) == v) continue;
                if (!set_tilemap_logic(*intoTm, x, y, v))
                    bad_arg("The logic layer of '" + I.world.id_of(intoEntity) + "' refused the value " +
                                std::to_string(v) + " at column " + std::to_string(x) + ", row " + std::to_string(y),
                            "Logic values are 0..65535 and the map must be at most the engine's array limit.");
                ++written;
            }
        I.world.bump_revision(intoEntity);
        out["into"] = I.world.id_of(intoEntity);
        out["cellsChanged"] = written;
    }
    return out;
}

}  // namespace

void register_rewrite_commands(Engine&, Engine::Impl& I) {
    const Json schema = parse_schema(R"json({"type":"object","properties":{
               "rules":{"type":"object","description":"The rewrite document itself (format factoria.rewrite/1): {values?, rules: {name: {from, to, weight?, rotate?, mirror?}}, program: [steps]}. Give `rules` OR `file`."},
               "file":{"type":"string","description":"Project path of a *.rewrite.json file holding the document. Give `file` OR `rules`."},
               "seed":{"type":"integer","description":"Required. Picks every random choice: the same rules, grid and seed give the same result on every machine. From a script pass the game's random generator."},
               "grid":{"type":["array","string"],"description":"The grid to rewrite as ASCII rows (an array of strings or one string with line breaks, every row the same length), glyphs named by `legend`. Give `grid` OR `from`."},
               "legend":{"type":"object","description":"Glyph (one character) -> a value 0..65535 or the name of a value of the document. '.' and ' ' are 0 unless defined. With `from` it only chooses the glyphs of the answer."},
               "from":{"type":"string","description":"Id of an entity with a Tilemap: its logic layer is the grid to rewrite (its rules.values name values for the document). Give `from` OR `grid`."},
               "into":{"type":"string","description":"Id of an entity with a Tilemap to write the result into: its logic layer (same size as the grid), RUNNING world only. The tiles are not touched: run tilemap.apply_rules afterwards, or let `auto` do it."},
               "rows":{"type":"boolean","description":"Return the result as ASCII `rows`. Default: true without `into`, false with it."},
               "frames":{"type":"integer","minimum":0,"maximum":64,"default":0,"description":"2 to 64: also return `frames`, that many snapshots of the run as rows (the first is the start, the last the result, the others evenly spaced in rewrites), a filmstrip. 0: none. Their cells together are capped, the error says how many frames fit."},
               "maxWork":{"type":"integer","minimum":1,"maximum":100000000000,"description":"Cap of work units (one unit tests one pattern cell against one grid cell, so it bounds the time); the same input stops at the same place on every machine. Default 536870912."}}})json");
    I.commands.add(
        {"tilemap.rewrite",
         "Rewrite a grid of logic values with the rules of a rewrite document (a cave smoothed, a river grown, a "
         "dungeon dressed).",
         "Runs a factoria.rewrite/1 document (`rules` inline, or `file`, a *.rewrite.json of the project) over a grid "
         "and "
         "returns the result. A rule is a pattern `from` and what it becomes `to` (both written as rows of "
         "space-separated "
         "tokens: a value name or number, \".\" empty, \"*\" any, \"!x\" not x; in `to`, \"*\" keeps the cell); a rule "
         "may "
         "rotate or mirror. The `program` says in which order: `apply` (times, or until no match with a max), "
         "`applyAll` "
         "(every match once), `sequence`, `loop`, `choice`. Every choice comes from `seed`, never the clock, so the "
         "same "
         "rules, grid and seed give the same result on every machine. The GRID is `grid` (ASCII rows + `legend` "
         "{glyph: value or value name}; '.' and ' ' are 0) or `from` (the id of an entity: its Tilemap logic layer, "
         "whose "
         "rules.values name values for the document). With `into` the result is written into the logic layer of that "
         "Tilemap in the RUNNING world (same size as the grid; the tiles are re-dressed by tilemap.apply_rules or its "
         "`auto`); without it the rows come back. Docs: docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md, \"Rewrite "
         "rules\"." FA_COMMAND_DETAILS
         "Example: tilemap.rewrite {\"rules\": {\"rules\": {\"grow\": {\"from\": [\"water .\"], \"to\": "
         "[\"water water\"], \"rotate\": true}}, \"program\": [{\"apply\": \"grow\", \"times\": 10}]}, "
         "\"grid\": [\"......\", \"..~...\", \"......\"], \"legend\": {\"~\": 1}, \"seed\": 7}. "
         "Errors name the JSON pointer: into the arguments for inline `rules` (\"/rules/program/0/max\"), into the "
         "file "
         "otherwise, with a did-you-mean for a misspelled key or name. `frames` (2 to 64) also returns a filmstrip. "
         "`maxWork` "
         "(default 536870912 units, one unit tests one pattern cell against one grid cell) is the cap that stops a "
         "program "
         "that does too much, as a budget_exceeded error naming the step and rule; it counts work, not time. The grid "
         "is "
         "at most 1048576 cells. Returns {width, height, seed, rows?, legend: {glyph: value} (the glyph of every "
         "value the rows hold, and of the values of your `legend`: the first glyph you gave for each), "
         "counts: {glyph: cells}, values: {name: value}, rewrites, ruleRewrites: {rule: n}, work, finished, notes: "
         "[{pointer, message, times}] (a step that found nothing, an `until` that stopped at max), warnings?: "
         "[{pointer, message, hint}] (a rule that can never match the start grid, with the missing value), frames?: "
         "[{rewrite, rows}], into?, cellsChanged?}. The stepped form of tilemap.generate has no counterpart here: a "
         "rewrite runs in one call (use `maxWork` to bound it). An argument name that is not listed is refused with "
         "the valid ones.",
         schema, false, "scene"},
        [&I](const Json& a) { return run_rewrite(I, a); });

    declare_command_capabilities(I.commands, {
                                                 {"tilemap.rewrite", capability_sets::changes_state()},
                                             });
}

}  // namespace fa
