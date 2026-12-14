#include "fa/scene/character_kit.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <mutex>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/math.h"
#include "fa/core/palette.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

constexpr const char* kFormat = "factoria.kit/1";

std::string esc(std::string_view key) {  // one JSON pointer token (RFC 6901)
    std::string out;
    for (char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

bool valid_id(const std::string& s) {
    if (s.empty() || s.size() > 64) return false;
    for (char c : s)
        if (!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '-' ||
              c == '.'))
            return false;
    return true;
}

// "#rgb" or "#rrggbb" -> bytes; false for anything else.
bool parse_hex(const std::string& s, std::array<std::uint8_t, 3>& out) {
    if (s.size() != 4 && s.size() != 7) return false;
    if (s[0] != '#') return false;
    auto nib = [](char c) -> int {
        if (c >= '0' && c <= '9') return c - '0';
        if (c >= 'a' && c <= 'f') return c - 'a' + 10;
        if (c >= 'A' && c <= 'F') return c - 'A' + 10;
        return -1;
    };
    const bool shortForm = s.size() == 4;
    for (int i = 0; i < 3; ++i) {
        int hi, lo;
        if (shortForm)
            hi = lo = nib(s[1 + i]);
        else {
            hi = nib(s[1 + 2 * i]);
            lo = nib(s[2 + 2 * i]);
        }
        if (hi < 0 || lo < 0) return false;
        out[i] = static_cast<std::uint8_t>(hi * 16 + lo);
    }
    return true;
}

struct Parser {
    std::string file;
    std::vector<KitIssue> issues;

    void err(std::string pointer, std::string message, std::string hint) {
        issues.push_back({std::move(pointer), std::move(message), std::move(hint)});
    }
    void unknown_keys(const Json& obj, const std::string& pointer, const std::vector<std::string>& allowed) {
        for (auto it = obj.begin(); it != obj.end(); ++it) {
            if (std::find(allowed.begin(), allowed.end(), it.key()) != allowed.end()) continue;
            err(pointer + "/" + esc(it.key()), "unknown key `" + it.key() + "`",
                did_you_mean(it.key(), allowed) + ". See schemas/kit.schema.json.");
        }
    }
    // A string field; "" and an issue when it is missing or not a string (only when `required`).
    std::string get_string(const Json& obj, const std::string& pointer, const char* key, bool required,
                           const std::string& hint) {
        auto it = obj.find(key);
        if (it == obj.end()) {
            if (required) err(pointer + "/" + key, std::string("missing `") + key + "`", hint);
            return {};
        }
        if (!it->is_string() || it->get<std::string>().empty()) {
            err(pointer + "/" + key,
                std::string("`") + key + "` is " + describe_json_value(*it) + ", expected a non-empty string", hint);
            return {};
        }
        return it->get<std::string>();
    }
};

}  // namespace

const char* kit_mode_name(KitMode mode) { return mode == KitMode::Rig ? "rig" : "frames"; }

const KitSlot* KitDoc::find_slot(std::string_view id) const {
    for (const KitSlot& s : slots)
        if (s.id == id) return &s;
    return nullptr;
}
const KitItem* KitDoc::find_item(std::string_view id) const {
    for (const KitItem& i : items)
        if (i.id == id) return &i;
    return nullptr;
}
std::vector<const KitItem*> KitDoc::items_of(std::string_view slotId) const {
    std::vector<const KitItem*> out;
    for (const KitItem& i : items)
        if (i.slot == slotId) out.push_back(&i);
    return out;
}

