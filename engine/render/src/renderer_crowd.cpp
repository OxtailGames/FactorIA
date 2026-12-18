#include "renderer_crowd.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <format>
#include <limits>
#include <numeric>
#include <utility>
#include <unordered_set>

#include "color_space.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "render_scene.h"

namespace fa::render {

namespace {

constexpr const char* kSlotName[3] = {"idle", "walk", "run"};
// The clip a slot plays when Crowd.clips does not name one: the nearest in speed first.
constexpr int kFallback[3][2] = {{1, 2}, {2, 0}, {1, 0}};
// Frames a Crowd whose model or clips failed waits before it reads them again (the file may have been fixed).
constexpr std::uint64_t kRetryFrames = 64;

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }

float wrap01(float phase) {
    if (!std::isfinite(phase)) return 0.0f;
    return phase - std::floor(phase);
}

bool looks_like_path(const std::string& s) {
    return s.find('/') != std::string::npos || s.find('.') != std::string::npos;
}

}  // namespace

void CrowdRenderer::warn_once(const std::string& key, const std::string& message) {
    if (warned_.insert(key).second) FA_WARN("render", "{}", message);
}

void CrowdRenderer::clear() {
    models_.clear();
    live_.clear();
    warned_.clear();
    clips_.clear();
    // The scratch of gather() goes too: a world with no Crowd keeps none of its memory.
    std::vector<CrowdInstance>().swap(records_);
    std::vector<Slot>().swap(slots_);
    std::vector<std::pair<float, std::uint32_t>>().swap(order_);
    std::vector<std::uint32_t>().swap(kept_);
    std::vector<CrowdInstance>().swap(next_);
    std::vector<CrowdInstance>().swap(bakedRecs_);
    std::vector<FullAgent>().swap(full_);
    std::vector<MeshItem>().swap(agents_);
    std::vector<MeshItem>().swap(cards_);
    std::vector<ImpostorInstance>().swap(instances_);
    std::vector<Slot*>().swap(withCards_);
}

void CrowdRenderer::end_frame(std::uint64_t serial) {
    for (auto it = live_.begin(); it != live_.end();) {
        if (it->second.used + kCrowdLiveKeepFrames < serial)
            it = live_.erase(it);
        else
            ++it;
    }
    // A baked clip that only the cache holds (its Crowd is gone, and the frames that showed it have expired) goes now, not at the next resolve.
    clips_.drop_unused();
}

