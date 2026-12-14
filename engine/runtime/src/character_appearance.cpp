#include "fa/runtime/character_appearance.h"

#include <algorithm>
#include <format>
#include <unordered_map>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/render/renderer.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/character_appearance.h"
#include "fa/scene/character_kit.h"
#include "fa/scene/sprite_animator.h"

namespace fa {

std::string RendererTextureHost::create_texture(const Image& image, std::string* error) {
    if (!renderer_) {
        if (error) *error = "there is no renderer";
        return {};
    }
    return renderer_->create_runtime_texture(image, error);
}

void RendererTextureHost::destroy_texture(const std::string& id) {
    if (renderer_) renderer_->destroy_runtime_texture(id);
}

CharacterAppearanceCache::~CharacterAppearanceCache() {
    if (host_)
        for (auto& [key, e] : entries_) host_->destroy_texture(e.texture);
}

// Everything the pass does, as static functions so that the cache can be a friend of one name.
struct CharacterAppearanceSystem {
    // The largest side of a run-time texture (Renderer::create_runtime_texture refuses more): checked before the pixels are made.
    static constexpr int kMaxSide = 4096;

    // The (time, size) of a file, looked at once per pass: a hundred characters of one kit stat its files once, not a hundred times.
    struct FileStamp {
        std::int64_t mtime = 0;
        std::string text;  // "mtime:size"
    };
    using StampMemo = std::unordered_map<std::string, FileStamp>;
    static const FileStamp& stamp_of(StampMemo& memo, const std::string& path) {
        auto it = memo.find(path);
        if (it != memo.end()) return it->second;
        FileStamp s;
        s.mtime = fs::modified_time(path);
        s.text = std::to_string(s.mtime) + ":" + std::to_string(fs::file_size(path));
        return memo.emplace(path, std::move(s)).first->second;
    }

    // `again`: a text that, when it changes, says the message again (the stamp of the file that failed).
    static void warn_once(World& world, CharacterAppearanceRuntime& rt, Entity e, const std::string& message,
                          const std::string& again = std::string()) {
        if (rt.warned.insert(again.empty() ? message : message + "\n" + again).second)
            FA_WARN("scene", "entity '{}': CharacterAppearance: {}", world.id_of(e), message);
    }

    // The same, but the text is made only when it is new (a message with a "did you mean" costs a format and a search: not in every frame).
    template <class MakeMessage>
    static void warn_once_lazy(World& world, CharacterAppearanceRuntime& rt, Entity e, const std::string& key,
                               MakeMessage&& make_message) {
        if (rt.warned.insert(key).second)
            FA_WARN("scene", "entity '{}': CharacterAppearance: {}", world.id_of(e), make_message());
    }

    static bool layer_alive(const World& world, const CharacterLayerState& l) {
        return !l.entity.is_null() && world.alive(l.entity) && !world.pending_destroy(l.entity);
    }

    // Takes out of the store what a rig kit's layers and hidden `<bone>_art` of `rt` put there (the renderer draws the art again).
    static void unmark(World& world, CharacterAppearanceRuntime& rt) {
        auto& marks = character_appearance_store(world).rigMarks;
        for (Entity m : rt.marked) {
            const auto it = marks.find(m.index);
            if (it != marks.end() && it->second.entity == m) marks.erase(it);
        }
        rt.marked.clear();
    }

    static void clear_frames_layers(World& world, CharacterAppearanceRuntime& rt) {
        for (const CharacterLayerState& l : rt.layers)
            if (!l.entity.is_null() && world.alive(l.entity) && !world.pending_destroy(l.entity))
                world.destroy(l.entity);
        rt.layers.clear();
        rt.dressed = false;
        rt.built = false;
    }

    static void clear_rig_layers(World& world, CharacterAppearanceRuntime& rt) {
        unmark(world, rt);
        for (const CharacterLayerState& l : rt.rigLayers)
            if (!l.entity.is_null() && world.alive(l.entity) && !world.pending_destroy(l.entity))
                world.destroy(l.entity);
        rt.rigLayers.clear();
        rt.hiddenArts.clear();
        rt.rigRetry = false;
        rt.built = false;
    }

