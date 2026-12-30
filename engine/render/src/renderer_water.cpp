#include "renderer_water.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <functional>
#include <string>

#include "fa/core/log.h"
#include "fa/scene/wind.h"
#include "fa/scene/world.h"
#include "color_space.h"
#include "ocean_fft.h"
#include "ocean_lod.h"
#include "render_scene.h"
#include "shader_cache.h"
#include "gpu/sokol_shaders.h"
#include "shaders/water3d.glsl.h"

namespace fa::render {

namespace {

constexpr std::uint64_t kRetireFrames = 4;   // a mesh nobody draws is freed this many frames after the last draw
constexpr std::uint64_t kPruneFrames = 120;  // a ribbon nobody asked for in this many frames is given back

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
std::uint64_t mix_float(std::uint64_t h, float f) {
    std::uint32_t u;
    std::memcpy(&u, &f, sizeof u);
    return mix(h, u);
}

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }

float clamp_detail(float detail) { return std::isfinite(detail) ? std::clamp(detail, 0.0f, 1.0f) : 1.0f; }

// The frame of a plane: its local X and Z axes flattened onto XZ (the yaw) and its scale (the 3D length of each axis), exactly the
// rectangle Water's CPU sampling covers (cover_plane in engine/scene/src/water.cpp), so what is drawn is what floats a boat.
struct PlaneFrame {
    Vec3 t;
    double ax = 1, az = 0, bx = 0, bz = 1, sx = 1, sz = 1;
    bool ok = false;
    Mat4 matrix() const {
        Mat4 f;
        f.at(0, 0) = float(ax * sx);
        f.at(0, 1) = 0.0f;
        f.at(0, 2) = float(az * sx);
        f.at(1, 0) = 0.0f;
        f.at(1, 1) = 1.0f;
        f.at(1, 2) = 0.0f;
        f.at(2, 0) = float(bx * sz);
        f.at(2, 1) = 0.0f;
        f.at(2, 2) = float(bz * sz);
        f.at(3, 0) = t.x;
        f.at(3, 1) = t.y;
        f.at(3, 2) = t.z;
        return f;
    }
};

PlaneFrame plane_frame(const Mat4& m) {
    PlaneFrame fr;
    fr.t = m.translation();
    const double xx = m.at(0, 0), xy = m.at(0, 1), xz = m.at(0, 2);
    const double zx = m.at(2, 0), zy = m.at(2, 1), zz = m.at(2, 2);
    fr.sx = std::sqrt(xx * xx + xy * xy + xz * xz);
    fr.sz = std::sqrt(zx * zx + zy * zy + zz * zz);
    if (!(fr.sx > 1e-6) || !(fr.sz > 1e-6) || !std::isfinite(fr.sx + fr.sz + double(fr.t.x + fr.t.y + fr.t.z)))
        return fr;
    double ax = xx, az = xz, bx = 0.0, bz = 0.0;
    const double hx = std::sqrt(ax * ax + az * az);
    if (hx > 1e-6 * fr.sx) {
        ax /= hx;
        az /= hx;
        bx = -az;
        bz = ax;
        if (bx * zx + bz * zz < 0.0) {  // a mirrored entity
            bx = -bx;
            bz = -bz;
        }
    } else {
        const double hz = std::sqrt(zx * zx + zz * zz);
        if (!(hz > 1e-6 * fr.sz)) return fr;
        bx = zx / hz;
        bz = zz / hz;
        ax = bz;
        az = -bx;
    }
    fr.ax = ax;
    fr.az = az;
    fr.bx = bx;
    fr.bz = bz;
    fr.ok = true;
    return fr;
}

// The 33 x 33 vertices of the unit grid on [0, 1] x [0, 1] (y = 0, normal up).
void unit_grid(std::vector<MeshVertex>& v, std::vector<std::uint32_t>& idx) {
    constexpr int n = kWaterChunkCells + 1;
    v.reserve(std::size_t(n) * n);
    for (int z = 0; z < n; ++z)
        for (int x = 0; x < n; ++x) {
            MeshVertex m{};
            m.px = float(x) / float(kWaterChunkCells);
            m.pz = float(z) / float(kWaterChunkCells);
            m.ny = 1.0f;
            m.u = m.px;
            m.v = m.pz;
            m.tx = 1.0f;
            m.tw = 1.0f;
            v.push_back(m);
        }
    idx.reserve(std::size_t(kWaterChunkCells) * kWaterChunkCells * 6);
    for (int z = 0; z < kWaterChunkCells; ++z)
        for (int x = 0; x < kWaterChunkCells; ++x) {
            const std::uint32_t a = std::uint32_t(z * n + x), b = a + 1, c = a + n, d = c + 1;
            idx.insert(idx.end(), {a, c, d, a, d, b});
        }
}

// The (cells + 1) x (cells + 1) vertices of the ocean's patch on [0, 1] x [0, 1] (y = 0, normal up, tangent +x: the shader reads the width of the node
// from its length), each cell cut from its low corner to its high one, as ocean_lod.h's morph expects.
void unit_patch(int cells, std::vector<MeshVertex>& v, std::vector<std::uint32_t>& idx) {
    const int n = cells + 1;
    v.reserve(std::size_t(n) * std::size_t(n));
    for (int z = 0; z < n; ++z)
        for (int x = 0; x < n; ++x) {
            MeshVertex m{};
            m.px = float(x) / float(cells);
            m.pz = float(z) / float(cells);
            m.ny = 1.0f;
            m.u = m.px;
            m.v = m.pz;
            m.tx = 1.0f;
            m.tw = 1.0f;
            v.push_back(m);
        }
    idx.reserve(std::size_t(cells) * std::size_t(cells) * 6);
    for (int z = 0; z < cells; ++z)
        for (int x = 0; x < cells; ++x) {
            const std::uint32_t a = std::uint32_t(z * n + x), b = a + 1, c = a + std::uint32_t(n), d = c + 1;
            idx.insert(idx.end(), {a, c, d, a, d, b});
        }
}

std::unique_ptr<MeshAsset> make_mesh(gpu::Device& device, const std::vector<MeshVertex>& v,
                                     const std::vector<std::uint32_t>& idx, Vec3 bmin, Vec3 bmax, const char* label,
                                     std::string key) {
    auto mesh = std::make_unique<MeshAsset>();
    mesh->key = std::move(key);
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
    sm.bmin = bmin;
    sm.bmax = bmax;
    mesh->bmin = bmin;
    mesh->bmax = bmax;
    mesh->parts.push_back(sm);
    if (!sm.vb.id || !sm.ib.id) {
        if (sm.vb.id) device.destroy_buffer(sm.vb);
        if (sm.ib.id) device.destroy_buffer(sm.ib);
        return nullptr;
    }
    return mesh;
}

// What the waves can move a vertex by: the heights up and down, and the horizontal shift of the crests (steepness * amplitude per wave).
struct WaveMargin {
    float vertical = 0.0f, horizontal = 0.0f;
};
WaveMargin wave_margin(const WaterWaveSet& set) {
    WaveMargin m;
    const int n = std::clamp(set.count, 0, kWaterMaxWaves);
    for (int i = 0; i < n; ++i) {
        const WaterWave& w = set.waves[std::size_t(i)];
        m.vertical += std::fabs(w.amplitude);
        m.horizontal += std::fabs(w.steepness * w.amplitude);
    }
    return m;
}

void set_color_row(float* row, const Color& c, bool linear) {
    const Color s = to_scene(c, linear);
    row[0] = std::clamp(finite_or(s.r, 0.0f), 0.0f, 16.0f);
    row[1] = std::clamp(finite_or(s.g, 0.0f), 0.0f, 16.0f);
    row[2] = std::clamp(finite_or(s.b, 0.0f), 0.0f, 16.0f);
    row[3] = 1.0f;
}

// What the water does with what is under it (fa_w5, fa_w6): the absorption and the clarity, the width of the foam of the shore, the refraction and the
// caustics. The sun rows (kWaterRowSunDir, kWaterRowSunColor) are the renderer's own, per frame (plan_water3d).
void set_water_depth_rows(WaterDraw& d, const Water& w) {
    d.params[kWaterRowAbsorption][0] = std::clamp(finite_or(w.absorption.x, 0.0f), 0.0f, 100.0f);
    d.params[kWaterRowAbsorption][1] = std::clamp(finite_or(w.absorption.y, 0.0f), 0.0f, 100.0f);
    d.params[kWaterRowAbsorption][2] = std::clamp(finite_or(w.absorption.z, 0.0f), 0.0f, 100.0f);
    d.params[kWaterRowAbsorption][3] = std::clamp(finite_or(w.clarity, 8.0f), 0.05f, 1000.0f);
    d.params[kWaterRowShore][0] = std::clamp(finite_or(w.shoreFoamWidth, 0.6f), 0.0f, 20.0f);
    d.params[kWaterRowShore][1] = std::clamp(finite_or(w.refraction, 0.6f), 0.0f, 1.0f);
    d.params[kWaterRowShore][2] = std::clamp(finite_or(w.caustics, 0.5f), 0.0f, 1.0f);
}

}  // namespace