Result<std::shared_ptr<const KitDoc>> parse_kit(const Json& json, std::string_view fileView,
                                                std::vector<KitIssue>* issuesOut) {
    Parser p;
    p.file = std::string(fileView);
    auto kit = std::make_shared<KitDoc>();
    kit->path = p.file;

    auto fail = [&]() -> Result<std::shared_ptr<const KitDoc>> {
        if (issuesOut) *issuesOut = p.issues;
        const KitIssue& first = p.issues.front();
        std::string msg = (p.file.empty() ? "<kit>" : p.file) + " " + (first.pointer.empty() ? "/" : first.pointer) +
                          ": " + first.message;
        if (p.issues.size() > 1)
            msg += std::format(" (and {} more problem{})", p.issues.size() - 1, p.issues.size() == 2 ? "" : "s");
        return make_error(msg, first.hint);
    };

    if (!json.is_object()) {
        p.err("", "a kit file must be a JSON object, got " + describe_json_value(json),
              "Start from {\"format\": \"factoria.kit/1\", \"mode\": \"frames\", \"sheet\": \"assets/hero.png\", "
              "\"slots\": [], "
              "\"items\": []} (schemas/kit.schema.json).");
        return fail();
    }
    p.unknown_keys(json, "", {"$schema", "format", "doc", "mode", "sheet", "rig", "slots", "items"});

    if (auto it = json.find("format"); it == json.end() || !it->is_string() || it->get<std::string>() != kFormat)
        p.err("/format",
              it == json.end() ? "missing `format`"
                               : "format is " + describe_json_value(*it) + ", expected \"factoria.kit/1\"",
              "Add \"format\": \"factoria.kit/1\" at the top of the file.");
    if (auto it = json.find("doc"); it != json.end()) {
        if (it->is_string())
            kit->doc = it->get<std::string>();
        else
            p.err("/doc", "`doc` is " + describe_json_value(*it) + ", expected a string",
                  "Write a sentence about the kit.");
    }

    // mode
    bool modeOk = false;
    if (auto it = json.find("mode"); it == json.end())
        p.err("/mode", "missing `mode`",
              "Add \"mode\": \"frames\" (items are sprite sheets) or \"mode\": \"rig\" (items are pictures of bones).");
    else if (!it->is_string())
        p.err("/mode", "`mode` is " + describe_json_value(*it) + ", expected \"frames\" or \"rig\"",
              "Use \"frames\" or \"rig\".");
    else {
        const std::string m = it->get<std::string>();
        if (m == "frames")
            kit->mode = KitMode::Frames, modeOk = true;
        else if (m == "rig")
            kit->mode = KitMode::Rig, modeOk = true;
        else {
            const std::vector<std::string> modes{"frames", "rig"};
            p.err("/mode", "unknown mode \"" + m + "\"", did_you_mean(m, modes));
        }
    }
    if (modeOk) {
        if (kit->mode == KitMode::Frames) {
            kit->sheet = p.get_string(json, "", "sheet", true,
                                      "Name the base sprite sheet picture (the one with the grid and the clips in "
                                      "assets.json): \"sheet\": \"assets/hero.png\".");
            if (json.contains("rig"))
                p.err("/rig", "`rig` belongs to mode \"rig\"",
                      "Remove `rig`, or set \"mode\": \"rig\" and remove `sheet`.");
        } else {
            kit->rig = p.get_string(json, "", "rig", true,
                                    "Name the rig prefab made by rig2d.create: \"rig\": \"prefabs/hero.prefab.json\".");
            if (json.contains("sheet"))
                p.err("/sheet", "`sheet` belongs to mode \"frames\"",
                      "Remove `sheet`, or set \"mode\": \"frames\" and remove `rig`.");
        }
    }

    // slots
    std::map<std::string, std::size_t> slotAt;
    if (auto it = json.find("slots"); it == json.end() || !it->is_array() || it->empty())
        p.err("/slots",
              it == json.end() ? "missing `slots`"
                               : "`slots` must be a non-empty array, got " + describe_json_value(*it),
              "Add the layers of the character: {\"id\": \"body\", \"order\": 0, \"required\": true}.");
    else {
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& s = (*it)[i];
            const std::string ptr = "/slots/" + std::to_string(i);
            if (!s.is_object()) {
                p.err(ptr, "a slot must be an object, got " + describe_json_value(s),
                      "Write {\"id\": \"hair\", \"order\": 3}.");
                continue;
            }
            p.unknown_keys(s, ptr, {"id", "doc", "order", "required", "default"});
            KitSlot slot;
            slot.id = p.get_string(s, ptr, "id", true, "Name the slot: \"id\": \"hair\".");
            if (!slot.id.empty() && !valid_id(slot.id)) {
                p.err(ptr + "/id",
                      "slot id \"" + slot.id + "\" has characters other than letters, digits, '_', '-' and '.'",
                      "Use a short name such as \"hair\" or \"left_hand\".");
                slot.id.clear();
            }
            if (!slot.id.empty()) {
                if (auto dup = slotAt.find(slot.id); dup != slotAt.end())
                    p.err(ptr + "/id",
                          "slot id \"" + slot.id + "\" is already used by /slots/" + std::to_string(dup->second),
                          "Give every slot its own id.");
                else
                    slotAt[slot.id] = i;
            }
            if (auto d = s.find("doc"); d != s.end() && d->is_string()) slot.doc = d->get<std::string>();
            slot.order = static_cast<int>(i);
            if (auto o = s.find("order"); o != s.end()) {
                if (!o->is_number_integer() || o->get<std::int64_t>() < -100000 || o->get<std::int64_t>() > 100000)
                    p.err(ptr + "/order",
                          "`order` is " + describe_json_value(*o) + ", expected an integer from -100000 to 100000",
                          "Lower numbers are drawn first (behind): body 0, legs 1, top 2, hair 3, hat 4.");
                else
                    slot.order = static_cast<int>(o->get<std::int64_t>());
            }
            if (auto r = s.find("required"); r != s.end()) {
                if (!r->is_boolean())
                    p.err(ptr + "/required", "`required` is " + describe_json_value(*r) + ", expected true or false",
                          "Use true or false.");
                else
                    slot.required = r->get<bool>();
            }
            if (auto d = s.find("default"); d != s.end()) {
                if (!d->is_string())
                    p.err(ptr + "/default", "`default` is " + describe_json_value(*d) + ", expected an item id",
                          "Name an item of this slot.");
                else
                    slot.defaultItem = d->get<std::string>();
                if (!slot.required && !slot.defaultItem.empty())
                    p.err(ptr + "/default", "slot \"" + slot.id + "\" has a `default` but is not required",
                          "`default` is the item a REQUIRED slot takes when the appearance names none: add "
                          "\"required\": true, or remove `default`.");
            }
            kit->slots.push_back(std::move(slot));
        }
    }
    std::vector<std::string> slotIds;
    for (const KitSlot& s : kit->slots)
        if (!s.id.empty()) slotIds.push_back(s.id);

    // items
    std::map<std::string, std::size_t> itemAt;
    std::map<std::string, std::size_t> itemSlot;  // item id -> index in kit->slots
    if (auto it = json.find("items"); it == json.end() || !it->is_array() || it->empty())
        p.err("/items",
              it == json.end() ? "missing `items`"
                               : "`items` must be a non-empty array, got " + describe_json_value(*it),
              "Add the pieces: {\"id\": \"hair_short\", \"slot\": \"hair\", \"sheet\": \"assets/hair_short.png\"}.");
    else {
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& e = (*it)[i];
            const std::string ptr = "/items/" + std::to_string(i);
            if (!e.is_object()) {
                p.err(ptr, "an item must be an object, got " + describe_json_value(e),
                      "Write {\"id\": \"hair_short\", \"slot\": \"hair\", ...}.");
                continue;
            }
            p.unknown_keys(e, ptr, {"id", "doc", "slot", "sheet", "parts", "ramps", "hides"});
            KitItem item;
            item.id = p.get_string(e, ptr, "id", true, "Name the item: \"id\": \"hair_short\".");
            if (!item.id.empty() && !valid_id(item.id)) {
                p.err(ptr + "/id",
                      "item id \"" + item.id + "\" has characters other than letters, digits, '_', '-' and '.'",
                      "Use a short name such as \"hair_short\".");
                item.id.clear();
            }
            if (!item.id.empty()) {
                if (auto dup = itemAt.find(item.id); dup != itemAt.end())
                    p.err(ptr + "/id",
                          "item id \"" + item.id + "\" is already used by /items/" + std::to_string(dup->second),
                          "Give every item its own id (it can be reused in no other slot).");
                else
                    itemAt[item.id] = i;
            }
            if (auto d = e.find("doc"); d != e.end() && d->is_string()) item.doc = d->get<std::string>();
            const std::string label = item.id.empty() ? "the item at " + ptr : "item \"" + item.id + "\"";

            item.slot = p.get_string(e, ptr, "slot", true, "Name the slot the item fills: \"slot\": \"hair\".");
            if (!item.slot.empty()) {
                if (!slotAt.count(item.slot)) {
                    p.err(ptr + "/slot", label + " is in slot \"" + item.slot + "\", which the kit does not declare",
                          slotIds.empty() ? "Declare it in `slots` first." : did_you_mean(item.slot, slotIds));
                } else if (!item.id.empty())
                    itemSlot[item.id] = slotAt[item.slot];
            }

            if (modeOk && kit->mode == KitMode::Frames) {
                item.sheet = p.get_string(e, ptr, "sheet", true,
                                          "Name the item's sprite sheet: same grid and clips as the kit's base sheet.");
                if (e.contains("parts"))
                    p.err(ptr + "/parts", "`parts` belongs to a kit of mode \"rig\"",
                          "Give this item a `sheet`, or set the kit's mode to \"rig\".");
            } else if (modeOk) {
                if (auto pt = e.find("parts"); pt == e.end() || !pt->is_object() || pt->empty())
                    p.err(ptr + "/parts",
                          pt == e.end() ? "missing `parts`"
                                        : "`parts` must be a non-empty object, got " + describe_json_value(*pt),
                          "Map the bones the item draws to pictures: {\"head\": \"assets/helmet_head.png\"}.");
                else
                    for (auto b = pt->begin(); b != pt->end(); ++b) {
                        if (!b->is_string() || b->get<std::string>().empty())
                            p.err(ptr + "/parts/" + esc(b.key()),
                                  "the picture of bone \"" + b.key() + "\" is " + describe_json_value(*b) +
                                      ", expected a path",
                                  "Write the project-relative path of a picture: \"assets/helmet_head.png\".");
                        else
                            item.parts[b.key()] = b->get<std::string>();
                    }
                if (e.contains("sheet"))
                    p.err(ptr + "/sheet", "`sheet` belongs to a kit of mode \"frames\"",
                          "Give this item `parts` (bone -> picture), or set the kit's mode to \"frames\".");
            }

            if (auto r = e.find("ramps"); r != e.end()) {
                if (!r->is_object())
                    p.err(ptr + "/ramps",
                          "`ramps` is " + describe_json_value(*r) + ", expected an object of name -> list of colours",
                          "Write {\"brown\": [\"#2b1a10\", \"#6b4423\", \"#a8743a\"]}.");
                else
                    for (auto b = r->begin(); b != r->end(); ++b) {
                        const std::string rp = ptr + "/ramps/" + esc(b.key());
                        if (!valid_id(b.key())) {
                            p.err(rp,
                                  "ramp name \"" + b.key() +
                                      "\" has characters other than letters, digits, '_', '-' and '.'",
                                  "Use a short name such as \"brown\".");
                            continue;
                        }
                        if (!b->is_array() || b->empty() || b->size() > 64) {
                            p.err(rp, "a ramp is a list of 1 to 64 colours, got " + describe_json_value(*b),
                                  "Write [\"#2b1a10\", \"#6b4423\", \"#a8743a\"], dark to light.");
                            continue;
                        }
                        KitRamp ramp;
                        ramp.name = b.key();
                        for (std::size_t c = 0; c < b->size(); ++c) {
                            std::array<std::uint8_t, 3> rgb{};
                            const Json& cj = (*b)[c];
                            if (!cj.is_string() || !parse_hex(cj.get<std::string>(), rgb)) {
                                p.err(rp + "/" + std::to_string(c),
                                      "colour is " + describe_json_value(cj) + ", expected \"#rrggbb\" (or \"#rgb\")",
                                      "Write the colour as hexadecimal sRGB, for example \"#6b4423\".");
                                continue;
                            }
                            ramp.colors.push_back(rgb);
                            ramp.hex.push_back(std::format("#{:02x}{:02x}{:02x}", rgb[0], rgb[1], rgb[2]));
                        }
                        item.ramps.push_back(std::move(ramp));
                    }
            }

            if (auto h = e.find("hides"); h != e.end()) {
                if (!h->is_array())
                    p.err(ptr + "/hides", "`hides` is " + describe_json_value(*h) + ", expected a list of slot ids",
                          "Write \"hides\": [\"hair\"].");
                else
                    for (std::size_t k = 0; k < h->size(); ++k) {
                        const Json& hj = (*h)[k];
                        const std::string hp = ptr + "/hides/" + std::to_string(k);
                        if (!hj.is_string()) {
                            p.err(hp, "expected a slot id, got " + describe_json_value(hj),
                                  "Write the id of a slot: \"hair\".");
                            continue;
                        }
                        const std::string target = hj.get<std::string>();
                        if (!slotAt.count(target))
                            p.err(hp, "hides slot \"" + target + "\", which the kit does not declare",
                                  slotIds.empty() ? "Declare it in `slots` first." : did_you_mean(target, slotIds));
                        else if (target == item.slot)
                            p.err(hp, label + " hides its own slot \"" + target + "\"",
                                  "Remove it: an item hides OTHER slots.");
                        else if (std::find(item.hides.begin(), item.hides.end(), target) != item.hides.end())
                            p.err(hp, "slot \"" + target + "\" is listed twice", "Remove the repeated entry.");
                        else
                            item.hides.push_back(target);
                    }
            }
            kit->items.push_back(std::move(item));
        }
    }

    // each slot: required slots need items, `default` must be one of them
    for (std::size_t i = 0; i < kit->slots.size(); ++i) {
        const KitSlot& s = kit->slots[i];
        if (s.id.empty()) continue;
        const std::string ptr = "/slots/" + std::to_string(i);
        const auto mine = kit->items_of(s.id);
        if (s.required && mine.empty())
            p.err(ptr, "slot \"" + s.id + "\" is required but no item is in it",
                  "Add an item with \"slot\": \"" + s.id +
                      "\" to `items`, or make the slot optional (\"required\": false).");
        if (!s.defaultItem.empty()) {
            std::vector<std::string> ids;
            for (const KitItem* it : mine) ids.push_back(it->id);
            if (std::find(ids.begin(), ids.end(), s.defaultItem) == ids.end())
                p.err(ptr + "/default",
                      "default item \"" + s.defaultItem + "\" is not an item of slot \"" + s.id + "\"",
                      ids.empty() ? "Add that item to `items` first." : did_you_mean(s.defaultItem, ids));
        }
    }

    if (!p.issues.empty()) return fail();
    return std::shared_ptr<const KitDoc>(kit);
}

