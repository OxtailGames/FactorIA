#include "renderer_ground.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>
#include <queue>

#include "assets_virtual.h"
#include "color_space.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/terrain.h"
#include "fa/scene/world.h"
#include "gpu/sokol_shaders.h"
#include "light_clusters.h"
#include "render_scene.h"
#include "renderer_terrain.h"
#include "shader_cache.h"
#include "shaders/ground.glsl.h"
#include "terrain_lod.h"

namespace fa::render {

namespace {

constexpr int kPagePx = kVtPageTexels;

std::uint64_t mix_hash(std::uint64_t h, std::uint64_t v) {
    return h ^ (v + 0x9e3779b97f4a7c15ull + (h << 6) + (h >> 2));
}
std::uint64_t mix_float(std::uint64_t h, float f) {
    std::uint32_t u;
    std::memcpy(&u, &f, sizeof u);
    return mix_hash(h, u);
}

// The uv on the picture of a texture's corners (a packed one lives in a part of its atlas).
void uv_corners(const TextureAsset* t, float (&out)[4]) {
    out[0] = out[1] = 0.0f;
    out[2] = out[3] = 1.0f;
    if (!t || !t->atlas) return;
    const Vec2 a = t->uv(0.0f, 0.0f), b = t->uv(float(t->width), float(t->height));
    out[0] = a.x;
    out[1] = a.y;
    out[2] = b.x;
    out[3] = b.y;
}

bool overlaps(const std::array<float, 4>& a, const std::array<float, 4>& b) {
    return a[0] <= b[2] && a[2] >= b[0] && a[1] <= b[3] && a[3] >= b[1];
}

// The part of the terrain (uv) an overlay's box stands over.
std::array<float, 4> footprint(const GroundOverlay& o, const Mat4& toLocal, float sizeX, float sizeZ) {
    constexpr float big = std::numeric_limits<float>::max();
    std::array<float, 4> out{big, big, -big, -big};
    const Mat4 m = toLocal * o.world;
    for (int i = 0; i < 8; ++i) {
        const Vec3 p =
            m.transform_point(Vec3{(i & 1) ? o.hi.x : o.lo.x, (i & 2) ? o.hi.y : o.lo.y, (i & 4) ? o.hi.z : o.lo.z});
        const float u = p.x / sizeX + 0.5f, v = p.z / sizeZ + 0.5f;
        out[0] = std::min(out[0], u);
        out[1] = std::min(out[1], v);
        out[2] = std::max(out[2], u);
        out[3] = std::max(out[3], v);
    }
    return out;
}

// What tells that an overlay changes what it paints: the place is relative to the terrain and rounded, so that a shift of the
// floating origin redraws nothing.
std::uint64_t overlay_hash(const GroundOverlay& o, const Mat4& toLocal) {
    const Mat4 m = toLocal * o.world;
    std::uint64_t h = mix_hash(o.key, o.contents);
    for (int i = 0; i < 16; ++i)
        h = mix_hash(h, static_cast<std::uint64_t>(std::llround(double(m.m[i]) * (i >= 12 ? 256.0 : 2048.0))));
    for (const TextureAsset* t : {o.albedo, o.normal, o.mr, o.occlusion}) h = mix_hash(h, t ? t->gpu_view().id : 0);
    for (float f : {o.color.r, o.color.g, o.color.b, o.color.a, o.roughness, o.metallic, o.normalScale,
                    o.occlusionStrength, o.alphaCutoff, o.opacity, o.angleScale, o.uvScale.x, o.uvScale.y, o.lo.x,
                    o.lo.y, o.lo.z, o.hi.x, o.hi.y, o.hi.z})
        h = mix_float(h, f);
    if (o.part)  // a part of the shared buffers may come back at the same place: its pool id tells
        h = mix_hash(mix_hash(mix_hash(h, o.part->vb.id), std::uint64_t(o.part->ibOffset)), o.part->poolMesh);
    return h;
}

// The first of `grounds` that `worldPoint` is over (or under), -1 = none.
int stands_on(const std::vector<TerrainDraw*>& grounds, const std::vector<Mat4>& toLocal, Vec3 worldPoint) {
    for (std::size_t i = 0; i < grounds.size(); ++i) {
        const Vec3 p = toLocal[i].transform_point(worldPoint);
        if (std::fabs(p.x) <= grounds[i]->source.sizeX * 0.5f && std::fabs(p.z) <= grounds[i]->source.sizeZ * 0.5f)
            return int(i);
    }
    return -1;
}

// A road, a path or a painted patch: what of a MeshRenderer can be composed (the rest is drawn by itself).
// A mesh marked inGroundTexture that the pages can show as it is drawn: a plain lit opaque one. A page holds no
// emission, and a virtual texture would be read from its coarse copy, so those are drawn as ever.
bool composable(const MeshItem& mi, bool blended, AssetVirtual& virtuals) {
    if (!(mi.mr && mi.mr->inGroundTexture && mi.mesh && !mi.material && !mi.anim && !mi.water && !mi.impostor &&
          !mi.shell && !mi.foliage && !mi.crowd && !mi.hlod && !mi.canvas && !blended))
        return false;
    const MeshRenderer& mr = *mi.mr;
    // Unlit ones have their own look, and levels of detail differ from camera to camera, which would compose the pages
    // under them again for each.
    if (mr.unlit || mi.lodChild || (mr.lods.is_array() && !mr.lods.empty())) return false;
    const bool glows = mr.emissiveStrength > 0.0f;
    if (glows && (mr.emissive.r > 0.0f || mr.emissive.g > 0.0f || mr.emissive.b > 0.0f)) return false;
    for (const SubMesh& part : mi.mesh->parts) {
        if (glows && (part.emissiveFactor.r > 0.0f || part.emissiveFactor.g > 0.0f || part.emissiveFactor.b > 0.0f))
            return false;
        for (TextureAsset* t : {mi.tex ? mi.tex : part.texture, mi.normalTex ? mi.normalTex : part.normalTex,
                                part.mrTex, part.occlusionTex})
            if (t && (t->pending || virtuals.view(*t))) return false;
    }
    return true;
}

void overlays_of(const MeshItem& mi, bool linear, std::vector<GroundOverlay>& out) {
    const MeshRenderer& mr = *mi.mr;
    std::uint32_t index = 0;
    for (const SubMesh& part : mi.mesh->parts) {
        GroundOverlay o;
        o.entity = mi.entity.bits();
        o.index = index++;
        o.key = mix_hash(o.entity, o.index);
        o.world = mi.model;
        o.lo = mi.mesh->bmin;
        o.hi = mi.mesh->bmax;
        o.part = &part;
        o.albedo = mi.tex ? mi.tex : part.texture;
        o.normal = mi.normalTex ? mi.normalTex : part.normalTex;
        if (o.normal && o.normal->pending) o.normal = nullptr;
        o.mr = part.mrTex;
        o.occlusion = part.occlusionTex;
        bool authored = false;
        const Color partColor = part_base_color(mr, part, &authored);
        const Color base = to_scene(mr.color, linear) * (authored ? to_scene(partColor, linear) : partColor);
        o.color = Color{base.r * mi.tint.r, base.g * mi.tint.g, base.b * mi.tint.b, base.a};
        o.roughness = part.hasPbr ? part.roughness : mr.roughness;
        o.metallic = part.hasPbr ? part.metallic : mr.metallic;
        o.normalScale = mi.normalTex ? mr.normalScale : part.normalScale;
        o.occlusionStrength = part.occlusionStrength;
        o.alphaCutoff = part.alphaClip ? part.alphaCutoff : 0.0f;
        o.uvScale = mr.uvScale;
        o.contents = mi.mesh->geometryVersion;
        out.push_back(o);
    }
}

}  // namespace

bool gather_ground(const GroundGather& in, std::deque<TerrainDraw>& terrains, std::vector<MeshItem>& meshes,
                   std::vector<char>& blended, std::size_t meshCount, std::vector<std::uint64_t>& composed) {
    composed.clear();
    std::vector<TerrainDraw*> grounds;
    for (TerrainDraw& d : terrains)
        if (d.source.draw) grounds.push_back(&d);
    if (grounds.empty() || !in.textures->available(*in.gpu)) return false;
    std::vector<Mat4> toLocal;
    for (const TerrainDraw* d : grounds) toLocal.push_back(d->source.model.inverse());

    // The meshes composed leave the list; the others keep their order.
    std::vector<GroundOverlay> overlays;
    std::size_t kept = 0;
    for (std::size_t i = 0; i < meshes.size(); ++i) {
        const MeshItem& mi = meshes[i];
        if (i < meshCount && composable(mi, blended[i] != 0, in.assets->virtual_textures()) &&
            stands_on(grounds, toLocal, mi.model.transform_point((mi.mesh->bmin + mi.mesh->bmax) * 0.5f)) >= 0) {
            overlays_of(mi, in.linear, overlays);
            // What the main pass would have asked of texture streaming: the whole picture, the page decides what it reads.
            for (std::size_t k = overlays.size() - mi.mesh->parts.size(); k < overlays.size(); ++k)
                for (const TextureAsset* t :
                     {overlays[k].albedo, overlays[k].normal, overlays[k].mr, overlays[k].occlusion})
                    in.assets->want_texture(t, 0.0f);
            continue;
        }
        MeshItem& blends = meshes[i];
        if (i < meshCount && blended[i] == 0 && blends.mr && blends.mr->groundBlend > 0.0f && blends.mesh &&
            !blends.terrain && !blends.impostor && !blends.water && !blends.shell && !blends.canvas) {
            const int under = stands_on(grounds, toLocal,
                                        blends.model.transform_point((blends.mesh->bmin + blends.mesh->bmax) * 0.5f));
            if (under >= 0) {
                blends.groundUnder = grounds[std::size_t(under)];
                blends.groundKey = blends.groundUnder->source.entity;
            }
        }
        if (kept != i) {
            meshes[kept] = std::move(meshes[i]);
            blended[kept] = blended[i];
        }
        ++kept;
    }
    meshes.resize(kept);
    blended.resize(kept);
    std::stable_sort(overlays.begin(), overlays.end(), [](const GroundOverlay& a, const GroundOverlay& b) {
        return a.entity != b.entity ? a.entity < b.entity : a.index < b.index;
    });

    // The ground decals, on top, in their order.
    std::vector<std::pair<std::int32_t, GroundOverlay>> decals;
    in.world->each<Decal>([&](Entity e, Decal& d) {
        if (!d.inGroundTexture || !entity_active_in_scope(*in.world, in.scopeRoot, e)) return;
        if (in.drawn && !in.drawn(e)) return;
        const Mat4 box = in.world->world_matrix(e);
        for (float f : box.m)
            if (!std::isfinite(f)) return;
        if (stands_on(grounds, toLocal, box.transform_point(Vec3{0.0f, 0.0f, 0.0f})) < 0) return;
        composed.push_back(e.bits());
        GroundOverlay o;
        o.entity = e.bits();
        o.key = mix_hash(o.entity, 0xdecaull);
        o.contents = std::uint32_t(d.sortOrder);
        o.decal = true;
        o.world = box;
        o.lo = Vec3{-0.5f, -0.5f, -0.5f};
        o.hi = Vec3{0.5f, 0.5f, 0.5f};
        o.albedo = d.albedo.empty() ? nullptr : in.assets->texture(d.albedo);
        o.normal = d.normal.empty() ? nullptr : in.assets->texture(d.normal);
        const Color tint = to_scene(d.color, in.linear);
        o.color = Color{tint.r, tint.g, tint.b, d.color.a};
        o.opacity = std::clamp(d.opacity, 0.0f, 1.0f);
        o.normalScale = std::clamp(d.normalStrength, 0.0f, 4.0f);
        o.angleScale = 1.0f / std::max(std::cos(radians(std::clamp(d.angleFade, 0.0f, 90.0f))), 1e-3f);
        decals.emplace_back(d.sortOrder, o);
    });
    std::stable_sort(decals.begin(), decals.end(), [](const auto& a, const auto& b) {
        return a.first != b.first ? a.first < b.first : a.second.entity < b.second.entity;
    });
    for (auto& d : decals) overlays.push_back(d.second);
    std::sort(composed.begin(), composed.end());

    in.textures->begin_job(in.serial, in.world, in.cameraTags, std::move(overlays), in.complete);
    for (TerrainDraw* d : grounds) {
        GroundSource s = d->source;
        s.draw = d;
        s.linear = in.linear;
        s.grey = to_scene(d->mr.color, in.linear);
        in.textures->add(s, in.view);
    }
    in.textures->compose(*in.gpu, in.assets->white());
    return true;
}

bool GroundTextures::available(Gpu& gpu) {
    if (state_ != 0) return state_ > 0;
    gpu::Device& device = gpu.device();
    device_ = &device;
    state_ = -1;
    side_ = std::min(device.limits().maxImageSize2d / (2 * kPagePx), kGroundAtlasMaxSide);
    if (side_ < 4) {
        FA_WARN(
            "render",
            "Terrain.groundTexture: this GPU's textures are too small for its page atlases ({} pixels at most); the "
            "terrain blends its layers per pixel.",
            device.limits().maxImageSize2d);
        return false;
    }
    bool ok = true;
    auto make_atlas = [&](gpu::Image& image, gpu::View& view, gpu::View& target, int width, int height,
                          const char* label) {
        gpu::ImageDesc d;
        d.usage.colorAttachment = true;
        d.width = width;
        d.height = height;
        d.pixelFormat = gpu::PixelFormat::Rgba8;
        d.label = label;
        image = make_valid_image(device, d);
        if (!image.id) return false;
        view = make_texture_view(device, image, label);
        gpu::ViewDesc v;
        v.colorAttachment.image = image;
        v.label = label;
        target = device.make_view(v);
        return view.id && device.state(target) == gpu::ResourceState::Valid;
    };
    const int px = side_ * kPagePx;
    ok = make_atlas(ab_, abView_, abTarget_, 2 * px, px, "ground-colour-normal") &&
         make_atlas(c_, cView_, cTarget_, px, px, "ground-surface");

    const gpu::ShaderDesc descs[3] = {gpu::generated_shader_desc(device, ground_layers_shader_desc),
                                      gpu::generated_shader_desc(device, ground_mesh_shader_desc),
                                      gpu::generated_shader_desc(device, ground_decal_shader_desc)};
    const char* labels[3] = {"ground_layers", "ground_mesh", "ground_decal"};
    for (int i = 0; ok && i < 3; ++i) {
        shaders_[i] = make_shader(device, descs[i], labels[i]);
        ok = shaders_[i].id && device.state(shaders_[i]) == gpu::ResourceState::Valid;
    }
    auto make_pipeline = [&](gpu::PipelineDesc d, const char* label) {
        d.depth.pixelFormat = gpu::PixelFormat::None;
        d.depth.compare = gpu::CompareFunc::Always;
        d.depth.writeEnabled = false;
        d.colors[0].pixelFormat = gpu::PixelFormat::Rgba8;
        d.sampleCount = 1;
        d.label = label;
        const gpu::Pipeline p = device.make_pipeline(d);
        ok = ok && device.state(p) == gpu::ResourceState::Valid;
        return p;
    };
    if (ok) {
        gpu::PipelineDesc layers;
        layers.shader = shaders_[0];
        layers_ = make_pipeline(layers, "ground-layers");
        // Blended over the layers: a road writes colour, normal, roughness, metallic and occlusion; a decal writes colour and
        // normal; both add to the coverage. The alpha channels keep the height.
        const gpu::ColorMask meshMask[3] = {gpu::ColorMask::Rgb, gpu::ColorMask::Rgb, gpu::ColorMask::Rgb};
        const gpu::ColorMask decalMask[3] = {gpu::ColorMask::Rgb, gpu::ColorMask::Rg, gpu::ColorMask::B};
        for (int s = 0; s < 3; ++s) {
            gpu::PipelineDesc m;
            m.shader = shaders_[1];
            m.layout.buffers[0].stride = int(sizeof(MeshVertex));
            auto attr = [&](int slot, gpu::VertexFormat f, std::size_t offset) {
                m.layout.attrs[slot].format = f;
                m.layout.attrs[slot].offset = int(offset);
            };
            attr(ATTR_ground_mesh_position, gpu::VertexFormat::Float3, offsetof(MeshVertex, px));
            attr(ATTR_ground_mesh_normal, gpu::VertexFormat::Float3, offsetof(MeshVertex, nx));
            attr(ATTR_ground_mesh_texcoord0, gpu::VertexFormat::Float2, offsetof(MeshVertex, u));
            attr(ATTR_ground_mesh_tangent, gpu::VertexFormat::Float4, offsetof(MeshVertex, tx));
            attr(ATTR_ground_mesh_color0, gpu::VertexFormat::Ubyte4N, offsetof(MeshVertex, color));
            m.indexType = gpu::IndexType::Uint32;
            m.colors[0].blend.enabled = true;
            m.colors[0].blend.srcFactorRgb = gpu::BlendFactor::SrcAlpha;
            m.colors[0].blend.dstFactorRgb = gpu::BlendFactor::OneMinusSrcAlpha;
            m.colors[0].writeMask = meshMask[s];
            mesh_[s] = make_pipeline(m, "ground-road");
            gpu::PipelineDesc d;
            d.shader = shaders_[2];
            d.colors[0].blend = m.colors[0].blend;
            d.colors[0].writeMask = decalMask[s];
            decal_[s] = make_pipeline(d, "ground-decal");
        }
    }
    if (!ok) {
        FA_ERROR(
            "render",
            "Terrain.groundTexture: the GPU refused the atlases or the programs of the ground texture (see the log "
            "lines above); the terrain blends its layers per pixel.");
        destroy();
        state_ = -1;
        return false;
    }
    pool_ = cache_.add_pool(side_);
    state_ = 1;
    return true;
}

void GroundTextures::destroy() {
    for (auto& [key, r] : records_) release(r);
    records_.clear();
    job_.clear();
    overlays_.clear();
    cache_ = VirtualCache{};
    if (device_) {
        gpu::Device& d = *device_;
        for (gpu::Pipeline* p : {&layers_, &mesh_[0], &mesh_[1], &mesh_[2], &decal_[0], &decal_[1], &decal_[2]}) {
            if (p->id) d.destroy_pipeline(*p);
            *p = {};
        }
        for (gpu::Shader& s : shaders_) {
            if (s.id) d.destroy_shader(s);
            s = {};
        }
        for (gpu::View* v : {&abView_, &cView_, &abTarget_, &cTarget_}) {
            if (v->id) d.destroy_view(*v);
            *v = {};
        }
        for (gpu::Image* i : {&ab_, &c_}) {
            if (i->id) d.destroy_image(*i);
            *i = {};
        }
    }
    device_ = nullptr;
    pool_ = -1;
    state_ = 0;
}

void GroundTextures::release(Record& r) {
    if (r.id) cache_.remove_texture(r.id);
    r.id = 0;
}

void GroundTextures::begin_job(std::uint64_t serial, const World* world, std::uint64_t cameraTags,
                               std::vector<GroundOverlay> overlays, bool complete) {
    if (serial != serial_) {
        serial_ = serial;
        composedFrame_ = 0;
        lastViews_ = frameViews_;
        frameViews_ = 0;
        for (auto it = records_.begin(); it != records_.end();) {
            if (it->second.used + kGroundKeepFrames < serial) {
                release(it->second);
                it = records_.erase(it);
            } else {
                ++it;
            }
        }
    }
    ++jobs_;
    ++frameViews_;
    cache_.begin_frame(serial);
    world_ = world;
    tags_ = cameraTags;
    overlays_ = std::move(overlays);
    complete_ = complete;
    job_.clear();
}

void GroundTextures::mark(Record& r, const std::array<float, 4>& uv) {
    const VtGeometry& g = r.geometry;
    for (int l = 0; l < g.levels(); ++l) {
        const float w = float(g.level_width(l)), h = float(g.level_height(l));
        // The borders of the neighbours hold the same texels.
        auto page = [](float texel, int pages) {
            return std::clamp(int(std::floor(std::clamp(texel, -1.0e6f, 1.0e6f) / float(kVtPageSize))), 0, pages - 1);
        };
        const float margin = float(kVtBorder + 1);
        const int x0 = page(uv[0] * w - margin, g.pages_x(l)), x1 = page(uv[2] * w + margin, g.pages_x(l));
        const int y0 = page(uv[1] * h - margin, g.pages_y(l)), y1 = page(uv[3] * h + margin, g.pages_y(l));
        for (int y = y0; y <= y1; ++y)
            for (int x = x0; x <= x1; ++x) {
                std::uint8_t& d = r.dirty[std::size_t(g.page_index(l, x, y))];
                if (!d) ++r.dirtyCount;
                d = 1;
            }
    }
}

void GroundTextures::mark_all(Record& r) {
    std::fill(r.dirty.begin(), r.dirty.end(), std::uint8_t(1));
    r.dirtyCount = int(r.dirty.size());
}

void GroundTextures::place(Record& r) {
    const Mat4 toLocal = r.source.model.inverse();
    const std::array<float, 4> whole{0.0f, 0.0f, 1.0f, 1.0f};
    r.overlays.clear();
    for (std::size_t i = 0; i < overlays_.size(); ++i) {
        const GroundOverlay& o = overlays_[i];
        Placed p;
        p.rect = footprint(o, toLocal, r.sizeX, r.sizeZ);
        if (!overlaps(p.rect, whole)) continue;
        p.hash = overlay_hash(o, toLocal);
        r.overlays.push_back(i);
        const auto [was, added] = r.placed.try_emplace(o.key);
        if (added) {
            mark(r, p.rect);
        } else if (was->second.hash != p.hash) {
            mark(r, p.rect);
            mark(r, was->second.rect);
        }
        p.seen = jobs_;
        was->second = p;
    }
    std::erase_if(r.placed, [&](const auto& entry) {
        if (entry.second.seen == jobs_) return false;
        mark(r, entry.second.rect);
        return true;
    });
}

namespace {

// The lowest and highest local height of the terrain over a part of it (in uv), from the tiles of the level of detail that
// cover it: what a page is culled and measured against.
std::pair<float, float> height_range(const GroundSource& s, float u0, float v0, float u1, float v1) {
    const TerrainTileBounds* b = s.bounds;
    if (!b || !b->built() || b->samples() < 2) return {s.lowest, s.highest};
    const int cells = b->samples() - 1;
    auto cell = [&](float u) { return std::clamp(int(u * float(cells)), 0, cells - 1); };
    const int c0 = cell(u0), c1 = cell(u1), r0 = cell(v0), r1 = cell(v1);
    int level = 0;
    while (level + 1 < b->levels() && (32 << level) < std::max(c1 - c0, r1 - r0)) ++level;
    const int size = 32 << level, last = b->tiles_per_side(level) - 1;
    std::uint16_t lo = 0xffff, hi = 0;
    for (int ty = std::min(r0 / size, last); ty <= std::min(r1 / size, last); ++ty)
        for (int tx = std::min(c0 / size, last); tx <= std::min(c1 / size, last); ++tx) {
            lo = std::min(lo, b->min_raw(level, tx, ty));
            hi = std::max(hi, b->max_raw(level, tx, ty));
        }
    const float a = s.heightOffset + s.heightScale * float(lo) * (1.0f / kTerrainRawMax);
    const float z = s.heightOffset + s.heightScale * float(hi) * (1.0f / kTerrainRawMax);
    return {std::min(a, z), std::max(a, z)};
}

}  // namespace

// The pages the view needs, best first: a page is split while its texels are bigger than a pixel at its closest point, the
// one whose texels cover the most pixels first, until the view's share of the atlases is asked for. So a view that needs more
// than there is room for gets coarser pages evenly, not sharp ones here and blurred ones there.
void GroundTextures::want_pages() {
    struct Page {
        float score;  // pixels a texel of the page covers
        int record, level, x, y;
        bool operator<(const Page& o) const {
            return std::tie(score, level, o.record, o.y, o.x) < std::tie(o.score, o.level, record, y, x);
        }
    };
    const GroundView& v = view_;
    std::priority_queue<Page> open;
    int asked = 0;
    auto ask = [&](int record, int level, int x, int y) {
        const Record& r = *job_[std::size_t(record)];
        const VtGeometry& g = r.geometry;
        const float w = float(g.level_width(level)), h = float(g.level_height(level));
        const float u0 = float(x * kVtPageSize) / w, u1 = std::min(float((x + 1) * kVtPageSize) / w, 1.0f);
        const float v0 = float(y * kVtPageSize) / h, v1 = std::min(float((y + 1) * kVtPageSize) / h, 1.0f);
        const auto [low, high] = height_range(r.source, u0, v0, u1, v1);
        const Vec3 lo{(u0 - 0.5f) * r.sizeX, low, (v0 - 0.5f) * r.sizeZ};
        const Vec3 hi{(u1 - 0.5f) * r.sizeX, high, (v1 - 0.5f) * r.sizeZ};
        if (!box_in_frustum(v.viewProj, v.z01, lo, hi, r.source.model)) return;
        cache_.want(r.id, level, x, y);
        ++asked;
        if (level == 0) return;
        float metres = v.pixel;
        if (!v.ortho) {
            const Vec3 cam = r.source.model.inverse().transform_point(v.camera);
            const Vec3 closest{std::clamp(cam.x, lo.x, hi.x), std::clamp(cam.y, lo.y, hi.y),
                               std::clamp(cam.z, lo.z, hi.z)};
            metres = length(cam - closest) * v.pixel;
        }
        const float texels = metres * std::max(float(g.width) / r.sizeX, float(g.height) / r.sizeZ);
        const float score = std::ldexp(1.0f, level) / std::clamp(texels, 1.0e-6f, 1.0e9f);
        if (score > 1.0f) open.push({score, record, level, x, y});
    };
    for (std::size_t i = 0; i < job_.size(); ++i) ask(int(i), job_[i]->geometry.levels() - 1, 0, 0);
    const int share = side_ * side_ * kGroundWantedShare / 8 / std::max({1, frameViews_, lastViews_});
    while (!open.empty() && asked + 4 <= share) {
        const Page p = open.top();
        open.pop();
        const VtGeometry& g = job_[std::size_t(p.record)]->geometry;
        for (int cy = 2 * p.y; cy <= 2 * p.y + 1; ++cy)
            for (int cx = 2 * p.x; cx <= 2 * p.x + 1; ++cx)
                if (cx < g.pages_x(p.level - 1) && cy < g.pages_y(p.level - 1)) ask(p.record, p.level - 1, cx, cy);
    }
}

void GroundTextures::add(const GroundSource& s, const GroundView& view) {
    if (state_ <= 0 || !s.draw || !s.heights || !(s.sizeX > 0.0f) || !(s.sizeZ > 0.0f)) return;
    Record& r = records_[{world_, tags_, s.entity}];
    const float tpm = std::clamp(s.texelsPerMetre, 0.25f, 512.0f);
    auto texels = [&](float metres) { return int(std::clamp(std::ceil(metres * tpm), 1.0f, float(kGroundMaxTexels))); };
    // One scale for both sides, so that a long terrain keeps square texels where the cap cuts it.
    const float fit = std::min(1.0f, float(kGroundMaxTexels) / (std::max(s.sizeX, s.sizeZ) * tpm));
    VtGeometry geometry;
    geometry.width = texels(s.sizeX * fit);
    geometry.height = texels(s.sizeZ * fit);
    const TerrainHeights& th = *s.heights;
    if (!r.id || geometry.width != r.geometry.width || geometry.height != r.geometry.height || s.sizeX != r.sizeX ||
        s.sizeZ != r.sizeZ || s.linear != r.linear || th.id != r.heights) {
        release(r);
        r = Record{};
        r.geometry = geometry;
        r.sizeX = s.sizeX;
        r.sizeZ = s.sizeZ;
        r.linear = s.linear;
        r.heights = th.id;
        r.heightsVersion = th.version;
        for (int m = 0; m < 2; ++m) {
            r.splatVersion[m] = th.splat[std::size_t(m)].version;
            r.splatSerial[m] = th.splat[std::size_t(m)].serial;
        }
        r.id = cache_.add_texture(geometry, pool_);
        r.dirty.assign(std::size_t(geometry.page_count()), 0);
    }
    r.used = serial_;
    r.source = s;
    r.job = jobs_;
    job_.push_back(&r);

    // What the layers are made of: the arrays of their pictures, their values and the grid.
    std::uint64_t pictures = mix_hash(s.draw->textures[1]->gpu_view().id, s.draw->textures[2]->gpu_view().id);
    for (int row = 5; row < 16; ++row)
        for (float f : s.draw->params[row]) pictures = mix_float(pictures, f);
    pictures = mix_float(pictures, s.draw->relief[0][2]);
    for (float f : {s.grey.r, s.grey.g, s.grey.b, s.draw->mr.roughness, s.draw->mr.metallic})
        pictures = mix_float(pictures, f);
    if (pictures != r.pictures) {
        r.pictures = pictures;
        mark_all(r);
    }
    if (th.version != r.heightsVersion) {
        TerrainRect rect;
        const float cells = float(std::max(1, th.samples - 1));
        if (!th.dirty_since(r.heightsVersion, rect))
            mark_all(r);
        else if (!rect.empty())
            // A sample moves the normals of the cells around it.
            mark(r, {float(rect.c0 - 2) / cells, float(rect.r0 - 2) / cells, float(rect.c1 + 2) / cells,
                     float(rect.r1 + 2) / cells});
        r.heightsVersion = th.version;
    }
    for (int m = 0; m < 2; ++m) {
        const TerrainSplat& map = th.splat[std::size_t(m)];
        if (map.serial != r.splatSerial[m]) {  // another map (Terrain.splatMaps changed): its versions start over
            r.splatSerial[m] = map.serial;
            r.splatVersion[m] = map.version;
            mark_all(r);
            continue;
        }
        if (map.version == r.splatVersion[m]) continue;
        TerrainRect rect;
        const float size = float(std::max(1, map.size));
        if (!map.dirty_since(r.splatVersion[m], rect))
            mark_all(r);
        else if (!rect.empty())
            mark(r, {float(rect.c0 - 1) / size, float(rect.r0 - 1) / size, float(rect.c1 + 2) / size,
                     float(rect.r1 + 2) / size});
        r.splatVersion[m] = map.version;
    }
    place(r);
    view_ = view;
}

void GroundTextures::draw_page(Gpu& gpu, const TextureAsset* white, Record& r, int level, int x, int y, int slot,
                               bool surfacePass) {
    gpu::CommandList& list = gpu.commands();
    const VtGeometry& g = r.geometry;
    const float w = float(g.level_width(level)), h = float(g.level_height(level));
    const float t0x = float(x * kVtPageSize - kVtBorder), t0y = float(y * kVtPageSize - kVtBorder);
    const std::array<float, 4> uv{t0x / w, t0y / h, (t0x + float(kPagePx)) / w, (t0y + float(kPagePx)) / h};
    const float rect[4] = {(uv[0] - 0.5f) * r.sizeX, (uv[1] - 0.5f) * r.sizeZ, (uv[2] - 0.5f) * r.sizeX,
                           (uv[3] - 0.5f) * r.sizeZ};
    const float stepX = r.sizeX / w, stepZ = r.sizeZ / h;
    const float flip = gpu.is_gl() ? 1.0f : 0.0f;
    const float linear = r.linear ? 1.0f : 0.0f;
    const TerrainDraw& draw = *r.source.draw;
    const Mat4 toLocal = r.source.model.inverse();

    ground_page_vs_params_t vs{};
    std::memcpy(vs.rect, rect, sizeof rect);
    vs.flip[0] = flip;

    const int sections = surfacePass ? 1 : 2;
    for (int i = 0; i < sections; ++i) {
        const int section = surfacePass ? 2 : i;
        const int px = (slot % side_) * kPagePx + (section == 1 ? side_ * kPagePx : 0);
        const int py = (slot / side_) * kPagePx;
        // Row 0 of the atlas is the first row in memory, which is where the terrain reads the page: on GL that is the bottom
        // one of the target (the vertex shader's `flip` turns the picture, this turns where the page goes).
        list.set_viewport(px, py, kPagePx, kPagePx, !gpu.is_gl());
        list.set_scissor(px, py, kPagePx, kPagePx, !gpu.is_gl());
        {
            list.set_pipeline(layers_);
            gpu::Bindings b;
            b.views[VIEW_ground_height_tex] = draw.textures[0]->gpu_view();
            b.views[VIEW_ground_lay_albedo] = draw.textures[1]->gpu_view();
            b.views[VIEW_ground_lay_normal] = draw.textures[2]->gpu_view();
            b.views[VIEW_ground_lay_control] = draw.textures[3]->gpu_view();
            b.samplers[SMP_ground_height_smp] = gpu.sampler(SamplerKind::Nearest);
            b.samplers[SMP_ground_layer_smp] = gpu.sampler(SamplerKind::LinearRepeat);
            b.samplers[SMP_ground_control_smp] = gpu.sampler(SamplerKind::LinearClamp);
            list.set_bindings(b);
            ground_layers_params_t u{};
            std::memcpy(u.grid, draw.params[5], sizeof u.grid);
            std::memcpy(u.cam, draw.params[4], sizeof u.cam);
            std::memcpy(u.tex, draw.params[6], sizeof u.tex);
            std::memcpy(u.nrm, draw.params[7], sizeof u.nrm);
            std::memcpy(u.layer, draw.params[8], sizeof u.layer);
            u.section[0] = float(section);
            u.section[1] = stepX;
            u.section[2] = stepZ;
            u.section[3] = linear;
            u.grey[0] = r.source.grey.r;
            u.grey[1] = r.source.grey.g;
            u.grey[2] = r.source.grey.b;
            u.grey[3] = draw.mr.roughness;
            u.bare[0] = draw.mr.metallic;
            u.bare[1] = draw.relief[0][2];
            list.set_uniforms(UB_ground_page_vs_params, gpu::Range{&vs, sizeof vs});
            list.set_uniforms(UB_ground_layers_params, gpu::Range{&u, sizeof u});
            list.draw(0, 3, 1);
        }
        for (const std::size_t index : r.overlays) {
            const GroundOverlay& o = overlays_[index];
            const auto placed = r.placed.find(o.key);
            if (placed == r.placed.end() || !overlaps(placed->second.rect, uv)) continue;
            if (!o.decal) {
                list.set_pipeline(mesh_[section]);
                gpu::Bindings b;
                b.vertexBuffers[0] = o.part->vb;
                b.vertexBufferOffsets[0] = o.part->vertex_offset();
                b.indexBuffer = o.part->ib;
                b.indexBufferOffset = o.part->ibOffset;
                const TextureAsset* maps[4] = {o.albedo, o.normal, o.mr, o.occlusion};
                const int views[4] = {VIEW_ground_map_base, VIEW_ground_map_normal, VIEW_ground_map_mr,
                                      VIEW_ground_map_occlusion};
                ground_mesh_params_t u{};
                for (int k = 0; k < 4; ++k) {
                    const TextureAsset* t = maps[k] ? maps[k] : white;
                    b.views[views[k]] = t->gpu_view();
                    uv_corners(maps[k], u.rects[k]);
                    u.fixes[k] = maps[k] ? float(maps[k]->tex_fix(r.linear, k == 0)) : 0.0f;
                }
                b.samplers[SMP_ground_mesh_smp] = gpu.sampler(SamplerKind::LinearRepeat);
                list.set_bindings(b);
                const Mat4 local = toLocal * o.world;
                ground_mesh_vs_params_t mv{};
                std::memcpy(mv.to_local, local.m, sizeof local.m);
                std::memcpy(mv.area, rect, sizeof rect);
                mv.mflip[0] = flip;
                mv.uv_scale[0] = o.uvScale.x;
                mv.uv_scale[1] = o.uvScale.y;
                u.base[0] = o.color.r;
                u.base[1] = o.color.g;
                u.base[2] = o.color.b;
                u.base[3] = o.color.a;
                u.pbr[0] = o.metallic;
                u.pbr[1] = o.roughness;
                u.pbr[2] = o.normalScale;
                u.pbr[3] = o.occlusionStrength;
                u.opts[0] = float(section);
                u.opts[1] = o.normal ? 1.0f : 0.0f;
                u.opts[2] = o.alphaCutoff;
                u.opts[3] = linear;
                list.set_uniforms(UB_ground_mesh_vs_params, gpu::Range{&mv, sizeof mv});
                list.set_uniforms(UB_ground_mesh_params, gpu::Range{&u, sizeof u});
                list.draw(0, o.part->indexCount, 1);
            } else {
                if (section == 1 && !o.normal) continue;
                list.set_pipeline(decal_[section]);
                gpu::Bindings b;
                b.views[VIEW_ground_height_tex] = draw.textures[0]->gpu_view();
                b.views[VIEW_ground_dec_albedo] = (o.albedo ? o.albedo : white)->gpu_view();
                b.views[VIEW_ground_dec_normal] = (o.normal ? o.normal : white)->gpu_view();
                b.samplers[SMP_ground_height_smp] = gpu.sampler(SamplerKind::Nearest);
                b.samplers[SMP_ground_decal_smp] = gpu.sampler(SamplerKind::LinearClamp);
                list.set_bindings(b);
                const Mat4 box = (toLocal * o.world).inverse();
                ground_decal_params_t u{};
                std::memcpy(u.grid, draw.params[5], sizeof u.grid);
                std::memcpy(u.cam, draw.params[4], sizeof u.cam);
                for (int c = 0; c < 4; ++c) {
                    u.row0[c] = box.at(c, 0);
                    u.row1[c] = box.at(c, 1);
                    u.row2[c] = box.at(c, 2);
                }
                u.tint[0] = o.color.r;
                u.tint[1] = o.color.g;
                u.tint[2] = o.color.b;
                u.tint[3] = o.color.a;
                u.prm[0] = o.opacity;
                u.prm[1] = o.normalScale;
                u.prm[2] = o.angleScale;
                uv_corners(o.albedo, u.uvrect[0]);
                uv_corners(o.normal, u.uvrect[1]);
                u.opts[0] = float(section);
                u.opts[1] = stepX;
                u.opts[2] = stepZ;
                u.opts[3] = linear;
                u.fixes[0] = o.albedo ? float(o.albedo->tex_fix(r.linear, true)) : 0.0f;
                u.fixes[1] = o.normal ? float(o.normal->tex_fix(r.linear, false)) : 0.0f;
                list.set_uniforms(UB_ground_page_vs_params, gpu::Range{&vs, sizeof vs});
                list.set_uniforms(UB_ground_decal_params, gpu::Range{&u, sizeof u});
                list.draw(0, 3, 1);
            }
        }
    }
}

void GroundTextures::compose(Gpu& gpu, const TextureAsset* white) {
    if (state_ <= 0 || job_.empty() || gpu.commands().pass_state() != gpu::PassState::None) return;
    want_pages();
    const int budget = complete_ ? side_ * side_ : std::max(0, kGroundPagesPerFrame - composedFrame_);
    // The coarsest page of every terrain goes in whatever the budget says: there is never a hole.
    int unready = 0;
    for (const Record* r : job_) unready += cache_.ready(r->id) ? 0 : 1;
    struct Work {
        Record* record;
        int level, x, y, slot;
    };
    std::vector<Work> work;
    std::vector<VtLoad> loads = cache_.plan(std::max(budget, unready));
    std::vector<VtLoad> drawn;
    for (const VtLoad& load : loads) {
        const auto it = std::find_if(job_.begin(), job_.end(), [&](const Record* r) { return r->id == load.texture; });
        if (it == job_.end()) {  // another view's terrain: its sources are not at hand, a later job of its own draws it
            cache_.failed(load);
            continue;
        }
        Record& r = **it;
        std::uint8_t& d = r.dirty[std::size_t(r.geometry.page_index(load.level, load.x, load.y))];
        if (d) --r.dirtyCount;
        d = 0;
        work.push_back({&r, load.level, load.x, load.y, load.slot});
        drawn.push_back(load);
    }
    // Then the resident pages something changed under, coarse to fine, drawn again where they are: the old picture shows until
    // then. A page that is not resident is drawn when it is loaded.
    for (Record* r : job_) {
        if (r->dirtyCount == 0) continue;
        const VtGeometry& g = r->geometry;
        for (int l = g.levels() - 1; l >= 0 && r->dirtyCount > 0; --l)
            for (int y = 0; y < g.pages_y(l); ++y)
                for (int x = 0; x < g.pages_x(l); ++x) {
                    std::uint8_t& d = r->dirty[std::size_t(g.page_index(l, x, y))];
                    if (!d) continue;
                    const int slot = cache_.slot(r->id, l, x, y);
                    if (slot >= 0) {
                        if (int(work.size()) >= budget) continue;
                        work.push_back({r, l, x, y, slot});
                    }
                    d = 0;
                    --r->dirtyCount;
                }
    }
    if (work.empty()) return;
    gpu::CommandList& list = gpu.commands();
    for (int pass = 0; pass < 2; ++pass) {
        gpu::PassDesc p;
        p.label = pass == 0 ? "ground-pages" : "ground-pages-surface";
        p.color = pass == 0 ? abTarget_ : cTarget_;
        p.format = {gpu::PixelFormat::Rgba8, gpu::PixelFormat::None, 1};
        p.colorLoad = gpu::LoadAction::Load;
        list.begin_pass(p);
        for (const Work& w : work) draw_page(gpu, white, *w.record, w.level, w.x, w.y, w.slot, pass == 1);
        list.end_pass();
    }
    for (const VtLoad& load : drawn) cache_.loaded(load);
    composedFrame_ += int(work.size());
    composed_ += work.size();
}

void GroundTextures::append(std::vector<float>& texels, int& rows) {
    for (Record* r : job_) {
        r->base = -1;
        r->source.draw->groundRecord = -1;
        float (&ground)[kGroundRows][4] = r->source.draw->ground;
        ground[0][0] = -1.0f;
        if (!cache_.ready(r->id)) continue;
        const std::vector<float>& table = cache_.table(r->id);
        const std::size_t base = std::size_t(rows) * kLightTextureWidth;
        const std::size_t entries = (table.size() + 3) / 4;
        const std::size_t count = entries + 6;  // and the record of groundBlend
        const std::size_t more = (count + kLightTextureWidth - 1) / kLightTextureWidth;
        texels.resize((base + more * kLightTextureWidth) * 4, 0.0f);
        std::copy(table.begin(), table.end(), texels.begin() + std::ptrdiff_t(base * 4));
        rows += int(more);
        r->base = static_cast<long long>(base);
        const VtGeometry& g = r->geometry;
        const float values[kGroundRows][4] = {
            {float(base), float(g.width), float(g.height), float(side_ * kPagePx)},
            {1.0f / r->sizeX, 1.0f / r->sizeZ, float(g.width) / r->sizeX, float(g.levels())},
            {float(g.height) / r->sizeZ, r->linear ? 1.0f : 0.0f, 0.0f, 0.0f},
            {0.0f, 0.0f, 0.0f, 0.0f}};
        std::memcpy(ground, values, sizeof values);
        // What a mesh reads to fade into this ground (mesh_common.glsl fa_ground_blend).
        const GroundSource& src = r->source;
        const Mat4 toLocal = src.model.inverse();
        const float up = length(Vec3{src.model.at(1, 0), src.model.at(1, 1), src.model.at(1, 2)});
        float record[6][4] = {{toLocal.at(0, 0), toLocal.at(1, 0), toLocal.at(2, 0), toLocal.at(3, 0)},
                              {toLocal.at(0, 1), toLocal.at(1, 1), toLocal.at(2, 1), toLocal.at(3, 1)},
                              {toLocal.at(0, 2), toLocal.at(1, 2), toLocal.at(2, 2), toLocal.at(3, 2)},
                              {float(base), float(g.width), float(g.height), float(side_ * kPagePx)},
                              {1.0f / r->sizeX, 1.0f / r->sizeZ, float(g.levels()), r->linear ? 1.0f : 0.0f},
                              {src.heightOffset, src.heightScale, up, 0.0f}};
        std::memcpy(texels.data() + (base + entries) * 4, record, sizeof record);
        src.draw->groundRecord = int(base + entries);
    }
}

GroundStats GroundTextures::stats() const {
    GroundStats out;
    if (state_ <= 0) return out;
    const VtCacheStats c = cache_.stats();
    out.terrains = c.textures;
    out.residentPages = c.resident;
    out.capacity = c.capacity;
    out.composed = composed_;
    out.composedFrame = composedFrame_;
    out.bytes = std::uint64_t(side_ * kPagePx) * std::uint64_t(side_ * kPagePx) * 4u * 3u;
    return out;
}

}  // namespace fa::render
