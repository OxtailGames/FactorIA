// kit.compose, kit.check and kit.random (docs/animation/ANIMATION_KITS.md): the commands of character kits (*.kit.json,
// engine/scene/include/fa/scene/character_kit.h). Their arguments and results are final; the bodies are not written yet and
// say so, so a caller learns it from the answer, not from a missing command.
#include "assets_internal.h"
#include "fa/core/command.h"

namespace fa::assets_detail {

namespace {

Json props_of(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}
Json str(const char* what) { return Json::object({{"type", "string"}, {"description", what}}); }
Json integer(const char* what) { return Json::object({{"type", "integer"}, {"description", what}}); }
Json boolean(const char* what, bool def) {
    return Json::object({{"type", "boolean"}, {"default", def}, {"description", what}});
}
Json map_of_strings(const char* what) {
    return Json::object(
        {{"type", "object"}, {"additionalProperties", Json::object({{"type", "string"}})}, {"description", what}});
}

[[noreturn]] void not_implemented(const char* command) {
    throw CommandError(
        "unavailable", std::string(command) + " is not implemented yet.",
        "Character kits are being built (docs/animation/ANIMATION_KITS.md, \"Commands\"). The kit file format, "
        "kit_resolve and kit_random already exist in the engine (fa/scene/character_kit.h).");
}

}  // namespace

void register_kit_commands(CommandRegistry& registry, const std::string& projectDir) {
    (void)projectDir;
    {
        CommandInfo info;
        info.name = "kit.check";
        info.category = "assets";
        info.readOnly = true;
        info.summary =
            "Check a character kit (*.kit.json): the file, the pictures of every item and that every item has the "
            "grid and the clips of the kit.";
        info.description =
            "Reads `path` with the kit parser and lists every problem with its JSON pointer and the fix (a slot or "
            "item id "
            "that is not declared comes with a \"did you mean\"). Mode \"frames\": every item's `sheet` must exist and "
            "have "
            "the same grid and the same clips (names and frame counts) as the kit's base `sheet`; the answer names the "
            "items "
            "and the clips that differ. Mode \"rig\": every key of an item's `parts` must be a bone of the kit's `rig` "
            "prefab. Also warns about items nobody can reach. "
            "Result: {path, mode, ok, problems: [{pointer, message, hint}], warnings: [...], slots, items}. Writes "
            "nothing. "
            "Example: {\"path\":\"assets/kits/hero.kit.json\"}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path"})},
             {"additionalProperties", false},
             {"properties", props_of({{"path", str("The kit file, project-relative, ending in .kit.json.")}})}});
        mark_paths(info.inputSchema, "read", {"path"});
        registry.add(info, [](const Json&) -> Json { not_implemented("kit.check"); });
    }
    {
        CommandInfo info;
        info.name = "kit.random";
        info.category = "assets";
        info.readOnly = true;
        info.summary =
            "Make a random but valid appearance of a character kit from a seed: the same seed gives the same "
            "character.";
        info.description =
            "Reads the kit and picks, with the engine's deterministic generator (no clock), an item for every required "
            "slot, "
            "an item for about half of the optional ones, empties the slots that a visible item hides (so even a "
            "required slot can stay empty) and a "
            "ramp of each chosen item that offers any. Result: {kit, seed, appearance: {items: {slot: item}, ramps: "
            "{slot: ramp}, seed}, layers: [{slot, item, ramp}] (back to front, what is drawn)}. Paste `appearance` "
            "into a "
            "CharacterAppearance or pass `items` and `ramps` to kit.compose. With `count` > 1 the answer is "
            "`appearances`, one "
            "per seed (seed, seed+1, ...). Writes nothing. Example: {\"kit\":\"assets/kits/hero.kit.json\",\"seed\":7}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"kit"})},
             {"additionalProperties", false},
             {"properties",
              props_of({{"kit", str("The kit file, project-relative, ending in .kit.json.")},
                        {"seed", integer("The seed (default 0). The same kit and seed give the same appearance.")},
                        {"count", integer("How many appearances, 1 to 64 (default 1), from seed, seed+1...")}})}});
        mark_paths(info.inputSchema, "read", {"kit"});
        registry.add(info, [](const Json&) -> Json { not_implemented("kit.random"); });
    }
    {
        CommandInfo info;
        info.name = "kit.compose";
        info.category = "assets";
        info.readOnly = false;
        info.summary =
            "Dress a character kit: bake the chosen items into one sprite sheet, or build a prefab that wears "
            "them (CharacterAppearance).";
        info.description =
            "Takes one item per slot from `items` (slot -> item; required slots left out take their default, `hides` "
            "applies) or, with `random`, from kit.random's `seed`. `ramps` (slot -> ramp name) recolours an item by "
            "lightness. `as` \"sheet\" (default, mode \"frames\"): stacks the items in slot order into the PNG `out` "
            "with "
            "the kit's grid and clips, and adds its `sheet` entry to assets.json with a recipe, so assets.regenerate "
            "remakes "
            "it. `as` \"prefab\": writes the prefab `out` (*.prefab.json) with a CharacterAppearance that names the "
            "kit and "
            "the choice. Refuses to replace a file unless `overwrite`. Result: {out, as, layers, appearance, undo}. "
            "Example: {\"kit\":\"assets/kits/hero.kit.json\",\"items\":{\"hair\":\"hair_short\"},"
            "\"ramps\":{\"hair\":\"brown\"},\"out\":\"assets/hero_red.png\"}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"kit", "out"})},
             {"additionalProperties", false},
             {"properties",
              props_of(
                  {{"kit", str("The kit file, project-relative, ending in .kit.json.")},
                   {"out", str("Where to write: a .png for `as` \"sheet\", a .prefab.json for `as` \"prefab\".")},
                   {"as",
                    Json::object(
                        {{"enum", Json::array({"sheet", "prefab"})},
                         {"default", "sheet"},
                         {"description",
                          "\"sheet\": bake one sprite sheet. \"prefab\": a prefab with a CharacterAppearance."}})},
                   {"items", map_of_strings(
                                 "Slot id -> item id. Slots left out are empty, or take their default when required.")},
                   {"ramps", map_of_strings("Slot id -> ramp name of that slot's item.")},
                   {"random", boolean("Pick the character with kit.random from `seed`; `items` and `ramps` then "
                                      "override its choices.",
                                      false)},
                   {"seed", integer("Seed for `random` (default 0); recorded in the recipe and the prefab.")},
                   {"overwrite", boolean("Replace a file that is already there.", false)}})}});
        mark_paths(info.inputSchema, "read", {"kit"});
        mark_paths(info.inputSchema, "write", {"out"});
        registry.add(info, [](const Json&) -> Json { not_implemented("kit.compose"); });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry,
                                 {{"kit.check", reads()}, {"kit.random", reads()}, {"kit.compose", writes_project()}});
}

}  // namespace fa::assets_detail
