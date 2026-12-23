// The step of the state machine declared in anim_graph.h: paths of substates, what a transition needs to fire, how a
// machine is entered and left, and what of it a save keeps. The graph file and its checks are anim_graph.cpp; what a
// state plays is animation.cpp (glTF) and clip_animator.cpp (2D). Everything walks the JSON as it is: nothing is
// compiled, and a step that changes nothing allocates nothing.

#include <algorithm>
#include <cmath>
#include <format>
#include <iterator>

#include "fa/core/log.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_graph.h"

#include "clip_animator.h"  // animdetail::emit_game_event

namespace fa {

namespace {

constexpr double kExitSlack = 1.0e-6;  // cycles: the rounding of the steps added up
constexpr int kShortStates = 16;       // transitions in a row out of states without length before the warning

const std::string* text_at(const Json& o, const char* key) {
    const auto it = o.find(key);
    return it != o.end() && it->is_string() ? it->get_ptr<const std::string*>() : nullptr;
}

bool flag_at(const Json& o, const char* key) {
    const auto it = o.find(key);
    return it != o.end() && it->is_boolean() && it->get<bool>();
}

// A number held in [lo, hi]; `def` when there is none.
double value_at(const Json& o, const char* key, double def, double lo, double hi) {
    const auto it = o.find(key);
    if (it == o.end() || !it->is_number()) return def;
    const double v = it->get<double>();
    return std::isfinite(v) ? std::clamp(v, lo, hi) : def;
}

// The state `name` of one level, or null.
const Json* child(const Json& states, std::string_view name) {
    if (!states.is_object()) return nullptr;
    for (auto it = states.begin(); it != states.end(); ++it)
        if (std::string_view(it.key()) == name) return it->is_object() ? &*it : nullptr;
    return nullptr;
}

// Whether `when` holds. A text that does not parse, or compares a name that is no parameter, is said once per entity.
bool when_holds(const World& w, Entity e, Animator& a, const std::string& when) {
    const std::shared_ptr<const AnimCondition> c = compile_anim_condition(when);
    bool missing = false;
    const bool holds = anim_condition_holds(*c, a.values, a.rt.triggers, &missing);
    if (!c->valid || missing) {
        // Said once per entity and text; the lists are bounded for scripts that build a new text every step. A
        // trigger that has not fired is "missing" too: it has nothing to say and takes none of the warnings.
        constexpr std::size_t kSaid = 32, kQuiet = 256;
        std::vector<std::string>& said = a.rt.conditionsSeen;
        std::vector<std::string>& quiet = a.rt.conditionsQuiet;
        auto has = [&](const std::vector<std::string>& list) {
            return std::find(list.begin(), list.end(), when) != list.end();
        };
        if (said.size() < kSaid && !has(said) && !has(quiet)) {
            std::vector<std::string> known;
            auto add = [&](const Json& object) {
                if (!object.is_object()) return;
                for (auto it = object.begin(); it != object.end(); ++it)
                    if (std::find(known.begin(), known.end(), it.key()) == known.end()) known.push_back(it.key());
            };
            add(a.values);
            if (const Json* params = anim_machine(a).params) add(*params);
            const std::vector<AnimGraphIssue> issues = anim_condition_issues(*c, known);
            if (!issues.empty()) {
                said.push_back(when);
                FA_WARN("animation", "entity '{}' Animator: `when` {} {}", w.id_of(e), issues.front().message,
                        issues.front().hint);
            } else if (quiet.size() < kQuiet) {
                quiet.push_back(when);
            }
        }
    }
    return holds;
}

// One path and its levels.
struct Side {
    const std::string* path = nullptr;
    AnimPathLevel levels[kAnimMaxDepth];
    int n = 0;

