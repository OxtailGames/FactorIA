// The GPU side of the impostors (M75-P1c, docs/BIG_WORLDS_LOD.md "Impostors"): the atlas files a MeshRenderer.impostor names, the one card every
// impostor is drawn as, the program (shaders/impostor.glsl) and the MeshItem a card becomes. A card is an instance of the quad in the ordinary
// mesh pipeline (an in-memory material with three vec4 of instance data), so the shadows, the prepass, the fog, the clustered lights and the dithered
// LOD cross-fade draw it as they draw any MeshRenderer.
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <memory>
#include <set>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/impostor.h"
#include "fa/scene/world.h"
#include "mesh_batch.h"
#include "render_internal.h"

namespace fa::render {

// The level the LodFades of an entity give its impostor (an integer beyond every level a MeshRenderer.lods list can have), so the dithered
// cross-fade between its last level and its impostor is the one between two levels.
inline constexpr int kImpostorLevel = 1000;

// The sort key of the cards (renderer_impostor.cpp): above any key the scene's items get, below a terrain node's (kTerrainSortKey), and one key per
// atlas (+ its number in the camera), so the cards of one atlas are neighbours and share a draw. Keyed like that they keep the fast sort path.
inline constexpr std::uint64_t kImpostorSortKey = ~std::uint64_t(0) - (std::uint64_t(1) << 32);

// What the cards of one atlas, seen by one camera, share: the block of the material (four vec4, shaders/impostor.glsl) and its two textures. Kept by
// the DrawContext of the job (a deque: the items hold its address).
struct ImpostorDraw {
    float params[4][4]{};
    TextureAsset* textures[2]{};  // the albedo atlas and the normal atlas
    std::size_t hash = 0;         // of everything above: items of two draws never share a batch
    std::uint32_t ordinal = 0;    // the number of the draw in its camera (the low bits of the sort key)
};

// The moments of an animated atlas a card shows (impostor_frame_at in fa/scene/impostor.h): the default, frame 0 alone, is the static atlas.
struct ImpostorPlayback {
    float frame0 = 0.0f, frame1 = 0.0f, blend = 0.0f;
};

// One card of a crowd, a swarm or any other set of instances that are no entities (M115.2): where it stands, which way it faces (degrees about
// y, as Transform.rotation.y) and what the atlas shows of it. The atlas is the one of the `use` handed to ImpostorRenderer::append_cards.
struct ImpostorInstance {
    Vec3 position{};
    float yawDeg = 0.0f;
    float scale = 1.0f;
    ImpostorPlayback frame{};
};

// A usable atlas (ImpostorRenderer::resolve): valid for the frame that asked.
struct ImpostorUse {
    const ImpostorAtlas* atlas = nullptr;
    float cardMaxUp =
        1.0f;  // ImpostorCardCut::maxUp: the card is cut only where the camera's |y| (model space) is below it
    MeshAsset* card =
        nullptr;  // the polygon the atlas's cards are cut to (impostor_card_cut), null = the quad (an atlas with no cut)
    TextureAsset* albedo = nullptr;
    TextureAsset* normal = nullptr;
    const void* id = nullptr;  // one value per atlas file
};

// The camera a card faces: the card is the square of the camera's right and up axes.
struct ImpostorCamera {
    Vec3 position, right, up;
    bool linear = false;  // the scene is linear (the colour space of the textures)
};

// What the card of `entity`'s MeshRenderer shows of an animated `atlas` (a static one: frame 0): the entity's Animator clip time when it has an
// Animator that is playing a clip (bake the atlas from the clip the Animator plays), else the engine clock `clock` plus a phase of the
// entity (a fixed share of the clip's length from the entity's id, so a field of cards does not step in unison). Frame blending as
// impostor_frame_at.
ImpostorPlayback impostor_playback(const World& world, Entity entity, const ImpostorAtlas& atlas, float clock);
// The same for a card that is no entity (a Foliage instance): the engine clock plus a phase from `key` (impostor_position_key of where it stands),
// so a field of cards does not step in unison. A static atlas: frame 0.
ImpostorPlayback impostor_playback_at(const ImpostorAtlas& atlas, float clock, std::uint64_t key);
// A key for impostor_playback_at from a world position: the bits of the three coordinates mixed, so two instances at different places start at
// different moments and the same place always starts at the same one.
std::uint64_t impostor_position_key(const Vec3& position);

class ImpostorDraws {
public:
    // The draw of `use` for this camera (made on the first ask of the frame).
    const ImpostorDraw* draw(const ImpostorUse& use, const ImpostorCamera& cam);
    std::size_t size() const { return draws_.size(); }

private:
    std::deque<ImpostorDraw> draws_;
    std::unordered_map<const void*, std::size_t> index_;
};

class ImpostorRenderer {
public:
    ImpostorRenderer() = default;
    ImpostorRenderer(const ImpostorRenderer&) = delete;
    ImpostorRenderer& operator=(const ImpostorRenderer&) = delete;
    ~ImpostorRenderer() { destroy(); }

