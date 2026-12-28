// See anim_graph_model.h.
#include "anim_graph_model.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <deque>
#include <functional>
#include <set>

#include "fa/core/fs.h"

namespace fa::editor {

namespace {

constexpr std::size_t kMaxPasteBytes = std::size_t(256) << 10;
constexpr std::size_t kMaxPasteStates = 256;
constexpr std::size_t kMaxPasteDepth = 64;
constexpr std::size_t kMaxNameBytes = 128;
constexpr std::size_t kMaxRouteWork = 100000;  // nodes times arrows of a level

const Json& null_json() {
    static const Json none;
    return none;
}
const Json& empty_object() {
    static const Json none = Json::object();
    return none;
}
const Json& empty_array() {
    static const Json none = Json::array();
    return none;
}

// Member `key` of `j`, or null: never `const Json::operator[]` on a key that may be missing. The key is a view so a literal
// binds no temporary to the reference these return (GCC's -Wdangling-reference).
const Json& member(const Json& j, std::string_view key) {
    if (!j.is_object()) return null_json();
    const auto it = j.find(key);
    return it == j.end() ? null_json() : *it;
}
std::string text_of(const Json& j, std::string_view key) {
    const Json& v = member(j, key);
    return v.is_string() ? v.get<std::string>() : std::string();
}
const Json& object_of(const Json& j, std::string_view key) {
    const Json& v = member(j, key);
    return v.is_object() ? v : empty_object();
}
const Json& array_of(const Json& j, std::string_view key) {
    const Json& v = member(j, key);
    return v.is_array() ? v : empty_array();
}

std::vector<std::string> split(const std::string& s, char by) {
    std::vector<std::string> out;
    std::size_t start = 0;
    for (std::size_t i = 0; i <= s.size(); ++i)
        if (i == s.size() || s[i] == by) {
            out.push_back(s.substr(start, i - start));
            start = i + 1;
        }
    return out;
}

std::string short_number(double v) {
    char buffer[32];
    std::snprintf(buffer, sizeof buffer, "%g", std::round(v * 1000.0) / 1000.0);
    return buffer;
}

std::size_t json_depth(const Json& root) {
    std::size_t deepest = 0;
    std::vector<std::pair<const Json*, std::size_t>> open{{&root, 1}};
    while (!open.empty()) {
        const auto [j, depth] = open.back();
        open.pop_back();
        deepest = std::max(deepest, depth);
        if (deepest > kMaxPasteDepth) return deepest;
        if (j->is_structured())
            for (const Json& child : *j) open.emplace_back(&child, depth + 1);
    }
    return deepest;
}

// Where the line from `from` (inside the node) to `to` leaves the node's box.
Vec2 leave_box(const AnimViewNode& n, Vec2 from, Vec2 to) {
    const float dx = to.x - from.x, dy = to.y - from.y;
    if (from.x < n.x || from.x > n.x + n.w || from.y < n.y || from.y > n.y + n.h) return from;
    float t = 1.0f;
    if (dx > 0) t = std::min(t, (n.x + n.w - from.x) / dx);
    if (dx < 0) t = std::min(t, (n.x - from.x) / dx);
    if (dy > 0) t = std::min(t, (n.y + n.h - from.y) / dy);
    if (dy < 0) t = std::min(t, (n.y - from.y) / dy);
    return Vec2{from.x + dx * t, from.y + dy * t};
}

bool segment_hits(Vec2 a, Vec2 b, const AnimViewNode& n) {
    const float start[2] = {a.x, a.y}, step[2] = {b.x - a.x, b.y - a.y};
    const float low[2] = {n.x, n.y}, high[2] = {n.x + n.w, n.y + n.h};
    float enter = 0.0f, exit = 1.0f;  // the part of the segment inside, one axis at a time
    for (int k = 0; k < 2; ++k) {
        if (std::fabs(step[k]) < 1e-6f) {
            if (start[k] < low[k] || start[k] > high[k]) return false;
            continue;
        }
        const float one = (low[k] - start[k]) / step[k], other = (high[k] - start[k]) / step[k];
        enter = std::max(enter, std::min(one, other));
        exit = std::min(exit, std::max(one, other));
    }
    return enter <= exit;
}

// Whether the line passes over a node that is neither of its ends.
bool crosses_a_node(const AnimView& v, const std::vector<Vec2>& path, int from, int to) {
    for (int i = 0; i < int(v.nodes.size()); ++i) {
        if (i == from || i == to) continue;
        for (std::size_t k = 1; k < path.size(); ++k)
            if (segment_hits(path[k - 1], path[k], v.nodes[std::size_t(i)])) return true;
    }
    return false;
}

// The first bow that clears every node, to the right of the way it goes first (so there and back take opposite sides).
// Empty: none of them does, and the line stays straight.
std::vector<Vec2> bowed_path(const AnimView& v, const AnimViewEdge& e, Vec2 from, Vec2 to) {
    const AnimViewNode &a = v.nodes[std::size_t(e.from)], &b = v.nodes[std::size_t(e.to)];
    const float dx = to.x - from.x, dy = to.y - from.y;
    const float len = std::sqrt(dx * dx + dy * dy);
    if (len < 1.0f) return {};
    for (const float bow : {70.0f, -70.0f, 130.0f, -130.0f, 220.0f, -220.0f}) {
        // the control point of a quadratic curve: twice as far as the curve gets
        const Vec2 c{(from.x + to.x) * 0.5f - dy / len * bow * 2.0f, (from.y + to.y) * 0.5f + dx / len * bow * 2.0f};
        const Vec2 p0 = leave_box(a, from, c), p1 = leave_box(b, to, c);
        std::vector<Vec2> path;
        for (int k = 0; k <= 16; ++k) {
            const float t = float(k) / 16.0f, u = 1.0f - t;
            path.push_back(
                Vec2{u * u * p0.x + 2 * u * t * c.x + t * t * p1.x, u * u * p0.y + 2 * u * t * c.y + t * t * p1.y});
        }
        if (!crosses_a_node(v, path, e.from, e.to)) return path;
    }
    return {};
}

float segment_distance(Vec2 p, Vec2 a, Vec2 b) {
    const float dx = b.x - a.x, dy = b.y - a.y;
    const float len = dx * dx + dy * dy;
    const float t = len > 0 ? std::clamp(((p.x - a.x) * dx + (p.y - a.y) * dy) / len, 0.0f, 1.0f) : 0.0f;
    const float x = a.x + dx * t - p.x, y = a.y + dy * t - p.y;
    return std::sqrt(x * x + y * y);
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------- the view --
int AnimView::find(const std::string& key) const {
    for (std::size_t i = 0; i < nodes.size(); ++i)
        if (nodes[i].key == key) return int(i);
    return -1;
}

int AnimView::find_name(const std::string& name) const {
    int other = -1;  // entry, any state or exit: a state of the same name comes first
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        if (nodes[i].name != name) continue;
        if (nodes[i].is_state()) return int(i);
        other = int(i);
    }
    return other;
}

std::string anim_transition_label(const Json& t) {
    std::string label = text_of(t, "when");
    auto add = [&](const std::string& more) { label += (label.empty() ? "" : ", ") + more; };
    if (const Json& f = member(t, "onFinish"); f.is_boolean() && f.get<bool>()) add("on finish");
    if (const Json& e = member(t, "exitTime"); e.is_number()) add("exit " + short_number(e.get<double>()));
    return label;
}

AnimView build_anim_view(const Json& states, const Json& transitions, const Json& entry, const Json& layout,
                         const std::string& machine) {
    AnimView v;
    const std::string prefix = machine.empty() ? std::string() : machine + "/";
    if (!states.is_object() || states.empty()) return v;

    std::map<std::string, int> byName;
    for (auto it = states.begin(); it != states.end(); ++it) {
        AnimViewNode n;
        n.name = it.key();
        n.key = prefix + n.name;
        const Json& def = it.value();
        if (const Json& inner = member(def, "states"); inner.is_object()) {
            n.kind = AnimNodeKind::Machine;
            n.detail = std::to_string(inner.size()) + (inner.size() == 1 ? " state" : " states");
            const Json& history = member(def, "history");
            n.history = history.is_boolean() && history.get<bool>();
        } else if (const Json& blend = member(def, "blend"); blend.is_object()) {
            n.kind = AnimNodeKind::Blend;
            const std::string x = text_of(blend, "x"), y = text_of(blend, "y");
            n.detail = text_of(blend, "type") == "2d" ? "2D blend: " + x + ", " + y : "1D blend: " + x;
        } else {
            n.kind = AnimNodeKind::Clip;
            n.detail = text_of(def, "clip");
            if (n.detail.empty()) n.detail = "(no clip)";
        }
        byName[n.name] = int(v.nodes.size());
        v.nodes.push_back(std::move(n));
    }
    const int stateCount = int(v.nodes.size());

    // Where the level starts, with the condition of each choice.
    std::vector<std::pair<int, std::string>> starts;
    if (entry.is_array()) {
        for (const Json& choice : entry)
            if (const auto it = byName.find(text_of(choice, "to")); it != byName.end()) {
                const std::string when = text_of(choice, "when");
                starts.emplace_back(it->second, when.empty() ? std::string("otherwise") : when);
            }
    } else if (entry.is_string()) {
        if (const auto it = byName.find(entry.get<std::string>()); it != byName.end())
            starts.emplace_back(it->second, "");
    }
    if (starts.empty() && !entry.is_array()) starts.emplace_back(0, "");
    for (const auto& s : starts) v.nodes[std::size_t(s.first)].start = true;

    auto pseudo = [&](AnimNodeKind kind, const std::string& name) {
        AnimViewNode n;
        n.kind = kind;
        n.name = name;
        n.key = prefix + name;
        n.w = kAnimPseudoW;
        n.h = kAnimPseudoH;
        v.nodes.push_back(std::move(n));
        return int(v.nodes.size()) - 1;
    };
    const int entryNode = pseudo(AnimNodeKind::Entry, "entry");
    const int anyNode = pseudo(AnimNodeKind::Any, "*");
    int exitNode = machine.empty() ? -1 : pseudo(AnimNodeKind::Exit, "exit");
    auto exit_node = [&]() {
        if (exitNode < 0) exitNode = pseudo(AnimNodeKind::Exit, "exit");
        return exitNode;
    };

    // The arrows.
    if (transitions.is_array())
        for (std::size_t i = 0; i < transitions.size(); ++i) {
            const Json& t = transitions[i];
            AnimViewEdge e;
            e.index = int(i);
            e.label = anim_transition_label(t);
            const std::string left = text_of(t, "onExit");
            const std::string from = left.empty() ? text_of(t, "from") : left;
            e.fromMachineExit = !left.empty();
            if (from.empty() || from == "*")
                e.from = anyNode;
            else if (const auto it = byName.find(from); it != byName.end())
                e.from = it->second;
            else {
                e.from = anyNode;
                e.label += " (from " + from + "?)";
            }
            const std::string to = text_of(t, "to");
            if (const auto it = byName.find(to); it != byName.end()) {
                e.to = it->second;
            } else if (to.starts_with('/') && to.compare(1, prefix.size(), prefix) == 0) {
                const std::string rest = to.substr(1 + prefix.size());
                const std::string child = rest.substr(0, rest.find('/'));
                if (const auto c = byName.find(child); c != byName.end()) {
                    e.to = c->second;
                    if (child != rest) e.label += " -> " + to;
                }
            }
            if (e.to < 0) {
                e.to = exit_node();
                if (to != "exit") e.label += " -> " + (to.empty() ? std::string("?") : to);
            }
            v.edges.push_back(std::move(e));
        }
    for (const auto& s : starts) {
        AnimViewEdge e;
        e.from = entryNode;
        e.to = s.first;
        e.label = s.second;
        v.edges.push_back(std::move(e));
    }

    // The automatic layout: a column per step from the start, in the order of the file.
    std::vector<int> depth(std::size_t(stateCount), -1);
    const std::size_t count = static_cast<std::size_t>(stateCount);
    std::vector<std::vector<int>> next(count);
    std::vector<int> fromAny;
    for (const AnimViewEdge& e : v.edges) {
        if (e.index < 0 || e.to >= stateCount) continue;
        if (e.from == anyNode)
            fromAny.push_back(e.to);
        else if (e.from < stateCount)
            next[std::size_t(e.from)].push_back(e.to);
    }
    std::deque<int> open;
    auto seed = [&](int node, int d) {
        if (depth[std::size_t(node)] >= 0) return;
        depth[std::size_t(node)] = d;
        open.push_back(node);
    };
    auto spread = [&]() {
        while (!open.empty()) {
            const int at = open.front();
            open.pop_front();
            for (int to : next[std::size_t(at)]) seed(to, depth[std::size_t(at)] + 1);
        }
    };
    for (const auto& s : starts) seed(s.first, 0);
    spread();
    for (int to : fromAny) seed(to, 1);
    spread();
    int deepest = 0;
    for (int d : depth) deepest = std::max(deepest, d);
    std::map<int, int> rows;
    for (int i = 0; i < stateCount; ++i) {
        const int d = depth[std::size_t(i)] < 0 ? deepest + 1 : depth[std::size_t(i)];
        AnimViewNode& n = v.nodes[std::size_t(i)];
        n.x = 150.0f + float(d) * kAnimColumnStep;
        n.y = float(rows[d]++) * kAnimRowStep;
    }
    int columns = 1;
    for (const auto& r : rows) columns = std::max(columns, r.first + 1);
    for (std::size_t i = std::size_t(stateCount); i < v.nodes.size(); ++i) {
        AnimViewNode& n = v.nodes[i];
        n.x = n.kind == AnimNodeKind::Exit ? 150.0f + float(columns) * kAnimColumnStep : 0.0f;
        n.y = n.kind == AnimNodeKind::Any ? kAnimRowStep + 10.0f : 10.0f;
    }

    // Saved positions win; an automatic one that would land on a saved one moves down.
    std::vector<char> saved(v.nodes.size(), 0);
    for (std::size_t i = 0; i < v.nodes.size(); ++i) {
        const Json& p = member(layout, v.nodes[i].key);
        if (!p.is_array() || p.size() != 2 || !p[0].is_number() || !p[1].is_number()) continue;
        const double x = p[0].get<double>(), y = p[1].get<double>();
        if (!std::isfinite(x) || !std::isfinite(y)) continue;
        v.nodes[i].x = float(std::clamp(x, -1.0e7, 1.0e7));
        v.nodes[i].y = float(std::clamp(y, -1.0e7, 1.0e7));
        saved[i] = 1;
    }
    for (std::size_t i = 0; i < v.nodes.size(); ++i) {
        if (saved[i]) continue;
        AnimViewNode& n = v.nodes[i];
        for (std::size_t tries = 0; tries <= v.nodes.size(); ++tries) {
            bool hit = false;
            for (std::size_t j = 0; j < v.nodes.size() && !hit; ++j) {
                const AnimViewNode& o = v.nodes[j];
                hit = saved[j] && n.x < o.x + o.w && o.x < n.x + n.w && n.y < o.y + o.h && o.y < n.y + n.h;
            }
            if (!hit) break;
            n.y += kAnimRowStep;
        }
    }

    // Arrows between the same two nodes go side by side.
    std::map<std::pair<int, int>, int> arrows, used;
    for (const AnimViewEdge& e : v.edges) ++arrows[std::minmax(e.from, e.to)];
    for (AnimViewEdge& e : v.edges) {
        const std::pair<int, int> pair = std::minmax(e.from, e.to);
        e.slot = used[pair]++;
        e.slots = arrows[pair];
        const AnimViewNode &a = v.nodes[std::size_t(e.from)], &b = v.nodes[std::size_t(e.to)];
        if (e.from == e.to) {
            const float rise = 34.0f + float(e.slot) * 18.0f;
            const Vec2 p0{a.x + a.w * 0.3f, a.y}, p1{a.x + a.w * 0.15f, a.y - rise * 1.3f},
                p2{a.x + a.w * 0.85f, a.y - rise * 1.3f}, p3{a.x + a.w * 0.7f, a.y};
            for (int k = 0; k <= 10; ++k) {
                const float t = float(k) / 10.0f, u = 1.0f - t;
                const float w0 = u * u * u, w1 = 3 * u * u * t, w2 = 3 * u * t * t, w3 = t * t * t;
                e.path.push_back(
                    Vec2{w0 * p0.x + w1 * p1.x + w2 * p2.x + w3 * p3.x, w0 * p0.y + w1 * p1.y + w2 * p2.y + w3 * p3.y});
            }
            continue;
        }
        const AnimViewNode &lo = v.nodes[std::size_t(pair.first)], &hi = v.nodes[std::size_t(pair.second)];
        float dx = (hi.x + hi.w * 0.5f) - (lo.x + lo.w * 0.5f), dy = (hi.y + hi.h * 0.5f) - (lo.y + lo.h * 0.5f);
        const float len = std::sqrt(dx * dx + dy * dy);
        dx = len > 0 ? dx / len : 1.0f;
        dy = len > 0 ? dy / len : 0.0f;
        const float off = (float(e.slot) - float(e.slots - 1) * 0.5f) * std::min(18.0f, 72.0f / float(e.slots));
        const Vec2 ca{a.x + a.w * 0.5f - dy * off, a.y + a.h * 0.5f + dx * off};
        const Vec2 cb{b.x + b.w * 0.5f - dy * off, b.y + b.h * 0.5f + dx * off};
        e.path = {leave_box(a, ca, cb), leave_box(b, cb, ca)};
        // An arrow over a third node would read as two arrows that end at it. A graph of thousands keeps straight lines.
        if (v.nodes.size() * v.edges.size() <= kMaxRouteWork && crosses_a_node(v, e.path, e.from, e.to))
            if (std::vector<Vec2> bowed = bowed_path(v, e, ca, cb); !bowed.empty()) e.path = std::move(bowed);
    }
    return v;
}

int anim_hit_node(const AnimView& v, float x, float y) {
    for (int i = int(v.nodes.size()) - 1; i >= 0; --i) {
        const AnimViewNode& n = v.nodes[std::size_t(i)];
        if (x >= n.x && x <= n.x + n.w && y >= n.y && y <= n.y + n.h) return i;
    }
    return -1;
}

int anim_hit_edge(const AnimView& v, float x, float y, float reach) {
    int best = -1;
    float nearest = reach;
    for (std::size_t i = 0; i < v.edges.size(); ++i) {
        const std::vector<Vec2>& path = v.edges[i].path;
        for (std::size_t k = 1; k < path.size(); ++k) {
            const float d = segment_distance(Vec2{x, y}, path[k - 1], path[k]);
            if (d <= nearest) {
                nearest = d;
                best = int(i);
            }
        }
    }
    return best;
}

AnimPlace anim_place_of(const Json& doc, const std::string& part) {
    AnimPlace place;
    std::string path = part;
    if (part.starts_with("layer ")) {
        const std::size_t colon = part.find(": ");
        place.layer = part.substr(6, colon == std::string::npos ? std::string::npos : colon - 6);
        path = colon == std::string::npos ? std::string() : part.substr(colon + 2);
        place.found = true;
    }
    if (const std::size_t arrow = path.find(" -> "); arrow != std::string::npos) path.resize(arrow);
    std::vector<std::string> names;
    if (path.starts_with('/')) {
        std::vector<std::string> parts = split(path.substr(1), '/');
        for (std::string& s : parts) {
            for (std::size_t at = s.find("~1"); at != std::string::npos; at = s.find("~1", at + 1))
                s.replace(at, 2, "/");
            for (std::size_t at = s.find("~0"); at != std::string::npos; at = s.find("~0", at + 1))
                s.replace(at, 2, "~");
        }
        auto number = [](const std::string& s) {
            if (s.empty() || s.size() > 6 || s.find_first_not_of("0123456789") != std::string::npos) return -1;
            return std::stoi(s);
        };
        std::size_t i = 0;
        if (parts.size() >= 2 && parts[0] == "layers") {
            const Json& layers = array_of(doc, "layers");
            const int index = number(parts[1]);
            if (index < 0 || std::size_t(index) >= layers.size()) return place;
            place.layer = text_of(layers[std::size_t(index)], "name");
            place.found = true;
            i = 2;
        }
        while (i + 1 < parts.size() && parts[i] == "states") {
            names.push_back(parts[i + 1]);
            i += 2;
        }
        if (i + 1 < parts.size() && parts[i] == "transitions") {
            place.transition = number(parts[i + 1]);
            place.found = place.transition >= 0;
            for (const std::string& n : names) place.machine += (place.machine.empty() ? "" : "/") + n;
            return place;
        }
    } else if (!path.empty()) {
        names = split(path, '/');
    }
    if (names.empty()) return place;
    place.found = true;
    place.state = names.back();
    names.pop_back();
    for (const std::string& n : names) place.machine += (place.machine.empty() ? "" : "/") + n;
    return place;
}

namespace {

std::size_t last_word(const std::string& text) {
    std::size_t at = text.size();
    while (at > 0) {
        const unsigned char c = static_cast<unsigned char>(text[at - 1]);
        if (!(std::isalnum(c) || c == '_' || c == '.' || c >= 0x80)) break;
        --at;
    }
    return at;
}

}  // namespace

std::vector<std::string> anim_condition_completions(const std::string& text, const Json& params) {
    std::vector<std::string> out;
    const std::string word = text.substr(last_word(text));
    if (!word.empty() && std::isdigit(static_cast<unsigned char>(word.front()))) return out;
    if (params.is_object())
        for (auto it = params.begin(); it != params.end(); ++it) {
            if (it.key() == word) return {};
            if (it.key().starts_with(word)) out.push_back(it.key());
        }
    return out;
}

std::string anim_apply_completion(const std::string& text, const std::string& name) {
    return text.substr(0, last_word(text)) + name;
}

// ---------------------------------------------------------------------------------------------------------------- edits --
void anim_merge_undo(Json& into, const Json& later) {
    if (!later.is_object()) return;
    if (!into.is_object()) into = Json::object({{"files", Json::array()}, {"entities", Json::array()}});
    for (const Json& f : array_of(later, "files")) {
        Json* have = nullptr;
        for (Json& g : into["files"])
            if (text_of(g, "path") == text_of(f, "path")) have = &g;
        if (!have)
            into["files"].push_back(f);
        else if (f.contains("now"))
            (*have)["now"] = f["now"];  // the text of the first, the file the last one left
    }
    for (const Json& e : array_of(later, "entities")) {
        Json* have = nullptr;
        for (Json& g : into["entities"])
            if (text_of(g, "entity") == text_of(e, "entity")) have = &g;
        if (!have) {
            into["entities"].push_back(e);
            continue;
        }
        if (!have->contains("fields") || !member(e, "fields").is_object()) continue;  // "remove" stays as it is
        for (auto it = member(e, "fields").begin(); it != member(e, "fields").end(); ++it)
            if (!(*have)["fields"].contains(it.key())) (*have)["fields"][it.key()] = it.value();
    }
}

AnimGraphModel::AnimGraphModel(std::string projectDir, AnimGraphCall call)
    : projectDir_(std::move(projectDir)), call_(std::move(call)) {}

void AnimGraphModel::touched() { ++generation_; }

std::size_t AnimGraphModel::file_seen_now() const {
    if (graph_.empty()) return 0;
    const Result<std::string> body = fs::read_text(projectDir_ + "/" + graph_);
    return body ? std::hash<std::string>{}(*body) : 0;
}

bool AnimGraphModel::open(const std::string& graph, const std::string& entity) {
    if (graph.empty() == entity.empty()) return false;
    const bool same = graph == graph_ && entity == entity_;
    graph_ = graph;
    entity_ = entity;
    if (!same) {
        layer_.clear();
        machine_.clear();
        local_.clear();
        doc_ = Json::object();
    }
    return reload();
}

void AnimGraphModel::close() {
    graph_.clear();
    entity_.clear();
    layer_.clear();
    machine_.clear();
    error_.clear();
    local_.clear();
    doc_ = Json::object();
    loaded_ = false;
    touched();
}

Json AnimGraphModel::target_args() const {
    return graph_.empty() ? Json::object({{"entity", entity_}}) : Json::object({{"graph", graph_}});
}

CommandResult AnimGraphModel::call(const std::string& name, const Json& args) { return call_(name, args); }

std::string AnimGraphModel::fail_text(const CommandResult& r) const {
    std::string text = text_of(r.error, "message");
    if (text.empty()) text = "the command failed";
    if (const std::string hint = text_of(r.error, "hint"); !hint.empty()) text += " " + hint;
    return text;
}

bool AnimGraphModel::reload() {
    if (!is_open()) return false;
    fileSeen_ = file_seen_now();  // before the read: a write in between is seen by the next look
    Json args = target_args();
    if (!layer_.empty()) args["layer"] = layer_;
    CommandResult r = call("animator.get", args);
    if (!r.ok && !layer_.empty()) {  // the layer may be gone
        layer_.clear();
        machine_.clear();
        r = call("animator.get", target_args());
    }
    loaded_ = r.ok && r.result.is_object();
    if (loaded_) {
        doc_ = r.result;
        error_.clear();
    } else {
        doc_ = Json::object();
        error_ = fail_text(r);
    }
    while (!machine_.empty()) {  // out of a machine that is gone
        const Json* def = state_def(machine_);
        if (def && member(*def, "states").is_object()) break;
        const std::size_t slash = machine_.rfind('/');
        machine_ = slash == std::string::npos ? std::string() : machine_.substr(0, slash);
    }
    touched();
    return loaded_;
}

std::string AnimGraphModel::revision() const { return text_of(doc_, "revision"); }

bool AnimGraphModel::show_layer(const std::string& layer) {
    layer_ = layer;
    machine_.clear();
    return reload() && layer_ == layer;
}

bool AnimGraphModel::show_machine(const std::string& machine) {
    if (!machine.empty()) {
        const Json* def = state_def(machine);
        if (!def || !member(*def, "states").is_object()) return false;
    }
    machine_ = machine;
    touched();
    return true;
}

bool AnimGraphModel::up() {
    if (machine_.empty()) return false;
    const std::size_t slash = machine_.rfind('/');
    machine_ = slash == std::string::npos ? std::string() : machine_.substr(0, slash);
    touched();
    return true;
}

const Json* AnimGraphModel::state_def(const std::string& path) const {
    const Json* at = &doc_;
    for (const std::string& name : split(path, '/')) {
        const Json& states = member(*at, "states");
        if (!states.is_object() || !states.contains(name)) return nullptr;
        at = &member(states, name);
    }
    return path.empty() ? nullptr : at;
}

const Json* AnimGraphModel::level() const { return machine_.empty() ? &doc_ : state_def(machine_); }

const Json& AnimGraphModel::level_states() const {
    const Json* l = level();
    return l ? object_of(*l, "states") : empty_object();
}

const Json& AnimGraphModel::level_transitions() const {
    const Json* l = level();
    return l ? array_of(*l, "transitions") : empty_array();
}

const Json& AnimGraphModel::level_entry() const {
    if (!machine_.empty()) {
        const Json* l = level();
        return l ? member(*l, "entry") : null_json();
    }
    const Json& state = layer_.empty() ? member(doc_, "state") : member(member(doc_, "settings"), "state");
    return state.is_string() && !state.get_ref<const std::string&>().empty() ? state : null_json();
}

const Json& AnimGraphModel::layer_def() const {
    if (!layer_.empty())
        for (const Json& l : array_of(doc_, "layers"))
            if (text_of(l, "name") == layer_) return l;
    return null_json();
}

const AnimView& AnimGraphModel::view() {
    if (viewGeneration_ == generation_) return view_;
    Json layout = object_of(doc_, "layout");
    if (graph_.empty()) {
        layout = Json::object();
        const std::string mine = layer_ + '\x1f';
        for (const auto& [key, at] : local_)
            if (key.starts_with(mine)) layout[key.substr(mine.size())] = Json::array({at.x, at.y});
    }
    view_ = build_anim_view(level_states(), level_transitions(), level_entry(), layout, machine_);
    viewGeneration_ = generation_;
    return view_;
}

// One edit of one or more calls: the first refusal undoes what the earlier ones wrote.
struct AnimGraphModel::Batch {
    AnimGraphModel& m;
    AnimGraphEdit out;
    std::string revision;

