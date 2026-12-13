// Rich text: the markup of `Text.markup` (and of the labels of Button, Toggle, Slider and TouchButton) and the project's
// "text" section of factoria.json that gives it colours, icons and bold fonts. The markup parser lives here, below the
// renderer, so that the text layout, the headless measurement (bounds.h) and `factoria validate` read the same string the
// same way.
//
//   [b]bold[/b]          the project's bold face of the font (a font with none is emboldened by the engine)
//   [i]italic[/i]        the italic face of the font (a font with none stays upright)
//   [c:good]green[/c]    a colour: a name of "text.colors", a built-in colour name or #rgb / #rrggbb / #rrggbbaa
//   [icon:fish]          a picture of "text.icons", as tall as the line
//   [wave]..[/wave]      character effects: [wave] [shake] [pulse] [rainbow] [fade], each with optional numeric
//                        parameters ([wave:0.2,0.1,1.5]); the renderer animates the glyphs (docs/TEXT.md "Rich text")
//   [[                   a literal [
//
// Tags nest ([c:] inside [c:] restores the outer colour at its [/c]). A mistake never hides the sentence: an unknown tag or a
// '[' without ']' is shown as written, a stray closing tag is ignored, and each is reported by `markup_problems`.
#pragma once

#include <map>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"

namespace fa {

// A picture drawn inline: a rectangle of a project texture, in pixels from its top-left corner.
struct RichIcon {
    std::string texture;
    int x = 0, y = 0, w = 0, h = 0;
    bool operator==(const RichIcon&) const = default;
};

// The "text" section of factoria.json (docs/TEXT.md "Rich text").
struct RichTextStyle {
    std::map<std::string, Color> colors;    // [c:name]
    std::map<std::string, RichIcon> icons;  // [icon:name]
    std::map<std::string, std::string>
        boldFonts;  // a font as a Text names it ("" = the built-in font) -> its bold face
    std::map<std::string, std::string> italicFonts;  // the same -> its italic face ([i])
    bool empty() const { return colors.empty() && icons.empty() && boldFonts.empty() && italicFonts.empty(); }
    bool operator==(const RichTextStyle&) const = default;
};

// One problem of the "text" section, with the JSON pointer it is at ("/text/icons/fish/region").
struct TextSettingsIssue {
    std::string pointer, message, hint;
};
struct TextSettingsParse {
    RichTextStyle style;
    std::vector<TextSettingsIssue> issues;    // every problem found; `style` is only usable without any
    std::vector<TextSettingsIssue> warnings;  // keys the engine does not know (a typo), with "did you mean"
    bool ok() const { return issues.empty(); }
};
// Reads the value of "text" (null = the section is absent = empty style). Reports every mistake with its pointer, a fix and
// a "did you mean".
TextSettingsParse parse_text_settings(const Json& section);

// The colour a tag names: the project's "text.colors", else a built-in name ("red") or #rgb / #rrggbb / #rrggbbaa. False when
// it is none of these.
bool rich_color(const RichTextStyle& style, std::string_view name, Color& out);

// The character an icon takes in the laid-out text. It does not break from the letters next to it (a number glued to its
// icon stays on one line).
inline constexpr char32_t kIconChar = 0xFFFC;

// The character effects of the markup ([wave], [shake], [pulse], [rainbow], [fade]).
enum class TextEffectKind : int { Wave = 0, Shake, Pulse, Rainbow, Fade };
inline constexpr int kTextEffectCount = 5;
// The parameters an effect can take at most (its tag takes up to this many comma-separated numbers).
inline constexpr int kTextEffectMaxParams = 4;
// The tag name of an effect: "wave", "shake", "pulse", "rainbow", "fade".
const char* text_effect_name(TextEffectKind kind);
// The number of parameters the tag of `kind` takes (the others of TextEffectParams::params stay 0).
int text_effect_param_count(TextEffectKind kind);

// The parameters of one effect on a character. Meaning of params (defaults in docs/TEXT.md; speeds are cycles per second
// of the engine clock; lengths are fractions of the font size, 1 = one em):
//   Wave    params[0] amplitude (em), params[1] frequency (cycles along the span per character), params[2] speed
//   Shake   params[0] amplitude (em), params[1] speed (jitter steps per second)
//   Pulse   params[0] peak scale factor of the glyph, params[1] speed
//   Rainbow params[0] speed (hue cycles per second), params[1] spread (hue cycles per character along the span)
//   Fade    params[0] lowest alpha (0..1), params[1] speed
struct TextEffectParams {
    bool enabled = false;
    int span = -1;  // index into MarkupText::spans: the [tag]..[/tag] this comes from
    float params[kTextEffectMaxParams] = {0, 0, 0, 0};
    bool operator==(const TextEffectParams&) const = default;
};
// The effects active on a character, one slot per TextEffectKind (index with int(kind)). Nesting different effects enables
// several slots; the same effect nested gives the inner tag's parameters and span.
struct TextEffectSet {
    TextEffectParams effect[kTextEffectCount];
    bool operator==(const TextEffectSet&) const = default;
};
// The characters of one effect tag: [start, start + length) in MarkupText::text (icons count as one character each). The
// index of a character inside its span is its own index - start; `length` is also what a reveal-like effect needs. An
// unclosed tag runs to the end of the text; an empty one has length 0.
struct TextEffectSpan {
    int start = 0;
    int length = 0;
};

// Markup read: the visible text and what styles each of its characters.
struct MarkupAttr {
    bool bold = false;
    bool italic = false;
    int color = 0;    // 0 = the Text's colour, k = colors[k - 1] of the MarkupText
    int icon = -1;    // >= 0: this character (kIconChar) is the picture icons[icon]
    int effects = 0;  // 0 = no effect, k = effects[k - 1] of the MarkupText
};
struct MarkupProblem {
    std::size_t position = 0;  // code point index in the source
    std::string message;
    bool warning =
        false;  // true: the tag still works, as the message says (a parameter clamped); false: it is a mistake
};
struct MarkupText {
    std::u32string text;                 // without tags; every icon is one kIconChar
    std::vector<MarkupAttr> attrs;       // one per character of `text`
    std::vector<TextEffectSet> effects;  // the distinct effect sets of the text (deduplicated), see MarkupAttr::effects
    std::vector<TextEffectSpan> spans;   // one per effect tag, indexed by TextEffectParams::span
    // The position of character `i` inside the span of effect `kind`, or -1 when the effect is not active on it.
    int effect_index(std::size_t i, TextEffectKind kind) const {
        const int k = attrs[i].effects;
        if (k <= 0) return -1;
        const TextEffectParams& p = effects[std::size_t(k - 1)].effect[int(kind)];
        return p.enabled ? int(i) - spans[std::size_t(p.span)].start : -1;
    }
    std::vector<std::string> colors;  // the colour names the text uses, in order of appearance (not yet resolved)
    std::vector<std::string> icons;   // the icon names the text uses, in order of appearance
    std::vector<MarkupProblem> problems;
};
// Reads `source` (code points as the text layout decodes them). Never fails.
MarkupText parse_markup(std::u32string_view source);

// The problems of the markup of a UTF-8 `text`: syntax (an unknown tag, a '[' without ']', an unclosed [b] or [c:]) and, with
// a `style`, colours and icons it does not define. Each entry says where and what to do; empty = clean.
std::vector<std::string> markup_problems(std::string_view text, const RichTextStyle* style = nullptr);

// The text without tags (effect tags too), an icon written as "[name]": what a screen reader, a log or a test compares.
std::string markup_plain_text(std::string_view text);

}  // namespace fa