// ---------------------------------------------------------------------------------------------------- loading ----

namespace {
std::mutex g_kitMutex;
struct KitCacheEntry {
    std::int64_t mtime = -1;
    std::int64_t size = -1;
    std::shared_ptr<const KitDoc> doc;
};
std::map<std::string, KitCacheEntry>& kit_cache() {
    static std::map<std::string, KitCacheEntry> c;
    return c;
}
}  // namespace

void clear_kit_cache() {
    std::lock_guard lock(g_kitMutex);
    kit_cache().clear();
}

Result<std::shared_ptr<const KitDoc>> load_kit(std::string_view pathView, std::vector<KitIssue>* issues) {
    const std::string path(pathView);
    const std::int64_t mtime = fs::modified_time(path);
    const std::int64_t size = fs::file_size(path);
    {
        std::lock_guard lock(g_kitMutex);
        auto it = kit_cache().find(path);
        if (it != kit_cache().end() && it->second.mtime == mtime && it->second.size == size) return it->second.doc;
    }
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the kit: " + text.error().message,
                          text.error().hint.empty() ? "Kits are *.kit.json files (docs/animation/ANIMATION_KITS.md)."
                                                    : text.error().hint);
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    auto parsed = parse_kit(*json, path, issues);
    if (!parsed) return parsed.error();
    auto doc = std::make_shared<KitDoc>(**parsed);
    doc->mtime = mtime;
    doc->size = size;
    std::shared_ptr<const KitDoc> shared = doc;
    std::lock_guard lock(g_kitMutex);
    kit_cache()[path] = KitCacheEntry{mtime, size, shared};
    return shared;
}