WaterGridPlan plan_water_grid(float extentX, float extentZ, float wavelength, float detail) {
    WaterGridPlan p;
    detail = clamp_detail(detail);
    const float cpw = std::clamp(kWaterCellsPerWave * detail, 2.0f, kWaterCellsPerWave);
    const float cell = std::max(finite_or(wavelength, 12.0f), 0.5f) / cpw;
    const double ex = std::max(double(finite_or(extentX, 1.0f)), 0.001),
                 ez = std::max(double(finite_or(extentZ, 1.0f)), 0.001);
    auto chunks_for = [&](double extent) {
        const double cells = std::ceil(extent / double(cell));
        return int(std::clamp(std::ceil(cells / double(kWaterChunkCells)), 1.0, 1.0e6));
    };
    long long cx = chunks_for(ex), cz = chunks_for(ez);
    const long long perChunk = (kWaterChunkCells + 1) * (kWaterChunkCells + 1);
    const long long maxChunks =
        std::max<long long>(1, (long long)(double(kWaterVertexBudget) * double(detail) * double(detail)) / perChunk);
    if (cx * cz > maxChunks) {
        const double scale = std::sqrt(double(maxChunks) / (double(cx) * double(cz)));
        cx = std::max<long long>(1, (long long)(std::floor(double(cx) * scale)));
        cz = std::max<long long>(1, (long long)(std::floor(double(cz) * scale)));
        while (cx * cz > maxChunks) {  // the floors can leave one step over for a very long thin water
            if (cx >= cz && cx > 1)
                --cx;
            else if (cz > 1)
                --cz;
            else
                break;
        }
    }
    p.chunksX = int(cx);
    p.chunksZ = int(cz);
    p.cellX = float(ex / double(cx * kWaterChunkCells));
    p.cellZ = float(ez / double(cz * kWaterChunkCells));
    return p;
}

