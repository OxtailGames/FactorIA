// VoxelVolume drawing (M107.3e): the scene side (RenderScene::add_voxel_volumes) and the Assets side (the chunk meshes and the palette
// textures). See renderer_voxel.h and docs/rendering "Voxel volumes". A volume's chunks are ordinary meshes of the 3D scene: lit, shadowed,
// culled, sorted, batched and drawn by the one pipeline of MeshRenderer (so every backend draws them), each chunk at the matrix of the entity.
#include "renderer_voxel.h"

#include <algorithm>
#include <array>
#include <charconv>
#include <cmath>
#include <cstring>
#include <format>
#include <map>

#include "fa/core/log.h"
#include "fa/scene/voxel_volume.h"
#include "render_internal.h"
#include "render_scene.h"

namespace fa::render {

namespace {

std::uint64_t mix(std::uint64_t h, std::uint64_t v) {
    h ^= v + 0x9e3779b97f4a7c15ull + (h << 6) + (h >> 2);
    return h;
}

std::uint64_t entry_key(std::uint32_t chunk, int level, bool blended) {
    return (std::uint64_t(chunk) << 8) | (std::uint64_t(level) << 1) | (blended ? 1u : 0u);
}

// What a palette entry gives off, as its texel of the emission texture: the colour times the material's emissive.
std::array<std::uint8_t, 3> emission_texel(const VoxelColor& c, const VoxelMaterial& m) {
    auto channel = [&](std::uint8_t v) {
        const float x = float(v) / 255.0f * m.emissive;
        return std::uint8_t(std::lround(std::fmin(std::fmax(x, 0.0f), 1.0f) * 255.0f));
    };
    return {channel(c.r), channel(c.g), channel(c.b)};
}

// Colours of one part of a chunk that the grid keeps apart; past it the dimmest ones become one, of their average.
constexpr std::size_t kVoxelGlowColours = 8;

// The glowing triangles of part `part` of a chunk, grouped by colour: a triangle's is the mean of what the palette entries its
// three corners read give off (a blocky face reads one entry, a smooth triangle up to three).
std::vector<VoxelGlow> voxel_glow_groups(const MeshData& data, std::size_t part, const VoxelPalette& palette,
                                         const std::array<VoxelMaterial, 256>& materials) {
    std::vector<VoxelGlow> out;
    std::array<std::array<std::uint8_t, 3>, 256> emission{};
    bool any = false;
    for (std::size_t i = 0; i < 256; ++i) {
        emission[i] = emission_texel(palette[i], materials[i]);
        any = any || emission[i] != std::array<std::uint8_t, 3>{};
    }
    const std::size_t vertices = data.positions.size() / 3;
    if (!any || part >= data.submeshes.size() || data.uvs.size() < vertices * 2) return out;

    struct Colour {
        std::vector<std::uint32_t> indices;
        float area = 0.0f;
    };
    std::map<std::uint32_t, Colour> colours;  // 0xRRGGBB
    auto entry = [&](std::uint32_t vertex) {
        auto texel = [](float t) {
            return std::size_t(std::clamp(t * float(kVoxelPaletteTexels), 0.0f, float(kVoxelPaletteTexels - 1)));
        };
        return texel(data.uvs[vertex * 2 + 1]) * std::size_t(kVoxelPaletteTexels) + texel(data.uvs[vertex * 2]);
    };
    auto corner = [&](std::uint32_t vertex) {
        const float* p = &data.positions[std::size_t(vertex) * 3];
        return Vec3{p[0], p[1], p[2]};
    };
    const MeshSubmesh& sm = data.submeshes[part];
    const std::size_t end = std::min(std::size_t(sm.start) + std::size_t(sm.count), data.indices.size());
    for (std::size_t t = sm.start; t + 3 <= end; t += 3) {
        const std::uint32_t* tri = &data.indices[t];
        if (tri[0] >= vertices || tri[1] >= vertices || tri[2] >= vertices) continue;
        std::array<int, 3> sum{};
        for (int k = 0; k < 3; ++k) {
            const std::array<std::uint8_t, 3>& e = emission[entry(tri[k])];
            for (std::size_t c = 0; c < 3; ++c) sum[c] += e[c];
        }
        std::uint32_t key = 0;
        for (std::size_t c = 0; c < 3; ++c) key = key << 8 | std::uint32_t((sum[c] + 1) / 3);
        if (key == 0) continue;
        Colour& colour = colours[key];
        colour.indices.insert(colour.indices.end(), tri, tri + 3);
        const Vec3 a = corner(tri[0]);
        colour.area += 0.5f * length(cross(corner(tri[1]) - a, corner(tri[2]) - a));
    }

    auto rgb = [](std::uint32_t key) {
        return Color{float(key >> 16 & 255u) / 255.0f, float(key >> 8 & 255u) / 255.0f, float(key & 255u) / 255.0f,
                     1.0f};
    };
    auto add = [&](const Color& colour, const std::vector<std::uint32_t>& indices) {
        VoxelGlow glow{colour,
                       std::make_shared<const EmitterGeometry>(make_emitter_geometry(
                           data.positions.data(), 3 * sizeof(float), vertices, indices.data(), indices.size()))};
        out.push_back(std::move(glow));
    };
    std::vector<std::pair<float, std::uint32_t>> order;  // (power, colour), strongest first
    for (const auto& [key, colour] : colours) {
        const Color c = rgb(key);
        order.emplace_back(colour.area * (0.2126f * c.r + 0.7152f * c.g + 0.0722f * c.b), key);
    }
    std::sort(order.begin(), order.end(), [](const auto& a, const auto& b) {
        return a.first != b.first ? a.first > b.first : a.second < b.second;
    });
    const std::size_t kept = order.size() > kVoxelGlowColours ? kVoxelGlowColours - 1 : order.size();
    for (std::size_t i = 0; i < kept; ++i) add(rgb(order[i].second), colours[order[i].second].indices);
    if (kept < order.size()) {
        std::vector<std::uint32_t> indices;
        Color mean{0.0f, 0.0f, 0.0f, 1.0f};
        float area = 0.0f;
        for (std::size_t i = kept; i < order.size(); ++i) {
            const Colour& colour = colours[order[i].second];
            const Color c = rgb(order[i].second);
            indices.insert(indices.end(), colour.indices.begin(), colour.indices.end());
            mean.r += c.r * colour.area;
            mean.g += c.g * colour.area;
            mean.b += c.b * colour.area;
            area += colour.area;
        }
        if (area > 0.0f) add(Color{mean.r / area, mean.g / area, mean.b / area, 1.0f}, indices);
    }
    return out;
}

}  // namespace

// ---- Assets -------------------------------------------------------------------------------------------------------------------

std::string Assets::voxel_name(std::uint64_t volume, std::uint32_t chunk, int level, bool blended) {
    return std::format("voxel:{}:{}:{}:{}", volume, chunk, level, blended ? 't' : 'o');
}

void Assets::destroy_voxel_set(VoxelSet& set) {
    for (auto& [k, entry] : set.meshes) destroy_procedural(entry.pm);
    set.meshes.clear();
    for (std::unique_ptr<TextureAsset>* t : {&set.palTex, &set.mrTex, &set.emTex}) {
        if (*t) destroy_texture(**t);
        t->reset();
    }
}

void Assets::voxel_touch(std::uint64_t volume, const void* owner) {
    VoxelSet& set = voxelSets_[volume];
    set.seen = voxelStamp_;
    set.owner = owner;
}

void Assets::voxel_sweep() {
    for (auto it = voxelSets_.begin(); it != voxelSets_.end();) {
        // The volumes of the world being built that this build did not touch, and those of any world that no build touched for a long time.
        const bool ours = it->second.owner == voxelOwner_;
        if (ours ? it->second.seen != voxelStamp_ : voxelStamp_ - it->second.seen > kVoxelForeignGraceBuilds) {
            destroy_voxel_set(it->second);
            it = voxelSets_.erase(it);
        } else {
            ++it;
        }
    }
}

void Assets::voxel_release(std::uint64_t volume) {
    auto it = voxelSets_.find(volume);
    if (it == voxelSets_.end()) return;
    destroy_voxel_set(it->second);
    voxelSets_.erase(it);
}

std::size_t Assets::voxel_mesh_count() const {
    std::size_t n = 0;
    for (const auto& [id, set] : voxelSets_) n += set.meshes.size();
    return n;
}

void Assets::voxel_look(std::uint64_t volume, const VoxelPalette& palette,
                        const std::array<VoxelMaterial, 256>& materials) {
    VoxelSet& set = voxelSets_[volume];
    set.seen = voxelStamp_;
    if (set.palTex && std::memcmp(set.palette.data(), palette.data(), sizeof(VoxelPalette)) == 0 &&
        std::memcmp(set.materials.data(), materials.data(), sizeof(set.materials)) == 0)
        return;
    set.palette = palette;
    set.materials = materials;
    ++set.paletteSerial;
    // The three 16 x 16 pictures a palette index is read from at texel (index % 16, index / 16): base colour with the opacity in alpha,
    // roughness in g and metalness in b (the glTF layout), and the colour times its emissive. No mips and a nearest filter at the
    // renderer's end: the texel is read at its centre, so no neighbour bleeds into it.
    constexpr int kSide = kVoxelPaletteTexels;
    Image base, mr, em;
    for (Image* img : {&base, &mr, &em}) {
        img->width = img->height = kSide;
        img->rgba.assign(std::size_t(kSide) * kSide * 4, 255);
    }
    auto byte = [](float v) { return std::uint8_t(std::lround(std::fmin(std::fmax(v, 0.0f), 1.0f) * 255.0f)); };
    for (std::size_t i = 0; i < 256; ++i) {
        const VoxelColor c = palette[i];
        const VoxelMaterial& m = materials[i];
        std::uint8_t* b = &base.rgba[i * 4];
        b[0] = c.r;
        b[1] = c.g;
        b[2] = c.b;
        b[3] = byte(float(c.a) / 255.0f * (1.0f - m.transparency));
        std::uint8_t* r = &mr.rgba[i * 4];
        r[0] = 255;
        r[1] = byte(m.roughness);
        r[2] = byte(m.metalness);
        const std::array<std::uint8_t, 3> e = emission_texel(c, m);
        std::copy(e.begin(), e.end(), &em.rgba[i * 4]);
    }
    const std::string label = std::format("voxel:{}", volume);
    auto make = [&](std::unique_ptr<TextureAsset>& t, const Image& img, const char* what) {
        if (t)
            destroy_texture(*t);
        else
            t = std::make_unique<TextureAsset>();
        t->path = label + what;
        upload_texture(*t, img, false);
    };
    make(set.palTex, base, ":palette");
    make(set.mrTex, mr, ":material");
    make(set.emTex, em, ":emissive");
}

const std::vector<VoxelGlow>* Assets::voxel_glows(MeshAsset& mesh, std::size_t part) {
    if (part >= mesh.parts.size() || !is_voxel_name(mesh.key)) return nullptr;
    std::uint64_t volume = 0;
    std::from_chars(mesh.key.data() + 6, mesh.key.data() + mesh.key.size(), volume);
    const auto found = voxelSets_.find(volume);
    if (found == voxelSets_.end()) return nullptr;
    const VoxelSet& set = found->second;
    SubMesh& sm = mesh.parts[part];
    if (sm.voxelGlows && sm.voxelGlows->palette == set.paletteSerial) return &sm.voxelGlows->groups;
    const MeshData* data = nullptr;
    for (const auto& [key, entry] : set.meshes)
        if (entry.pm.asset.get() == &mesh) {
            data = entry.uploaded.get();
            break;
        }
    if (!data) return nullptr;
    auto made = std::make_shared<VoxelGlows>();
    made->palette = set.paletteSerial;
    made->groups = voxel_glow_groups(*data, part, set.palette, set.materials);
    sm.voxelGlows = std::move(made);
    return &sm.voxelGlows->groups;
}

void Assets::voxel_put(std::uint64_t volume, std::uint32_t chunk, int level, bool blended,
                       std::shared_ptr<const MeshData> data) {
    VoxelSet& set = voxelSets_[volume];
    set.seen = voxelStamp_;
    const std::uint64_t key = entry_key(chunk, level, blended);
    if (!data) {
        auto it = set.meshes.find(key);
        if (it == set.meshes.end()) return;
        destroy_procedural(it->second.pm);
        set.meshes.erase(it);
        return;
    }
    VoxelMeshEntry& e = set.meshes[key];
    e.blended = blended;
    e.data = std::move(data);  // uploaded when drawn, only when it is not the data the GPU copy was made from
}

MeshAsset* Assets::voxel_mesh(const std::string& name) {
    // "voxel:<volume>:<chunk>:<level>:<o|t>"
    std::uint64_t volume = 0;
    std::uint32_t chunk = 0;
    int level = 0;
    bool ok = false, blended = false;
    {
        const char* p = name.data() + 6;
        const char* end = name.data() + name.size();
        auto num = [&](auto& out) {
            const auto r = std::from_chars(p, end, out);
            if (r.ec != std::errc() || r.ptr == end || *r.ptr != ':') return false;
            p = r.ptr + 1;
            return true;
        };
        ok = num(volume) && num(chunk) && num(level) && end - p == 1 && (*p == 'o' || *p == 't');
        blended = ok && *p == 't';
    }
    VoxelSet* set = nullptr;
    VoxelMeshEntry* e = nullptr;
    if (ok) {
        auto s = voxelSets_.find(volume);
        if (s != voxelSets_.end()) {
            set = &s->second;
            auto m = set->meshes.find(entry_key(chunk, level, blended));
            if (m != set->meshes.end()) e = &m->second;
        }
    }
    if (!e) {
        note_failure("mesh", name,
                     std::format("MeshRenderer.mesh '{}' is not a chunk of a VoxelVolume this frame draws", name),
                     "A \"voxel:\" mesh belongs to the renderer: a VoxelVolume entity draws its own chunks, set no "
                     "MeshRenderer.mesh to it.");
        return placeholderMesh_.get();
    }
    if (!e->pm.asset) {
        e->pm.asset = std::make_unique<MeshAsset>();
        e->pm.asset->key = name;
    }
    if (e->uploaded != e->data || e->pm.asset->parts.empty()) {
        upload_procedural(e->pm, *e->data);
        e->uploaded = e->data;
        ++voxelUploads_;
    }
    // The colour of a cell is the palette texture at its uv; the maps of the volume's palette give roughness, metalness and emission, with
    // factors of 1 (the maps carry the values). Resolved again on every use: the textures are made again when the palette changes.
    for (SubMesh& part : e->pm.asset->parts) {
        part.texture = set->palTex.get();
        part.mrTex = set->mrTex.get();
        part.emissiveTex = set->emTex.get();
        part.hasPbr = true;
        part.metallic = 1.0f;
        part.roughness = 1.0f;
        part.emissiveFactor = Color{1, 1, 1, 1};
        part.blended = e->blended;
    }
    return e->pm.asset.get();
}

// ---- RenderScene --------------------------------------------------------------------------------------------------------------

// For each active entity with a VoxelVolume: its chunks as meshes of the scene. A chunk's pieces (the MeshRenderers, the meshes in Assets)
// are made again only when the chunk's version changed, so a frame with no edit costs a walk over the chunks. The distance that picks the
// level of detail is the one from the camera to the volume's box (0 inside it), the same for every chunk: a volume is at one level at a
// time, so two chunks never meet at different resolutions. A blended piece sorts by the distance to its own chunk's middle.
void RenderScene::add_voxel_volumes(World& world, Assets& assets, Entity scopeRoot) {
    world.each<VoxelVolume>([&](Entity e, VoxelVolume& v) {
        if (!entity_active_in_scope(world, scopeRoot, e)) return;
        voxel_volume_ensure_built(v);
        const VoxelVolumeInfo info = voxel_volume_info(v);
        const std::span<const VoxelChunkMesh> chunks = voxel_volume_chunks(v);
        VoxelEntityCache& cache = voxelCache_[{&world, e.bits()}];
        cache.seen = voxelBuild_;
        if (!info.valid || chunks.empty()) {
            if (cache.volumeId != 0) assets.voxel_release(cache.volumeId);
            cache = VoxelEntityCache{};
            cache.seen = voxelBuild_;
            return;
        }
        std::uint64_t sig = mix(v.castShadows ? 1 : 2, v.lodDistances.size());
        for (std::size_t i = 0; i < v.lodDistances.size(); ++i) {
            std::uint32_t bits = 0;
            const float d = v.lodDistances[i];
            std::memcpy(&bits, &d, sizeof bits);
            sig = mix(sig, bits);
        }
        if (cache.volumeId != info.id || cache.epoch != info.epoch || cache.sig != sig ||
            cache.chunks.size() != chunks.size()) {
            if (cache.volumeId != 0 && (cache.volumeId != info.id || cache.epoch != info.epoch))
                assets.voxel_release(cache.volumeId);
            cache.volumeId = info.id;
            cache.epoch = info.epoch;
            cache.sig = sig;
            cache.chunks.clear();
            cache.chunks.resize(chunks.size());
        }
        // The volume's box and a chunk's middle in the local space (cell - pivot) * voxelSize: the distances of the pieces (SceneMesh).
        const Vec3 volMin = (Vec3{0, 0, 0} - info.pivot) * info.voxelSize;
        const Vec3 volMax =
            (Vec3{float(info.size.x), float(info.size.y), float(info.size.z)} - info.pivot) * info.voxelSize;
        const auto chunkCentre = [&](const VoxelCoord& ch) {
            const auto mid = [](int c, int size) {
                return 0.5f * float(c * kVoxelChunk + std::min((c + 1) * kVoxelChunk, size));
            };
            return (Vec3{mid(ch.x, info.size.x), mid(ch.y, info.size.y), mid(ch.z, info.size.z)} - info.pivot) *
                   info.voxelSize;
        };
        assets.voxel_touch(info.id, &world);
        assets.voxel_look(info.id, voxel_volume_palette(v), voxel_volume_materials(v));
        for (std::size_t i = 0; i < chunks.size(); ++i) {
            const VoxelChunkMesh& c = chunks[i];
            VoxelChunkPieces& pieces = cache.chunks[i];
            if (pieces.version != c.version) {
                pieces.version = c.version;
                const std::uint32_t index = std::uint32_t(i);
                assets.voxel_put(info.id, index, 0, false, c.mesh);
                assets.voxel_put(info.id, index, 0, true, c.transparent);
                for (std::size_t k = 0; k < c.lods.size(); ++k) {
                    assets.voxel_put(info.id, index, int(k) + 1, false, c.lods[k].mesh);
                    assets.voxel_put(info.id, index, int(k) + 1, true, c.lods[k].transparent);
                }
                for (int blended = 0; blended < 2; ++blended) {
                    std::unique_ptr<MeshRenderer>& piece = blended ? pieces.blended : pieces.opaque;
                    piece.reset();
                    if (!(blended ? c.transparent : c.mesh)) continue;
                    piece = std::make_unique<MeshRenderer>();
                    MeshRenderer& r = *piece;
                    r.mesh = Assets::voxel_name(info.id, index, 0, blended != 0);
                    r.filter =
                        MeshFilter::Nearest;  // the palette texel is read at its centre: no neighbour in the colour
                    r.castShadows = v.castShadows && blended == 0;
                    r.lightmapScale = 0.0f;  // no lightmap is baked for a volume that can change
                    r.receiveGI = false;
                    r.contributeGI = false;
                    r.lodCrossFade =
                        0.0f;  // a hard switch: both levels would otherwise draw over each other for a while
                    r.lods = Json::array();
                    for (std::size_t k = 0; k < c.lods.size() && k < v.lodDistances.size(); ++k) {
                        // The finest level that has triangles at or below this one: a thin part that a coarser level lost stays drawn.
                        int use = 0;
                        for (int j = int(k) + 1; j >= 1; --j) {
                            if (blended ? c.lods[std::size_t(j) - 1].transparent : c.lods[std::size_t(j) - 1].mesh) {
                                use = j;
                                break;
                            }
                        }
                        Json entry = Json::object();
                        entry["mesh"] = Assets::voxel_name(info.id, index, use, blended != 0);
                        entry["distance"] = v.lodDistances[k];
                        r.lods.push_back(std::move(entry));
                    }
                }
            }
            for (const std::unique_ptr<MeshRenderer>* piece : {&pieces.opaque, &pieces.blended}) {
                if (!*piece) continue;
                SceneMesh& sm = meshes_.emplace_back();
                sm.mr = piece->get();
                sm.entity = e;
                sm.voxelDist = true;
                sm.voxelMin = volMin;
                sm.voxelMax = volMax;
                sm.voxelCentre = chunkCentre(c.chunk);
            }
        }
    });
}

}  // namespace fa::render
