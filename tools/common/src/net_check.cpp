#include "fa/tooling/net_check.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <deque>
#include <filesystem>
#include <format>
#include <map>
#include <optional>
#include <set>
#include <tuple>
#include <utility>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/js_capability_scan.h"
#include "fa/runtime/project.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

constexpr std::size_t kMaxFiles = 4000;               // of each kind
constexpr std::uintmax_t kMaxScriptBytes = 1u << 20;  // a larger script is generated code
constexpr std::uintmax_t kMaxSceneBytes = 16u << 20;
constexpr std::uintmax_t kMaxTotalBytes = 64u << 20;  // of the scenes and prefabs together
constexpr std::size_t kMaxNodes = 100000;             // entities of all the files
constexpr std::size_t kMaxMergedValues = 2000000;     // copied to put entities' overrides on their prefabs
constexpr std::size_t kListedUnread = 8;              // files a note names
constexpr double kEnoughSamples = 60;                 // frames before a field's behaviour says anything
constexpr std::size_t kNone = std::string::npos;

// In the order they are listed: what breaks the game before what only costs.
constexpr const char* kKinds[] = {"desync",      "foreignWrite", "entityMismatch", "openCall",
                                  "unseenSpawn", "overBudget",   "noisyField",     "shortRelevance",
                                  "unusedCall",  "idleField",    "unsentField"};

struct Finding {
    std::string kind, file, entity, field, why, fix;
    int line = 0;
    bool info = false;
    std::string name{};  // the entity's, when its id says nothing
};

// ------------------------------------------------------------------ safe reading of JSON

const Json* member(const Json& object, const char* key) {
    if (!object.is_object()) return nullptr;
    const auto it = object.find(key);
    return it == object.end() ? nullptr : &*it;
}

std::string text_of(const Json& object, const char* key) {
    const Json* v = member(object, key);
    return v && v->is_string() ? v->get<std::string>() : std::string();
}

double number_of(const Json& object, const char* key, double fallback = 0) {
    const Json* v = member(object, key);
    if (!v || !v->is_number()) return fallback;
    const double d = v->get<double>();
    return std::isfinite(d) ? std::clamp(d, -1e15, 1e15) : fallback;
}

// ------------------------------------------------------------------ the project's files

struct Files {
    std::vector<std::string> scenes, prefabs, scripts;  // project-relative, sorted
};

// A file the check could not read: `why` starts with its path.
using Unread = std::map<std::string, std::string>;  // path -> why

Files project_files(const stdfs::path& root, Unread& unread) {
    Files out;
    std::error_code ec;
    stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
    for (; !ec && it != end; it.increment(ec)) {
        std::error_code kind;
        const std::string name = fs::path_to_utf8(it->path().filename());
        if (it->is_directory(kind)) {
            const bool top = it.depth() == 0;
            if (name.starts_with('.') || name == "node_modules" ||
                (top && (name == "build" || name == "tools" || name == "tests")))
                it.disable_recursion_pending();
            continue;
        }
        const std::string rel = fs::path_to_utf8(it->path().lexically_relative(root));
        if (rel.ends_with(".scene.json")) out.scenes.push_back(rel);
        if (rel.ends_with(".prefab.json")) out.prefabs.push_back(rel);
        if (rel.ends_with(".js")) out.scripts.push_back(rel);
    }
    for (auto* list : {&out.scenes, &out.prefabs, &out.scripts}) {
        std::sort(list->begin(), list->end());
        for (std::size_t i = kMaxFiles; i < list->size(); ++i)
            unread.emplace((*list)[i],
                           std::format("{}: over the {} files of its kind it reads", (*list)[i], kMaxFiles));
        if (list->size() > kMaxFiles) list->resize(kMaxFiles);
    }
    return out;
}

// One entity of a scene or a prefab. Its prefab's components are shared by every instance of it; only the types the
// entity gives values of too are copied, to put them over the prefab's.
struct Node {
    std::string file, id;
    const Json* base = nullptr;  // the prefab's components
    const Json* own = nullptr;   // the entity's own, in its file
    std::map<std::string, Json> both;

    const Json* component(const char* type) const {
        if (const auto it = both.find(type); it != both.end()) return &it->second;
        if (own)
            if (const Json* v = member(*own, type)) return v;
        return base ? member(*base, type) : nullptr;
    }
};

bool drawn(const Node& node) {
    for (const char* type : {"Sprite", "Text", "MeshRenderer"})
        if (node.component(type)) return true;
    return false;
}

std::size_t values_in(const Json& value) {
    std::size_t n = 1;
    if (value.is_structured())
        for (const Json& v : value) n += values_in(v);
    return n;
}

struct Loader {
    stdfs::path root;
    std::map<std::string, Json> prefabs;  // path -> its "entity", or null
    std::deque<Json> scenes;              // the nodes point into them
    Unread unread;
    std::uintmax_t bytes = 0;   // of the scenes and prefabs read
    std::size_t merged = 0;     // values copied into Node::both
    bool cutEntities = false;   // there were more than kMaxNodes
    bool cutOverrides = false;  // there was more to merge than kMaxMergedValues