WaterRibbonPlan plan_water_ribbon(float length, float maxWidth, float wavelength, float detail) {
    WaterRibbonPlan p;
    detail = clamp_detail(detail);
    const float cpw = std::clamp(kWaterCellsPerWave * detail, 2.0f, kWaterCellsPerWave);
    const double cell = double(std::max(finite_or(wavelength, 12.0f), 0.5f)) / double(cpw);
    p.columns = int(std::clamp(std::ceil(double(std::max(finite_or(maxWidth, 0.0f), 0.0f)) / cell), 1.0, 16.0));
    const double len = std::max(double(finite_or(length, 0.0f)), 0.0);
    const double wanted = std::clamp(std::ceil(len / cell), 1.0, 1.0e6);
    const double budget = double(kWaterRibbonBudget) * double(detail) * double(detail);
    const double fit = std::max(1.0, std::floor(budget / double(p.columns + 1)) - 1.0);
    p.segments = int(std::min(wanted, fit));
    return p;
}

int water_fragment_waves(float detail) {
    const double d = double(clamp_detail(detail));
    return std::clamp(int(std::lround(double(kWaterMaxWaves) * d * d)), 4, kWaterMaxWaves);
}

std::size_t pack_water_waves_anchored(const WaterWaveSet& set, double anchorX, double anchorZ, float* out) {
    return pack_water_waves(water_waves_shifted(set, anchorX, anchorZ), out, kWaterPackMaxFloats);
}

// -------------------------------------------------------------------------------------------------------------------
// resources

void WaterRenderer::free_mesh(MeshAsset& mesh) {
    for (SubMesh& p : mesh.parts) {
        if (p.vb.id && device_) device_->destroy_buffer(p.vb);
        if (p.ib.id && device_) device_->destroy_buffer(p.ib);
        p.vb = {};
        p.ib = {};
    }
}

void WaterRenderer::retire(std::unique_ptr<MeshAsset> mesh, std::uint64_t serial) {
    if (mesh) retired_.push_back({std::move(mesh), serial});
}

void WaterRenderer::set_ripple_row(WaterDraw& d, const Water& w, const World& world) const {
    float* r = d.params[kWaterRowRipples];
    r[0] = r[1] = r[2] = r[3] = 0.0f;
    if (!ripplesOn_ || !rippleCamera_ || !w.ripples || !ripples_.placed()) return;
    const DVec3 o = world.origin();
    r[0] = float(ripples_.origin_x() - o.x);
    r[1] = float(ripples_.origin_z() - o.z);
    r[2] = float(double(kRippleCells) * double(kRippleCellSize));
    r[3] = 1.0f;
}

// Advances the ripple field to this frame, once per frame: in the gather of the first camera that wants ripples (`wanted`: some Water the camera
// draws has them and the quality draws them), so a camera that draws none (a minimap) neither stops them for the others nor decides where the
// region is. The region follows that camera, the bodies and the requests of water.ripple push, the field steps. A frame in which no camera
// wanted them makes the field forget everything when the next frame starts: nothing is simulated or kept while no water shows ripples.
void WaterRenderer::step_ripples(const View& v, bool wanted) {
    World& world = *v.world;
    if (rippleSerial_ != v.serial) {  // the first gather of a frame
        if (!rippleStepped_) {        // ... and the frame before it needed no ripples
            if (ripples_.active()) ripples_.clear();
            rippleSources_.clear();
            water_ripple_queue(world).discard_before(world.time() -
                                                     kWaterRippleMaxAge);  // what asked for them waited long enough
        }
        rippleSerial_ = v.serial;
        rippleStepped_ = false;
        rippleSplashes_ = 0;
        ripplesOn_ = false;
    }
    if (!wanted || rippleStepped_) return;
    rippleStepped_ = true;
    if (!rippleCache_.meshBounds)
        rippleCache_.meshBounds = [this](const std::string& path, Vec3& lo, Vec3& hi) {
            if (path.empty() || !rippleAssets_) return false;
            const MeshAsset* a = rippleAssets_->mesh(path);
            if (!a || a->placeholder || a->parts.empty()) return false;
            lo = a->bmin;
            hi = a->bmax;
            return true;
        };
    rippleAssets_ = v.assets;
    const DVec3 o = world.origin();
    ripples_.follow(o.x + double(v.camera.x), o.z + double(v.camera.z));
    const double time = world.time();
    rippleSplashes_ = rippleSources_.emit(world, rippleCache_, ripples_, time);
    rippleSplashes_ += apply_ripple_requests(world, ripples_, time);
    ripples_.run_to(time);
    ripplesOn_ = ripples_.active();
}

void WaterRenderer::destroy() {
    ripples_ = WaterRippleField();
    rippleSources_.clear();
    rippleCache_.clear();
    rippleSerial_ = ~std::uint64_t(0);
    rippleStepped_ = false;
    rippleAssets_ = nullptr;
    ripplesOn_ = false;
    for (auto& [bits, r] : ribbons_)
        if (r.mesh) free_mesh(*r.mesh);
    ribbons_.clear();
    for (Retired& r : retired_)
        if (r.mesh) free_mesh(*r.mesh);
    retired_.clear();
    if (grid_) free_mesh(*grid_);
    grid_.reset();
    for (auto& [cells, p] : patches_)
        if (p) free_mesh(*p);
    patches_.clear();
    material_.reset();
    if (device_)
        for (gpu::Shader& s : shaders_) {
            if (s.id) device_->destroy_shader(s);
            s = {};
        }
    matState_ = 0;
    prepassState_ = 0;
    pruned_ = ~std::uint64_t(0);
    device_ = nullptr;
}

std::size_t WaterRenderer::bytes() const {
    std::size_t total = 0;
    auto add = [&](const MeshAsset* m) {
        if (!m) return;
        for (const SubMesh& p : m->parts)
            total +=
                std::size_t(p.vertexCount) * sizeof(MeshVertex) + std::size_t(p.indexCount) * sizeof(std::uint32_t);
    };
    add(grid_.get());
    for (const auto& [cells, p] : patches_) add(p.get());
    for (const auto& [bits, r] : ribbons_) add(r.mesh.get());
    for (const Retired& r : retired_) add(r.mesh.get());
    return total;
}

