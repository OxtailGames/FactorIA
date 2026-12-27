#include "fa/scene/character_appearance.h"

#include <format>

#include "fa/scene/world.h"

namespace fa {

CharacterAppearanceStore& character_appearance_store(World& world) { return *world.characterAppearances_; }
const CharacterAppearanceStore& character_appearance_store(const World& world) { return *world.characterAppearances_; }

static const CharacterRigMark* rig_mark(const World& world, Entity e) {
    const auto& marks = character_appearance_store(world).rigMarks;
    if (marks.empty()) return nullptr;  // the common case: no rig kit is dressed
    const auto it = marks.find(e.index);
    return it != marks.end() && it->second.entity == e ? &it->second : nullptr;
}

std::string character_texture_source(const World& world, const std::string& texture) {
    const auto& sources = character_appearance_store(world).textureSources;
    if (sources.empty()) return texture;
    const auto it = sources.find(texture);
    return it != sources.end() ? it->second : texture;
}

std::uint64_t character_rig_block(const World& world, Entity e) {
    const CharacterRigMark* m = rig_mark(world, e);
    return m ? m->block : 0;
}

bool character_rig_hidden(const World& world, Entity e) {
    const CharacterRigMark* m = rig_mark(world, e);
    return m && m->hidden;
}

bool character_sprite_hidden(const World& world, Entity e) {
    const CharacterAppearance* c = world.get<CharacterAppearance>(e);
    return (c && c->rt && c->rt->dressed) || character_rig_hidden(world, e);
}

namespace {
// A {slot: name} object of the component into a map; a value that is not a string is a problem and is left out.
void read_map(const Json& j, const char* field, std::map<std::string, std::string>& out,
              std::vector<std::string>* problems) {
    if (!j.is_object()) {
        if (problems && !j.is_null())
            problems->push_back(
                std::format("CharacterAppearance.{} must be an object {{slot: name}}, not {}.", field, j.type_name()));
        return;
    }
    for (auto it = j.begin(); it != j.end(); ++it) {
        if (it.value().is_string())
            out[it.key()] = it.value().get<std::string>();
        else if (problems)
            problems->push_back(std::format("CharacterAppearance.{}[\"{}\"] must be a string, not {}.", field, it.key(),
                                            it.value().type_name()));
    }
}
}  // namespace

KitAppearance character_appearance_of(const CharacterAppearance& c, const KitDoc& doc,
                                      std::vector<std::string>* problems) {
    KitAppearance out;
    const bool random = (!c.items.is_object() || c.items.empty()) && c.seed != 0;
    if (random) {
        out = kit_random(doc, std::uint64_t(std::uint32_t(c.seed)));
        std::map<std::string, std::string> over;  // the component's ramps win over the random ones
        read_map(c.ramps, "ramps", over, problems);
        for (const auto& [slot, ramp] : over) out.ramps[slot] = ramp;
        return out;
    }
    read_map(c.items, "items", out.items, problems);
    read_map(c.ramps, "ramps", out.ramps, problems);
    out.seed = std::uint64_t(std::uint32_t(c.seed));
    return out;
}

void register_character_appearance_components(TypeRegistry& r) {
    r.add<CharacterAppearance>(
         "CharacterAppearance",
         "Dresses this entity from a character kit (a *.kit.json: slots such as body, hair, top and hat, and the items "
         "that fill them). "
         "Put it on the entity that has the Sprite and the SpriteAnimator of the kit's base sheet (Sprite.texture = "
         "the kit's `sheet`, "
         "SpriteAnimator.clip = a clip of that sheet): the game keeps controlling that animator, and every visible "
         "slot is drawn "
         "by a child Sprite that shows the item's sheet with the same clip, time and frame, so the layers never drift "
         "apart, "
         "also when an item changes in the middle of a clip. A kit of mode \"rig\" is put on the ROOT of an instance "
         "of its "
         "rig prefab instead (no Sprite is needed): each picture of an item goes to a child Sprite `<bone>_art_<slot>` "
         "under "
         "that bone, in the box, pivot and draw order of the prefab's own `<bone>_art`, which is not drawn while a "
         "layer "
         "replaces it (its fields are never edited), so clips, IK2D, SpringBones2D and Puppet2D move the layers with "
         "the bone. "
         "The children are made and removed by the engine "
         "(never saved, not shown in the Hierarchy); this entity's own Sprite is no longer drawn while there are "
         "layers. A "
         "slot with a `ramps` entry is recoloured pixel by pixel with that colour ramp of the item "
         "(docs/animation/ANIMATION_KITS.md). "
         "Change what the character wears by writing `items` and `ramps` (a script assigns a whole object: "
         "entity.get(\"CharacterAppearance\").items = {hat: \"helmet\"}); "
         "an item that hides a slot (a helmet over the hair) hides it until it is taken off. Problems (an unknown slot "
         "or item, "
         "a kit that does not load) are logged once with a suggestion. Deterministic: the same kit and seed always "
         "give the same character.",
         "2D")
        .field("kit", &CharacterAppearance::kit,
               "Project-relative path of the character kit, e.g. \"assets/hero/hero.kit.json\": mode \"frames\" (this "
               "entity has the base sheet's Sprite and animator) or mode \"rig\" (this entity is the root of the kit's "
               "rig prefab). A kit that does not load is logged once and the entity keeps drawing its own Sprite.")
        .field("items", &CharacterAppearance::items,
               "What the character wears: an object {slot: item}, e.g. {\"hair\": \"hair_short\", \"hat\": "
               "\"helmet\"}. A slot "
               "that is missing or \"\" is empty, except a `required` slot of the kit, which takes its default item. "
               "An item "
               "that hides another slot (a helmet hides the hair) makes it disappear while it is worn. Writing a new "
               "value "
               "rebuilds only the layers that change.")
        .elements("string")
        .field(
            "ramps", &CharacterAppearance::ramps,
            "The colour ramp of each slot's item: an object {slot: ramp name}, e.g. {\"hair\": \"brown\"}; the names "
            "are the "
            "`ramps` of the item in the kit. A slot without an entry is drawn as the art is. The picture is recoloured "
            "once per (picture, ramp) and shared by every entity that wears it.")
        .elements("string")
        .field("seed", &CharacterAppearance::seed,
               "When `items` is empty and `seed` is not 0, the character is the random one of this seed (the kit's "
               "kit_random: the same "
               "kit and seed always give the same character; `ramps` entries still win). 0 = no random character.")
        .field("enabled", &CharacterAppearance::enabled,
               "false = the layers are removed and the entity's own Sprite draws again; the component stays.");
}

}  // namespace fa