    // The text of one file, nullopt (and the reason in `unread`) when it is too large or cannot be read.
    std::optional<std::string> text(const std::string& rel, std::uintmax_t cap) {
        const stdfs::path path = root / fs::path_from_utf8(rel);
        std::error_code ec;
        const std::uintmax_t size = stdfs::file_size(path, ec);
        if (!ec && size > cap) {
            unread.emplace(rel, std::format("{}: over the {} MB it reads of such a file", rel, cap >> 20));
            return std::nullopt;
        }
        auto read = fs::read_text(fs::path_to_utf8(path));
        if (!read) {
            unread.emplace(rel, rel + ": it cannot be read");
            return std::nullopt;
        }
        return std::move(read.value());
    }

    // A scene or a prefab, null when it was not read.
    Json load(const std::string& rel) {
        const auto source = text(rel, kMaxSceneBytes);
        if (!source) return Json();
        if (source->size() > kMaxTotalBytes - std::min<std::uintmax_t>(bytes, kMaxTotalBytes)) {
            unread.emplace(rel, std::format("{}: the scenes and prefabs before it already take the {} MB it reads", rel,
                                            kMaxTotalBytes >> 20));
            return Json();
        }
        bytes += source->size();
        auto parsed = parse_json(*source, rel);
        if (!parsed) {
            unread.emplace(rel, parsed.error().message);
            return Json();
        }
        return std::move(parsed.value());
    }

    const Json& prefab(const std::string& rel) {
        auto it = prefabs.find(rel);
        if (it == prefabs.end()) {
            Json entity;
            Json file = load(rel);
            if (file.is_object())
                if (const auto e = file.find("entity"); e != file.end() && e->is_object()) entity = std::move(*e);
            it = prefabs.emplace(rel, std::move(entity)).first;
        }
        return it->second;
    }

    // `entity` must live as long as `out`, unless it has no components of its own.
    void walk(const Json& entity, const std::string& file, int depth, std::vector<Node>& out) {
        if (!entity.is_object() || depth > 16) return;
        if (out.size() >= kMaxNodes) {
            cutEntities = true;
            return;
        }
        Node node;
        node.file = file;
        node.id = text_of(entity, "id");
        if (node.id.empty()) node.id = text_of(entity, "name");
        const std::string from = text_of(entity, "prefab");
        const Json* base = nullptr;
        if (!from.empty() && !net_unsafe(from)) base = &prefab(from);  // a std::map: what it points to stays
        if (base && base->is_object()) {
            if (const Json* c = member(*base, "components"); c && c->is_object()) node.base = c;
            if (node.id.empty()) node.id = text_of(*base, "name");
        }
        if (const Json* c = member(entity, "components"); c && c->is_object()) {
            node.own = c;
            for (const auto& [type, value] : c->items()) {
                const Json* under = node.base ? member(*node.base, type.c_str()) : nullptr;
                if (!under || !under->is_object() || !value.is_object()) continue;
                const std::size_t size = values_in(*under) + values_in(value);
                if (size > kMaxMergedValues - merged) {
                    cutOverrides = true;
                    continue;
                }
                merged += size;
                Json& into = node.both[type];
                into = *under;
                into.update(value);
            }
        }
        out.push_back(std::move(node));
        if (base && base->is_object()) {
            if (const Json* children = member(*base, "children"); children && children->is_array())
                for (const Json& child : *children) walk(child, file, depth + 1, out);
        }
        if (const Json* children = member(entity, "children"); children && children->is_array())
            for (const Json& child : *children) walk(child, file, depth + 1, out);
    }

    // A prefab path that leaves the project is not followed.
    static bool net_unsafe(const std::string& path) {
        const stdfs::path p = fs::path_from_utf8(path);
        if (p.is_absolute() || p.has_root_name()) return true;
        return std::any_of(p.begin(), p.end(), [](const stdfs::path& part) { return part == ".."; });
    }
};

// Half the diagonal of what an orthographic camera shows; 0 for any other.
double seen_radius(const Json& camera, const ProjectSettings& settings) {
    const std::string projection = text_of(camera, "projection");
    if (!projection.empty() && projection != "orthographic") return 0;
    double half = number_of(camera, "orthoSize");
    if (half <= 0) half = settings.height / 2.0;
    const double wide = half * settings.width / std::max(1, settings.height);
    return std::sqrt(half * half + wide * wide);
}

// ------------------------------------------------------------------ the scripts

bool ident_char(char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '$'; }

std::size_t skip_space(const std::string& s, std::size_t i) {
    while (i < s.size() && std::isspace(static_cast<unsigned char>(s[i]))) ++i;
    return i;
}

// The index of what closes the bracket at `open` of the bare source, or npos.
std::size_t closing(const std::string& bare, std::size_t open) {
    if (open >= bare.size()) return kNone;
    const char a = bare[open], b = a == '{' ? '}' : a == '(' ? ')' : ']';
    int depth = 0;
    for (std::size_t i = open; i < bare.size(); ++i) {
        if (bare[i] == a) ++depth;
        if (bare[i] == b && --depth == 0) return i;
    }
    return kNone;
}