MeshAsset* WaterRenderer::grid(gpu::Device& device) {
    if (grid_) return grid_.get();
    std::vector<MeshVertex> v;
    std::vector<std::uint32_t> idx;
    unit_grid(v, idx);
    grid_ = make_mesh(device, v, idx, {0, 0, 0}, {1, 0, 1}, "water-grid", "<water-grid>");
    return grid_.get();
}

MeshAsset* WaterRenderer::ocean_patch(gpu::Device& device, int cells) {
    auto it = patches_.find(cells);
    if (it != patches_.end()) return it->second.get();
    std::vector<MeshVertex> v;
    std::vector<std::uint32_t> idx;
    unit_patch(cells, v, idx);
    std::unique_ptr<MeshAsset> mesh = make_mesh(device, v, idx, {0, 0, 0}, {1, 0, 1}, "water-ocean-patch",
                                                std::format("<water-ocean-patch:{}>", cells));
    if (!mesh) return nullptr;
    ++oceanPatchBuilds_;
    return (patches_[cells] = std::move(mesh)).get();
}

// The in-memory material every surface is drawn with: the water and shadow programs of shaders/water3d.glsl, straight alpha blending and
// both faces. A blended mesh is in neither the camera's prepass nor the G-buffer, so the prepass program is only added by prepass_ready(), for
// the ray traced mirror's own image of the surfaces (W2e). null when the GPU rejects the shaders (said once).
MaterialAsset* WaterRenderer::material(gpu::Device& device) {
    if (matState_ != 0) return matState_ > 0 ? material_.get() : nullptr;
    const gpu::ShaderDesc descs[2] = {gpu::generated_shader_desc(device, water3d_water_shader_desc),
                                      gpu::generated_shader_desc(device, water3d_shadow_shader_desc)};
    const char* labels[2] = {"water3d_water", "water3d_shadow"};
    bool ok = true;
    for (int i = 0; i < 2; ++i) {
        shaders_[i] = make_shader(device, descs[i], labels[i]);
        ok = ok && shaders_[i].id && device.state(shaders_[i]) == gpu::ResourceState::Valid;
    }
    if (!ok) {
        for (gpu::Shader& s : shaders_) {
            if (s.id) device.destroy_shader(s);
            s = {};
        }
        matState_ = -1;
        FA_ERROR("render", "The 3D water program could not be built for this graphics backend (see the sokol log lines "
                           "above), so Water surfaces are not drawn. Hint: update the graphics driver (Mesa: try "
                           "LIBGL_ALWAYS_SOFTWARE=1).");
        return nullptr;
    }
    auto m = std::make_unique<MaterialAsset>();
    m->path = "<water>";
    m->kind = MaterialKind::Mesh;
    m->lighting = "pbr";
    m->alphaMode = "blend";
    m->doubleSided = true;
    m->instanceVec4 = 0;
    m->programs[kProgMesh] = program_slots(shaders_[0], descs[0]);
    m->programs[kProgShadow] = program_slots(shaders_[1], descs[1]);
    m->generation = 1;
    m->ok = true;
    material_ = std::move(m);
    matState_ = 1;
    return material_.get();
}

bool WaterRenderer::prepass_ready(gpu::Device& device) {
    if (matState_ <= 0 || !material_) return false;
    if (prepassState_ != 0) return prepassState_ > 0;
    const gpu::ShaderDesc desc = gpu::generated_shader_desc(device, water3d_prepass_shader_desc);
    shaders_[2] = make_shader(device, desc, "water3d_prepass");
    if (!shaders_[2].id || device.state(shaders_[2]) != gpu::ResourceState::Valid) {
        if (shaders_[2].id) device.destroy_shader(shaders_[2]);
        shaders_[2] = {};
        prepassState_ = -1;
        FA_WARN("render",
                "The 3D water's prepass program could not be built for this graphics backend (see the sokol log "
                "lines above), so the water's mirror is not ray traced (the screen-space walk, the probes and "
                "the sky stay). Hint: update the graphics driver.");
        return false;
    }
    material_->programs[kProgPrepass] = program_slots(shaders_[2], desc);
    prepassState_ = 1;
    return true;
}