    static void clear_layers(World& world, CharacterAppearanceRuntime& rt) {
        clear_frames_layers(world, rt);
        clear_rig_layers(world, rt);
    }

    // The recoloured texture of `sheet` with `ramp`: from the cache, or made now. False (layer shows the sheet as drawn) without a
    // host, and with a message in `why` when the picture cannot be recoloured.
    static bool recolor(World& world, CharacterAppearanceCache& cache, const std::string& sheet, const KitRamp& ramp,
                        std::int64_t mtime, CharacterLayerState& out, std::string& why) {
        if (!cache.host_) return false;
        std::string key = fs::normalize(sheet) + "|" + ramp.name + "|" + std::to_string(mtime);
        for (const std::string& h : ramp.hex) key += "|" + h;
        auto it = cache.entries_.find(key);
        if (it == cache.entries_.end()) {
            auto loaded = load_image(sheet, world.import_limits());
            if (!loaded) {
                why = loaded.error().to_string();
                return false;
            }
            Image img = std::move(*loaded);
            if (img.empty() || img.width > kMaxSide || img.height > kMaxSide) {
                why = std::format("the picture '{}' is {}x{} pixels and a recoloured picture can be at most {}x{}.",
                                  sheet, img.width, img.height, kMaxSide, kMaxSide);
                return false;
            }
            // Pixel art has few colours: each distinct one is converted once.
            std::unordered_map<std::uint32_t, std::uint32_t> seen;
            for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4) {
                std::uint8_t* p = &img.rgba[i];
                const std::uint32_t k = std::uint32_t(p[0]) | std::uint32_t(p[1]) << 8 | std::uint32_t(p[2]) << 16 |
                                        std::uint32_t(p[3]) << 24;
                auto s = seen.find(k);
                if (s == seen.end()) {
                    const auto c = kit_ramp_color(ramp, {p[0], p[1], p[2], p[3]});
                    s = seen.emplace(k, std::uint32_t(c[0]) | std::uint32_t(c[1]) << 8 | std::uint32_t(c[2]) << 16 |
                                            std::uint32_t(c[3]) << 24)
                            .first;
                }
                p[0] = std::uint8_t(s->second);
                p[1] = std::uint8_t(s->second >> 8);
                p[2] = std::uint8_t(s->second >> 16);
                p[3] = std::uint8_t(s->second >> 24);
            }
            std::string error;
            std::string id = cache.host_->create_texture(img, &error);
            if (id.empty()) {
                why = error.empty() ? "the renderer could not make the texture" : error;
                return false;
            }
            ++cache.recolors_;
            it = cache.entries_.emplace(key, CharacterAppearanceCache::Entry{std::move(id), img.width, img.height, 0})
                     .first;
        }
        it->second.lastUse = cache.pass_;
        out.texture = it->second.texture;
        out.recolorKey = key;
        // The alpha of the recolour is the one of the file: a SpriteSkin outline on a layer traces the file (bones2d.cpp).
        character_appearance_store(world).textureSources[out.texture] = sheet;
        out.texW = it->second.width;
        out.texH = it->second.height;
        out.sizeKnown = true;
        return true;
    }

    // Gives `l` the texture of its item: the recoloured one when it has a ramp, else the picture `image` (the item's sheet, or the
    // picture of its part of a bone).
    static void build_texture(World& world, CharacterAppearanceCache* cache, CharacterAppearanceRuntime& rt,
                              Entity owner, const KitItem& item, const std::string& image, const std::string& rampName,
                              CharacterLayerState& l) {
        l.sheet = image;
        l.texture = image;
        l.recolorKey.clear();
        l.sizeKnown = false;
        l.sheetMtime = -1;
        l.recolorWanted = false;
        if (rampName.empty() || !cache) return;
        const KitRamp* ramp = nullptr;
        for (const KitRamp& r : item.ramps)
            if (r.name == rampName) ramp = &r;
        if (!ramp) return;  // kit_resolve has already said so
        l.sheetMtime = fs::modified_time(image);
        l.recolorWanted = true;  // also after a failure: the file is looked at again when it changes
        std::string why;
        if (!recolor(world, *cache, image, *ramp, l.sheetMtime, l, why) && !why.empty())
            warn_once(world, rt, owner,
                      std::format(
                          "cannot recolour '{}' of item '{}' with ramp '{}': {} The layer shows the picture as drawn.",
                          image, item.id, rampName, why),
                      std::to_string(l.sheetMtime));  // said again when the file changes and fails again
    }