// Every place where `word` stands as a whole word.
std::vector<std::size_t> words(const std::string& s, std::string_view word, std::size_t from = 0,
                               std::size_t to = kNone) {
    std::vector<std::size_t> out;
    for (std::size_t i = s.find(word, from); i != kNone && i < to; i = s.find(word, i + 1)) {
        if (i > 0 && ident_char(s[i - 1])) continue;
        if (i + word.size() < s.size() && ident_char(s[i + word.size()])) continue;
        out.push_back(i);
    }
    return out;
}

// The text of a string literal that starts at or after the blanks at `i`, without escapes.
std::string literal_at(const std::string& code, std::size_t i) {
    i = skip_space(code, i);
    if (i >= code.size() || (code[i] != '"' && code[i] != '\'' && code[i] != '`')) return {};
    const std::size_t end = code.find(code[i], i + 1);
    if (end == kNone || end - i > 200) return {};
    return code.substr(i + 1, end - i - 1);
}

struct ScriptFile {
    std::string path;
    fa::MaskedJs js;
    int line_at(std::size_t offset) const {
        return 1 + static_cast<int>(std::count(
                       js.code.begin(), js.code.begin() + static_cast<std::ptrdiff_t>(std::min(offset, js.code.size())),
                       '\n'));
    }
};

struct Range {
    std::size_t begin = 0, end = 0;
};

// The bodies of the methods called `name`.
std::vector<Range> methods(const ScriptFile& s, const std::string& name) {
    std::vector<Range> out;
    const std::string& bare = s.js.bare;
    for (const std::size_t at : words(bare, name)) {
        std::size_t before = at;
        while (before > 0 && (bare[before - 1] == ' ' || bare[before - 1] == '\t')) --before;
        if (before > 0 && bare[before - 1] == '.') continue;  // a call of it
        const std::size_t open = skip_space(bare, at + name.size());
        if (open >= bare.size() || bare[open] != '(') continue;
        const std::size_t shut = closing(bare, open);
        if (shut == kNone) continue;
        const std::size_t body = skip_space(bare, shut + 1);
        if (body >= bare.size() || bare[body] != '{') continue;
        const std::size_t done = closing(bare, body);
        if (done != kNone) out.push_back({body, done});
    }
    return out;
}

// Whether what follows at `i` writes into what stands before it.
bool written_at(const std::string& bare, std::size_t i) {
    i = skip_space(bare, i);
    while (i < bare.size() && bare[i] == '[') {
        const std::size_t shut = closing(bare, i);
        if (shut == kNone) return false;
        i = skip_space(bare, shut + 1);
    }
    const std::string_view rest = std::string_view(bare).substr(std::min(i, bare.size()));
    if (rest.starts_with("=")) return !rest.starts_with("==") && !rest.starts_with("=>");
    for (const char* op : {"+=", "-=", "*=", "/=", "++", "--", ".push(", ".splice("})
        if (rest.starts_with(op)) return true;
    return false;
}

// "totalScore" holds "score": the words that name what a player would cheat for.
bool precious(const std::string& name) {
    static const std::set<std::string> kWords = {"score", "money", "coin",  "coins",     "gold",   "points", "health",
                                                 "hp",    "ammo",  "cash",  "credits",   "gems",   "gem",    "balance",
                                                 "wins",  "kills", "lives", "inventory", "reward", "xp",     "price"};
    std::string part;
    const auto found = [&] { return kWords.contains(part); };
    for (std::size_t i = 0; i < name.size(); ++i) {
        const auto c = static_cast<unsigned char>(name[i]);
        const bool starts = std::isupper(c) && i > 0 && std::islower(static_cast<unsigned char>(name[i - 1]));
        if (c == '_' || c == '$' || starts) {
            if (found()) return true;
            part.clear();
        }
        if (c != '_' && c != '$') part.push_back(static_cast<char>(std::tolower(c)));
    }
    return found();
}

// The first precious value the code of a range writes, "" without one.
std::string writes_precious(const ScriptFile& s, Range range) {
    const std::string& bare = s.js.bare;
    for (std::size_t i = range.begin; i < range.end && i < bare.size();) {
        if (!ident_char(bare[i])) {
            ++i;
            continue;
        }
        std::size_t end = i;
        while (end < bare.size() && ident_char(bare[end])) ++end;
        const std::string name = bare.substr(i, end - i);
        std::size_t before = i;
        while (before > range.begin && std::isspace(static_cast<unsigned char>(bare[before - 1]))) --before;
        std::size_t word = before;
        while (word > range.begin && ident_char(bare[word - 1])) --word;
        const std::string previous = bare.substr(word, before - word);
        const bool local = previous == "const" || previous == "let" || previous == "var";
        if (!local && precious(name) && written_at(bare, end)) return name;
        if (name == "set" && i > 0 && bare[i - 1] == '.' && end < bare.size() && bare[end] == '(') {
            const std::string key = literal_at(s.js.code, end + 1);
            if (precious(key)) return key;
        }
        i = end;
    }
    return {};
}

struct Call {
    std::string name, from, file;
    int line = 0;
    const ScriptFile* script = nullptr;
    Range handler{0, 0};  // of net.on; {0, 0}: a method of the class
};

