#pragma once

// The sections of the Inspector that belong to the scene and not to an entity: Scene settings and Lightmap. They are
// shown while the level's own row of the Hierarchy (the scene's name, over the first entity) is selected
// (level_sections.cpp).

#include <array>
#include <cstddef>
#include <cstdint>
#include <set>
#include <string>
#include <string_view>

#include "fa/core/json.h"
#include "fa/toolui/icons.h"
#include "fa/toolui/text.h"

namespace fa::toolui {
class Ui;
}

namespace fa::editor {

// What a section is called where it is opened from (the Panels list, the quick open): the ids their windows had.
struct LevelSectionEntry {
    const char* id;  // "sceneSettings": what open_panel() takes, and the name of its column in the Inspector
    toolui::TextKey name, about;
    toolui::Icon icon;
};

const std::array<LevelSectionEntry, 3>& level_section_entries();
const Json& level_section_strings();

// What the two sections keep between builds.
// The level's own row of the Hierarchy: the scene's name, with " *" while it has unsaved changes. `down`: the Down arrow
// was pressed with the keyboard on it (the host moves to its first entity).
struct LevelRowResult {
    bool pressed = false, down = false;
    std::string node;  // its id: "<area>/level"
};
LevelRowResult level_row(toolui::Ui& ui, std::string_view name, bool unsaved, bool selected);

struct LevelSections {
    bool settingsOpen = true;
    bool timeOfDayOpen = true;
    bool lightmapOpen = true;
    std::set<std::string, std::less<>> closedGroups;  // the settings groups folded away, by title
    std::string reveal;                               // the section to bring into sight
    int revealTries = 0;
    Json values;               // the settings as last declared
    std::uint64_t readAt = 1;  // moves when they changed
    std::size_t shown = 0;     // of what the sections say: another value builds them again
    std::size_t noteKey = 0;   // of the sky material the note was last looked for
    double playedAt = -1.0;    // time of the last step of "play the day"; below 0: not playing
};

}  // namespace fa::editor