    // The frame of the owner's animator on every layer.
    static void sync_layers(World& world, Entity owner, CharacterAppearanceRuntime& rt) {
        const Sprite* rs = world.get<Sprite>(owner);
        if (!rs) return;
        const SpriteAnimator* anim = world.get<SpriteAnimator>(owner);
        SpriteAnimPlan plan;
        if (anim)
            plan =
                resolve_sprite_animator(*anim, rs->texture, rs->texture.empty() ? nullptr : assets::sheet(rs->texture));
        const Vec2 pivot = anim ? sprite_effective_pivot(*rs, *anim, plan) : rs->pivot;
        for (CharacterLayerState& l : rt.layers) {
            if (!layer_alive(world, l)) continue;
            Sprite* s = world.get<Sprite>(l.entity);
            if (!s) continue;
            if (s->texture != l.texture) s->texture = l.texture;
            int w = l.texW, h = l.texH;
            const bool known = l.sizeKnown || sprite_texture_size(l.texture, w, h);
            if (anim && known)
                s->region = sprite_frame_rect(plan, anim->frame, w, h);
            else
                s->region = rs->region;
            s->pivot = pivot;
            s->size = rs->size;
            s->color = rs->color;
            s->flipX = rs->flipX;
            s->flipY = rs->flipY;
            s->layer = rs->layer;
            s->space = rs->space;
            s->pixelArt = rs->pixelArt;
            s->blend = rs->blend;
            s->anchor = rs->anchor;
            s->safeArea = rs->safeArea;
            s->lit = rs->lit;
            s->lightLayers = rs->lightLayers;
            // The look of the owner's sprite goes to every layer. NOT copied: the pictures laid out like the BASE sheet (normalMap,
            // heightMap, emissiveMap), which do not fit the sheet of an item; normalFrom "sprite" makes the normals from each layer's own picture.
            s->material = rs->material;
            s->materialParams = rs->materialParams;
            s->emissive = rs->emissive;
            s->emissiveIntensity = rs->emissiveIntensity;
            s->rimColor = rs->rimColor;
            s->rimIntensity = rs->rimIntensity;
            s->rimWidth = rs->rimWidth;
            s->normalFrom = rs->normalFrom;
            s->normalStrength = rs->normalStrength;
            // Every layer sits on the owner (local 0). Their order is not in their position: the renderer draws the layers of one
            // character as a block, by the slot's rank (scene2d.cpp, dressed_layer_block), so rotation, a negative scale or another
            // character at the same y never change it.
            if (Transform* t = world.get<Transform>(l.entity)) {
                if (t->position.x != 0.0f || t->position.y != 0.0f || t->position.z != 0.0f)
                    t->position = Vec3{0, 0, 0};
            }
        }
    }