// `static calls = { name: { from: ... }, ... }` and `net.on("name", ...)`.
void declared_calls(const ScriptFile& s, std::vector<Call>& out) {
    const std::string& bare = s.js.bare;
    const std::string& code = s.js.code;
    const auto from_of = [&](Range r) {
        for (const std::size_t at : words(bare, "from", r.begin, r.end)) {
            const std::size_t colon = skip_space(bare, at + 4);
            if (colon < bare.size() && bare[colon] == ':') return literal_at(code, colon + 1);
        }
        return std::string();
    };
    for (const std::size_t at : words(bare, "calls")) {
        std::size_t before = at;
        while (before > 0 && std::isspace(static_cast<unsigned char>(bare[before - 1]))) --before;
        if (before < 6 || bare.compare(before - 6, 6, "static") != 0) continue;
        std::size_t i = skip_space(bare, at + 5);
        if (i >= bare.size() || bare[i] != '=') continue;
        i = skip_space(bare, i + 1);
        if (i >= bare.size() || bare[i] != '{') continue;
        const std::size_t shut = closing(bare, i);
        if (shut == kNone) continue;
        for (++i; i < shut;) {
            i = skip_space(bare, i);
            if (i >= shut) break;
            if (bare[i] == ',') {
                ++i;
                continue;
            }
            const std::size_t start = i;
            std::string name;
            if (code[i] == '"' || code[i] == '\'') {
                name = literal_at(code, i);
                i += name.size() + 2;
            } else {
                while (i < shut && ident_char(bare[i])) ++i;
                name = bare.substr(start, i - start);
            }
            // The value: up to the comma of this level.
            int depth = 0;
            const std::size_t value = i;
            for (; i < shut; ++i) {
                const char c = bare[i];
                if (c == '{' || c == '(' || c == '[') ++depth;
                if (c == '}' || c == ')' || c == ']') --depth;
                if (c == ',' && depth == 0) break;
            }
            if (!name.empty()) out.push_back({name, from_of({value, i}), s.path, s.line_at(start), &s, {0, 0}});
        }
    }
    for (const std::size_t at : words(bare, "on")) {
        if (at < 4 || bare.compare(at - 4, 4, "net.") != 0) continue;
        const std::size_t open = skip_space(bare, at + 2);
        if (open >= bare.size() || bare[open] != '(') continue;
        const std::size_t shut = closing(bare, open);
        const std::string name = literal_at(code, open + 1);
        if (shut == kNone || name.empty()) continue;
        out.push_back({name, from_of({open, shut}), s.path, s.line_at(at), &s, {open, shut}});
    }
}

// The names every `call("name"` of a script gives; `computed` when one is not a literal.
void called_names(const ScriptFile& s, std::set<std::string>& out, bool& computed) {
    for (const std::size_t at : words(s.js.bare, "call")) {
        if (at == 0 || s.js.bare[at - 1] != '.') continue;
        const std::size_t open = skip_space(s.js.bare, at + 4);
        if (open >= s.js.bare.size() || s.js.bare[open] != '(') continue;
        const std::string name = literal_at(s.js.code, open + 1);
        if (name.empty())
            computed = true;
        else
            out.insert(name);
    }
}

std::string runs_on(const ScriptFile& s) {
    for (const std::size_t at : words(s.js.bare, "runsOn")) {
        const std::size_t equals = skip_space(s.js.bare, at + 6);
        if (equals < s.js.bare.size() && s.js.bare[equals] == '=') return literal_at(s.js.code, equals + 1);
    }
    return {};
}

// A script that asks who it is may well write only where it should.
bool asks_who_it_is(const ScriptFile& s) {
    for (const char* word : {"isServer", "isMine", "owns", "role"})
        if (!words(s.js.bare, word).empty()) return true;
    return false;
}

// The replicated values of one entity, as "Component.field".
std::set<std::string> replicated(const Json& networked) {
    std::set<std::string> out;
    const Json* fields = member(networked, "fields");
    if (!fields || !fields->is_array() || fields->empty()) return {"Transform.position", "Transform.rotation"};
    for (const Json& f : *fields) {
        if (!f.is_string()) continue;
        const std::string name = f.get<std::string>();
        if (name == "Transform" || name == "Transform.*")
            out.insert({"Transform.position", "Transform.rotation", "Transform.scale"});
        else
            out.insert(name);
    }
    return out;
}

// Where a per-frame hook of `s` writes `field`; npos when it does not.
std::size_t hook_write(const ScriptFile& s, const std::string& field) {
    const std::string& bare = s.js.bare;
    const std::size_t dot = field.find('.');
    if (dot == kNone) return kNone;
    const std::string component = field.substr(0, dot), name = field.substr(dot + 1);
    std::vector<std::string> targets;
    if (component == "Script") targets = {"this." + name};
    if (component == "Transform") targets = {"this.entity." + name, "this.entity.get(Transform)." + name};
    for (const char* hook : {"onUpdate", "onFixedUpdate", "onLateUpdate"}) {
        for (const Range body : methods(s, hook)) {
            for (const std::string& target : targets) {
                for (std::size_t at = bare.find(target, body.begin); at != kNone && at < body.end;
                     at = bare.find(target, at + 1)) {
                    std::size_t end = at + target.size();
                    if (end < bare.size() && ident_char(bare[end])) continue;
                    if (end + 1 < bare.size() && bare[end] == '.' &&
                        (bare[end + 1] == 'x' || bare[end + 1] == 'y' || bare[end + 1] == 'z' ||
                         bare[end + 1] == 'w') &&
                        (end + 2 >= bare.size() || !ident_char(bare[end + 2])))
                        end += 2;
                    if (written_at(bare, end)) return at;
                }
            }
        }
    }
    return kNone;
}

