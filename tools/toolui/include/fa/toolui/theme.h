// The theme of the developer tools' own interface as data: colours by role, one scale of font sizes, one of spacing, the
// radii and line widths (docs/design/TOOLUI_DRAWING.md). A widget names a role or a step, never a colour or a number.
// Dark (graphite) and light; both pass theme_problems(). Lengths are logical: px() turns one into pixels of a window.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa::toolui {

enum class ColorRole : std::uint8_t {
    Surface,     // the background of a window and its panels
    Sunken,      // a text field, a list or tree well
    Raised,      // a menu, a popup, a card
    Hover,       // what the pointer is over
    Pressed,     // what is held down
    Line,        // the thin line between panels and rows
    LineStrong,  // the edge of a field or a button
    Text,
    TextDim,       // secondary text
    TextOff,       // of a disabled widget
    Selected,      // amber, and the only amber: the selected row or item
    SelectedLine,  // amber: the mark of the selected tab or item
    OnSelected,    // text on Selected
    Play,          // what stands out: the Play button, and the button that Enter presses in a dialog
    OnPlay,        // text on Play
    Danger,        // destructive actions and errors
    Ok,            // success
    Focus,         // the ring around what the keyboard is on
    Shadow,        // under what floats
    CheckerA,      // behind a picture with transparency
    CheckerB,
    Count
};
enum class FontStep : std::uint8_t { Small, Body, Strong, Title, Display, Count };  // 11, 12, 13, 16, 22
enum class Space : std::uint8_t { X2, X4, X6, X8, X12, X16, X24, Count };           // 2, 4, 6, 8, 12, 16, 24
enum class Radius : std::uint8_t { None, Small, Medium, Large, Count };             // 0, 3, 5, 8
// The scale of sizes of the controls.
enum class Size : std::uint8_t {
    Control,  // 24: the height of a button, a field and a row
    Box,      // 14: a checkbox and a radio
    Switch,   // 28: the width of a switch (its height is the box's)
    Bar,      // 8: the width of a scroll bar
    Grip,     // 8: the width of what drags a splitter or a column
    Name,     // 140: the name column of a form
    Field,    // 160: a text field
    Count
};

inline constexpr std::size_t kColorRoles = std::size_t(ColorRole::Count);

// The name of a role as the JSON form writes it ("surface", "textDim"...).
std::string_view role_name(ColorRole role);
std::optional<ColorRole> role_from_name(std::string_view name);

// The colours of code, in the order of SyntaxRole without the plain one (which is Text): "keyword", "string", "number",
// "comment", "type", "function", "punctuation". None is amber.
inline constexpr std::size_t kSyntaxColors = 7;

struct Theme {
    std::string name;
    bool dark = true;
    std::array<Color, kColorRoles> colors{};
    std::array<Color, kSyntaxColors> syntax{};
    std::array<float, std::size_t(FontStep::Count)> fonts{11, 12, 13, 16, 22};
    std::array<float, std::size_t(Space::Count)> spaces{2, 4, 6, 8, 12, 16, 24};
    std::array<float, std::size_t(Radius::Count)> radii{0, 3, 5, 8};
    std::array<float, std::size_t(Size::Count)> sizes{24, 14, 28, 8, 8, 140, 160};
    float lineWidth = 1.0f;    // of a thin line, in pixels of the device (not scaled: always one pixel)
    float focusWidth = 2.0f;   // of the focus ring
    float iconSize = 16.0f;    // of an icon
    float shadowBlur = 16.0f;  // of the shadow under what floats

    static Theme graphite();  // dark
    static Theme light();

    const Color& color(ColorRole role) const { return colors[std::size_t(role)]; }
    float font(FontStep step) const { return fonts[std::size_t(step)]; }
    float space(Space step) const { return spaces[std::size_t(step)]; }
    float radius(Radius step) const { return radii[std::size_t(step)]; }
    float size(Size step) const { return sizes[std::size_t(step)]; }
};

// A logical length in whole pixels of a window at `scale` (at least 1 for a length above 0).
int px(float logical, float scale);

// The WCAG contrast of two opaque colours, 1 to 21.
float contrast_ratio(const Color& a, const Color& b);

// What a theme fails to make readable, one sentence each: text on every surface it may be on at 4.5:1 (dim text 3:1), the
// focus ring and the selection mark at 3:1. Empty for the built-in themes. Disabled text (textOff) is not checked.
std::vector<std::string> theme_problems(const Theme& theme);

// A theme written as JSON: {"base": "dark"|"light", "name", "colors": {"surface": "#rrggbb" or "#rrggbbaa", ...},
// "syntax": {"keyword".."punctuation"}, "fonts": {"small".."display"}, "spaces": {"x2".."x24"}, "radii": {"none".."large"}, "sizes": {"control", "box",
// "switch", "bar", "grip", "name", "field"}, "lineWidth", "focusWidth", "iconSize", "shadowBlur"}. Everything is optional and comes from the built-in theme of `base` (dark). An unknown key or
// a bad value is an error that names its JSON pointer and what to write; nothing is half read.
Result<Theme> theme_from_json(const Json& json);
// The full theme, in the form theme_from_json reads back.
Json theme_to_json(const Theme& theme);

// The themes in use: a dark and a light one, and which of the two is shown. Follows the system's light or dark when
// asked (the platform says which with set_system_dark).
class ThemeState {
public:
    const Theme& current() const { return dark() ? dark_ : light_; }
    bool dark() const { return followSystem_ ? systemDark_ : chosenDark_; }
    void set_follow_system(bool follow);
    void set_system_dark(bool on);
    void set_dark(bool on);  // the choice when not following the system
    // Reads a theme (theme_from_json) into the dark or the light slot, as its "base" says. On an error the themes stay
    // as they were. `source` names the file in the error.
    Result<void> load_json(std::string_view text, std::string_view source = "<theme>");
    void reset();  // the built-in themes
    // Grows with every change that needs a redraw.
    std::uint64_t generation() const { return generation_; }

private:
    void changed(bool wasDark);
    Theme dark_ = Theme::graphite();
    Theme light_ = Theme::light();
    bool chosenDark_ = true;
    bool systemDark_ = true;
    bool followSystem_ = false;
    std::uint64_t generation_ = 0;
};

}  // namespace fa::toolui
