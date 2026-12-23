#pragma once

// The state machine both Animators run (the glTF one, the 2D clip one and its layers), the `when` conditions of its
// transitions, and the `*.animgraph.json` files that hold one (docs/animation/ANIMATION_GRAPH.md).

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa {

// ------------------------------------------------------------------------------------------------- `when` conditions --

// One `when` text, compiled: or := and ('||' and)*; and := unary ('&&' unary)*; unary := '!' unary | primary;
// primary := '(' or ')' | operand [cmp operand]; operand := number | true | false | parameter or trigger name.
struct AnimCondition {
    enum class Kind : std::uint8_t { Term, Compare, Not, And, Or };
    enum class Cmp : std::uint8_t { Ge, Le, Eq, Ne, Gt, Lt };
    struct Operand {
        std::string text;  // as written (a bare operand is also looked up in the triggers)
        double number = 0.0;
        bool constant = false;
        int column = 0;  // 1-based
    };
    struct Node {
        Kind kind = Kind::Term;
        Cmp cmp = Cmp::Eq;
        Operand lhs, rhs;
        std::vector<int> children;  // Not: one; And, Or: two or more
    };
    std::string source;
    std::vector<Node> nodes;
    int root = -1;
    // A text that does not parse keeps the result the engine always gave it: split at "&&", each term `name`, `!name` or
    // `a op b`, an unknown name counting as 0.
    bool valid = true;
    int column = 0;        // of the first syntax error, 1-based
    std::string expected;  // what was expected there
};

// The compiled form of `text`, cached per thread: the same text is compiled once, and a later call allocates nothing.
std::shared_ptr<const AnimCondition> compile_anim_condition(const std::string& text);

// Whether it holds. A trigger counts as true where a name stands alone (also under '!'), not inside a comparison.
// `missing`, when given, is set when a name that was looked up is neither in `values` nor a fired trigger.
bool anim_condition_holds(const AnimCondition& c, const Json& values, const std::vector<std::string>& triggers,
                          bool* missing = nullptr);

// ------------------------------------------------------------------------------------------------- problems found --

struct AnimGraphIssue {
    bool inFile = false;  // the pointer is inside the graph file; else inside the Animator (or layer) that was checked
    std::string pointer;  // JSON pointer, e.g. "/transitions/1/when"
    std::string message;
    std::string hint;
    bool warning = false;
    int column = 0;         // of a `when`, 1-based (0: not about a `when`)
    bool ofEntity = false;  // it depends on the Animator that was checked (its clips, parameters or inline fields)
};

// The syntax error of `c`, or the names it compares that are no parameter (errors) and lone names that look like a
// misspelled one (warnings: a lone name may be a trigger). `known`: the parameter names. Pointers are left empty.
std::vector<AnimGraphIssue> anim_condition_issues(const AnimCondition& c, const std::vector<std::string>& known);

// ------------------------------------------------------------------------------------------------------ graph files --

inline constexpr const char* kAnimGraphFormat = "factoria.animgraph/1";

struct AnimGraphAsset {
    std::string path;
    Json params = Json::object();
    Json states = Json::object();
    Json transitions = Json::array();
    Json
        markers;  // sync markers of clips, {clip: [{name, time}]} (null: none); a model's own clips take them from here
    Json layers;  // the layers of a glTF Animator (anim_layers.h; null: none)
    Json masks;   // {name: mask}, what a layer's `mask` text refers to (null: none)
};

// True for a JSON value that says it is an animation graph.
bool is_anim_graph_json(const Json& json);

// Reads the structure of a graph (format, types, unknown keys) into `out`; what is wrong comes back with a pointer.
std::vector<AnimGraphIssue> parse_anim_graph(const Json& json, AnimGraphAsset& out);

// The graph file at `path`, cached until its time or size changes (the same pointer comes back while it has not).
Result<std::shared_ptr<const AnimGraphAsset>> load_anim_graph(const std::string& path);
void clear_anim_graph_cache();

// ------------------------------------------------------------------------------------------------- static checking --

struct AnimGraphCheck {
    const AnimGraphAsset* file = nullptr;  // the graph, already parsed (its structure is not checked again)
    const Json* params = nullptr;          // the inline fields of the Animator or of a layer (null: none)
    const Json* states = nullptr;
    const Json* transitions = nullptr;
    const Json* values = nullptr;                     // more parameter names the conditions may use
    std::string state;                                // the start state asked for ("" = the first one)
    const std::vector<std::string>* clips = nullptr;  // the clips a state may name (null: not known)
    bool clips2d = false;                             // a 2D clip Animator or one of its layers: it has no blend states
};

// Everything wrong with a machine that can be told without running it (`validate` uses it): wrong types in the inline
// fields, a parameter whose type differs between the file and the inline fields, a transition or start state that does
// not exist, a clip that does not exist, a blend state's parameters and clips, a transition that can never fire, the
// `when` conditions, and (warnings) states nothing leads to.
std::vector<AnimGraphIssue> check_anim_graph(const AnimGraphCheck& in);

// ------------------------------------------------------------------------------------------------------- the machine --

// The parameters, states and transitions of one machine (null = none). Points into the Animator or a graph.
struct AnimMachine {
    const Json* params = nullptr;
    const Json* states = nullptr;
    const Json* transitions = nullptr;
};

// The graph file is the base; the inline fields add or replace by name: params and states by key, transitions by their
// (from, to) pair (the inline ones of a pair take the place of the file's first one of that pair, the rest go after).
void merge_anim_graph(const AnimGraphAsset* file, const Json& params, const Json& states, const Json& transitions,
                      Json& outParams, Json& outStates, Json& outTransitions);

// The machine an Animator runs: its inline fields, or what anim_graph_sync merged when `graph` is set.
AnimMachine anim_machine(const Animator& a);

struct AnimGraphChange {
    bool reloaded = false;      // another file, or the same one with other contents, under a started machine
    bool stateGone = false;     // ... and `state` is no longer a state
    bool stateChanged = false;  // ... and the definition of `state` is another one
};

// Loads and merges `graph` for `a` (nothing to do when it is empty). `step`: the call is the machine's step: it counts
// towards the next look at the file (every 15 steps; the first call after a path change reads it at once) and takes the
// change that is pending; without it the change stays for the step. A file that cannot be read is said once and the
// last good one, or the inline fields alone, stay.
AnimGraphChange anim_graph_sync(World& w, Entity e, Animator& a, bool step);

// What a machine does after a reload (AnimGraphChange::reloaded), after giving `values` the parameters the new graph
// adds: `enter` a state (none played yet, or the one that played is gone, which is warned: the start state), `apply` the
// state that plays again (its definition changed; no onEnter), or neither.
struct AnimResume {
    bool enter = false, apply = false;
    std::string state;
};
AnimResume anim_graph_resume(const World& w, Entity e, Animator& a, const AnimGraphChange& change);

// For a script call between two steps: merges when `graph` is not the one the machine was built for, and gives `values`
// the parameters a started machine gains. What the machine does about it is left for the step.
void anim_graph_ensure(World& w, Entity e, Animator& a);

// For a tool that looks at the machine as its file and fields are now, also when no step has run since they changed (the
// editor does not step): reads the file again if it changed and merges. A started machine keeps the change pending for
// its step, as with anim_graph_ensure.
void anim_graph_refresh(World& w, Entity e, Animator& a);

// What a state says. Values of the wrong type count as absent (`validate` reports them).
struct AnimStateDef {
    const std::string* clip = nullptr;  // null: none
    const std::string* onEnter = nullptr;
    const std::string* onExit = nullptr;
    bool hasLoop = false;  // the state says something about `loop`
    bool loopIsBool = false;
    bool loop = true;
    float speed = 1.0f;  // negative: backwards, where what plays loops
    // `speed` taken from a parameter (its name; null: `speed` is the number above), times `speedScale`, held in
    // [speedMin, speedMax].
    const std::string* speedParam = nullptr;
    float speedScale = 1.0f, speedMin = -100.0f, speedMax = 100.0f;
    const Json* blend = nullptr;  // a blend space instead of `clip` (anim_blend.h); null: none
};
// `boolSpeed`: a true/false `speed` counts as 1/0 (the glTF Animator has always read it so).
AnimStateDef anim_state_def(const Json& state, bool boolSpeed);
// The signed speed of a state with the parameters in `values` (a `speedParam` that is no number there counts as 1).
float anim_state_speed(const AnimStateDef& def, const Json& values);
// `speed` with a sign is a direction: the size to play at, and `reverse` for what loops and is what plays (`content`).
// A parameter that goes negative where nothing can go backwards stops it.
float anim_directed_speed(const AnimStateDef& def, float speed, bool loop, bool content, bool& reverse);

// ------------------------------------------------------------------------------------------------------ substates --

// A state with `states` of its own is a machine. A path names a state in it: "locomotion/run".
inline constexpr int kAnimMaxDepth = 8;  // levels of states, the outermost included

// The `states` of a machine, or null for a plain state.
const Json* anim_sub_states(const Json& state);

struct AnimPathLevel {
    const Json* states = nullptr;  // the states of this level
    const Json* state = nullptr;   // the one on the path
    std::size_t end = 0;           // length of the path up to and including its name
};
// The levels of `path` into `out`, outermost first; how many, or 0 when it names no state.
int anim_path_levels(const Json& states, std::string_view path, AnimPathLevel (&out)[kAnimMaxDepth]);
// The state `path` names (a machine or a plain state), or null.
const Json* anim_find_state(const Json& states, std::string_view path);
// The paths of every state, machines included, in declared order.
std::vector<std::string> anim_state_paths(const Json& states);
// Whether `outer` is the state `path` or a machine around it.
bool anim_path_inside(const Json& states, std::string_view path, std::string_view outer);

// The state a machine starts in: `state` when it names one, else the first one declared. `states` not empty.
std::string anim_start_state(const Json& states, const std::string& state);

// ----------------------------------------------------------------------------------------------------- the step --

// One transition the machine takes.
struct AnimPick {
    std::string to;    // the path of the state it goes to (a machine is then entered by its history or `entry`)
    std::string from;  // the path it was taken from: the state that played, or the source of the running fade
    float fade = 0.2f;
    int curve = 0;        // the easing of the fade, an index of clip_ease_names()
    bool frozen = false;  // the fade starts from the pose as it was, stopped
    bool sync = false;    // the new state starts at the phase of the old one
    float offset = 0.0f;  // cycles into the new state where it starts
    AnimInterrupt interrupt = AnimInterrupt::Destination;
    int kept = kAnimMaxDepth;     // levels of the path that may stay: an exit leaves its machine even to come back
    const Json* cause = nullptr;  // the transition that was taken (valid during the step); null: no transition
    bool exited = false;          // it goes to `exit`
};

// What the machine is asked about.
struct AnimStep {
    const Json& states;
    const Json& transitions;
    const std::string& state;  // the path that plays
    bool finished = false;     // what plays reached its end (`onFinish`)
    bool fading = false;       // the cross-fade of the last transition still runs (`interrupt`)
    bool boolFade = false;     // as anim_state_def's `boolSpeed`, for `fade`
};

// The first transition that holds, the outer levels first and each level in declared order. A `when` that does not
// parse, or compares a name that is no parameter, is said once per entity.
bool anim_pick_transition(const World& w, Entity e, Animator& a, const AnimMachineRuntime& m, const AnimStep& step,
                          AnimPick& out);

// The state that `path` leads to: a machine is entered by its history (with `history`), else by its `entry`, and so on
// down to a plain state.
std::string anim_enter_path(const World& w, Entity e, Animator& a, const AnimMachineRuntime& m, const Json& states,
                            const std::string& path);

// Remembers which child each machine on `path` was at.
void anim_record_history(const Json& states, const std::string& path, AnimMachineRuntime& m);

// The `onExit` events of the states of `from` that are not on `to`, and the `onEnter` events of those of `to` that were
// not on `from` (or are below level `kept`), each the inner state first. `layer`: of a 2D layer, else null.
void anim_emit_exits(World& w, Entity e, const Json& states, const std::string& from, const std::string& to, int kept,
                     const std::string* layer);
void anim_emit_enters(World& w, Entity e, const Json& states, const std::string& from, const std::string& to, int kept,
                      const std::string* layer);

// Remembers in `a.rt.log` that the machine of `layer` ("" = the base) went from `from` to `to` by `how`.
void anim_log_transition(const World& w, Animator& a, const std::string& layer, const std::string& from,
                         const std::string& to, const AnimPick& how);

// Counts a transition that was taken; `shortState`: it left a state without length. Too many in a row warn once.
void anim_count_short(const World& w, Entity e, AnimMachineRuntime& m, bool shortState);

// --------------------------------------------------------------------------------------------------- what is saved --

// Whether a transition of a level of `state` reads `exitTime`.
bool anim_uses_exit_time(const Json& states, const Json& transitions, const std::string& state);

// Whether `m` holds something a save has to keep. `exitTime`: anim_uses_exit_time; `fading`: as AnimStep.
bool anim_machine_saved(const AnimMachineRuntime& m, bool exitTime, bool fading);
// Writes what anim_machine_saved speaks of into `out`, in place while it keeps the same keys.
void anim_machine_save(const AnimMachineRuntime& m, bool exitTime, bool fading, Json& out);
void anim_machine_load(const Json& in, AnimMachineRuntime& m);

}  // namespace fa