// ------------------------------------------------------------------ the checks

struct Check {
    Loader loader;
    ProjectSettings settings;
    std::vector<Node> nodes;
    std::vector<ScriptFile> scripts;
    std::vector<Finding> findings;
    std::set<std::string> said;  // one finding per kind, place and value

    void add(Finding f) {
        if (said.insert(f.kind + '\n' + f.file + '\n' + f.entity + '\n' + f.field).second)
            findings.push_back(std::move(f));
    }

    const ScriptFile* script(const std::string& path) const {
        for (const ScriptFile& s : scripts)
            if (s.path == path) return &s;
        return nullptr;
    }

    void relevance(const std::map<std::string, double>& seen, double widest) {
        for (const Node& node : nodes) {
            const Json* net = node.component("Networked");
            if (!net) continue;
            const std::string kind = text_of(*net, "relevance");
            const double distance = number_of(*net, "distance");
            const auto here = seen.find(node.file);
            const double radius = here != seen.end() ? here->second : widest;
            if ((!kind.empty() && kind != "distance") || distance <= 0 || radius <= 0 || distance >= radius) continue;
            add({"shortRelevance", node.file, node.id, "Networked.distance",
                 std::format("relevance distance {:.0f} is shorter than the {:.0f} a camera sees from its centre to "
                             "a corner: a player sees it appear and vanish on screen",
                             distance, radius),
                 std::format("Raise Networked.distance to {:.0f} or more, or use relevance \"always\".",
                             std::ceil(radius * 1.2))});
        }
    }

    void calls() {
        std::vector<Call> declared;
        std::set<std::string> called;
        bool computed = false;
        for (const ScriptFile& s : scripts) {
            declared_calls(s, declared);
            called_names(s, called, computed);
        }
        for (const Call& c : declared) {
            if (!called.contains(c.name))
                add({"unusedCall", c.file, "", c.name,
                     "the call \"" + c.name + "\" is declared and no script calls it by a literal name" +
                         (computed ? " (some calls are made with a name built at run time)" : ""),
                     "Remove it (an unused call is still open to whoever may make it), or call it.", c.line, computed});
            if (c.from != "any") continue;
            std::vector<Range> bodies;
            if (c.handler.end > c.handler.begin)
                bodies.push_back(c.handler);
            else
                bodies = methods(*c.script, c.name);
            for (const Range body : bodies) {
                const std::string value = writes_precious(*c.script, body);
                if (value.empty()) continue;
                add({"openCall", c.file, "", c.name,
                     "any client may make the call \"" + c.name + "\", and its handler writes \"" + value + "\"",
                     "Declare from: \"owner\", or check `from` in the handler, and let the server work out the amount "
                     "instead of taking it from the arguments.",
                     c.line});
            }
        }
    }

    void writes() {
        for (const Node& node : nodes) {
            const Json* net = node.component("Networked");
            const Json* component = node.component("Script");
            if (!net || !component) continue;
            const Json* predict = member(*net, "predict");
            if (predict && predict->is_boolean() && predict->get<bool>()) continue;  // the owner is meant to
            const ScriptFile* s = script(text_of(*component, "path"));
            if (!s) continue;
            const std::string where = runs_on(*s);
            if (where == "server" || where == "owner" || asks_who_it_is(*s)) continue;
            for (const std::string& field : replicated(*net)) {
                const std::size_t at = hook_write(*s, field);
                if (at == kNone) continue;
                add({"foreignWrite", s->path, "", field,
                     "it writes the replicated " + field + " of " + node.id +
                         " on every machine: a client's value is overwritten by the server's, and jumps",
                     "Start the hook with `if (!net.isServer) return;`, or give the class `static runsOn = "
                     "\"server\"`.",
                     s->line_at(at)});
            }
        }
    }

    void spawns() {
        for (const ScriptFile& s : scripts) {
            if (runs_on(s) != "server" || words(s.js.bare, "class").size() != 1) continue;
            for (const std::size_t at : words(s.js.bare, "spawnPrefab")) {
                const std::size_t open = skip_space(s.js.bare, at + 11);
                if (open >= s.js.bare.size() || s.js.bare[open] != '(') continue;
                const std::string path = literal_at(s.js.code, open + 1);
                if (path.empty() || Loader::net_unsafe(path)) continue;
                std::vector<Node> made;
                loader.walk(Json::object({{"prefab", path}}), path, 0, made);
                const bool shown = std::any_of(made.begin(), made.end(), [](const Node& n) { return drawn(n); });
                const bool sent = std::any_of(made.begin(), made.end(),
                                              [](const Node& n) { return n.component("Networked") != nullptr; });
                if (!shown || sent) continue;
                add({"unseenSpawn", s.path, "", path,
                     "only the server runs this script, and what it spawns has no Networked: no client sees it",
                     "Add a Networked component to " + path + ".", s.line_at(at)});
            }
        }
    }