    explicit Batch(AnimGraphModel& model) : m(model), revision(model.revision()) {
        if (!m.loaded_) {
            out.ok = false;
            out.error = m.is_open() ? m.error_ : "no graph is open";
        }
    }
    bool call(const std::string& command, const Json& args, bool withLayer = true, bool targeted = true) {
        if (!out.ok) return false;
        Json a = args;
        if (targeted) {
            a = m.target_args();
            if (withLayer && !m.layer_.empty()) a["layer"] = m.layer_;
            for (auto it = args.begin(); it != args.end(); ++it) a[it.key()] = it.value();
            if (!revision.empty()) a["revision"] = revision;
        }
        const CommandResult r = m.call(command, a);
        if (!r.ok) {
            out.ok = false;
            out.error = text_of(r.error, "code") == "conflict"
                            ? "The graph changed outside the editor; it was read again. Do the edit once more."
                            : m.fail_text(r);
            return false;
        }
        anim_merge_undo(out.undo, member(member(r.result, "undo"), "args"));
        if (const std::string now = text_of(r.result, "revision"); !now.empty()) revision = now;
        for (const Json& w : array_of(r.result, "warnings")) {
            std::string line = text_of(w, "message");
            if (const std::string at = text_of(w, "pointer"); !at.empty()) line = at + ": " + line;
            if (std::find(out.warnings.begin(), out.warnings.end(), line) == out.warnings.end())
                out.warnings.push_back(std::move(line));
        }
        out.result = r.result;
        return true;
    }
    AnimGraphEdit finish() {
        if (!out.ok && !out.undo.is_null()) {
            const CommandResult back = m.call("animator.restore", out.undo);
            if (back.ok)
                out.undo = Json();  // nothing is left to undo
            else
                out.error += " The part already written could not be taken back: " + m.fail_text(back);
        }
        m.reload();
        return out;
    }
};

AnimGraphEdit AnimGraphModel::refused(const std::string& why) const {
    AnimGraphEdit e;
    e.ok = false;
    e.error = why;
    return e;
}

AnimGraphEdit AnimGraphModel::one(const std::string& command, Json args, bool withLayer, bool withMachine) {
    if (withMachine && !machine_.empty()) args["machine"] = machine_;
    Batch b(*this);
    b.call(command, args, withLayer);
    return b.finish();
}

AnimGraphEdit AnimGraphModel::restore(const Json& restoreArgs) {
    AnimGraphEdit e;
    const CommandResult r = call("animator.restore", restoreArgs);
    if (r.ok) {
        e.result = r.result;
        e.undo = member(member(r.result, "undo"), "args");
    } else {
        e.ok = false;
        e.error = text_of(r.error, "code") == "conflict"
                      ? "The file changed outside the editor since that edit, so nothing was written."
                      : fail_text(r);
    }
    reload();
    return e;
}

std::string AnimGraphModel::unique_state_name(const std::string& base, const std::vector<std::string>& taken) const {
    const Json& states = level_states();
    auto used = [&](const std::string& n) {
        return states.contains(n) || n == "exit" || n == "*" || std::find(taken.begin(), taken.end(), n) != taken.end();
    };
    std::string stem;
    for (char c : base)
        if (c != '/') stem += c;
    if (stem.empty()) stem = "state";
    if (!used(stem)) return stem;
    for (int i = 2;; ++i)
        if (std::string n = stem + "_" + std::to_string(i); !used(n)) return n;
}

AnimGraphEdit AnimGraphModel::move_nodes(const std::map<std::string, Vec2>& positions) {
    // Somebody else may have written the file since, its `editor` part alone included: what is held would hide that.
    if (!graph_.empty() && file_seen_now() != fileSeen_) reload();
    const AnimView& v = view();
    const std::string prefix = machine_.empty() ? std::string() : machine_ + "/";
    bool saved = false;
    for (const AnimViewNode& n : v.nodes)
        saved = saved || (graph_.empty() ? local_.contains(layer_ + '\x1f' + n.key)
                                         : member(object_of(doc_, "layout"), n.key).is_array());
    std::map<std::string, Vec2> all;
    if (!saved)  // the first move pins the level as it looks
        for (const AnimViewNode& n : v.nodes) all[n.key] = Vec2{n.x, n.y};
    for (const auto& [key, at] : positions) all[key] = at;
    if (graph_.empty()) {
        for (const auto& [key, at] : all) local_[layer_ + '\x1f' + key] = at;
        touched();
        return {};
    }
    Json out = Json::object();
    for (const auto& [key, at] : all)
        out[key] = Json::array({std::round(double(at.x) * 100.0) / 100.0, std::round(double(at.y) * 100.0) / 100.0});
    // A move changes nothing the graph is judged by, and reading it all again (animator.get) costs what judging it does,
    // a tenth of a second for a few hundred states: what was written is put into what is held instead.
    Batch b(*this);
    if (!b.call("animator.set_layout", Json::object({{"positions", out}}))) return b.finish();
    Json& layout = doc_["layout"];
    if (!layout.is_object()) layout = Json::object();
    for (auto it = out.begin(); it != out.end(); ++it) layout[it.key()] = it.value();
    fileSeen_ = file_seen_now();
    touched();
    return b.out;
}

AnimGraphEdit AnimGraphModel::add_state(AnimNodeKind kind, const std::string& name, const std::string& clip, Vec2 at) {
    const std::string made = unique_state_name(name, {});
    const std::string plays = clip.empty() ? made : clip;
    Batch b(*this);
    Json def;
    if (kind == AnimNodeKind::Machine) {
        def = Json::object(
            {{"states", Json::object({{"idle", Json::object({{"clip", plays}, {"loop", true}})}})}, {"entry", "idle"}});
    } else if (kind == AnimNodeKind::Blend) {
        const Json& params = object_of(doc_, "params");
        std::string x;
        for (auto it = params.begin(); it != params.end() && x.empty(); ++it)
            if (it->is_number()) x = it.key();
        if (x.empty()) {
            x = "speed";
            for (int i = 2; params.contains(x); ++i) x = "speed_" + std::to_string(i);
            b.call("animator.set_param", Json::object({{"name", x}, {"value", 0.0}}), false);
        }
        def = Json::object(
            {{"blend", Json::object({{"type", "1d"},
                                     {"x", x},
                                     {"points", Json::array({Json::object({{"clip", plays}, {"at", 0.0}}),
                                                             Json::object({{"clip", plays}, {"at", 1.0}})})}})},
             {"loop", true}});
    } else {
        def = Json::object({{"clip", plays}, {"loop", true}});
    }
    // The position first: the level as it looks now is pinned, so the new state does not move the others.
    std::map<std::string, Vec2> positions;
    const std::string key = state_path(made);
    bool saved = false;
    for (const AnimViewNode& n : view().nodes) saved = saved || member(object_of(doc_, "layout"), n.key).is_array();
    if (!saved)
        for (const AnimViewNode& n : view().nodes) positions[n.key] = Vec2{n.x, n.y};
    positions[key] = at;
    b.call("animator.set_state", Json::object({{"state", key}, {"fields", def}}));
    if (graph_.empty()) {
        for (const auto& [k, p] : positions) local_[layer_ + '\x1f' + k] = p;
    } else {
        Json out = Json::object();
        for (const auto& [k, p] : positions)
            out[k] = Json::array({std::round(double(p.x) * 100.0) / 100.0, std::round(double(p.y) * 100.0) / 100.0});
        b.call("animator.set_layout", Json::object({{"positions", out}}));
    }
    AnimGraphEdit e = b.finish();
    if (e.ok) e.result = Json::object({{"state", made}});
    return e;
}

AnimGraphEdit AnimGraphModel::remove(const std::vector<std::string>& states, const std::vector<int>& transitions) {
    const std::set<std::string> gone(states.begin(), states.end());
    std::set<int> indices(transitions.begin(), transitions.end());
    if (gone.empty() && indices.empty()) return {};
    // A machine's entry may not name a state that goes: it moves to one that stays.
    std::string newEntry;
    if (!machine_.empty()) {
        const Json& entry = level_entry();
        if (entry.is_string() && gone.contains(entry.get<std::string>()))
            for (auto it = level_states().begin(); it != level_states().end() && newEntry.empty(); ++it)
                if (!gone.contains(it.key())) newEntry = it.key();
    }
    Batch b(*this);
    const std::string machine = machine_;
    for (auto it = indices.rbegin(); it != indices.rend(); ++it) {  // from the last: the earlier indices stay
        Json args = Json::object({{"index", *it}});
        if (!machine.empty()) args["machine"] = machine;
        b.call("animator.remove_transition", args);
    }
    if (!newEntry.empty())
        b.call("animator.set_state",
               Json::object({{"state", machine}, {"fields", Json::object({{"entry", newEntry}})}}));
    for (const std::string& name : states)
        b.call("animator.remove_state", Json::object({{"state", state_path(name)}, {"force", true}}));
    return b.finish();
}

AnimGraphEdit AnimGraphModel::rename_state(const std::string& name, const std::string& newName) {
    if (newName.empty() || newName == name) return {};
    if (newName.size() > kMaxNameBytes) return refused("That name is too long.");
    return one("animator.rename_state", Json::object({{"state", state_path(name)}, {"to", newName}}), true, false);
}

std::string AnimGraphModel::copy(const std::vector<std::string>& names) const {
    const Json& states = level_states();
    const std::set<std::string> wanted(names.begin(), names.end());
    Json picked = Json::object(), transitions = Json::array(), positions = Json::object();
    for (auto it = states.begin(); it != states.end(); ++it)
        if (wanted.contains(it.key())) picked[it.key()] = it.value();
    if (picked.empty()) return {};
    for (const Json& t : level_transitions()) {
        const std::string left = text_of(t, "onExit");  // a machine that exits names itself here, not in `from`
        if (picked.contains(left.empty() ? text_of(t, "from") : left) && picked.contains(text_of(t, "to")))
            transitions.push_back(t);
    }
    for (const AnimViewNode& n : const_cast<AnimGraphModel*>(this)->view().nodes)
        if (n.is_state() && picked.contains(n.name)) positions[n.name] = Json::array({n.x, n.y});
    return Json::object(
               {{"fa.animgraph.clip", 1}, {"states", picked}, {"transitions", transitions}, {"positions", positions}})
        .dump();
}

AnimGraphEdit AnimGraphModel::paste(const std::string& text, Vec2 at, std::vector<std::string>* made) {
    const char* nothing = "The clipboard holds no states of an animation graph.";
    if (text.empty() || text.size() > kMaxPasteBytes) return refused(nothing);
    const Json clip = Json::parse(text, nullptr, false);
    if (clip.is_discarded() || !clip.is_object() || member(clip, "fa.animgraph.clip").is_null())
        return refused(nothing);
    if (json_depth(clip) > kMaxPasteDepth) return refused("The copied states are nested too deeply.");
    const Json& states = object_of(clip, "states");
    if (states.empty() || states.size() > kMaxPasteStates) return refused(nothing);
    const Json& positions = object_of(clip, "positions");

    float left = 0, top = 0;
    bool first = true;
    auto position = [&](const std::string& name, Vec2& out) {
        const Json& p = member(positions, name);
        if (!p.is_array() || p.size() != 2 || !p[0].is_number() || !p[1].is_number()) return false;
        out = Vec2{float(std::clamp(p[0].get<double>(), -1.0e7, 1.0e7)),
                   float(std::clamp(p[1].get<double>(), -1.0e7, 1.0e7))};
        return std::isfinite(out.x) && std::isfinite(out.y);
    };
    for (auto it = states.begin(); it != states.end(); ++it) {
        if (it.key().empty() || it.key().size() > kMaxNameBytes || it.key().find('/') != std::string::npos ||
            it.key() == "*" || it.key() == "exit" || !it->is_object())
            return refused(nothing);
        if (Vec2 p; position(it.key(), p)) {
            left = first ? p.x : std::min(left, p.x);
            top = first ? p.y : std::min(top, p.y);
            first = false;
        }
    }
    std::map<std::string, std::string> names;
    std::vector<std::string> taken;
    for (auto it = states.begin(); it != states.end(); ++it) {
        names[it.key()] = unique_state_name(it.key(), taken);
        taken.push_back(names[it.key()]);
    }
    std::map<std::string, Vec2> places;
    bool saved = false;
    for (const AnimViewNode& n : view().nodes) saved = saved || member(object_of(doc_, "layout"), n.key).is_array();
    if (!saved)
        for (const AnimViewNode& n : view().nodes) places[n.key] = Vec2{n.x, n.y};
    int row = 0;
    for (auto it = states.begin(); it != states.end(); ++it) {
        Vec2 p;
        places[state_path(names[it.key()])] = position(it.key(), p) ? Vec2{at.x + p.x - left, at.y + p.y - top}
                                                                    : Vec2{at.x, at.y + float(row++) * kAnimRowStep};
    }

    const std::string machine = machine_;
    Batch b(*this);
    for (auto it = states.begin(); it != states.end(); ++it)
        b.call("animator.set_state", Json::object({{"state", state_path(names[it.key()])}, {"fields", it.value()}}));
    for (const Json& t : array_of(clip, "transitions")) {
        const char* origin = text_of(t, "onExit").empty() ? "from" : "onExit";
        const auto from = names.find(text_of(t, origin));
        const auto to = names.find(text_of(t, "to"));
        if (from == names.end() || to == names.end()) continue;
        Json fields = t;
        fields[origin] = from->second;
        fields["to"] = to->second;
        Json args = Json::object({{"fields", fields}});
        if (!machine.empty()) args["machine"] = machine;
        b.call("animator.set_transition", args);
    }
    if (graph_.empty()) {
        for (const auto& [k, p] : places) local_[layer_ + '\x1f' + k] = p;
    } else {
        Json out = Json::object();
        for (const auto& [k, p] : places)
            out[k] = Json::array({std::round(double(p.x) * 100.0) / 100.0, std::round(double(p.y) * 100.0) / 100.0});
        b.call("animator.set_layout", Json::object({{"positions", out}}));
    }
    AnimGraphEdit e = b.finish();
    if (e.ok && made) *made = taken;
    return e;
}

AnimGraphEdit AnimGraphModel::duplicate(const std::vector<std::string>& names, std::vector<std::string>* made) {
    const std::string text = copy(names);
    if (text.empty()) return refused("Select the states to duplicate.");
    float left = 0, top = 0;
    bool first = true;
    for (const AnimViewNode& n : view().nodes) {
        if (!n.is_state() || std::find(names.begin(), names.end(), n.name) == names.end()) continue;
        left = first ? n.x : std::min(left, n.x);
        top = first ? n.y : std::min(top, n.y);
        first = false;
    }
    return paste(text, Vec2{left + 32.0f, top + kAnimRowStep * 0.75f}, made);
}

AnimGraphEdit AnimGraphModel::add_transition(const std::string& from, const std::string& to, const Json& extra,
                                             bool onExit) {
    Json fields = Json::object({{onExit ? "onExit" : "from", from}, {"to", to}});
    if (extra.is_object())
        for (auto it = extra.begin(); it != extra.end(); ++it) fields[it.key()] = it.value();
    return one("animator.set_transition", Json::object({{"fields", fields}}), true, true);
}

AnimGraphEdit AnimGraphModel::set_transition(int index, const Json& fields) {
    return one("animator.set_transition", Json::object({{"index", index}, {"fields", fields}}), true, true);
}

AnimGraphEdit AnimGraphModel::move_transition(int index, int toIndex) {
    const int count = int(level_transitions().size());
    if (index < 0 || index >= count || toIndex < 0 || toIndex >= count || index == toIndex) return {};
    return one("animator.move_transition", Json::object({{"index", index}, {"toIndex", toIndex}}), true, true);
}

AnimGraphEdit AnimGraphModel::set_state(const std::string& name, const Json& fields) {
    return one("animator.set_state", Json::object({{"state", state_path(name)}, {"fields", fields}}), true, false);
}

AnimGraphEdit AnimGraphModel::set_start(const std::string& name) {
    if (!machine_.empty()) return set_machine(Json::object({{"entry", name}}));
    if (!layer_.empty()) return set_layer(layer_, Json::object({{"state", name}}));
    if (!level_entry().is_null() && graph_.empty())
        return refused("This Animator names its start state: change Animator.state in the Inspector.");
    return one("animator.set_state", Json::object({{"state", name}, {"fields", Json::object()}, {"first", true}}), true,
               false);
}

AnimGraphEdit AnimGraphModel::set_machine(const Json& fields) {
    if (machine_.empty()) return refused("Only a machine inside another one has an `entry` or a `history`.");
    return one("animator.set_state", Json::object({{"state", machine_}, {"fields", fields}}), true, false);
}

AnimGraphEdit AnimGraphModel::set_param(const std::string& name, const Json& value) {
    return one("animator.set_param", Json::object({{"name", name}, {"value", value}}), false, false);
}

AnimGraphEdit AnimGraphModel::remove_param(const std::string& name) {
    return one("animator.remove_param", Json::object({{"name", name}}), false, false);
}

AnimGraphEdit AnimGraphModel::set_layer(const std::string& layer, const Json& fields) {
    const std::string renamed = text_of(fields, "name");
    const bool shown = layer == layer_ && !renamed.empty() && renamed != layer;
    Batch b(*this);
    b.call("animator.set_layer", Json::object({{"layer", layer}, {"fields", fields}}), false);
    if (b.out.ok && shown) layer_ = renamed;
    return b.finish();
}

AnimGraphEdit AnimGraphModel::remove_layer(const std::string& layer) {
    Batch b(*this);
    b.call("animator.remove_layer", Json::object({{"layer", layer}}), false);
    if (b.out.ok && layer == layer_) {
        layer_.clear();
        machine_.clear();
    }
    return b.finish();
}

AnimGraphEdit AnimGraphModel::move_layer(const std::string& layer, int toIndex) {
    return one("animator.move_layer", Json::object({{"layer", layer}, {"toIndex", toIndex}}), false, false);
}

AnimGraphEdit AnimGraphModel::set_mask(const std::string& name, const Json& mask) {
    if (graph_.empty()) return refused("Named masks are kept in a graph file.");
    return one("animator.set_mask", Json::object({{"name", name}, {"mask", mask}}), false, false);
}

AnimGraphEdit AnimGraphModel::name_mask(const std::string& layer, const std::string& name, const Json& mask) {
    if (graph_.empty()) return refused("Named masks are kept in a graph file.");
    Batch b(*this);
    b.call("animator.set_mask", Json::object({{"name", name}, {"mask", mask}}), false);
    b.call("animator.set_layer", Json::object({{"layer", layer}, {"fields", Json::object({{"mask", name}})}}), false);
    return b.finish();
}

AnimGraphEdit AnimGraphModel::run(const std::string& command, const Json& args) {
    Batch b(*this);
    b.call(command, args.is_object() ? args : Json::object(), false, false);
    return b.finish();
}

}  // namespace fa::editor
