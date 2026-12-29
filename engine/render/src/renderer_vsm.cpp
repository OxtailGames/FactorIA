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
std::uint64_t caster_signature(const MeshItem& mi, bool alphaToCoverage) {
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
    h = mix(h, mi.rtGlass);  // the parts a coloured shadow may leave out of the pages (M127.2)
    // MeshRenderer.cutoutShadow: "auto" follows the alpha to coverage of the picture.
    const CutoutShadow cutout = mi.mr->cutoutShadow;
    h = mix(h, std::uint64_t(cutout) * 2 + std::uint64_t(cutout == CutoutShadow::Auto && alphaToCoverage));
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

bool asked_already(const VsmState& s, const ShadowPageKey& k, std::uint64_t frame) {
    const int slot = s.pool.find(k);
    return slot >= 0 && s.pool.pages()[std::size_t(slot)].asked == frame;
}

const VsmJobLight* find_light(const VsmJob& job, std::uint32_t number) {
    for (const VsmJobLight& l : job.lights)
        if (l.number == number) return &l;
    return nullptr;
}

// The pages of the lights that the blended receivers (pairs of world minimum and maximum) and the volumetric fog read,
// most important light first, appended to `out`.
void receiver_light_pages(const VsmJob& job, const CameraInfo& camera, const DepthRays& rays,
                          std::span<const Vec3> boxes, float fogReach, std::vector<ShadowPageKey>& out) {
    constexpr int kPerLight = 96;  // pages of one light's blended receivers
    constexpr int kFogMip = 4;     // what the fog reads: 2 x 2 pages a face
    const Vec3 fwd = normalize(camera.forward);
    for (const VsmJobLight& l : job.lights) {
        // Only what the light reaches and the camera sees reads its pages: a box is cut to the light's range and to the box
        // around the camera's pyramid as far as that range goes.
        const Vec3 at = l.faces[0].position;
        const float range = l.faces[0].farPlane;
        const float reach = std::max(dot(at - camera.position, fwd) + range, 0.0f);
        Vec3 seenLo = rays.at[0], seenHi = rays.at[0];
        for (int i = 0; i < 4; ++i)
            for (const float d : {0.0f, reach}) {
                const Vec3 p = rays.at[i] + rays.step[i] * d;
                seenLo = {std::min(seenLo.x, p.x), std::min(seenLo.y, p.y), std::min(seenLo.z, p.z)};
                seenHi = {std::max(seenHi.x, p.x), std::max(seenHi.y, p.y), std::max(seenHi.z, p.z)};
            }
        seenLo = {std::max(seenLo.x, at.x - range), std::max(seenLo.y, at.y - range), std::max(seenLo.z, at.z - range)};
        seenHi = {std::min(seenHi.x, at.x + range), std::min(seenHi.y, at.y + range), std::min(seenHi.z, at.z + range)};
        int asked = 0;
        for (std::size_t i = 0; i + 1 < boxes.size() && asked < kPerLight; i += 2) {
            const Vec3 lo{std::max(boxes[i].x, seenLo.x), std::max(boxes[i].y, seenLo.y),
                          std::max(boxes[i].z, seenLo.z)};
            const Vec3 hi{std::min(boxes[i + 1].x, seenHi.x), std::min(boxes[i + 1].y, seenHi.y),
                          std::min(boxes[i + 1].z, seenHi.z)};
            if (lo.x > hi.x || lo.y > hi.y || lo.z > hi.z) continue;
            // The levels its pixels read: from the part of the box nearest to the camera, far from the light, to the part
            // farthest from the camera, near the light.
            const Vec3 nearest{std::clamp(camera.position.x, lo.x, hi.x), std::clamp(camera.position.y, lo.y, hi.y),
                               std::clamp(camera.position.z, lo.z, hi.z)};
            const Vec3 farthest{fwd.x > 0.0f ? hi.x : lo.x, fwd.y > 0.0f ? hi.y : lo.y, fwd.z > 0.0f ? hi.z : lo.z};
            const auto footprint_of = [&](Vec3 p) {
                return job.footprint * std::max(dot(p - camera.position, fwd), 0.0f) + job.footprintBase;
            };
            const float away = length((lo + hi) * 0.5f - at);
            const float close = length(
                Vec3{std::clamp(at.x, lo.x, hi.x), std::clamp(at.y, lo.y, hi.y), std::clamp(at.z, lo.z, hi.z)} - at);
            std::array<FaceRect, 6> rects{};
            unsigned under = 0;
            int count = 0;
            for (int f = 0; f < l.faceCount; ++f) {
                if (!(l.inView & (1u << f)) || !face_box_rect(l.faces[std::size_t(f)], lo, hi, rects[std::size_t(f)]))
                    continue;
                under |= 1u << f;
                ++count;
            }
            for (int f = 0; f < l.faceCount && asked < kPerLight; ++f) {
                if (!(under & (1u << f))) continue;
                const FaceRect& r = rects[std::size_t(f)];
                const float tanHalf = l.faces[std::size_t(f)].tanHalf;
                const int fine = light_page_mip(footprint_of(nearest), away, tanHalf, l.bias, l.finestCap);
                const int coarse =
                    light_page_mip(footprint_of(farthest), std::max(close, 1.0f), tanHalf, l.bias, l.finestCap);
                // Coarse first, and a finer level only if the whole of what is under the box fits in this face's share:
                // no part of it is left with the coarsest level alone while another has pages to spare.
                int share = std::max(kPerLight / count, 6);
                for (int mip = std::max(coarse, fine); mip >= fine && asked < kPerLight; --mip) {
                    const int n = face_pages(mip);
                    const auto page = [n](float uv) { return std::clamp(int(std::floor(uv * float(n))), 0, n - 1); };
                    const int under_box = (page(r.u1) - page(r.u0) + 1) * (page(r.v1) - page(r.v0) + 1);
                    if (under_box > share) break;
                    share -= under_box;
                    for (int y = page(r.v0); y <= page(r.v1) && asked < kPerLight; ++y)
                        for (int x = page(r.u0); x <= page(r.u1) && asked < kPerLight; ++x, ++asked)
                            out.push_back({l.number, std::uint8_t(mip), std::uint8_t(f), x, y, job.viewId});
                }
            }
        }
        if (!(fogReach > 0.0f) || !l.fog) continue;
        const int mip = std::max(kFogMip, l.finestCap);
        const int n = face_pages(mip);
        for (int f = 0; f < l.faceCount; ++f) {
            const LightFace& face = l.faces[std::size_t(f)];
            if (!(l.inView & (1u << f)) || length(face.position - camera.position) > fogReach + face.farPlane) continue;
            for (int y = 0; y < n; ++y)
                for (int x = 0; x < n; ++x)
                    out.push_back({l.number, std::uint8_t(mip), std::uint8_t(f), x, y, job.viewId});
        }
    }
}

// The box of a caster in local coordinates.
void caster_box(const MeshItem& mi, Vec3& lo, Vec3& hi) {
    const Vec3 centre = mi.model.transform_point((mi.bmin + mi.bmax) * 0.5f);
    const Vec3 half = (mi.bmax - mi.bmin) * 0.5f;
    const auto extent = [&](int row) {
        return std::fabs(mi.model.at(0, row)) * half.x + std::fabs(mi.model.at(1, row)) * half.y +
               std::fabs(mi.model.at(2, row)) * half.z;
    };
    const Vec3 e = mi.noCull ? Vec3{1e6f, 1e6f, 1e6f} : Vec3{extent(0), extent(1), extent(2)};
    lo = centre - e;
    hi = centre + e;
}

// Dirties the pages of the lights under the boxes that changed (s.changedLocal): of every light this camera has pages of,
// also the ones it does not see this frame.
void dirty_lights(VsmState& s, const VsmView& view, const DVec3& origin) {
    for (const VsmViewLight& l : view.lights) {
        const Vec3 position{float(l.shape.position.x - origin.x), float(l.shape.position.y - origin.y),
                            float(l.shape.position.z - origin.z)};
        std::array<FaceMask, 6> masks{};
        std::array<LightFace, 6> faces{};
        const int count = l.shape.cube ? 6 : 1;
        for (int f = 0; f < count; ++f)
            faces[std::size_t(f)] =
                light_face(position, l.shape.direction, l.shape.range, l.shape.spotAngle, l.shape.cube, f);
        bool any = false;
        for (std::size_t i = 0; i + 1 < s.changedLocal.size(); i += 2) {
            const Vec3 lo = s.changedLocal[i], hi = s.changedLocal[i + 1];
            const Vec3 gap{std::clamp(position.x, lo.x, hi.x) - position.x,
                           std::clamp(position.y, lo.y, hi.y) - position.y,
                           std::clamp(position.z, lo.z, hi.z) - position.z};
            if (!(dot(gap, gap) <= l.shape.range * l.shape.range)) continue;
            for (int f = 0; f < count; ++f) {
                FaceRect r;
                if (!face_box_rect(faces[std::size_t(f)], lo, hi, r)) continue;
                masks[std::size_t(f)].add(r);
                any = true;
            }
        }
        if (any) dirty_light_pages(s.pool, l.number, view.id, masks);
    }
}

// The job's lights: their faces, what their pages were drawn for, and the coarsest page of every face the camera can see.
void plan_lights(VsmState& s, VsmJob& job, VsmView& view, std::uint64_t frame, const VsmPlanIn& in) {
    const std::size_t count = std::min(in.lights.size(), std::size_t(kShadowPagedLights));
    job.lights.clear();
    for (std::size_t i = 0; i < count; ++i) {
        const VsmLightIn& l = in.lights[i];
        std::size_t at = 0;
        while (at < s.lights.size() && s.lights[at].id != l.id) ++at;
        if (at == s.lights.size()) {
            VsmLight made;
            made.id = l.id;
            made.number = ++s.lightNumbers;
            s.lights.push_back(made);
        }
        VsmLight& state = s.lights[at];
        state.lastUsed = frame;
        state.demand.importance = l.importance;
        state.rank = int(i) + 1;

        const DVec3 absolute = job.worldOrigin + DVec3{l.position.x, l.position.y, l.position.z};
        const ShadowLightShape shape{absolute, l.direction, l.range, l.spotAngle, l.cube};
        std::size_t drawn = 0;
        while (drawn < view.lights.size() && view.lights[drawn].number != state.number) ++drawn;
        if (drawn == view.lights.size()) {
            view.lights.push_back({state.number, shape});
        } else {
            const LightChange change = light_change(view.lights[drawn].shape, shape);
            if (change != LightChange::None) {
                s.pool.dirty_light(state.number, view.id, change == LightChange::Jump);
                view.lights[drawn].shape = shape;
            }
        }

        VsmJobLight j;
        j.number = state.number;
        j.state = int(at);
        j.index = l.index;
        j.cube = l.cube;
        j.fog = l.fog;
        j.faceCount = l.cube ? 6 : 1;
        j.finestCap = finest_mip_for_resolution(l.resolution);
        j.bias = in.bias + state.demand.bias;
        for (int f = 0; f < j.faceCount; ++f) {
            j.faces[std::size_t(f)] = light_face(l.position, l.direction, l.range, l.spotAngle, l.cube, f);
            if (!face_in_view(j.faces[std::size_t(f)], in.camera->viewProj)) continue;
            j.inView |= 1u << f;
            s.wanted.push_back({state.number, std::uint8_t(kShadowFaceMips - 1), std::uint8_t(f), 0, 0, view.id});
        }
        job.lights.push_back(j);
    }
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
        s.demand = {0, 1e30f, 0.0f};
        s.lights.clear();
        s.cooldown = 0;
        s.world = world;
        s.generation = generation;
    } else if (s.pool.size() > 0) {
        // The pool is shared by the sun and the lights: over it, the least important loses detail first.
        s.demands.clear();
        s.demands.push_back(s.demand);
        for (const VsmLight& l : s.lights)
            if (l.lastUsed == s.frame) s.demands.push_back(l.demand);
        step_page_bias(s.demands, s.pool.size(), s.cooldown);
        std::size_t at = 0;
        s.demand.bias = s.demands[at++].bias;
        for (VsmLight& l : s.lights)
            if (l.lastUsed == s.frame) l.demand.bias = s.demands[at++].bias;
    }
    s.demand.asked = s.demand.floor = 0;
    for (VsmLight& l : s.lights) l.demand.asked = l.demand.floor = 0;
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
    // A light no camera has drawn for as long is forgotten too, its pages with it.
    std::erase_if(s.lights, [&](const VsmLight& l) {
        if (frame - l.lastUsed <= kVsmViewLife) return false;
        s.pool.release_light(l.number);
        for (VsmView& v : s.views)
            std::erase_if(v.lights, [&](const VsmViewLight& vl) { return vl.number == l.number; });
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

    const DVec3 camAbs = worldOrigin + DVec3{cam.position.x, cam.position.y, cam.position.z};
    const float len = length(in.lightDir);
    const Vec3 dir = len > 1e-6f && std::isfinite(len) ? in.lightDir * (1.0f / len) : Vec3{0, -1, 0};
    // The sun. A page is a picture along its light's axes and the shader reads them all with this frame's, so a turn past
    // the threshold drops every page (the grid starts again at the camera); they come back coarsest level first.
    const float chord = length(dir - s.lightDir);
    const float threshold = s.frameExact ? 1e-6f : 0.0017453f;  // 0.1 degrees
    if (in.sun && (!s.haveLight || chord > threshold)) {
        s.anchor = DVec3{std::round(camAbs.x), std::round(camAbs.y), std::round(camAbs.z)};
        for (const VsmView& v : s.views) s.pool.dirty_light(0, v.id, true);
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

    // The atlas: the pages in rows of `perRow`.
    const int limit = std::max(64, device.limits().maxImageSize2d);
    const int budget = std::clamp(in.budget, kShadowPageBudgetMin, kShadowPageBudgetMax);
    int perRow = 1;
    while (perRow * perRow < budget) ++perRow;
    perRow = std::min(perRow, limit / kShadowPageSlot);
    const int rows = perRow > 0 ? std::min((budget + perRow - 1) / perRow, limit / kShadowPageSlot) : 0;
    const int slots = std::min(budget, perRow * std::max(rows, 0));
    const int width = perRow * kShadowPageSlot, height = rows * kShadowPageSlot;
    if (slots < kShadowPageBudgetMin) {
        why = "the GPU's largest image cannot hold the shadow pages";
        return nullptr;
    }
    if (std::uint64_t(width) * std::uint64_t(height) * 4u > kVsmAtlasMaxBytes) {
        why = "the shadow pages need more than 512 MB (lower SceneSettings.shadowPageBudget)";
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
    // The range along the light this camera's pages are drawn with; a new one redraws them all.
    const DVec3 originRel = worldOrigin - s.anchor;
    if (view.depthBasis != s.basisSerial) {
        view.depthBasis = s.basisSerial;
        view.depth.set = false;
        std::erase_if(view.asked, [](const ShadowPageKey& k) { return k.light == 0; });  // pages of the old axes
    }
    LightBox casters;
    if (in.sun && light_box(s.basis, originRel, in.boxMin, in.boxMax, casters) &&
        update_depth_range(view.depth, casters.z0, casters.z1))
        s.pool.dirty_light(0, view.id, true);

    if (s.jobsUsed >= s.jobs.size()) s.jobs.push_back(std::make_unique<VsmJob>());
    VsmJob& job = *s.jobs[s.jobsUsed++];
    job.sun = in.sun;
    job.worldOrigin = worldOrigin;

    // What is asked for: the coarsest level over the whole range of the sun and of every face of a light in view, and what
    // the pixels of the last picture marked.
    const int coarsest = in.sun ? coarsest_page_level(distance) : -1;
    view.windows = page_windows(s.basis, camRel);
    s.wanted.clear();
    if (in.sun) range_pages(s.basis, camRel, coarsest, distance, s.wanted, view.id);
    plan_lights(s, job, view, frame, in);
    for (const ShadowPageKey& k : view.asked) {
        if (k.light == 0) {
            if (int(k.level) <= coarsest && view.windows[std::size_t(k.level)].holds(k.x, k.y)) s.wanted.push_back(k);
            continue;
        }
        const VsmJobLight* l = find_light(job, k.light);
        if (l && int(k.face) < l->faceCount && int(k.level) >= l->finestCap) s.wanted.push_back(k);
    }
    s.ordered.clear();
    for (const ShadowPageKey& k : s.wanted) {
        const VsmJobLight* l = k.light ? find_light(job, k.light) : nullptr;
        s.ordered.emplace_back(l ? s.lights[std::size_t(l->state)].rank : 0, k);
    }
    std::sort(s.ordered.begin(), s.ordered.end(), [&](const auto& a, const auto& b) {
        return request_before(a.second, a.first, b.second, b.first, coarsest);
    });
    s.ordered.erase(std::unique(s.ordered.begin(), s.ordered.end(),
                                [](const auto& a, const auto& b) { return a.second == b.second; }),
                    s.ordered.end());
    // The coarsest pages of every camera that drew the last frame and has not asked yet in this one have slots left for
    // them, so a camera drawn first cannot take them with its fine pages.
    int reserve = 0;
    for (const VsmView& other : s.views)
        if (other.id != view.id && other.lastUsed != frame && other.lastUsed + 1 >= frame) reserve += other.coarsePages;
    view.coarsePages = 0;
    for (const auto& [rank, k] : s.ordered) {
        const bool coarse = int(k.level) >= (k.light == 0 ? coarsest : kShadowFaceMips - 1);
        view.coarsePages += coarse ? 1 : 0;
        PageDemand& demand = k.light ? s.lights[std::size_t(find_light(job, k.light)->state)].demand : s.demand;
        if (!asked_already(s, k, frame)) {
            ++demand.asked;
            demand.floor += coarse && k.light ? 1 : 0;
        }
        if (s.pool.request(k, frame, coarse ? 0 : reserve) < 0) ++s.overflow;
    }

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
    job.tables.clear();
    job.rectFaces.clear();
    job.localBoxes.clear();
    job.atlas = s.atlas;
    job.scratch = s.scratch;
    job.clearAtlas = s.atlasFresh;
    s.atlasFresh = false;
    job.perRow = s.perRow;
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
    const bool lightsRead = !job.lights.empty() && (!boxes.empty() || fogReach > 0.0f);
    if (lit.empty() && !(fogReach > 0.0f) && !lightsRead) return;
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
    for (int level = job.coarsest - 1; level >= 0 && job.sun && !lit.empty(); --level) {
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
    if (fogReach > 0.0f && job.sun) {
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
    receiver_light_pages(job, camera, rays, boxes, fogReach, keys);
    for (const ShadowPageKey& k : keys) {
        if (room <= 0) break;
        if (asked_already(s, k, frame)) continue;
        if (s.pool.request(k, frame) < 0) continue;
        --room;
        PageDemand& demand = k.light ? s.lights[std::size_t(find_light(job, k.light)->state)].demand : s.demand;
        ++demand.asked;
    }
}

void vsm_casters(VsmState& s, VsmJob& job, std::vector<MeshItem>& opaque, std::vector<MeshItem>& blended, bool wind,
                 bool alphaToCoverage, const std::vector<Vec3>& gpuBoxes, bool gpuAll, std::uint64_t frame) {
    VsmView& view = s.views[std::size_t(job.view)];
    const std::size_t total = opaque.size() + blended.size();
    job.boxes.resize(total);
    job.ids.resize(total);
    job.signatures.resize(total);
    job.kinds.assign(total, 0);
    job.localBoxes.resize(total * 2);  // world minimum and maximum: one pair per item, packed below
    auto item = [&](std::size_t i) -> MeshItem& { return i < opaque.size() ? opaque[i] : blended[i - opaque.size()]; };
    const auto box_of = [&](std::size_t i) {
        MeshItem& mi = item(i);
        mi.vsmBox = -1;
        if (!mi.mr || !mi.mr->castShadows || mi.lodFade < 0.0f) return;
        Vec3 lo, hi;
        caster_box(mi, lo, hi);
        if (!light_box(job.basis, job.origin, lo, hi, job.boxes[i])) return;
        job.localBoxes[i * 2] = lo;
        job.localBoxes[i * 2 + 1] = hi;
        job.ids[i] = caster_id(mi, job.origin);
        // What moves by itself: the wind of the plants, a geometry animation, a vertex shader of its own, a cut-out
        // whose picture something draws into. Its pages are drawn again every frame, so it needs no signature.
        const bool windy = wind && mi.mesh && mi.mesh->hasWind && !mi.material && !mi.anim && !mi.lm.mesh;
        const bool shaded =
            mi.material && mi.material->ok &&
            (mi.material->programs[kProgShadow].shader.id || mi.material->programs[kProgShadowSkin].shader.id);
        const bool always = windy || mi.geoAnim || shaded || (mi.tex && mi.tex->live);
        job.signatures[i] = always ? 0 : caster_signature(mi, alphaToCoverage);
        job.kinds[i] = always ? 2 : 1;
    };
    // One reference for the workers: std::function keeps that inside itself, so a still frame allocates nothing here.
    rjobs::run("render.vsm_casters", rjobs::split(total, kMeshGrain, kParallelMeshes),
               [&box_of](const jobs::Chunk& ch) {
                   for (std::size_t i = ch.begin; i < ch.end; ++i) box_of(i);
               });
    // Without a sun nothing of its pages is compared: the ones it left are drawn anew if it comes back.
    if (!job.sun && view.sunCasters) s.pool.dirty_light(0, view.id, true);
    view.sunCasters = job.sun;
    if (gpuAll) {
        if (job.sun) s.pool.dirty_light(0, view.id, false);
        for (const VsmViewLight& l : view.lights) s.pool.dirty_light(l.number, view.id, false);
    }
    // One list of what casts, in absolute boxes (a floating-origin shift changes nothing), for the sun and the lights.
    const bool track = job.sun || !view.lights.empty();
    if (track)
        view.casters.begin();
    else
        view.casters.clear();
    const DVec3 origin = job.worldOrigin;
    std::size_t packed = 0;
    for (std::size_t i = 0; i < total; ++i) {
        if (!job.kinds[i]) continue;
        const LightBox& b = job.boxes[i];
        const Vec3 lo = job.localBoxes[i * 2], hi = job.localBoxes[i * 2 + 1];
        job.localBoxes[packed++] = lo;
        job.localBoxes[packed++] = hi;
        item(i).vsmBox = int(job.extents.size());
        job.extents.push_back({b.x0, b.y0, b.x1, b.y1});
        if (track)
            view.casters.add(
                job.ids[i], job.signatures[i],
                {origin.x + lo.x, origin.y + lo.y, origin.z + lo.z, origin.x + hi.x, origin.y + hi.y, origin.z + hi.z},
                job.kinds[i] == 2);
    }
    job.localBoxes.resize(packed);
    s.changed.clear();
    if (track) view.casters.end(s.changed);
    s.changedLocal.clear();
    for (const LightBox& b : s.changed) {
        s.changedLocal.push_back({float(b.x0 - origin.x), float(b.y0 - origin.y), float(b.z0 - origin.z)});
        s.changedLocal.push_back({float(b.x1 - origin.x), float(b.y1 - origin.y), float(b.z1 - origin.z)});
    }
    s.changedLocal.insert(s.changedLocal.end(), gpuBoxes.begin(), gpuBoxes.end());
    if (!s.changedLocal.empty()) {
        if (job.sun) {
            s.changedSun.clear();
            LightBox turned;
            for (std::size_t i = 0; i + 1 < s.changedLocal.size(); i += 2)
                if (light_box(job.basis, job.origin, s.changedLocal[i], s.changedLocal[i + 1], turned))
                    s.changedSun.push_back(turned);
            dirty_pages(s.pool, 0, s.changedSun, view.id);
        }
        dirty_lights(s, view, origin);
    }

    // The bound of pages of a normal frame is shared between the cameras that are drawing.
    int live = 0;
    for (const VsmView& v : s.views) live += v.lastUsed + 1 >= frame ? 1 : 0;
    const int most = std::max(kVsmPagesPerFrame / std::max(live, 1), kVsmPagesPerViewMin);
    build_page_rects(s.pool, frame, s.frameExact ? s.pool.size() : most, job.rects, view.id, job.coarsest);
    pack_page_rects(job.rects, job.scratch.w);
    job.rectFaces.assign(job.rects.rects.size(), LightFace{});
    for (std::size_t r = 0; r < job.rects.rects.size(); ++r)
        if (const VsmJobLight* l = job.rects.rects[r].light ? find_light(job, job.rects.rects[r].light) : nullptr)
            job.rectFaces[r] = l->faces[job.rects.rects[r].face];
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

bool vsm_reaches(const VsmJob& job, std::size_t rect, int box) {
    const PageRect& r = job.rects.rects[rect];
    if (r.light == 0) return vsm_touches(r, job.extents[std::size_t(box)]);
    const std::size_t at = std::size_t(box) * 2;
    if (at + 1 >= job.localBoxes.size()) return false;
    FaceRect on;
    if (!face_box_rect(job.rectFaces[rect], job.localBoxes[at], job.localBoxes[at + 1], on)) return false;
    const FaceRect part = light_rect_uv(r);
    return on.u1 >= part.u0 && on.u0 <= part.u1 && on.v1 >= part.v0 && on.v0 <= part.v1;
}

bool vsm_caster_drawn(const VsmJob& job, const MeshItem& item) {
    if (item.vsmBox < 0) return false;
    for (std::size_t r = 0; r < job.rects.rects.size(); ++r)
        if (vsm_reaches(job, r, item.vsmBox)) return true;
    return false;
}

void vsm_light_tables(const VsmState& s, VsmJob& job, bool debug) {
    job.tables.clear();
    for (VsmJobLight& l : job.lights) l.finest.fill(-1);
    if (job.lights.empty()) return;
    // The drawn pages of this camera's lights, by light and face.
    job.facePageOrder.clear();
    const std::vector<ShadowPage>& pages = s.pool.pages();
    for (int slot = 0; slot < s.pool.size(); ++slot) {
        const ShadowPage& p = pages[std::size_t(slot)];
        if (!p.used || !p.drawn || p.key.light == 0 || p.key.view != job.viewId) continue;
        const VsmJobLight* l = find_light(job, p.key.light);
        if (!l || int(p.key.face) >= l->faceCount) continue;
        const int group = int(l - job.lights.data()) * 6 + p.key.face;
        job.facePageOrder.emplace_back(std::uint32_t(group), slot);
    }
    std::sort(job.facePageOrder.begin(), job.facePageOrder.end());
    for (std::size_t i = 0; i < job.facePageOrder.size();) {
        const std::uint32_t group = job.facePageOrder[i].first;
        job.facePages.clear();
        for (; i < job.facePageOrder.size() && job.facePageOrder[i].first == group; ++i) {
            const int slot = job.facePageOrder[i].second;
            const ShadowPage& p = pages[std::size_t(slot)];
            const bool fresh = debug && std::size_t(slot) < job.drawnNow.size() && job.drawnNow[std::size_t(slot)];
            const int value = slot + 1 + int(p.key.level) * kShadowPageEntryLevel + (fresh ? 16 * 16384 : 0);
            job.facePages.push_back({p.key.level, p.key.x, p.key.y, float(value)});
        }
        VsmJobLight& l = job.lights[group / 6];
        const std::size_t face = group % 6;
        l.tableAt[face] = int(job.tables.size());
        l.finest[face] = pack_face_table(job.facePages, job.tables);
        l.tableCount[face] = int(job.tables.size()) - l.tableAt[face];
    }
}

void vsm_gather(VsmJob& job, const std::vector<MeshItem>& opaque, const std::vector<MeshItem>& blended,
                const std::vector<MeshBatch>& opaqueBatches, const std::vector<MeshBatch>& blendedBatches,
                InstanceParamCache* cache, bool isGl) {
    for (std::size_t r = 0; r < job.rects.rects.size(); ++r) {
        for (int list = 0; list < 2; ++list) {
            const std::vector<MeshItem>& items = list == 0 ? opaque : blended;
            const std::vector<MeshBatch>& batches = list == 0 ? opaqueBatches : blendedBatches;
            for (std::size_t bi = 0; bi < batches.size();) {
                const MeshBatch& group = batches[bi];
                const std::size_t end = group.shadowEnd;
                VsmRun run{int(r), list, bi, std::uint32_t(job.mats.size()), 0, std::uint32_t(job.extra.size())};
                MaterialAsset* mat = items[group.rep].material;
                // The casters of a coloured shadow go last, so that a run can be drawn without them.
                std::uint64_t glassParts = ~std::uint64_t(0);
                for (int pass = 0; pass < 2; ++pass)
                    for (std::size_t i = group.rep; i < end; ++i) {
                        const MeshItem& mi = items[i];
                        if ((mi.rtGlass != 0) != (pass == 1)) continue;
                        if (!mi.casts || mi.vsmBox < 0 || !vsm_reaches(job, r, mi.vsmBox)) continue;
                        job.mats.push_back(mi.model);
                        job.refs.push_back({list, i});
                        if (mat && mat->ok && mat->instanceVec4 > 0) append_instance_extra(job.extra, mi, *mat, cache);
                        if (pass == 0) continue;
                        ++run.glass;
                        glassParts &= mi.rtGlass;
                    }
                if (run.glass > 0) run.glassParts = glassParts;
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
        for (const PageRect& rect : job.rects.rects) {
            if (rect.round != round) continue;
            for (int py = 0; py < rect.h; ++py)
                for (int px = 0; px < rect.w; ++px) {
                    const int slot = job.rects.slots[std::size_t(rect.first + py * rect.w + px)];
                    const float x = float((slot % job.perRow) * kShadowPageSlot);
                    const float y = float((slot / job.perRow) * kShadowPageSlot);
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

Mat4 vsm_page_matrix(const VsmJob& job, std::size_t at, bool z01, bool isGl) {
    const PageRect& rect = job.rects.rects[at];
    if (rect.light != 0) return light_page_matrix(job.rectFaces[at], rect, z01, isGl);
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
        draw(job.scratch.texView, first, count);
    }
    list.end_pass();
    gpu.note_work();
}

void vsm_mark(VsmState& s, Gpu& gpu, VsmJob& job, gpu::View prepass, int width, int height, const CameraInfo& camera,
              bool pcss, float blend, const VsmMarkLights& lights) {
    if (!prepass.id || !lights.table.id || width <= 0 || height <= 0 || s.shaderState <= 0) return;
    gpu::Device& device = gpu.device();
    VsmView& view = s.views[std::size_t(job.view)];
    if (!view.markBuffer.id) {
        gpu::BufferDesc bd{};
        bd.size = std::size_t(kVsmMarkWords) * 4;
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
    const int words = kShadowPageMarkWords + int(job.lights.size()) * kShadowLightMarkWords;
    vsm_vsm_clear_params_t cleared{};
    cleared.words[0] = float(words);
    list.set_uniforms(UB_vsm_vsm_clear_params, gpu::Range{&cleared, sizeof(cleared)});
    list.dispatch((words + 63) / 64, 1, 1);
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
    u.eye[3] = job.sun ? job.distance : 0.0f;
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
    const bool lamps = !job.lights.empty() && lights.shadowBase >= 0;
    u.lamps[0] = lamps ? float(lights.shadowBase) : -1.0f;
    u.lamps[1] = float(lights.stride);
    if (lamps) {
        const std::size_t four = 4 * sizeof(float);
        std::memcpy(u.cl_vpx, lights.vpx, four);
        std::memcpy(u.cl_vpy, lights.vpy, four);
        std::memcpy(u.cl_vpw, lights.vpw, four);
        std::memcpy(u.cl_fwd, lights.fwd, four);
        std::memcpy(u.cl_grid, lights.grid, four);
        std::memcpy(u.cl_info, lights.info, four);
    }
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
    bind.views[VIEW_vsm_mark_light_tex] = lights.table;
    bind.samplers[SMP_vsm_mark_light_smp] = gpu.sampler(SamplerKind::Nearest);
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
    view.markLights.clear();
    for (const VsmJobLight& light : job.lights) view.markLights.push_back(s.lights[std::size_t(light.state)].number);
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
    for (VsmView& v : s.views) {
        for (int pass = 0; pass < 2; ++pass) {
            if (v.marked && !v.reading && v.markBuffer.id) {
                const std::size_t wanted =
                    std::size_t(kShadowPageMarkWords) + v.markLights.size() * std::size_t(kShadowLightMarkWords);
                const Result<gpu::ReadTicket> asked = device.request_buffer_read(v.markBuffer, 0, wanted * 4);
                if (asked && asked.value().valid()) {
                    v.ticket = asked.value();
                    v.reading = true;
                    v.marked = false;
                    v.readWindows = v.markWindows;
                    v.readBasis = v.markBasis;
                    v.readLights = v.markLights;
                }
            }
            if (!v.reading || !device.poll_buffer_read(v.ticket, s.bytes, wait)) break;
            v.ticket = {};
            v.reading = false;
            const std::size_t words =
                std::size_t(kShadowPageMarkWords) + v.readLights.size() * std::size_t(kShadowLightMarkWords);
            if (s.bytes.size() < words * 4) continue;
            s.words.resize(words);
            std::memcpy(s.words.data(), s.bytes.data(), words * 4);
            v.asked.clear();
            // The sun's pages are places along the light's axes: marks made with other axes say nothing.
            if (v.readBasis == s.basisSerial)
                decode_page_marks(std::span(s.words).first(std::size_t(kShadowPageMarkWords)), v.readWindows, v.asked,
                                  v.id);
            for (std::size_t i = 0; i < v.readLights.size(); ++i)
                decode_light_marks(std::span(s.words).subspan(std::size_t(kShadowPageMarkWords) +
                                                                  i * std::size_t(kShadowLightMarkWords),
                                                              std::size_t(kShadowLightMarkWords)),
                                   v.readLights[i], v.id, v.asked);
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
    if (s.pool.size() > 0) s.pool.reset(1);
    s.haveLight = false;
    // Nothing is left of what was asked for: an old shortage must not coarsen the next picture.
    s.overflow = 0;
    s.demand = {0, 1e30f, 0.0f};
    s.lights.clear();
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
