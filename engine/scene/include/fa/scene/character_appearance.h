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
#include <unordered_map>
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
    std::string sheet;  // the item's sheet picture (project-relative); rig mode: the picture of the part
    // Rig mode only: the bone the layer hangs from, that bone's entity and the prefab's own `<bone>_art` it replaces, and the rank of
    // the layer's slot (1 = the slot drawn first) that makes its sort block.
    std::string bone;
    Entity boneEntity = kNullEntity, artEntity = kNullEntity;
    std::uint32_t rank = 0;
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
    // Rig mode: the signature of the art's skin (bones, weights, bind pose, outline) the layer's SpriteSkin was last copied from, so the
    // copy is not compared in depth in every step (`hasSkin`: the layer has a copy).
    std::uint64_t skinSig = 0;
    bool hasSkin = false;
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
    // Rig mode (the kit's `rig`): one layer per (bone, picture) of KitResolved::bones, bone by bone, each bone's pictures back to front.
    // The layers hang from their bone, so the bone's pose moves them. `layers` is empty then, and `dressed` stays false (the owner of
    // a rig has no driver Sprite to hide).
    std::vector<CharacterLayerState> rigLayers;
    // The prefab's `<bone>_art` entities that stay undrawn while a layer above gives their bone a picture (never edited: the store's
    // rigMarks make the renderer skip them).
    std::vector<Entity> hiddenArts;
    bool rigRetry =
        false;  // a bone or a `<bone>_art` the kit needs was not found: looked for again when the entities under the owner change
    // What rigRetry waits on: the number of entities under the owner when the rig was last looked at, and the frames since. While
    // rigRetry is set the entities under the owner are counted (a walk of the whole subtree) only every kRigCountFrames frames, and
    // the rig is looked at again every kRigRetryFrames frames anyway (for a bone that was only renamed).
    std::size_t rigSeen = 0;
    std::int32_t rigRetryFrames = 0;
    // What this state put in the store's rigMarks (so they can be taken out again).
    std::vector<Entity> marked;
    // True while at least one layer exists: the entity's own Sprite (the animator's driver) is then not drawn, the layers are.
    bool dressed = false;
    bool registered = false;       // listed in the store of the World
    std::set<std::string> warned;  // problems already logged for this entity (each one is said once)
};

// What the renderer needs to know about an entity of a rig kit's dressing (CharacterAppearanceStore::rigMarks).
struct CharacterRigMark {
    Entity entity = kNullEntity;
    std::uint64_t block = 0;  // a layer: its sort block (QuadItem::block); 0 for a hidden `<bone>_art`
    bool hidden = false;      // a prefab `<bone>_art` that a layer replaces: it is not drawn
};

// The runtime state of every CharacterAppearance of one World (World::clear() empties it), so a component that was removed is noticed and
// its layers go. Owned by the World; only update_character_appearance uses it (and the renderer, through the two functions below).
class CharacterAppearanceStore {
public:
    std::vector<std::shared_ptr<CharacterAppearanceRuntime>> all;
    // Rig kits: Entity::index -> the mark of that entity (a rig layer or a hidden `<bone>_art`), so the renderer asks in O(1) and
    // nothing is written into the saved fields of the rig.
    std::unordered_map<std::uint32_t, CharacterRigMark> rigMarks;
    // A recoloured picture's run-time texture ("runtime:N") -> the file it was made from, so a SpriteSkin outline on a layer traces the
    // alpha of the file (a recolour keeps the alpha), which a run-time texture has no file for (character_texture_source).
    std::unordered_map<std::string, std::string> textureSources;
    // The CharacterAppearanceCache the textures above were made by (0 = none yet): the ids "runtime:N" belong to ONE cache, so a World
    // that is given another cache starts its table again (update_character_appearance).
    std::uint64_t cacheId = 0;
    void clear() {
        all.clear();
        rigMarks.clear();
        textureSources.clear();
        cacheId = 0;
    }
};
// The store of `world`. Internal to update_character_appearance (and its tests).
CharacterAppearanceStore& character_appearance_store(World& world);
const CharacterAppearanceStore& character_appearance_store(const World& world);

// The picture file whose alpha `texture` has: the file a recoloured run-time texture ("runtime:N") of a CharacterAppearance layer was
// made from, else `texture` itself (a copy: the answer never points into the table, which a pass changes). What SpriteSkin.outline reads
// (bones2d.cpp).
std::string character_texture_source(const World& world, const std::string& texture);

// The sort block of `e` when it is a layer of a rig kit (the same ordering role as a frames layer's block, scene2d.cpp), else 0.
std::uint64_t character_rig_block(const World& world, Entity e);
// True when `e` is the prefab's own `<bone>_art` of a rig kit while a visible layer gives its bone a picture: the renderer skips it.
bool character_rig_hidden(const World& world, Entity e);
// True when the renderer does not draw `e`'s Sprite: the Sprite of a dressed CharacterAppearance in mode `frames` (it only drives its
// SpriteAnimator; its layers show) or a hidden `<bone>_art` (character_rig_hidden). The 2D renderer and its GI ask the same question.
bool character_sprite_hidden(const World& world, Entity e);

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
