// The GPU and per-frame side of the virtual shadow maps of the sun (renderer_vsm.h): the atlas of the pages, what each camera
// asks for, what the casters dirty, the draws of one frame and the copies into the atlas. The draws themselves are made by
// renderer_draw.cpp with the pipelines of the cascades.
#include "renderer_vsm.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <span>

#include "mesh_batch.h"
#include "render_jobs.h"
#include "render_features.h"
#include "render_scene.h"
#include "renderer_impl.h"
#include "renderer_terrain.h"
#include "shader_cache.h"
#include "shaders/vsm.glsl.h"

namespace fa::render {
namespace {

constexpr std::uint64_t kVsmAtlasMaxBytes = 512ull << 20;

std::uint64_t mix(std::uint64_t h, std::uint64_t v) {
    h = (h ^ v) * 0x9e3779b97f4a7c15ull;
    return h ^ (h >> 29);
}
std::uint64_t mix_floats(std::uint64_t h, const float* v, std::size_t n) {
    for (std::size_t i = 0; i < n; ++i) {
        std::uint32_t bits = 0;
        std::memcpy(&bits, v + i, sizeof(bits));
        h = mix(h, bits);
    }
    return h;
}

void forget_view(gpu::Device& device, VsmView& v) {
    if (v.ticket.valid()) device.release_buffer_read(v.ticket);
    if (v.markView.id) device.destroy_view(v.markView);
    if (v.markBuffer.id) device.destroy_buffer(v.markBuffer);
    v.ticket = {};
    v.markView = {};
    v.markBuffer = {};
}

// Everything that shapes the shadow of an item but its box.
std::uint64_t caster_signature(const MeshItem& mi) {
    std::uint64_t h = mix(0x51ull, std::uint64_t(reinterpret_cast<std::uintptr_t>(mi.mesh)));
    h = mix(h, mi.mesh ? mi.mesh->geometryVersion : 0);
    if (mi.mesh)
        for (const SubMesh& p : mi.mesh->parts) {
            h = mix(h, (std::uint64_t(p.vb.id) << 32) ^ std::uint64_t(p.skinVb.id));
            h = mix(h, std::uint64_t(p.indexCount));
            if (p.texture) h = mix(h, p.texture->view.id);
        }
    for (int c = 0; c < 3; ++c)
        for (int r = 0; r < 3; ++r) h = mix_floats(h, &mi.model.m[c * 4 + r], 1);
    if (mi.mr) {
        h = mix_floats(h, &mi.mr->uvScale.x, 1);
        h = mix_floats(h, &mi.mr->uvScale.y, 1);
    }
    h = mix(h, mi.paramsHash);
    h = mix(h, mi.colorsHash);
    if (mi.material) {
        h = mix(h, std::uint64_t(reinterpret_cast<std::uintptr_t>(mi.material)));
        h = mix(h, std::uint64_t(mi.material->generation));
    }
    if (mi.tex) h = mix(h, mi.tex->view.id);
    h = mix(h, std::uint64_t(reinterpret_cast<std::uintptr_t>(mi.lm.mesh)));
    if (mi.morphW) h = mix_floats(h, mi.morphW->weights.data(), mi.morphW->weights.size());
    if (mi.terrain || mi.impostor || mi.shell) h = mix_floats(h, mi.terrainNode.data(), mi.terrainNode.size());
    if (mi.terrain) h = mix(h, mi.terrain->contents);
    if (mi.anim)
        for (const std::vector<Mat4>& palette : mi.anim->skinPalettes)
            for (const Mat4& joint : palette) h = mix_floats(h, joint.m, 16);
    return h;
}

// Which caster this is from one frame to the next. The nodes of a terrain, the instances of a foliage and the cards of the
// impostors share an entity (or have none): where they stand tells them apart.
std::uint64_t caster_id(const MeshItem& mi, const DVec3& origin) {
    std::uint64_t h = mix(0x1dull, std::uint64_t(mi.entity.bits()));
    h = mix(h, std::uint64_t(reinterpret_cast<std::uintptr_t>(mi.mesh)));
    if (mi.foliage || mi.terrain || mi.impostor || mi.shell || mi.crowd || !mi.entity) {
        const DVec3 at = origin + DVec3{mi.model.at(3, 0), mi.model.at(3, 1), mi.model.at(3, 2)};
        h = mix(h, std::uint64_t(std::llround(at.x * 100.0)));
        h = mix(h, std::uint64_t(std::llround(at.y * 100.0)));
        h = mix(h, std::uint64_t(std::llround(at.z * 100.0)));
        if (mi.terrain)
            for (int i = 0; i < 4; ++i) h = mix_floats(h, &mi.terrainNode[std::size_t(i)], 1);
    }
    return h;
}

}  // namespace

void vsm_new_frame(VsmState& s, Gpu& gpu, const void* world, std::uint64_t generation, std::uint64_t frame) {
    if (s.frame == frame) return;
    gpu::Device& device = gpu.device();
    for (Target& t : s.retired) destroy_target(device, t);
    s.retired.clear();
    s.jobsUsed = 0;
    s.cut = false;
    if (s.world != world || s.generation != generation) {
        // Another scene: nothing of the old one is kept.
        for (VsmView& v : s.views) forget_view(device, v);
        s.views.clear();
        if (s.pool.size() > 0) s.pool.reset(s.pool.size());
        s.haveLight = false;
        s.anchor = {};
        s.demand = {0, 1.0f, 0.0f};
        s.cooldown = 0;
        s.world = world;
        s.generation = generation;
    } else if (s.pool.size() > 0) {
        s.demand.asked = s.pool.asked_in(s.frame) + s.overflow;
        step_page_bias(std::span<PageDemand>(&s.demand, 1), s.pool.size(), s.cooldown);
    }
    s.frame = frame;
    s.frameExact = s.exact;
    s.exact = false;
    s.asked = s.drawn = s.missing = s.overflow = 0;
    std::erase_if(s.views, [&](VsmView& v) {
        if (frame - v.lastUsed <= kVsmViewLife) return false;
        // Its casters are forgotten with it, so its pictures could not be told to change: they go too.
        s.pool.release_view(v.id);
        forget_view(device, v);
        return true;
    });
}

bool vsm_shaders(VsmState& s, Gpu& gpu, std::string& why) {
    if (s.shaderState == 0) {
        gpu::Device& device = gpu.device();
        auto make = [&](const gpu::ShaderDesc& desc, const char* name, gpu::Shader& out) {
            out = make_shader(device, desc, name);
            return out.id && device.state(out) == gpu::ResourceState::Valid;
        };
        const bool ok = make(gpu::generated_shader_desc(device, vsm_clear_shader_desc), "vsm_clear", s.clearShader) &&
                        make(gpu::generated_shader_desc(device, vsm_mark_shader_desc), "vsm_mark", s.markShader) &&
                        make(gpu::generated_shader_desc(device, vsm_copy_shader_desc), "vsm_copy", s.copyShader);
        s.shaderState = ok ? 1 : -1;
        if (ok) {
            gpu::PipelineDesc d;
            d.shader = s.copyShader;
            d.layout.buffers[0].stride = 32;
            d.layout.buffers[0].stepFunc = gpu::VertexStep::PerInstance;
            d.layout.attrs[ATTR_vsm_copy_dst].format = gpu::VertexFormat::Float4;
            d.layout.attrs[ATTR_vsm_copy_src].format = gpu::VertexFormat::Float4;
            d.layout.attrs[ATTR_vsm_copy_src].offset = 16;
            d.depth.pixelFormat = gpu::PixelFormat::None;
            d.depth.compare = gpu::CompareFunc::Always;
            d.depth.writeEnabled = false;
            d.colors[0].pixelFormat = gpu::PixelFormat::R32F;
            d.sampleCount = 1;
            d.label = "shadow-pages-copy";
            s.copyPipeline = device.make_pipeline(d);
            if (device.state(s.copyPipeline) != gpu::ResourceState::Valid ||
                device.state(gpu.compute_pipeline(s.clearShader)) != gpu::ResourceState::Valid ||
                device.state(gpu.compute_pipeline(s.markShader)) != gpu::ResourceState::Valid)
                s.shaderState = -1;
        }
    }
    if (s.shaderState < 0)
        why = "this graphics driver refused the programs of the shadow pages (see the log lines above)";
    return s.shaderState > 0;
}

VsmJob* vsm_plan(VsmState& s, Gpu& gpu, const std::string& viewName, std::uint64_t frame, const DVec3& worldOrigin,
                 const VsmPlanIn& in, std::string& why) {
    gpu::Device& device = gpu.device();
    std::size_t at = 0;
    while (at < s.views.size() && s.views[at].name != viewName) ++at;
    if (at == s.views.size()) {
        if (s.views.size() >= std::size_t(kVsmMaxViews)) {
            why = "more than 8 cameras ask for shadow pages";
            return nullptr;
        }
        s.views.emplace_back();
        s.views.back().name = viewName;
        s.views.back().id = ++s.viewIds;
        s.cut = true;
    }
    VsmView& view = s.views[at];
    view.lastUsed = frame;
    const CameraInfo& cam = *in.camera;

    const float len = length(in.lightDir);
    const Vec3 dir = len > 1e-6f && std::isfinite(len) ? in.lightDir * (1.0f / len) : Vec3{0, -1, 0};
    const DVec3 camAbs = worldOrigin + DVec3{cam.position.x, cam.position.y, cam.position.z};
    // The light. A page is a picture along its light's axes and the shader reads them all with this frame's, so a turn past
    // the threshold drops every page (the grid starts again at the camera); they come back coarsest level first.
    const float chord = length(dir - s.lightDir);
    const float threshold = s.frameExact ? 1e-6f : 0.0017453f;  // 0.1 degrees
    if (!s.haveLight || chord > threshold) {
        s.anchor = DVec3{std::round(camAbs.x), std::round(camAbs.y), std::round(camAbs.z)};
        s.pool.lose_all();
        s.haveLight = true;
        s.lightDir = dir;
        s.basis = clipmap_basis(dir);
        ++s.basisSerial;
    }
    const DVec3 camRel = camAbs - s.anchor;

    float distance = in.distance;
    if (!(distance > 0.0f)) {
        for (int i = 0; i < 8; ++i) {
            const Vec3 corner{(i & 1) ? in.boxMax.x : in.boxMin.x, (i & 2) ? in.boxMax.y : in.boxMin.y,
                              (i & 4) ? in.boxMax.z : in.boxMin.z};
            distance = std::max(distance, length(corner - cam.position));
        }
    }
    distance = std::isfinite(distance) ? std::clamp(distance, 10.0f, 4000.0f) : 4000.0f;

    // The atlas: the pages in rows of `perRow`, the tiles of the point and spot lights under them.
    const int limit = std::max(64, device.limits().maxImageSize2d);
    const int budget = std::clamp(in.budget, kShadowPageBudgetMin, kShadowPageBudgetMax);
    const int localW = std::max(s.localW, in.localW), localH = std::max(s.localH, in.localH);
    int perRow = 1;
    while (perRow * perRow < budget) ++perRow;
    perRow = std::min(perRow, limit / kShadowPageSlot);
    const int rows = perRow > 0 ? std::min((budget + perRow - 1) / perRow, (limit - localH) / kShadowPageSlot) : 0;
    const int slots = std::min(budget, perRow * std::max(rows, 0));
    const int width = std::max(perRow * kShadowPageSlot, localW), height = rows * kShadowPageSlot + localH;
    if (localW > limit || slots < kShadowPageBudgetMin) {
        why = "the GPU's largest image cannot hold the shadow pages next to the maps of the point and spot lights";
        return nullptr;
    }
    if (std::uint64_t(width) * std::uint64_t(height) * 4u > kVsmAtlasMaxBytes) {
        why = "the shadow pages and the maps of the point and spot lights need more than 512 MB "
              "(lower SceneSettings.shadowPageBudget or shadowAtlasSize)";
        return nullptr;
    }
    const int side = std::min(kVsmScratchSide, limit);
    if (!s.scratch.color.id) {
        TargetDesc d;
        d.label = "shadow-pages-draw";
        d.width = d.height = side;
        d.colorFormat = gpu::PixelFormat::R32F;
        d.depthFormat = gpu::PixelFormat::Depth;
        Target made = make_target(device, d);
        if (side < kShadowPageMaxRect * kShadowPageTexels + 2 * kShadowPageGuard || !made.valid(device)) {
            destroy_target(device, made);
            why = "cannot create the target the shadow pages are drawn in";
            return nullptr;
        }
        s.scratch = made;
    }
    if (slots != s.pool.size() || !s.atlas.color.id || s.atlas.w != width || s.atlas.h != height) {
        TargetDesc d;
        d.label = "shadow-pages";
        d.width = width;
        d.height = height;
        d.colorFormat = gpu::PixelFormat::R32F;
        Target made = make_target(device, d);
        if (!made.valid(device)) {
            destroy_target(device, made);
            why = "cannot create the atlas of the shadow pages";
            return nullptr;
        }
        if (s.atlas.color.id) s.retired.push_back(s.atlas);
        s.atlas = made;
        s.pool.reset(slots);
        s.perRow = perRow;
        s.atlasFresh = true;
    }
    s.localW = localW;
    s.localH = localH;

    // The range along the light this camera's pages are drawn with; a new one redraws them all.
    const DVec3 originRel = worldOrigin - s.anchor;
    if (view.depthBasis != s.basisSerial) {
        view.depthBasis = s.basisSerial;
        view.depth.set = false;
        view.asked.clear();  // pages of the old axes
    }
    LightBox casters;
    if (light_box(s.basis, originRel, in.boxMin, in.boxMax, casters) &&
        update_depth_range(view.depth, casters.z0, casters.z1))
        s.pool.lose_view(view.id);

    // What is asked for: the coarsest level over the whole range, and what the pixels of the last picture marked.
    const int coarsest = coarsest_page_level(distance);
    view.windows = page_windows(s.basis, camRel);
    s.wanted.clear();
    range_pages(s.basis, camRel, coarsest, distance, s.wanted, view.id);
    for (const ShadowPageKey& k : view.asked)
        if (int(k.level) <= coarsest && view.windows[std::size_t(k.level)].holds(k.x, k.y)) s.wanted.push_back(k);
    std::sort(s.wanted.begin(), s.wanted.end(), page_order);
    s.wanted.erase(std::unique(s.wanted.begin(), s.wanted.end()), s.wanted.end());
    // The coarsest pages of every camera that drew the last frame and has not asked yet in this one have slots left for
    // them, so a camera drawn first cannot take them with its fine pages.
    int reserve = 0;
    for (const VsmView& other : s.views)
        if (other.id != view.id && other.lastUsed != frame && other.lastUsed + 1 >= frame) reserve += other.coarsePages;
    view.coarsePages = 0;
    for (const ShadowPageKey& k : s.wanted) {
        const bool coarse = int(k.level) >= coarsest;
        view.coarsePages += coarse ? 1 : 0;
        if (s.pool.request(k, frame, coarse ? 0 : reserve) < 0) ++s.overflow;
    }

    if (s.jobsUsed >= s.jobs.size()) s.jobs.push_back(std::make_unique<VsmJob>());
    VsmJob& job = *s.jobs[s.jobsUsed++];
    job.view = int(at);
    job.viewId = view.id;
    job.basis = s.basis;
    job.windows = view.windows;
    job.origin = originRel;
    job.depthNear = view.depth.near;
    job.depthFar = view.depth.far;
    job.bias = in.bias + s.demand.bias;
    const float focal = std::max(std::fabs(cam.proj.at(1, 1)), 1e-6f);
    const float pixels = std::max(in.pixelsHigh, 1.0f);
    job.footprint = cam.perspective ? 2.0f / (focal * pixels) : 0.0f;
    job.footprintBase = cam.perspective ? 0.0f : 2.0f / (focal * pixels);
    job.distance = distance;
    job.coarsest = coarsest;
    job.fogLevel = -1;
    job.atlas = s.atlas;
    job.scratch = s.scratch;
    job.clearAtlas = s.atlasFresh;
    s.atlasFresh = false;
    job.perRow = s.perRow;
    job.localY = rows * kShadowPageSlot;
    job.pageRow0 = gpu.is_gl() ? localH : 0;
    job.localW = in.localW;
    job.localH = in.localH;
    job.localSourceH = in.localSourceH;
    job.localSource = in.localSource;
    job.rects.rects.clear();
    job.rects.slots.clear();
    job.rects.rounds = 0;
    job.extents.clear();
    job.runs.clear();
    job.refs.clear();
    job.mats.clear();
    job.extra.clear();
    job.quads.clear();
    job.quadRounds.clear();
    job.inst = job.extraBuf = job.quadBuf = {};
    return &job;
}

void vsm_receivers(VsmState& s, VsmJob& job, const CameraInfo& camera, std::span<const Vec3> boxes, float fogReach,
                   float fogPixel, bool pcss, float blend, std::uint64_t frame) {
    std::vector<LightBox>& lit = s.receiverLit;
    lit.clear();
    for (std::size_t i = 0; i + 1 < boxes.size(); i += 2) {
        LightBox box;
        if (light_box(job.basis, job.origin, boxes[i], boxes[i + 1], box)) lit.push_back(box);
    }
    if (lit.empty() && !(fogReach > 0.0f)) return;
    DepthRays rays;
    const Vec3 fwd = normalize(camera.forward);
    static constexpr float kCorner[4][2] = {{-1, -1}, {1, -1}, {1, 1}, {-1, 1}};
    for (int i = 0; i < 4; ++i) {
        // Two points of the corner's ray, at any two depths of the clip volume, moved to view depths 0 and 1.
        Vec3 p[2];
        float d[2];
        for (int k = 0; k < 2; ++k) {
            const Vec4 h = camera.invViewProj * Vec4{kCorner[i][0], kCorner[i][1], k == 0 ? 0.25f : 0.75f, 1.0f};
            p[k] = h.xyz() * (1.0f / h.w);
            d[k] = dot(p[k] - camera.position, fwd);
        }
        if (!(std::fabs(d[1] - d[0]) > 1e-6f)) return;
        rays.step[i] = (p[1] - p[0]) * (1.0f / (d[1] - d[0]));
        rays.at[i] = p[0] - rays.step[i] * d[0];
    }
    const VsmView& view = s.views[std::size_t(job.view)];
    std::vector<ShadowPageKey>& keys = s.receiverKeys;
    keys.clear();
    // The view depth where a pixel reads the level `lod` (the inverse of the choice of fa_shadow_sun).
    const auto depth_of = [&](float lod) {
        return std::max(0.0f, (std::exp2(lod - job.bias) / 1024.0f - job.footprintBase) / job.footprint);
    };
    const int own = job.footprint > 0.0f ? -1 : page_level(job.footprintBase, job.bias, job.coarsest);
    for (int level = job.coarsest - 1; level >= 0 && !lit.empty(); --level) {
        // The level serves the pixels of its own depths, the ones of the next finer level that blend towards it and, with
        // pcss, the ones two levels finer that search blockers in it.
        const int finer = pcss ? 2 : 0;
        float from = 0.0f, to = job.distance;
        if (own < 0) {
            if (level > finer) from = depth_of(float(level) - std::max(float(finer), blend));
            to = std::min(to, depth_of(float(level) + 1.0f));
        } else if (level < own || level > own + std::max(finer, blend > 0.0f ? 1 : 0)) {
            continue;
        }
        slab_pages(job.basis, job.origin, rays, from, to, lit, level, job.windows[std::size_t(level)], view.id, keys);
    }
    if (fogReach > 0.0f) {
        // One level for the whole fog: the one whose texels are about a march pixel half way, or the next coarser one
        // that covers the fog with 96 pages.
        const LightBox all{-1e30, -1e30, -1e30, 1e30, 1e30, 1e30};
        const float reach = std::min(fogReach, job.distance);
        int level = page_level(fogPixel * reach * 0.5f, 0.0f, job.coarsest);
        std::vector<ShadowPageKey>& fog = s.fogKeys;
        for (;; ++level) {
            fog.clear();
            if (level >= job.coarsest) break;  // the coarsest pages are asked for over the whole range
            slab_pages(job.basis, job.origin, rays, 0.0f, reach, {&all, 1}, level, job.windows[std::size_t(level)],
                       view.id, fog);
            if (fog.size() <= 96) break;
        }
        job.fogLevel = std::min(level, job.coarsest);
        keys.insert(keys.end(), fog.begin(), fog.end());
    }
    std::sort(keys.begin(), keys.end(), page_order);
    keys.erase(std::unique(keys.begin(), keys.end()), keys.end());
    // The cameras still to come keep room for what their own pixels asked for too, not only for the coarsest pages.
    int reserve = 0;
    for (const VsmView& other : s.views)
        if (other.id != view.id && other.lastUsed != frame && other.lastUsed + 1 >= frame)
            reserve += other.coarsePages + int(other.asked.size());
    int room = s.pool.size() - s.pool.asked_in(frame) - reserve;
    for (const ShadowPageKey& k : keys) {
        if (room <= 0) break;
        if (std::binary_search(s.wanted.begin(), s.wanted.end(), k, page_order)) continue;  // asked already
        if (s.pool.request(k, frame) >= 0) --room;
    }
}

void vsm_casters(VsmState& s, VsmJob& job, std::vector<MeshItem>& opaque, std::vector<MeshItem>& blended, bool wind,
                 std::uint64_t frame) {
    VsmView& view = s.views[std::size_t(job.view)];
    if (view.castersBasis != s.basisSerial) {
        view.casters.clear();
        view.castersBasis = s.basisSerial;
    }
    const std::size_t total = opaque.size() + blended.size();
    job.boxes.resize(total);
    job.ids.resize(total);
    job.signatures.resize(total);
    job.kinds.assign(total, 0);
    auto item = [&](std::size_t i) -> MeshItem& { return i < opaque.size() ? opaque[i] : blended[i - opaque.size()]; };
    rjobs::run("render.vsm_casters", rjobs::split(total, kMeshGrain, kParallelMeshes), [&](const jobs::Chunk& ch) {
        for (std::size_t i = ch.begin; i < ch.end; ++i) {
            MeshItem& mi = item(i);
            mi.vsmBox = -1;
            if (!mi.mr || !mi.mr->castShadows || mi.lodFade < 0.0f) continue;
            const Vec3 centre = mi.model.transform_point((mi.bmin + mi.bmax) * 0.5f);
            const Vec3 half = (mi.bmax - mi.bmin) * 0.5f;
            const auto extent = [&](int row) {
                return std::fabs(mi.model.at(0, row)) * half.x + std::fabs(mi.model.at(1, row)) * half.y +
                       std::fabs(mi.model.at(2, row)) * half.z;
            };
            const Vec3 e = mi.noCull ? Vec3{1e6f, 1e6f, 1e6f} : Vec3{extent(0), extent(1), extent(2)};
            if (!light_box(job.basis, job.origin, centre - e, centre + e, job.boxes[i])) continue;
            job.ids[i] = caster_id(mi, job.origin);
            job.signatures[i] = caster_signature(mi);
            // What moves by itself: the wind of the plants, a geometry animation, a vertex shader of its own, a cut-out
            // whose picture something draws into.
            const bool windy = wind && mi.mesh && mi.mesh->hasWind && !mi.material && !mi.anim && !mi.lm.mesh;
            const bool shaded =
                mi.material && mi.material->ok &&
                (mi.material->programs[kProgShadow].shader.id || mi.material->programs[kProgShadowSkin].shader.id);
            job.kinds[i] = windy || mi.geoAnim || shaded || (mi.tex && mi.tex->live) ? 2 : 1;
        }
    });
    view.casters.begin();
    for (std::size_t i = 0; i < total; ++i) {
        if (!job.kinds[i]) continue;
        const LightBox& b = job.boxes[i];
        item(i).vsmBox = int(job.extents.size());
        job.extents.push_back({b.x0, b.y0, b.x1, b.y1});
        view.casters.add(job.ids[i], job.signatures[i], b, job.kinds[i] == 2);
    }
    s.changed.clear();
    view.casters.end(s.changed);
    dirty_pages(s.pool, 0, s.changed, view.id);

    // The bound of pages of a normal frame is shared between the cameras that are drawing.
    int live = 0;
    for (const VsmView& v : s.views) live += v.lastUsed + 1 >= frame ? 1 : 0;
    const int most = std::max(kVsmPagesPerFrame / std::max(live, 1), kVsmPagesPerViewMin);
    build_page_rects(s.pool, frame, s.frameExact ? s.pool.size() : most, job.rects, view.id, job.coarsest);
    pack_page_rects(job.rects, job.scratch.w);
    job.drawnNow.assign(std::size_t(s.pool.size()), 0);
    for (const int slot : job.rects.slots) {
        s.pool.set_drawn(slot, frame);
        job.drawnNow[std::size_t(slot)] = 1;
    }
    int missing = s.overflow;
    for (const ShadowPage& p : s.pool.pages())
        if (p.used && p.asked == frame && (!p.drawn || p.dirty)) ++missing;
    s.missing = missing;
    s.asked = s.pool.asked_in(frame) + s.overflow;
    s.drawn += int(job.rects.slots.size());
}

bool vsm_caster_drawn(const VsmJob& job, const MeshItem& item) {
    if (item.vsmBox < 0) return false;
    const VsmExtent& e = job.extents[std::size_t(item.vsmBox)];
    for (const PageRect& r : job.rects.rects)
        if (vsm_touches(r, e)) return true;
    return false;
}

void vsm_gather(VsmJob& job, const std::vector<MeshItem>& opaque, const std::vector<MeshItem>& blended,
                const std::vector<MeshBatch>& opaqueBatches, const std::vector<MeshBatch>& blendedBatches,
                InstanceParamCache* cache, bool isGl) {
    for (std::size_t r = 0; r < job.rects.rects.size(); ++r) {
        const PageRect& rect = job.rects.rects[r];
        for (int list = 0; list < 2; ++list) {
            const std::vector<MeshItem>& items = list == 0 ? opaque : blended;
            const std::vector<MeshBatch>& batches = list == 0 ? opaqueBatches : blendedBatches;
            for (std::size_t bi = 0; bi < batches.size();) {
                const MeshBatch& group = batches[bi];
                const std::size_t end = group.shadowEnd;
                VsmRun run{int(r), list, bi, std::uint32_t(job.mats.size()), 0, std::uint32_t(job.extra.size())};
                MaterialAsset* mat = items[group.rep].material;
                for (std::size_t i = group.rep; i < end; ++i) {
                    const MeshItem& mi = items[i];
                    if (!mi.casts || mi.vsmBox < 0 || !vsm_touches(rect, job.extents[std::size_t(mi.vsmBox)])) continue;
                    job.mats.push_back(mi.model);
                    job.refs.push_back({list, i});
                    if (mat && mat->ok && mat->instanceVec4 > 0) append_instance_extra(job.extra, mi, *mat, cache);
                }
                run.count = std::uint32_t(job.mats.size()) - run.first;
                if (run.count > 0) job.runs.push_back(run);
                ++bi;
                while (bi < batches.size() && batches[bi].rep < end) ++bi;
            }
        }
    }
    // The copies, round by round: each page from where it was drawn in the scratch target to its slot, row by row the way
    // round the atlas is read.
    const int rounds = std::max(job.rects.rounds, 1);
    for (int round = 0; round < rounds; ++round) {
        job.quadRounds.push_back(int(job.quads.size() / 8));
        if (round == 0 && job.localW > 0 && job.localH > 0) {
            const float dstY = float(isGl ? job.atlas.h - job.localY - job.localH : job.localY);
            const float srcY = float(isGl ? job.localSourceH - job.localH : 0);
            const float quad[8] = {0, dstY, float(job.localW), float(job.localH), 0, srcY, 1, 0};
            job.quads.insert(job.quads.end(), quad, quad + 8);
        }
        for (const PageRect& rect : job.rects.rects) {
            if (rect.round != round) continue;
            for (int py = 0; py < rect.h; ++py)
                for (int px = 0; px < rect.w; ++px) {
                    const int slot = job.rects.slots[std::size_t(rect.first + py * rect.w + px)];
                    const float x = float((slot % job.perRow) * kShadowPageSlot);
                    const float y = float(job.pageRow0 + (slot / job.perRow) * kShadowPageSlot);
                    const float srcX = float(rect.sx + px * kShadowPageTexels);
                    const float srcY = isGl ? float(job.scratch.h - rect.sy - rect.texels_h() + py * kShadowPageTexels)
                                            : float(rect.sy + rect.texels_h() - 1 - py * kShadowPageTexels);
                    const float quad[8] = {x,    y,    float(kShadowPageSlot), float(kShadowPageSlot),
                                           srcX, srcY, isGl ? 1.0f : -1.0f,    0};
                    job.quads.insert(job.quads.end(), quad, quad + 8);
                }
        }
    }
    job.quadRounds.push_back(int(job.quads.size() / 8));
}

Mat4 vsm_page_matrix(const VsmJob& job, const PageRect& rect, bool z01, bool isGl) {
    const double page = page_metres(rect.level);
    const double guard = double(kShadowPageGuard) * page_texel_metres(rect.level);
    const Vec3 axes[2] = {job.basis.right, job.basis.up};
    const double low[2] = {double(rect.x) * page - guard, double(rect.y) * page - guard};
    const double high[2] = {double(rect.x + rect.w) * page + guard, double(rect.y + rect.h) * page + guard};
    const auto along = [&](const Vec3& a) {
        return job.origin.x * double(a.x) + job.origin.y * double(a.y) + job.origin.z * double(a.z);
    };
    Mat4 m;
    for (float& v : m.m) v = 0.0f;
    for (int row = 0; row < 2; ++row) {
        const double scale = 2.0 / (high[row] - low[row]);
        m.at(0, row) = float(double(axes[row].x) * scale);
        m.at(1, row) = float(double(axes[row].y) * scale);
        m.at(2, row) = float(double(axes[row].z) * scale);
        m.at(3, row) = float((along(axes[row]) - low[row]) * scale - 1.0);
    }
    // Depth 0 at depthNear, 1 at depthFar, along the direction the light travels; a clip space of -1..1 takes twice that
    // less one.
    const Vec3 f = job.basis.forward;
    const double s = 1.0 / std::max(job.depthFar - job.depthNear, 1e-3);
    const bool half = z01 && !isGl;
    const double k = half ? s : 2.0 * s;
    m.at(0, 2) = float(double(f.x) * k);
    m.at(1, 2) = float(double(f.y) * k);
    m.at(2, 2) = float(double(f.z) * k);
    m.at(3, 2) = float((along(f) - job.depthNear) * k - (half ? 0.0 : 1.0));
    m.at(3, 3) = 1.0f;
    return m;
}

void vsm_copy(VsmState& s, Gpu& gpu, VsmJob& job, int round) {
    if (std::size_t(round) + 1 >= job.quadRounds.size()) return;
    const int first = job.quadRounds[std::size_t(round)];
    const int count = job.quadRounds[std::size_t(round) + 1] - first;
    const bool clear = round == 0 && job.clearAtlas;
    if (!clear && (count <= 0 || !job.quadBuf.id)) return;
    PassDesc pd = pass_into(job.atlas, "shadow-pages-copy");
    pd.colorLoad = clear ? gpu::LoadAction::Clear : gpu::LoadAction::Load;
    pd.clearColor = {1, 1, 1, 1};
    gpu::CommandList& list = gpu.commands();
    list.begin_pass(pd);
    // The tiles of the local lights come from their own atlas, the pages from the scratch target.
    const bool local = round == 0 && job.localW > 0 && job.localH > 0;
    int at = first;
    const int pages = first + count;
    if (count > 0 && job.quadBuf.id) {
        list.set_pipeline(s.copyPipeline);
        vsm_vsm_copy_params_t u{};
        u.size[0] = float(job.atlas.w);
        u.size[1] = float(job.atlas.h);
        u.size[2] = gpu.is_gl() ? 1.0f : 0.0f;
        auto draw = [&](gpu::View source, int from, int n) {
            if (n <= 0 || !source.id) return;
            gpu::Bindings b;
            b.vertexBuffers[0] = job.quadBuf;
            b.vertexBufferOffsets[0] = from * 32;
            b.views[VIEW_vsm_copy_tex] = source;
            b.samplers[SMP_vsm_copy_smp] = gpu.sampler(SamplerKind::Nearest);
            list.set_bindings(b);
            list.set_uniforms(UB_vsm_vsm_copy_params, gpu::Range{&u, sizeof(u)});
            list.draw(0, 6, n);
        };
        if (local) {
            draw(job.localSource, at, 1);
            ++at;
        }
        draw(job.scratch.texView, at, pages - at);
    }
    list.end_pass();
    gpu.note_work();
}

void vsm_mark(VsmState& s, Gpu& gpu, VsmJob& job, gpu::View prepass, int width, int height, const CameraInfo& camera,
              bool pcss, float blend) {
    if (!prepass.id || width <= 0 || height <= 0 || s.shaderState <= 0) return;
    gpu::Device& device = gpu.device();
    VsmView& view = s.views[std::size_t(job.view)];
    if (!view.markBuffer.id) {
        gpu::BufferDesc bd{};
        bd.size = std::size_t(kShadowPageMarkWords) * 4;
        bd.usage.storageBuffer = true;
        bd.usage.copyDst = true;
        bd.label = "shadow page marks";
        view.markBuffer = device.make_buffer(bd);
        gpu::ViewDesc vd{};
        vd.storageBuffer.buffer = view.markBuffer;
        vd.label = "shadow page marks view";
        if (device.state(view.markBuffer) == gpu::ResourceState::Valid) view.markView = device.make_view(vd);
        if (!view.markView.id || device.state(view.markView) != gpu::ResourceState::Valid) {
            forget_view(device, view);
            return;
        }
    }
    gpu::CommandList& list = gpu.commands();
    list.begin_compute_pass("shadow-pages-clear");
    list.set_pipeline(gpu.compute_pipeline(s.clearShader));
    gpu::Bindings clear{};
    clear.views[VIEW_vsm_vsm_clear_buf] = view.markView;
    list.set_bindings(clear);
    list.dispatch((kShadowPageMarkWords + 63) / 64, 1, 1);
    list.end_pass();

    vsm_vsm_mark_params_t u{};
    std::memcpy(u.inv_view_proj, camera.invViewProj.m, sizeof(u.inv_view_proj));
    const int stride = 2;
    u.dims[0] = float(width);
    u.dims[1] = float(height);
    u.dims[2] = gpu.is_gl() ? 1.0f : 0.0f;
    u.dims[3] = float(stride);
    const Vec3 fwd = normalize(camera.forward);
    u.eye[0] = camera.position.x;
    u.eye[1] = camera.position.y;
    u.eye[2] = camera.position.z;
    u.eye[3] = job.distance;
    u.fwd[0] = fwd.x;
    u.fwd[1] = fwd.y;
    u.fwd[2] = fwd.z;
    u.axis_right[0] = job.basis.right.x;
    u.axis_right[1] = job.basis.right.y;
    u.axis_right[2] = job.basis.right.z;
    u.axis_up[0] = job.basis.up.x;
    u.axis_up[1] = job.basis.up.y;
    u.axis_up[2] = job.basis.up.z;
    u.lod[0] = job.footprint;
    u.lod[1] = job.footprintBase;
    u.lod[2] = job.bias;
    u.lod[3] = float(job.coarsest);
    u.flags[0] = pcss ? 1.0f : 0.0f;
    u.flags[1] = blend;
    const auto along = [&](const Vec3& a) {
        return job.origin.x * double(a.x) + job.origin.y * double(a.y) + job.origin.z * double(a.z);
    };
    const double right = along(job.basis.right), up = along(job.basis.up);
    for (int level = 0; level < kShadowSunLevels; ++level) {
        const PageWindow& w = job.windows[std::size_t(level)];
        u.levels[level][0] = float(double(w.x) * page_metres(level) - right);
        u.levels[level][1] = float(double(w.y) * page_metres(level) - up);
        u.levels[level][2] = float(wrap_page(w.x));
        u.levels[level][3] = float(wrap_page(w.y));
    }
    list.begin_compute_pass("shadow-pages-mark");
    list.set_pipeline(gpu.compute_pipeline(s.markShader));
    gpu::Bindings bind{};
    bind.views[VIEW_vsm_vsm_marks_buf] = view.markView;
    bind.views[VIEW_vsm_prepass_tex] = prepass;
    bind.samplers[SMP_vsm_prepass_smp] = gpu.sampler(SamplerKind::Nearest);
    list.set_bindings(bind);
    list.set_uniforms(UB_vsm_vsm_mark_params, gpu::Range{&u, sizeof(u)});
    const int group = 8 * stride;
    list.dispatch((width + group - 1) / group, (height + group - 1) / group, 1);
    list.end_pass();
    gpu.note_work();
    view.marked = true;
    view.markWindows = job.windows;
    view.markBasis = s.basisSerial;
}

namespace {

// Asks for the marks in the buffers and takes what has arrived into each view's list of pages.
void read_marks(VsmState& s, Gpu& gpu, bool wait) {
    bool pending = false;
    for (const VsmView& v : s.views) pending = pending || v.marked;
    if (pending && !gpu.committed()) {
        gpu.commit_frame();
        gpu.note_commit();
    }
    gpu::Device& device = gpu.device();
    const std::size_t size = std::size_t(kShadowPageMarkWords) * 4;
    for (VsmView& v : s.views) {
        for (int pass = 0; pass < 2; ++pass) {
            if (v.marked && !v.reading && v.markBuffer.id) {
                const Result<gpu::ReadTicket> asked = device.request_buffer_read(v.markBuffer, 0, size);
                if (asked && asked.value().valid()) {
                    v.ticket = asked.value();
                    v.reading = true;
                    v.marked = false;
                    v.readWindows = v.markWindows;
                    v.readBasis = v.markBasis;
                }
            }
            if (!v.reading || !device.poll_buffer_read(v.ticket, s.bytes, wait)) break;
            v.ticket = {};
            v.reading = false;
            if (v.readBasis != s.basisSerial || s.bytes.size() < size) continue;
            s.words.resize(std::size_t(kShadowPageMarkWords));
            std::memcpy(s.words.data(), s.bytes.data(), size);
            v.asked.clear();
            decode_page_marks(s.words, v.readWindows, v.asked, v.id);
        }
    }
}

}  // namespace

void vsm_submit(VsmState& s, Gpu& gpu, bool wait) { read_marks(s, gpu, wait); }

int vsm_complete(VsmState& s, Gpu& gpu) {
    read_marks(s, gpu, true);
    int missing = 0;
    for (const ShadowPage& p : s.pool.pages())  // what the frame asked for and left for later (blended receivers, fog)
        if (p.used && p.asked == s.frame && (!p.drawn || p.dirty)) ++missing;
    for (const VsmView& v : s.views) {
        if (v.lastUsed != s.frame) continue;
        for (const ShadowPageKey& k : v.asked) {
            const int slot = s.pool.find(k);
            if (slot < 0 || !s.pool.pages()[std::size_t(slot)].drawn || s.pool.pages()[std::size_t(slot)].dirty)
                ++missing;
        }
    }
    if (missing > 0) s.exact = true;
    return missing;
}

void vsm_trim(VsmState& s, Gpu& gpu) {
    if (!gpu.has_device()) return;
    gpu::Device& device = gpu.device();
    for (VsmView& v : s.views) forget_view(device, v);
    s.views.clear();
    s.jobs.clear();
    s.jobsUsed = 0;
    for (Target& t : s.retired) destroy_target(device, t);
    s.retired.clear();
    destroy_target(device, s.atlas);
    destroy_target(device, s.scratch);
    s.atlas = {};
    s.scratch = {};
    s.localW = s.localH = 0;
    if (s.pool.size() > 0) s.pool.reset(1);
    s.haveLight = false;
    // Nothing is left of what was asked for: an old shortage must not coarsen the next picture.
    s.overflow = 0;
    s.demand = {0, 1.0f, 0.0f};
    s.cooldown = 0;
}

void vsm_release(VsmState& s, Gpu& gpu) {
    if (!gpu.has_device()) return;
    gpu::Device& device = gpu.device();
    vsm_trim(s, gpu);
    if (s.copyPipeline.id) device.destroy_pipeline(s.copyPipeline);
    for (gpu::Shader* shader : {&s.clearShader, &s.markShader, &s.copyShader}) {
        if (shader->id) gpu.destroy_shader(*shader);
        *shader = {};
    }
    s.copyPipeline = {};
    s.shaderState = 0;
}

}  // namespace fa::render
