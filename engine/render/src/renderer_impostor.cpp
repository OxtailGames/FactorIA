#include "renderer_impostor.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <set>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "shader_cache.h"
#include "gpu/sokol_shaders.h"
#include "shaders/impostor.glsl.h"

namespace fa::render {

namespace {

// How often a file that failed is read again (frames): a file written after the first draw is found without a reload event.
constexpr std::uint64_t kRetryFrames = 64;
// After a reload of the file or of one of its pictures, a problem is held back this many frames: the three files change one by one (a
// hot reload sees the new json before the new pictures, or the other way round), and the warning would name a state that lasts a frame.
constexpr std::uint64_t kSettleFrames = 30;
// The albedo and the roughness every impostor is lit with: the atlas keeps the base colour and the normal only (docs/BIG_WORLDS_LOD.md).
constexpr float kImpostorRoughness = 0.85f;

// The slots a built-in program declares (as Gpu's program_slots).
MaterialProgram program_slots(gpu::Shader shader, const gpu::ShaderDesc& desc) {
    MaterialProgram out;
    out.shader = shader;
    for (int i = 0; i < gpu::kMaxUniformBlocks; ++i) {
        if (desc.uniformBlocks[i].stage == gpu::ShaderStage::None) continue;
        out.ubMask |= 1u << i;
        out.ubSize[i] = desc.uniformBlocks[i].size;
    }
    for (int i = 0; i < gpu::kMaxViews; ++i)
        if (desc.views[i].texture.stage != gpu::ShaderStage::None) out.viewMask |= 1u << i;
    for (int i = 0; i < gpu::kMaxSamplers; ++i)
        if (desc.samplers[i].stage != gpu::ShaderStage::None) out.samplerMask |= 1u << i;
    return out;
}

std::uint64_t mix(std::uint64_t h, std::uint64_t v) {
    h ^= v + 0x9e3779b97f4a7c15ull + (h << 6) + (h >> 2);
    return h;
}

// The quaternion of the rotation whose columns are the unit axes c0, c1, c2 (model -> world).
Quat quat_of_axes(Vec3 c0, Vec3 c1, Vec3 c2) {
    const float r00 = c0.x, r10 = c0.y, r20 = c0.z;
    const float r01 = c1.x, r11 = c1.y, r21 = c1.z;
    const float r02 = c2.x, r12 = c2.y, r22 = c2.z;
    const float trace = r00 + r11 + r22;
    Quat q;
    if (trace > 0.0f) {
        const float s = std::sqrt(trace + 1.0f) * 2.0f;
        q = {(r21 - r12) / s, (r02 - r20) / s, (r10 - r01) / s, 0.25f * s};
    } else if (r00 > r11 && r00 > r22) {
        const float s = std::sqrt(1.0f + r00 - r11 - r22) * 2.0f;
        q = {0.25f * s, (r01 + r10) / s, (r02 + r20) / s, (r21 - r12) / s};
    } else if (r11 > r22) {
        const float s = std::sqrt(1.0f + r11 - r00 - r22) * 2.0f;
        q = {(r01 + r10) / s, 0.25f * s, (r12 + r21) / s, (r02 - r20) / s};
    } else {
        const float s = std::sqrt(1.0f + r22 - r00 - r11) * 2.0f;
        q = {(r02 + r20) / s, (r12 + r21) / s, 0.25f * s, (r10 - r01) / s};
    }
    return normalize(q);
}

}  // namespace

ImpostorPlayback impostor_playback(const World& world, Entity entity, const ImpostorAtlas& atlas, float clock) {
    if (!atlas.animated()) return {};
    const Animator* an = world.get<Animator>(entity);
    if (!an || an->clip.empty()) return impostor_playback_at(atlas, clock, entity.bits());
    const ImpostorFrameAt at = impostor_frame_at(atlas, double(an->time));
    return {float(at.frame0), float(at.frame1), at.blend};
}

ImpostorPlayback impostor_playback_at(const ImpostorAtlas& atlas, float clock, std::uint64_t key) {
    if (!atlas.animated()) return {};
    // A phase from the key (a multiplicative hash: the same key always starts at the same moment), as a share of the clip.
    const std::uint64_t h = (key * 0x9e3779b97f4a7c15ull) >> 48;  // 16 bits
    const double seconds = double(clock) + double(h) / 65536.0 * double(impostor_duration(atlas));
    const ImpostorFrameAt at = impostor_frame_at(atlas, seconds);
    return {float(at.frame0), float(at.frame1), at.blend};
}

std::uint64_t impostor_position_key(const Vec3& position) {
    std::uint64_t h = 0x243f6a8885a308d3ull;
    for (const float v : {position.x, position.y, position.z}) {
        std::uint32_t bits;
        std::memcpy(&bits, &v, sizeof bits);
        h = (h ^ bits) * 0x100000001b3ull;
        h ^= h >> 29;
    }
    return h;
}

const ImpostorDraw* ImpostorDraws::draw(const ImpostorUse& use, const ImpostorCamera& cam) {
    if (auto it = index_.find(use.id); it != index_.end()) return &draws_[it->second];
    ImpostorDraw d;
    const ImpostorAtlas& a = *use.atlas;
    const float p0[4] = {cam.position.x, cam.position.y, cam.position.z, float(a.views)};
    const float p1[4] = {cam.right.x, cam.right.y, cam.right.z, a.mode == ImpostorMode::HemiOctahedral ? 1.0f : 0.0f};
    const float p2[4] = {cam.up.x, cam.up.y, cam.up.z, float(use.albedo->tex_fix(cam.linear, true))};
    // misc.w: the sheets of the picture, columns + 16 * rows (a static atlas: 1 + 16)
    const ImpostorLayout layout = impostor_layout(a.views, a.frameSize, a.frames);
    const float p3[4] = {float(use.normal->tex_fix(cam.linear, false)), kImpostorRoughness, float(a.frameSize),
                         float(layout.cols + 16 * layout.rows)};
    std::memcpy(d.params[0], p0, sizeof p0);
    std::memcpy(d.params[1], p1, sizeof p1);
    std::memcpy(d.params[2], p2, sizeof p2);
    std::memcpy(d.params[3], p3, sizeof p3);
    d.textures[0] = use.albedo;
    d.textures[1] = use.normal;
    std::uint64_t hash = 0x9e3779b97f4a7c15ull;
    for (const auto& row : d.params)
        for (float f : row) {
            std::uint32_t u;
            std::memcpy(&u, &f, sizeof u);
            hash = mix(hash, u);
        }
    for (const TextureAsset* tex : d.textures) hash = mix(hash, tex->gpu_view().id);
    d.hash = std::size_t(hash);
    d.ordinal = std::uint32_t(draws_.size());
    index_[use.id] = draws_.size();
    draws_.push_back(d);
    return &draws_.back();
}

void ImpostorRenderer::destroy() {
    byRaw_.clear();
    lastEntry_ = nullptr;
    lastRaw_.clear();
    if (device_) {
        for (auto& [path, en] : entries_)
            if (en->card) free_mesh(*en->card);
        for (Retired& r : retired_) free_mesh(*r.mesh);
        if (quad_) free_mesh(*quad_);
    }
    entries_.clear();
    retired_.clear();
    quad_.reset();
    material_.reset();
    for (gpu::Shader& s : shaders_) {
        if (s.id) device_->destroy_shader(s);
        s = {};
    }
    matState_ = 0;
    gbufferFailed_ = false;
    gbufferWhy_.clear();
    device_ = nullptr;
}

void ImpostorRenderer::free_mesh(MeshAsset& mesh) {
    for (SubMesh& p : mesh.parts) {
        if (p.vb.id) device_->destroy_buffer(p.vb);
        if (p.ib.id) device_->destroy_buffer(p.ib);
        p.vb = {};
        p.ib = {};
    }
}

namespace {

// A card mesh from its vertices and triangles. vertex() of shaders/impostor.glsl places it from the instance data and takes the picture's
// coordinates from the position, so a vertex only says where on the card it is (x, y in -1..1).
std::unique_ptr<MeshAsset> make_card_mesh(gpu::Device& device, const std::vector<MeshVertex>& v,
                                          const std::vector<std::uint32_t>& idx, const char* label) {
    auto mesh = std::make_unique<MeshAsset>();
    mesh->key = label;
    SubMesh sm;
    gpu::BufferDesc vb;
    vb.usage.vertexBuffer = true;
    vb.size = v.size() * sizeof(MeshVertex);
    vb.data = {v.data(), vb.size};
    vb.label = label;
    sm.vb = device.make_buffer(vb);
    gpu::BufferDesc ib;
    ib.usage.indexBuffer = true;
    ib.size = idx.size() * sizeof(std::uint32_t);
    ib.data = {idx.data(), ib.size};
    ib.label = label;
    sm.ib = device.make_buffer(ib);
    sm.vertexCount = int(v.size());
    sm.indexCount = int(idx.size());
    sm.bmin = {-1, -1, 0};
    sm.bmax = {1, 1, 0};
    mesh->bmin = sm.bmin;
    mesh->bmax = sm.bmax;
    mesh->parts.push_back(sm);
    return mesh;
}

MeshVertex card_vertex(float x, float y) {
    MeshVertex m{};
    m.px = x;
    m.py = y;
    m.nz = 1.0f;
    m.u = x * 0.5f + 0.5f;
    m.v = 0.5f - y * 0.5f;
    m.tx = 1.0f;
    m.tw = 1.0f;
    return m;
}

}  // namespace

// The card: the square (-1..1, -1..1) at z = 0, two triangles.
MeshAsset* ImpostorRenderer::quad(gpu::Device& device) {
    if (quad_) return quad_.get();
    std::vector<MeshVertex> v;
    for (int k = 0; k < 4; ++k) v.push_back(card_vertex((k & 1) ? 1.0f : -1.0f, (k & 2) ? 1.0f : -1.0f));
    quad_ = make_card_mesh(device, v, {0, 1, 3, 0, 3, 2}, "impostor-card");
    return quad_.get();
}

// The in-memory material the cards are drawn with: the three programs of shaders/impostor.glsl and the slots of its two textures. alphaMode
// "clip" makes the engine run surface() in the shadow and prepass programs and fade the card with the dither of the LOD cross-fade; doubleSided
// because the card faces the camera whatever the winding. null when the GPU rejects the shaders (said once).
MaterialAsset* ImpostorRenderer::material(gpu::Device& device) {
    if (matState_ != 0) return matState_ > 0 ? material_.get() : nullptr;
    device_ = &device;
    const gpu::ShaderDesc descs[3] = {gpu::generated_shader_desc(device, impostor_impostor_shader_desc),
                                      gpu::generated_shader_desc(device, impostor_shadow_shader_desc),
                                      gpu::generated_shader_desc(device, impostor_prepass_shader_desc)};
    const char* labels[3] = {"impostor_impostor", "impostor_shadow", "impostor_prepass"};
    bool ok = true;
    for (int i = 0; i < 3; ++i) {
        shaders_[i] = make_shader(device, descs[i], labels[i]);
        ok = ok && shaders_[i].id && device.state(shaders_[i]) == gpu::ResourceState::Valid;
    }
    if (!ok) {
        for (gpu::Shader& s : shaders_) {
            if (s.id) device.destroy_shader(s);
            s = {};
        }
        matState_ = -1;
        FA_ERROR(
            "render",
            "The impostor program could not be built for this graphics backend (see the sokol log lines above), so "
            "MeshRenderer.impostor draws nothing and the last level of detail keeps being drawn. Hint: update the "
            "graphics driver (Mesa: try LIBGL_ALWAYS_SOFTWARE=1).");
        return nullptr;
    }
    auto m = std::make_unique<MaterialAsset>();
    m->path = "<impostor>";
    m->kind = MaterialKind::Mesh;
    m->lighting = "pbr";
    m->alphaMode = "clip";
    m->doubleSided = true;
    m->instanceVec4 = 3;
    m->textures = {{"albedo", nullptr, SamplerKind::LinearClamp}, {"normal", nullptr, SamplerKind::LinearClamp}};
    m->programs[kProgMesh] = program_slots(shaders_[0], descs[0]);
    m->programs[kProgShadow] = program_slots(shaders_[1], descs[1]);
    m->programs[kProgPrepass] = program_slots(shaders_[2], descs[2]);
    m->generation = 1;
    m->ok = true;
    material_ = std::move(m);
    matState_ = 1;
    return material_.get();
}

// The G-buffer program of the impostor (shaders/impostor.glsl, program "gbuffer"): the prepass's vertex stage and the albedo and material outputs of
// fa_prepass_fs_main. Made on first use, after material() (the slots of the material are the prepass's).
bool ImpostorRenderer::ensure_gbuffer(gpu::Device& device) {
    if (!material_ || matState_ <= 0) return false;
    if (material_->programs[kProgGbuffer].shader.id) return true;
    if (gbufferFailed_) return false;
    const gpu::ShaderDesc desc = gpu::generated_shader_desc(device, impostor_gbuffer_shader_desc);
    shaders_[3] = make_shader(device, desc, "impostor_gbuffer");
    if (!shaders_[3].id || device.state(shaders_[3]) != gpu::ResourceState::Valid) {
        if (shaders_[3].id) device.destroy_shader(shaders_[3]);
        shaders_[3] = {};
        gbufferFailed_ = true;
        gbufferWhy_ = "the impostor's G-buffer shader (impostor_gbuffer) did not compile on this device, so its draws "
                      "keep the constants in the albedo and material images (the compiler's lines are in the log)";
        FA_ERROR(
            "render",
            "The G-buffer program of the impostor could not be built for this graphics backend (see the sokol log "
            "lines above): "
            "the impostor keeps the constants in the albedo and material images. Hint: update the graphics driver.");
        return false;
    }
    material_->programs[kProgGbuffer] = program_slots(shaders_[3], desc);
    return true;
}

bool ImpostorRenderer::resolve(gpu::Device& device, Assets& assets, std::uint64_t serial, const MeshRenderer& mr,
                               Entity entity, ImpostorUse& out) {
    return resolve(device, assets, serial, mr.impostor, entity, "MeshRenderer.impostor",
                   "The last level of detail keeps being drawn instead.", "or clear MeshRenderer.impostor.", out);
}

bool ImpostorRenderer::resolve(gpu::Device& device, Assets& assets, std::uint64_t serial, const std::string& impostor,
                               Entity entity, const char* owner, const char* fallback, const char* clearHint,
                               ImpostorUse& out) {
    device_ = &device;
    if (!material(device) || !quad(device)) return false;
    for (std::size_t k = 0;
         k < retired_.size();) {  // the cut cards of a file read again: no item of the frames since points at them
        if (serial >= retired_[k].serial + 2) {
            free_mesh(*retired_[k].mesh);
            retired_.erase(retired_.begin() + std::ptrdiff_t(k));
        } else {
            ++k;
        }
    }
    Entry* slot = nullptr;
    std::string key;  // the normalised path, only where an entry is made or read again
    if (lastEntry_ && lastRaw_ == impostor) {
        slot = lastEntry_;
    } else if (auto it = byRaw_.find(impostor); it != byRaw_.end()) {
        slot = it->second;
    } else {
        key = fs::normalize(impostor);
        std::unique_ptr<Entry>& owned = entries_[key];
        if (!owned) owned = std::make_unique<Entry>();
        slot = owned.get();
        byRaw_.emplace(impostor, slot);
    }
    if (lastEntry_ != slot || lastRaw_ != impostor) {
        lastEntry_ = slot;
        lastRaw_ = impostor;
    }
    Entry& en = *slot;
    const std::uint64_t generation = assets.reload_generation();
    const bool reloaded = en.loaded && en.reloadSeen != generation && assets.reloaded_any_of(en.reloadSeen, en.watch);
    if (reloaded) en.settleUntil = serial + kSettleFrames;
    const bool settling = serial < en.settleUntil;
    const bool retry = en.loaded && !en.ok && (settling || en.settlePending || serial - en.triedAt >= kRetryFrames);
    std::string problem;
    if (!en.loaded || reloaded || retry) {
        if (key.empty()) key = fs::normalize(impostor);
        en.loaded = true;
        en.ok = false;
        en.reloadSeen = generation;
        en.triedAt = serial;
        en.texSerial = ~std::uint64_t(0);
        en.watch = {key};
        auto text = fs::read_text(key);
        if (!text) {
            problem = std::format("the file cannot be read: {}", text.error().message);
        } else {
            auto json = parse_json(*text, key);
            if (!json) {
                problem = json.error().message + " " + json.error().hint;
            } else {
                auto atlas = impostor_from_json(*json, key);
                if (!atlas)
                    problem = atlas.error().message + " " + atlas.error().hint;
                else {
                    en.atlas = *atlas;
                    const ImpostorCardCut cutCard = impostor_card_cut(en.atlas);
                    en.polygon = cutCard.polygon;
                    en.cardMaxUp = cutCard.maxUp;
                    en.cardDirty = true;
                    en.ok = true;
                    en.watch.insert(fs::normalize(en.atlas.albedo));
                    en.watch.insert(fs::normalize(en.atlas.normal));
                }
            }
        }
    }
    en.reloadSeen = generation;
    if (en.ok &&
        en.texSerial !=
            serial) {  // the pictures: fetched once a frame (a cached pointer would dangle after Assets::clear())
        en.texSerial = serial;
        en.albedo = assets.texture(en.atlas.albedo);
        en.normal = assets.texture(en.atlas.normal);
        const ImpostorLayout layout = impostor_layout(en.atlas.views, en.atlas.frameSize, en.atlas.frames);
        const int side = layout.width, sideH = layout.height;
        for (const TextureAsset* t : {en.albedo, en.normal}) {
            if (problem.empty() && t->placeholder)
                problem = std::format("the picture '{}' cannot be loaded (see the error above).", t->path);
            else if (problem.empty() && t->atlas)
                problem = std::format(
                    "the picture '{}' was packed into a texture atlas by the export, which impostors cannot "
                    "read.",
                    t->path);
            else if (problem.empty() && (t->width != side || t->height != sideH))
                problem = std::format(
                    "the picture '{}' is {} x {} pixels but the file says {} x {} ({} views of {}{}).", t->path,
                    t->width, t->height, side, sideH, en.atlas.views, en.atlas.frameSize,
                    en.atlas.animated() ? std::format(", {} frames of the clip", en.atlas.frames) : std::string());
        }
        if (!problem.empty()) en.ok = false;
    }
    // A problem seen while the files are still being replaced (the frames after a reload) is held back and looked at again every frame
    // until they settle: the first frame after that says it, if it is still there.
    en.settlePending = !problem.empty() && settling;
    if (en.settlePending) return false;
    if (!en.ok) {
        if (!problem.empty() && problem != en.note) {
            FA_WARN("render",
                    "{} '{}' (entity {}): {} {} Hint: bake it again with model.bake_impostor (it writes the files next "
                    "to the model), {}",
                    owner, impostor, entity.bits(), problem, fallback, clearHint);
            en.note = problem;
        }
        return false;
    }
    en.note.clear();
    if (en.cardDirty) {  // the atlas was read: its polygon becomes the card (a mesh an item of this frame may point at is freed later)
        en.cardDirty = false;
        if (en.card) retired_.push_back({std::move(en.card), serial});
        if (en.polygon.size() >= 6) {
            std::vector<MeshVertex> v;
            std::vector<std::uint32_t> idx;
            for (std::size_t k = 0; k + 1 < en.polygon.size(); k += 2)
                v.push_back(card_vertex(en.polygon[k], en.polygon[k + 1]));
            for (std::uint32_t k = 1; k + 1 < std::uint32_t(v.size()); ++k) idx.insert(idx.end(), {0u, k, k + 1});
            en.card = make_card_mesh(device, v, idx, "impostor-card-cut");
        }
    }
    out.atlas = &en.atlas;
    out.card = en.card.get();
    out.cardMaxUp = en.cardMaxUp;
    out.albedo = en.albedo;
    out.normal = en.normal;
    out.id = &en;
    return true;
}

void ImpostorRenderer::make_item(MeshItem& item, ImpostorDraws& draws, const ImpostorUse& use,
                                 const ImpostorCamera& cam, const ImpostorPlayback& playback) {
    const Mat4& m = item.model;
    Vec3 axis[3];
    float scale = 0.0f;
    for (int c = 0; c < 3; ++c) {
        const Vec3 col{m.at(c, 0), m.at(c, 1), m.at(c, 2)};
        const float len = length(col);
        scale = std::max(scale, len);
        axis[c] = len > 1e-12f ? col / len : Vec3{c == 0 ? 1.0f : 0.0f, c == 1 ? 1.0f : 0.0f, c == 2 ? 1.0f : 0.0f};
    }
    if (!(scale > 0.0f) || !std::isfinite(scale)) scale = 1.0f;
    // A matrix that mirrors (negative determinant: a negative scale) is a proper rotation after the model's x axis is flipped: the rotation is
    // made from -x, and the radius carries the sign for the shader (shaders/impostor.glsl) to flip x back where it reads the atlas.
    const bool mirrored = dot(cross(axis[0], axis[1]), axis[2]) < 0.0f;
    if (mirrored) axis[0] = axis[0] * -1.0f;
    const Quat toWorld = quat_of_axes(axis[0], axis[1], axis[2]);
    const Quat toModel = toWorld.conjugate();
    const Vec3 centre = m.transform_point(use.atlas->center);
    const float radius = use.atlas->radius * scale;
    const ImpostorDraw* d = draws.draw(use, cam);
    // The polygon cut to the silhouettes holds the pixels of the frames only where the card's axes are the frames' (impostor_card_cut): the
    // model's up axis is the card's up to kImpostorCutRollDegrees (a camera or a model with roll, one turned about another axis than y, and
    // a view from straight above or below do not qualify), the matrix does not mirror, and a hemiOctahedral atlas is seen from above.
    bool cut = use.card && !mirrored;
    const Vec3 toCam = normalize(cam.position - centre);
    if (cut) {
        // The card is in the camera's plane, a frame across the line to the model: the polygon is grown for kImpostorCutTiltDegrees off the view
        // axis (impostor_card_cut) and a model further off it draws the whole quad. The view axis is -(right x up).
        const float onAxis = dot(cross(cam.right, cam.up), toCam);
        cut = onAxis >= std::cos(kImpostorCutTiltDegrees * 3.14159265f / 180.0f);
    }
    if (cut) {
        const float upDot = dot(axis[1], toCam);
        const float onCard = std::sqrt(std::max(0.0f, 1.0f - upDot * upDot));  // the model's up axis on the card
        const float roll = std::sin(kImpostorCutRollDegrees * 3.14159265f / 180.0f);
        cut = onCard > 0.2f && std::fabs(upDot) < use.cardMaxUp && dot(axis[1], cam.up) > 0.0f &&
              std::fabs(dot(axis[1], cam.right)) <= roll * onCard &&
              (use.atlas->mode == ImpostorMode::Octahedral || upDot >= 0.0f);
    }
    // item.mr stays the entity's own: its shadow, decal and unlit flags still apply
    item.mesh = cut ? use.card : quad(*device_);
    item.material = material(*device_);
    item.tex = nullptr;
    item.normalTex = nullptr;
    item.anim = nullptr;
    item.skinLayout = 0;  // not skinned any more (the key is cached next to anim)
    item.morph = false;
    item.geoAnim = nullptr;
    item.morphW = nullptr;
    item.lm = {};
    item.model = Mat4::identity();  // vertex() reads the instance data, never the matrix; the box below is in the world
    const float reach = radius * 1.4143f;  // the corner of the card
    item.bmin = centre - Vec3{reach, reach, reach};
    item.bmax = centre + Vec3{reach, reach, reach};
    item.noCull = false;
    item.paramsHash = d->hash;
    item.colorsHash = 0;
    item.keyed = true;
    item.sortKey = kImpostorSortKey + d->ordinal;
    item.impostor = d;
    item.terrainNode = {centre.x,        centre.y,        centre.z,       mirrored ? -radius : radius,
                        toModel.x,       toModel.y,       toModel.z,      toModel.w,
                        playback.frame0, playback.frame1, playback.blend, 0.0f};
}

void ImpostorRenderer::append_cards(std::vector<MeshItem>& items, const MeshItem& proto, ImpostorDraws& draws,
                                    const ImpostorUse& use, const ImpostorCamera& cam, const ImpostorInstance* records,
                                    std::size_t count) {
    if (!records) return;
    items.reserve(items.size() + count);
    for (std::size_t k = 0; k < count; ++k) {
        const ImpostorInstance& r = records[k];
        if (!std::isfinite(r.position.x) || !std::isfinite(r.position.y) || !std::isfinite(r.position.z)) continue;
        const float scale = std::isfinite(r.scale) && r.scale > 0.0f ? r.scale : 1.0f;
        const float yaw = std::isfinite(r.yawDeg) ? r.yawDeg : 0.0f;
        MeshItem item = proto;
        item.model = Mat4::translate(r.position) * Mat4::rotate_y_deg(yaw) * Mat4::scale(Vec3{scale, scale, scale});
        ImpostorPlayback pb = r.frame;
        const int last = std::max(use.atlas->frames - 1, 0);
        // The moments of a crowd's agents are whole frames of the atlas (an agent shows the frame its phase falls in): a fraction is floored, so a
        // value such as 7.9999 never reads like the next frame once the GPU interpolates; a NaN is frame 0.
        const auto frame_of = [&](float f) {
            return std::isfinite(f) ? std::clamp(std::floor(f), 0.0f, float(last)) : 0.0f;
        };
        pb.frame0 = frame_of(pb.frame0);
        pb.frame1 = frame_of(pb.frame1);
        pb.blend = std::clamp(pb.blend, 0.0f, 1.0f);
        make_item(item, draws, use, cam, pb);
        items.push_back(std::move(item));
    }
}

}  // namespace fa::render