// The ribbon along a Spline, relative to the Spline entity's position (the model matrix of its items is a translation by it, so moving the
// river costs nothing; the turn and the scale of the entity are in the vertices): `columns + 1` vertices across each sample of the curve, at
// the height of the curve and as wide as its width (times widthScale and the spline entity's scale). false = nothing to draw (an empty curve,
// a 2D one, an entity without Spline).
bool WaterRenderer::build_ribbon(gpu::Device& device, Ribbon& r, const World& world, const Water& w, Entity se,
                                 const Mat4& m, float wavelength, float detail) {
    const Spline* sp = world.get<Spline>(se);
    if (!sp) return false;
    // The curve follows the CONTENT of the Spline: a revision bump (a script that moves the entity bumps it every frame) hashes the
    // component again and rebuilds nothing when it is the same.
    const std::uint64_t rev = world.entity_revision(se);
    if (!r.curve || r.curveEntity != se.bits() || r.curveRevision != rev) {
        const std::string text = sp->points.dump();
        std::uint64_t h = mix(0x51ed270b3a1f6e4bull, std::hash<std::string>{}(text));
        h = mix(h, sp->closed ? 1u : 0u);
        h = mix(h, std::uint64_t(sp->space));
        h = mix_float(h, sp->width);
        h = mix_float(h, sp->up.x);
        h = mix_float(h, sp->up.y);
        h = mix_float(h, sp->up.z);
        if (!r.curve || r.curveEntity != se.bits() || r.content != h) {
            r.curve = std::make_unique<SplineCurve>(build_spline_curve(*sp));
            r.curveEntity = se.bits();
            r.content = h;
        }
        r.curveRevision = rev;
    }
    const SplineCurve& curve = *r.curve;
    if (curve.twoD || curve.table.empty() || !(curve.length > 0.0)) return false;
    const float widthScale = std::max(finite_or(w.widthScale, 1.0f), 0.0f);
    std::uint64_t key = mix(0x9e3779b97f4a7c15ull, se.bits());
    key = mix(key, r.content);
    key = mix_float(key, widthScale);
    key = mix_float(key, wavelength);
    key = mix_float(key, detail);
    // The turn and the scale (the translation is the model matrix of the items) are compared with a tolerance, not hashed: a Spline entity that
    // turns with interpolation changes the matrix in the last digits every frame and would rebuild the ribbon every frame. A change under 1e-4
    // (a 0.006 degree turn, a 0.01% scale) moves a vertex of a 100 m river by less than 1 cm and keeps the mesh.
    bool same = r.mesh && r.key == key;
    for (int c = 0; same && c < 3; ++c)
        for (int row = 0; same && row < 3; ++row) {
            const float was = r.turn[c * 3 + row];
            same = !(std::fabs(m.at(c, row) - was) >
                     1e-4f * std::max(1.0f, std::fabs(was)));  // a NaN matrix keeps its ribbon
        }
    if (same) return true;

    // the plan: the widest point of the curve and its length in world metres, with the entity's scale
    float maxWidth = 0.0f;
    for (const SplinePoint& p : curve.points) maxWidth = std::max(maxWidth, p.width);
    const float scale = std::max(
        {length(m.transform_dir({1, 0, 0})), length(m.transform_dir({0, 1, 0})), length(m.transform_dir({0, 0, 1}))});
    const WaterRibbonPlan plan =
        plan_water_ribbon(float(curve.length) * scale, maxWidth * widthScale * scale, wavelength, detail);
    std::vector<SplineSample> samples = spline_samples_uniform(curve, curve.length / double(plan.segments));
    if (samples.empty()) return false;
    if (curve.closed) samples.push_back(samples.front());  // the ribbon meets itself at the seam
    if (samples.size() < 2) return false;

    const int cols = plan.columns;
    std::vector<MeshVertex> v;
    v.reserve(samples.size() * std::size_t(cols + 1));
    r.firstRel = m.transform_dir(samples.front().position);
    Vec3 bmin{1e30f, 1e30f, 1e30f}, bmax{-1e30f, -1e30f, -1e30f};
    for (const SplineSample& s : samples) {
        const Vec3 p = m.transform_dir(s.position);  // relative to the entity's position
        Vec3 side = m.transform_dir(s.right);
        side.y = 0.0f;  // the water is level across the river
        const float sideLen = length(side);
        const Vec3 dir = sideLen > 1e-6f ? side * (1.0f / sideLen) : Vec3{1, 0, 0};
        const float half = 0.5f * std::max(s.width, 0.0f) * widthScale * length(m.transform_dir(s.right));
        const Vec3 tangent = m.transform_dir(s.tangent);
        for (int c = 0; c <= cols; ++c) {
            const float f = float(c) / float(cols) * 2.0f - 1.0f;
            MeshVertex mv{};
            mv.px = p.x + dir.x * half * f;
            mv.py = p.y;
            mv.pz = p.z + dir.z * half * f;
            mv.ny = 1.0f;
            mv.u = float(s.distance);
            mv.v = float(c) / float(cols);
            const float tl = length(tangent);
            mv.tx = tl > 1e-6f ? tangent.x / tl : 1.0f;
            mv.ty = tl > 1e-6f ? tangent.y / tl : 0.0f;
            mv.tz = tl > 1e-6f ? tangent.z / tl : 0.0f;
            mv.tw = 1.0f;
            bmin = {std::min(bmin.x, mv.px), std::min(bmin.y, mv.py), std::min(bmin.z, mv.pz)};
            bmax = {std::max(bmax.x, mv.px), std::max(bmax.y, mv.py), std::max(bmax.z, mv.pz)};
            v.push_back(mv);
        }
    }
    std::vector<std::uint32_t> idx;
    const std::size_t rows = samples.size();
    idx.reserve((rows - 1) * std::size_t(cols) * 6);
    for (std::size_t s = 0; s + 1 < rows; ++s)
        for (int c = 0; c < cols; ++c) {
            const std::uint32_t a = std::uint32_t(s * std::size_t(cols + 1) + std::size_t(c)), b = a + 1,
                                cc = a + std::uint32_t(cols + 1), d = cc + 1;
            idx.insert(idx.end(),
                       {a, d, cc, a, b,
                        d});  // counter-clockwise seen from above: the rows run along T, the columns along cross(T, up)
        }
    std::unique_ptr<MeshAsset> mesh =
        make_mesh(device, v, idx, bmin, bmax, "water-ribbon", std::format("<water-ribbon:{}>", se.bits()));
    if (!mesh) return false;
    retire(std::move(r.mesh), pruned_);
    r.mesh = std::move(mesh);
    r.key = key;
    for (int c = 0; c < 3; ++c)
        for (int row = 0; row < 3; ++row) r.turn[c * 3 + row] = m.at(c, row);
    r.bmin = bmin;
    r.bmax = bmax;
    ++ribbonBuilds_;
    return true;
}

// -------------------------------------------------------------------------------------------------------------------
// the ocean

