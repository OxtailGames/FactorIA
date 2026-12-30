// What a Ui keeps of the pointer, the keyboard, the edits and the frame loop (private to the toolkit).
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <limits>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/toolui/drag.h"
#include "fa/toolui/draw_list.h"
#include "fa/toolui/input.h"
#include "fa/toolui/tree.h"

namespace fa::toolui {

inline constexpr std::size_t kMaxFieldInputs = 4096;  // keys and texts a node holds for one build
inline constexpr std::size_t kMaxQueued = 4096;       // edits and events not yet taken
inline constexpr std::size_t kMaxCompositionBytes = 4096;
inline constexpr std::size_t kMaxFocusHistory = 32;
inline constexpr double kBlinkSeconds = 0.53;
inline constexpr double kBlinkStops = 10.0;  // after this long without input the caret stays on

struct OpenEdit {
    Json before, last;
    bool secret = false;  // kept here too: the node may be gone when the edit ends
    std::string target;   // Ui::edit_target() when it began
};

// What is dragged, and the nodes that take drops (fa/toolui/drag.h).
struct DragState {
    bool active = false, dropped = false, delivering = false, external = false;
    DragData data;
    std::string source;
    std::vector<std::string> targets;  // declared by the build in progress
    std::string winner;                // of the last build's targets: the one under the pointer
    bool refused = false;
    Text reason;
};

struct VirtualRows {
    std::string prefix, view;
    RowCheck check;
};

// The pictures a second of what turns (a busy arc).
inline constexpr double kSpinSteps = 30.0;

struct InputState {
    InputSettings settings;
    double now = 0.0;

    // ---- The frame loop ---------------------------------------------------------------------------------------------
    std::atomic<bool> dirty{false};  // set from any thread
    std::function<void()> wake;
    bool again = false;  // one more build: something happened that the last one did not show
    double wakeAt = std::numeric_limits<double>::infinity();
    bool animating = false;
    bool caretDrawn = true;
    bool hasLive = false;
    bool spinning = false;  // something that turns can be seen
    double spinDrawn = 0;   // the step of it the last picture shows
    double blinkFrom = 0.0;
    DrawSize frame;
    std::uint64_t stringsGeneration = 0;

    // ---- The pointer ------------------------------------------------------------------------------------------------
    bool pointerKnown = false;
    Vec2 pointer;                          // pixels
    std::uint64_t moves = 0, stirred = 0;  // movements so far, and the last one no key came after
    bool captured = false;
    bool pressUsed = false;  // what the press that began the capture answered: its moves and its release say the same
    std::string capture;     // the node that is held, "" when the press was on nothing
    PointerButton button = PointerButton::Primary;
    bool captureForeign = false, captureContext = false, dragging = false, panning = false, touch = false;
    bool secondary = false;  // the held button is the secondary one of a node that takes it (Interaction::secondary)
    std::uint8_t pressModifiers = 0, dragHeld = 0;            // held at the press; at the drag's last movement
    double holdAt = std::numeric_limits<double>::infinity();  // when a finger held still asks for the context menu
    Vec2 pressAt, lastAt;                                     // pixels
    std::string panArea;                                      // the scroll area a finger would move
    std::string barArea;                                      // the scroll area whose bar is held
    bool barVertical = true;
    float barGrab = 0.0f;  // pixels from the start of the thumb to the pointer
    double hotSince = 0.0;
    std::string lastClick;
    std::string pressedLast;     // the node the pointer was last pressed on, "" on nothing (Interaction::confirms, Tab)
    std::string pressedContent;  // Ui::pressed_content()
    std::uint64_t presses = 0;   // Ui::presses()
    double lastClickTime = 0.0;
    Vec2 lastClickAt;
    bool doublePress = false;
    // The presses in a row on a node that asks for them.
    std::string pressNode;
    int pressCount = 0;
    double pressTime = 0.0;
    Vec2 pressPoint;
    std::string foreignHover;
    bool panDrag = false;  // the capture moves the view of a node that is panned (Interaction::pan)
    // A press that took the keyboard from a text field and its release may come before one build. The field tells what
    // was typed at that build, so the click waits for it: what it does may take the field away.
    bool leftText = false;               // the keyboard left a text field since the last build
    std::optional<bool> heldOver;        // that release came over the node of the press, where it was then
    std::vector<InputEvent> heldEvents;  // that release and the movements after it: end() feeds them

    // ---- The keyboard -----------------------------------------------------------------------------------------------
    bool spaceHeld = false;
    std::string spaceFor;  // the panned node Space is held over, "" once it has been used to pan
    bool windowFocused = true;
    bool focusVisible = false;
    bool codeFocus = false;            // set_focus() was called in the build in progress
    std::string focusBefore;           // where the keyboard was before that
    bool escapeTaken = false;          // Escape closed something: the rest of that key is nobody else's
    std::vector<std::string> history;  // where the keyboard was, the latest last
    Composition composition;
    std::uint64_t cancels = 0;
    Rect caretRect;

    // ---- What happened ----------------------------------------------------------------------------------------------
    std::unordered_map<std::string, Response> pending;  // since the last begin()
    std::unordered_map<std::string, Response> current;  // what the build in progress reads
    // ---- Drag and drop, views of many rows --------------------------------------------------------------------------
    DragState drag;
    std::map<std::string, std::string, std::less<>> reveals;                      // view id -> the key to show
    std::vector<VirtualRows> virtualRows;                                         // of the last build
    std::vector<std::pair<std::string, std::shared_ptr<const NodeItems>>> items;  // of the last build, by node id
    std::vector<std::pair<std::string, Vec2>> expectedSizes;                      // of the build in progress

    std::map<std::string, OpenEdit, std::less<>> edits;  // open ones; sorted, so their order is always the same
    std::vector<Edit> editQueue;
    std::vector<UiEvent> events;
};

}  // namespace fa::toolui