// -------------------------------------------------------------------------------------------------- the rules ----

namespace {

const KitRamp* find_ramp(const KitItem& item, std::string_view name) {
    for (const KitRamp& r : item.ramps)
        if (r.name == name) return &r;
    return nullptr;
}

// The slots that stay hidden when each slot of `chosen` (slot -> item) wears its item. The fixed point of "hidden = covered by a
// VISIBLE item's `hides`": a slot nobody chosen covers is visible; a slot covered by a visible item is hidden; a slot whose coverers are
// all hidden is visible. What is left is a cycle of items that hide each other (and the slots they cover): it is settled by priority.
// Among the slots of a cycle that nothing outside the cycle covers (the "top" of the chain, not a slot it hides), the one with the
// highest `order` stays visible and the rest follows from it; an equal `order` goes to the slot that comes first in `slots` (the file
// order). A slot that is only covered by a cycle is never chosen as the winner: it follows its coverers. The result depends only on the
// kit and on `chosen`, never on the order of a map (the deductions below are monotone, so the order they are made in does not matter).
// The winner stays visible even when another item that ends up visible covers it (an odd cycle has no consistent answer). No floats.
std::set<std::string> hidden_slots(const KitDoc& doc, const std::map<std::string, std::string>& chosen) {
    enum class State { Unknown, Visible, Hidden };
    std::map<std::string, State> state;
    std::map<std::string, std::vector<std::string>> coveredBy;  // slot -> the chosen slots whose item hides it
    for (const auto& [slot, item] : chosen) {
        state[slot] = State::Unknown;
        const KitItem* it = doc.find_item(item);
        if (!it) continue;
        for (const std::string& h : it->hides) coveredBy[h].push_back(slot);
    }
    std::vector<const KitSlot*> priority;  // best first
    for (const KitSlot& s : doc.slots)
        if (chosen.count(s.id)) priority.push_back(&s);
    std::stable_sort(priority.begin(), priority.end(),
                     [](const KitSlot* a, const KitSlot* b) { return a->order > b->order; });
    for (;;) {
        bool changed = false;
        for (auto& [slot, st] : state) {
            if (st != State::Unknown) continue;
            bool allHidden = true, anyVisible = false;
            for (const std::string& c : coveredBy[slot]) {
                const State cs = state.count(c) ? state[c] : State::Hidden;
                if (cs == State::Visible) anyVisible = true;
                if (cs != State::Hidden) allHidden = false;
            }
            if (anyVisible)
                st = State::Hidden, changed = true;
            else if (allHidden)
                st = State::Visible, changed = true;  // nobody that shows covers it (also: nobody covers it)
        }
        if (changed) continue;
        // The slots still unknown: cycles and what they cover. `covers[u]` lists the unknown slots that u hides.
        std::vector<std::string> unknown;
        std::map<std::string, std::size_t> index;
        for (const auto& [slot, st] : state)
            if (st == State::Unknown) {
                index[slot] = unknown.size();
                unknown.push_back(slot);
            }
        if (unknown.empty()) break;
        const std::size_t n = unknown.size();
        std::vector<std::vector<std::size_t>> covers(n);
        for (std::size_t v = 0; v < n; ++v)
            for (const std::string& c : coveredBy[unknown[v]]) {
                const auto u = index.find(c);
                if (u != index.end()) covers[u->second].push_back(v);
            }
        // reach[u][v]: u hides v, directly or through other unknown slots.
        std::vector<std::vector<char>> reach(n, std::vector<char>(n, 0));
        for (std::size_t from = 0; from < n; ++from) {
            std::vector<std::size_t> todo = covers[from];
            while (!todo.empty()) {
                const std::size_t v = todo.back();
                todo.pop_back();
                if (reach[from][v]) continue;
                reach[from][v] = 1;
                todo.insert(todo.end(), covers[v].begin(), covers[v].end());
            }
        }
        // A candidate is in a cycle that nothing else reaches into: whoever reaches it, it reaches back.
        auto candidate = [&](std::size_t v) {
            for (std::size_t u = 0; u < n; ++u)
                if (u != v && reach[u][v] && !reach[v][u]) return false;
            return true;
        };
        const KitSlot* pick = nullptr;
        for (const KitSlot* s : priority) {
            const auto at = index.find(s->id);
            if (at != index.end() && candidate(at->second)) {
                pick = s;
                break;
            }
        }
        if (!pick) break;  // cannot happen (a chain of unknown slots always starts in a cycle); never loop
        state[pick->id] = State::Visible;  // a cycle: its best member wins
    }
    std::set<std::string> hidden;
    for (const auto& [slot, st] : state)
        if (st == State::Hidden) hidden.insert(slot);
    return hidden;
}

}  // namespace