    // The atlas `mr.impostor` names, ready to draw this frame (`serial` = Renderer::Impl::frameSerial). False, with ONE warning per file
    // that names the entity and says how to fix it, when the file is missing or invalid, a picture is missing or is not the size the file says, or
    // this GPU cannot build the program: the caller keeps drawing the last level. A file that failed is read again after 64 frames and
    // whenever it is reloaded.
    bool resolve(gpu::Device& device, Assets& assets, std::uint64_t serial, const MeshRenderer& mr, Entity entity,
                 ImpostorUse& out);
    // The same for the atlas file `impostor`, for a user other than a MeshRenderer (a Foliage): the warning reads "<owner> '<file>' (entity N):
    // <problem> <fallback> Hint: bake it again with model.bake_impostor (...), <clearHint>".
    bool resolve(gpu::Device& device, Assets& assets, std::uint64_t serial, const std::string& impostor, Entity entity,
                 const char* owner, const char* fallback, const char* clearHint, ImpostorUse& out);

    // Turns `item` (the entity's MeshItem as the scene gathered it) into its card: the quad (or `use.card`, the polygon cut to the silhouettes,
    // where its axes are the frames' to within kImpostorCutRollDegrees of roll: a mirrored entity, a camera with roll, a model turned
    // about another axis than y and a hemiOctahedral atlas seen from below its horizon keep the quad), the impostor material, the world box
    // of the card and its instance data (the centre and radius in the world, the rotation world -> model). `use` came from resolve() this
    // frame.
    void make_item(MeshItem& item, ImpostorDraws& draws, const ImpostorUse& use, const ImpostorCamera& cam,
                   const ImpostorPlayback& playback = {});
    // Appends one card to `items` for each of the `count` records: a copy of `proto` (an item of the entity whose MeshRenderer, flags and
    // visibility the cards share; its model and bounds are replaced) placed at the record's position and yaw, scaled, showing its frame. The
    // function a crowd calls for its far agents (M115.2): the records need no entities. `use` came from resolve() this frame. A record
    // with a position that is not finite is skipped.
    void append_cards(std::vector<MeshItem>& items, const MeshItem& proto, ImpostorDraws& draws, const ImpostorUse& use,
                      const ImpostorCamera& cam, const ImpostorInstance* records, std::size_t count);

    // Frees every GPU resource (the context is going away or the world was replaced).
    void destroy();
    std::size_t size() const { return entries_.size(); }
    // The program was built on this GPU (false before the first impostor is drawn).
    bool program_ok() const { return matState_ > 0; }
    // The program of the thin G-buffer (M79-P0c, MaterialProgramId kProgGbuffer): made the first time a frame draws the G-buffer, never before, so
    // a game that asks for none pays for no shader. False (said once) when the material is not built or the GPU rejects the program: the
    // G-buffer then leaves the impostors out and their pixels keep the constants.
    bool ensure_gbuffer(gpu::Device& device);
    // Why the G-buffer program is missing (the shader that did not compile, said for the status): empty while it is built or never needed.
    const std::string& gbuffer_failure() const { return gbufferWhy_; }

private:
    struct Entry {
        ImpostorAtlas atlas;
        bool ok = false;                              // the file parsed and both pictures are usable
        bool loaded = false;                          // the file was read (ok or not)
        std::uint64_t reloadSeen = 0;                 // Assets::reload_generation() the file was read at
        std::uint64_t triedAt = 0;                    // the frame serial of the last read
        std::uint64_t texSerial = ~std::uint64_t(0);  // the frame the textures were fetched in
        TextureAsset* albedo = nullptr;
        TextureAsset* normal = nullptr;
        std::string note;             // the last problem said (said once)
        std::set<std::string> watch;  // normalised paths whose reload re-reads the entry: the file and its two pictures
        std::uint64_t settleUntil =
            0;  // a reload was seen: until this frame a problem may be the files changing one by one
        bool settlePending =
            false;  // a problem was held back while the files settled; the first frame after it re-reads
        std::vector<float> polygon;       // impostor_card_cut of the atlas (empty: the quad)
        float cardMaxUp = 1.0f;           // impostor_card_cut(...).maxUp
        bool cardDirty = false;           // the atlas was read again: `card` is made again from `polygon`
        std::unique_ptr<MeshAsset> card;  // the polygon as a mesh (null: the quad)
    };
    struct Retired {  // a card mesh an item of this frame may still point at: freed two frames later
        std::unique_ptr<MeshAsset> mesh;
        std::uint64_t serial = 0;
    };
    void free_mesh(MeshAsset& mesh);
    MeshAsset* quad(gpu::Device& device);
    MaterialAsset* material(gpu::Device& device);

    std::unordered_map<std::string, std::unique_ptr<Entry>> entries_;  // by normalised path
    // The entry of each path as a MeshRenderer writes it, so the frame's per-entity call normalises nothing; the last one asked is
    // remembered too (the cards of one tree are asked for in a row). Pointers into entries_ (stable: the entries are boxed).
    std::unordered_map<std::string, Entry*> byRaw_;
    std::string lastRaw_;
    Entry* lastEntry_ = nullptr;
    std::unique_ptr<MeshAsset> quad_;
    std::vector<Retired> retired_;
    std::unique_ptr<MaterialAsset> material_;
    gpu::Shader shaders_[4]{};       // impostor, shadow, prepass, gbuffer (made by ensure_gbuffer)
    gpu::Device* device_ = nullptr;  // the device the card and the programs were made on (destroy() frees them there)
    bool gbufferFailed_ = false;     // the G-buffer program was rejected (said once)
    std::string gbufferWhy_;         // what the status says when the G-buffer program was rejected (empty otherwise)
    int matState_ = 0;               // 0 = not tried, 1 = built, -1 = failed (said once)
};

}  // namespace fa::render
