// The runtime system of CharacterAppearance (fa/scene/character_appearance.h, docs/animation/ANIMATION_KITS.md, "At runtime").
//
// For every active entity with a CharacterAppearance it resolves the kit (kit_resolve, or kit_random from the seed) and keeps ONE child
// entity per visible slot, named after the slot, with a Sprite of the item's sheet. The children are made and destroyed by this
// system (EntityInfo::streamedProxy: never saved, never listed) and only what changes is rebuilt. A kit of mode "rig" does the same on the
// root of an instance of the kit's rig prefab: a child `<bone>_art_<slot>` under each bone (same box, pivot and draw order as the prefab's
// own `<bone>_art`, which the renderer then skips: the store's rigMarks, nothing of the rig is edited). Each layer takes the clip frame of the
// SpriteAnimator of the owner (its region, its pivot), so the layers never drift apart, also when an item changes in the middle of a clip.
// A layer with a ramp shows the item's picture recoloured pixel by pixel (kit_ramp_color) as a run-time texture of the renderer,
// made once per (picture, ramp, modification time) and shared by every entity. No clock, no rand(): the same kit, items and seed
// always build the same layers, with and without a renderer (without one the layers show the sheets as drawn).
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <unordered_map>

#include "fa/core/image.h"
#include "fa/scene/world.h"

namespace fa {

class Renderer;

// How a recoloured picture becomes a texture. The engine's host (RendererTextureHost) uses the renderer's run-time textures; a test
// can give its own. No host (headless run): the recolour is skipped and the layer shows the sheet as drawn.
class CharacterTextureHost {
public:
    virtual ~CharacterTextureHost() = default;
    // The id to put in Sprite.texture, or "" (and *error) when it cannot be made.
    virtual std::string create_texture(const Image& image, std::string* error) = 0;
    virtual void destroy_texture(const std::string& id) = 0;
    // Like create_texture, for a picture a Decal shows (Footprints): the host keeps whatever the decal atlas needs to read it (the
    // renderer keeps a CPU copy). The default is create_texture.
    virtual std::string create_decal_texture(const Image& image, std::string* error) {
        return create_texture(image, error);
    }
};

// The host that makes the textures in `renderer` (read at call time: no renderer, no texture).
class RendererTextureHost final : public CharacterTextureHost {
public:
    explicit RendererTextureHost(const std::unique_ptr<Renderer>& renderer) : renderer_(renderer) {}
    std::string create_texture(const Image& image, std::string* error) override;
    std::string create_decal_texture(const Image& image, std::string* error) override;
    void destroy_texture(const std::string& id) override;

private:
    const std::unique_ptr<Renderer>& renderer_;
};

// The recoloured textures, shared by every entity of the engine, keyed by (picture, ramp, modification time of the picture).
// The cache keeps up to kMaxCached textures. Past that, the ones no layer shows go, the least recently used first (a count of passes,
// never a clock); a texture a layer shows is never dropped, so a scene that wears more than kMaxCached recoloured pictures keeps them all.
class CharacterAppearanceCache {
public:
    static constexpr std::size_t kMaxCached = 64;
    explicit CharacterAppearanceCache(CharacterTextureHost* host = nullptr);
    ~CharacterAppearanceCache();
    CharacterAppearanceCache(const CharacterAppearanceCache&) = delete;
    CharacterAppearanceCache& operator=(const CharacterAppearanceCache&) = delete;

    void set_host(CharacterTextureHost* host) { host_ = host; }
    std::size_t entries() const { return entries_.size(); }
    // Pictures recoloured so far (tests: "shared between entities" is one recolour for many layers).
    std::size_t recolors() const { return recolors_; }

private:
    friend struct CharacterAppearanceSystem;
    struct Entry {
        std::string texture;  // "runtime:N"
        int width = 0, height = 0;
        std::uint64_t lastUse = 0;
    };
    CharacterTextureHost* host_ = nullptr;
    std::unordered_map<std::string, Entry> entries_;
    std::uint64_t pass_ = 0;
    std::size_t recolors_ = 0;
    std::uint64_t id_ =
        0;  // unique per cache (never reused): the World's alias table says which cache made its textures
};

// One pass over every CharacterAppearance of `world`: removes the layers of a component that was removed or disabled, resolves and
// rebuilds what changed, and gives every layer the frame of its owner's animator. Call it right AFTER update_sprite_animators (the
// engine does, in the fixed step and in settle_visuals), so a layer shows the frame the animator has just chosen.
// `cache` null: no recolour (the layers show the sheets as drawn). `checkFiles`: also look at the kit file and at the pictures of the
// recoloured layers again (a file stat each); the engine passes true once per frame and false in the fixed steps.
void update_character_appearance(World& world, CharacterAppearanceCache* cache = nullptr, bool checkFiles = true);

}  // namespace fa
