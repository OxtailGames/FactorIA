#include "render_scene.h"
#include "renderer_gpu_scene.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <functional>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/scene/wind.h"
#include "fa/scene/retro3d.h"
#include "fa/scene/shells.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/world_canvas.h"
#include "fa/scene/xr_interaction.h"
#include "color_space.h"
#include "morph.h"
#include "render_jobs.h"

namespace fa::render {

bool entity_active_in_scope(const World& w, Entity scopeRoot, Entity e) {
    if (scopeRoot == kNullEntity) return w.active_in_hierarchy(e) && !w.pending_destroy(e);
    if (!w.alive(e) || w.pending_destroy(e)) return false;
    for (Entity x = e; x != kNullEntity; x = w.parent(x)) {
        if (x == scopeRoot) return true;  // reached the subject: what is above it does not matter
        if (!w.info(x).active) return false;
    }
    return false;  // not part of the subject
}

void mesh_cull_bounds(const MeshAsset& mesh, const Animator* animator, Vec3& bmin, Vec3& bmax, const Animator*& anim,
                      const MorphWeights* morphW, bool* morphed) {
    bmin = mesh.bmin;
    bmax = mesh.bmax;
    anim = nullptr;
    // A skinned model with a computed pose is drawn deformed by the Animator's palette (before its first fixed step the
    // palette is empty and the model shows in bind pose).
    if (animator && !animator->palette.empty())
        for (const SubMesh& p : mesh.parts)
            if (p.skinVb.id) anim = animator;
    // A part with morph targets on the GPU is drawn blended when some weight is not 0 (its own defaults when the entity has no
    // MorphWeights).
    bool morph = false;
    if (morphed) {
        for (const SubMesh& p : mesh.parts) {
            float sum = 0.0f;
            if (p.morphView.id && p.morph && p.morphTargets > 0 &&
                morph_weight_sum(morphW, mesh.morphNames, *p.morph, p.morphTargets, sum))
                morph = true;
        }
        *morphed = morph;
    }
    if (!anim && !morph) return;
    bool first = true;  // the box of every deformed part, joined with the rest
    for (const SubMesh& p : mesh.parts) {
        Vec3 lo = p.bmin, hi = p.bmax;
        float sum = 0.0f;
        if (morph && p.morphView.id && p.morph && p.morphTargets > 0 &&
            morph_weight_sum(morphW, mesh.morphNames, *p.morph, p.morphTargets, sum)) {
            // Each vertex moves by at most sum(|w|) * the longest delta; capped so a huge weight keeps a finite box.
            const float grow = std::min(sum * p.morphMaxDelta, 1.0e6f);
            lo = lo - Vec3{grow, grow, grow};
            hi = hi + Vec3{grow, grow, grow};
        }
        if (anim && p.skinVb.id) skinned_bounds(palette_of(*animator, p.skin), lo, hi, lo, hi);
        bmin = first ? lo : min(bmin, lo);
        bmax = first ? hi : max(bmax, hi);
        first = false;
    }
}

bool mesh_is_transmissive(const MeshRenderer& mr, const MeshAsset& mesh, const MaterialAsset* material) {
    // An unlit mesh transmits nothing (fill_fs zeroes it): no copy of the picture, no glass culling.
    if (mr.unlit || (material && (material->full || material->lighting == "unlit"))) return false;
    if (std::isfinite(mr.transmission) && mr.transmission > 0.0f) return true;
    for (const SubMesh& p : mesh.parts)
        if (p.layers.transmission > 0.0f) return true;
    return false;
}

PartTransmission resolve_part_transmission(const MeshRenderer& mr, const SubMesh& part, bool linear) {
    auto num = [](float v, float fallback) { return std::isfinite(v) ? v : fallback; };
    static const MeshRenderer defaults;
    const MaterialLayers& g = part.layers;
    auto pick = [&](float m, float def, float fromModel) { return (num(m, def) != def) ? num(m, def) : fromModel; };
    PartTransmission t;
    t.ior = std::clamp(pick(mr.ior, 1.5f, g.ior), 1.0f, 3.0f);
    t.transmission = std::clamp(pick(mr.transmission, defaults.transmission, g.transmission), 0.0f, 1.0f);
    t.thickness = std::clamp(pick(mr.thickness, defaults.thickness, g.thickness), 0.0f, 1000.0f);
    t.attenuationDistance =
        std::clamp(pick(mr.attenuationDistance, defaults.attenuationDistance, g.attenuationDistance), 0.0f, 100000.0f);
    const Color ac = to_scene(mr.attenuationColor, linear);
    const bool mrAtt = mr.attenuationColor.r < 1.0f || mr.attenuationColor.g < 1.0f || mr.attenuationColor.b < 1.0f;
    t.attenuationColor[0] = std::clamp(mrAtt ? ac.r : g.attenuationColor[0], 0.0f, 1.0f);
    t.attenuationColor[1] = std::clamp(mrAtt ? ac.g : g.attenuationColor[1], 0.0f, 1.0f);
    t.attenuationColor[2] = std::clamp(mrAtt ? ac.b : g.attenuationColor[2], 0.0f, 1.0f);
    return t;
}

bool mesh_is_blended(const MeshRenderer& mr, const MeshAsset& mesh, const MaterialAsset* material) {
    if (mesh_is_transmissive(mr, mesh, material)) return true;
    // The alphaMode of a material decides (blend = drawn far to near with the blended meshes; opaque and clip are not),
    // whatever Color.a or the glTF material say.
    if (material) return material->alphaMode == "blend";
    bool anyBlend = mr.color.a < 0.999f;
    for (const SubMesh& p : mesh.parts) anyBlend = anyBlend || p.blended;
    return anyBlend;
}

MaterialHashCache::Entry* MaterialHashCache::touch(Entity e) {
    const auto [it, fresh] = entries_.try_emplace(e.bits());
    Entry& en = it->second;
    if (fresh || en.seen != frame_) ++touched_;  // distinct entries: asking twice for one must not hide a stale one
    en.seen = frame_;
    return &en;
}

namespace {
bool left_out(const std::vector<std::string>* names, const std::string& key) {
    return names && std::binary_search(names->begin(), names->end(), key);
}
// Do `kept` (a copy made without the left-out names; null = none) and `now` hold the same values, left-out names aside?
// No allocation.
bool same_without(const Json& kept, const Json& now, const std::vector<std::string>* leftOut) {
    if (!leftOut || leftOut->empty() || !now.is_object()) return kept == now;
    std::size_t count = 0;
    for (auto it = now.begin(); it != now.end(); ++it) {
        if (left_out(leftOut, it.key())) continue;
        ++count;
        if (!kept.is_object()) return false;
        auto k = kept.find(it.key());
        if (k == kept.end() || !(*k == it.value())) return false;
    }
    return count == 0 ? kept.is_null() : kept.is_object() && kept.size() == count;
}
}  // namespace

void MaterialHashCache::refresh(Entry& entry, const Json* params, const Json* colors,
                                const std::vector<std::string>* leftOut, std::size_t leftOutKey) {
    auto one = [&](Json& kept, std::size_t& hash, const Json* now, const std::vector<std::string>* out, bool stale) {
        if (!now) {
            kept = Json();
            hash = 0;
            return;
        }
        if (!stale && same_without(kept, *now, out))
            return;  // the same value as when the hash was made: nothing to compute
        if (out && !out->empty() && now->is_object()) {
            Json filtered = Json::object();
            for (auto it = now->begin(); it != now->end(); ++it)
                if (!left_out(out, it.key())) filtered[it.key()] = it.value();
            kept = filtered.empty() ? Json() : std::move(filtered);
        } else {
            kept = *now;
        }
        hash = kept.is_null() ? 0 : std::hash<std::string>{}(kept.dump());
        computed_.fetch_add(1, std::memory_order_relaxed);
    };
    const bool stale = entry.leftOutKey != leftOutKey;
    entry.leftOutKey = leftOutKey;
    one(entry.params, entry.paramsHash, params, leftOut, stale);
    one(entry.colors, entry.colorsHash, colors, nullptr, false);
}

void MaterialHashCache::end_frame() {
    if (entries_.size() > touched_) std::erase_if(entries_, [&](const auto& kv) { return kv.second.seen != frame_; });
}

void MaterialHashCache::hashes(Entity e, const Json* params, const Json* colors, std::size_t& paramsHash,
                               std::size_t& colorsHash, const MaterialAsset* material) {
    Entry* en = touch(e);
    // As RenderScene::build does: the instanced params of the entity's material are not part of the params hash.
    refresh(*en, params, colors,
            params && material && !material->instancedNames.empty() ? &material->instancedNames : nullptr,
            params && material ? material->instancedKey : 0);
    paramsHash = en->paramsHash;
    colorsHash = en->colorsHash;
}

namespace {
// LightProbeGroups are read at the sample point snapped to this lattice (metres, round to the nearest node), so meshes
// within a quarter of a metre of each other get the same light, the same key and one instanced draw (a coin field is a few
// draws, not one per coin). A moving object's light steps by at most the gradient over this distance.
constexpr float kProbeSnap = 0.25f;
float probe_snap(float v, float step = kProbeSnap) { return std::floor(v / step + 0.5f) * step; }
// With ProbeVolumes the node keeps the mesh's height to 1/32 m: a node 12 cm below what rests on a floor is in the floor.
constexpr float kProbeHeightSnap = 1.0f / 32.0f;
// Where there are ProbeVolumes the node's light is drawn for a mesh only when it differs from the light at the mesh's own
// point by at most this share of the brightest that light is from the six axes (plus kProbeNearFloor, the step of
// probe_light_key), and the coverage by at most the share: across a wall it differs by far more.
constexpr float kProbeNearShare = 1.0f / 16.0f, kProbeNearFloor = 1.0f / 1024.0f;
bool probe_light_near(const ProbeLight& node, const ProbeLight& own) {
    if (std::fabs(node.coverage - own.coverage) > kProbeNearShare) return false;
    static constexpr Vec3 kAxes[6] = {{1, 0, 0}, {-1, 0, 0}, {0, 1, 0}, {0, -1, 0}, {0, 0, 1}, {0, 0, -1}};
    float peak = 0.0f, apart = 0.0f;
    for (const Vec3& n : kAxes) {
        const Vec3 a = sh_irradiance(node.sh, n), b = sh_irradiance(own.sh, n);
        peak = std::max({peak, std::fabs(b.x), std::fabs(b.y), std::fabs(b.z)});
        apart = std::max({apart, std::fabs(a.x - b.x), std::fabs(a.y - b.y), std::fabs(a.z - b.z)});
    }
    return apart <= peak * kProbeNearShare + kProbeNearFloor;
}
}  // namespace

// A missing or disabled anchor entity is the same as none. A point that is not finite reads nothing (NaN: coverage 0).
Vec3 probe_point(const World& world, const MeshRenderer& mr, const Mat4& model, Vec3 bmin, Vec3 bmax) {
    Vec3 p = model.transform_point((bmin + bmax) * 0.5f);
    if (mr.probeAnchor != kNullEntity && world.alive(mr.probeAnchor) && world.active_in_hierarchy(mr.probeAnchor))
        p = world.drawn_matrix(mr.probeAnchor).translation();
    if (!std::isfinite(p.x) || !std::isfinite(p.y) || !std::isfinite(p.z)) return {NAN, NAN, NAN};
    return p;
}

Vec3 probe_node(Vec3 at, bool volumes) {
    const float height = volumes ? kProbeHeightSnap : kProbeSnap;
    return {probe_snap(at.x), probe_snap(at.y, height), probe_snap(at.z)};
}

ProbeLight probe_drawn_light(const ProbeSet& set, Vec3 at, const std::vector<ProbeVolumeRead>& reads,
                             const ProbeLight& node) {
    if (set.volumes.empty()) return node;
    ProbeLight own = probe_light_at(set, at, &reads);
    if (probe_light_near(node, own)) return node;
    return own;
}

// The LodGroups (M75.1): for each active group, which meshes sit under each of its children, and the sphere around all of them (the
// whole subtree, whichever child is drawn, so the screen size does not change when the level does). Runs after the boxes and matrices of
// the meshes are known.
void RenderScene::build_lod_groups(World& world, Entity scopeRoot) {
    // Entity index -> index in meshes_ (kNoMesh = none): a flat table the scene keeps between builds, no hashing. A stale entity (the
    // slot was reused) is told apart by the entity the mesh holds.
    constexpr std::uint32_t kNoMesh = UINT32_MAX;
    std::uint32_t slots = 0;
    for (const SceneMesh& sm : meshes_) slots = std::max(slots, sm.entity.index + 1);
    meshOf_.assign(slots, kNoMesh);
    proxyOf_.assign(slots, kNoMesh);
    std::vector<std::uint32_t> proxies;  // indices in meshes_ of the HLOD proxy meshes, in the order of the groups
    for (std::size_t i = 0; i < meshes_.size(); ++i) {
        if (meshes_[i].hlodProxy) {
            proxyOf_[meshes_[i].entity.index] = std::uint32_t(i);
            proxies.push_back(std::uint32_t(i));
        } else {
            meshOf_[meshes_[i].entity.index] = std::uint32_t(i);
        }
    }
    const auto mesh_of = [&](Entity x) {
        if (x.index >= meshOf_.size() || meshOf_[x.index] == kNoMesh) return kNoMesh;
        return meshes_[meshOf_[x.index]].entity == x ? meshOf_[x.index] : kNoMesh;
    };
    const auto proxy_of = [&](Entity x) {
        if (x.index >= proxyOf_.size() || proxyOf_[x.index] == kNoMesh) return kNoMesh;
        return meshes_[proxyOf_[x.index]].entity == x ? proxyOf_[x.index] : kNoMesh;
    };
    world.each<LodGroup>([&](Entity e, LodGroup& g) {
        if (!entity_active_in_scope(world, scopeRoot, e)) return;
        SceneLodGroup& sg = lodGroups_.emplace_back();
        sg.entity = e;
        sg.group = &g;
        sg.origin = world.drawn_matrix(e).translation();
    });
    // The proxy meshes were gathered in the order of the groups (add_hlod_proxies): each belongs to the group of its entity.
    for (std::size_t gi = 0, p = 0; gi < lodGroups_.size() && p < proxies.size(); ++gi) {
        if (meshes_[proxies[p]].entity != lodGroups_[gi].entity) continue;
        meshes_[proxies[p]].hlodGroup = std::uint32_t(gi) + 1;
        lodGroups_[gi].proxy = true;
        ++p;
    }
    std::vector<std::pair<std::uint32_t, std::uint32_t>> links;  // (mesh index, chain entry)
    std::vector<Entity> stack;
    for (std::size_t gi = 0; gi < lodGroups_.size(); ++gi) {
        SceneLodGroup& sg = lodGroups_[gi];
        const std::vector<Entity>& kids = world.children(sg.entity);
        sg.children = int(kids.size());
        Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
        bool any = false;
        for (std::size_t ci = 0; ci < kids.size(); ++ci) {
            const std::uint32_t child = ci <= std::size_t(kMaxLodThresholds) ? std::uint32_t(ci) : 15u;
            stack.assign(1, kids[ci]);
            while (!stack.empty()) {
                const Entity x = stack.back();
                stack.pop_back();
                if (const std::uint32_t found = mesh_of(x); found != kNoMesh) {
                    const SceneMesh& sm = meshes_[found];
                    links.emplace_back(found, (std::uint32_t(gi) << 4) | child);
                    for (int c = 0; c < 8; ++c) {
                        const Vec3 p =
                            sm.model.transform_point({(c & 1) ? sm.bmax.x : sm.bmin.x, (c & 2) ? sm.bmax.y : sm.bmin.y,
                                                      (c & 4) ? sm.bmax.z : sm.bmin.z});
                        lo = min(lo, p);
                        hi = max(hi, p);
                    }
                    any = true;
                }
                // The proxy of a group nested under this child is a mesh of this child too (it goes when the child does); it adds no
                // bounds (the nested group's own children are in the subtree).
                if (const std::uint32_t nested = proxy_of(x); nested != kNoMesh)
                    links.emplace_back(nested, (std::uint32_t(gi) << 4) | child);
                for (Entity k : world.children(x)) stack.push_back(k);
            }
        }
        if (any) {
            sg.radius = 0.5f * length(hi - lo);
        }
    }
    std::stable_sort(links.begin(), links.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    lodChains_.reserve(links.size());
    for (std::size_t i = 0; i < links.size();) {
        SceneMesh& sm = meshes_[links[i].first];
        sm.chainFirst = std::uint32_t(lodChains_.size());
        std::size_t j = i;
        for (; j < links.size() && links[j].first == links[i].first; ++j) lodChains_.push_back(links[j].second);
        sm.chainCount = std::uint32_t(j - i);
        i = j;
    }
}

// The HLOD proxies (M75 P1d): for each active LodGroup with an hlodProxy and an hlodThreshold, one more mesh of the scene, drawn with the group's
// matrix like any MeshRenderer (so its box, material, lightmap-less lighting, probes and sort key come from the one gather). Whether a camera
// draws it is decided per frame from the group's pick (hlod_proxy_shown). A proxy that cannot be read is not added, so the group draws its
// children as before, and says so once. Costs a set lookup per LodGroup with a proxy; the file is looked for on disk (a stat) once per path
// until an asset reloads, never once per frame.
void RenderScene::add_hlod_proxies(World& world, Assets& assets, Entity scopeRoot) {
    world.each<LodGroup>([&](Entity e, LodGroup& g) {
        if (g.hlodProxy.empty() || !(g.hlodThreshold > 0.0f)) return;
        if (!entity_active_in_scope(world, scopeRoot, e)) return;
        // A proxy file that does not exist is reported once per path by the one message below (it names the first group and what to do), and
        // Assets::mesh then stays quiet about it. Any other failure (a file that does not parse, a path that is not a model) is the one
        // error Assets::mesh logs, with its cause.
        const std::string ext = fs::extension(g.hlodProxy);
        if (hlodCheckedGen_ != assets.reload_generation()) {
            hlodChecked_.clear();
            hlodCheckedGen_ = assets.reload_generation();
        }
        bool missing = false;
        if ((ext == ".glb" || ext == ".gltf") && hlodChecked_.insert(g.hlodProxy).second) {
            ++hlodChecks_;
            missing = !fs::exists(fs::normalize(g.hlodProxy));
        }
        if (missing)
            assets.note_failure(
                "mesh", g.hlodProxy,
                std::format("LodGroup.hlodProxy '{}' of entity '{}' (and of every other group that names it): the file "
                            "does not exist, so the groups draw their children as before.",
                            g.hlodProxy, world.id_of(e)),
                "bake the proxy again with world.bake_hlod (its apply argument sets LodGroup.hlodProxy) or fix the "
                "path; a model is a project-relative .glb.");
        const MeshAsset* mesh = assets.mesh(g.hlodProxy);
        if (!mesh || mesh->placeholder) return;
        MeshRenderer& r = hlodRenderers_.emplace_back();
        r.mesh = g.hlodProxy;
        r.lodCrossFade = 0.0f;
        r.lightmapScale = 0.0f;  // no lightmap was baked for it
        SceneMesh& sm = meshes_.emplace_back();
        sm.mr = &r;
        sm.entity = e;
        sm.hlodProxy = true;
    });
}

// The sprites of the Billboards (M109): for each active entity with a Sprite (in world space, colour not transparent) and a Billboard, one more
// mesh of the scene whose MeshRenderer is made from them, so the sprite is lit, shadowed, batched, sorted and culled as any mesh. Its quad is
// chosen in build() (it needs the texture's size) and placed per camera in gather_meshes. Reads the animator's frame from the components (the
// simulation step settled it), never steps it.
void RenderScene::add_billboards(World& world, Assets& assets, Entity scopeRoot) {
    world.each<Billboard>([&](Entity e, Billboard& b) {
        const Sprite* s = world.get<Sprite>(e);
        if (!s || s->space != RenderSpace::World || !(s->color.a > 0.0f)) return;
        if (!entity_active_in_scope(world, scopeRoot, e)) return;
        const TextureAsset* tex = s->texture.empty() ? nullptr : assets.texture(s->texture);
        Rect region = s->region;
        Vec2 pivot = s->pivot;
        if (const SpriteAnimator* anim = world.get<SpriteAnimator>(e)) {
            const SpriteAnimPlan plan = sprite_animator_plan(*anim, s->texture);
            if (tex) region = sprite_frame_rect(plan, anim->frame, tex->width, tex->height);
            pivot = sprite_effective_pivot(*s, *anim, plan);
        }
        const float regionW = region.w > 0.0f ? region.w : (tex ? float(tex->width) : 1.0f);
        const float regionH = region.h > 0.0f ? region.h : (tex ? float(tex->height) : 1.0f);
        const Vec2 size = billboard_base_size(s->size, regionW, regionH, b.pixelsPerUnit);
        if (!(size.x > 0.0f) || !(size.y > 0.0f) || !std::isfinite(size.x) || !std::isfinite(size.y)) return;
        MeshRenderer& r = billboardRenderers_.emplace_back();
        r.mesh = "quad";
        r.texture = s->texture;
        r.color = Color{s->color.r, s->color.g, s->color.b,
                        1.0f};  // an alpha below 1 would make the mesh blended: the cutout is hard
        r.filter = s->pixelArt ? MeshFilter::Nearest : MeshFilter::Linear;
        r.roughness = 1.0f;  // a flat painted picture, no highlight
        r.emissive = s->emissive;
        r.emissiveStrength = s->emissiveIntensity;
        r.unlit = b.unlit;
        r.castShadows = b.castShadows;
        r.receiveShadows = b.receiveShadows;
        r.lightmapScale = 0.0f;  // no lightmap was baked for it
        r.receiveGI = false;
        r.contributeGI = false;
        SceneMesh& sm = meshes_.emplace_back();
        sm.mr = &r;
        sm.entity = e;
        sm.billboard = true;
        sm.bb.mode = b.mode;
        sm.bb.size = size;
        sm.bb.pivot = pivot;
        sm.bb.region = region;
        sm.bb.flipX = s->flipX;
        sm.bb.flipY = s->flipY;
        sm.bb.cutoff = b.alphaCutoff;
    });
}

void RenderScene::add_canvases(World& world, Entity scopeRoot) {
    world.each<WorldCanvas>([&](Entity e, WorldCanvas& c) {
        const auto it = canvases_.find(e.bits());
        if (it == canvases_.end() || !entity_active_in_scope(world, scopeRoot, e)) return;
        MeshRenderer& r = canvasRenderers_.emplace_back();
        r.mesh = "quad";
        r.roughness = 1.0f;  // no highlight over the text
        r.specular = 0.0f;
        r.unlit = !c.lit;
        r.castShadows = false;
        r.receiveShadows = c.lit;
        r.lightmapScale = 0.0f;
        r.receiveGI = false;
        r.contributeGI = false;
        SceneMesh& sm = meshes_.emplace_back();
        sm.mr = &r;
        sm.entity = e;
        sm.canvasMesh = it->second.mesh;
        sm.canvasTex = it->second.tex;
    });
}

void RenderScene::add_geometry_caches(World& world, Assets& assets, Entity scopeRoot) {
    geoRenderers_.clear();
    const bool any = world.any<GeometryCache>();
    GeoCacheMeshes* store = any ? assets.geo_caches() : assets.geo_caches_if_made();
    if (!store) return;
    const bool wholeWorld = scopeRoot == kNullEntity;
    if (wholeWorld) store->begin_build();
    // Frames on the GPU are read by the morph variant of the draw's program: a material streams when a program of its own
    // (the main one, a shadow one, a prepass one) has none, or that pass would draw the first frame.
    const auto morphs = [](const MaterialAsset& m) {
        for (const int slot : {kProgMesh, kProgShadow, kProgPrepass})
            if ((slot == kProgMesh || m.programs[slot].shader.id) && !(m.morphHave >> (slot - kProgMesh) & 1u))
                return false;
        return true;
    };
    const auto samples = [&](const std::string& path) {
        if (path.empty()) return true;
        const MaterialAsset* m = assets.material(path);
        return !m || m->kind != MaterialKind::Mesh || (m->ok && !m->full && m->buffers.empty() && morphs(*m));
    };
    if (any)
        world.each<GeometryCache>([&](Entity e, GeometryCache& gc) {
            if (!entity_active_in_scope(world, scopeRoot, e)) return;
            geoDraws_.clear();
            bool gpu = gc.playback != GeometryCachePlayback::Stream && !world.get<Shells>(e) && samples(gc.material);
            if (gc.materials.is_object())
                for (const Json& value : gc.materials)
                    if (gpu && value.is_string()) gpu = samples(value.get<std::string>());
            store->update(world, e, gc, voxelBuild_, geoDraws_, gpu);
            for (const GeoCacheDraw& d : geoDraws_) {
                MeshRenderer& mr = geoRenderers_.emplace_back();
                mr.material = gc.material;
                if (gc.materials.is_object())
                    if (const auto it = gc.materials.find(*d.slot); it != gc.materials.end() && it->is_string())
                        mr.material = it->get<std::string>();
                mr.texture = gc.texture;
                mr.normalMap = gc.normalMap;
                mr.color = gc.color;
                mr.metallic = gc.metallic;
                mr.roughness = gc.roughness;
                mr.castShadows = gc.castShadows;
                mr.receiveShadows = gc.receiveShadows;
                SceneMesh& sm = meshes_.emplace_back();
                sm.mr = &mr;
                sm.entity = e;
                sm.geo = d.mesh;
                sm.geoMoves = d.moves;
                sm.geoAnim = d.anim;
                sm.streamProxy = std::as_const(world).info(e).streamedProxy;
            }
        });
    if (wholeWorld) store->sweep(&world, voxelBuild_);  // entities destroyed, hidden or of another scene
}

namespace {

// The showTags / hideTags of what captures the scene (reflection probes, realtime GI, probe volumes): a capture draws
// by them, and the records of render.gpuDriven are drawn whole, so what a mask leaves out stays on the CPU path.
void capture_masks(World& world, GpuNeeds& needs) {
    const auto add = [&](Entity e, const Json& show, const Json& hide) {
        CameraMask mask(camera_tag_list(show), camera_tag_list(hide));
        if (mask.empty() || !world.active_in_hierarchy(e)) return;
        needs.captureMasks.push_back(std::move(mask));
        needs.maskKey += show.dump();
        needs.maskKey += hide.dump();
    };
    world.each<ReflectionProbe>([&](Entity e, ReflectionProbe& c) { add(e, c.showTags, c.hideTags); });
    world.each<RealtimeGI>([&](Entity e, RealtimeGI& c) { add(e, c.showTags, c.hideTags); });
    world.each<ProbeVolumeComponent>([&](Entity e, ProbeVolumeComponent& c) { add(e, c.showTags, c.hideTags); });
}

}  // namespace

void RenderScene::build(World& world, Assets& assets, Entity scopeRoot, bool wantTargets,
                        const std::vector<ProbeVolume>* probeVolumes, GpuScene* gpu, Gpu* device, bool linear) {
    meshes_.clear();
    gpuScene_ = nullptr;
    scope_ = scopeRoot;
    built_ = true;
    if (!feature_on(player_features(), Feature::Mesh3D)) {
        // The slim player draws no mesh (M89): nothing is gathered, so no model, material, lightmap, probe or LodGroup is read, and
        // none of their code is in that player. The scene is built and empty, as a world with no MeshRenderer.
        hlodRenderers_.clear();
        billboardRenderers_.clear();
        canvasRenderers_.clear();
        geoRenderers_.clear();
        lodGroups_.clear();
        lodChains_.clear();
        anyLods_ = false;
        hasProbes_ = false;
        probeLights_.clear();
        return;
    }
    // A build of a subtree (Renderer::capture_world) shares the cache without a frame of its own: end_frame would drop the
    // entries of the rest of the world.
    const bool wholeWorld = scopeRoot == kNullEntity;
    if (wholeWorld) hashes_.begin_frame();
    const bool anyFlash = world.feel().any_flash();
    // What a free hand points at or touches (XRGrabber.hovered, XRGrabbable.highlight) is drawn a little lighter.
    std::vector<Entity> hovered;
    world.each<XRGrabber>([&](Entity e, const XRGrabber& g) {
        if (g.hovered == kNullEntity || g.held != kNullEntity || !world.alive(g.hovered)) return;
        if (!g.enabled || !world.active_in_hierarchy(e)) return;
        if (const XRGrabbable* what = std::as_const(world).get<XRGrabbable>(g.hovered); what && what->highlight)
            hovered.push_back(g.hovered);
    });

    const LightmapSetAsset* lightmaps = assets.lightmaps(world.settings().lightmaps);
    const ProbeSet* probes = lightmaps && lightmaps->probes.any() ? &lightmaps->probes : nullptr;
    if (wholeWorld && gpu && device) {
        gpuScene_ = gpu;
        GpuNeeds needs;
        needs.probeVolumes = probeVolumes;
        needs.lightmaps = lightmaps ? lightmaps->serial : 0;
        needs.bakedProbes = probes != nullptr;
        needs.volumesOnGpu = volumesOnGpu_;
        needs.lodGroups = world.any<LodGroup>();
        if (const WindField wind = scene_wind_field(world.settings(), 0.0); !wind.calm()) {
            needs.windSpeed = std::ceil(length(wind.wind) * (1.0f + wind.gust) * 4.0f) / 4.0f;
            const Vec3 dir = normalize(wind.wind);
            needs.windDir = {std::round(dir.x * 16.0f) / 16.0f, std::round(dir.y * 16.0f) / 16.0f,
                             std::round(dir.z * 16.0f) / 16.0f};
            needs.gusts = wind.gust > 0.0f && wind.gustFrequency > 0.0f;
        }
        capture_masks(world, needs);
        gpu->begin_build(*device, assets, linear, std::move(needs));
    }
    world.each<MeshRenderer>([&](Entity e, MeshRenderer& mr) {
        // A mesh the GPU scene holds is only noted here: check() looks, on the job threads, at whether it is still shown.
        if (gpuScene_ && gpuScene_->take(e, mr)) return;
        if (!entity_active_in_scope(world, scopeRoot, e)) return;
        SceneMesh& sm = meshes_.emplace_back();
        sm.mr = &mr;
        sm.entity = e;
        sm.streamProxy = std::as_const(world).info(e).streamedProxy;
    });
    // Those the records no longer fit come back as meshes of this build.
    if (gpuScene_) gpuScene_->check(world, hovered, meshes_);
    hlodRenderers_.clear();
    if (feature_on(player_features(), Feature::Mesh3D) && world.any<LodGroup>())
        add_hlod_proxies(world, assets, scopeRoot);
    billboardRenderers_.clear();
    if (world.any<Billboard>()) add_billboards(world, assets, scopeRoot);
    canvasRenderers_.clear();
    if (!canvases_.empty() && canvasWorld_ == &world) add_canvases(world, scopeRoot);
    if (wholeWorld) {
        ++voxelBuild_;
        assets.voxel_begin_build(&world, voxelBuild_);
    }
    if (world.any<VoxelVolume>()) add_voxel_volumes(world, assets, scopeRoot);
    if (wholeWorld) {  // what no volume of this world asked for (destroyed, hidden, another scene) is freed; another world's stay
        for (auto it = voxelCache_.begin(); it != voxelCache_.end();) {
            const bool ours = it->first.first == &world;
            const bool gone =
                ours ? it->second.seen != voxelBuild_ : voxelBuild_ - it->second.seen > kVoxelForeignGraceBuilds;
            it = gone ? voxelCache_.erase(it) : std::next(it);
        }
        assets.voxel_sweep();
    }
    add_geometry_caches(world, assets, scopeRoot);

    // The asset lookups stay on this thread (a mesh, texture or material may be loaded), and so do the cache entries (a map
    // that grows); the jobs below only read the assets and write their own items and entries. Every active MeshRenderer is
    // resolved, also one no camera shows (a tag filter, outside every frustum): a broken path warns once even then.
    std::vector<MaterialHashCache::Entry*>& entries = entries_;
    entries.assign(meshes_.size(), nullptr);
    hasProbes_ = probes != nullptr;
    // The ProbeVolumes follow the present hour and sky: read once here, for every mesh. Where they light the pixels instead,
    // a mesh reads the groups alone.
    const bool volumesPerMesh = probes && !probes->volumes.empty() && !volumesOnGpu_;
    std::vector<ProbeVolumeRead> volumeReads;
    if (volumesPerMesh)
        volumeReads = probe_volume_reads(world, probes->volumes, &probeSkies_);
    else if (probes)
        volumeReads.assign(probes->volumes.size(), ProbeVolumeRead{{}, {}, 1.0f, false});
    if (probes)
        probeLights_.assign(meshes_.size(), ProbeLight{});
    else
        probeLights_.clear();
    for (std::size_t i = 0; i < meshes_.size(); ++i) {
        SceneMesh& sm = meshes_[i];
        const MeshRenderer& mr = *sm.mr;
        sm.tex = sm.canvasTex ? sm.canvasTex : mr.texture.empty() ? nullptr : assets.streamed_texture(mr.texture);
        sm.mesh = sm.canvasMesh  ? sm.canvasMesh
                  : sm.geo       ? sm.geo
                  : sm.billboard ? assets.sprite_quad(sm.tex, sm.bb.region, sm.bb.flipX, sm.bb.flipY, sm.bb.cutoff)
                                 : assets.mesh(assets.mesh_name(mr));
        sm.material = mr.material.empty() ? nullptr : assets.material(mr.material);
        if (sm.material && sm.material->ok && sm.material->kind != MaterialKind::Mesh) {
            // A mesh is drawn with the programs of a mesh material only: a sprite material (quad programs) would be
            // bound to a vertex layout it was not made for, and a compute material has no draw program. The mesh is
            // drawn with the engine's own shader.
            if (sm.material->warned.insert("\x01kind").second)
                FA_WARN(
                    "render",
                    "MeshRenderer.material '{}' is a \"{}\" material: only \"mesh\" materials draw a MeshRenderer, so "
                    "the engine's own shader is used (a \"sprite\" material is for the 2D quad pipeline, a \"compute\" "
                    "one for the compute.* commands, a \"sky\" one for the sky and a \"post\" one for "
                    "PostProcess.customPasses)",
                    mr.material, material_kind_name(sm.material->kind));
            sm.material = nullptr;
        }
        sm.normalTex = mr.normalMap.empty() ? nullptr : assets.streamed_texture(mr.normalMap);
        // A baked lightmap lights the entity when the manifest lists it (by its stable id) with this very mesh. The engine's own shader
        // reads it; so does a custom mesh material that declares "uv1" in vertexAttributes (the lightmap UV travels in that channel); a
        // full-shader material, one drawn from compute buffers and one without the channel do not, and are lit as without a lightmap.
        const bool materialReads =
            !sm.material || (sm.material->ok && !sm.material->full && sm.material->buffers.empty() && sm.material->uv1);
        // MeshRenderer.materials draws the parts as items of their own (renderer_draw.cpp, split_by_material).
        const bool split = mr.materials.is_object() && !mr.materials.empty();
        if (lightmaps && !sm.geo && mr.receiveGI && mr.lightmapScale > 0.0f && materialReads && !split &&
            !displacement::is_name(sm.mesh->key)) {   // a bake knows only the flat mesh
            static const std::string kCube = "cube";  // not a std::string made for every entity of every frame
            assets.lightmap_use(*lightmaps, world.id_of(sm.entity), *sm.mesh, mr.mesh.empty() ? kCube : mr.mesh, sm.lm);
        }
        sm.hasLods =
            !mr.lods.empty() || (!mr.impostor.empty() && mr.impostorDistance > 0.0f);  // the impostor is a level too
        sm.liveTextures = Assets::is_target_id(mr.texture) || Assets::is_target_id(mr.normalMap);
        const bool params = (sm.material || split) && mr.materialParams.is_object() && !mr.materialParams.empty();
        const bool colors = mr.materialColors.is_object() && !mr.materialColors.empty();
        if (params || colors) entries[i] = hashes_.touch(sm.entity);
        if (!wantTargets) continue;
        auto add = [&](const std::string& path) {
            if (!Assets::is_target_id(path)) return;
            std::string name = path.substr(7);
            if (std::find(sm.targets.begin(), sm.targets.end(), name) == sm.targets.end())
                sm.targets.push_back(std::move(name));
        };
        add(mr.texture);
        add(mr.normalMap);
        if (mr.materialParams.is_object())
            for (auto& [k, v] : mr.materialParams.items())
                if (v.is_string()) add(v.get<std::string>());
    }

    // Matrices and flashes, then boxes, blending and hashes: each chunk writes only its own items (and their entries).
    const rjobs::Split split = rjobs::split(meshes_.size(), kMeshGrain, kParallelMeshes);
    rjobs::run("render.mesh_matrices", split, [&](const jobs::Chunk& c) {
        for (std::size_t i = c.begin; i < c.end; ++i) {
            SceneMesh& sm = meshes_[i];
            sm.model = world.drawn_matrix(sm.entity);
            if (sm.billboard) {  // for a camera that looks along -Z; every camera places it again (gather_meshes)
                sm.entityModel = sm.model;
                sm.model = billboard_model(sm.bb.mode, sm.entityModel, sm.bb.size, sm.bb.pivot, BillboardView{});
            }
            if (!anyFlash && hovered.empty()) continue;
            for (Entity x = sm.entity; x != kNullEntity; x = world.parent(x)) {
                if (const auto flash = world.feel().flash_of(x)) {  // feel.h: flashing items never share a draw
                    sm.flash = *flash;
                    break;
                }
                if (std::find(hovered.begin(), hovered.end(), x) != hovered.end()) {
                    sm.flash = Color{1.0f, 1.0f, 1.0f, 0.25f};
                    break;
                }
            }
        }
    });
    rjobs::run("render.mesh_cull", split, [&](const jobs::Chunk& c) {
        std::unordered_map<std::uint64_t, ProbeLight> probeCache;  // the light of the lattice nodes this chunk read
        constexpr std::size_t kProbeCacheMax = 4096;
        for (std::size_t i = c.begin; i < c.end; ++i) {
            SceneMesh& sm = meshes_[i];
            const MeshRenderer& mr = *sm.mr;
            if (MaterialHashCache::Entry* en = entries[i]) {
                // With MeshRenderer.materials every param is hashed: what one material takes per instance another may not.
                const bool perPart = mr.materials.is_object() && !mr.materials.empty();
                const bool params =
                    (sm.material || perPart) && mr.materialParams.is_object() && !mr.materialParams.empty();
                const bool colors = mr.materialColors.is_object() && !mr.materialColors.empty();
                const MaterialAsset* one = perPart ? nullptr : sm.material;
                hashes_.refresh(*en, params ? &mr.materialParams : nullptr, colors ? &mr.materialColors : nullptr,
                                params && one && !one->instancedNames.empty() ? &one->instancedNames : nullptr,
                                params && one ? one->instancedKey : 0);
                sm.paramsHash = en->paramsHash;
                sm.colorsHash = en->colorsHash;
            }
            if (const std::uint64_t retroKey = retro3d_override_key(mr)) {
                // M80.4: the retro values of a draw are uniforms, so two meshes whose MeshRenderer overrides differ never share an instanced
                // draw. A mesh that overrides nothing (key 0) keeps its batches (and so every frame made before the fields existed).
                std::uint64_t mixed = (std::uint64_t(sm.paramsHash) + 0x9e3779b97f4a7c15ull) ^ retroKey;
                mixed *= 0xd6e8feb86659fd93ull;
                mixed ^= mixed >> 32;
                sm.paramsHash = std::size_t(mixed ? mixed : 1);
            }
            if (sm.geoAnim) {  // the box of the two frames it blends; `sm.mesh` holds those of the whole track
                sm.bmin = sm.geoAnim->lo;
                sm.bmax = sm.geoAnim->hi;
            } else if (sm.geo) {
                // Its vertices are already in place: no skin or morph targets of the entity apply to them. `morph` marks the
                // ones that move, which get their motion vectors as a morph target (GeoCacheMeshes::motion).
                sm.bmin = sm.mesh->bmin;
                sm.bmax = sm.mesh->bmax;
                sm.morph = sm.geoMoves;
            } else {
                sm.morphW = world.get<MorphWeights>(sm.entity);
                mesh_cull_bounds(*sm.mesh, world.get<Animator>(sm.entity), sm.bmin, sm.bmax, sm.anim, sm.morphW,
                                 &sm.morph);
            }
            if (sm.anim || sm.morph || sm.geoAnim) sm.lm = {};  // a deformed mesh: its baked light would not follow it
            const bool byPart = mr.materials.is_object() && !mr.materials.empty();
            if (probes && mr.receiveGI && !mr.unlit && !sm.lm.mesh &&
                (byPart || !sm.material || (sm.material->ok && !sm.material->full && sm.material->buffers.empty()))) {
                // With MeshRenderer.materials each part has its own material: split_by_material takes the light back from the
                // parts that do not read it.
                // A mesh without a lightmap (a moving object, lightmapScale 0, a skinned mesh) receives the baked probes at the centre of its
                // box, or at the MeshRenderer.probeAnchor entity.
                const Vec3 own = probe_point(world, mr, sm.model, sm.bmin, sm.bmax);
                if (std::isfinite(own.x)) {
                    // The light of a node is a pure function of it, so a mesh on a node an earlier mesh of this chunk
                    // already read gets that result (a field of coins is a few lookups): the same value, whatever the order.
                    const Vec3 at = probe_node(own, volumesPerMesh);
                    // The key has 21 bits an axis: a node farther than they count is read, not cached.
                    const float heightStep = volumesPerMesh ? kProbeHeightSnap : kProbeSnap;
                    const bool cacheable = std::fabs(at.x) < 1.0e5f && std::fabs(at.z) < 1.0e5f &&
                                           std::fabs(at.y) < std::min(1.0e5f, heightStep * float(1 << 20));
                    std::uint64_t key = 0;
                    if (cacheable) {  // llround of a huge value is undefined, so only a point in range is snapped
                        const std::int64_t kx = std::int64_t(std::llround(at.x / kProbeSnap)),
                                           ky = std::int64_t(std::llround(at.y / heightStep)),
                                           kz = std::int64_t(std::llround(at.z / kProbeSnap));
                        key = (std::uint64_t(kx & 0x1fffff) << 42) | (std::uint64_t(ky & 0x1fffff) << 21) |
                              std::uint64_t(kz & 0x1fffff);
                    }
                    auto hit = cacheable ? probeCache.find(key) : probeCache.end();
                    ProbeLight node;
                    if (hit != probeCache.end()) {
                        node = hit->second;
                    } else {
                        node = probe_light_at(*probes, at, &volumeReads);
                        if (cacheable && probeCache.size() < kProbeCacheMax) probeCache.emplace(key, node);
                    }
                    // With ProbeVolumes the node may be across a wall from the mesh: it reads its own point too.
                    probeLights_[i] = volumesPerMesh ? probe_drawn_light(*probes, own, volumeReads, node) : node;
                } else {
                    probeLights_[i] = ProbeLight{};
                }
                if (probeLights_[i].coverage > 0.0f) {
                    sm.probe = &probeLights_[i];
                    sm.probeKey = probe_light_key(probeLights_[i]);
                }
            }
            sm.blended = mesh_is_blended(mr, *sm.mesh, sm.material);
            if (sm.material && !sm.material->buffers.empty()) {
                // A mesh drawn from compute buffers (mesh_buffer_draw.h) is a batch of its own (the entity is part of
                // what batches differ by), has no lod levels, and is culled by MeshRenderer.instanceBounds: its
                // instances are where the buffer puts them, so the mesh's own box says nothing.
                std::uint64_t mixed = sm.paramsHash ^ (sm.entity.bits() * 0x9e3779b97f4a7c15ull);
                mixed ^= mixed >> 32;  // two entities differ in the low bits: spread them before the hash is compared
                mixed *= 0xd6e8feb86659fd93ull;
                mixed ^= mixed >> 32;
                sm.paramsHash = std::size_t(mixed ? mixed : 1);
                sm.hasLods = false;
                const float h = std::isfinite(mr.instanceBounds) ? mr.instanceBounds : 0.0f;
                sm.noCull = !(h > 0.0f);
                if (!sm.noCull) {
                    sm.bmin = {-h, -h, -h};
                    sm.bmax = {h, h, h};
                }
            }
            if (volumesOnGpu_ && !mr.receiveGI && !mr.unlit && !sm.billboard && !sm.canvasMesh) {
                sm.noVolumeLight = true;
                sm.probeKey =
                    1;  // its draw takes other uniforms: it never shares one with a mesh that reads the volumes
            }
            if (probeVolumes && !probeVolumes->empty() && !mr.unlit) {
                // The reflection probes of the mesh (M73-P3c): chosen at the centre of its box, a pure function of the position, so the
                // same scene picks the same whatever the job split. The pick is part of the batch key.
                const Vec3 at = sm.model.transform_point((sm.bmin + sm.bmax) * 0.5f);
                sm.refl = pick_probes(*probeVolumes, at);
                if (sm.refl.any()) {
                    std::uint64_t k = std::uint64_t(sm.refl.key()) * 0x9e3779b97f4a7c15ull;
                    k ^= k >> 31;
                    sm.probeKey = (sm.probeKey ^ k) * 0xff51afd7ed558ccdull + sm.refl.key();
                    if (sm.probeKey == 0) sm.probeKey = 1;
                }
            }
        }
    });
    if (wholeWorld) hashes_.end_frame();
    if (gpuScene_) gpuScene_->adopt(world, meshes_);

    lodGroups_.clear();
    lodChains_.clear();
    anyLods_ = false;
    if (feature_on(player_features(), Feature::Mesh3D) && world.any<LodGroup>()) build_lod_groups(world, scopeRoot);

    // The sort keys, once for every camera: ranks of names and values over the whole scene (a rebuilt table, so nothing
    // accumulates across frames). The lod levels are ranked too, for the cameras that swap them in.
    fields_.resize(meshes_.size());
    lodNames_.clear();
    for (std::size_t i = 0; i < meshes_.size(); ++i) {
        const SceneMesh& sm = meshes_[i];
        fields_[i] = {
            sm.mesh,       sm.tex,   sm.normalTex,          sm.mr,       sm.entity, sm.anim, sm.material, sm.paramsHash,
            sm.colorsHash, sm.flash, sm.lm.mesh != nullptr, sm.probeKey, sm.morph};
        if (!sm.hasLods) continue;
        anyLods_ = true;
        if (!sm.mr->lods.is_array()) continue;
        for (const Json& e : sm.mr->lods) {
            if (!e.is_object()) continue;
            const auto m = e.find("mesh");
            if (m != e.end() && m->is_string()) lodNames_.push_back(m->get_ref<const std::string&>());
        }
    }
    const bool keyed = sortTable_.build(fields_, lodNames_, keys_);
    if (!keyed) {
        // Not an error (the comparator gives the same order, only slower), but a scene that big is worth knowing about.
        if (sortKeyFallbacks_++ == 0) {
            const char* overflow = sortTable_.overflow() ? sortTable_.overflow() : "values";
            const std::string what =
                std::string_view(overflow) == "items" ? "mesh renderers" : std::string("distinct ") + overflow;
            FA_WARN(
                "render",
                "the 3D scene has more {} than the sort key holds (limits per frame: {} meshes, {} textures, {} "
                "material value sets): its opaque meshes are sorted by the slower comparator. The draw order is the "
                "same, only slower; use fewer distinct meshes or textures (share assets between entities). Counted "
                "in RenderScene::sort_key_fallbacks()",
                what, 1u << kSortMeshBits, 1u << kSortTexBits, 1u << kSortRestBits);
        }
    }
    for (std::size_t i = 0; i < meshes_.size(); ++i) {
        meshes_[i].keyed = keyed;
        meshes_[i].sortKey = keyed ? keys_[i] : 0;
    }
    // The work buffers keep their capacity between frames, unless a huge frame left far more than this one needs.
    release_peak(fields_, meshes_.size());
    release_peak(keys_, meshes_.size());
    release_peak(entries_, meshes_.size());
}

}  // namespace fa::render