    // Brings the layers to rt.resolved.layers: keeps what is the same, rebuilds the item that changed, destroys the slots that went.
    static void reconcile(World& world, CharacterAppearanceCache* cache, CharacterAppearanceRuntime& rt, Entity owner) {
        std::vector<CharacterLayerState> next;
        next.reserve(rt.resolved.layers.size());
        for (const KitLayer& d : rt.resolved.layers) {
            const KitItem* item = rt.kit->find_item(d.item);
            if (!item) continue;
            CharacterLayerState l;
            auto old = std::find_if(rt.layers.begin(), rt.layers.end(),
                                    [&](const CharacterLayerState& x) { return x.slot == d.slot; });
            const bool reuse = old != rt.layers.end() && layer_alive(world, *old);
            if (reuse) {
                l = std::move(*old);
                old->entity = kNullEntity;  // handed over: clear_unused below must not destroy it
            }
            // A changed item or ramp, a sheet that the kit now names differently (hot reload), or a kit file that was reloaded (its ramp
            // colours may have changed under the same names).
            if (!reuse || l.item != d.item || l.ramp != d.ramp || l.sheet != item->sheet || rt.kitReloaded)
                build_texture(world, cache, rt, owner, *item, item->sheet, d.ramp, l);
            l.slot = d.slot;
            l.item = d.item;
            l.ramp = d.ramp;
            if (!reuse) {
                const std::string rootId = world.id_of(owner);
                l.entity = world.create(d.slot, rootId + "_" + d.slot);
                world.set_parent(l.entity, owner);
                world.info(l.entity).streamedProxy = true;
                world.add<Sprite>(l.entity);
            }
            next.push_back(std::move(l));
        }
        for (const CharacterLayerState& gone : rt.layers)  // the slots that are no longer drawn
            if (!gone.entity.is_null() && world.alive(gone.entity) && !world.pending_destroy(gone.entity))
                world.destroy(gone.entity);
        rt.layers = std::move(next);
        rt.kitReloaded = false;
        rt.dressed = !rt.layers.empty();
    }

    // ---- mode `rig`: one sprite `<bone>_art_<slot>` per picture of KitResolved::bones, under its bone ------------------------------

    // The Bone2D entities under `e` by name (the first in hierarchy order wins), the engine's own layers left out. `order` lists the
    // same bones in hierarchy order (parent before child, siblings in their order), which the layers are made in.
    static void collect_bones(const World& world, Entity e, std::unordered_map<std::string, Entity>& out,
                              std::vector<std::pair<std::string, Entity>>& order) {
        for (Entity c : world.children(e)) {
            if (world.info(c).streamedProxy) continue;
            if (world.has<Bone2D>(c) && out.emplace(world.info(c).name, c).second)
                order.emplace_back(world.info(c).name, c);
            collect_bones(world, c, out, order);
        }
    }

    // The entities under `e`, the engine's own layers included: the rig is looked at again when this changes.
    static std::size_t count_entities(const World& world, Entity e) {
        std::size_t n = 0;
        for (Entity c : world.children(e)) n += 1 + count_entities(world, c);
        return n;
    }

    // A rig that lacks a bone or a `<bone>_art` is looked at again every this many frames even when no entity came or went (a bone that was
    // renamed), and at once when the number of entities under the owner changes.
    static constexpr std::int32_t kRigRetryFrames = 60;

    // The prefab's own `<bone>_art` under `bone`: a child with a Sprite named `<name>_art`.
    static Entity find_art(const World& world, Entity bone, const std::string& name) {
        const std::string want = name + "_art";
        for (Entity c : world.children(bone))
            if (!world.info(c).streamedProxy && world.info(c).name == want && world.has<Sprite>(c)) return c;
        return kNullEntity;
    }

    // Tells the renderer which entities are layers (their sort block) and which `<bone>_art` stay undrawn.
    static void mark_rig(World& world, CharacterAppearanceRuntime& rt, Entity owner) {
        unmark(world, rt);
        auto& marks = character_appearance_store(world).rigMarks;
        for (const CharacterLayerState& l : rt.rigLayers) {
            if (!layer_alive(world, l)) continue;
            marks[l.entity.index] =
                CharacterRigMark{l.entity, (std::uint64_t(owner.index) + 1) << 32 | std::uint64_t(l.rank), false};
            rt.marked.push_back(l.entity);
        }
        for (Entity a : rt.hiddenArts) {
            marks[a.index] = CharacterRigMark{a, 0, true};
            rt.marked.push_back(a);
        }
    }

