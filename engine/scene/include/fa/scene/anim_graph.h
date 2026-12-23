#pragma once

// The state machine both Animators run (the glTF one, the 2D clip one and its layers), the `when` conditions of its
// transitions, and the `*.animgraph.json` files that hold one (docs/animation/ANIMATION_GRAPH.md).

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

// What a state says. Values of the wrong type count as absent (`validate` reports them).
struct AnimStateDef {
    const std::string* clip = nullptr;  // null: none
    const std::string* onEnter = nullptr;
    bool hasLoop = false;  // the state says something about `loop`
    bool loopIsBool = false;
    bool loop = true;
    float speed = 1.0f;
    const Json* blend = nullptr;  // a blend space instead of `clip` (anim_blend.h); null: none
};
// `boolSpeed`: a true/false `speed` counts as 1/0 (the glTF Animator has always read it so).
AnimStateDef anim_state_def(const Json& state, bool boolSpeed);

// The state a machine starts in: `state` when it is one of `states`, else the first one declared. `states` not empty.
std::string anim_start_state(const Json& states, const std::string& state);

struct AnimPick {
    std::string to;
    float fade = 0.2f;
    bool sync = false;  // the new state starts at the phase of the old one
};

// The first transition, in declared order, that leaves `state` and holds: `from` is `state` or "*", `to` is another
// state, `onFinish` ones need `finished`, the others a `when`. A `when` that does not parse, or compares a name that
// is no parameter, is said once per entity. `boolFade`: as anim_state_def's `boolSpeed`, for `fade`.
bool anim_pick_transition(const World& w, Entity e, Animator& a, const Json& states, const Json& transitions,
                          const std::string& state, bool finished, bool boolFade, AnimPick& out);

}  // namespace fa