// The items of one ocean: a node of the quadtree around the camera (ocean_lod.h) each, the one patch placed over it. The still level is the
// entity's y; its x, z, turn and scale play no part (the waves are the world's). The wave pack is the set sorted for the fragment stage, anchored
// to the camera's whole metre so the phases keep their precision whatever the distance from the origin.
bool WaterRenderer::draw_ocean(const View& v, Entity e, const Water& w, const WaterWaveSet& set,
                               const WaterSpectrum& spectrum, float coverage, float level, float t, MaterialAsset* mat,
                               std::deque<WaterDraw>& draws, std::vector<MeshItem>& out) {
    if (!std::isfinite(level) || !std::isfinite(v.camera.x + v.camera.y + v.camera.z)) return false;
    const int cells = ocean_patch_cells(clamp_detail(v.detail));
    MeshAsset* patch = ocean_patch(*device_, cells);
    if (!patch) return false;
    const WaveMargin margin = wave_margin(set);
    const Mat4 identity;
    auto visible = [&](Vec3 lo, Vec3 hi) {
        if (!v.hasFrustum) return true;
        lo.x -= margin.horizontal;
        lo.z -= margin.horizontal;
        hi.x += margin.horizontal;
        hi.z += margin.horizontal;
        return box_in_frustum(v.viewProj, v.z01, lo, hi, identity);
    };
    OceanSelection sel;
    // Water.nearDetail: finer nodes near the camera, so the short waves (the FFT tile's above all) move the surface.
    const int fine = std::clamp(w.nearDetail, 0, kOceanMaxFineLevels);
    select_ocean_nodes(v.camera, level, finite_or(v.farDistance, 1000.0f), margin.vertical, visible, sel, fine);
    if (sel.nodes.empty()) return false;

    const double anchorX = std::round(double(v.camera.x)), anchorZ = std::round(double(v.camera.z));
    const WaterWaveSet sorted = ocean_gpu_set(set);
    const OceanFoamPlan foam = ocean_foam_plan(sorted, coverage);
    draws.emplace_back();
    WaterDraw& d = draws.back();
    d.mr.castShadows = w.castShadows;
    d.mr.receiveShadows = w.receiveShadows;
    d.mr.color = Color{1, 1, 1, 1};
    d.mr.roughness = 0.1f;
    d.mr.metallic = 0.0f;
    pack_water_waves_anchored(sorted, anchorX + v.world->origin().x, anchorZ + v.world->origin().z, &d.params[0][0]);
    const int row = kWaterPackMaxVec4;
    d.params[row][0] = t;
    d.params[row][1] = 2.0f + float(fine);  // the ocean, and its finer levels
    d.params[row][2] = level;
    d.params[row][3] = float(water_fragment_waves(v.detail));
    d.params[row + 1][0] = float(anchorX);
    d.params[row + 1][1] = float(anchorZ);
    d.params[row + 1][2] = std::clamp(finite_or(w.reflection, 1.0f), 0.0f, 1.0f);
    d.params[row + 1][3] = std::clamp(finite_or(w.foamAmount, 0.5f), 0.0f, 1.0f);
    set_color_row(d.params[row + 2], w.shallowColor, v.linear);
    set_color_row(d.params[row + 3], w.deepColor, v.linear);
    set_color_row(d.params[row + 4], w.foamColor, v.linear);
    set_water_depth_rows(d, w);
    set_ripple_row(d, w, *v.world);
    d.params[kWaterRowOceanCamera][0] = v.camera.x;
    d.params[kWaterRowOceanCamera][1] = v.camera.y;
    d.params[kWaterRowOceanCamera][2] = v.camera.z;
    d.params[kWaterRowOceanCamera][3] = float(cells);
    d.params[kWaterRowOceanFoam][0] = foam.threshold;
    d.params[kWaterRowOceanFoam][1] = foam.width;
    d.params[kWaterRowOceanFoam][2] = foam.coverage;
    d.params[kWaterRowOceanFoam][3] = foam.variance;
    d.params[kWaterRowOceanFar][0] = std::min(finite_or(v.farDepth, 1000.0f), kOceanMaxDistance);
    {
        const float fl = length(v.forward);
        const Vec3 fwd = std::isfinite(fl) && fl > 1e-6f ? v.forward * (1.0f / fl) : Vec3{0.0f, 0.0f, -1.0f};
        d.params[kWaterRowOceanFar][1] = fwd.x;
        d.params[kWaterRowOceanFar][2] = fwd.y;
        d.params[kWaterRowOceanFar][3] = fwd.z;
    }
    d.spectrum = spectrum;  // plan_ocean_fft makes the tile from the first ocean's
    d.fftSteepness = std::clamp(finite_or(w.choppiness, 0.5f), 0.0f, 1.0f);
    // The FFT detail (ocean_fft.h): the tile's side and texels, the displacement's steepness, the slope variance of its band.
    if (v.fftSize > 0) {
        const OceanFftSpectrum fs = ocean_fft_spectrum(spectrum);
        if (fs.valid) {
            const float scale = ocean_fft_amp_scale(ocean_fft_height_sigma(fs));
            d.params[kWaterRowOceanFft][0] = float(ocean_fft_tile_metres(v.fftSize));
            d.params[kWaterRowOceanFft][1] = float(v.fftSize);
            d.params[kWaterRowOceanFft][2] = d.fftSteepness;
            d.params[kWaterRowOceanFft][3] = float(ocean_fft_slope_variance(fs)) * scale * scale;
            // The world's origin modulo 16 tiles (water_fft.glsl fa_fft_uv): both scales of the tile repeat in it, and the pattern follows
            // the absolute position, not the local one a rebase shifts.
            const double period = 16.0 * ocean_fft_tile_metres(v.fftSize);
            d.params[kWaterRowReflect][2] = float(std::fmod(v.world->origin().x, period));
            d.params[kWaterRowReflect][3] = float(std::fmod(v.world->origin().z, period));
        }
    }
    std::uint64_t hash = mix(0x9e3779b97f4a7c15ull, e.bits());
    for (const auto& r4 : d.params)
        for (float f : r4) hash = mix_float(hash, f);
    hash = mix(hash, (w.castShadows ? 1u : 0u) | (w.receiveShadows ? 2u : 0u));
    d.hash = std::size_t(hash);

    out.reserve(out.size() + sel.nodes.size());
    for (const OceanNode& n : sel.nodes) {
        const float size = n.size(), x0 = n.x0(), z0 = n.z0();
        MeshItem mi;
        mi.mesh = patch;
        mi.model = Mat4::translate({x0, level, z0}) * Mat4::scale({size, 1.0f, size});
        mi.mr = &d.mr;
        mi.entity = e;
        mi.material = mat;
        mi.paramsHash = d.hash;
        const float mh = margin.horizontal / size;
        mi.bmin = {-mh, -margin.vertical, -mh};
        mi.bmax = {1.0f + mh, margin.vertical, 1.0f + mh};
        mi.water = &d;
        mi.dist = length(Vec3{x0 + 0.5f * size, level, z0 + 0.5f * size} - v.camera);
        out.push_back(std::move(mi));
    }
    oceanNodes_ += sel.nodes.size();
    return true;
}

