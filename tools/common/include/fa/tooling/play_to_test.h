// play.to_test: turns a recorded play session into a `factoria:test` file. A headless engine plays the recorded inputs the way the
// emitted test will (game.click by widget id when a widget was hit, by position otherwise, keys, actions), waits for the game to be
// still after each one and writes what a player would see (game.expectSeen) as the test's assertion. The pure parts (reading the
// recording, naming a step, writing the JavaScript) are here for the tests; the command is registered with register_play_to_test_commands.
// docs/DEBUGGING.md, "From a session to a test".
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/math.h"

namespace fa {

void register_play_to_test_commands(CommandRegistry& registry, const std::string& projectDir);

namespace play_to_test {

// The most steps one generated test has: a longer recording is refused (never cut), so the test and the session never disagree.
inline constexpr int kMaxSteps = 200;
// A key or an action held this many frames or fewer is a tap (game.tapKey); a longer hold keeps the key down for its frames.
inline constexpr int kTapFrames = 2;
// What game.settle waits at most, in engine milliseconds, after each step (a deterministic frame count, never the clock).
inline constexpr int kSettleTimeoutMs = 5000;
inline constexpr int kSettleQuietMs = 200;  // game.settle's default: how long nothing may move

// One thing the player did, read from the recorded input.
struct Input {
    enum class Kind { Click, Touch, Key, Action, Back };
    Kind kind = Kind::Click;
    std::uint64_t frame = 0;        // the recorded frame it began on
    Vec2 position;                  // Click, Touch: where
    std::string button = "left";    // Click: "left", "right" or "middle"
    std::string name;               // Key: the key's name ("Space"); Action: the action's name
    std::vector<std::string> mods;  // Key: the modifiers held with it, in the order Ctrl, Shift, Alt, Super
    int hold = 1;                   // frames it was held (at least 1)
};

struct RecordedInput {
    std::vector<Input> inputs;
    std::vector<std::string> skipped;  // what the recording has that the test cannot replay, one sentence each
};

// Reads an input replay ({"frames": {"<n>": {...}}}, the format of input.json: also the press/release lists play.auto writes) into
// the inputs a test can make. `actionNames` are the project's input actions: a name in a `press` list is an action when listed,
// else a key. Throws nothing; what it cannot use goes to `skipped`.
RecordedInput read_recorded_input(const Json& input, const std::vector<std::string>& actionNames);

// One call the emitted test makes (and the live run makes the same way).
struct Op {
    enum class Kind {
        ClickWidget,
        ClickAt,
        TouchWidget,
        TouchAt,
        TapKey,
        KeyDown,
        KeyUp,
        Press,
        Release,
        Step,
        PressBack
    };
    Kind kind = Kind::Step;
    std::string
        name;  // ClickWidget, TouchWidget: widget id; TapKey, KeyDown, KeyUp: the key or chord; Press, Release: action
    Vec2 position;                // ClickAt, TouchAt
    std::string button = "left";  // ClickWidget, ClickAt
    int frames = 1;               // Step, TouchWidget, TouchAt: frames
};

// The calls of one step. `widgetId` is the widget a Click or Touch hit ("" = none: by position); `widgetCentre` is where that widget
// is (the live run aims a touch there; it is not written in the test).
std::vector<Op> ops_for(const Input& input, const std::string& widgetId, Vec2 widgetCentre = {});
// The JavaScript statement of one call, without indentation: `game.click("play");`.
std::string op_js(const Op& op);
// What a person calls the step: `click "play"`, `click (120, 80)`, `key Ctrl+Z`, `action "jump" held 12 frames`, `Back`.
std::string input_label(const Input& input, const std::string& widgetId);

// One step of the test: what was done and what the game showed after it was still.
struct Step {
    std::string label;    // "click \"play\"" ("load" for step 0)
    std::vector<Op> ops;  // empty for step 0
    Json seen;  // {scene, widgets: [{id, text?, value?, visible, interactable}], state: {key: value}, errors: n}
    std::string incomplete;  // "" when the step was observed completely; else why not (a failing step in the test)
    std::vector<std::string> missingKeys;  // game.state keys the game did not have
    bool uiIncomplete = false;             // ui.state could not list every widget
};

struct TestSpec {
    std::string name;               // the test's name
    std::string session;            // where it came from (the header comment); "" for an input file
    std::string source;             // "session <name>" or the input file
    std::string scene;              // game.load(...)
    std::vector<std::string> keys;  // game.state keys settle watches and expectSeen compares
    std::vector<std::string>
        expectedErrors;       // texts of game.expectErrors(...): the errors the game logged while it was replayed
    std::vector<Step> steps;  // steps[0] is the load
};

// The test file. Step 0 lists every widget; each later step lists the widgets that are new or changed since the step before (id,
// text, value, visible, interactable), plus the scene, the error count and the chosen state keys. A step that was not observed
// completely keeps its place as a throw that names the step, what could not be observed and how to write the test again.
std::string emit_play_test(const TestSpec& spec);

// The widgets of `now` that are not in `before` or differ from it (the `widgets` of a step's expectation); all of them when
// `before` is null. Both are arrays of {id, ...}.
Json changed_widgets(const Json& before, const Json& now);

// `v` with every non-whole number rounded to 1/scale (6 decimals: what is emitted, so a last digit that differs between CPUs never
// fails the test).
Json rounded(const Json& v, double scale = 1e6);

}  // namespace play_to_test
}  // namespace fa
