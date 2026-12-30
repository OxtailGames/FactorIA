// Progress and busy, badges, the empty state, toasts and pictures (docs/design/TOOLUI_WIDGETS.md, "Feedback").
#pragma once

#include <cstdint>
#include <optional>
#include <string_view>
#include <utility>

#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

// What a badge or a toast is about. Each but Neutral has its icon, so that the colour is not the only sign.
enum class Tone : std::uint8_t { Neutral, Success, Warning, Error };

// ---- Progress and busy ----------------------------------------------------------------------------------------------

struct ProgressProps {
    Text name;                // what is under way
    float value = 0.0f;       // the part done, 0 to 1
    bool showPercent = true;  // "45%" after the bar
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;  // as wide as what holds it unless a width is given
};

WidgetResult progress(Ui& ui, std::string_view key, const ProgressProps& props);

// Under way with no end in sight: an arc that turns. It asks for frames (only to be painted, 30 a second) while some of
// it can be seen, and never with reduced motion.
struct BusyProps {
    Text name;
    bool showName = false;  // the name beside it
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

WidgetResult busy(Ui& ui, std::string_view key, const BusyProps& props);

// ---- Badge ----------------------------------------------------------------------------------------------------------

struct BadgeProps {
    Text text;  // a few words, or a count
    Tone tone = Tone::Neutral;
    std::optional<Icon> icon{};  // in place of the tone's
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

WidgetResult badge(Ui& ui, std::string_view key, const BadgeProps& props);

// ---- Empty state ----------------------------------------------------------------------------------------------------

// Where there is nothing to show yet: what it is, what to do about it, and the button that does it.
struct EmptyStateProps {
    Text name;  // what is missing: "No sounds yet"
    Text hint;  // what to do, on as many lines as it takes
    std::optional<Icon> icon{};
    Text action;  // the button; empty: none
    std::optional<Icon> actionIcon{};
    Text tooltip;
    bool enabled = true;  // of the button
    Text reason;
    bool shown = true;
    Layout layout;  // takes what is left of its parent unless a height is given
};

// `clicked`: the button was pressed.
WidgetResult empty_state(Ui& ui, std::string_view key, const EmptyStateProps& props);

// ---- Toast ----------------------------------------------------------------------------------------------------------

struct ToastProps {
    Text text;
    Tone tone = Tone::Neutral;
    Text action;  // a button such as "Undo"; empty: none
    // How long it stays; 0 or less: until it is closed. The time stops while the pointer or the keyboard is on it, while
    // it is not shown. A folded one that has a button waits; one without keeps counting.
    double seconds = 6.0;
    // How many times in a row the same thing was said: over 1 shows "\u00d7N", and a change starts its time again.
    int count = 1;
    bool shown = true;
};

struct ToastResult : WidgetResult {
    bool action = false;     // its button was pressed. It is dismissed too
    bool dismissed = false;  // its time ran out, or it was closed: take it off the list. Said once
};

// Declared every build while the host keeps it; once dismissed it is not drawn again under the same key.
ToastResult toast(Ui& ui, std::string_view key, const ToastProps& props);

struct ToastsResult {
    int folded = 0;     // how many are behind the "N more" line
    bool more = false;  // that line was pressed: the host opens its log
};

namespace detail {
void open_toasts(Ui& ui, std::string_view key);
ToastsResult close_toasts(Ui& ui);
}  // namespace detail

// The stack at the bottom right of the window, over everything but a dialog. `content` declares the toasts, the newest
// first: three are shown and the older ones fold into one "N more" line under them (its key is "older"). A toast without
// a button lets the pointer through to what is under it, but for its close button. Declare it once, outside any scroll
// area.
template <class Content>
ToastsResult toasts(Ui& ui, std::string_view key, Content&& content) {
    detail::open_toasts(ui, key);
    std::forward<Content>(content)();
    return detail::close_toasts(ui);
}

// ---- Picture --------------------------------------------------------------------------------------------------------

struct PictureProps {
    Text name;               // what it shows: what is read in its place
    std::uint32_t view = 0;  // the view of a texture; 0: none yet, an icon stands for it
    Vec2 size;               // of the picture in its own pixels, for its shape and its size on screen
    Vec2 uv0{0.0f, 0.0f}, uv1{1.0f, 1.0f};
    bool nearest = false;  // pixel art: no smoothing
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;  // it keeps its shape inside whatever it gets
};

WidgetResult picture(Ui& ui, std::string_view key, const PictureProps& props);

}  // namespace fa::toolui
