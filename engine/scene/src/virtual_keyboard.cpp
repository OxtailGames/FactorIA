#include "fa/scene/virtual_keyboard.h"

#include "fa/core/reflect.h"

namespace fa {

void register_virtual_keyboard_component(TypeRegistry& r) {
    r.add<VirtualKeyboard>(
         "VirtualKeyboard",
         "An on-screen keyboard that types into a TextField: the keys are built below this entity, which is a "
         "WorldCanvas or a Panel. The engine also opens one by itself when a TextField takes the focus and there is no "
         "physical keyboard (factoria.json \"ui\": {\"virtualKeyboard\"}). docs/UI_WORLD.md.",
         "UI")
        .field("target", &VirtualKeyboard::target,
               "Id of the TextField it types into. Empty = the field that has, or last had, the focus.")
        .field("layout", &VirtualKeyboard::layout,
               "Key layout: en, es, fr, de, pt, it, email, numeric or a file keyboards/<name>.json of the project. "
               "Empty = the field's TextField.keyboard, else the one of the language.")
        .field("shift", &VirtualKeyboard::shift, "Runtime: 0 = off, 1 = capital for the next letter, 2 = caps lock.")
        .range(0, 2)
        .field("symbols", &VirtualKeyboard::symbols, "Runtime: the digits and symbols are showing.")
        .field("accents", &VirtualKeyboard::accents, "Runtime: the key whose accented letters are showing.")
        .field("automatic", &VirtualKeyboard::automatic,
               "Runtime: the engine opened it, and takes it away when its field goes or the player is done.");
}

}  // namespace fa
