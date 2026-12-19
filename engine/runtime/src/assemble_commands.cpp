// level.assemble, level.assemble_start / assemble_step / assemble_cancel: build a level from the developer's own room, corridor and
// junction prefabs. The algorithm is fa::levelgen::PieceAssembler (engine/scene/include/fa/scene/level_assemble.h, pure: no World, no
// files); this file measures the prefabs, translates the arguments and their errors, runs the assembler (to the end, or a little at a
// time for the script API) and instantiates the pieces it placed. The game places its own doors and keys: the result only says where
// (connections[].lock, items[]).
//
// A job lives in Engine::Impl::assembleJobs, a map of its own: tilemap.generate_start's jobs (wfcJobs) are a different type and
// their ids are advanced by a different counter, so a script that drops its wfc jobs never drops an assembly and the reverse.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <limits>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <vector>

#include "engine_impl.h"
#include "level_gen_common.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/level_assemble.h"
#include "fa/scene/level_piece.h"
#include "fa/scene/serialize.h"

namespace fa {

using namespace level_gen_detail;
namespace lg = fa::levelgen;

namespace {

constexpr std::size_t kMaxAssembleJobs = 8;
constexpr std::int64_t kFrameWork = 200'000;  // default work of one level.assemble_step
constexpr std::int64_t kChunkWork = 20'000;   // work per step() call of a one-shot call
// Work per step() call of a budgeted step: small, so a step with budgetMs overshoots its milliseconds by little (a whole
// 256-piece level is about 15000 units).
constexpr std::int64_t kBudgetChunkWork = 500;

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

// ------------------------------------------------------------------------------------------------------------- arguments

void check_keys(const Json& obj, const std::string& pointer, const std::vector<std::string>& allowed,
                const std::string& hint) {
    if (!obj.is_object()) bad_arg(pointer + " must be an object, got " + describe_json_value(obj), hint);
    for (auto k = obj.begin(); k != obj.end(); ++k)
        if (std::find(allowed.begin(), allowed.end(), k.key()) == allowed.end())
            bad_arg(pointer + "/" + k.key() + " is not an argument. " + did_you_mean(k.key(), allowed), hint);
}

long long int_at(const Json& v, const std::string& pointer, long long lo, long long hi, const std::string& hint) {
    long long n = 0;
    if (!whole_number(v, n) || n < lo || n > hi)
        bad_arg(pointer + " must be a whole number from " + std::to_string(lo) + " to " + std::to_string(hi) +
                    ", got " + describe_json_value(v),
                hint);
    return n;
}

double num_at(const Json& v, const std::string& pointer, double lo, double hi, const std::string& hint) {
    if (!v.is_number() || !std::isfinite(v.get<double>()) || v.get<double>() < lo || v.get<double>() > hi)
        bad_arg(pointer + " must be a number from " + std::to_string(lo) + " to " + std::to_string(hi) + ", got " +
                    describe_json_value(v),
                hint);
    return v.get<double>();
}

bool bool_at(const Json& v, const std::string& pointer, const std::string& hint) {
    if (!v.is_boolean()) bad_arg(pointer + " must be true or false, got " + describe_json_value(v), hint);
    return v.get<bool>();
}

std::string string_at(const Json& v, const std::string& pointer, const std::string& hint) {
    if (!v.is_string() || v.get<std::string>().empty())
        bad_arg(pointer + " must be a non-empty string, got " + describe_json_value(v), hint);
    return v.get<std::string>();
}

std::vector<std::string> project_prefab_files() {
    std::vector<std::string> out;
    for (const std::string& f : fs::list("prefabs", true, ".json"))
        if (ends_with(f, ".prefab.json")) out.push_back(f);
    return out;
}

// "prefabs/rooms/Start Room.prefab.json" -> "Start Room"
std::string file_stem(const std::string& path) {
    std::string name = fs::filename(path);
    for (const char* ext : {".prefab.json", ".json"})
        if (ends_with(name, ext)) {
            name.resize(name.size() - std::string(ext).size());
            break;
        }
    return name.empty() ? "piece" : name;
}

struct Parsed {
    std::vector<lg::PieceKind> kinds;
    std::vector<std::string> prefabs;  // per kind: the normalized project path
    lg::AssembleOptions opt;
    long long seed = 0;
    std::string parent;  // entity id, empty = the scene root
    bool dryRun = false;
};

void parse_pieces(const Json& a, Parsed& p) {
    const std::string hint = "pieces is a list of prefabs: [{\"prefab\":\"prefabs/room.prefab.json\",\"start\":true},"
                             "{\"prefab\":\"prefabs/hall.prefab.json\",\"weight\":3,\"passage\":true}].";
    if (!a.contains("pieces") || !a["pieces"].is_array() || a["pieces"].empty())
        bad_arg("Missing 'pieces': a list of at least one prefab", hint);
    const Json& list = a["pieces"];
    if (list.size() > std::size_t(lg::kMaxPieceKinds))
        bad_arg("/pieces has " + std::to_string(list.size()) + " entries but at most " +
                    std::to_string(lg::kMaxPieceKinds) + " are allowed",
                "Drop the pieces you do not need: each entry is one kind, and a level repeats kinds.");
    static const std::vector<std::string> keys = {"prefab", "name",     "weight", "minCount", "maxCount",
                                                  "unique", "required", "start",  "goal",     "passage"};
    for (std::size_t i = 0; i < list.size(); ++i) {
        const Json& e = list[i];
        const std::string at = "/pieces/" + std::to_string(i);
        check_keys(e, at, keys, hint);
        if (!e.contains("prefab")) bad_arg(at + "/prefab is missing", hint);
        const std::string given = string_at(e["prefab"], at + "/prefab", hint);
        auto norm = fs::normalize_checked(given);
        if (!norm.ok()) bad_arg(at + "/prefab: " + norm.error().message, norm.error().hint);
        const std::string path = norm.value();
        if (!fs::exists(path)) {
            std::vector<std::string> prefabs = project_prefab_files();
            throw CommandError(
                "not_found", at + "/prefab '" + path + "' does not exist. " + did_you_mean(path, prefabs),
                prefabs.empty() ? "There are no prefabs yet: create prefabs/<name>.prefab.json "
                                  "({\"format\":\"factoria.prefab/1\",\"entity\":{...}}) first."
                                : "Prefabs live in prefabs/*.prefab.json; use project.info to list them.");
        }
        lg::PieceKind k;
        k.name = e.contains("name") ? string_at(e["name"], at + "/name", "A name is any text, unique among the pieces.")
                                    : file_stem(path);
        for (std::size_t j = 0; j < p.kinds.size(); ++j)
            if (p.kinds[j].name == k.name)
                bad_arg(at + (e.contains("name") ? "/name" : "/prefab") + " gives the name '" + k.name +
                            "', which /pieces/" + std::to_string(j) + " (prefab '" + p.prefabs[j] + "') already has",
                        "Every piece needs its own name (it appears in the result): give one with \"name\", e.g. \"" +
                            k.name + "_" + std::to_string(i) +
                            "\". The default is the file name without .prefab.json.");
        const std::string cnt = "Counts are whole numbers from 0 to " + std::to_string(lg::kMaxAssemblePieces) + ".";
        if (e.contains("weight"))
            k.weight = int(int_at(e["weight"], at + "/weight", 0, 1000,
                                  "0 = only placed to meet a minCount or a requirement; default 1."));
        if (e.contains("minCount"))
            k.minCount = int(int_at(e["minCount"], at + "/minCount", 0, lg::kMaxAssemblePieces, cnt));
        if (e.contains("maxCount"))
            k.maxCount =
                int(int_at(e["maxCount"], at + "/maxCount", 0, lg::kMaxAssemblePieces, cnt + " 0 = no limit."));
        if (e.contains("unique")) k.unique = bool_at(e["unique"], at + "/unique", "At most one of this piece.");
        if (e.contains("required"))
            k.required = bool_at(e["required"], at + "/required", "At least one of this piece.");
        if (e.contains("start"))
            k.start = bool_at(e["start"], at + "/start", "The first piece marked start is where the level begins.");
        if (e.contains("goal"))
            k.goal = bool_at(e["goal"], at + "/goal", "The goal is the farthest piece marked goal.");
        if (e.contains("passage"))
            k.passage = bool_at(e["passage"], at + "/passage", "A corridor or junction holds no key, ability or goal.");
        p.kinds.push_back(std::move(k));
        p.prefabs.push_back(path);
    }
}

void parse_gates(const Json& g, lg::GateOptions& o) {
    const std::string hint =
        "gates: "
        "{\"keys\":2,\"consumableKeys\":false,\"movement\":{\"jumpSpeed\":620},\"abilities\":[{\"name\":\"doubleJump\","
        "\"addAirJumps\":1}],\"sideBranchChance\":0.6,\"maxStates\":200000}.";
    check_keys(g, "/gates", {"keys", "consumableKeys", "movement", "abilities", "sideBranchChance", "maxStates"}, hint);
    if (g.contains("keys"))
        o.keys = int(
            int_at(g["keys"], "/gates/keys", 0, lg::kMaxProgressionGates, "Doors locked by a key (key ids 1..keys)."));
    if (g.contains("consumableKeys"))
        o.consumableKeys =
            bool_at(g["consumableKeys"], "/gates/consumableKeys", "true: each key opens one door and is used up.");
    if (g.contains("sideBranchChance"))
        o.sideBranchChance =
            num_at(g["sideBranchChance"], "/gates/sideBranchChance", 0.0, 1.0, "A chance from 0 to 1.");
    if (g.contains("maxStates"))
        o.prove.maxStates =
            int_at(g["maxStates"], "/gates/maxStates", 1, lg::kMaxProveStates, "States the proof may explore.");
    if (g.contains("movement")) {
        const Json& m = g["movement"];
        check_keys(m, "/gates/movement", {"tileSize", "gravity", "runSpeed", "jumpSpeed", "airJumps", "dashDistance"},
                   "movement: the numbers of the game's player (units of the game).");
        const std::string h = "A number in the units of the game; the engine checks the range.";
        const double big = 1e12;
        if (m.contains("tileSize"))
            o.movement.tileSize = num_at(m["tileSize"], "/gates/movement/tileSize", -big, big, h);
        if (m.contains("gravity")) o.movement.gravity = num_at(m["gravity"], "/gates/movement/gravity", -big, big, h);
        if (m.contains("runSpeed"))
            o.movement.runSpeed = num_at(m["runSpeed"], "/gates/movement/runSpeed", -big, big, h);
        if (m.contains("jumpSpeed"))
            o.movement.jumpSpeed = num_at(m["jumpSpeed"], "/gates/movement/jumpSpeed", -big, big, h);
        if (m.contains("dashDistance"))
            o.movement.dashDistance = num_at(m["dashDistance"], "/gates/movement/dashDistance", -big, big, h);
        if (m.contains("airJumps"))
            o.movement.airJumps = int(int_at(m["airJumps"], "/gates/movement/airJumps", -1000, 1000,
                                             "Extra jumps in the air (1 = double jump)."));
    }
    if (g.contains("abilities")) {
        if (!g["abilities"].is_array())
            bad_arg("/gates/abilities must be a list, got " + describe_json_value(g["abilities"]),
                    "Each ability is {name, addAirJumps?, dashDistance?, jumpSpeed?, opensLocks?}.");
        for (std::size_t i = 0; i < g["abilities"].size(); ++i) {
            const Json& e = g["abilities"][i];
            const std::string at = "/gates/abilities/" + std::to_string(i);
            check_keys(e, at, {"name", "addAirJumps", "dashDistance", "jumpSpeed", "opensLocks"},
                       "Each ability is {name, addAirJumps?, dashDistance?, jumpSpeed?, opensLocks?}.");
            lg::ProgressAbility ab;
            if (!e.contains("name")) bad_arg(at + "/name is missing", "Name the ability: \"doubleJump\".");
            ab.name = string_at(e["name"], at + "/name", "Name the ability: \"doubleJump\".");
            if (e.contains("addAirJumps"))
                ab.addAirJumps =
                    int(int_at(e["addAirJumps"], at + "/addAirJumps", -1000, 1000, "Air jumps this ability adds."));
            if (e.contains("dashDistance"))
                ab.dashDistance =
                    num_at(e["dashDistance"], at + "/dashDistance", -1e12, 1e12, "Dash distance in game units.");
            if (e.contains("jumpSpeed"))
                ab.jumpSpeed = num_at(e["jumpSpeed"], at + "/jumpSpeed", -1e12, 1e12, "Jump speed in game units.");
            if (e.contains("opensLocks"))
                ab.opensLocks =
                    bool_at(e["opensLocks"], at + "/opensLocks", "true: doors can be locked with this ability's name.");
            o.abilities.push_back(std::move(ab));
        }
    }
}

void parse_options(const Json& a, Parsed& p) {
    lg::AssembleOptions& o = p.opt;
    if (a.contains("count")) {
        const Json& c = a["count"];
        const std::string hint =
            "count: {\"min\":6,\"max\":12} (pieces grown from the start, caps not counted) or one number for both.";
        bool hasMin = false, hasMax = false;
        if (c.is_object()) {
            check_keys(c, "/count", {"min", "max"}, hint);
            if (c.contains("min")) {
                o.minPieces = int(int_at(c["min"], "/count/min", 1, lg::kMaxAssemblePieces, hint));
                hasMin = true;
            }
            if (c.contains("max")) {
                o.maxPieces = int(int_at(c["max"], "/count/max", 1, lg::kMaxAssemblePieces, hint));
                hasMax = true;
            }
        } else {
            o.minPieces = o.maxPieces = int(int_at(c, "/count", 1, lg::kMaxAssemblePieces, hint));
            hasMin = hasMax = true;
        }
        if (hasMin && !hasMax) o.maxPieces = std::max(o.maxPieces, o.minPieces);
        if (hasMax && !hasMin) o.minPieces = std::min(o.minPieces, o.maxPieces);
    }
    if (a.contains("dimensions")) {
        const std::string d = a["dimensions"].is_string() ? a["dimensions"].get<std::string>() : std::string();
        if (d == "2d")
            o.dimensions = 2;
        else if (d == "3d")
            o.dimensions = 3;
        else if (d == "auto")
            o.dimensions = 0;
        else
            bad_arg("/dimensions must be \"2d\", \"3d\" or \"auto\", got " + describe_json_value(a["dimensions"]),
                    "2d turns pieces about Z, 3d about Y. Leave it out to follow the pieces (3d when any piece has a "
                    "3D box).");
    }
    if (a.contains("rotations")) {
        const Json& r = a["rotations"];
        if (!r.is_array() || r.size() > 360)
            bad_arg("/rotations must be a list of at most 360 angles in whole degrees, got " + describe_json_value(r),
                    "Example: [0, 90, 180, 270] (the default) or [0, 180] to keep pieces upright.");
        for (std::size_t i = 0; i < r.size(); ++i)
            o.rotations.push_back(int(
                int_at(r[i], "/rotations/" + std::to_string(i), -3600, 3600, "Whole degrees: 90 turns a quarter.")));
    }
    if (a.contains("anyAngle"))
        o.anyAngle = bool_at(a["anyAngle"], "/anyAngle",
                             "true: turn each piece by whatever aligns the two connectors, ignoring `rotations`.");
    if (a.contains("overlapMargin"))
        o.overlapMargin = float(num_at(a["overlapMargin"], "/overlapMargin", -1000.0, 1000.0,
                                       "Pieces may overlap by up to this much (world units); negative keeps a gap."));
    if (a.contains("match")) {
        const Json& m = a["match"];
        const std::string hint =
            "match: {\"sizeTolerance\":0.01,\"facingTolerance\":0.01,\"compatibleTypes\":[[\"door\",\"archway\"]]}.";
        check_keys(m, "/match", {"sizeTolerance", "facingTolerance", "compatibleTypes"}, hint);
        if (m.contains("sizeTolerance"))
            o.match.sizeTolerance = float(num_at(m["sizeTolerance"], "/match/sizeTolerance", 0.0, 1000.0, hint));
        if (m.contains("facingTolerance"))
            o.match.facingTolerance = float(num_at(m["facingTolerance"], "/match/facingTolerance", 0.0, 2.0, hint));
        if (m.contains("compatibleTypes")) {
            const Json& t = m["compatibleTypes"];
            if (!t.is_array())
                bad_arg("/match/compatibleTypes must be a list of pairs, got " + describe_json_value(t), hint);
            for (std::size_t i = 0; i < t.size(); ++i) {
                const std::string at = "/match/compatibleTypes/" + std::to_string(i);
                if (!t[i].is_array() || t[i].size() != 2 || !t[i][0].is_string() || !t[i][1].is_string())
                    bad_arg(at + " must be a pair of connector types, got " + describe_json_value(t[i]), hint);
                o.match.compatibleTypes.emplace_back(t[i][0].get<std::string>(), t[i][1].get<std::string>());
            }
        }
    }
    if (a.contains("loops")) {
        const Json& l = a["loops"];
        const std::string hint =
            "loops: {\"chance\":0.5,\"max\":4,\"tolerance\":0.05}: how many rings to close, and how.";
        check_keys(l, "/loops", {"chance", "max", "tolerance"}, hint);
        if (l.contains("chance")) o.loopChance = num_at(l["chance"], "/loops/chance", 0.0, 1.0, hint);
        if (l.contains("max")) o.maxLoops = int(int_at(l["max"], "/loops/max", 0, 256, hint));
        if (l.contains("tolerance"))
            o.loopTolerance = float(num_at(l["tolerance"], "/loops/tolerance", 0.0, 1000.0, hint));
    }
    if (a.contains("capOpen"))
        o.capOpen = bool_at(a["capOpen"], "/capOpen", "true: close every open connector a cap piece fits.");
    if (a.contains("capTag"))
        o.capTag = string_at(a["capTag"], "/capTag", "The LevelPiece tag that marks a cap piece (default \"cap\").");
    if (a.contains("maxOpenConnectors"))
        o.maxOpenConnectors =
            int(int_at(a["maxOpenConnectors"], "/maxOpenConnectors", -1, 1'000'000, "-1 = any number, 0 = none."));
    if (a.contains("maxAttempts"))
        o.maxAttempts = int(
            int_at(a["maxAttempts"], "/maxAttempts", 1, lg::kMaxAssembleAttempts, "Levels tried before giving up."));
    if (a.contains("maxWork"))
        o.maxWork = int_at(a["maxWork"], "/maxWork", 1, lg::kMaxAssembleWork, "A safety net on the candidates tested.");
    if (a.contains("gates")) parse_gates(a["gates"], o.gates);
    if (a.contains("seed")) {
        long long s = 0;
        if (!whole_number(a["seed"], s))
            bad_arg("/seed must be a whole number, got " + describe_json_value(a["seed"]),
                    "Any integer; the same arguments and seed give the same level.");
        p.seed = s;
    }
    if (a.contains("parent")) {
        if (!a["parent"].is_string() || a["parent"].get<std::string>().empty())
            bad_arg("/parent must be the id of an entity, got " + describe_json_value(a["parent"]),
                    "Use scene.list_entities to find ids.");
        p.parent = a["parent"].get<std::string>();
    }
    if (a.contains("dryRun"))
        p.dryRun = bool_at(a["dryRun"], "/dryRun", "true: compute and return the level, instantiate nothing.");
}

// ------------------------------------------------------------------------------------------------------------- measuring

struct Measured {
    fa::PieceBounds bounds;
    std::vector<fa::PieceConnector> connectors;
    std::vector<std::string> tags;
    std::vector<std::string> warnings;
};

// The prefab, instantiated in a scratch World with the override the level will use (position 0, rotation 0: the instance's root
// position and rotation are REPLACED by the placement, its scale is kept), so what is measured is what will be placed.
Json placement_overrides() {
    return Json::object(
        {{"components", Json::object({{"Transform", Json::object({{"position", Json::array({0.0, 0.0, 0.0})},
                                                                  {"rotation", Json::array({0.0, 0.0, 0.0})}})}})}});
}

Measured measure_prefab(Engine::Impl& I, const std::string& path, const std::string& at) {
    World scratch;
    scratch.set_import_limits(I.world.import_limits());
    LoadReport report;
    Entity root = instantiate_prefab(scratch, path, kNullEntity, report, placement_overrides());
    if (!root || !scratch.alive(root) || report.error_count() > 0) {
        std::string detail;
        for (const LoadMessage& m : report.messages)
            if (m.severity == LoadMessage::Severity::Error) detail += "\n  " + m.to_string();
        throw CommandError(
            "invalid_argument",
            at + " (prefab '" + path + "') did not load:" + (detail.empty() ? " no entity was created" : detail),
            "Fix the prefab file (the messages above name the field); level.assemble needs every piece to load. "
            "Nothing was created.");
    }
    Measured m;
    std::vector<std::string> problems;
    auto bounds = piece_bounds(scratch, root, &problems);
    m.connectors = collect_connectors(scratch, root, &problems);
    if (!bounds || !problems.empty()) {
        std::string detail;
        for (const std::string& pr : problems) detail += "\n  " + pr;
        throw CommandError(
            "invalid_argument",
            at + " (prefab '" + path +
                "') cannot be measured as a level piece:" + (detail.empty() ? " it has no box" : detail),
            "Add a LevelPiece component to the prefab root: with autoBounds (default) the box is measured from its "
            "sprites, shapes, tilemaps and meshes; or set autoBounds false with boundsMin and boundsMax. "
            "Nothing was created.");
    }
    m.bounds = *bounds;
    if (m.connectors.empty())
        throw CommandError(
            "invalid_argument", at + " (prefab '" + path + "') has no Connector, so no piece can join it",
            "Put a child entity on the prefab root for every opening: {\"id\":\"east\",\"components\":{\"Transform\":"
            "{\"position\":[4,0]},\"Connector\":{\"type\":\"door\",\"size\":2,\"facing\":[1,0,0]}}}. facing points OUT "
            "of the "
            "piece; two connectors join when their types match, their sizes are equal and they face each other. "
            "Nothing was created.");
    if (const LevelPiece* lp = scratch.get<LevelPiece>(root)) m.tags = piece_tags(*lp);
    for (const LoadMessage& msg : report.messages)
        if (msg.severity == LoadMessage::Severity::Warning) m.warnings.push_back(at + ": " + msg.to_string());
    return m;
}

// ------------------------------------------------------------------------------------------------------------- errors

// "level assembly /kinds/2/connectors/0/size: text" -> "level.assemble /pieces/2/connectors/0/size (prefab '...'): text": the
// pointers of the pure assembler name its own input, the arguments are named differently.
std::string translate_message(std::string msg, const std::vector<std::string>& prefabs) {
    const std::string head = "level assembly ";
    if (msg.rfind(head, 0) != 0) return msg;
    std::string rest = msg.substr(head.size());
    const std::size_t colon = rest.find(':');
    if (colon == std::string::npos || rest.empty() || rest[0] != '/') return msg;
    std::string pointer = rest.substr(0, colon);
    std::string text = rest.substr(colon);
    std::string suffix;
    auto starts = [&](const char* p) { return pointer.rfind(p, 0) == 0; };
    if (starts("/kinds")) {
        pointer = "/pieces" + pointer.substr(6);
        if (pointer.size() > 8) {
            const std::size_t end = pointer.find('/', 8);
            const std::string num = pointer.substr(8, end == std::string::npos ? std::string::npos : end - 8);
            if (!num.empty() && std::all_of(num.begin(), num.end(), [](char c) { return c >= '0' && c <= '9'; })) {
                const std::size_t i = std::size_t(std::stoull(num));
                if (i < prefabs.size()) suffix = " (prefab '" + prefabs[i] + "')";
            }
        }
    } else if (starts("/minPieces")) {
        pointer = "/count/min";
    } else if (starts("/maxPieces")) {
        pointer = "/count/max";
    } else if (starts("/loopChance")) {
        pointer = "/loops/chance";
    } else if (starts("/maxLoops")) {
        pointer = "/loops/max";
    } else if (starts("/loopTolerance")) {
        pointer = "/loops/tolerance";
    } else if (starts("/gates") && text.rfind(": gate options ", 0) == 0) {
        std::string inner = text.substr(std::string(": gate options ").size());
        const std::size_t c2 = inner.find(':');
        std::string p2 = c2 == std::string::npos ? inner : inner.substr(0, c2);
        const std::string tail = c2 == std::string::npos ? std::string() : inner.substr(c2);
        if (p2 == "/prove/maxStates") p2 = "/maxStates";
        pointer = "/gates" + p2;
        text = tail;
    }
    return "level.assemble " + pointer + suffix + text;
}

[[noreturn]] void throw_assembly(const char* code, const Error& e, const std::vector<std::string>& prefabs) {
    throw CommandError(code, translate_message(e.message, prefabs), e.hint);
}

// ------------------------------------------------------------------------------------------------------------- jobs

struct AssembleJob {
    std::vector<lg::PieceKind> kinds;
    std::vector<std::string> prefabs;
    lg::AssembleOptions opt;
    std::unique_ptr<lg::PieceAssembler> run;
    long long seed = 0;
    std::string parent;
    bool dryRun = false;
    int dimensions = 2;
    std::vector<std::string> warnings;
    std::uint64_t sceneGeneration = 0;  // World::scene_generation() when it was created
};

std::shared_ptr<AssembleJob> job_of(Engine::Impl& I, int id) {
    auto it = I.assembleJobs.find(id);
    return it == I.assembleJobs.end() ? nullptr : std::static_pointer_cast<AssembleJob>(it->second);
}

// An assembly belongs to the scene that started it: after a load its pieces would be placed in another scene, so it is dropped.
void drop_stale_jobs(Engine::Impl& I) {
    const std::uint64_t now = I.world.scene_generation();
    for (auto it = I.assembleJobs.begin(); it != I.assembleJobs.end();) {
        if (std::static_pointer_cast<AssembleJob>(it->second)->sceneGeneration != now)
            it = I.assembleJobs.erase(it);
        else
            ++it;
    }
}

std::vector<std::string> entity_names(World& w) {
    std::vector<std::string> out;
    for (Entity e : w.entities()) {
        out.push_back(w.id_of(e));
        if (!w.info(e).name.empty()) out.push_back(w.info(e).name);
    }
    return out;
}

// Reads and checks the arguments, measures every prefab once and creates the assembler (the first attempt's start piece is placed).
std::shared_ptr<AssembleJob> prepare(Engine::Impl& I, const Json& a) {
    if (!a.is_object())
        bad_arg("The arguments must be an object, got " + describe_json_value(a),
                "See level.assemble for the arguments.");
    static const std::vector<std::string> keys = {
        "pieces", "count",   "dimensions", "rotations",         "anyAngle",    "overlapMargin", "match",
        "loops",  "capOpen", "capTag",     "maxOpenConnectors", "maxAttempts", "maxWork",       "gates",
        "seed",   "parent",  "dryRun"};
    for (auto k = a.begin(); k != a.end(); ++k)
        if (std::find(keys.begin(), keys.end(), k.key()) == keys.end())
            bad_arg("/" + k.key() + " is not an argument of level.assemble. " + did_you_mean(k.key(), keys),
                    "docs: AI guide, \"Levels from pieces\" (factoria docs read ai-guide-levels-from-pieces).");
    Parsed p;
    parse_pieces(a, p);
    parse_options(a, p);
    bool anyStart = false;
    for (const lg::PieceKind& k : p.kinds) anyStart = anyStart || k.start;
    if (!anyStart)
        bad_arg("/pieces: no piece has \"start\": true",
                "Mark the piece the level begins with: {\"prefab\":\"prefabs/start_room.prefab.json\",\"start\":true}. "
                "The first "
                "piece marked start is used.");
    if (!p.parent.empty()) {
        const Entity parent = I.world.find(p.parent);
        if (!parent || !I.world.alive(parent))
            throw CommandError("not_found",
                               "/parent: no entity with id or name '" + p.parent + "'. " +
                                   did_you_mean(p.parent, entity_names(I.world)),
                               "Use scene.list_entities to see the valid ids, or leave `parent` out to put the pieces "
                               "under the scene root.");
    }

    auto job = std::make_shared<AssembleJob>();
    // measure each distinct prefab once
    std::map<std::string, Measured> cache;
    for (std::size_t i = 0; i < p.kinds.size(); ++i) {
        auto it = cache.find(p.prefabs[i]);
        if (it == cache.end())
            it = cache.emplace(p.prefabs[i], measure_prefab(I, p.prefabs[i], "/pieces/" + std::to_string(i))).first;
        const Measured& m = it->second;
        p.kinds[i].bounds = m.bounds;
        p.kinds[i].connectors = m.connectors;
        p.kinds[i].tags = m.tags;
        if (it->first == p.prefabs[i] && std::find(job->warnings.begin(), job->warnings.end(),
                                                   m.warnings.empty() ? "" : m.warnings[0]) == job->warnings.end())
            for (const std::string& w : m.warnings) job->warnings.push_back(w);
    }
    job->kinds = p.kinds;
    job->prefabs = p.prefabs;
    job->opt = p.opt;
    job->seed = p.seed;
    job->parent = p.parent;
    job->dryRun = p.dryRun;
    bool any3D = false;
    for (const lg::PieceKind& k : job->kinds) any3D = any3D || k.bounds.is3D;
    job->dimensions = p.opt.dimensions ? p.opt.dimensions : (any3D ? 3 : 2);
    job->sceneGeneration = I.world.scene_generation();
    auto created = lg::PieceAssembler::create(job->kinds, job->opt, std::uint64_t(p.seed));
    if (!created.ok()) throw_assembly("invalid_argument", created.error(), job->prefabs);
    job->run = std::move(created.value());
    return job;
}

// ------------------------------------------------------------------------------------------------------------- results

double r3(double v) {
    const double r = std::round(v * 1000.0) / 1000.0;
    return r == 0.0 ? 0.0 : r;
}
double r2(double v) {
    const double r = std::round(v * 100.0) / 100.0;
    return r == 0.0 ? 0.0 : r;
}
Json vec3_json(const Vec3& v) { return Json::array({r3(v.x), r3(v.y), r3(v.z)}); }

// The Transform.rotation of a piece turned `degrees`: about Z in 2D, about Y in 3D (Euler degrees).
Json rotation_json(double degrees, int dimensions) {
    return dimensions == 3 ? Json::array({0.0, r2(degrees), 0.0}) : Json::array({0.0, 0.0, r2(degrees)});
}

Json bounds_json(const fa::PieceBounds& b) {
    return Json::object({{"min", vec3_json(b.min)}, {"max", vec3_json(b.max)}});
}

Json pieces_json(const std::vector<lg::AssembledPiece>& pieces, int dimensions,
                 const std::vector<std::string>* entities) {
    Json out = Json::array();
    for (std::size_t i = 0; i < pieces.size(); ++i) {
        const lg::AssembledPiece& p = pieces[i];
        Json j = Json::object({{"index", int(i)},
                               {"kind", p.kindName},
                               {"position", vec3_json(p.position)},
                               {"rotation", rotation_json(p.rotationDegrees, dimensions)},
                               {"bounds", bounds_json(p.bounds)},
                               {"parent", p.parent},
                               {"cap", p.cap}});
        if (entities && i < entities->size()) j["entity"] = (*entities)[i];
        out.push_back(j);
    }
    return out;
}

fa::PieceConnector world_connector(const std::vector<lg::PieceKind>& kinds, const lg::AssembledPiece& p,
                                   int connector) {
    return transform_connector(kinds[std::size_t(p.kind)].connectors[std::size_t(connector)], p.matrix);
}

Json connections_json(const lg::AssembledLevel& lv, const std::vector<lg::PieceKind>& kinds,
                      const lg::GateOptions& gates, bool finished) {
    std::map<int, const lg::ProgressGate*> gateOfEdge;
    if (finished)
        for (const lg::ProgressGate& g : lv.gates) gateOfEdge[g.edge] = &g;
    Json out = Json::array();
    for (std::size_t i = 0; i < lv.connections.size(); ++i) {
        const lg::AssembledConnection& c = lv.connections[i];
        const fa::PieceConnector w = world_connector(kinds, lv.pieces[std::size_t(c.pieceA)], c.connectorA);
        Json j = Json::object({{"a", Json::object({{"piece", c.pieceA}, {"connector", c.connectorA}})},
                               {"b", Json::object({{"piece", c.pieceB}, {"connector", c.connectorB}})},
                               {"loop", c.loop},
                               {"position", vec3_json(w.position)},
                               {"facing", vec3_json(w.facing)},
                               {"size", r3(w.size)}});
        if (finished && i < lv.graph.edges.size()) {
            const lg::ProgressEdge& e = lv.graph.edges[i];
            auto g = gateOfEdge.find(int(i));
            if (e.lock.kind == lg::LockKind::Key) {
                j["lock"] = Json::object({{"kind", "key"}, {"key", e.lock.key}, {"consumable", gates.consumableKeys}});
            } else if (e.lock.kind == lg::LockKind::Ability) {
                j["lock"] = Json::object({{"kind", "ability"}, {"ability", e.lock.ability}});
            } else if (g != gateOfEdge.end()) {
                j["lock"] = Json::object({{"kind", "movement"},
                                          {"needJumpHeight", e.needJumpHeight},
                                          {"needJumpHeightBack", e.needJumpHeightBack},
                                          {"needGap", e.needGap}});
            }
            if (g != gateOfEdge.end() && j.contains("lock")) {
                j["lock"]["item"] = g->second->item;
                j["lock"]["order"] = g->second->order;
            }
        }
        out.push_back(j);
    }
    return out;
}

Json open_json(const lg::AssembledLevel& lv) {
    Json out = Json::array();
    for (const lg::OpenConnector& o : lv.open)
        out.push_back(Json::object({{"piece", o.piece},
                                    {"connector", o.connector},
                                    {"position", vec3_json(o.world.position)},
                                    {"facing", vec3_json(o.world.facing)}}));
    return out;
}

Json int_list(const std::vector<int>& v) {
    Json out = Json::array();
    for (int x : v) out.push_back(x);
    return out;
}

Json proof_json(const lg::ProgressReport& r) {
    Json traps = Json::array();
    for (const lg::ProgressTrap& t : r.traps)
        traps.push_back(
            Json::object({{"room", t.room}, {"fromRoom", t.fromRoom}, {"edge", t.edge}, {"message", t.message}}));
    Json problems = Json::array();
    for (const lg::ProgressProblem& pr : r.problems)
        problems.push_back(Json::object(
            {{"kind", pr.kind}, {"room", pr.room}, {"edge", pr.edge}, {"message", pr.message}, {"hint", pr.hint}}));
    return Json::object({{"solvable", r.solvable},
                         {"exhaustive", r.exhaustive},
                         {"criticalPath", int_list(r.criticalPath)},
                         {"backtracking", r.backtracking},
                         {"optionalRooms", int_list(r.optionalRooms)},
                         {"unreachable", int_list(r.unreachable)},
                         {"traps", traps},
                         {"problems", problems}});
}

Json stats_json(const lg::AssembleStats& s) {
    return Json::object({{"attempts", s.attempts},
                         {"work", s.work},
                         {"pieces", s.pieces},
                         {"caps", s.caps},
                         {"loops", s.loops},
                         {"uncapped", s.uncapped},
                         {"matched", s.matched},
                         {"overlapRejected", s.overlapRejected},
                         {"tooFewPieces", s.tooFewPieces},
                         {"missingRequired", s.missingRequired},
                         {"tooManyOpen", s.tooManyOpen},
                         {"gatesFailed", s.gatesFailed}});
}

// Creates the entities of a finished level: one instance of each piece's prefab, its Transform position and rotation replaced by the
// placement (the prefab's scale is kept), under `parent`. Any failure destroys everything created so far.
std::vector<std::string> instantiate_level(Engine::Impl& I, AssembleJob& job, const lg::AssembledLevel& lv,
                                           std::vector<std::string>& warnings) {
    Entity parent = kNullEntity;
    if (!job.parent.empty()) {
        parent = I.world.find(job.parent);
        if (!parent || !I.world.alive(parent))
            throw CommandError(
                "not_found", "The parent entity '" + job.parent + "' no longer exists, so the level was not created",
                "Pass an entity that exists when the level is finished (scene.list_entities lists them).");
    }
    std::vector<Entity> created;
    std::vector<Entity> roots;
    auto rollback = [&] {
        for (Entity e : created)
            if (I.world.alive(e)) I.world.destroy(e);
        I.world.flush();
    };
    for (std::size_t i = 0; i < lv.pieces.size(); ++i) {
        const lg::AssembledPiece& p = lv.pieces[i];
        Json ov = placement_overrides();
        ov["name"] = p.kindName + " " + std::to_string(i);
        ov["components"]["Transform"]["position"] = vec3_json(p.position);
        ov["components"]["Transform"]["rotation"] = rotation_json(p.rotationDegrees, job.dimensions);
        LoadReport report;
        Entity e = instantiate_prefab(I.world, job.prefabs[std::size_t(p.kind)], parent, report, ov);
        created.insert(created.end(), report.created.begin(), report.created.end());
        if (!e || !I.world.alive(e) || report.error_count() > 0) {
            rollback();
            std::string detail;
            for (const LoadMessage& m : report.messages)
                if (m.severity == LoadMessage::Severity::Error) detail += "\n  " + m.to_string();
            throw CommandError(
                "failed",
                "Cannot create piece " + std::to_string(i) + " ('" + p.kindName + "', prefab '" +
                    job.prefabs[std::size_t(p.kind)] + "'):" + (detail.empty() ? " the prefab did not load" : detail),
                "The level was not created: nothing was left in the scene. Fix the prefab and call again.");
        }
        for (const LoadMessage& m : report.messages)
            if (m.severity == LoadMessage::Severity::Warning)
                warnings.push_back("piece " + std::to_string(i) + ": " + m.to_string());
        roots.push_back(e);
    }
    std::vector<std::string> ids;
    for (Entity e : roots) ids.push_back(I.world.id_of(e));
    return ids;
}

// A finished job: the level, instantiated unless dryRun. The job is over whatever happens here.
Json finish_job(Engine::Impl& I, AssembleJob& job) {
    auto r = job.run->result();
    if (!r.ok()) throw_assembly("failed", r.error(), job.prefabs);
    const lg::AssembledLevel& lv = r.value();
    std::vector<std::string> warnings = job.warnings;
    std::vector<std::string> entities;
    if (!job.dryRun) entities = instantiate_level(I, job, lv, warnings);

    lg::ProgressReport proof = lv.report;
    std::vector<int> mainPath = lv.mainPath;
    if (lv.gates.empty() && lv.report.criticalPath.empty() && lv.report.route.empty()) {
        // No gates: the proof is still worth having (is the goal reachable, which rooms are dead ends).
        lg::ProveOptions po;
        po.maxStates = job.opt.gates.prove.maxStates;
        auto pr = lg::prove_progression(lv.graph, job.opt.gates.movement, {}, po);
        if (pr.ok()) {
            proof = std::move(pr.value());
            mainPath = proof.criticalPath;
        } else {
            proof = lg::ProgressReport{};
            proof.problems.push_back({"not_proven", -1, -1, pr.error().message, pr.error().hint});
        }
    }
    Json items = Json::array();
    for (const lg::ProgressItem& it : lv.graph.items) {
        Json j = Json::object({{"piece", it.room}, {"kind", it.kind == lg::ItemKind::Key ? "key" : "ability"}});
        if (it.kind == lg::ItemKind::Key)
            j["key"] = it.key;
        else
            j["ability"] = it.ability;
        j["consumable"] = it.consumable;
        items.push_back(j);
    }
    Json out = Json::object({{"seed", job.seed},
                             {"attempt", lv.stats.attempts},
                             {"attemptSeed", std::to_string(lv.attemptSeed)},
                             {"dimensions", job.dimensions == 3 ? "3d" : "2d"},
                             {"start", lv.graph.start},
                             {"goal", lv.graph.goal},
                             {"dryRun", job.dryRun},
                             {"pieces", pieces_json(lv.pieces, job.dimensions, job.dryRun ? nullptr : &entities)},
                             {"connections", connections_json(lv, job.kinds, job.opt.gates, true)},
                             {"open", open_json(lv)},
                             {"items", items},
                             {"mainPath", int_list(mainPath)},
                             {"proof", proof_json(proof)},
                             {"stats", stats_json(lv.stats)}});
    if (!job.parent.empty()) out["parent"] = job.parent;
    if (!warnings.empty()) {
        Json w = Json::array();
        for (const std::string& s : warnings) w.push_back(s);
        out["warnings"] = w;
    }
    return out;
}

int job_id_arg(const Json& a) {
    if (!a.contains("job"))
        bad_arg("Missing 'job'", "It is the number level.assemble_start returned. Example: {\"job\": 1}.");
    long long id = 0;
    if (!whole_number(a["job"], id) || id < 1 || id > std::numeric_limits<int>::max())
        bad_arg("'job' must be the whole number level.assemble_start returned, got " + describe_json_value(a["job"]),
                "Example: {\"job\": 1}.");
    return int(id);
}

}  // namespace

void Engine::drop_assemble_jobs(const std::vector<int>& jobs) {
    for (int id : jobs) impl_->assembleJobs.erase(id);
}

void register_assemble_commands(Engine&, Engine::Impl& I) {
    // The arguments of level.assemble and level.assemble_start: the same schema, in two literals (MSVC limits one to ~16 KB).
    const Json assembleSchema = parse_schema(
        R"json({"type":"object","required":["pieces"],"properties":{
      "pieces":{"type":"array","minItems":1,"maxItems":128,"description":"The kinds of piece the level is built from, one per prefab: rooms, corridors, corners, junctions, caps. Each prefab has a LevelPiece on its root (the box that rejects overlaps) and Connector children (its openings). The prefab's own root position and rotation are replaced by the placement; its scale is kept and counted.","items":{"type":"object","required":["prefab"],"properties":{
        "prefab":{"type":"string","description":"Project-relative path of the prefab, e.g. prefabs/room.prefab.json."},
        "name":{"type":"string","description":"What the result calls this kind. Unique among the pieces. Default: the file name without .prefab.json."},
        "weight":{"type":"integer","minimum":0,"maximum":1000,"default":1,"description":"Chance among the kinds that fit a connector. 0 = placed only to meet minCount or required."},
        "minCount":{"type":"integer","minimum":0,"maximum":256,"default":0,"description":"At least this many of the kind in the level."},
        "maxCount":{"type":"integer","minimum":0,"maximum":256,"default":0,"description":"At most this many (0 = no limit)."},
        "unique":{"type":"boolean","default":false,"description":"At most one of this kind."},
        "required":{"type":"boolean","default":false,"description":"At least one of this kind."},
        "start":{"type":"boolean","default":false,"description":"The level can begin with this kind: the first piece marked start is piece 0, placed at the origin without rotation. At least one piece must be marked."},
        "goal":{"type":"boolean","default":false,"description":"This kind can be the goal: the farthest piece of a goal kind. When none is marked any non-passage piece can."},
        "passage":{"type":"boolean","default":false,"description":"A corridor or junction: it holds no key, ability or goal."}}}},
      "count":{"type":["object","integer"],"description":"How many pieces to grow from the start (the start included, caps not counted): {min, max} (defaults 6 and 12) or one number for both. 1..256.","properties":{"min":{"type":"integer","minimum":1,"maximum":256,"description":"At least this many pieces (default 6)."},"max":{"type":"integer","minimum":1,"maximum":256,"description":"At most this many pieces (default 12, or min when that is larger)."}}},
      "dimensions":{"type":"string","enum":["2d","3d","auto"],"default":"auto","description":"2d turns pieces about Z (x right, y up; the result's rotation is [0,0,degrees]); 3d about Y (forward is -Z; rotation is [0,degrees,0]). auto: 3d when any piece has a 3D box."},
      "rotations":{"type":"array","items":{"type":"integer"},"description":"The turns a piece may take, in whole degrees. Default [0, 90, 180, 270]. Use [0, 180] to keep pieces upright."},
      "anyAngle":{"type":"boolean","default":false,"description":"Turn each piece by whatever aligns the two connectors' facings (diagonal corridors), ignoring `rotations`. Angles are rounded to a hundredth of a degree."},
      "overlapMargin":{"type":"number","default":0.01,"description":"Two pieces may overlap by up to this much on every axis (world units, -1000..1000). Negative keeps a gap between them."},
      "match":{"type":"object","description":"When two connectors join: the same type (or a compatible pair), equal size within a tolerance and facing each other.","properties":{
        "sizeTolerance":{"type":"number","default":0.01,"description":"The sizes may differ by this much (world units)."},
        "facingTolerance":{"type":"number","default":0.01,"description":"The facings must oppose within this: dot(a, b) <= -(1 - tolerance); 0.01 is about 8 degrees."},
        "compatibleTypes":{"type":"array","items":{"type":"array","items":{"type":"string"},"minItems":2,"maxItems":2},"description":"Pairs of Connector types that join although they differ, e.g. [[\"door\",\"archway\"]] (both orders count)."}}},
      "loops":{"type":"object","description":"Rings: two open connectors of two placed pieces that coincide and match can be joined.","properties":{
        "chance":{"type":"number","minimum":0,"maximum":1,"default":0.5,"description":"Chance to join each coincident pair."},
        "max":{"type":"integer","minimum":0,"maximum":256,"default":4,"description":"At most this many loops (0 closes none)."},
        "tolerance":{"type":"number","default":0.05,"description":"Two open connectors coincide when closer than this (world units)."}}},
      "capOpen":{"type":"boolean","default":false,"description":"Close every open connector a cap piece fits (a piece whose LevelPiece tags hold `capTag`, with one connector). A cap is a dead end: no key, ability or goal goes there."},
      "capTag":{"type":"string","default":"cap","description":"The LevelPiece tag that marks a cap piece."},)json"
        R"json(
      "maxOpenConnectors":{"type":"integer","minimum":-1,"default":-1,"description":"-1 = any. Otherwise a level with more connectors left open (after caps) is thrown away and the next attempt tried."},
      "maxAttempts":{"type":"integer","minimum":1,"maximum":256,"default":16,"description":"Levels tried (each with the next derived seed) before giving up with the reason."},
      "maxWork":{"type":"integer","minimum":1,"maximum":200000000,"default":4000000,"description":"A safety net on the candidates tested over all attempts. The default is far above normal use; it never depends on the speed of the machine."},
      "gates":{"type":"object","description":"Put locks, keys and abilities on the level and prove it can be finished: keys + abilities > 0. The result tells where (connections[].lock, items[]); the game places its own doors and pickups.","properties":{
        "keys":{"type":"integer","minimum":0,"maximum":32,"default":0,"description":"Doors locked by a key (key ids 1..keys)."},
        "consumableKeys":{"type":"boolean","default":false,"description":"Each key opens one door and is used up."},
        "movement":{"type":"object","description":"The numbers of the game's player, in game units: tileSize (16), gravity (1500), runSpeed (300), jumpSpeed (620), airJumps (0), dashDistance (0). Only used with abilities that change the movement.","properties":{"tileSize":{"type":"number","description":"Size of one tile in game units (default 16)."},"gravity":{"type":"number","description":"Gravity in game units per second squared (default 1500)."},"runSpeed":{"type":"number","description":"Run speed in game units per second (default 300)."},"jumpSpeed":{"type":"number","description":"Jump take-off speed in game units per second (default 620)."},"airJumps":{"type":"integer","description":"Extra jumps in the air (0 = none, 1 = double jump)."},"dashDistance":{"type":"number","description":"Distance of a dash in game units (0 = no dash)."}}},
        "abilities":{"type":"array","description":"Each ability gates one door of the main path: a ledge or gap only its reach covers, or (opensLocks) a lock named after it.","items":{"type":"object","required":["name"],"properties":{"name":{"type":"string","description":"The ability's name, unique."},"addAirJumps":{"type":"integer","description":"Air jumps it adds (1 = double jump)."},"dashDistance":{"type":"number","description":"Dash distance it gives; replaces the model's when larger."},"jumpSpeed":{"type":"number","description":"Jump speed it gives; replaces the model's when larger."},"opensLocks":{"type":"boolean","default":false,"description":"Doors can be locked with this ability's name (a key card, bombs)."}}}},
        "sideBranchChance":{"type":"number","minimum":0,"maximum":1,"default":0.6,"description":"Chance that an item goes in a piece off the main path (an optional area)."},
        "maxStates":{"type":"integer","minimum":1,"maximum":500000,"default":200000,"description":"States the proof of solvability may explore before it reports `exhaustive:false`."}}},
      "seed":{"type":"integer","default":0,"description":"Picks the level: the same pieces, arguments and seed always give the same level, on every platform."},
      "parent":{"type":"string","description":"Id of an entity to put the pieces under (their positions are then relative to it). Default: the scene root."},
      "dryRun":{"type":"boolean","default":false,"description":"Compute and return the level but create no entity."}}})json");

    const char* kDetails = "Measures each prefab once (a scratch copy at position 0 and rotation 0, scale kept), grows "
                           "the level from the start piece "
                           "by joining Connectors, and creates one instance per piece with its Transform position and "
                           "rotation replaced by the "
                           "placement. Nothing is left behind on an error: a prefab that does not load, has no "
                           "Connector or cannot be measured "
                           "names itself and creates nothing. Returns {seed, attempt, attemptSeed (a string), "
                           "dimensions, start, goal, pieces:[{index, "
                           "kind, entity, position, rotation, bounds, parent, cap}], "
                           "connections:[{a:{piece,connector}, b, loop, position, facing, size, "
                           "lock?}], open, items:[{piece, kind, key|ability, consumable}], mainPath, proof:{solvable, "
                           "criticalPath, backtracking, "
                           "optionalRooms, unreachable, traps, problems}, stats, warnings?}. position is the root's "
                           "place; rotation is the Transform "
                           "field (2d [0,0,z], 3d [0,y,0] in degrees); bounds is the piece's world box. A connection "
                           "with `lock` is a door the game has "
                           "to put (lock: {kind:\"key\", key, consumable}, {kind:\"ability\", ability} or "
                           "{kind:\"movement\", needJumpHeight, "
                           "needGap}); items say which piece holds the key or ability. The engine creates no door or "
                           "key entity: the game does, from "
                           "these. With keys or abilities in `gates` the level is proved solvable and trap free. "
                           "Example: level.assemble {\"pieces\":"
                           "[{\"prefab\":\"prefabs/room.prefab.json\",\"start\":true},{\"prefab\":\"prefabs/"
                           "hall.prefab.json\",\"passage\":true,"
                           "\"weight\":3}],\"count\":{\"min\":6,\"max\":10},\"seed\":7}. A script calls it through the "
                           "API; the level does not depend "
                           "on the machine, only on the arguments and the seed.";

    I.commands.add(
        {"level.assemble",
         "Build a level from your own room, corridor and junction prefabs that join where their Connectors meet.",
         std::string(
             "Grows a level from a start piece by joining prefab Connectors (type, size, facing), rejects "
             "overlaps with each LevelPiece box, optionally closes loops, caps open ends and places keys, locks "
             "and abilities, then creates the pieces in the scene. dryRun only returns the level. "
             "level.assemble_start does the same a little per frame." FA_COMMAND_DETAILS) +
             kDetails,
         assembleSchema, false, "scene"},
        [&I](const Json& a) {
            drop_stale_jobs(I);
            std::shared_ptr<AssembleJob> job = prepare(I, a);
            while (!job->run->step(kChunkWork))
                if (command_cancelled())
                    throw CommandError("cancelled", "level.assemble was cancelled; nothing was created",
                                       "Call it again when you want the level.");
            return finish_job(I, *job);
        });

    I.commands.add(
        {"level.assemble_start",
         "Check the arguments of level.assemble, measure the prefabs and start an assembly you advance with "
         "level.assemble_step.",
         std::string(
             "Takes exactly the arguments of level.assemble and checks them at once (the same errors, nothing created) "
             "and "
             "measures every prefab in this call (it loads them), so call it at a loading point: a prefab edited while "
             "the job is open is not measured again, the last step instantiates the file as it is then. Returns {job, "
             "kinds (the number of piece kinds), dimensions, seed}. Then call level.assemble_step {job} until it "
             "answers done: its `result` is what "
             "level.assemble returns, and the entities are created at that moment, not before. The level does not "
             "depend "
             "on how the steps are cut. A job belongs to the scene that started it (a scene load drops it); at most 8 "
             "run "
             "at once. Scripts do not need this: level.assemble(options) in the script API starts a job and advances "
             "it every frame." FA_COMMAND_DETAILS) +
             "Any `work` or `budgetMs` of the steps gives the same level and the same stats.work. Example: "
             "level.assemble_start "
             "{\"pieces\":[{\"prefab\":\"prefabs/room.prefab.json\",\"start\":true}],\"count\":{\"max\":8}}.",
         assembleSchema, false, "scene"},
        [&I](const Json& a) {
            drop_stale_jobs(I);
            if (I.assembleJobs.size() >= kMaxAssembleJobs)
                bad_arg("There are already " + std::to_string(kMaxAssembleJobs) + " assemblies running",
                        "Wait for one to finish (level.assemble_step until done) or drop one with "
                        "level.assemble_cancel {job}.");
            std::shared_ptr<AssembleJob> job = prepare(I, a);
            const int id = I.nextAssembleJob++;
            I.assembleJobs[id] = job;
            return Json::object({{"job", id},
                                 {"kinds", int(job->kinds.size())},
                                 {"dimensions", job->dimensions == 3 ? "3d" : "2d"},
                                 {"seed", job->seed}});
        });

    I.commands.add(
        {"level.assemble_step", "Advance an assembly started with level.assemble_start by a bounded amount of work.",
         "Does at most `work` units (default 200000: candidates tested plus placements, the unit of stats.work) or, "
         "instead (never both), "
         "`budgetMs`: steps until that many milliseconds have passed (at least one step). Returns {done:false, "
         "progress, work, "
         "pieces} while it runs, and {done:true, progress:1, work, result} when the level is finished: `result` is "
         "what "
         "level.assemble returns, and the pieces are created in that call. With `preview` a step that is not done also "
         "returns "
         "`level`: {pieces, connections, open} as the assembler has them now (the attempt in progress; it can restart "
         "with "
         "fewer pieces), so a loading screen can draw it growing." FA_COMMAND_DETAILS
         "Errors (no level in maxAttempts, maxWork, a prefab that fails to instantiate, the parent gone) end the job "
         "and create "
         "nothing. A job whose scene was unloaded no longer exists. Example: level.assemble_step "
         "{\"job\":1,\"work\":50000}.",
         parse_schema(R"json({"type":"object","required":["job"],"properties":{
               "job":{"type":"integer","minimum":1,"description":"The job level.assemble_start returned."},
               "work":{"type":"integer","minimum":1,"maximum":100000000,"description":"Units of work to do in this call (stats.work counts the same units; default 200000). Not together with `budgetMs`."},
               "budgetMs":{"type":"number","exclusiveMinimum":0,"maximum":1000,"description":"Instead of `work` (giving both is an error): step until this many milliseconds have passed (at least one step). How far a job gets in a call then depends on the machine, never the level."},
               "preview":{"type":"boolean","default":false,"description":"A step that is not done also returns `level`, the partial level (pieces, connections, open). Costs a pass over the pieces."}}})json"),
         false, "scene"},
        [&I](const Json& a) {
            drop_stale_jobs(I);
            const int id = job_id_arg(a);
            std::shared_ptr<AssembleJob> job = job_of(I, id);
            if (!job)
                throw CommandError("not_found", "There is no assembly with job " + std::to_string(id),
                                   "A job ends when it finishes, fails, is cancelled, or when its scene is unloaded. "
                                   "level.assemble_start returns the number to use.");
            static const std::vector<std::string> keys = {"job", "work", "budgetMs", "preview"};
            for (auto k = a.begin(); k != a.end(); ++k)
                if (std::find(keys.begin(), keys.end(), k.key()) == keys.end())
                    bad_arg("/" + k.key() + " is not an argument of level.assemble_step. " +
                                did_you_mean(k.key(), keys),
                            "Arguments: job, work, budgetMs, preview.");
            if (a.contains("work") && a.contains("budgetMs"))
                bad_arg("/work and /budgetMs cannot be given together: one counts work units, the other milliseconds",
                        "Give `work` for a count that is the same on every machine (the default 200000), or `budgetMs` "
                        "to fill a time slice.");
            long long work = kFrameWork;
            if (a.contains("work"))
                work = int_at(a["work"], "/work", 1, 100'000'000, "Units of work for this call. Default 200000.");
            double budgetMs = 0.0;
            if (a.contains("budgetMs")) {
                budgetMs = num_at(a["budgetMs"], "/budgetMs", 0.0, 1000.0,
                                  "Milliseconds above 0 and up to 1000. Example: \"budgetMs\": 4.");
                if (budgetMs <= 0.0)
                    bad_arg("/budgetMs must be above 0, got " + describe_json_value(a["budgetMs"]),
                            "Example: \"budgetMs\": 4.");
            }
            const bool preview =
                a.contains("preview") && bool_at(a["preview"], "/preview", "true: return the partial level.");
            try {
                bool done = false;
                if (budgetMs > 0.0) {
                    const auto start = std::chrono::steady_clock::now();
                    do {
                        done = job->run->step(kBudgetChunkWork);
                    } while (
                        !done &&
                        std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count() <
                            budgetMs);
                } else {
                    done = job->run->step(work);
                }
                if (!done) {
                    const lg::AssembledLevel& part = job->run->partial();
                    Json out = Json::object({{"done", false},
                                             {"progress", r3(job->run->progress())},
                                             {"work", job->run->work()},
                                             {"pieces", int(part.pieces.size())}});
                    if (preview)
                        out["level"] =
                            Json::object({{"pieces", pieces_json(part.pieces, job->dimensions, nullptr)},
                                          {"connections", connections_json(part, job->kinds, job->opt.gates, false)},
                                          {"open", open_json(part)}});
                    return out;
                }
                Json out = Json::object({{"done", true}, {"progress", 1.0}, {"work", job->run->work()}});
                out["result"] = finish_job(I, *job);
                I.assembleJobs.erase(id);
                return out;
            } catch (...) {
                I.assembleJobs.erase(id);  // a job that failed has nothing left to step
                throw;
            }
        });

    I.commands.add(
        {"level.assemble_cancel", "Drop an assembly started with level.assemble_start.",
         "Idempotent: an unknown job (finished, failed, already cancelled, or dropped by a scene load) answers "
         "{cancelled:false}. Nothing was created by a job that is cancelled. Example: level.assemble_cancel "
         "{\"job\":1}",
         parse_schema(
             R"json({"type":"object","required":["job"],"properties":{"job":{"type":"integer","minimum":1,"description":"The job level.assemble_start returned."}}})json"),
         false, "scene"},
        [&I](const Json& a) {
            const int id = job_id_arg(a);
            return Json::object({{"cancelled", I.assembleJobs.erase(id) > 0}});
        });

    // Capabilities (capability.h). A capability belongs to a command, not to a call: dryRun creates nothing, but the command that
    // can create entities (and, with `parent`, change the scene) is declared for what it can do.
    declare_command_capabilities(I.commands, {
                                                 {"level.assemble", capability_sets::changes_state()},
                                                 {"level.assemble_start", capability_sets::changes_state()},
                                                 {"level.assemble_step", capability_sets::changes_state()},
                                                 {"level.assemble_cancel", capability_sets::changes_state()},
                                             });
}

}  // namespace fa