    // The name of the state of level k.
    std::string_view name(int k) const {
        const std::size_t begin = k == 0 ? 0 : levels[k - 1].end + 1;
        return std::string_view(*path).substr(begin, levels[k].end - begin);
    }
    // What is before that name: "" or the path of its machine with the '/'.
    std::string_view prefix(int k) const {
        return std::string_view(*path).substr(0, k == 0 ? 0 : levels[k - 1].end + 1);
    }
    // The transitions of level k: the machine's own, or the outermost ones.
    const Json* transitions(int k, const Json& root) const {
        if (k >= n) return nullptr;
        if (k == 0) return root.is_array() ? &root : nullptr;
        const auto it = levels[k - 1].state->find("transitions");
        return it != levels[k - 1].state->end() && it->is_array() ? &*it : nullptr;
    }
};

// A path that names no state (none played yet) is one level: the transitions from "*" still leave it.
void make_side(Side& side, const Json& states, const std::string& path) {
    side.path = &path;
    side.n = anim_path_levels(states, path, side.levels);
    if (side.n == 0) {
        side.levels[0] = {&states, nullptr, path.size()};
        side.n = 1;
    }
}

bool from_matches(const Json& t, std::string_view name) {
    const std::string* from = text_at(t, "from");
    return !from || *from == "*" || *from == name;
}

// Whether the state of `now` is `prefix` + `name`, or inside the machine of that path.
bool inside(const Side& now, std::string_view prefix, std::string_view name) {
    const std::string_view state = *now.path;
    const std::size_t size = prefix.size() + name.size();
    if (state.size() < size || state.substr(0, prefix.size()) != prefix ||
        state.substr(prefix.size(), name.size()) != name)
        return false;
    if (state.size() == size) return true;
    for (int k = 0; k + 1 < now.n; ++k)
        if (now.levels[k].end == size) return true;
    return false;
}

int ease_index(const Json& o) {
    const std::string* name = text_at(o, "curve");
    if (!name) return 0;
    const std::vector<std::string>& names = clip_ease_names();
    for (std::size_t i = 0; i < names.size(); ++i)
        if (names[i] == *name) return int(i);
    return 0;
}

// What a transition says about how it is taken.
void read_transition(const Json& t, bool boolFade, AnimPick& out) {
    out.fade = 0.2f;
    out.curve = ease_index(t);
    out.frozen = false;
    if (const auto fade = t.find("fade"); fade != t.end()) {
        if (fade->is_number()) {
            out.fade = fade->get<float>();
        } else if (boolFade && fade->is_boolean()) {
            out.fade = fade->get<bool>() ? 1.0f : 0.0f;
        } else if (fade->is_object()) {
            out.fade = float(value_at(*fade, "time", 0.2, 0.0, 1.0e6));
            if (out.curve == 0) out.curve = ease_index(*fade);
            const std::string* from = text_at(*fade, "from");
            out.frozen = from && *from == "frozen";
        }
    }
    out.sync = flag_at(t, "sync");
    out.offset = float(value_at(t, "offset", 0.0, 0.0, 1.0e6));
    out.interrupt = AnimInterrupt::Destination;
    if (const std::string* interrupt = text_at(t, "interrupt")) {
        if (*interrupt == "none") out.interrupt = AnimInterrupt::None;
        if (*interrupt == "source") out.interrupt = AnimInterrupt::Source;
        if (*interrupt == "any") out.interrupt = AnimInterrupt::Any;
    }
}

constexpr const char* kInterruptNames[] = {"none", "source", "destination", "any"};

void emit_state_event(World& w, Entity e, const std::string& event, const std::string& state, const char* otherKey,
                      const std::string& other, const std::string* layer) {
    Json data = Json::object({{"state", state}, {otherKey, other}});
    if (layer) data["layer"] = *layer;
    animdetail::emit_game_event(w, event, e, std::move(data));
}

// The outermost levels `from` and `to` share, at most `kept`.
int shared_levels(const AnimPathLevel* from, int fromCount, const AnimPathLevel* to, int toCount, int kept) {
    int k = 0;
    while (k < fromCount && k < toCount && k < kept && from[k].state == to[k].state) ++k;
    return k;
}

// The levels of `path` that `states` still has: a file that changed may have lost the innermost ones.
int known_levels(const Json& states, std::string_view path, AnimPathLevel (&out)[kAnimMaxDepth]) {
    for (;;) {
        if (const int n = anim_path_levels(states, path, out); n > 0) return n;
        const std::size_t cut = path.rfind('/');
        if (cut == std::string_view::npos) return 0;
        path = path.substr(0, cut);
    }
}

}  // namespace

// ================================================================================================= paths ===============

const Json* anim_sub_states(const Json& state) {
    if (!state.is_object()) return nullptr;
    const auto it = state.find("states");
    return it != state.end() && it->is_object() && !it->empty() ? &*it : nullptr;
}

int anim_path_levels(const Json& states, std::string_view path, AnimPathLevel (&out)[kAnimMaxDepth]) {
    const Json* level = &states;
    std::size_t begin = 0;
    for (int n = 0; n < kAnimMaxDepth;) {
        // The whole rest of the path first: a state may have a '/' in its name.
        if (const Json* state = child(*level, path.substr(begin))) {
            out[n++] = {level, state, path.size()};
            return n;
        }
        bool found = false;
        for (std::size_t cut = path.find('/', begin); cut != std::string_view::npos && !found;
             cut = path.find('/', cut + 1)) {
            const Json* machine = child(*level, path.substr(begin, cut - begin));
            const Json* sub = machine ? anim_sub_states(*machine) : nullptr;
            if (!sub) continue;
            out[n++] = {level, machine, cut};
            level = sub;
            begin = cut + 1;
            found = true;
        }
        if (!found) return 0;
    }
    return 0;
}

const Json* anim_find_state(const Json& states, std::string_view path) {
    AnimPathLevel levels[kAnimMaxDepth];
    const int n = anim_path_levels(states, path, levels);
    return n > 0 ? levels[n - 1].state : nullptr;
}

std::vector<std::string> anim_state_paths(const Json& states) {
    std::vector<std::string> out;
    auto walk = [&](auto&& self, const Json& level, const std::string& prefix, int depth) -> void {
        if (!level.is_object()) return;
        for (auto it = level.begin(); it != level.end(); ++it) {
            out.push_back(prefix + it.key());
            if (const Json* sub = anim_sub_states(*it); sub && depth + 1 < kAnimMaxDepth)
                self(self, *sub, prefix + it.key() + "/", depth + 1);
        }
    };
    walk(walk, states, "", 0);
    return out;
}

bool anim_path_inside(const Json& states, std::string_view path, std::string_view outer) {
    AnimPathLevel levels[kAnimMaxDepth];
    const int n = path.starts_with(outer) ? anim_path_levels(states, path, levels) : 0;
    for (int k = 0; k < n; ++k)
        if (levels[k].end == outer.size()) return true;
    return false;
}

std::string anim_start_state(const Json& states, const std::string& state) {
    if (states.contains(state) || anim_find_state(states, state)) return state;
    return states.begin().key();
}

// ================================================================================================= the step ============

bool anim_pick_transition(const World& w, Entity e, Animator& a, const AnimMachineRuntime& m, const AnimStep& step,
                          AnimPick& out) {
    if (!step.states.is_object() || step.states.empty()) return false;
    const AnimInterrupt rule = step.fading ? m.interrupt : AnimInterrupt::Destination;
    if (rule == AnimInterrupt::None) return false;
    const bool fromCurrent = rule == AnimInterrupt::Destination || rule == AnimInterrupt::Any;
    const bool fromSource = (rule == AnimInterrupt::Source || rule == AnimInterrupt::Any) && !m.fadeFrom.empty();

    Side now, source;
    make_side(now, step.states, step.state);
    if (fromSource) make_side(source, step.states, m.fadeFrom);

    // What has to hold for `t`. A transition of the fade's source reads no `onFinish` nor `exitTime`: those are about
    // the state that no longer plays.
    auto holds = [&](const Json& t, bool ofSource, bool needsCondition) {
        const bool onFinish = flag_at(t, "onFinish");
        const auto exitTime = t.find("exitTime");
        const bool timed = exitTime != t.end() && exitTime->is_number();
        if (ofSource && (onFinish || timed)) return false;
        if (onFinish && !step.finished) return false;
        if (timed && !(m.cycles >= exitTime->get<double>() - kExitSlack)) return false;
        const std::string* when = text_at(t, "when");
        const bool conditional = when && !when->empty();
        // A transition with no condition would fire every step.
        if (needsCondition && !onFinish && !timed && !conditional) return false;
        return !conditional || when_holds(w, e, a, *when);
    };

    auto take = [&](const Json& t, const Side& side, int k, bool ofSource) {
        if (!t.is_object() || t.contains("onExit")) return false;
        const std::string* to = text_at(t, "to");
        if (!to || to->empty()) return false;
        const Json& level = *side.levels[k].states;
        const bool exit = *to == "exit" && !child(level, "exit");
        std::string_view prefix = side.prefix(k), name = *to;
        if (!exit) {
            if (name.starts_with('/') && !child(level, name)) {
                prefix = {};
                name.remove_prefix(1);
            }
            if (inside(now, prefix, name)) return false;
        }
        if (!holds(t, ofSource, true)) return false;
        const Json* taken = &t;
        if (exit) {
            // Out of the machine: the `onExit` transitions of the level above decide where to.
            taken = nullptr;
            int above = k - 1;
            for (; above >= 0 && !taken; --above) {
                const Json* list = side.transitions(above, step.transitions);
                if (!list) return false;
                for (const Json& u : *list) {
                    if (!u.is_object()) continue;
                    const std::string* left = text_at(u, "onExit");
                    const std::string* target = text_at(u, "to");
                    if (!left || *left != side.name(above) || !target || target->empty() || !holds(u, ofSource, false))
                        continue;
                    taken = &u;
                    break;
                }
                if (!taken) return false;
                const std::string& target = *text_at(*taken, "to");
                const Json& outer = *side.levels[above].states;
                if (target == "exit" && !child(outer, "exit")) {
                    taken = nullptr;  // it leaves that machine too
                    continue;
                }
                prefix = side.prefix(above);
                name = target;
                if (name.starts_with('/') && !child(outer, name)) {
                    prefix = {};
                    name.remove_prefix(1);
                }
                out.kept = above;
            }
            if (!taken) return false;  // "exit" all the way out
        } else {
            out.kept = kAnimMaxDepth;
        }
        read_transition(*taken, step.boolFade, out);
        out.cause = &t;
        out.exited = exit;
        out.to.assign(prefix);
        out.to.append(name);
        out.from = *side.path;
        return true;
    };

    for (int k = 0; k < kAnimMaxDepth; ++k) {
        const Json* mine = fromCurrent ? now.transitions(k, step.transitions) : nullptr;
        const Json* theirs = fromSource ? source.transitions(k, step.transitions) : nullptr;
        if (mine)
            for (const Json& t : *mine) {
                if (!t.is_object()) continue;
                if (from_matches(t, now.name(k))) {
                    if (take(t, now, k, false)) return true;
                } else if (theirs == mine && from_matches(t, source.name(k))) {
                    if (take(t, source, k, true)) return true;
                }
            }
        if (theirs && theirs != mine)
            for (const Json& t : *theirs)
                if (t.is_object() && from_matches(t, source.name(k)) && take(t, source, k, true)) return true;
    }
    return false;
}

std::string anim_enter_path(const World& w, Entity e, Animator& a, const AnimMachineRuntime& m, const Json& states,
                            const std::string& path) {
    std::string out = path;
    for (int depth = 0; depth < kAnimMaxDepth; ++depth) {
        const Json* state = anim_find_state(states, out);
        const Json* sub = state ? anim_sub_states(*state) : nullptr;
        if (!sub) break;
        std::string next;
        if (flag_at(*state, "history"))
            for (const auto& [machine, left] : m.history)
                if (machine == out && child(*sub, left)) next = left;
        if (next.empty()) {
            const auto entry = state->find("entry");
            if (entry != state->end() && entry->is_string()) {
                if (child(*sub, entry->get_ref<const std::string&>())) next = entry->get<std::string>();
            } else if (entry != state->end() && entry->is_array()) {
                for (const Json& choice : *entry) {
                    if (!choice.is_object()) continue;
                    const std::string* to = text_at(choice, "to");
                    if (!to || !child(*sub, *to)) continue;
                    const std::string* when = text_at(choice, "when");
                    if (when && !when->empty() && !when_holds(w, e, a, *when)) continue;
                    next = *to;
                    break;
                }
            }
        }
        if (next.empty()) next = sub->begin().key();
        out += '/';
        out += next;
    }
    return out;
}

void anim_log_transition(const World& w, Animator& a, const std::string& layer, const std::string& from,
                         const std::string& to, const AnimPick& how) {
    AnimTransitionLog& log = a.rt.log;
    if (log.slots.empty()) {
        log.slots.resize(kAnimTransitionLog);
        for (AnimTransitionRecord& slot : log.slots) {
            // past what a std::string holds without allocating: a sub-machine path, a `when` of a few comparisons
            slot.from.reserve(48);
            slot.to.reserve(48);
            slot.reason.reserve(96);
        }
    }
    AnimTransitionRecord& slot = log.slots[log.taken++ % log.slots.size()];
    slot.step = w.frame();
    slot.layer = layer;
    slot.from = from;
    slot.to = to;
    std::string& reason = slot.reason;
    reason.clear();
    auto separate = [&] {
        if (!reason.empty()) reason += ", ";
    };
    if (!how.cause) {
        reason += "direct";
        return;
    }
    if (const std::string* when = text_at(*how.cause, "when"); when && !when->empty()) {
        reason += "when ";
        reason += *when;
    }
    if (flag_at(*how.cause, "onFinish")) {
        separate();
        reason += "onFinish";
    }
    if (const auto t = how.cause->find("exitTime"); t != how.cause->end() && t->is_number()) {
        separate();
        std::format_to(std::back_inserter(reason), "exitTime {}", t->get<double>());
    }
    if (how.exited) {
        separate();
        reason += "exit";
    }
}

void anim_record_history(const Json& states, const std::string& path, AnimMachineRuntime& m) {
    Side side;
    side.path = &path;
    side.n = anim_path_levels(states, path, side.levels);
    for (int k = 0; k + 1 < side.n; ++k) {
        if (!flag_at(*side.levels[k].state, "history")) continue;
        const std::string_view machine = std::string_view(path).substr(0, side.levels[k].end);
        const auto at =
            std::find_if(m.history.begin(), m.history.end(), [&](const auto& entry) { return entry.first == machine; });
        if (at == m.history.end())
            m.history.emplace_back(std::string(machine), std::string(side.name(k + 1)));
        else
            at->second.assign(side.name(k + 1));
    }
}

void anim_emit_exits(World& w, Entity e, const Json& states, const std::string& from, const std::string& to, int kept,
                     const std::string* layer) {
    AnimPathLevel before[kAnimMaxDepth], after[kAnimMaxDepth];
    const int n = known_levels(states, from, before), m = anim_path_levels(states, to, after);
    for (int k = n - 1, same = shared_levels(before, n, after, m, kept); k >= same; --k)
        if (const std::string* event = text_at(*before[k].state, "onExit"); event && !event->empty())
            emit_state_event(w, e, *event, from.substr(0, before[k].end), "to", to, layer);
}

void anim_emit_enters(World& w, Entity e, const Json& states, const std::string& from, const std::string& to, int kept,
                      const std::string* layer) {
    AnimPathLevel before[kAnimMaxDepth], after[kAnimMaxDepth];
    const int n = known_levels(states, from, before), m = anim_path_levels(states, to, after);
    for (int k = m - 1, same = shared_levels(before, n, after, m, kept); k >= same; --k)
        if (const std::string* event = text_at(*after[k].state, "onEnter"); event && !event->empty())
            emit_state_event(w, e, *event, to.substr(0, after[k].end), "from", from, layer);
}

void anim_count_short(const World& w, Entity e, AnimMachineRuntime& m, bool shortState) {
    if (!shortState) {
        m.shortStates = 0;
        return;
    }
    if (m.shortStates < kShortStates) ++m.shortStates;
    if (m.shortStates == kShortStates && !m.shortWarned) {
        m.shortWarned = true;
        FA_WARN("animation",
                "entity '{}' Animator: {} transitions in a row, one a step, out of states that have no length: they "
                "probably go round in a circle. Give the states a clip or the transitions a `when` that stops holding",
                w.id_of(e), kShortStates);
    }
}

// ============================================================================================== what is saved ==========

bool anim_uses_exit_time(const Json& states, const Json& transitions, const std::string& state) {
    Side side;
    make_side(side, states, state);
    for (int k = 0; k < side.n; ++k)
        if (const Json* list = side.transitions(k, transitions))
            for (const Json& t : *list)
                if (t.is_object() && t.contains("exitTime")) return true;
    return false;
}

bool anim_machine_saved(const AnimMachineRuntime& m, bool exitTime, bool fading) {
    return exitTime || !m.history.empty() || m.fadeTail || (fading && m.interrupt != AnimInterrupt::Destination);
}

void anim_machine_save(const AnimMachineRuntime& m, bool exitTime, bool fading, Json& out) {
    const bool locked = fading && m.interrupt != AnimInterrupt::Destination;
    const std::size_t keys =
        std::size_t(exitTime) + std::size_t(!m.history.empty()) + (locked ? 2 : 0) + std::size_t(m.fadeTail);
    bool fits = out.is_object() && out.size() == keys && out.contains("cycles") == exitTime &&
                out.contains("history") == !m.history.empty() && out.contains("interrupt") == locked &&
                out.contains("fadeTail") == m.fadeTail;
    if (fits && !m.history.empty()) {
        const Json& history = *out.find("history");
        fits = history.is_object() && history.size() == m.history.size();
        for (std::size_t i = 0; fits && i < m.history.size(); ++i)
            fits = history.contains(m.history[i].first) && history[m.history[i].first].is_string();
    }
    if (!fits) {
        out = Json::object();
        if (exitTime) out["cycles"] = 0.0;
        if (!m.history.empty()) {
            Json history = Json::object();
            for (const auto& entry : m.history) history[entry.first] = "";
            out["history"] = std::move(history);
        }
        if (locked) {
            out["interrupt"] = "";
            out["from"] = "";
        }
        if (m.fadeTail) out["fadeTail"] = true;
    }
    if (exitTime) *out.find("cycles") = m.cycles;
    if (!m.history.empty()) {
        Json& history = *out.find("history");
        for (const auto& [machine, left] : m.history) history[machine].get_ref<std::string&>() = left;
    }
    if (locked) {
        out.find("interrupt")->get_ref<std::string&>() = kInterruptNames[std::size_t(m.interrupt)];
        out.find("from")->get_ref<std::string&>() = m.fadeFrom;
    }
}

void anim_machine_load(const Json& in, AnimMachineRuntime& m) {
    m.cycles = 0.0;
    m.history.clear();
    m.fadeFrom.clear();
    m.interrupt = AnimInterrupt::Destination;
    m.fadeTail = false;
    if (!in.is_object()) return;
    m.cycles = value_at(in, "cycles", 0.0, 0.0, 1.0e12);
    if (const auto history = in.find("history"); history != in.end() && history->is_object())
        for (auto it = history->begin(); it != history->end(); ++it)
            if (it->is_string()) m.history.emplace_back(it.key(), it->get<std::string>());
    if (const std::string* interrupt = text_at(in, "interrupt"))
        for (std::size_t i = 0; i < std::size(kInterruptNames); ++i)
            if (*interrupt == kInterruptNames[i]) m.interrupt = AnimInterrupt(i);
    if (const std::string* from = text_at(in, "from")) m.fadeFrom = *from;
    m.fadeTail = flag_at(in, "fadeTail");
}

}  // namespace fa