    // Brings the rig layers to rt.resolved.bones: keeps what is the same, rebuilds the picture that changed, destroys what went. The
    // layers are made in the order of the hierarchy (the prefab's order), so two parts of one `layer` keep it in the y sort's tie.
    static void reconcile_rig(World& world, CharacterAppearanceCache* cache, CharacterAppearanceRuntime& rt,
                              Entity owner) {
        std::unordered_map<std::string, Entity> bones;
        std::vector<std::pair<std::string, Entity>> order;
        collect_bones(world, owner, bones, order);
        std::unordered_map<std::string, std::uint32_t> rankOf;  // slot -> 1 for the slot drawn first
        std::unordered_map<std::string, std::string> rampOf;
        for (std::size_t i = 0; i < rt.resolved.layers.size(); ++i) {
            rankOf[rt.resolved.layers[i].slot] = std::uint32_t(i + 1);
            rampOf[rt.resolved.layers[i].slot] = rt.resolved.layers[i].ramp;
        }

        const std::string rootId = world.id_of(owner);
        std::vector<CharacterLayerState> next;
        std::vector<Entity> hidden;
        rt.rigRetry = false;
        for (const auto& [bone, boneEntity] : order) {
            const auto wanted = rt.resolved.bones.find(bone);
            if (wanted == rt.resolved.bones.end()) continue;
            const Entity art = find_art(world, boneEntity, bone);
            if (art.is_null()) {
                warn_once_lazy(world, rt, owner, "rig art\n" + bone, [&] {
                    return std::format(
                        "the bone '{}' has no child '{}_art' with a Sprite: the layers copy their place, size, pivot "
                        "and draw order from it, so nothing is drawn for this bone.",
                        bone, bone);
                });
                rt.rigRetry = true;
                continue;
            }
            bool artHidden = false;  // the art stays drawn unless this bone gets at least one layer
            for (const KitBoneLayer& part : wanted->second) {
                const KitItem* item = rt.kit->find_item(part.item);
                if (!item) continue;
                const std::string& ramp = rampOf[part.slot];
                CharacterLayerState l;
                auto old = std::find_if(rt.rigLayers.begin(), rt.rigLayers.end(), [&](const CharacterLayerState& x) {
                    return x.bone == bone && x.slot == part.slot && !x.entity.is_null();
                });
                const bool reuse =
                    old != rt.rigLayers.end() && layer_alive(world, *old) && old->boneEntity == boneEntity;
                if (reuse) {
                    l = std::move(*old);
                    old->entity = kNullEntity;  // handed over: the loop below must not destroy it
                }
                if (!reuse || l.item != part.item || l.ramp != ramp || l.sheet != part.image || rt.kitReloaded)
                    build_texture(world, cache, rt, owner, *item, part.image, ramp, l);
                l.bone = bone;
                l.slot = part.slot;
                l.item = part.item;
                l.ramp = ramp;
                l.boneEntity = boneEntity;
                l.artEntity = art;
                l.rank = rankOf[part.slot];
                if (!reuse) {
                    const std::string name = bone + "_art_" + part.slot;
                    l.entity = world.create(name, rootId + "_" + name);
                    world.set_parent(l.entity, boneEntity);
                    world.info(l.entity).streamedProxy = true;
                    world.add<Sprite>(l.entity);
                }
                next.push_back(std::move(l));
                if (!artHidden) {
                    artHidden = true;
                    hidden.push_back(art);
                }
            }
        }
        // A bone the kit names that the owner does not have (the map is alphabetical: the messages come in a stable order).
        for (const auto& [bone, parts] : rt.resolved.bones) {
            if (bones.count(bone)) continue;
            warn_once_lazy(world, rt, owner, "rig bone\n" + bone, [&] {
                std::vector<std::string> boneNames;
                for (const auto& [name, e] : order) boneNames.push_back(name);
                std::sort(boneNames.begin(), boneNames.end());
                return std::format("the kit \"{}\" dresses the bone '{}', which this entity does not have (a Bone2D "
                                   "entity of that name under it): its pictures are not drawn. {}",
                                   rt.kitPath, bone, did_you_mean(bone, boneNames));
            });
            rt.rigRetry = true;
        }
        for (const CharacterLayerState& gone : rt.rigLayers)
            if (!gone.entity.is_null() && world.alive(gone.entity) && !world.pending_destroy(gone.entity))
                world.destroy(gone.entity);
        rt.rigLayers = std::move(next);
        rt.hiddenArts = std::move(hidden);
        rt.kitReloaded = false;
        rt.rigSeen = count_entities(world, owner);
        rt.rigRetryFrames = 0;
        mark_rig(world, rt, owner);
    }

