// tilemap.apply_rules and tilemap.check_rules: the command forms of the rule layers of a Tilemap (M102). The evaluation is in
// fa/scene/tile_rules.h and the entity side (targets, size checks) in fa/runtime/tile_rules_runtime.h; these check the arguments
// (with JSON pointers and did-you-mean), run it and report `previous` so the editor can undo the evaluation in one step.
#include <algorithm>
#include <cmath>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/runtime/tile_rules_runtime.h"

namespace fa {

namespace {

constexpr std::size_t kMaxChangesListed = 200;  // `changes` per output layer (`previous` is always complete)

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad_arg(const std::string& message, const std::string& hint = {}) {
    throw CommandError("invalid_argument", message, hint);
}

[[noreturn]] void throw_error(const Error& e) { throw CommandError("invalid_argument", e.message, e.hint); }

Tilemap& need_tilemap(Engine::Impl& I, const Json& a, Entity& e) {
    e = need_entity(I.world, a);
    Tilemap* tm = I.world.get<Tilemap>(e);
    if (!tm)
        throw CommandError(
            "invalid_argument", "Entity '" + I.world.id_of(e) + "' has no Tilemap component",
            "Pass the id of the entity that holds the Tilemap (scene.place_ascii names it 'tilemap' by default).");
    return *tm;
}

// A whole number of the rect, read without narrowing a double that does not fit (clamped to what a map can hold).
std::int64_t rect_member(const Json& o, const char* key, const char* alt, bool required) {
    const char* k = o.contains(key) ? key : (alt && o.contains(alt) ? alt : nullptr);
    if (!k) {
        if (required)
            bad_arg(std::string("/rect needs \"") + key + "\"",
                    "Example: {\"col\": 2, \"row\": 3, \"w\": 5, \"h\": 4}.");
        return 0;
    }
    const Json& v = o[k];
    if (!v.is_number() || v.get<double>() != std::floor(v.get<double>()) || v.get<double>() < -2147483647.0 ||
        v.get<double>() > 2147483647.0)
        bad_arg(std::string("/rect/") + k + " is " + describe_json_value(v) + ", not a whole number",
                "Use an integer.");
    return std::int64_t(v.get<double>());
}

TileRegion read_region(const Json& r) {
    if (!r.is_object())
        bad_arg("/rect is " + describe_json_value(r) + ", not {col, row, w, h}",
                "Example: {\"col\": 2, \"row\": 3, \"w\": 5, \"h\": 4}. Leave rect out to evaluate the whole map.");
    const std::int64_t col = rect_member(r, "col", nullptr, true), row = rect_member(r, "row", nullptr, true);
    const std::int64_t w = rect_member(r, "w", "width", true), h = rect_member(r, "h", "height", true);
    if (w < 0 || h < 0)
        bad_arg("/rect w and h cannot be negative", "Example: {\"col\": 2, \"row\": 3, \"w\": 5, \"h\": 4}.");
    TileRegion out;
    out.col0 = int(col);
    out.row0 = int(row);
    out.col1 = int(std::min<std::int64_t>(col + w - 1, 2147483647));
    out.row1 = int(std::min<std::int64_t>(row + h - 1, 2147483647));
    return out;
}

// The rule a JSON pointer ("/rules/rules/3/pattern/1") points into, by its name, "" when it points at no rule.
std::string rule_name_of(const Json& rules, const std::string& pointer) {
    static const std::string kPrefix = "/rules/rules/";
    if (pointer.compare(0, kPrefix.size(), kPrefix) != 0 || !rules.is_object() || !rules.contains("rules") ||
        !rules["rules"].is_array())
        return {};
    std::size_t i = kPrefix.size(), n = 0;
    if (i >= pointer.size()) return {};
    for (; i < pointer.size() && pointer[i] >= '0' && pointer[i] <= '9' && n < 100000000; ++i)
        n = n * 10 + std::size_t(pointer[i] - '0');
    if (n >= rules["rules"].size()) return {};
    const Json& r = rules["rules"][n];
    return r.is_object() && r.contains("name") && r["name"].is_string() ? r["name"].get<std::string>() : std::string();
}

Json issue_json(const TilemapIssue& issue, const Json& rules) {
    Json j = Json::object({{"severity", issue.error ? "error" : "warning"}, {"pointer", issue.pointer}});
    const std::string rule = rule_name_of(rules, issue.pointer);
    if (!rule.empty()) j["rule"] = rule;
    j["message"] = issue.message;
    if (!issue.hint.empty()) j["hint"] = issue.hint;
    return j;
}

Json output_json(World& world, const TileRulesOutcome& o) {
    Json previous = Json::array(), changes = Json::array();
    for (const TileRuleChange& c : o.changes)
        previous.push_back(Json::object({{"col", c.col}, {"row", c.row}, {"tile", c.before}}));
    for (std::size_t i = 0; i < o.changes.size() && i < kMaxChangesListed; ++i)
        changes.push_back(Json::object({{"col", o.changes[i].col},
                                        {"row", o.changes[i].row},
                                        {"from", o.changes[i].before},
                                        {"to", o.changes[i].after}}));
    return Json::object({{"target", o.target},
                         {"id", world.id_of(o.entity)},
                         {"changed", o.changes.size()},
                         {"previous", previous},
                         {"changes", changes},
                         {"changesTruncated", o.changes.size() > kMaxChangesListed}});
}

}  // namespace

void register_tilemap_rules_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"tilemap.apply_rules",
         "Dress a Tilemap from its logic layer: evaluate Tilemap.rules over the whole map or a rectangle.",
         "Evaluates the rules (Tilemap.rules, docs/ai-guide/AI_GUIDE_TILEMAPS.md \"Rule layers\") of the Tilemap on "
         "entity `id` "
         "over its logic layer (Tilemap.logic) and writes the tiles they choose into the output layers: the Tilemap "
         "itself "
         "(rules with no `target`) and the child or sibling Tilemap entities the rules name by `target`. Every cell of "
         "`rect` "
         "({col, row, w, h}, clipped to the map; default the whole map) on each output layer is rewritten, so a cell "
         "no rule "
         "writes becomes empty (-1): hand-painted tiles on an output layer last only until the next evaluation around "
         "them. "
         "The result is deterministic: the same logic and rules give the same tiles on every run. With `auto` rules "
         "the engine "
         "does this by itself around every logic edit (each fixed step, before physics, and in the editor); call this "
         "to dress "
         "a map once, to re-dress it after changing the rules with auto off, or from a script. Refuses a Tilemap whose "
         "tiles or "
         "logic are not width x height cells, rules that do not parse (the message starts with the JSON pointer) and a "
         "`target` "
         "that is no child or sibling Tilemap (with did-you-mean); nothing is written then. Example: "
         "tilemap.apply_rules {\"id\":\"map\",\"rect\":{\"col\":0,\"row\":0,\"w\":8,\"h\":8}}" FA_COMMAND_DETAILS
         "Changes the RUNNING world only (scene.save keeps it). Returns {id, region: {col, row, w, h}, changed, "
         "outputs: "
         "[{target, id, changed, previous: [{col, row, tile}], changes: [{col, row, from, to}] (the first 200), "
         "changesTruncated}]}: one output per layer the rules write, `previous` holds the OLD tile of every cell that "
         "changed in "
         "the shape tilemap.set_tiles takes as `cells`, so calling it with the layer's `id` restores that layer "
         "exactly. Script "
         "form: `entity.tilemap.applyRules(rect?)`.",
         parse_schema(R"json({"type":"object","required":["id"],"properties":{
               "id":{"type":"string","description":"Id (or name) of the entity that has the Tilemap with the rules."},
               "rect":{"type":"object","description":"The cells to evaluate, clipped to the map. Default: the whole map.","required":["col","row","w","h"],"properties":{
                   "col":{"type":"integer","description":"Left column."},"row":{"type":"integer","description":"Top row."},
                   "w":{"type":"integer","minimum":0,"description":"Width in cells."},"h":{"type":"integer","minimum":0,"description":"Height in cells."}}}}})json"),
         false, "scene"},
        [&I](const Json& a) {
            Entity e;
            Tilemap& tm = need_tilemap(I, a, e);
            auto rules = parse_entity_tile_rules(tm);
            if (!rules.ok()) throw_error(rules.error());
            if (rules->empty())
                bad_arg("The Tilemap '" + I.world.info(e).name + "' has no rules to apply (Tilemap.rules is empty)",
                        "Write rules into Tilemap.rules (scene.set_component), see \"Rule layers\" in "
                        "docs/ai-guide/AI_GUIDE_TILEMAPS.md.");
            TileRegion region;
            const bool hasRect = a.contains("rect") && !a["rect"].is_null();
            if (hasRect) region = read_region(a["rect"]);
            auto run = apply_entity_tile_rules(I.world, e, *rules, hasRect ? &region : nullptr, true);
            if (!run.ok()) throw_error(run.error());
            Json outputs = Json::array();
            for (const TileRulesOutcome& o : run->outputs) {
                outputs.push_back(output_json(I.world, o));
                // The layer an output wrote changed in place: an edit (scene.diff since, expectedRevision).
                if (!o.changes.empty()) I.world.bump_revision(o.entity);
            }
            const TileRegion& r = run->region;
            return Json::object({{"id", I.world.id_of(e)},
                                 {"region", Json::object({{"col", r.empty() ? 0 : r.col0},
                                                          {"row", r.empty() ? 0 : r.row0},
                                                          {"w", r.empty() ? 0 : r.col1 - r.col0 + 1},
                                                          {"h", r.empty() ? 0 : r.row1 - r.row0 + 1}})},
                                 {"changed", run->changed()},
                                 {"outputs", outputs}});
        });

    I.commands.add({"tilemap.check_rules",
                    "Check the rules of a Tilemap: what is wrong in them and what they never do.",
                    "Reads Tilemap.rules of the entity `id` and lists every problem as {severity, pointer, rule, "
                    "message, hint}: the shape "
                    "problems parsing finds (an unknown key or value name with did-you-mean, a pattern that is not N x "
                    "N, a weight count "
                    "that does not match the tiles, ...), then, when the rules parse, what only the map shows: a "
                    "`target` that is no child "
                    "or sibling Tilemap (error, with did-you-mean), a tile outside the tileset (error), a stamp anchor "
                    "outside the stamp "
                    "(error), a pattern that asks for a value no cell of the logic layer holds (warning), a rule an "
                    "earlier `stop` rule hides "
                    "(warning) and a rule that matches no cell of the current map (warning, a hint: edit the logic and "
                    "it may). `pointer` is "
                    "relative to the component (\"/rules/rules/3/pattern/1\") and `rule` is the rule's name. Read "
                    "only: it writes nothing. "
                    "Returns {id, ok (no errors), errors, warnings, issues}; `semantic` is false when only the shape "
                    "checks ran because the "
                    "rules do not parse or the map's tiles or logic are not width x height cells (an issue says "
                    "which). Script form: "
                    "`entity.tilemap.checkRules()`. Example: tilemap.check_rules {\"id\":\"map\"}",
                    parse_schema(R"json({"type":"object","required":["id"],"properties":{
               "id":{"type":"string","description":"Id (or name) of the entity that has the Tilemap with the rules."}}})json"),
                    true, "scene"},
                   [&I](const Json& a) {
                       Entity e;
                       Tilemap& tm = need_tilemap(I, a, e);
                       std::vector<TilemapIssue> issues = tile_rules_issues(tm.rules);
                       bool semantic = false;
                       if (issues.empty()) {
                           auto rules = parse_entity_tile_rules(tm);
                           if (!rules.ok()) {
                               issues.push_back({true, "/rules", rules.error().message, rules.error().hint});
                           } else if (!rules->empty()) {
                               auto found = check_entity_tile_rules(I.world, e, *rules);
                               if (found.ok()) {
                                   semantic = true;
                                   issues = std::move(*found);
                               } else {
                                   issues.push_back({true, "/tiles", found.error().message, found.error().hint});
                               }
                           }
                       }
                       int errors = 0, warnings = 0;
                       Json list = Json::array();
                       for (const TilemapIssue& issue : issues) {
                           (issue.error ? errors : warnings)++;
                           list.push_back(issue_json(issue, tm.rules));
                       }
                       return Json::object({{"id", I.world.id_of(e)},
                                            {"ok", errors == 0},
                                            {"errors", errors},
                                            {"warnings", warnings},
                                            {"semantic", semantic},
                                            {"issues", list}});
                   });

    declare_command_capabilities(I.commands, {
                                                 {"tilemap.apply_rules", capability_sets::changes_state()},
                                                 {"tilemap.check_rules", capability_sets::reads()},
                                             });
}

}  // namespace fa