// Reads the model and the clips of one Crowd: the skeleton, the three clips (baked at kBakeDefaultFps under the texel budget, and as live clips
// for the Full tier). Runs again when Crowd.model, Crowd.clips or the budget change, when an asset was reloaded or the import limits changed; a
// failure is said once and tried again after kRetryFrames frames.
CrowdRenderer::Model& CrowdRenderer::resolve(const View& view, Entity crowd, const Crowd& comp, const std::string& id) {
    Model& m = models_[std::uint64_t(crowd.bits())];
    const std::uint64_t assetsGen = view.assets ? view.assets->reload_generation() : 0;
    const std::uint64_t limitsGen = view.world->import_limits_generation();
    if (m.id != 0 && m.modelPath == comp.model && m.clipsJson == comp.clips && m.bakeTexels == view.bakeTexels &&
        m.assetsGeneration == assetsGen && m.limitsGeneration == limitsGen && (m.ok || view.serial < m.retryAt))
        return m;
    m = Model{};
    m.id = nextModelId_++;
    m.modelPath = comp.model;
    m.clipsJson = comp.clips;
    m.bakeTexels = view.bakeTexels;
    m.assetsGeneration = assetsGen;
    m.limitsGeneration = limitsGen;
    m.retryAt = view.serial + kRetryFrames;
    clips_.drop_unused();
    const std::string where = std::format("Crowd on '{}'", id);
    const auto fail = [&](const std::string& what, const std::string& hint) {
        m.ok = false;
        m.baked.clear();
        m.live = {};
        // Built only when something failed (once per Crowd and set of inputs), never on the frames that find the model resolved.
        warn_once(std::format("{}|{}\n{}\n{}", crowd.bits(), comp.model, comp.clips.dump(), view.bakeTexels),
                  std::format("{}: {} Its agents are not drawn until it is fixed. Hint: {}", where, what, hint));
    };
    if (comp.model.empty()) {
        fail("Crowd.model is empty.", "set it to the project path of a skinned glTF (a character with a skeleton).");
        return m;
    }
    auto skeleton = load_skeleton(comp.model, view.world->import_limits());
    if (!skeleton) {
        fail(std::format("Crowd.model '{}' cannot be read: {}", comp.model, skeleton.error().message),
             skeleton.error().hint.empty() ? "check the path and that the file is a skinned .glb or .gltf."
                                           : skeleton.error().hint);
        return m;
    }
    m.skeleton = *skeleton;
    if (m.skeleton->nodes.empty() || m.skeleton->skins.empty()) {
        fail(std::format("Crowd.model '{}' has no skin, so there is nothing to animate.", comp.model),
             "use a skinned character, or a model with a Mesh that has a skeleton.");
        return m;
    }
    std::string names[3];
    const char* from[3] = {kSlotName[0], kSlotName[1],
                           kSlotName[2]};  // the Crowd.clips key each name was written under
    if (comp.clips.is_object()) {
        for (int s = 0; s < 3; ++s) {
            const auto it = comp.clips.find(kSlotName[s]);
            if (it != comp.clips.end() && it->is_string()) names[s] = it->get<std::string>();
        }
    }
    {
        std::string filled[3] = {names[0], names[1],
                                 names[2]};  // a slot is filled from what the user wrote, never from another fill
        for (int s = 0; s < 3; ++s) {
            for (int k = 0; names[s].empty() && k < 2; ++k) {
                names[s] = filled[kFallback[s][k]];
                if (!names[s].empty()) from[s] = kSlotName[kFallback[s][k]];
            }
        }
    }
    if (names[0].empty()) {
        const std::vector<std::string> have = m.skeleton->clip_names();
        std::string list;
        for (std::size_t i = 0; i < have.size() && i < 8; ++i) list += (i ? ", " : "") + have[i];
        fail("Crowd.clips names no clip.", std::format("set {{\"idle\": \"<clip>\", \"walk\": \"<clip>\", \"run\": "
                                                       "\"<clip>\"}} (at least one) to clip names of the model{}.",
                                                       list.empty() ? "" : std::format(" ({})", list)));
        return m;
    }
    m.baked.resize(3);
    for (int s = 0; s < 3; ++s) {
        // A slot that names what an earlier slot named shares its clips.
        bool shared = false;
        for (int p = 0; p < s && !shared; ++p) {
            if (names[p] == names[s]) {
                m.baked[std::size_t(s)] = m.baked[std::size_t(p)];
                m.live[std::size_t(s)] = m.live[std::size_t(p)];
                shared = true;
            }
        }
        if (shared) continue;
        const int index = m.skeleton->find_clip(names[s]);
        if (index >= 0 || !looks_like_path(names[s])) {
            auto baked = clips_.get(m.skeleton, names[s], kBakeDefaultFps, true, view.bakeTexels);
            if (!baked) {
                fail(std::format("Crowd.clips.{} '{}': {}", from[s], names[s], baked.error().message),
                     baked.error().hint);
                return m;
            }
            // The budget is shared by every baked clip of the cache: a hit made under a larger budget is checked against the total held now.
            if (view.bakeTexels != 0 && clips_.texels() > view.bakeTexels) {
                fail(std::format("Crowd.clips.{} '{}': the baked clips of the crowds hold {} texels, over the budget "
                                 "of {} texels "
                                 "(QualityLimits.bakedAnimationTexels, 16 bytes each, shared by every baked clip).",
                                 from[s], names[s], clips_.texels(), view.bakeTexels),
                     "Bake at a lower fps, use models with fewer joints or fewer clips, or raise the budget.");
                return m;
            }
            m.baked[std::size_t(s)] = *baked;
            if (index >= 0)  // the clip lives in the skeleton, which the model keeps alive
                m.live[std::size_t(s)] =
                    std::shared_ptr<const AnimClip>(m.skeleton, &m.skeleton->clips[std::size_t(index)]);
        } else {  // the path of a 3D clip file (.anim.json)
            auto loaded = load_anim3d(names[s]);
            if (!loaded) {
                fail(std::format("Crowd.clips.{} '{}': {}", from[s], names[s], loaded.error().message),
                     loaded.error().hint.empty() ? "name a clip of the model or a .anim.json file."
                                                 : loaded.error().hint);
                return m;
            }
            const Anim3DBinding binding = bind_anim3d(**loaded, *m.skeleton);
            auto clip = std::make_shared<AnimClip>(anim3d_to_anim_clip(**loaded, binding, *m.skeleton, names[s]));
            auto baked = bake_clip(*m.skeleton, *clip, kBakeDefaultFps, true, view.bakeTexels);
            if (!baked) {
                fail(std::format("Crowd.clips.{} '{}': {}", from[s], names[s], baked.error().message),
                     baked.error().hint);
                return m;
            }
            m.baked[std::size_t(s)] = *baked;
            m.live[std::size_t(s)] = std::move(clip);
        }
    }
    m.ok = true;
    return m;
}