    // `dst = src` only when they differ: a string or a Json is not copied in every step for nothing.
    template <class T>
    static void set_if(T& dst, const T& src) {
        if (!(dst == src)) dst = src;
    }

    // The SpriteSkin of the art on its layer: the same bones (by name: the layer hangs from the same bone as the art, so they resolve to
    // the same entities), weights, outline and bind pose, so the layer deforms as the art does. Only while the art's skin is BOUND: a
    // layer with bones and no bind pose would be bound by bind_pending_skins to the pose the bones have now (an animated one), not to the
    // pose the art was authored in. An art that has no bound skin gives its layer none.
    static void sync_skin(World& world, Entity layer, Entity art) {
        const SpriteSkin* as = world.get<SpriteSkin>(art);
        if (!as || !skin_is_bound(world, art)) {
            if (world.has<SpriteSkin>(layer)) world.remove<SpriteSkin>(layer);
            return;
        }
        SpriteSkin* ls = world.get<SpriteSkin>(layer);
        if (!ls) ls = &world.add<SpriteSkin>(layer);
        set_if(ls->bones, as->bones);
        set_if(ls->weights, as->weights);
        set_if(ls->bindPose, as->bindPose);
        ls->outline = as->outline;
        ls->outlineDetail = as->outlineDetail;
    }

    // The place and the look of the prefab's `<bone>_art` on every layer under it (the same fields as sync_layers copies from the
    // owner's Sprite): a clip, a script or a tint that changes the art changes the layers.
    static void sync_rig(World& world, CharacterAppearanceRuntime& rt) {
        for (CharacterLayerState& l : rt.rigLayers) {
            if (!layer_alive(world, l) || !world.alive(l.artEntity)) continue;
            Sprite* s = world.get<Sprite>(l.entity);
            const Sprite* a = world.get<Sprite>(l.artEntity);
            if (!s || !a) continue;
            if (s->texture != l.texture) s->texture = l.texture;
            s->region = a->region;
            s->pivot = a->pivot;
            s->size = a->size;
            s->color = a->color;
            s->flipX = a->flipX;
            s->flipY = a->flipY;
            s->layer = a->layer;
            s->space = a->space;
            s->pixelArt = a->pixelArt;
            s->blend = a->blend;
            s->anchor = a->anchor;
            s->safeArea = a->safeArea;
            s->slice = a->slice;
            s->skew = a->skew;
            s->lit = a->lit;
            s->lightLayers = a->lightLayers;
            set_if(s->material, a->material);
            set_if(s->materialParams, a->materialParams);
            s->emissive = a->emissive;
            s->emissiveIntensity = a->emissiveIntensity;
            s->rimColor = a->rimColor;
            s->rimIntensity = a->rimIntensity;
            s->rimWidth = a->rimWidth;
            s->normalFrom = a->normalFrom;
            s->normalStrength = a->normalStrength;
            // The mesh of a deformable art (the grid the skin deforms, its offsets and colours).
            s->meshColumns = a->meshColumns;
            s->meshRows = a->meshRows;
            set_if(s->vertexOffsets, a->vertexOffsets);
            set_if(s->vertexColors, a->vertexColors);
            sync_skin(world, l.entity, l.artEntity);
            // The layer sits where the art does (same parent, same local transform), so the renderer's y sort puts them at the same
            // place; the block of the store orders the layers of one character within it.
            Transform* t = world.get<Transform>(l.entity);
            const Transform* at = world.get<Transform>(l.artEntity);
            if (t && at && (t->position != at->position || t->rotation != at->rotation || t->scale != at->scale)) {
                t->position = at->position;
                t->rotation = at->rotation;
                t->scale = at->scale;
            }
        }
    }

