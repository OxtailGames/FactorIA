#include "fa/runtime/character_appearance.h"

#include <algorithm>
#include <format>
#include <unordered_map>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/render/renderer.h"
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

    static bool layer_alive(const World& world, const CharacterLayerState& l) {
        return !l.entity.is_null() && world.alive(l.entity) && !world.pending_destroy(l.entity);
    }

    static void clear_layers(World& world, CharacterAppearanceRuntime& rt) {
        for (const CharacterLayerState& l : rt.layers)
            if (!l.entity.is_null() && world.alive(l.entity) && !world.pending_destroy(l.entity))
                world.destroy(l.entity);
        rt.layers.clear();
        rt.dressed = false;
        rt.built = false;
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
        out.texW = it->second.width;
        out.texH = it->second.height;
        out.sizeKnown = true;
        return true;
    }

    // Gives `l` the texture of its item: the recoloured one when it has a ramp, else the sheet.
    static void build_texture(World& world, CharacterAppearanceCache* cache, CharacterAppearanceRuntime& rt,
                              Entity owner, const KitItem& item, const std::string& rampName, CharacterLayerState& l) {
        l.sheet = item.sheet;
        l.texture = item.sheet;
        l.recolorKey.clear();
        l.sizeKnown = false;
        l.sheetMtime = -1;
        l.recolorWanted = false;
        if (rampName.empty() || !cache) return;
        const KitRamp* ramp = nullptr;
        for (const KitRamp& r : item.ramps)
            if (r.name == rampName) ramp = &r;
        if (!ramp) return;  // kit_resolve has already said so
        l.sheetMtime = fs::modified_time(item.sheet);
        l.recolorWanted = true;  // also after a failure: the file is looked at again when it changes
        std::string why;
        if (!recolor(world, *cache, item.sheet, *ramp, l.sheetMtime, l, why) && !why.empty())
            warn_once(world, rt, owner,
                      std::format(
                          "cannot recolour '{}' of item '{}' with ramp '{}': {} The layer shows the picture as drawn.",
                          item.sheet, item.id, rampName, why),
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
                build_texture(world, cache, rt, owner, *item, d.ramp, l);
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
        if ((*loaded)->mode == KitMode::Rig) {
            warn_once(world, rt, e,
                      std::format(
                          "the kit \"{}\" is a rig kit (mode \"rig\"): dressing rigs comes in a later step of M106.4, "
                          "so nothing is dressed. Use a kit of mode \"frames\" for now.",
                          c.kit));
            if (rt.kit) changed = true;
            rt.kit.reset();
            return;
        }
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
            if (rt.dressed || !rt.layers.empty()) clear_layers(world, rt);
            return;
        }
        const Sprite* rs = world.get<Sprite>(e);
        if (!rs) {
            warn_once(
                world, rt, e,
                std::format(
                    "the entity has no Sprite, so it has no animator to follow and nothing is dressed. Add a Sprite "
                    "whose texture is the kit's base sheet (\"{}\") and, to play clips, a SpriteAnimator.",
                    rt.kit->sheet));
            if (!rt.layers.empty()) clear_layers(world, rt);
            return;
        }
        if (fs::normalize(rs->texture) != fs::normalize(rt.kit->sheet))
            warn_once(
                world, rt, e,
                std::format(
                    "Sprite.texture is \"{}\" but the kit's base sheet is \"{}\": the clips and the grid of the layers "
                    "come from the sheet of Sprite.texture, so set it to the kit's sheet.",
                    rs->texture, rt.kit->sheet));
        if (c.items != rt.itemsKey || c.ramps != rt.rampsKey || c.seed != rt.seed) {
            rt.itemsKey = c.items;
            rt.rampsKey = c.ramps;
            rt.seed = c.seed;
            changed = true;
        }
        // A layer entity that was destroyed by someone else (a script) is made again.
        for (const CharacterLayerState& l : rt.layers)
            if (!layer_alive(world, l)) changed = true;
        // A picture that was recoloured, or that failed to be (recolorWanted), and has changed on disk is recoloured again.
        if (checkFiles && cache)
            for (CharacterLayerState& l : rt.layers)
                if (l.recolorWanted && stamp_of(memo, l.sheet).mtime != l.sheetMtime) {
                    l.item.clear();  // the layer is built again below
                    changed = true;
                }
        if (changed || !rt.built) {
            std::vector<std::string> problems;
            const KitAppearance want = character_appearance_of(c, *rt.kit, &problems);
            rt.resolved = kit_resolve(*rt.kit, want);
            problems.insert(problems.end(), rt.resolved.problems.begin(), rt.resolved.problems.end());
            for (const std::string& p : problems) warn_once(world, rt, e, p);
            reconcile(world, cache, rt, e);
            rt.built = true;
        }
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
                if (rt.dressed || !rt.layers.empty()) clear_layers(world, rt);
                continue;
            }
            if (!world.active_in_hierarchy(e)) continue;  // the layers are its children: they are off with it
            update_entity(world, cache, e, *c, rt, checkFiles, memo);
        }
        if (!cache) return;
        // The textures a layer shows stay. Past kMaxCached the others go, the least recently used first.
        for (const auto& rtp : store.all)
            for (const CharacterLayerState& l : rtp->layers)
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
                cache->entries_.erase(it);
            }
        }
    }
};

void update_character_appearance(World& world, CharacterAppearanceCache* cache, bool checkFiles) {
    CharacterAppearanceSystem::run(world, cache, checkFiles);
}

}  // namespace fa
