// The state of the Dress-up window (dressup_panel.cpp, docs/editor/EDITOR_DRESSUP.md): the view of the selected entity's
// CharacterAppearance (dressup_model.h) and what the window needs from one frame to the next. Every change of the character is a
// scene.set_component through Editor::edit_command (an undo step), every Bake a kit.compose with a `$kit` undo step. It lives inside
// the Editor.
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
    std::string viewKey;                // the entity and the component values `view` is for
    std::uint64_t viewFrame = 0;        // the editor frame it was made on (the kit file is looked at again every few frames)
    std::string entity;                 // the entity `view` is of
    std::string newKit;                 // Dress this entity: the kit file typed or picked
    int bakeAs = 0;                     // 0 = sheet, 1 = prefab
    std::string bakeOut;
    bool bakeOutEdited = false;         // the user typed `bakeOut`: it is not made from the entity and the kit any more
    bool bakeOverwrite = false;
    std::string message;                // the last thing a button did, or why it could not
    bool messageBad = false;
    int bakes = 0;                      // how many Bake clicks succeeded (the autotest)
    int randoms = 0;                    // how many Random clicks changed the character (the autotest)
};

}  // namespace fa::editor