// The proxy Animator that holds the pose of clip `slot` of `model` at `time` seconds (made now, or found: the agents of every camera of the frame
// that stand at the same time share it).
const Animator* CrowdRenderer::live_proxy(const View& view, Model& model, int slot, float time) {
    const LiveKey key{model.id, slot, std::bit_cast<std::uint32_t>(time)};
    auto [it, fresh] = live_.try_emplace(key);
    LiveEntry& e = it->second;
    if (fresh) {
        e.animator = std::make_unique<Animator>();
        e.animator->rt.skeleton = model.skeleton;
        Pose pose = rest_pose(*model.skeleton);
        sample_clip(*model.skeleton, *model.live[std::size_t(slot)], time, pose);
        animator_apply_pose(*e.animator, pose);
    }
    e.used = view.serial;
    return e.animator.get();
}

CrowdCounts CrowdRenderer::gather(const View& v, std::vector<MeshItem>& meshes, std::vector<char>& meshBlended) {
    CrowdCounts counts;
    if (!v.world) return counts;
    World& world = *v.world;
    std::vector<Entity> crowds = world.entities_with<Crowd>();
    const bool anyInjected = v.injected && !v.injected->empty();
    if (crowds.empty() && !anyInjected) {
        if (!models_.empty()) {
            models_.clear();
            clips_.drop_unused();  // the baked clips nobody holds any more
        }
        return counts;
    }
    std::vector<Slot>& slots = slots_;
    // The slots hold shared clips and copies of items: they go when the gather ends, so a removed Crowd's baked clips can be freed.
    struct Done {
        CrowdRenderer& self;
        ~Done() {
            self.slots_.clear();
            self.withCards_.clear();
            self.agents_.clear();
            self.cards_.clear();
        }
    } done{*this};
    slots.clear();
    slots.reserve(crowds.size() + (anyInjected ? v.injected->size() : 0));
    // Sorted by the entity's bits, one slot per entity (an injected Crowd replaces the component of the same entity); the pointers into the
    // vector stay valid because nothing is added after this block.
    const auto slot_find = [&slots](std::uint64_t bits) -> Slot* {
        const auto it = std::lower_bound(slots.begin(), slots.end(), bits, [](const Slot& s, std::uint64_t b) {
            return std::uint64_t(s.crowd.bits()) < b;
        });
        return it != slots.end() && std::uint64_t(it->crowd.bits()) == bits ? &*it : nullptr;
    };
    for (Entity e : crowds) {
        Slot& s = slots.emplace_back();
        s.crowd = e;
        s.comp = world.get<Crowd>(e);
    }
    if (anyInjected) {
        for (const InjectedCrowd& c : *v.injected) {
            Slot& s = slots.emplace_back();
            s.crowd = c.crowd;
            s.comp = nullptr;
            Model& m = models_[std::uint64_t(c.crowd.bits())];
            m = Model{};
            m.id = ~std::uint64_t(0) - c.crowd.bits();  // never a live-proxy key of a resolved model
            m.ok = true;
            m.baked = c.clips;
        }
    }
    // One slot per entity: of equal entities the last stays (an injected Crowd replaces the component of the same entity).
    std::stable_sort(slots.begin(), slots.end(),
                     [](const Slot& a, const Slot& b) { return a.crowd.bits() < b.crowd.bits(); });
    {
        std::size_t out = 0;
        for (std::size_t i = 0; i < slots.size(); ++i) {
            if (i + 1 < slots.size() && slots[i + 1].crowd.bits() == slots[i].crowd.bits()) continue;
            if (out != i) slots[out] = std::move(slots[i]);
            ++out;
        }
        slots.resize(out);
    }
    // A Crowd that is gone (the entity was destroyed, or the component removed) keeps neither its skeleton nor its baked clips.
    {
        bool pruned = false;
        for (auto it = models_.begin(); it != models_.end();) {
            if (!slot_find(it->first)) {
                it = models_.erase(it);
                pruned = true;
            } else {
                ++it;
            }
        }
        if (pruned) clips_.drop_unused();
    }
    // The model of each Crowd is the item of its entity's MeshRenderer; every item of those entities leaves the frame (the entity is a place to
    // stand, not a character), in one pass over the items.
    {
        std::size_t out = 0;
        for (std::size_t i = 0; i < meshes.size(); ++i) {
            Slot* owner = slot_find(std::uint64_t(meshes[i].entity.bits()));
            if (owner && !meshes[i].entity.is_null()) {
                Slot& s = *owner;
                if (!s.hasProto && meshes[i].mesh && meshes[i].mr) {
                    s.proto = meshes[i];
                    s.hasProto = true;
                }
                continue;
            }
            if (out != i) {
                meshes[out] = std::move(meshes[i]);
                meshBlended[out] = meshBlended[i];
            }
            ++out;
        }
        meshes.resize(out);
        meshBlended.resize(out);
    }
    records_.clear();
    if (!crowds.empty()) collect_crowd_instances(world, records_);
    if (v.injectedRecords) records_.insert(records_.end(), v.injectedRecords->begin(), v.injectedRecords->end());
    if (records_.empty()) return counts;

    // QualityLimits::maxCrowdAgents: the agents nearest the camera stay (ties by their place in the list, so the cut never depends on a hash or a
    // thread), the others are not drawn.
    if (v.maxAgents > 0 && std::int64_t(records_.size()) > v.maxAgents) {
        std::vector<std::pair<float, std::uint32_t>>& order = order_;
        order.resize(records_.size());
        for (std::size_t i = 0; i < records_.size(); ++i) {
            const Vec3 d = records_[i].position - v.camera;
            const float d2 = dot(d, d);
            order[i] = {std::isfinite(d2) ? d2 : std::numeric_limits<float>::max(), std::uint32_t(i)};
        }
        const std::size_t keep = std::size_t(v.maxAgents);
        std::nth_element(order.begin(), order.begin() + std::ptrdiff_t(keep), order.end());
        order.resize(keep);
        std::vector<std::uint32_t>& kept = kept_;
        kept.clear();
        kept.reserve(keep);
        for (const auto& o : order) kept.push_back(o.second);
        std::sort(kept.begin(), kept.end());
        std::vector<CrowdInstance>& next = next_;
        next.clear();
        next.reserve(keep);
        for (std::uint32_t i : kept) next.push_back(records_[i]);
        counts.dropped += int(records_.size() - keep);
        records_.swap(next);
    }

    const auto slot_of = [&](Entity crowd) -> Slot* {
        Slot* found = slot_find(std::uint64_t(crowd.bits()));
        if (!found) return nullptr;
        Slot& s = *found;
        if (s.model) return s.usable ? &s : nullptr;
        const std::string id = world.id_of(crowd);
        if (s.comp) {
            s.model = &resolve(v, crowd, *s.comp, id);
        } else {
            const auto m = models_.find(std::uint64_t(crowd.bits()));
            s.model = m == models_.end() ? nullptr : &m->second;
        }
        if (!s.model || !s.model->ok) return nullptr;
        if (!s.hasProto) {
            // The entity has a MeshRenderer, but its item is not in this camera's list (Camera.hideTags / showTags, the scope, a mesh that is still
            // loading): this camera does not draw the Crowd, which is nothing to warn about, and its agents are not "dropped".
            if (world.get<MeshRenderer>(crowd)) {
                if (!v.cameraDraws || v.cameraDraws(crowd)) {
                    // This camera would draw the entity, yet its MeshRenderer gave no item: not the camera's filter, so no camera draws the agents.
                    warn_once(std::format("noitem|{}", crowd.bits()),
                              std::format("Crowd on '{}': its MeshRenderer gives nothing to draw the agents with, so "
                                          "they are not drawn. Hint: check MeshRenderer.mesh (the same model as "
                                          "Crowd.model) and that the entity is enabled.",
                                          id));
                    return nullptr;
                }
                s.hidden = true;
                return nullptr;
            }
            warn_once(std::format("proto|{}", crowd.bits()),
                      std::format("Crowd on '{}' has no MeshRenderer to draw its agents with. Its agents are not "
                                  "drawn. Hint: add a MeshRenderer "
                                  "to the entity with mesh = Crowd.model (its mesh, material and flags are the "
                                  "agents'; the entity itself is "
                                  "not drawn).",
                                  id));
            return nullptr;
        }
        if (s.comp && s.proto.mr->mesh != s.comp->model)
            warn_once(
                std::format("mesh|{}", crowd.bits()),
                std::format(
                    "Crowd on '{}': its MeshRenderer.mesh is '{}' but Crowd.model is '{}'. The agents are drawn with "
                    "the "
                    "MeshRenderer's mesh and skinned by the skeleton of Crowd.model. Hint: set both to the same model.",
                    id, s.proto.mr->mesh, s.comp->model));
        s.scale = finite_or(crowd_proto_scale(s.proto.model), 1.0f);
        s.bm.proto = s.proto;
        s.bm.clips = s.model->baked;
        s.usable = true;
        return &s;
    };
    const auto impostor_ready = [&](Slot& s) {
        if (s.impostor == 0) {
            s.impostor = 2;
            if (s.comp && !s.comp->impostor.empty() && v.impostors && v.impostorDraws && v.device && v.assets &&
                v.impostors->resolve(*v.device, *v.assets, v.serial, s.comp->impostor, s.crowd, "Crowd.impostor",
                                     "The far agents are drawn as baked agents instead.", "or clear Crowd.impostor.",
                                     s.use))
                s.impostor = 1;
        }
        return s.impostor == 1;
    };

    // The tier of every agent, after what this frame can do: no atlas for a far agent -> baked; no live clip, outside the view or past the nearest
    // kCrowdMaxFull -> baked.
    std::vector<CrowdInstance>& bakedRecs = bakedRecs_;
    bakedRecs.clear();
    std::vector<FullAgent>& full = full_;
    full.clear();
    bakedRecs.reserve(records_.size());
    for (std::uint32_t i = 0; i < records_.size(); ++i) {
        CrowdInstance r = records_[i];
        if (r.tier >= std::uint8_t(CrowdTier::Culled)) continue;
        Slot* s = slot_of(r.crowd);
        if (!s) {
            const Slot* owner = slot_find(std::uint64_t(r.crowd.bits()));
            if (!owner || !owner->hidden) ++counts.dropped;
            continue;
        }
        if (!std::isfinite(r.position.x) || !std::isfinite(r.position.y) || !std::isfinite(r.position.z)) {
            ++counts.dropped;
            continue;
        }
        if (r.tier == std::uint8_t(CrowdTier::Impostor)) {
            if (impostor_ready(*s)) {
                s->cards.push_back(r);
                continue;
            }
            r.tier = std::uint8_t(CrowdTier::Baked);
        }
        if (r.tier == std::uint8_t(CrowdTier::Full)) {
            const std::size_t slotIndex = std::min<std::size_t>(r.clipIndex, 2);
            if (s->model->skeleton && s->model->live[slotIndex] &&
                box_in_frustum(v.viewProj, v.z01, s->proto.bmin, s->proto.bmax,
                               crowd_agent_matrix(r.position, r.yaw, s->scale))) {
                const Vec3 d = r.position - v.camera;
                full.push_back({dot(d, d), i});
                continue;
            }
            r.tier = std::uint8_t(CrowdTier::Baked);
        }
        bakedRecs.push_back(r);
    }
    // Past kCrowdMaxFull the farther ones of the Full tier are drawn baked.
    if (full.size() > std::size_t(kCrowdMaxFull)) {
        const auto nearer = [](const FullAgent& a, const FullAgent& b) {
            return a.d2 != b.d2 ? a.d2 < b.d2 : a.at < b.at;
        };
        std::nth_element(full.begin(), full.begin() + kCrowdMaxFull, full.end(), nearer);
        for (std::size_t k = std::size_t(kCrowdMaxFull); k < full.size(); ++k) {
            CrowdInstance r = records_[full[k].at];
            r.tier = std::uint8_t(CrowdTier::Baked);
            bakedRecs.push_back(r);
        }
        full.resize(std::size_t(kCrowdMaxFull));
    }
    std::sort(full.begin(), full.end(), [](const FullAgent& a, const FullAgent& b) { return a.at < b.at; });

    std::vector<MeshItem>& agents = agents_;
    agents.clear();
    // Baked: one palette per (clip, frame), shared.
    if (!bakedRecs.empty() && v.frames) {
        BakedView bv;
        bv.camera = v.camera;
        bv.viewProj = v.viewProj;
        bv.z01 = v.z01;
        bv.linear = v.linear;
        bv.serial = v.serial;
        const BakedCounts bc = append_baked_instances(agents, bv, *v.frames, bakedRecs.data(), bakedRecs.size(),
                                                      [&](Entity crowd) -> const BakedModel* {
                                                          Slot* found = slot_find(std::uint64_t(crowd.bits()));
                                                          return !found || !found->usable ? nullptr : &found->bm;
                                                      });
        counts.baked += bc.drawn;
        counts.dropped += bc.skipped;
        counts.bakedFrames = bc.frames;
    }
    // Full: a pose of its own, sampled at the agent's phase, and the pose a step before for the motion vectors.
    for (const FullAgent& f : full) {
        const CrowdInstance& r = records_[f.at];
        Slot& s = *slot_of(r.crowd);
        const int slotIndex = int(std::min<std::size_t>(r.clipIndex, 2));
        const AnimClip& clip = *s.model->live[std::size_t(slotIndex)];
        const float duration = std::max(clip.duration, 0.0f);
        const float time = wrap01(r.clipTime) * duration;
        float before = time;
        if (std::isfinite(v.dt) && v.dt > 0.0f && duration > 0.0f) {
            before = time - v.dt;
            if (before < 0.0f) before += duration * std::ceil(-before / duration);
            before = std::min(before, duration);
        }
        MeshItem item = s.proto;
        item.model = crowd_agent_matrix(r.position, r.yaw, s.scale);
        item.tint = crowd_agent_tint(s.proto.tint, r.tint, v.linear);
        item.entity = kNullEntity;
        item.baked =
            true;  // no entity of its own: the history of its palette is `prevAnim`, not the renderer's per-entity one
        item.anim = live_proxy(v, *s.model, slotIndex, time);
        item.prevAnim = before == time ? item.anim : live_proxy(v, *s.model, slotIndex, before);
        item.skinLayout = skin_layout_key(item.anim);
        item.dist = length(r.position - v.camera);
        item.visible = true;
        if (r.hasPrev) {
            item.prevModel = crowd_agent_matrix(r.prevPosition, r.prevYaw, s.scale);
            item.hasPrevModel = true;
        }
        agents.push_back(std::move(item));
        ++counts.full;
    }
    // Impostors: a card per agent, the frame floor(phase * frames) of the atlas.
    std::vector<ImpostorInstance>& instances = instances_;
    std::vector<MeshItem>& cards = cards_;
    cards.clear();
    const ImpostorCamera cam{v.camera, v.right, v.up, v.linear};
    // The slots in the order of their entities, so the cards are in a fixed order whatever the hash table does.
    std::vector<Slot*>& withCards = withCards_;
    withCards.clear();
    for (Slot& s : slots)
        if (!s.cards.empty()) withCards.push_back(&s);  // the slots are already in the order of their entities
    for (Slot* s : withCards) {
        instances.clear();
        const int frames = std::max(s->use.atlas->frames, 1);
        for (const CrowdInstance& r : s->cards) {
            ImpostorInstance ii;
            ii.position = r.position;
            ii.yawDeg = finite_or(r.yaw, 0.0f) * (180.0f / 3.14159265358979f);
            ii.scale = s->scale;
            const float f = std::min(std::floor(wrap01(r.clipTime) * float(frames)), float(frames - 1));
            ii.frame = {f, f, 0.0f};
            instances.push_back(ii);
        }
        const std::size_t first = cards.size();
        v.impostors->append_cards(cards, s->proto, *v.impostorDraws, s->use, cam, instances.data(), instances.size());
        for (std::size_t k = 0; first + k < cards.size() && k < s->cards.size(); ++k) {
            MeshItem& c = cards[first + k];
            const CrowdInstance& r = s->cards[k];
            c.tint = crowd_agent_tint(s->proto.tint, r.tint, v.linear);
            // The shader reads the tint of a card from the last float of its instance data (impostor.glsl fa_id2.w), as mesh instances carry it
            // in the 4th row of their matrix (render_internal.h).
            c.terrainNode[11] = float(kInstTintWhite - pack_instance_tint(c.tint));
            c.entity = kNullEntity;
            c.dist = length(r.position - v.camera);
            c.visible = box_in_frustum(v.viewProj, v.z01, c.bmin, c.bmax, Mat4::identity());
            ++counts.impostors;
        }
    }
    const std::size_t cardsFrom = agents.size();
    for (MeshItem& c : cards) agents.push_back(std::move(c));

    meshes.reserve(meshes.size() + agents.size());
    meshBlended.reserve(meshBlended.size() + agents.size());
    for (std::size_t i = 0; i < agents.size(); ++i) {
        MeshItem& a = agents[i];
        const bool isCard = i >= cardsFrom;
        const bool isBlended = !isCard && a.mr && a.mesh && mesh_is_blended(*a.mr, *a.mesh, a.material);
        a.crowd = true;
        meshes.push_back(std::move(a));
        meshBlended.push_back(isBlended ? 1 : 0);
    }
    return counts;
}

}  // namespace fa::render
