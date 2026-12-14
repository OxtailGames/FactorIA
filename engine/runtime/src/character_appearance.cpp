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
    // Layers of one character are ordered by a tiny offset of their local y (the renderer sorts equal layers by y, lower y on top).
    static constexpr float kRankStep = 0.01f;

    static void warn_once(World& world, CharacterAppearanceRuntime& rt, Entity e, const std::string& message) {
        if (rt.warned.insert(message).second)
            FA_WARN("scene", "entity '{}': CharacterAppearance: {}", world.id_of(e), message);
    }

    static bool layer_alive(const World& world, const CharacterLayerState& l) {
        return !l.entity.is_null() && world.alive(l.entity) && !world.pending_destroy(l.entity);
    }

    static void clear_layers(World& world, CharacterAppearanceRuntime& rt) {
        for (const CharacterLayerState& l : rt.layers)
            if (!l.entity.is_null() && world.alive(l.entity) && !world.pending_destroy(l.entity)) world.destroy(l.entity);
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
                why = std::format("the picture '{}' is {}x{} pixels and a recoloured picture can be at most {}x{}.", sheet,
                                  img.width, img.height, kMaxSide, kMaxSide);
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
            it = cache.entries_.emplace(key, CharacterAppearanceCache::Entry{std::move(id), img.width, img.height, 0}).first;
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
    static void build_texture(World& world, CharacterAppearanceCache* cache, CharacterAppearanceRuntime& rt, Entity owner,
                              const KitItem& item, const std::string& rampName, CharacterLayerState& l) {
        l.sheet = item.sheet;
        l.texture = item.sheet;
        l.recolorKey.clear();
        l.sizeKnown = false;
        l.sheetMtime = -1;
        if (rampName.empty() || !cache) return;
        const KitRamp* ramp = nullptr;
        for (const KitRamp& r : item.ramps)
            if (r.name == rampName) ramp = &r;
        if (!ramp) return;  // kit_resolve has already said so
        l.sheetMtime = fs::modified_time(item.sheet);
        std::string why;
        if (!recolor(world, *cache, item.sheet, *ramp, l.sheetMtime, l, why) && !why.empty())
            warn_once(world, rt, owner,
                      std::format("cannot recolour '{}' of item '{}' with ramp '{}': {} The layer shows the picture as drawn.",
                                  item.sheet, item.id, rampName, why));
    }

    // The frame of the owner's animator on every layer.
    static void sync_layers(World& world, Entity owner, CharacterAppearanceRuntime& rt) {
        const Sprite* rs = world.get<Sprite>(owner);
        if (!rs) return;
        const SpriteAnimator* anim = world.get<SpriteAnimator>(owner);
        SpriteAnimPlan plan;
        if (anim) plan = resolve_sprite_animator(*anim, rs->texture, rs->texture.empty() ? nullptr : assets::sheet(rs->texture));
        const Vec2 pivot = anim ? sprite_effective_pivot(*rs, *anim, plan) : rs->pivot;
        for (std::size_t i = 0; i < rt.layers.size(); ++i) {
            CharacterLayerState& l = rt.layers[i];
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
            if (Transform* t = world.get<Transform>(l.entity)) {
                // Later layers are in front: equal Sprite.layer sorts by y, and a lower y draws on top.
                const float y = -kRankStep * float(i);
                if (t->position.x != 0.0f || t->position.y != y || t->position.z != 0.0f) t->position = Vec3{0, y, 0};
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
            if (!reuse || l.item != d.item || l.ramp != d.ramp) build_texture(world, cache, rt, owner, *item, d.ramp, l);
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
        rt.dressed = !rt.layers.empty();
    }

    // The kit of `c`: the loaded one, or null (said once). `changed` is set when the layers must be resolved again.
    static void load(World& world, const CharacterAppearance& c, CharacterAppearanceRuntime& rt, Entity e, bool checkFiles,
                     bool& changed) {
        const bool first = !rt.kitTried || rt.kitPath != c.kit;
        if (!first && !checkFiles) return;  // the kit is looked at again once per frame (checkFiles), not in every step
        if (first) {
            rt.kitTried = true;
            rt.kitPath = c.kit;
            rt.failedStamp.clear();
            if (rt.kit) changed = true;
            rt.kit.reset();
        }
        if (c.kit.empty()) {
            warn_once(world, rt, e,
                      "`kit` is empty. Set it to the path of a *.kit.json, e.g. \"assets/hero/hero.kit.json\" (docs: "
                      "animation/ANIMATION_KITS.md).");
            return;
        }
        const std::string stamp = std::to_string(fs::modified_time(c.kit)) + ":" + std::to_string(fs::file_size(c.kit));
        if (!rt.failedStamp.empty() && rt.failedStamp == stamp) return;  // the same broken file: said already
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
        if ((*loaded)->mode == KitMode::Rig) {
            warn_once(world, rt, e,
                      std::format("the kit \"{}\" is a rig kit (mode \"rig\"): dressing rigs comes in a later step of M106.4, "
                                  "so nothing is dressed. Use a kit of mode \"frames\" for now.",
                                  c.kit));
            if (rt.kit) changed = true;
            rt.kit.reset();
            return;
        }
        if (rt.kit != *loaded) {
            rt.kit = *loaded;
            changed = true;
        }
    }

    static void update_entity(World& world, CharacterAppearanceCache* cache, Entity e, CharacterAppearance& c,
                              CharacterAppearanceRuntime& rt, bool checkFiles) {
        bool changed = !rt.built;
        load(world, c, rt, e, checkFiles, changed);
        if (!rt.kit) {
            if (rt.dressed || !rt.layers.empty()) clear_layers(world, rt);
            return;
        }
        const Sprite* rs = world.get<Sprite>(e);
        if (!rs) {
            warn_once(world, rt, e,
                      std::format("the entity has no Sprite, so it has no animator to follow and nothing is dressed. Add a Sprite "
                                  "whose texture is the kit's base sheet (\"{}\") and, to play clips, a SpriteAnimator.",
                                  rt.kit->sheet));
            if (!rt.layers.empty()) clear_layers(world, rt);
            return;
        }
        if (fs::normalize(rs->texture) != fs::normalize(rt.kit->sheet))
            warn_once(world, rt, e,
                      std::format("Sprite.texture is \"{}\" but the kit's base sheet is \"{}\": the clips and the grid of the layers "
                                  "come from the sheet of Sprite.texture, so set it to the kit's sheet.",
                                  rs->texture, rt.kit->sheet));
        const std::string itemsKey = c.items.dump(), rampsKey = c.ramps.dump();
        if (itemsKey != rt.itemsKey || rampsKey != rt.rampsKey || c.seed != rt.seed) {
            rt.itemsKey = itemsKey;
            rt.rampsKey = rampsKey;
            rt.seed = c.seed;
            changed = true;
        }
        // A layer entity that was destroyed by someone else (a script) is made again.
        for (const CharacterLayerState& l : rt.layers)
            if (!layer_alive(world, l)) changed = true;
        // A picture that was recoloured and has changed on disk is recoloured again.
        if (checkFiles && cache)
            for (CharacterLayerState& l : rt.layers)
                if (!l.recolorKey.empty() && fs::modified_time(l.sheet) != l.sheetMtime) {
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
            update_entity(world, cache, e, *c, rt, checkFiles);
        }
        if (!cache) return;
        // The textures a layer shows stay; the others go when there are more than kMaxCached.
        for (const auto& rtp : store.all)
            for (const CharacterLayerState& l : rtp->layers)
                if (!l.recolorKey.empty()) {
                    auto it = cache->entries_.find(l.recolorKey);
                    if (it != cache->entries_.end()) it->second.lastUse = cache->pass_;
                }
        if (cache->entries_.size() > CharacterAppearanceCache::kMaxCached)
            for (auto it = cache->entries_.begin(); it != cache->entries_.end();) {
                if (it->second.lastUse == cache->pass_) {
                    ++it;
                    continue;
                }
                if (cache->host_) cache->host_->destroy_texture(it->second.texture);
                it = cache->entries_.erase(it);
            }
    }
};

void update_character_appearance(World& world, CharacterAppearanceCache* cache, bool checkFiles) {
    CharacterAppearanceSystem::run(world, cache, checkFiles);
}

}  // namespace fa
