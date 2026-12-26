// The Dress-up window's model (Panels > Dress-up): what a CharacterAppearance wears, as rows the window draws, and the arguments of the
// commands behind its buttons. No ImGui, no Editor: tests/dressup_tests.cpp drives it. The window never reimplements the kit rules:
// kit_resolve (fa/scene/character_kit.h) says which slots are covered and what the appearance asks that the kit does not have,
// kit_random makes the Random button's character, and Bake calls `kit.compose`, so the window, the Console, the AI and a script
// see the same character (docs/editor/EDITOR_DRESSUP.md, docs/animation/ANIMATION_KITS.md).
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/character_appearance.h"
#include "fa/scene/character_kit.h"

namespace fa::editor {

// Calls a command and returns its result (the editor passes the engine's registry; a test may pass a fake).
using DressupCaller = std::function<CommandResult(const std::string& name, const Json& args)>;

// CharacterAppearance.seed is an int32: the Random button's seeds stay in 1..kDressupMaxSeed.
inline constexpr std::int64_t kDressupMaxSeed = 2147483647;

// One item the slot's list offers.
struct DressupChoice {
    std::string id;
    std::string doc;
    std::vector<std::string> ramps;  // the ramps the item offers, in file order
};

// One row of the window: a slot of the kit and what it wears now.
struct DressupSlot {
    std::string id;
    std::string doc;
    int order = 0;  // draw order: lower first (behind)
    bool required = false;
    bool canBeNone = true;  // false for a required slot: its list has no "none"
    std::string
        item;  // the item the slot wears ("" = nothing); a required slot never shows "" here unless the kit has no item for it
    std::string ramp;                    // the ramp of that item ("" = the art as drawn)
    std::vector<DressupChoice> choices;  // the items of the slot, in file order
    bool hidden = false;                 // an item of another slot covers this one: it has an item but it is not drawn
    std::string hiddenBy;                // the slot whose item covers it ("" when not hidden)
    std::string hiddenNote;              // "hidden by hat" ("" when not hidden)
};

// Everything the window shows for one entity's CharacterAppearance.
struct DressupView {
    bool ok = false;  // the kit loaded: `slots` is filled
    std::string kitPath;
    std::string error;  // not ok: what is wrong with the kit file
    std::string hint;   // not ok: how to fix it
    KitMode mode = KitMode::Frames;
    std::string kitDoc;              // the kit's own description
    std::vector<DressupSlot> slots;  // in the kit's file order
    std::vector<std::string>
        problems;  // what the component asks that the kit does not have (it is ignored), from the component and kit_resolve
};

// The rows for `c` with the kit it names. `kit` is what load_kit (or parse_kit) answered: an Error (a missing or invalid file) makes
// a view that is not ok and carries the message and the hint. The appearance is character_appearance_of: `items` and `ramps`, or
// kit_random(seed) when `items` is empty and `seed` is not 0.
DressupView dressup_view(const CharacterAppearance& c, const Result<std::shared_ptr<const KitDoc>>& kit);

// The effective choices of `c` as the arguments `kit.compose` takes: {"items": {slot: item}, "ramps": {slot: ramp}} with only the
// slots that have a value (a required slot that takes its default is listed with it).
Json dressup_choices(const KitDoc& kit, const CharacterAppearance& c);

// The fields of `scene.set_component` (CharacterAppearance) that put `item` in `slot` ("" = nothing). The other slots keep what they
// wear now (a character that came from a seed becomes an explicit list, and `seed` goes to 0); the slot's ramp stays when the new
// item offers a ramp of that name and goes otherwise. Fails with a message and a "did you mean" for an unknown slot or item, an item of
// another slot, and "" for a required slot.
Result<Json> dressup_item_fields(const KitDoc& kit, const CharacterAppearance& c, const std::string& slot,
                                 const std::string& item);
// The same for the ramp of `slot`'s item ("" = the art as drawn). Fails for a slot with no item and for a ramp the item does not offer.
Result<Json> dressup_ramp_fields(const KitDoc& kit, const CharacterAppearance& c, const std::string& slot,
                                 const std::string& ramp);

// The seed the Random button uses next for `c`: its own seed + 1 (1 when it has none), wrapping to 1 after kDressupMaxSeed. A function
// of the component alone, so pressing Random again and again walks 1, 2, 3 ... on every machine, and Undo gives the earlier seed back.
std::int64_t dressup_next_seed(const CharacterAppearance& c);
// The fields of `scene.set_component` that dress the entity as kit_random(kit, seed): `items` (the slots that have an item),
// `ramps` and `seed`.
Json dressup_random_fields(const KitDoc& kit, std::int64_t seed);

// What Bake writes.
enum class DressupBakeAs { Sheet, Prefab };
const char* dressup_bake_as_name(DressupBakeAs as);  // "sheet" or "prefab"
// A path to suggest for `out`: assets/<stem>_dressed.png or prefabs/<stem>.prefab.json, the stem from the entity id or the kit file.
std::string dressup_default_out(const std::string& kitPath, const std::string& entityId, DressupBakeAs as);
// The arguments of `kit.compose` for the character `c` wears (its effective items and ramps). Fails, naming the field and how to
// fix it, when `out` is empty or does not end in .png (a sheet) or .prefab.json (a prefab); the command checks the rest.
Result<Json> dressup_bake_args(const KitDoc& kit, const CharacterAppearance& c, const std::string& kitPath,
                               DressupBakeAs as, const std::string& out, bool overwrite);

// The result of one Bake.
struct DressupBake {
    bool ok = false;
    std::string out;
    std::string error;           // not ok: the command's message and hint
    std::string note;            // ok: what was written
    Json undo = Json::object();  // ok: {"command", "args"}: the call that takes the bake back (kit.restore for a sheet)
    CommandResult raw;           // what the command answered (the editor passes it to after_command)
};
// Calls `kit.compose` with `args` (from dressup_bake_args). The caller keeps `undo` as the editor's `$kit` step.
DressupBake dressup_bake(const DressupCaller& call, const Json& args);

}  // namespace fa::editor