    // The file that holds the entity `id`, "" for one made while the game ran.
    std::string file_of(const std::string& id) const {
        for (const Node& node : nodes)
            if (node.id == id && node.file.ends_with(".scene.json")) return node.file;
        return {};
    }

    void session(const Json& net, double budget, std::vector<std::string>& notes) {
        if (const Json* server = member(net, "server")) {
            if (const std::string desync = text_of(*server, "desync"); !desync.empty())
                add({"desync", "", "", "", desync,
                     "Two machines computed different states from the same inputs: see docs/MULTIPLAYER.md, \"When the "
                     "machines differ\"."});
        }
        if (const Json* differences = member(net, "differences"); differences && differences->is_array()) {
            // entity, whether the client has it and the server does not -> the clients it happened to
            std::map<std::pair<std::string, bool>, std::set<int>> only;
            for (const Json& d : *differences) {
                const std::string entity = text_of(d, "entity"), field = text_of(d, "field");
                if (field.empty()) {
                    const Json* extra = member(d, "extra");
                    only[{entity, extra && extra->is_boolean() && extra->get<bool>()}].insert(
                        static_cast<int>(std::clamp(number_of(d, "client"), 0.0, 1000.0)));
                    continue;
                }
                add({"foreignWrite", file_of(entity), entity, field,
                     std::format("client {:.0f} ended with a value the server never had, after a quiet end on a good "
                                 "network: something on that machine writes it",
                                 number_of(d, "client")),
                     "Write it on the server only (`if (!net.isServer) return;`), or predict it (Networked.predict)."});
            }
            for (const auto& [which, who] : only) {
                const auto& [entity, extra] = which;
                std::string clients = who.size() == 1 ? "client " : "clients ";
                for (const int c : who) clients += std::format("{}{}", c == *who.begin() ? "" : ", ", c);
                if (extra)
                    add({"entityMismatch", file_of(entity), entity, "",
                         clients +
                             " ended with this replicated entity, which the server no longer has: it was destroyed "
                             "or stopped being Networked on the server and that machine keeps it",
                         "Destroy it on the server only (`if (!net.isServer) return;`) and leave its Networked on; if "
                         "that happened at the very end, play a few seconds more."});
                else
                    add({"entityMismatch", file_of(entity), entity, "",
                         clients + " ended without this entity, which the server sends to them: a script on that "
                                   "machine destroys it, or loads another scene",
                         "Destroy and load scenes on the server only (`if (!net.isServer) return;`); if it was spawned "
                         "at the very end, play a few seconds more."});
            }
        }
        const Json* traffic = member(net, "traffic");
        if (!traffic || !traffic->is_object()) {
            notes.push_back("This session has no traffic per field (it replicated no value, or it ran rollback or "
                            "lockstep, which send inputs): only its differences and desyncs were checked.");
            return;
        }
        const double seconds = number_of(*traffic, "seconds"), clients = std::max(1.0, number_of(*traffic, "clients"));
        if (const Json* unseen = member(*traffic, "unseen"); unseen && unseen->is_array()) {
            for (const Json& u : *unseen)
                add({"unseenSpawn", "", text_of(u, "name"), "",
                     std::format("the server ended with {:.0f} drawn entities of this name that have no Networked and "
                                 "that no client has",
                                 number_of(u, "count")),
                     "Add a Networked component to what the server spawns, or spawn it on every machine."});
        }
        const Json* entities = member(*traffic, "entities");
        if (!entities || !entities->is_array()) return;
        struct Where {
            std::string entity, name;
        };
        // What never moved anywhere, and who never received a value: one finding for each field.
        std::map<std::string, std::vector<Where>> still, unsent;
        std::set<std::string> moved;
        for (const Json& e : *entities) {
            const std::string entity = text_of(e, "entity"), name = text_of(e, "name");
            const std::string file = file_of(entity);
            const Json* fields = member(e, "fields");
            if (!fields || !fields->is_array()) continue;
            double total = 0, most = 0;
            std::string heaviest;
            for (const Json& f : *fields) {
                const std::string field = text_of(f, "field");
                const double bytes = number_of(f, "bytes"), samples = number_of(f, "samples"),
                             changes = number_of(f, "changes"), range = number_of(f, "range"),
                             step = number_of(f, "step");
                total += bytes;
                if (bytes > most) {
                    most = bytes;
                    heaviest = field;
                }
                if (changes > 0) moved.insert(field);
                if (bytes <= 0 && samples >= kEnoughSamples) {  // one spawned at the very end has had no turn yet
                    unsent[field].push_back({entity, name});
                } else if (bytes > 0 && samples >= kEnoughSamples && changes <= 0) {
                    still[field].push_back({entity, name});
                } else if (samples >= kEnoughSamples && changes >= 0.9 * (samples - 1) &&
                           range <= 3 * std::max(step, 1e-3) && range > 0) {
                    add({"noisyField", file, entity, field,
                         std::format("it changed in almost every frame and never by more than {:.4g} in all: it is "
                                     "sent all the time for a difference nobody sees",
                                     range),
                         std::format("Round it where it is written, or set Networked.precision {{\"{}\": {:.4g}}}.",
                                     field, std::max(range * 2, 0.01)),
                         0, false, name});
                }
            }
            if (seconds < 1) continue;
            const double each = total / seconds / clients;
            if (each > budget)
                add({"overBudget", file, entity, heaviest,
                     std::format("it costs {:.0f} bytes a second for each client (budget {:.0f}); {} is the largest "
                                 "part",
                                 each, budget, heaviest),
                     "Lower Networked.rate, give the field a coarser Networked.precision, or send less of it.", 0,
                     false, name});
        }
        const auto listed = [](const std::vector<Where>& where) {
            std::string out;
            for (std::size_t i = 0; i < where.size() && i < 5; ++i) out += (i ? ", " : "") + where[i].entity;
            if (where.size() > 5) out += std::format(" and {} more", where.size() - 5);
            return out;
        };
        for (const auto& [field, where] : unsent) {
            add({"unsentField", file_of(where.front().entity), where.front().entity, field,
                 "it was never sent to any client in this session (on " + listed(where) + ")",
                 "Check the entity's relevance, or take the field out of Networked.fields.", 0, true,
                 where.front().name});
        }
        for (const auto& [field, where] : still) {
            if (moved.contains(field)) continue;
            add({"idleField", file_of(where.front().entity), where.front().entity, field,
                 "it never changed during the session on any entity that has it (" + listed(where) + ")",
                 "Nothing to do if the server sets it once when it spawns the entity. If both machines already get the "
                 "value from the scene or the prefab, take it out of Networked.fields.",
                 0, true, where.front().name});
        }
    }
};

