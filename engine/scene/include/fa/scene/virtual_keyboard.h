// The engine's on-screen keyboard (docs/UI_WORLD.md, "Virtual keyboard"). The component says which TextField it types
// into and what its keys show; fa_ui builds the keys under the entity and types (engine/ui/src/virtual_keyboard.cpp).
#pragma once

#include <cstdint>
#include <string>

namespace fa {

class TypeRegistry;

struct VirtualKeyboard {
    std::string target;      // id of the TextField it types into; "" = the field that has or last had the focus
    std::string layout;      // "" = the field's TextField.keyboard, else the language's
    std::int32_t shift = 0;  // runtime: 0 = off, 1 = for the next letter, 2 = caps lock
    bool symbols = false;    // runtime: the digits and symbols are showing
    std::string accents;     // runtime: the key whose accented letters are showing
    bool automatic = false;  // runtime: the engine opened it, so the engine takes it away
};

void register_virtual_keyboard_component(TypeRegistry& registry);

}  // namespace fa