// -------------------------------------------------------------------------------------------------------------------
// gather

int WaterRenderer::gather(const View& v, std::deque<WaterDraw>& draws, std::vector<MeshItem>& out) {
    oceanNodes_ = 0;
    World& world = *v.world;
    FA_ASSERT(v.device, "WaterRenderer::gather needs the renderer's device");
    device_ = v.device;
    const float detail = clamp_detail(v.detail);
    {
        // Another World (or the same one loaded again) may reuse the entity ids the ribbons are keyed by: start again.
        const std::shared_ptr<const void> life = world.lifetime().lock();
        if (worldLife_.expired() || worldLife_.lock() != life || sceneGeneration_ != world.scene_generation()) {
            for (auto& [bits, r] : ribbons_) retire(std::move(r.mesh), v.serial);
            ribbons_.clear();
            worldLife_ = world.lifetime();
            sceneGeneration_ = world.scene_generation();
            ripples_ = WaterRippleField();
            rippleSources_.clear();
            rippleCache_.clear();
            rippleSerial_ = ~std::uint64_t(0);
            rippleStepped_ = false;
            ripplesOn_ = false;
        }
    }
    if (pruned_ != v.serial) {
        pruned_ = v.serial;
        for (auto it = ribbons_.begin(); it != ribbons_.end();) {
            if (it->second.seen + kPruneFrames < v.serial) {
                retire(std::move(it->second.mesh), v.serial);
                it = ribbons_.erase(it);
            } else {
                ++it;
            }
        }
        for (auto it = retired_.begin(); it != retired_.end();) {
            if (it->serial + kRetireFrames < v.serial) {
                if (it->mesh) free_mesh(*it->mesh);
                it = retired_.erase(it);
            } else {
                ++it;
            }
        }
    }
    struct Job {
        Entity entity;
        WaterDraw* draw = nullptr;
        const Water* water = nullptr;
        WaterWaveSet set;
        float coverage = 0.0f;   // the ocean's whitecaps (water_whitecap_coverage)
        WaterSpectrum spectrum;  // the ocean's spectrum (water_spectrum): what its FFT detail is made from
    };
    std::vector<Job> jobs;
    const double time = world.time();
    const WindField wind = scene_wind_field(world.settings(), time);
    world.each<Water>([&](Entity e, Water& w) {
        if (!entity_active_in_scope(world, v.scopeRoot, e)) return;
        if (v.drawn && !v.drawn(e)) return;
        Job j;
        j.entity = e;
        j.water = &w;
        j.set = water_wave_set(w, wind);
        j.set.level = 0.0f;
        if (w.shape == WaterShape::Ocean) {
            j.coverage = water_whitecap_coverage(w, wind);
            j.spectrum = water_spectrum(w, wind);
        }
        jobs.push_back(std::move(j));
    });
    {
        bool any = false;
        rippleCamera_ = v.ripples;
        if (v.ripples)
            for (const Job& j : jobs) any = any || j.water->ripples;
        step_ripples(v, any);
    }
    if (jobs.empty()) return 0;
    MaterialAsset* mat = material(*device_);
    MeshAsset* unit = mat ? grid(*device_) : nullptr;
    if (!unit) return 0;
    const float t = float(water_wrap_time(time));
    int drawn = 0;
    auto draw_one = [&](Job& j) {
        const Water& w = *j.water;
        const Mat4 m = world.drawn_matrix(j.entity);
        for (float f : m.m)
            if (!std::isfinite(f)) return;
        if (w.shape == WaterShape::Ocean) {  // everywhere: nodes around the camera, at the level of the entity's y
            if (draw_ocean(v, j.entity, w, j.set, j.spectrum, j.coverage, m.translation().y, t, mat, draws, out))
                ++drawn;
            return;
        }
        {
            const WaveMargin margin = wave_margin(j.set);
            const float mainWave = finite_or(w.waveLength, 12.0f);
            const PlaneFrame fr = plane_frame(m);
            struct Piece {
                MeshAsset* mesh;
                Mat4 model;
                Vec3 bmin, bmax;
            };
            std::vector<Piece> pieces;
            double anchorX = 0.0, anchorZ = 0.0;
            bool flat = false;
            float level = 0.0f;
            bool sized = w.shape == WaterShape::Plane || w.shape == WaterShape::Mesh;
            if (sized) {
                if (!fr.ok || !(w.size.x > 0.0f) || !(w.size.y > 0.0f) || !std::isfinite(w.size.x) ||
                    !std::isfinite(w.size.y))
                    return;
                anchorX = std::round(double(fr.t.x));
                anchorZ = std::round(double(fr.t.z));
                const Mat4 frame = fr.matrix();
                MeshAsset* shape = nullptr;
                if (w.shape == WaterShape::Mesh && !w.mesh.empty() && v.assets) {
                    MeshAsset* a = v.assets->mesh(w.mesh);
                    if (a && !a->placeholder && !a->parts.empty()) shape = a;
                }
                if (shape) {
                    // the model's own triangles, flattened to the entity's height; its x and z extent is what the CPU sampling covers
                    flat = true;
                    level = fr.t.y;
                    Vec3 lo = shape->bmin, hi = shape->bmax;
                    lo.y = -margin.vertical;
                    hi.y = margin.vertical;
                    lo.x -= margin.horizontal / float(fr.sx);
                    hi.x += margin.horizontal / float(fr.sx);
                    lo.z -= margin.horizontal / float(fr.sz);
                    hi.z += margin.horizontal / float(fr.sz);
                    pieces.push_back({shape, frame, lo, hi});
                } else {
                    const WaterGridPlan plan =
                        plan_water_grid(w.size.x * float(fr.sx), w.size.y * float(fr.sz), mainWave, detail);
                    const float cw = w.size.x / float(plan.chunksX), cd = w.size.y / float(plan.chunksZ);
                    const float mx = margin.horizontal / (cw * float(fr.sx)),
                                mz = margin.horizontal / (cd * float(fr.sz));
                    pieces.reserve(std::size_t(plan.chunksX) * std::size_t(plan.chunksZ));
                    for (int cz = 0; cz < plan.chunksZ; ++cz)
                        for (int cx = 0; cx < plan.chunksX; ++cx) {
                            const Mat4 model = frame *
                                               Mat4::translate({-0.5f * w.size.x + float(cx) * cw, 0.0f,
                                                                -0.5f * w.size.y + float(cz) * cd}) *
                                               Mat4::scale({cw, 1.0f, cd});
                            pieces.push_back(
                                {unit, model, {-mx, -margin.vertical, -mz}, {1.0f + mx, margin.vertical, 1.0f + mz}});
                        }
                }
            } else if (w.shape == WaterShape::Spline) {
                if (w.spline.is_null() || !world.alive(w.spline) || world.pending_destroy(w.spline)) return;
                Ribbon& r = ribbons_[j.entity.bits()];
                r.seen = v.serial;
                const Mat4 sm = world.drawn_matrix(w.spline);
                for (float f : sm.m)
                    if (!std::isfinite(f)) return;
                const bool built = build_ribbon(*device_, r, world, w, w.spline, sm, mainWave, detail);
                if (!built || !r.mesh) return;
                const Vec3 sp = sm.translation();
                anchorX = std::round(double(sp.x) + double(r.firstRel.x));
                anchorZ = std::round(double(sp.z) + double(r.firstRel.z));
                Vec3 lo = r.bmin, hi = r.bmax;
                lo.x -= margin.horizontal;
                hi.x += margin.horizontal;
                lo.z -= margin.horizontal;
                hi.z += margin.horizontal;
                lo.y -= margin.vertical;
                hi.y += margin.vertical;
                pieces.push_back({r.mesh.get(), Mat4::translate(sp), lo, hi});
            }
            if (pieces.empty()) return;

            draws.emplace_back();
            WaterDraw& d = draws.back();
            d.mr.castShadows = w.castShadows;
            d.mr.receiveShadows = w.receiveShadows;
            d.mr.color = Color{1, 1, 1, 1};
            d.mr.roughness = 0.1f;
            d.mr.metallic = 0.0f;
            pack_water_waves_anchored(j.set, anchorX + world.origin().x, anchorZ + world.origin().z, &d.params[0][0]);
            const int row = kWaterPackMaxVec4;
            d.params[row][0] = t;
            d.params[row][1] = flat ? 1.0f : 0.0f;
            d.params[row][2] = level;
            d.params[row][3] = float(water_fragment_waves(detail));
            d.params[row + 1][0] = float(anchorX);
            d.params[row + 1][1] = float(anchorZ);
            d.params[row + 1][2] = std::clamp(finite_or(w.reflection, 1.0f), 0.0f, 1.0f);
            d.params[row + 1][3] = std::clamp(finite_or(w.foamAmount, 0.5f), 0.0f, 1.0f);
            set_color_row(d.params[row + 2], w.shallowColor, v.linear);
            set_color_row(d.params[row + 3], w.deepColor, v.linear);
            set_color_row(d.params[row + 4], w.foamColor, v.linear);
            set_water_depth_rows(d, w);
            set_ripple_row(d, w, world);
            std::uint64_t hash = mix(0x9e3779b97f4a7c15ull, j.entity.bits());
            for (const auto& r4 : d.params)
                for (float f : r4) hash = mix_float(hash, f);
            hash = mix(hash, (w.castShadows ? 1u : 0u) | (w.receiveShadows ? 2u : 0u));
            d.hash = std::size_t(hash);

            out.reserve(out.size() + pieces.size());
            for (const Piece& p : pieces) {
                MeshItem mi;
                mi.mesh = p.mesh;
                mi.model = p.model;
                mi.mr = &d.mr;
                mi.entity = j.entity;
                mi.material = mat;
                mi.paramsHash = d.hash;
                mi.bmin = p.bmin;
                mi.bmax = p.bmax;
                mi.water = &d;
                mi.dist = length(p.model.transform_point((p.bmin + p.bmax) * 0.5f) - v.camera);
                out.push_back(std::move(mi));
            }
            ++drawn;
        }
    };
    for (Job& j : jobs) draw_one(j);
    return drawn;
}

}  // namespace fa::render
