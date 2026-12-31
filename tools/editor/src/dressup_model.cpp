// The Dress-up section's model (dressup_model.h). Every rule comes from fa/scene/character_kit.h; this file turns it into rows and
// into the arguments of scene.set_component and kit.compose.
#include "dressup_model.h"

#include <algorithm>
#include <cctype>
#include <map>
#include <set>

#include "fa/core/strings.h"
#include "inspector_model.h"

namespace fa::editor {

namespace {

// What the character wears after the kit's defaults, before its hides rules: one entry per slot of the kit.
struct Effective {
    std::map<std::string, std::string> items;  // slot -> item ("" = nothing)
    std::map<std::string, std::string>
        ramps;                          // slot -> ramp ("" = the art as drawn), only a ramp the slot's item offers
    std::vector<std::string> problems;  // from the component (an entry that is not a string)
    KitResolved resolved;
};

const KitRamp* find_ramp(const KitItem& item, const std::string& name) {
    for (const KitRamp& r : item.ramps)
        if (r.name == name) return &r;
    return nullptr;
}

Effective effective_of(const KitDoc& kit, const CharacterAppearance& c) {
    Effective e;
    const KitAppearance app = character_appearance_of(c, kit, &e.problems);
    e.resolved = kit_resolve(kit, app);
    for (const KitSlot& slot : kit.slots) {
        std::string id;
        if (auto it = app.items.find(slot.id); it != app.items.end()) {
            const KitItem* item = kit.find_item(it->second);
            if (item && item->slot == slot.id) id = item->id;
        }
        if (id.empty() && slot.required) {  // kit_resolve's step 1
            const KitItem* def = slot.defaultItem.empty() ? nullptr : kit.find_item(slot.defaultItem);
            if (def && def->slot == slot.id)
                id = def->id;
            else if (const auto all = kit.items_of(slot.id); !all.empty())
                id = all.front()->id;
        }
        e.items[slot.id] = id;
        std::string ramp;
        if (!id.empty())
            if (auto it = app.ramps.find(slot.id); it != app.ramps.end() && find_ramp(*kit.find_item(id), it->second))
                ramp = it->second;
        e.ramps[slot.id] = ramp;
    }
    return e;
}

Json object_of(const std::map<std::string, std::string>& m, const std::set<std::string>& skip = {}) {
    Json o = Json::object();
    for (const auto& [k, v] : m)
        if (!v.empty() && !skip.count(k)) o[k] = v;
    return o;
}

std::vector<std::string> ids_of_slots(const KitDoc& kit) {
    std::vector<std::string> v;
    for (const KitSlot& s : kit.slots) v.push_back(s.id);
    return v;
}

std::string join(const std::vector<std::string>& v) {
    std::string out;
    for (const std::string& s : v) out += (out.empty() ? "" : ", ") + s;
    return out;
}

std::string lower(std::string s) {
    for (char& ch : s) ch = char(std::tolower(static_cast<unsigned char>(ch)));
    return s;
}

bool ends_with(const std::string& s, const std::string& suffix) {
    return s.size() >= suffix.size() && s.compare(s.size() - suffix.size(), suffix.size(), suffix) == 0;
}

// Fields of scene.set_component for a whole new appearance: the explicit lists, and no seed (an explicit list wins over it anyway,
// and a seed left behind would only mislead).
Json fields_of(const std::map<std::string, std::string>& items, const std::map<std::string, std::string>& ramps,
               std::int64_t seed) {
    return Json::object({{"items", object_of(items)}, {"ramps", object_of(ramps)}, {"seed", int(seed)}});
}

}  // namespace

DressupView dressup_view(const CharacterAppearance& c, const Result<std::shared_ptr<const KitDoc>>& kit) {
    DressupView v;
    v.kitPath = c.kit;
    if (c.kit.empty()) {
        v.error = "The component has no kit.";
        v.hint = "Name a *.kit.json file of the project in CharacterAppearance.kit, e.g. assets/kits/hero.kit.json.";
        return v;
    }
    if (!kit.ok()) {
        v.error = kit.error().message;
        v.hint = kit.error().hint.empty() ? "kit.check lists every problem of the file." : kit.error().hint;
        return v;
    }
    const KitDoc& doc = **kit;
    v.ok = true;
    v.mode = doc.mode;
    v.kitDoc = doc.doc;
    const Effective e = effective_of(doc, c);
    v.problems = e.problems;
    for (const std::string& p : e.resolved.problems) v.problems.push_back(p);
    const std::set<std::string> hidden(e.resolved.hidden.begin(), e.resolved.hidden.end());
    for (const KitSlot& slot : doc.slots) {
        DressupSlot row;
        row.id = slot.id;
        row.doc = slot.doc;
        row.order = slot.order;
        row.required = slot.required;
        row.canBeNone = !slot.required;
        row.item = e.items.at(slot.id);
        row.ramp = e.ramps.at(slot.id);
        for (const KitItem* item : doc.items_of(slot.id)) {
            DressupChoice choice;
            choice.id = item->id;
            choice.doc = item->doc;
            for (const KitRamp& r : item->ramps) choice.ramps.push_back(r.name);
            row.choices.push_back(std::move(choice));
        }
        if (hidden.count(slot.id) && !row.item.empty()) {
            row.hidden = true;
            for (const KitLayer& layer : e.resolved.layers) {  // the visible item that covers it, back to front
                const KitItem* item = doc.find_item(layer.item);
                if (item && std::find(item->hides.begin(), item->hides.end(), slot.id) != item->hides.end()) {
                    row.hiddenBy = layer.slot;
                    break;
                }
            }
            row.hiddenNote = row.hiddenBy.empty() ? "hidden" : "hidden by " + row.hiddenBy;
        }
        v.slots.push_back(std::move(row));
    }
    return v;
}

Json dressup_choices(const KitDoc& kit, const CharacterAppearance& c) {
    const Effective e = effective_of(kit, c);
    // A ramp of an empty or covered slot is a problem for kit.compose: leave it out.
    std::set<std::string> noRamp(e.resolved.hidden.begin(), e.resolved.hidden.end());
    for (const auto& [slot, item] : e.items)
        if (item.empty()) noRamp.insert(slot);
    return Json::object({{"items", object_of(e.items)}, {"ramps", object_of(e.ramps, noRamp)}});
}

Result<Json> dressup_item_fields(const KitDoc& kit, const CharacterAppearance& c, const std::string& slotId,
                                 const std::string& item) {
    const KitSlot* slot = kit.find_slot(slotId);
    if (!slot) return Error{"The kit has no slot '" + slotId + "'.", did_you_mean(slotId, ids_of_slots(kit))};
    std::vector<std::string> ids;
    for (const KitItem* i : kit.items_of(slotId)) ids.push_back(i->id);
    if (!item.empty()) {
        const KitItem* found = kit.find_item(item);
        if (!found || found->slot != slotId)
            return Error{"'" + item + "' is not an item of slot '" + slotId + "'.",
                         did_you_mean(item, ids) + " Items of '" + slotId + "': " + join(ids) + "."};
    } else if (slot->required) {
        return Error{"The slot '" + slotId + "' is required: a character always wears an item there.",
                     ids.empty() ? "The kit has no item for it." : "Pick one of: " + join(ids) + "."};
    }
    Effective e = effective_of(kit, c);
    if (e.items[slotId] != item) {
        const KitItem* now = item.empty() ? nullptr : kit.find_item(item);
        const std::string ramp = e.ramps[slotId];
        if (!now || ramp.empty() || !find_ramp(*now, ramp))
            e.ramps[slotId].clear();  // the ramp belonged to the item it replaces
        e.items[slotId] = item;
    }
    return fields_of(e.items, e.ramps, 0);
}

Result<Json> dressup_ramp_fields(const KitDoc& kit, const CharacterAppearance& c, const std::string& slotId,
                                 const std::string& ramp) {
    if (!kit.find_slot(slotId))
        return Error{"The kit has no slot '" + slotId + "'.", did_you_mean(slotId, ids_of_slots(kit))};
    Effective e = effective_of(kit, c);
    const std::string& itemId = e.items[slotId];
    if (itemId.empty())
        return Error{"The slot '" + slotId + "' has no item, so there is no ramp to choose.",
                     "Pick an item for the slot first."};
    if (!ramp.empty()) {
        const KitItem* item = kit.find_item(itemId);
        if (!item || !find_ramp(*item, ramp)) {
            std::vector<std::string> names;
            if (item)
                for (const KitRamp& r : item->ramps) names.push_back(r.name);
            return Error{"The item '" + itemId + "' has no ramp '" + ramp + "'.",
                         names.empty()
                             ? "The item offers no ramps: its art is drawn as it is."
                             : did_you_mean(ramp, names) + " Ramps of '" + itemId + "': " + join(names) + "."};
        }
    }
    e.ramps[slotId] = ramp;
    return fields_of(e.items, e.ramps, 0);
}

std::int64_t dressup_next_seed(const CharacterAppearance& c) {
    const std::int64_t next = (c.seed >= 1 ? std::int64_t(c.seed) : 0) + 1;
    return next > kDressupMaxSeed ? 1 : next;
}

Json dressup_random_fields(const KitDoc& kit, std::int64_t seed) {
    seed = std::clamp<std::int64_t>(seed, 1, kDressupMaxSeed);
    const KitAppearance app = kit_random(kit, std::uint64_t(seed));
    return fields_of(app.items, app.ramps, seed);
}

const char* dressup_bake_as_name(DressupBakeAs as) { return as == DressupBakeAs::Prefab ? "prefab" : "sheet"; }

std::string dressup_default_out(const std::string& kitPath, const std::string& entityId, DressupBakeAs as) {
    std::string stem = entityId;
    if (stem.empty()) {
        stem = kitPath;
        const std::size_t slash = stem.find_last_of("/\\");
        if (slash != std::string::npos) stem = stem.substr(slash + 1);
        stem = stem.substr(0, stem.find('.'));
    }
    for (char& ch : stem)
        if (!std::isalnum(static_cast<unsigned char>(ch)) && ch != '_' && ch != '-') ch = '_';
    if (stem.empty()) stem = "character";
    return as == DressupBakeAs::Prefab ? "prefabs/" + stem + ".prefab.json" : "assets/" + stem + "_dressed.png";
}

Result<Json> dressup_bake_args(const KitDoc& kit, const CharacterAppearance& c, const std::string& kitPath,
                               DressupBakeAs as, const std::string& out, bool overwrite) {
    const char* want = as == DressupBakeAs::Prefab ? ".prefab.json" : ".png";
    if (out.empty())
        return Error{"Bake: give the file to write (/out).",
                     std::string("Example: ") + dressup_default_out(kitPath, "hero", as) + "."};
    if (!ends_with(lower(out), want))
        return Error{"Bake: '" + out + "' does not end in " + want + ".",
                     std::string(as == DressupBakeAs::Prefab ? "A prefab" : "A sheet") + " is written to a path like " +
                         dressup_default_out(kitPath, "hero", as) + "."};
    const Json choices = dressup_choices(kit, c);
    return Json::object({{"kit", kitPath},
                         {"items", choices["items"]},
                         {"ramps", choices["ramps"]},
                         {"as", dressup_bake_as_name(as)},
                         {"out", out},
                         {"overwrite", overwrite}});
}

DressupBake dressup_bake(const DressupCaller& call, const Json& args) {
    DressupBake b;
    b.out = args.is_object() && args.contains("out") && args["out"].is_string() ? args["out"].get<std::string>() : "";
    if (!call) {
        b.error = "No project is open.";
        return b;
    }
    const CommandResult r = call("kit.compose", args);
    b.raw = r;
    if (!r.ok) {
        b.error = "kit.compose: " + command_error_text(r.error);
        return b;
    }
    b.ok = true;
    if (r.result.is_object() && r.result.contains("out") && r.result["out"].is_string())
        b.out = r.result["out"].get<std::string>();
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].is_object()) b.undo = r.result["undo"];
    const std::string as =
        args.is_object() && args.contains("as") && args["as"].is_string() ? args["as"].get<std::string>() : "sheet";
    b.note =
        "Wrote " + b.out + (as == "prefab" ? " (a prefab with the character's art baked in)." : " (one sprite sheet).");
    return b;
}

}  // namespace fa::editor
