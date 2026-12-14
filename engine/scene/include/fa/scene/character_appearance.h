// CharacterAppearance: dresses an entity from a character kit (`*.kit.json`, fa/scene/character_kit.h, docs/animation/ANIMATION_KITS.md).
// The component says WHAT the character wears (kit, items per slot, ramps per slot, or a seed); the runtime system
// update_character_appearance (fa/runtime/character_appearance.h) makes one child Sprite per visible slot, all playing the clip frame of
// the entity's own SpriteAnimator. The children are transient: EntityInfo::streamedProxy is set on them, so scene.save, snapshots,
// the Hierarchy and the viewport leave them out, and the system makes them again when the scene loads.
#pragma once

#include <cstdint>
#include <memory>
#include <set>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/character_kit.h"
#include "fa/scene/world.h"

namespace fa {

// One layer the system keeps: the child entity and what it was built from (so that only a change is rebuilt).
struct CharacterLayerState {
    std::string slot, item, ramp;
    std::string sheet;       // the item's sheet picture (project-relative)
    std::string texture;     // what the child's Sprite shows: `sheet`, or the recoloured run-time texture "runtime:N"
    std::string recolorKey;  // "" = not recoloured; else the key of the cache entry `texture` came from
    Entity entity = kNullEntity;
    int texW = 0,
        texH = 0;  // size of the picture `texture` shows, when known (the recoloured image is known from its pixels)
    bool sizeKnown = false;
    std::int64_t sheetMtime = -1;  // modification time of `sheet` when the layer was built (-1 = not looked at)
    // The layer has a ramp and a cache to recolour with: its picture is looked at again when the file changes, also when the last
    // recolour failed (recolorKey is then empty and the layer shows the sheet as drawn).
    bool recolorWanted = false;
};

// What update_character_appearance keeps per CharacterAppearance. Never serialized.
struct CharacterAppearanceRuntime {
    Entity owner = kNullEntity;
    // What the layers below were built from: a change of any of these (the component's fields, the kit file) rebuilds what differs.
    bool built = false;
    bool kitTried = false;  // `kitPath` was looked at (loaded or failed)
    std::string kitPath;
    std::shared_ptr<const KitDoc> kit;  // null when the kit did not load (or is a rig kit)
    Json itemsKey = Json::object(),
         rampsKey = Json::object();  // the component's `items` and `ramps` when the layers were resolved
    std::string kitStamp;            // the (time, size) of the kit file `kit` was loaded from
    bool kitReloaded = false;        // the kit file changed: every layer's texture is made again at the next reconcile
    std::int32_t seed = 0;
    KitResolved resolved;
    std::string
        failedStamp;  // the (time, size) of the kit file that last failed to load: it is not read again until it changes
    std::vector<CharacterLayerState> layers;  // back to front
    // True while at least one layer exists: the entity's own Sprite (the animator's driver) is then not drawn, the layers are.
    bool dressed = false;
    bool registered = false;       // listed in the store of the World
    std::set<std::string> warned;  // problems already logged for this entity (each one is said once)
};

// The runtime state of every CharacterAppearance of one World (World::clear() empties it), so a component that was removed is noticed and
// its layers go. Owned by the World; only update_character_appearance uses it.
class CharacterAppearanceStore {
public:
    std::vector<std::shared_ptr<CharacterAppearanceRuntime>> all;
    void clear() { all.clear(); }
};
// The store of `world`. Internal to update_character_appearance (and its tests).
CharacterAppearanceStore& character_appearance_store(World& world);
const CharacterAppearanceStore& character_appearance_store(const World& world);

// Dresses the entity from a character kit. Reflected as "CharacterAppearance".
struct CharacterAppearance {
    std::string kit;              // project-relative path of the *.kit.json
    Json items = Json::object();  // {slot: item}
    Json ramps = Json::object();  // {slot: ramp name}
    std::int32_t seed = 0;        // with no `items`: the character is kit_random(kit, seed); 0 = none
    bool enabled = true;          // false: the layers are removed and the entity's own Sprite draws again
    // The state of the system, shared with the table of the World: a copy of the component starts without one.
    std::shared_ptr<CharacterAppearanceRuntime> rt = std::make_shared<CharacterAppearanceRuntime>();

    CharacterAppearance() = default;
    CharacterAppearance(const CharacterAppearance& o)
        : kit(o.kit), items(o.items), ramps(o.ramps), seed(o.seed), enabled(o.enabled) {}
    CharacterAppearance& operator=(const CharacterAppearance& o) {
        kit = o.kit;
        items = o.items;
        ramps = o.ramps;
        seed = o.seed;
        enabled = o.enabled;
        return *this;  // the state stays the one of this component: the layers are rebuilt when the fields differ
    }
    CharacterAppearance(CharacterAppearance&&) = default;
    CharacterAppearance& operator=(CharacterAppearance&&) = default;
};

// The appearance a CharacterAppearance asks for, before the kit's rules: `items` and `ramps` when `items` is not empty or `seed` is 0,
// else kit_random(doc, seed) with the component's `ramps` on top. Entries that are not strings are left out and listed in `problems`.
KitAppearance character_appearance_of(const CharacterAppearance& c, const KitDoc& doc,
                                      std::vector<std::string>* problems = nullptr);

// Registers CharacterAppearance (components.cpp, next to the other component groups).
void register_character_appearance_components(TypeRegistry& registry);

}  // namespace fa