    // The kit of `c`: the loaded one, or null (said once). `changed` is set when the layers must be resolved again.
    static void load(World& world, const CharacterAppearance& c, CharacterAppearanceRuntime& rt, Entity e,
                     bool checkFiles, StampMemo& memo, bool& changed) {
        const bool first = !rt.kitTried || rt.kitPath != c.kit;
        if (!first && !checkFiles) return;  // the kit is looked at again once per frame (checkFiles), not in every step
        if (first) {
            rt.kitTried = true;
            rt.kitPath = c.kit;
            rt.failedStamp.clear();
            rt.kitStamp.clear();
            if (rt.kit) changed = true;
            rt.kit.reset();
        }
        if (c.kit.empty()) {
            warn_once(world, rt, e,
                      "`kit` is empty. Set it to the path of a *.kit.json, e.g. \"assets/hero/hero.kit.json\" (docs: "
                      "animation/ANIMATION_KITS.md).");
            return;
        }
        const std::string& stamp = stamp_of(memo, c.kit).text;
        // The file is the one that was loaded (or the one that failed, said already): nothing to read, load_kit is not called.
        if (!first && (stamp == rt.kitStamp || stamp == rt.failedStamp)) return;
        std::vector<KitIssue> issues;
        auto loaded = load_kit(c.kit, &issues);
        if (!loaded) {
            rt.failedStamp = stamp;
            warn_once(world, rt, e,
                      std::format("the kit \"{}\" does not load: {}{}", c.kit, loaded.error().message,
                                  loaded.error().hint.empty() ? "" : " (hint: " + loaded.error().hint + ")"));
            return;  // an earlier good kit (rt.kit) keeps dressing the character
        }
        rt.failedStamp.clear();
        rt.kitStamp = stamp;
        if (rt.kit != *loaded) {
            if (rt.kit) rt.kitReloaded = true;
            rt.kit = *loaded;
            changed = true;
        }
    }

    static void update_entity(World& world, CharacterAppearanceCache* cache, Entity e, CharacterAppearance& c,
                              CharacterAppearanceRuntime& rt, bool checkFiles, StampMemo& memo) {
        bool changed = !rt.built;
        load(world, c, rt, e, checkFiles, memo, changed);
        if (!rt.kit) {
            if (rt.dressed || !rt.layers.empty() || !rt.rigLayers.empty()) clear_layers(world, rt);
            return;
        }
        const bool rig = rt.kit->mode == KitMode::Rig;
        // A kit file that changed its mode: what the other mode made goes.
        if (rig ? (rt.dressed || !rt.layers.empty()) : !rt.rigLayers.empty()) {
            if (rig)
                clear_frames_layers(world, rt);
            else
                clear_rig_layers(world, rt);
            changed = true;
        }
        if (!rig) {
            const Sprite* rs = world.get<Sprite>(e);
            if (!rs) {
                warn_once(
                    world, rt, e,
                    std::format("the entity has no Sprite, so it has no animator to follow and nothing is dressed. Add "
                                "a Sprite "
                                "whose texture is the kit's base sheet (\"{}\") and, to play clips, a SpriteAnimator.",
                                rt.kit->sheet));
                if (!rt.layers.empty()) clear_layers(world, rt);
                return;
            }
            if (fs::normalize(rs->texture) != fs::normalize(rt.kit->sheet))
                warn_once(world, rt, e,
                          std::format("Sprite.texture is \"{}\" but the kit's base sheet is \"{}\": the clips and the "
                                      "grid of the layers "
                                      "come from the sheet of Sprite.texture, so set it to the kit's sheet.",
                                      rs->texture, rt.kit->sheet));
        }
        if (c.items != rt.itemsKey || c.ramps != rt.rampsKey || c.seed != rt.seed) {
            rt.itemsKey = c.items;
            rt.rampsKey = c.ramps;
            rt.seed = c.seed;
            changed = true;
        }
        // A layer entity that was destroyed by someone else (a script) is made again; so is a rig layer whose bone or `<bone>_art` went,
        // and a rig that lacked a bone or an art is looked at again when the entities under the owner change, or every kRigRetryFrames
        // frames (its prefab may still be filling).
        for (const CharacterLayerState& l : rt.layers)
            if (!layer_alive(world, l)) changed = true;
        for (const CharacterLayerState& l : rt.rigLayers)
            if (!layer_alive(world, l) || !world.alive(l.boneEntity) || !world.alive(l.artEntity)) changed = true;
        if (rig && rt.rigRetry && checkFiles &&
            (++rt.rigRetryFrames >= kRigRetryFrames || count_entities(world, e) != rt.rigSeen))
            changed = true;
        // A picture that was recoloured, or that failed to be (recolorWanted), and has changed on disk is recoloured again.
        if (checkFiles && cache) {
            for (auto* layers : {&rt.layers, &rt.rigLayers})
                for (CharacterLayerState& l : *layers)
                    if (l.recolorWanted && stamp_of(memo, l.sheet).mtime != l.sheetMtime) {
                        l.item.clear();  // the layer is built again below
                        changed = true;
                    }
        }
        if (changed || !rt.built) {
            std::vector<std::string> problems;
            const KitAppearance want = character_appearance_of(c, *rt.kit, &problems);
            rt.resolved = kit_resolve(*rt.kit, want);
            problems.insert(problems.end(), rt.resolved.problems.begin(), rt.resolved.problems.end());
            for (const std::string& p : problems) warn_once(world, rt, e, p);
            if (rig)
                reconcile_rig(world, cache, rt, e);
            else
                reconcile(world, cache, rt, e);
            rt.built = true;
        }
        if (rig)
            sync_rig(world, rt);
        else
            sync_layers(world, e, rt);
    }