Json schema_of(const char* text) { return parse_json_lenient(text); }

}  // namespace

Result<Json> net_check(const std::string& projectDir, const NetCheckOptions& options) {
    const stdfs::path root = fs::path_from_utf8(projectDir);
    auto settings = load_project(projectDir);
    if (!settings) return settings.error();

    Check check;
    check.loader.root = root;
    check.settings = settings.value();

    const Files files = project_files(root, check.loader.unread);
    for (const std::string& rel : files.scripts) {
        const auto source = check.loader.text(rel, kMaxScriptBytes);
        if (source) check.scripts.push_back({rel, mask_js_source(*source)});
    }
    std::map<std::string, double> seen;  // of each scene: what its widest camera shows
    double widest = 0;
    for (const std::string& rel : files.scenes) {
        const Json& scene = check.loader.scenes.emplace_back(check.loader.load(rel));
        const std::size_t first = check.nodes.size();
        if (const Json* entities = member(scene, "entities"); entities && entities->is_array())
            for (const Json& e : *entities) check.loader.walk(e, rel, 0, check.nodes);
        for (std::size_t i = first; i < check.nodes.size(); ++i) {
            const Json* camera = check.nodes[i].component("Camera");
            if (!camera) continue;
            const double radius = seen_radius(*camera, check.settings);
            seen[rel] = std::max(seen[rel], radius);
            widest = std::max(widest, radius);
        }
    }
    for (const std::string& rel : files.prefabs) {
        const Json& entity = check.loader.prefab(rel);
        if (entity.is_object()) check.loader.walk(entity, rel, 0, check.nodes);
    }

    check.relevance(seen, widest);
    check.calls();
    check.writes();
    check.spawns();

    std::vector<std::string> notes;
    const bool multiplayer = std::any_of(check.nodes.begin(), check.nodes.end(),
                                         [](const Node& n) { return n.component("Networked") != nullptr; }) ||
                             std::any_of(check.scripts.begin(), check.scripts.end(),
                                         [](const ScriptFile& s) { return !words(s.js.bare, "net").empty(); });
    if (!multiplayer) notes.push_back("This project has no Networked component and no script that uses `net`.");

    const Unread& unread = check.loader.unread;
    if (!unread.empty()) {
        std::string note = "Not read, so not checked: ";
        std::size_t listed = 0;
        for (const auto& [path, why] : unread) {
            if (listed == kListedUnread) break;
            note += (listed++ ? "; " : "") + why;
        }
        if (unread.size() > listed) note += std::format("; and {} more", unread.size() - listed);
        notes.push_back(std::move(note));
    }
    if (check.loader.cutEntities)
        notes.push_back(std::format("Only the first {} entities of the files were checked.", kMaxNodes));
    if (check.loader.cutOverrides)
        notes.push_back("Some entities override too much of their prefabs to check: their prefab's values were used.");

    const auto read = [&unread](const std::vector<std::string>& list) {
        return std::count_if(list.begin(), list.end(),
                             [&unread](const std::string& rel) { return !unread.contains(rel); });
    };
    Json checked = Json::object(
        {{"scenes", read(files.scenes)}, {"prefabs", read(files.prefabs)}, {"scripts", read(files.scripts)}});
    if (!options.session.empty()) {
        const std::string& name = options.session;
        if (name.find_first_of("/\\:") != kNone || name == "." || name == "..")
            return make_error("/session: \"" + name + "\" is not the name of a session.",
                              "Pass the `session` that play.auto answered with, not a path.");
        const std::string path =
            fs::path_to_utf8(root / ".factoria" / "sessions" / fs::path_from_utf8(name) / "session.json");
        const auto loaded = load_json_file(path);
        if (!loaded)
            return make_error("/session: there is no session \"" + name + "\" in .factoria/sessions.",
                              "Run play.auto {\"clients\": 2} and pass the `session` it answers with.");
        const Json* automatic = member(loaded.value(), "auto");
        const Json* net = automatic ? member(*automatic, "net") : nullptr;
        if (!net || !net->is_object())
            return make_error("/session: \"" + name + "\" was not played by several.",
                              "Run play.auto {\"clients\": 2} and pass the `session` it answers with.");
        check.session(*net, options.budgetBytesPerSecond, notes);
        checked["session"] = name;
    } else {
        notes.push_back("Only the files were checked. For what each field costs and does, run play.auto "
                        "{\"clients\": 2} and pass its `session`.");
    }

    const auto order = [](const Finding& f) {
        return std::find(std::begin(kKinds), std::end(kKinds), f.kind) - std::begin(kKinds);
    };
    std::stable_sort(check.findings.begin(), check.findings.end(), [&order](const Finding& a, const Finding& b) {
        const auto x = order(a), y = order(b);
        return std::tie(x, a.file, a.entity, a.field, a.line) < std::tie(y, b.file, b.entity, b.field, b.line);
    });
    Json findings = Json::array();
    for (const Finding& f : check.findings) {
        if (findings.size() >= options.maxFindings) break;
        Json j = Json::object({{"kind", f.kind}, {"severity", f.info ? "info" : "warning"}});
        if (!f.file.empty()) j["file"] = f.file;
        if (f.line > 0) j["line"] = f.line;
        if (!f.entity.empty()) j["entity"] = f.entity;
        if (!f.name.empty() && f.name != f.entity) j["name"] = f.name;
        if (!f.field.empty()) j["field"] = f.field;
        j["why"] = f.why;
        j["fix"] = f.fix;
        findings.push_back(std::move(j));
    }
    return Json::object({{"findings", std::move(findings)},
                         {"total", check.findings.size()},
                         {"checked", std::move(checked)},
                         {"notes", notes}});
}

