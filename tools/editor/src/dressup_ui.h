// The state of the Inspector's Dress-up section (dressup_section.cpp, dressup_edit.cpp, docs/editor/EDITOR_DRESSUP.md):
// the view of the selected entity's CharacterAppearance (dressup_model.h) and what the section needs from one build to
// the next. Every change of the character is a scene.set_component through Editor::edit_command (an undo step), every
// Bake a kit.compose with a `$kit` undo step. It lives inside the Editor.
#pragma once

#include <cstdint>
#include <memory>
#include <string>

#include "dressup_model.h"
#include "fa/scene/character_kit.h"

namespace fa::editor {

struct DressupUi {
    DressupView view;
    std::shared_ptr<const KitDoc> kit;  // the kit `view` was made from (null when it did not load)
    bool viewValid = false;
    std::string viewKey;     // the entity and the component values `view` is for
    double viewAt = -100.0;  // files_due: when the kit file was last looked at
    std::uint64_t viewSeen = 0;
    std::uint64_t serial = 0;  // another one at every new `view`
    std::string entity;        // the entity the section showed last
    std::string slot;          // the slot whose pieces are shown ("" or unknown: the first)
    std::string newKit;        // Dress this entity: the kit file typed or picked
    int bakeAs = 0;            // 0 = sheet, 1 = prefab
    std::string bakeOut;
    bool bakeOutEdited = false;  // the user typed `bakeOut`: it is not made from the entity and the kit any more
    bool bakeOverwrite = false;
    std::string message;  // the last thing a button did, or why it could not
    bool messageBad = false;
    int bakes = 0;    // how many Bake clicks succeeded (the autotest)
    int randoms = 0;  // how many Random clicks changed the character (the autotest)
};

}  // namespace fa::editor