    static void run(World& world, CharacterAppearanceCache* cache, bool checkFiles) {
        CharacterAppearanceStore& store = character_appearance_store(world);
        if (cache) ++cache->pass_;
        StampMemo memo;  // the files looked at in this pass
        // A state only the store holds belongs to a component that was removed (or whose entity went): its layers go.
        for (std::size_t i = 0; i < store.all.size();) {
            if (store.all[i].use_count() > 1) {
                ++i;
                continue;
            }
            clear_layers(world, *store.all[i]);
            store.all.erase(store.all.begin() + std::ptrdiff_t(i));
        }
        for (Entity e : world.entities_with(&World::type_of<CharacterAppearance>())) {
            CharacterAppearance* c = world.get<CharacterAppearance>(e);
            if (!c || world.pending_destroy(e)) continue;
            CharacterAppearanceRuntime& rt = *c->rt;
            rt.owner = e;
            if (!rt.registered) {
                rt.registered = true;
                store.all.push_back(c->rt);
            }
            if (!c->enabled) {
                if (rt.dressed || !rt.layers.empty() || !rt.rigLayers.empty()) clear_layers(world, rt);
                continue;
            }
            if (!world.active_in_hierarchy(e)) continue;  // the layers are its children: they are off with it
            update_entity(world, cache, e, *c, rt, checkFiles, memo);
        }
        if (!cache) return;
        // The textures a layer shows stay. Past kMaxCached the others go, the least recently used first.
        for (const auto& rtp : store.all)
            for (const auto* layers : {&rtp->layers, &rtp->rigLayers})
                for (const CharacterLayerState& l : *layers)
                    if (!l.recolorKey.empty()) {
                        auto it = cache->entries_.find(l.recolorKey);
                        if (it != cache->entries_.end()) it->second.lastUse = cache->pass_;
                    }
        if (cache->entries_.size() > CharacterAppearanceCache::kMaxCached) {
            std::vector<std::pair<std::uint64_t, std::string>>
                idle;  // (last pass that used it, key): a total order, no clock
            for (const auto& [key, entry] : cache->entries_)
                if (entry.lastUse != cache->pass_) idle.emplace_back(entry.lastUse, key);
            std::sort(idle.begin(), idle.end());
            for (const auto& [use, key] : idle) {
                if (cache->entries_.size() <= CharacterAppearanceCache::kMaxCached) break;
                auto it = cache->entries_.find(key);
                if (cache->host_) cache->host_->destroy_texture(it->second.texture);
                character_appearance_store(world).textureSources.erase(it->second.texture);
                cache->entries_.erase(it);
            }
        }
    }
};

void update_character_appearance(World& world, CharacterAppearanceCache* cache, bool checkFiles) {
    CharacterAppearanceSystem::run(world, cache, checkFiles);
}

}  // namespace fa