void register_net_check_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "net.check";
    info.category = "net";
    info.readOnly = true;
    info.summary =
        "Find what will break or cost too much in a multiplayer game: its files, and a session of play.auto {clients}.";
    info.description =
        "Returns {findings: [{kind, severity, file?, line?, entity?, field?, why, fix}], total, checked, notes}. "
        "From the files: openCall (any client may make a call that writes a score or money), foreignWrite (a hook "
        "writes a replicated value on every machine), unseenSpawn (spawned on the server only, without Networked), "
        "shortRelevance (a distance shorter than the camera sees), unusedCall. With `session` also: desync, "
        "entityMismatch (one side lacks an entity), overBudget, noisyField, idleField, unsentField, and the values "
        "where a client ended apart from the server. "
        "Example: net.check {\"session\":\"auto-1\"}" FA_COMMAND_DETAILS
        "The files are read, not run: scripts are searched for literal names, so a call or a prefab named at run time "
        "is not followed, and a script that asks isServer, isMine, owns or role anywhere is trusted. The findings "
        "are in a fixed order. See docs/MULTIPLAYER.md, \"Finding out what goes wrong\".";
    info.inputSchema = schema_of(R"({"type":"object","properties":{
        "session":{"type":"string","description":"A session played by play.auto {clients}: its `session`."},
        "budget":{"type":"number","description":"Bytes a second one entity may cost for one client (default 2048)."},
        "limit":{"type":"integer","description":"Findings listed at most (1..1000, default 200)."}}})");
    registry.add(info, [projectDir](const Json& args) {
        NetCheckOptions options;
        if (args.is_object()) {
            for (const auto& [key, value] : args.items())
                if (key != "session" && key != "budget" && key != "limit")
                    throw CommandError("invalid_argument", "net.check: /" + key + " is not an argument it takes.",
                                       "It takes session, budget and limit.");
            if (const Json* v = member(args, "session")) {
                if (!v->is_string())
                    throw CommandError("invalid_argument",
                                       "net.check: /session: " + describe_json_value(*v) + " is not a text.",
                                       "Pass the `session` that play.auto answered with.");
                options.session = v->get<std::string>();
            }
            const auto number = [&args](const char* key, double fallback, double low, double high) {
                const Json* v = member(args, key);
                if (!v) return fallback;
                if (!v->is_number() || !(v->get<double>() >= low && v->get<double>() <= high))
                    throw CommandError("invalid_argument",
                                       std::format("net.check: /{}: {} is not a number from {:.0f} to {:.0f}.", key,
                                                   describe_json_value(*v), low, high),
                                       "Pass it in that range, or leave it out.");
                return v->get<double>();
            };
            options.budgetBytesPerSecond = number("budget", options.budgetBytesPerSecond, 1, 1e7);
            options.maxFindings = static_cast<std::size_t>(number("limit", 200, 1, 1000));
        }
        const auto result = net_check(projectDir, options);
        if (!result) throw CommandError("net_check", result.error().message, result.error().hint);
        return result.value();
    });
    declare_command_capabilities(registry, {{"net.check", capability_sets::reads()}});
}

}  // namespace fa
