// The timed reveal of a Text (Text.revealSpeed and the fields next to it): which character appears when, how a character looks
// while it appears, and the system that advances Text.revealElapsed. No GPU: a run with no graphics steps the reveal exactly like
// one that draws, and the renderer only draws what the plan says (docs/text/TEXT_EFFECTS.md "Revealing text").
//
// The plan is made from the text alone (no layout, no font), by grapheme cluster, so it is the same on every machine:
//   unit k (a character, a word or a line, Text.revealBy) starts at   k / revealSpeed + revealPause x (units before k that end
//   a sentence)   seconds of Text.revealElapsed; every character of the unit starts then. A word "ends a sentence" when it ends
//   in one of Text.revealPauseChars (closing quotes and brackets may follow); an ASCII mark in the middle of a word ("3.5") does not.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa {

struct TextRevealPlan {
    std::vector<float>
        start;  // per grapheme cluster (tags of `markup` not counted): the elapsed time its reveal starts at
    float end =
        0;  // the elapsed time the last character is at rest (at least 0.001: a text with one character or none ends then)
    std::u32string text;               // the characters the clusters are made of (markup tags removed)
    std::vector<std::uint32_t> first;  // per cluster: index in `text` of its first code point
    int clusters() const { return int(start.size()); }
    // How many clusters have started at `elapsed` (their start <= elapsed).
    int started(float elapsed) const;
    // The characters of cluster `c` as UTF-8.
    std::string cluster_text(int c) const;
};

// The plan of `t` (Text.text, markup, revealSpeed > 0, revealBy, revealPause, revealPauseChars, revealStyle, revealGlyphDuration).
// With revealSpeed <= 0 every cluster starts at 0.
TextRevealPlan text_reveal_plan(const Text& t);

// FNV-1a of the text, never 0: what Text.revealSeen remembers to tell a changed text from an unchanged one.
std::uint64_t text_reveal_hash(const std::string& text);

// How one character looks `progress` of the way through its reveal (0 = just starting, 1 = at rest): an alpha factor, a size
// factor about its centre and an offset in ems (dy up). Reduce motion: every style is a fade (no size, no offset). Style None is
// at rest from its first instant.
struct TextGlyphReveal {
    float alpha = 1.0f, scale = 1.0f, dx = 0.0f, dy = 0.0f;
};
TextGlyphReveal text_reveal_glyph(TextRevealStyle style, float progress, bool reduceMotion);

// The elapsed time the renderer draws `t` at: false when the text is drawn whole (no reveal, it has ended, or no step has
// touched it yet: the editor's edit view, a picture drawn outside the engine). A text whose
// `text` changed since the last step starts again from 0, so the frame between the change and the next step never shows it whole.
bool text_reveal_draw_time(const Text& t, float& elapsed);

// Moves the reveal of every active Text of space `space` on by `dt` seconds (screen: the UI's frame time; world: the game
// clock): a changed text restarts, the time advances up to the end of the plan, and the game events are sent: "textRevealChar"
// {id, index, count, char} (Text.revealCharEvents) and "textRevealed" {id} once when the last character is at rest. dt 0 only
// settles (a restart, a skip).
void update_text_reveal(World& world, float dt, RenderSpace space);

struct TextRevealInfo {
    bool enabled = false;    // Text.revealSpeed > 0
    bool revealing = false;  // enabled and not at the end yet
    float elapsed = 0, duration = 0;
    int revealed = 0, total = 0;  // characters started, characters in the text
};
// The state of the entity's reveal after settling a pending restart. A missing Text answers all zero.
TextRevealInfo text_reveal_info(World& world, Entity e);
// Shows everything now ("textRevealed" is sent). False when the entity has no Text or no reveal.
bool text_reveal_skip(World& world, Entity e);
// Starts the reveal again from the first character. False when the entity has no Text or no reveal.
bool text_reveal_restart(World& world, Entity e);

}  // namespace fa
