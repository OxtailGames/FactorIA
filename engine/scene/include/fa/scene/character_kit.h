// Character kits: the `*.kit.json` files (format "factoria.kit/1", schemas/kit.schema.json, docs/animation/ANIMATION_KITS.md).
// A kit describes a character made of layers: SLOTS (body, hair, top, legs, hat, weapon...) with a draw order, and ITEMS that
// each fill one slot. Every item shares the animation of the kit: in mode "frames" each item is a sprite sheet with the grid
// and the clips of the kit's base sheet; in mode "rig" each item gives one picture per bone of the kit's rig2d prefab. An
// item may offer named colour RAMPS (lists of sRGB colours) and RULES: `hides` lists the slots it covers (a helmet hides the
// hair). GPU-free: the parser, the loader and the two pure functions below (kit_resolve, kit_random) are the one contract of
// the runtime system (CharacterAppearance) and of the kit.* commands.
#pragma once

#include <array>
#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

enum class KitMode : std::uint8_t { Frames, Rig };

// "frames" or "rig".
const char* kit_mode_name(KitMode mode);

// One colour ramp: a name and its colours from dark to light, as written ("#rrggbb") and as bytes.
struct KitRamp {
    std::string name;
    std::vector<std::string> hex;                      // "#rrggbb", lower case
    std::vector<std::array<std::uint8_t, 3>> colors;  // the same colours as sRGB bytes
};

struct KitSlot {
    std::string id;
    std::string doc;
    int order = 0;               // draw order: lower first (behind), higher last (in front)
    bool required = false;       // a character always has an item here (kit_resolve fills it in)
    std::string defaultItem;     // the item a required slot takes when the appearance has none ("" = the first one)
};

struct KitItem {
    std::string id;
    std::string slot;
    std::string doc;
    std::string sheet;                        // frames mode: the item's sprite sheet picture, project-relative
    std::map<std::string, std::string> parts;  // rig mode: bone name -> picture that replaces the art of that bone
    std::vector<KitRamp> ramps;               // the colour choices the item offers, in file order
    std::vector<std::string> hides;           // slot ids this item covers while it is visible
};

struct KitDoc {
    std::string path;            // project-relative file ("" for a kit parsed from memory)
    std::int64_t mtime = -1;     // modification time the file had when it was read
    std::int64_t size = -1;
    std::string doc;
    KitMode mode = KitMode::Frames;
    std::string sheet;           // frames mode: the base sprite sheet (its assets.json `sheet` entry has the grid and the clips)
    std::string rig;             // rig mode: the rig2d prefab whose bones the items dress
    std::vector<KitSlot> slots;  // in file order
    std::vector<KitItem> items;  // in file order

    const KitSlot* find_slot(std::string_view id) const;
    const KitItem* find_item(std::string_view id) const;
    // The items of one slot, in file order.
    std::vector<const KitItem*> items_of(std::string_view slotId) const;
};

// One problem of a kit file: where (a JSON pointer: "/items/2/hides/0"), what, and how to fix it.
struct KitIssue {
    std::string pointer;
    std::string message;
    std::string hint;
};

// Reads a kit from JSON. `file` is only used in messages. On failure the Error names the file and the JSON pointer of the first
// problem and says how many more there are; `issues` (may be null) receives every problem. Unknown slot and item ids and
// unknown `mode` values come with a "did you mean".
Result<std::shared_ptr<const KitDoc>> parse_kit(const Json& json, std::string_view file,
                                                std::vector<KitIssue>* issues = nullptr);
// Reads the file through fa::fs. Cached per path, modification time and size: a changed file is read again by the next call.
// An unreadable or invalid file is an Error (the cache keeps the last good one).
Result<std::shared_ptr<const KitDoc>> load_kit(std::string_view path, std::vector<KitIssue>* issues = nullptr);
// Forgets every cached kit (tests).
void clear_kit_cache();

// What a character wears: the item of each slot, the ramp of each slot's item, and the seed that made it (kept so the same
// character can be made again; kit_resolve does not use it).
struct KitAppearance {
    std::map<std::string, std::string> items;  // slot id -> item id ("" or absent = nothing, unless the slot is required)
    std::map<std::string, std::string> ramps;  // slot id -> ramp name of that slot's item ("" or absent = the art as drawn)
    std::uint64_t seed = 0;
};

// One layer to draw.
struct KitLayer {
    std::string slot;
    std::string item;
    std::string ramp;  // "" = no recolour
};

struct KitResolved {
    std::vector<KitLayer> layers;        // the visible layers, back to front: ascending `order`, then file order
    std::vector<std::string> hidden;     // slots that have an item but are covered by a visible item's `hides`, in file order
    std::vector<std::string> problems;   // what the appearance asked that the kit does not have (it is ignored): unknown slot or
                                         // item, an item of another slot, an unknown ramp; each says how to fix it
};

// Which item shows in each slot. Steps: (1) a slot the appearance leaves empty takes its `defaultItem`, or the first of its
// items, when it is `required`; (2) the items are visited from the front (highest `order`) to the back, and a visible item
// hides the slots in its `hides` (a hidden item hides nothing, so two items that hide each other do not make everything
// disappear: the front one wins); (3) the remaining items are the layers. Nothing is thrown: a wrong entry of the appearance is
// dropped and listed in `problems`.
KitResolved kit_resolve(const KitDoc& doc, const KitAppearance& appearance);

// A valid character made from `seed` with fa::Rng (PCG32; no clock, no rand()): the same kit and seed give the same
// appearance on every machine. A required slot always gets an item, an optional one is filled with probability 1/2, a slot
// covered by an item already chosen (slots are decided from the front to the back) stays empty, and the ramp is one of the
// chosen item's. The returned appearance has `seed` set.
KitAppearance kit_random(const KitDoc& doc, std::uint64_t seed);

}  // namespace fa
