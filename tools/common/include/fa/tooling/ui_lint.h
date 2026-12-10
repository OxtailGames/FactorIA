// ui.lint: the look of a project's menus against the project's own UI design (the `## UI` section of DESIGN.md), and the
// parser of that section. docs/MENUS.md, "Checking a menu's look".
#pragma once

#include <string>
#include <string_view>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"

namespace fa {

// A named colour of the palette, 0..255 per channel.
struct UiDesignColour {
    std::string name;
    int r = 0, g = 0, b = 0;
};

// What the `## UI` section of DESIGN.md says. A key that is absent is "not decided": the rules that need it do not run.
struct UiDesign {
    bool present = false;  // the file exists and has a `## UI` section
    std::string headingFont, bodyFont;
    std::vector<float> typeScale;  // sizes in px, ascending
    float spacingUnit = 0;         // px; 0 = not set
    std::vector<std::string> buttonVariants;
    std::vector<UiDesignColour> palette;
    double minContrast = 0;  // WCAG ratio; 0 = not set (the rule uses 4.5)
};

// One problem of the section: `line` is 1-based in the file.
struct UiDesignIssue {
    int line = 0;
    std::string message;
    std::string hint;
};

struct UiDesignParse {
    UiDesign design;
    std::vector<UiDesignIssue> issues;
};

// The keys of the `## UI` section, in the order the template writes them.
const std::vector<std::string>& ui_design_keys();

// Parses the text of DESIGN.md: only the lines under the `## UI` heading count (until the next heading); each is
// `key: value` (a leading "- " is allowed); blank lines and `<!-- ... -->` comments are skipped. Never throws.
UiDesignParse parse_ui_design(std::string_view markdown);

// Runs the rules over the scene files of the project (all of them when `scene` is empty). `designFile` is project-relative
// ("" = DESIGN.md). Returns the report (see the command); throws CommandError for a bad argument.
Json ui_lint_project(const std::string& projectDir, const std::string& scene, const std::string& designFile);

void register_ui_lint_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