std::array<std::uint8_t, 4> kit_ramp_color(const KitRamp& ramp, std::array<std::uint8_t, 4> rgba) {
    if (rgba[3] == 0 || ramp.colors.empty()) return rgba;
    const float rgb[3] = {rgba[0] / 255.0f, rgba[1] / 255.0f, rgba[2] / 255.0f};
    const float lightness = std::clamp(oklab_from_srgb(rgb)[0], 0.0f, 1.0f);
    const int last = static_cast<int>(ramp.colors.size()) - 1;
    const int index = std::clamp(static_cast<int>(std::floor(lightness * static_cast<float>(last) + 0.5f)), 0, last);
    const auto& c = ramp.colors[static_cast<std::size_t>(index)];
    return {c[0], c[1], c[2], rgba[3]};
}

KitResolved kit_resolve(const KitDoc& doc, const KitAppearance& appearance) {
    KitResolved out;
    std::vector<std::string> slotIds;
    for (const KitSlot& s : doc.slots) slotIds.push_back(s.id);
    std::map<std::string, std::string> chosen;  // slot -> item
    for (const auto& [slot, item] : appearance.items) {
        if (item.empty()) continue;
        if (!doc.find_slot(slot)) {
            out.problems.push_back("appearance slot \"" + slot + "\" is not a slot of the kit. " +
                                   did_you_mean(slot, slotIds));
            continue;
        }
        const KitItem* it = doc.find_item(item);
        if (!it) {
            std::vector<std::string> ids;
            for (const KitItem* i : doc.items_of(slot)) ids.push_back(i->id);
            out.problems.push_back("item \"" + item + "\" of slot \"" + slot + "\" is not an item of the kit. " +
                                   did_you_mean(item, ids));
            continue;
        }
        if (it->slot != slot) {
            out.problems.push_back("item \"" + item + "\" belongs to slot \"" + it->slot + "\", not \"" + slot +
                                   "\". Put it in slot \"" + it->slot + "\" or pick an item of \"" + slot + "\".");
            continue;
        }
        chosen[slot] = item;
    }
    for (const KitSlot& s : doc.slots) {
        if (!s.required || chosen.count(s.id)) continue;
        if (!s.defaultItem.empty() && doc.find_item(s.defaultItem)) {
            chosen[s.id] = s.defaultItem;
            continue;
        }
        const auto mine = doc.items_of(s.id);
        if (!mine.empty()) chosen[s.id] = mine.front()->id;
    }

    const std::set<std::string> hidden = hidden_slots(doc, chosen);
    for (const KitSlot& s : doc.slots)
        if (chosen.count(s.id) && hidden.count(s.id)) out.hidden.push_back(s.id);

    // The layers: ascending `order`, then file order.
    std::vector<const KitSlot*> drawOrder;
    for (const KitSlot& s : doc.slots) drawOrder.push_back(&s);
    std::stable_sort(drawOrder.begin(), drawOrder.end(),
                     [](const KitSlot* a, const KitSlot* b) { return a->order < b->order; });
    for (const KitSlot* s : drawOrder) {
        auto c = chosen.find(s->id);
        if (c == chosen.end() || hidden.count(s->id)) continue;
        out.layers.push_back(KitLayer{s->id, c->second, ""});
    }

    // The ramps are looked at on their own: a slot that does not exist, is empty or hidden, or an item without that ramp.
    for (const auto& [slot, ramp] : appearance.ramps) {
        if (ramp.empty()) continue;
        if (!doc.find_slot(slot)) {
            out.problems.push_back("ramp \"" + ramp + "\" is for slot \"" + slot + "\", which the kit does not have. " +
                                   did_you_mean(slot, slotIds));
            continue;
        }
        auto c = chosen.find(slot);
        if (c == chosen.end()) {
            out.problems.push_back("ramp \"" + ramp + "\" is for slot \"" + slot +
                                   "\", which has no item. Put an item in the slot or remove the ramp.");
            continue;
        }
        if (hidden.count(slot)) {
            out.problems.push_back("ramp \"" + ramp + "\" is for slot \"" + slot +
                                   "\", which is hidden by another item. Remove the ramp or the item that hides it.");
            continue;
        }
        const KitItem& item = *doc.find_item(c->second);
        if (!find_ramp(item, ramp)) {
            std::vector<std::string> names;
            for (const KitRamp& k : item.ramps) names.push_back(k.name);
            out.problems.push_back("item \"" + item.id + "\" has no ramp \"" + ramp + "\". " +
                                   (names.empty() ? std::string("It offers no ramps.") : did_you_mean(ramp, names)));
            continue;
        }
        for (KitLayer& l : out.layers)
            if (l.slot == slot) l.ramp = ramp;
    }

    // Rig kits: the picture of each bone, per visible layer, in drawing order.
    for (const KitLayer& l : out.layers)
        for (const auto& [bone, image] : doc.find_item(l.item)->parts)
            out.bones[bone].push_back(KitBoneLayer{l.slot, l.item, image});
    return out;
}

KitAppearance kit_random(const KitDoc& doc, std::uint64_t seed) {
    KitAppearance a;
    a.seed = seed;
    Rng rng(seed);
    for (const KitSlot& s : doc.slots) {  // the draws follow the file order, whatever the rest decides
        const auto mine = doc.items_of(s.id);
        if (mine.empty()) continue;
        if (!s.required && !rng.chance(0.5f)) continue;
        const KitItem* item = mine[static_cast<std::size_t>(rng.range_int(0, static_cast<int>(mine.size()) - 1))];
        a.items[s.id] = item->id;
        if (!item->ramps.empty())
            a.ramps[s.id] =
                item->ramps[static_cast<std::size_t>(rng.range_int(0, static_cast<int>(item->ramps.size()) - 1))].name;
    }
    for (const std::string& slot : hidden_slots(doc, a.items)) {
        a.items.erase(slot);
        a.ramps.erase(slot);
    }
    return a;
}

}  // namespace fa
