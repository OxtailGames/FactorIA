#include "cell_edit.h"
#include "editor_strings.h"

#include <algorithm>
#include <cmath>
#include <limits>
#include <set>

#include "fa/core/fs.h"
#include "fa/scene/components.h"
#include "fa/scene/components_world.h"
#include "fa/toolui/text.h"

namespace fa::editor {

using toolui::operator""_k;
namespace {

constexpr const char* kSceneFormat = "factoria.scene/1";
constexpr const char* kWorldSuffix = ".world.json";

std::uint64_t fnv1a(const std::string& s) {
    std::uint64_t h = 1469598103934665603ULL;
    for (unsigned char c : s) {
        h ^= c;
        h *= 1099511628211ULL;
    }
    return h;
}

std::int32_t to_i32(std::int64_t v) {
    return std::int32_t(std::clamp<std::int64_t>(v, std::numeric_limits<std::int32_t>::min(),
                                                 std::numeric_limits<std::int32_t>::max()));
}

bool ends_with(const std::string& s, const std::string& suffix) {
    return s.size() >= suffix.size() && s.compare(s.size() - suffix.size(), suffix.size(), suffix) == 0;
}

}  // namespace

// ------------------------------------------------------------------------------------------------ the index
void CellEdit::refresh(World& world, bool force) {
    std::string path;
    world.each<StreamedWorld>([&](Entity, StreamedWorld& s) {
        if (path.empty() && !s.world.empty()) path = s.world;
    });
    if (!force && path == triedPath_) return;
    // Cells are loaded from the index that is in use: it changes only when none is loaded.
    if (!slots_.empty() && path != indexPath_) return;
    triedPath_ = path;
    hasIndex_ = false;
    error_ = {};
    index_ = WorldIndex{};
    indexPath_ = path;
    indexDirty_ = false;
    if (path.empty()) return;
    WorldIndexOptions opts;
    opts.checkFiles = false;
    auto loaded = load_world_index(path, opts);
    if (!loaded.ok()) {
        error_ = with_hint(loaded.error().message, loaded.error().hint);
        return;
    }
    index_ = loaded.value();
    hasIndex_ = true;
}

void CellEdit::reset() {
    slots_.clear();
    hasIndex_ = false;
    indexPath_.clear();
    triedPath_.clear();
    error_ = {};
    warnings_ = {};
    index_ = WorldIndex{};
    pending_ = false;
    suspended_ = false;
    indexDirty_ = false;
    touched_.clear();
    sweepLeft_ = 0;
}

const WorldCell* CellEdit::find_cell(const Key& k) const { return index_.find(k.i, k.j); }

std::string CellEdit::new_cell_path(const Key& k) const {
    std::string base = indexPath_;
    if (ends_with(base, kWorldSuffix))
        base.resize(base.size() - std::string(kWorldSuffix).size());
    else if (ends_with(base, ".json"))
        base.resize(base.size() - 5);
    return base + "_cells/" + std::to_string(k.i) + "_" + std::to_string(k.j) + ".scene.json";
}

void CellEdit::plane_of(const DVec3& p, double& a, double& b) const {
    a = p.x;
    b = index_.dimension == WorldDimension::D3 ? p.z : p.y;
}

// ------------------------------------------------------------------------------------------------ serialization
Json CellEdit::entities_json(World& world, Entity root, PrefabSave mode) {
    cache_.forget_world();
    const PoseRest pose = collect_pose_rest(world);
    EntityJsonOptions eo;
    eo.skipSpawned = true;
    eo.prefabs = mode;
    eo.prefabCache = &cache_;
    if (!pose.empty()) eo.poseRest = &pose;
    Json list = Json::array();
    for (Entity c : world.children(root)) {
        if (world.info(c).scriptSpawned) continue;
        list.push_back(entity_to_json(world, c, eo));
    }
    return list;
}

std::uint64_t CellEdit::fingerprint(World& world, Entity root) {
    return fnv1a(entities_json(world, root, PrefabSave::Keep).dump());
}

Entity CellEdit::make_root(World& world, const Key& k) {
    // The same shape the streamer makes (engine/runtime world_streamer.cpp, do_apply): the root at the ABSOLUTE (0, 0, 0).
    const Entity root = world.create("cell " + key_text(k), "cell_" + std::to_string(k.i) + "_" + std::to_string(k.j));
    world.info(root).streamedCell = true;
    if (Transform* t = world.get<Transform>(root)) t->position = world.to_local(DVec3{0.0, 0.0, 0.0});
    return root;
}

// Makes the root of cell `k` and loads `entities` under it.
bool CellEdit::place(World& world, const Key& k, Slot& slot, const Json& entities, toolui::Text* error) {
    const Entity root = make_root(world, k);
    Json doc = Json::object({{"format", kSceneFormat}, {"entities", entities}});
    SceneLoadOptions opts;
    opts.additive = true;
    opts.parent = root;
    opts.streamedCell = true;
    const LoadReport report = load_scene(world, doc, slot.scene, opts);
    std::string errors, warns;
    for (const LoadMessage& m : report.messages) {
        std::string& to = m.severity == LoadMessage::Severity::Error ? errors : warns;
        if (!to.empty()) to += "\n";
        to += m.to_string();
    }
    if (!report.ok()) {
        world.destroy(root);
        if (error)
            *error = toolui::Text("editor.cell_edit.say.cellDoesNotLoad"_k,
                                  Json{{"k", key_text(k)}, {"scene", slot.scene}, {"errors", errors}});
        return false;
    }
    if (!warns.empty())
        warnings_ = toolui::Text("editor.cell_edit.say.cellWarns"_k, Json{{"k", key_text(k)}, {"warns", warns}});
    slot.root = root;
    return true;
}

// ------------------------------------------------------------------------------------------------ loading
bool CellEdit::load(World& world, std::int32_t i, std::int32_t j, toolui::Text* error) {
    auto fail = [&](const toolui::Text& m) {
        if (error) *error = m;
        return false;
    };
    const Key k{i, j};
    if (suspended_) return fail(toolui::Text("editor.cell_edit.say.stopTheGameBeforeLoadingCells"_k));
    if (!hasIndex_)
        return fail(error_.empty()
                        ? toolui::Text("editor.cell_edit.say.noStreamedWorldNamesAnIndex"_k)
                        : toolui::Text("editor.cell_edit.say.noStreamedWorldBecause"_k, Json{{"why", error_}}));
    if (slots_.count(k)) return true;
    if (slots_.size() >= std::size_t(kMaxLoaded))
        return fail(toolui::Text("editor.cell_edit.say.alreadyCellsLoaded"_k, Json{{"count", kMaxLoaded}}));
    const WorldCell* cell = find_cell(k);
    if (!cell)
        return fail(
            toolui::Text("editor.cell_edit.say.theIndexHasNoCell"_k, Json{{"path", indexPath_}, {"k", key_text(k)}}));
    auto text = fs::read_text(cell->scene);
    if (!text.ok())
        return fail(toolui::Text("editor.cell_edit.say.cannotReadCell"_k,
                                 Json{{"k", key_text(k)}, {"scene", cell->scene}, {"why", text.error().message}}));
    auto parsed = parse_json(text.value(), cell->scene);
    if (!parsed.ok()) return fail(toolui::literal_text(parsed.error().message));
    Json doc = parsed.value();
    if (!doc.is_object())
        return fail(toolui::Text("editor.cell_edit.say.isNotASceneFile"_k, Json{{"scene", cell->scene}}));
    Json entities = doc.contains("entities") && doc["entities"].is_array() ? doc["entities"] : Json::array();
    Slot slot;
    slot.scene = cell->scene;
    slot.top = doc;
    slot.top.erase("entities");
    warnings_ = {};
    toolui::Text err;
    if (!place(world, k, slot, entities, &err)) return fail(err);
    slot.baseline = slot.current = fingerprint(world, slot.root);
    slot.unchecked = false;
    slots_[k] = std::move(slot);
    return true;
}

bool CellEdit::load_around(World& world, double a, double b, double radius, int maxCells, int* loaded, int* left,
                           toolui::Text* error) {
    if (loaded) *loaded = 0;
    if (left) *left = 0;
    if (suspended_) {
        if (error) *error = toolui::Text("editor.cell_edit.say.stopTheGameBeforeLoadingCells"_k);
        return false;
    }
    if (!hasIndex_) {
        if (error) *error = toolui::Text("editor.cell_edit.say.thisSceneHasNoStreamedWorld"_k);
        return false;
    }
    struct Cand {
        double d;
        std::int32_t i, j;
    };
    std::vector<Cand> cands;
    for (const WorldCell& c : index_.cells) {
        if (slots_.count({c.i, c.j})) continue;
        const double d = index_.distance_to(c, a, b);
        if (d <= radius) cands.push_back({d, c.i, c.j});
    }
    std::sort(cands.begin(), cands.end(), [](const Cand& x, const Cand& y) {
        if (x.d != y.d) return x.d < y.d;
        return x.j != y.j ? x.j < y.j : x.i < y.i;
    });
    const std::size_t room = slots_.size() >= std::size_t(kMaxLoaded) ? 0 : std::size_t(kMaxLoaded) - slots_.size();
    const std::size_t take = std::min({cands.size(), std::size_t(std::clamp(maxCells, 0, kMaxAround)), room});
    bool ok = true;
    int n = 0;
    for (std::size_t c = 0; c < take; ++c) {
        toolui::Text err;
        if (load(world, cands[c].i, cands[c].j, &err)) {
            ++n;
        } else if (ok) {
            ok = false;
            if (error) *error = err;
        }
    }
    if (loaded) *loaded = n;
    if (left) *left = int(cands.size() - take);
    return ok;
}

bool CellEdit::unload(World& world, std::int32_t i, std::int32_t j, bool discard, toolui::Text* error) {
    auto it = slots_.find({i, j});
    if (it == slots_.end()) return true;
    const bool dirty = it->second.isNew || it->second.current != it->second.baseline;
    if (dirty && !discard) {
        if (error)
            *error = toolui::Text("editor.cell_edit.say.cellHasUnsavedChangesSaveIt"_k,
                                  Json{{"first", key_text(it->first)}});
        return false;
    }
    if (!suspended_ && !it->second.root.is_null() && world.alive(it->second.root)) world.destroy(it->second.root);
    slots_.erase(it);
    return true;
}

int CellEdit::unload_clean(World& world) {
    std::vector<Key> keys;
    for (const auto& [k, s] : slots_)
        if (!s.isNew && s.current == s.baseline) keys.push_back(k);
    for (const Key& k : keys) unload(world, k.i, k.j, false, nullptr);
    return int(keys.size());
}

Entity CellEdit::root_of(std::int32_t i, std::int32_t j) const {
    auto it = slots_.find({i, j});
    return it == slots_.end() ? Entity{} : it->second.root;
}

// ------------------------------------------------------------------------------------------------ dirty
void CellEdit::note_edit(const World& world) {
    // An edit nobody could attribute: the next update checks every cell, and until then a root that vanishes cannot be judged clean.
    pending_ = true;
    for (auto& [k, s] : slots_)
        if (!s.root.is_null() && world.alive(s.root)) s.unchecked = true;
}

void CellEdit::note_edit(const World& world, Entity e) {
    if (slots_.empty()) return;
    if (e.is_null() || !world.alive(e)) {
        pending_ = true;  // gone: which cell it was in is not known
        return;
    }
    std::int32_t i = 0, j = 0;
    if (cell_of_entity(world, e, i, j)) touched_.insert({i, j});
    sweepLeft_ = slots_.size();  // an entity outside every cell can still have been moved into one
    // The edit may have changed any cell (a reparent), and the sweep reaches them one per update: until a cell's turn comes its
    // `current` is not to be trusted if its root vanishes. A cell root being edited itself (a delete of the root) changes no entity
    // under it, so that cell stays as checked as it was. That is also true when an earlier edit left it unchecked (the flag stays) or
    // named a child of it (that edit set the flag then): the exclusion never clears a flag, it only skips setting one. An edit that
    // moves entities INTO a root names those entities (or nothing at all, which note_edit() below covers), never the root.
    for (auto& [k, s] : slots_)
        if (!s.root.is_null() && s.root != e && world.alive(s.root)) s.unchecked = true;
}

void CellEdit::update(World& world, bool busy) {
    if (suspended_ || busy) return;
    if (!pending_ && touched_.empty() && sweepLeft_ == 0) return;
    const bool all = pending_;
    pending_ = false;
    const std::uint64_t emptyHash = fnv1a(Json::array().dump());
    std::vector<Key> gone;
    for (auto& [k, s] : slots_) {
        if (s.rootGone) {
            s.current = emptyHash;  // nothing to read: the cell is empty until Undo brings its entities back
            // A cell whose file is empty too has nothing a save would change: it is closed like any clean cell (a slot kept for it
            // would never be dirty, never be closed, and Save would say it wrote it empty).
            if (!s.isNew && s.baseline == emptyHash) gone.push_back(k);
            continue;
        }
        if (s.root.is_null() || !world.alive(s.root)) {
            gone.push_back(k);
            continue;
        }
        if (all) {
            s.current = fingerprint(world, s.root);
            s.unchecked = false;
        }
    }
    for (const Key& k : gone) {
        Slot& s = slots_[k];
        const bool emptyFile = !s.isNew && s.baseline == emptyHash;  // its file already holds no entity
        if (s.isNew || (!emptyFile && (s.unchecked || s.current != s.baseline))) {
            // Unsaved changes of a cell whose root was deleted: keep the cell, empty, as unsaved. Save writes it empty, Undo
            // brings the entities back; nothing is dropped silently.
            s.root = Entity{};
            s.rootGone = true;
            s.current = emptyHash;
            warnings_ = toolui::Text("editor.cell_edit.say.theRootEntityOfCellWas"_k, Json{{"k", key_text(k)}});
        } else {
            warnings_ =
                emptyFile
                    ? toolui::Text("editor.cell_edit.say.theRootEntityOfCellWas2Empty"_k, Json{{"k", key_text(k)}})
                    : toolui::Text("editor.cell_edit.say.theRootEntityOfCellWas2"_k, Json{{"k", key_text(k)}});
            slots_.erase(k);
        }
    }
    if (all) {
        touched_.clear();
        sweepLeft_ = 0;
        return;
    }
    for (const Key& k : touched_) {
        auto it = slots_.find(k);
        if (it != slots_.end() && !it->second.rootGone && !it->second.root.is_null() && world.alive(it->second.root)) {
            it->second.current = fingerprint(world, it->second.root);
            it->second.unchecked = false;
        }
    }
    touched_.clear();
    if (sweepLeft_ > 0 && !slots_.empty()) {  // one more cell of the lap
        auto it = slots_.upper_bound(sweepAfter_);
        if (it == slots_.end()) it = slots_.begin();
        sweepAfter_ = it->first;
        if (!it->second.rootGone && !it->second.root.is_null() && world.alive(it->second.root)) {
            it->second.current = fingerprint(world, it->second.root);
            it->second.unchecked = false;
        }
        --sweepLeft_;
    } else {
        sweepLeft_ = 0;
    }
}

bool CellEdit::is_dirty(std::int32_t i, std::int32_t j) const {
    auto it = slots_.find({i, j});
    return it != slots_.end() && (it->second.isNew || it->second.current != it->second.baseline);
}

int CellEdit::dirty_count() const {
    int n = 0;
    for (const auto& [k, s] : slots_)
        if (s.isNew || s.current != s.baseline) ++n;
    return n;
}

bool CellEdit::any_dirty() const { return indexDirty_ || dirty_count() > 0; }

bool CellEdit::cell_of_entity(const World& world, Entity e, std::int32_t& i, std::int32_t& j) const {
    if (slots_.empty()) return false;
    for (Entity cur = e; !cur.is_null() && world.alive(cur); cur = world.parent(cur))
        if (world.info(cur).streamedCell) {
            for (const auto& [k, s] : slots_)
                if (s.root == cur) {
                    i = k.i;
                    j = k.j;
                    return true;
                }
            return false;
        }
    return false;
}

bool CellEdit::destination_of(const World& world, Entity e, std::int32_t& toI, std::int32_t& toJ) const {
    if (!hasIndex_ || slots_.empty() || e.is_null() || !world.alive(e)) return false;
    const Entity parent = world.parent(e);
    if (parent.is_null() || !world.info(parent).streamedCell) return false;
    bool inCell = false;
    for (const auto& [k, s] : slots_)
        if (s.root == parent) inCell = true;
    if (!inCell) return false;
    double a = 0, b = 0;
    plane_of(world.absolute_position(e), a, b);
    std::int64_t ci = 0, cj = 0;
    index_.cell_of(a, b, ci, cj);
    toI = to_i32(ci);
    toJ = to_i32(cj);
    return true;
}

std::vector<CellRow> CellEdit::rows(const World& world, double a, double b, std::size_t maxRows) const {
    std::vector<CellRow> out;
    auto row_of = [&](const WorldCell& c) {
        CellRow r;
        r.i = c.i;
        r.j = c.j;
        r.scene = c.scene;
        r.inIndex = true;
        r.distance = index_.distance_to(c, a, b);
        return r;
    };
    for (const auto& [k, s] : slots_) {
        CellRow r;
        if (const WorldCell* c = find_cell(k)) {
            r = row_of(*c);
        } else {
            r.i = k.i;
            r.j = k.j;
            r.scene = s.scene;
            WorldCell tmp;
            const double a0 = index_.originA + double(k.i) * index_.cellSize;
            const double b0 = index_.originB + double(k.j) * index_.cellSize;
            tmp.boundsMin = Vec3{float(a0), 0.0f, float(b0)};
            tmp.boundsMax = Vec3{float(a0 + index_.cellSize), 0.0f, float(b0 + index_.cellSize)};
            if (index_.dimension == WorldDimension::D2) {
                tmp.boundsMin = Vec3{float(a0), float(b0), 0.0f};
                tmp.boundsMax = Vec3{float(a0 + index_.cellSize), float(b0 + index_.cellSize), 0.0f};
            }
            r.distance = index_.distance_to(tmp, a, b);
        }
        r.loaded = true;
        r.dirty = s.isNew || s.current != s.baseline;
        r.rootGone = s.rootGone;
        r.entities = s.root.is_null() || !world.alive(s.root) ? 0 : std::int64_t(world.children(s.root).size());
        out.push_back(std::move(r));
    }
    // The nearest cells of the index that are not loaded: a partial sort, so a 262144-cell index costs one pass.
    struct Cand {
        double d;
        std::size_t idx;
    };
    std::vector<Cand> cands;
    cands.reserve(index_.cells.size());
    for (std::size_t n = 0; n < index_.cells.size(); ++n) {
        const WorldCell& c = index_.cells[n];
        if (slots_.count({c.i, c.j})) continue;
        cands.push_back({index_.distance_to(c, a, b), n});
    }
    auto less = [&](const Cand& x, const Cand& y) {
        if (x.d != y.d) return x.d < y.d;
        return x.idx < y.idx;  // the index is sorted by (j, i)
    };
    const std::size_t want = maxRows > out.size() ? maxRows - out.size() : 0;
    const std::size_t take = std::min(want, cands.size());
    std::partial_sort(cands.begin(), cands.begin() + std::ptrdiff_t(take), cands.end(), less);
    for (std::size_t n = 0; n < take; ++n) out.push_back(row_of(index_.cells[cands[n].idx]));
    std::sort(out.begin(), out.end(), [](const CellRow& x, const CellRow& y) {
        if (x.distance != y.distance) return x.distance < y.distance;
        return x.j != y.j ? x.j < y.j : x.i < y.i;
    });
    return out;
}

// ------------------------------------------------------------------------------------------------ snapshots
Json CellEdit::capture(World& world) {
    Json out = Json::object();
    if (suspended_) return out;
    for (auto& [k, s] : slots_)
        if (s.rootGone)
            out[key_text(k)] = Json::array();  // deleted root: the cell is empty in the snapshot too
        else if (!s.root.is_null() && world.alive(s.root))
            out[key_text(k)] = entities_json(world, s.root, PrefabSave::Marks);
    return out;
}

void CellEdit::restore(World& world, const Json& snap, const Json& keep) {
    suspended_ = false;
    std::vector<Key> failed;
    for (auto& [k, s] : slots_) {
        const std::string kt = key_text(k);
        Json entities;
        const Json* from = nullptr;
        if (snap.is_object()) {
            auto it = snap.find(kt);
            if (it != snap.end() && it->is_array()) from = &*it;
        }
        if (!from && keep.is_object()) {
            auto it = keep.find(kt);
            if (it != keep.end() && it->is_array()) from = &*it;
        }
        if (from) {
            entities = *from;
        } else {
            auto text = fs::read_text(s.scene);
            auto parsed = text.ok() ? parse_json(text.value(), s.scene) : Result<Json>(text.error());
            if (!parsed.ok() || !parsed.value().is_object()) {
                failed.push_back(k);
                continue;
            }
            const Json& doc = parsed.value();
            entities = doc.contains("entities") && doc["entities"].is_array() ? doc["entities"] : Json::array();
        }
        toolui::Text err;
        s.root = Entity{};
        if (!place(world, k, s, entities, &err)) {
            warnings_ = err;
            failed.push_back(k);
        } else {
            s.rootGone = false;
        }
    }
    for (const Key& k : failed) slots_.erase(k);
    pending_ = true;
}

void CellEdit::reload(World& world) {
    for (auto& [k, s] : slots_) s.isNew = false;
    indexDirty_ = false;
    refresh(world, true);
    if (!hasIndex_) {
        slots_.clear();
        return;
    }
    restore(world, Json(), Json());
    for (auto& [k, s] : slots_) {
        s.baseline = s.current = s.root.is_null() ? 0 : fingerprint(world, s.root);
        s.unchecked = false;
        if (const WorldCell* c = find_cell(k)) s.scene = c->scene;
    }
    pending_ = false;
}

// ------------------------------------------------------------------------------------------------ save
CellSaveReport CellEdit::save(World& world, bool only, std::int32_t onlyI, std::int32_t onlyJ) {
    CellSaveReport rep;
    auto fail = [&](const toolui::Text& m) {
        rep.ok = false;
        rep.error = m;
        return rep;
    };
    if (suspended_) return fail(toolui::Text("editor.cell_edit.say.stopTheGameBeforeSavingCells"_k));
    if (!hasIndex_ || (slots_.empty() && !indexDirty_)) return rep;
    pending_ = true;
    update(world, false);
    const Key onlyKey{onlyI, onlyJ};

    // 1. What moved to another cell (nothing is changed yet).
    struct Move {
        Entity e;
        Key to;
    };
    std::vector<Move> moves;
    std::set<Key> targets, sources;
    for (const auto& [k, s] : slots_) {
        if (only && !(k == onlyKey)) continue;
        if (s.root.is_null()) continue;
        for (Entity c : world.children(s.root)) {
            std::int32_t ti = 0, tj = 0;
            if (!destination_of(world, c, ti, tj)) continue;
            const Key to{ti, tj};
            if (to == k) continue;
            moves.push_back({c, to});
            targets.insert(to);
            sources.insert(k);
        }
    }
    // 2. Which cells are written, and whether every path is allowed, before anything changes.
    std::set<Key> writeSet = targets;
    for (const auto& [k, s] : slots_) {
        if (only && !(k == onlyKey)) continue;
        if (s.isNew || s.current != s.baseline) writeSet.insert(k);
    }
    for (const Key& k : sources) writeSet.insert(k);
    if (writeSet.empty() && !indexDirty_) return rep;
    const toolui::Text nothingSaved = toolui::Text("editor.cell_edit.say.nothingWasSaved"_k);
    auto why_not = [&](const std::string& path) -> toolui::Text {
        auto judged = fs::resolve_for_write(path, fs::WriteRoot::Project, false);
        if (!judged.ok()) return with_hint(judged.error().message, judged.error().hint);
        return {};
    };
    for (const Key& k : writeSet) {
        auto it = slots_.find(k);
        std::string path;
        if (it != slots_.end())
            path = it->second.scene;
        else if (const WorldCell* c = find_cell(k))
            path = c->scene;
        else
            path = new_cell_path(k);
        if (const toolui::Text bad = why_not(path); !bad.empty())
            return fail(two_sentences(toolui::Text("editor.cell_edit.say.cellPathRefused"_k,
                                                   Json{{"k", key_text(k)}, {"path", path}, {"why", bad}}),
                                      nothingSaved));
        if (it == slots_.end() && !find_cell(k) && fs::exists(path))
            return fail(
                toolui::Text("editor.cell_edit.say.cellWouldBeANewFile"_k, Json{{"k", key_text(k)}, {"path", path}}));
    }
    if (const toolui::Text bad = why_not(indexPath_); !bad.empty())
        return fail(two_sentences(
            toolui::Text("editor.cell_edit.say.indexPathRefused"_k, Json{{"path", indexPath_}, {"why", bad}}),
            nothingSaved));

    // The index this save implies must be valid BEFORE anything in memory changes (the cells that are loaded or made, the re-file): a
    // coordinate out of range, too many cells or a bad path fails here and leaves the editor exactly as it was.
    const bool d3 = index_.dimension == WorldDimension::D3;
    auto new_cell = [&](const Key& k, const std::string& scene, bool haveY, double minY, double maxY) {
        WorldCell n;
        n.i = k.i;
        n.j = k.j;
        n.scene = scene;
        const double a0 = index_.originA + double(k.i) * index_.cellSize,
                     b0 = index_.originB + double(k.j) * index_.cellSize;
        if (d3) {
            n.boundsMin = Vec3{float(a0), float(haveY ? minY : 0.0), float(b0)};
            n.boundsMax = Vec3{float(a0 + index_.cellSize), float(haveY ? maxY : 0.0), float(b0 + index_.cellSize)};
        } else {
            n.boundsMin = Vec3{float(a0), float(b0), 0.0f};
            n.boundsMax = Vec3{float(a0 + index_.cellSize), float(b0 + index_.cellSize), 0.0f};
        }
        return n;
    };
    {
        WorldIndex probe = index_;
        bool addsCell = false;
        for (const Key& k : writeSet) {
            if (find_cell(k)) continue;
            auto it = slots_.find(k);
            probe.cells.push_back(new_cell(k, it != slots_.end() ? it->second.scene : new_cell_path(k), false, 0, 0));
            addsCell = true;
        }
        if (addsCell) {
            WorldIndexOptions opts;
            opts.checkFiles = false;
            auto checked = parse_world_index(world_index_to_json(probe), indexPath_, opts);
            if (!checked.ok())
                return fail(toolui::Text("editor.cell_edit.say.theIndexWouldBeInvalid"_k,
                                         Json{{"why", checked.error().message}, {"hint", checked.error().hint}}));
        }
    }

    // 3. The cells that receive entities are loaded (or made).
    std::vector<Key> added;
    for (const Key& t : targets) {
        if (slots_.count(t)) continue;
        if (find_cell(t)) {
            toolui::Text err;
            if (!load(world, t.i, t.j, &err)) {
                for (const Key& a : added) unload(world, a.i, a.j, true, nullptr);
                return fail(two_sentences(err, nothingSaved));
            }
        } else {
            if (slots_.size() >= std::size_t(kMaxLoaded)) {
                for (const Key& a : added) unload(world, a.i, a.j, true, nullptr);
                return fail(toolui::Text("editor.cell_edit.say.tooManyCellsToAdd"_k, Json{{"k", key_text(t)}}));
            }
            Slot s;
            s.scene = new_cell_path(t);
            s.top = Json::object({{"format", kSceneFormat}});
            s.isNew = true;
            s.root = make_root(world, t);
            slots_[t] = std::move(s);
        }
        added.push_back(t);
    }

    // 4. The re-file: the entity keeps its id, its components and its place in the new cell's order (appended).
    for (const Move& m : moves) {
        auto it = slots_.find(m.to);
        if (it == slots_.end() || it->second.root.is_null()) continue;
        world.set_parent(m.e, it->second.root, false);
        ++rep.moved;
    }
    pending_ = true;
    update(world, false);

    // 5. The files' text and the index they imply (validated before the first write).
    std::map<Key, Json> docs;
    WorldIndex next = index_;
    bool indexChange = false;
    for (const Key& k : writeSet) {
        auto it = slots_.find(k);
        if (it == slots_.end() || (it->second.root.is_null() && !it->second.rootGone)) continue;
        Slot& s = it->second;
        Json file = s.top;
        if (!file.is_object()) file = Json::object();
        if (!file.contains("format")) file["format"] = kSceneFormat;
        file["entities"] = s.rootGone ? Json::array() : entities_json(world, s.root, PrefabSave::Keep);
        // The plane rectangle is the cell's own and never changes; the height range is recomputed from the cell's entities (a cell
        // without any keeps the range it has).
        double minY = 0, maxY = 0;
        bool haveY = false;
        if (d3 && !s.rootGone)
            for (Entity c : world.children(s.root)) {
                const double y = world.absolute_position(c).y;
                minY = haveY ? std::min(minY, y) : y;
                maxY = haveY ? std::max(maxY, y) : y;
                haveY = true;
            }
        WorldCell* wc = nullptr;
        for (WorldCell& c : next.cells)
            if (c.i == k.i && c.j == k.j) wc = &c;
        const std::int64_t bytes = std::int64_t(dump_scene_json(file).size());
        if (!wc) {
            WorldCell n = new_cell(k, s.scene, haveY, minY, maxY);
            n.sizeBytes = bytes;
            next.cells.push_back(std::move(n));
            indexChange = true;
        } else {
            if (d3 && haveY && (float(minY) != wc->boundsMin.y || float(maxY) != wc->boundsMax.y)) {
                wc->boundsMin.y = float(minY);
                wc->boundsMax.y = float(maxY);
                indexChange = true;
            }
            // sizeBytes is a hint the index may not list (-1); when it does, it follows the file just written.
            if (wc->sizeBytes >= 0 && wc->sizeBytes != bytes) {
                wc->sizeBytes = bytes;
                indexChange = true;
            }
        }
        docs[k] = std::move(file);
    }
    std::sort(next.cells.begin(), next.cells.end(),
              [](const WorldCell& x, const WorldCell& y) { return x.j != y.j ? x.j < y.j : x.i < y.i; });
    const bool writeIndex = indexChange || indexDirty_;
    std::string diskIndexError;  // set when the index on disk could not be read at this save
    if (writeIndex) {
        // The index on disk may have changed since it was read (world.bake_cell_hlods writes each cell's "hlod"): its HLOD entries are
        // kept, never overwritten by this copy. A file that cannot be read now leaves the copy as it is, and the report says so.
        WorldIndexOptions opts;
        opts.checkFiles = false;
        if (auto onDisk = load_world_index(indexPath_, opts); onDisk.ok()) {
            for (WorldCell& c : next.cells)
                if (const WorldCell* d = onDisk.value().find(c.i, c.j)) {
                    c.hlod = d->hlod;
                    c.hlodMaxDistance = d->hlodMaxDistance;
                }
        } else {
            diskIndexError = onDisk.error().message;
        }
        auto checked = parse_world_index(world_index_to_json(next), indexPath_, opts);
        if (!checked.ok())
            return fail(toolui::Text("editor.cell_edit.say.theIndexWouldBeInvalidNothingWritten"_k,
                                     Json{{"why", checked.error().message}, {"hint", checked.error().hint}}));
    }

    // 6. Writes: the cells that receive entities first, so a failure in between leaves an entity twice, never lost.
    std::vector<Key> order(targets.begin(), targets.end());
    for (const Key& k : writeSet)
        if (!targets.count(k)) order.push_back(k);
    for (const Key& k : order) {
        auto d = docs.find(k);
        if (d == docs.end()) continue;
        Slot& s = slots_[k];
        auto w = save_scene_json_file(s.scene, d->second);
        if (!w.ok()) {
            if (writeIndex) {
                index_ = next;
                indexDirty_ = true;  // the next Save writes it
            }
            return fail(toolui::Text(
                "editor.cell_edit.say.cannotWriteCell"_k,
                Json{{"k", key_text(k)}, {"scene", s.scene}, {"why", with_hint(w.error().message, w.error().hint)}}));
        }
        s.baseline = s.current;
        s.isNew = false;
        rep.written.push_back(s.scene);
    }
    for (auto it = slots_.begin(); it != slots_.end();) {
        if (it->second.rootGone && it->second.current == it->second.baseline && !it->second.isNew) {
            rep.notes.push_back(toolui::Text("editor.cell_edit.say.cellWasWrittenEmptyItsRoot"_k,
                                             Json{{"first", key_text(it->first)}}));
            it = slots_.erase(it);
        } else {
            ++it;
        }
    }
    if (writeIndex) {
        index_ = next;
        auto w = fs::write_text(indexPath_, dump_json(world_index_to_json(next)));
        if (!w.ok()) {
            indexDirty_ = true;
            return fail(toolui::Text("editor.cell_edit.say.theCellsWereWrittenButNot"_k,
                                     Json{{"path", indexPath_}, {"why", w.error().message}}));
        }
        indexDirty_ = false;
        rep.indexWritten = true;
        if (!diskIndexError.empty())
            rep.notes.push_back(toolui::Text("editor.cell_edit.say.theIndexCouldNotBeRead"_k,
                                             Json{{"indexPath", indexPath_}, {"diskIndexError", diskIndexError}}));
    }
    return rep;
}

}  // namespace fa::editor
