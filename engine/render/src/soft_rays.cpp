#include "soft_rays.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <span>

#include "color_space.h"
#include "fa/core/features.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/components_world.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/terrain.h"
#include "fa/scene/world.h"
#include "frame.h"
#include "gpu/sokol_shaders.h"
#include "render_internal.h"
#include "render_scene.h"
#include "shader_cache.h"
#include "shaders/softrays.glsl.h"

namespace fa::render {

// What a job fills while it makes the field of a mesh. The job holds it too, so a renderer that goes first leaves it to the job.
struct Build {
    std::shared_ptr<const MeshGeometry> geometry;
    std::shared_ptr<const sdf::MeshSdf> field;
    std::atomic<bool> cancel{false};
    jobs::Handle handle;
};

namespace {

constexpr gpu::PixelFormat kImageFormat = gpu::PixelFormat::Rgba16F;
constexpr std::uint32_t kFieldWords = 4u << 20;       // the fields on the GPU: 16 MiB
constexpr std::uint32_t kFieldFrameWords = 1u << 19;  // of them, copied in one frame at most: 2 MiB
constexpr std::size_t kStagingBytes = std::size_t(4) << 20;
constexpr std::size_t kPoolBytes = std::size_t(soft::kMaxPages) * soft::kPageWords * 4;
constexpr std::size_t kCachePageBytes = std::size_t(512) * 8;
constexpr std::size_t kCacheBytes = std::size_t(soft::kMaxPages) * kCachePageBytes;
constexpr std::size_t kInstanceBytes = std::size_t(soft::kMaxInstances) * soft::kInstanceWords * 4;
constexpr std::size_t kLightBytes = std::size_t(soft::kMaxLights) * 64;
constexpr std::size_t kListBytes = std::size_t(soft::kCachePagesPerFrame) * sizeof(soft::CacheEntry);
constexpr std::size_t kTableBytes = std::size_t(soft::kTableEntries) * 4;
constexpr std::uint32_t kSignalId = 40;    // DenoiseSignal::id of the gathered light
constexpr std::uint64_t kQuietFrames = 8;  // a runtime mesh that changed waits this long without another change
constexpr std::uint64_t kForgetFrames = 600;
constexpr int kProbeSettle = 32;  // frames of a still view until its probes have filled in
// What lights the world changed (a light, the sky, a mesh's colour or light, a mesh come or gone): for this many frames
// after its lit points rest, the probes and the resolve keep a short memory, so that the old light goes. A view that keeps
// changing something else keeps some pages unsettled for ever, hence the most it waits for them.
constexpr int kLightHold = 32;
constexpr int kLightHoldMost = 240;
// The meshes that are lights of the grid too (sample_emitter): brighter than this (linear radiance), no side over this
// many metres (a larger one is found by the bounce rays), this many at most.
constexpr float kEmitterMin = 1.0f, kEmitterLargest = 1.0f;
constexpr int kEmitterMost = 32;

std::uint64_t mix_hash(std::uint64_t a, std::uint64_t b) { return (a ^ b) * 1099511628211ull; }

std::uint32_t field_words(const sdf::MeshSdf& f) {
    const std::size_t words = 16 + f.index.size() + (f.coarse.size() + 1) / 2 + (f.data.size() + 3) / 4;
    return std::uint32_t(std::min<std::size_t>(words, kFieldWords + 1));
}

// The layout softrays.glsl reads (soft_field_sample).
void pack_field(const sdf::MeshSdf& f, std::vector<std::uint32_t>& out) {
    const std::size_t at = out.size();
    const std::uint32_t index = 16, coarse = index + std::uint32_t(f.index.size());
    const std::uint32_t data = coarse + std::uint32_t((f.coarse.size() + 1) / 2);
    out.resize(at + field_words(f), 0);
    std::uint32_t* w = out.data() + at;
    const float header[4] = {f.voxel, f.origin.x, f.origin.y, f.origin.z};
    std::memcpy(w, header, sizeof(header));
    for (int i = 0; i < 3; ++i) w[4 + i] = std::uint32_t(f.bricks[i]);
    std::memcpy(w + 7, &f.coarseRange, 4);
    w[8] = index;
    w[9] = coarse;
    w[10] = data;
    for (std::size_t i = 0; i < f.index.size(); ++i) w[index + i] = static_cast<std::uint32_t>(f.index[i]);
    for (std::size_t i = 0; i < f.coarse.size(); ++i) w[coarse + i / 2] |= std::uint32_t(f.coarse[i]) << (i % 2 * 16);
    for (std::size_t i = 0; i < f.data.size(); ++i) w[data + i / 4] |= std::uint32_t(f.data[i]) << (i % 4 * 8);
}

Vec3 rgb(const Color& c) { return Vec3{c.r, c.g, c.b}; }

Vec3 average_of(const TextureAsset* t, bool linear) {
    if (!t) return Vec3{1, 1, 1};
    return rgb(to_scene(Color{t->average[0], t->average[1], t->average[2], 1.0f}, linear));
}

// The colour a surface bounces and the light it gives off, as one value each for the whole mesh.
void surface_of(const SceneMesh& sm, bool linear, Vec3& albedo, Vec3& emissive) {
    const MeshRenderer& mr = *sm.mr;
    Vec3 base{0, 0, 0}, glow{0, 0, 0};
    float weight = 0.0f;
    for (const SubMesh& part : sm.mesh->parts) {
        const float w = float(std::max(part.indexCount, 1));
        const Vec3 texture = average_of(sm.tex ? sm.tex : part.texture, linear);
        base += rgb(part.baseColor) * texture * w;
        glow += rgb(part.emissiveFactor) * average_of(part.emissiveTex, linear) * w;
        weight += w;
    }
    if (weight > 0.0f) {
        base = base * (1.0f / weight);
        glow = glow * (1.0f / weight);
    } else {
        base = average_of(sm.tex, linear);
    }
    const float strength = mr.emissiveStrength > 0.0f ? std::min(mr.emissiveStrength, 1000.0f) : 0.0f;
    albedo = rgb(to_scene(mr.color, linear)) * base * rgb(to_scene(mr.tint, linear));
    emissive = (rgb(to_scene(mr.emissive, linear)) + glow) * strength;
    if (mr.unlit || (sm.material && sm.material->lighting == "unlit")) {
        emissive = albedo;
        albedo = Vec3{0, 0, 0};
    }
    albedo = fa::min(fa::max(albedo, Vec3{0, 0, 0}), Vec3{1, 1, 1});
}

// Which meshes are in the field world: those that stand still in their shape and hide what is behind them.
bool in_world(const SceneMesh& sm, const std::vector<std::uint32_t>& chains) {
    if (!sm.mr || !sm.mesh || sm.mesh->placeholder || sm.anim || sm.morph || sm.blended || sm.billboard ||
        sm.hlodProxy || sm.noCull || sm.canvasMesh || sm.geo || sm.voxelDist)
        return false;
    for (std::uint32_t i = 0; i < sm.chainCount; ++i)
        if ((chains[sm.chainFirst + i] & 15u) != 0) return false;  // the other levels of a LodGroup: the nearest stands
    return true;
}

}  // namespace

SoftRays::SoftRays() = default;

SoftRays::~SoftRays() { release(); }

bool SoftRays::supported(const gpu::Device& device, std::string* why) {
    const char* missing = nullptr;
    if (!device.features().compute) {
        missing = "compute shaders";
    } else {
        const gpu::PixelFormatCaps caps = device.pixel_format_caps(kImageFormat);
        if (!caps.write || !caps.sample) missing = "an RGBA16F image that a compute shader writes";
    }
    if (missing && why) *why = missing;
    return !missing;
}

void SoftRays::drop(Field& f) {
    if (!f.build) return;
    f.build->cancel = true;
    orphans_.push_back(std::move(f.build));
    f.build.reset();
}

void SoftRays::take(Field& f) {
    (void)jobs::wait(f.build->handle);
    f.field = f.build->field;
    f.failed = !f.field;
    f.offset = soft::kNoField;
    f.words = 0;
    f.build.reset();
}

SoftRays::Field& SoftRays::field_of(World& world, const MeshAsset& mesh, std::uint64_t frame, int& loads, bool hurry) {
    Field& f = fields_[&mesh];
    if (f.used == frame + 1) return f;  // once a frame for each mesh, however many instances it has
    if (f.name != mesh.key) {           // new, or another mesh where one that is gone was
        drop(f);
        f = Field{};
        f.name = mesh.key;
        f.nameHash = std::hash<std::string>{}(mesh.key);
    }
    f.used = frame + 1;
    const std::uint64_t version = mesh.geometryVersion + 1;
    if (f.wanted != version) {
        f.changed = f.wanted == 0 ? 0 : frame;
        f.wanted = version;
    }
    if (f.build && f.build->handle.done()) take(f);
    if (f.version == version || f.build) return f;
    const std::string& key = mesh.origin ? mesh.origin->key : mesh.key;
    if (key == "cube" || key == "plane" || key == "quad") {
        f.version = version;
        f.box = true;
        return f;
    }
    const bool runtime = MeshStore::is_id(key);
    // A mesh a script builds that changes again and again gets no field until it rests: nothing stands for it meanwhile.
    if (runtime && f.changed != 0 && !hurry && frame < f.changed + kQuietFrames) {
        f.field.reset();
        f.offset = soft::kNoField;
        return f;
    }
    if (loads > 0 && !exact_ && !hurry) return f;  // one mesh's geometry a frame
    ++loads;
    f.version = version;
    // A displaced mesh follows the import setting of the flat one.
    const MeshAsset& source = mesh.origin ? *mesh.origin : mesh;
    const std::string& asset = source.flat ? source.flat->key : key;
    const Json entry = assets::entry(asset.substr(0, asset.find('#')));
    std::string warning;
    f.mode = entry.is_object() && entry.contains("import") ? sdf::mode_of(entry["import"], &warning) : sdf::Mode::Auto;
    if (!warning.empty()) FA_WARN("render", "{}: {}", key, warning);
    if (f.mode == sdf::Mode::Off) return f;
    std::string error;
    // A displaced mesh has no file to read: its job made the triangles (and nothing is kept on disk for them, since a
    // value that is changed makes another pair).
    auto geometry =
        source.rayGeometry ? source.rayGeometry : mesh_geometry_for(world.meshes(), key, &error, world.import_limits());
    if (!geometry) {
        f.failed = true;
        f.field.reset();
        f.offset = soft::kNoField;
        return f;
    }
    auto build = std::make_shared<Build>();
    build->geometry = std::move(geometry);
    const bool cache = !runtime && !source.rayGeometry;
    build->handle = jobs::submit("softrays.field", [build, cache] {
        if (build->cancel) return;
        build->field = sdf::load_or_build(*build->geometry, {}, &build->cancel, cache);
    });
    f.build = std::move(build);
    return f;
}

SoftRays::Field& SoftRays::drawn_field(World& world, const MeshAsset& mesh, std::uint64_t frame, int& loads,
                                       bool hurry) {
    Field& f = field_of(world, mesh, frame, loads, hurry);
    const MeshAsset* const flat = (mesh.origin ? *mesh.origin : mesh).flat;
    if (!flat) return f;
    if ((exact_ || hurry) && f.build) take(f);
    return f.field || f.mode == sdf::Mode::Off ? f : field_of(world, *flat, frame, loads, hurry);
}

std::uint64_t SoftRays::record_key(const RenderScene& scene, const GpuRayScene& gpu, bool linear,
                                   std::size_t cpuEmitters) const {
    std::uint64_t h = 0xCBF29CE484222325ull;
    const auto mix = [&h]<class T>(const T& value) {
        const auto* p = reinterpret_cast<const unsigned char*>(&value);
        constexpr std::size_t kBytes = sizeof(T);
        for (std::size_t i = 0; i < kBytes; ++i) h = (h ^ p[i]) * 0x100000001B3ull;
    };
    mix(gpu.version);
    mix(linear);
    mix(emitterRoom_);
    mix(cpuEmitters);
    mix(worldOrigin_.x);
    mix(worldOrigin_.y);
    mix(worldOrigin_.z);
    const Field* const* of = resolved_.data() + scene.meshes().size();
    for (const std::uint32_t g : gpu.used) {
        const std::size_t level0 = g - g % GpuRayScene::kRayLevels;
        const Field* f = of[level0];
        mix(f);
        if (!f) continue;
        const MeshItem& group = gpu.groups[level0];
        mix(f->version);
        mix(f->field.get());
        mix(f->offset);
        mix(f->box);
        mix(f->mode);
        mix(f->failed);
        mix(group.mesh);
        mix(group.mesh->bmin);
        mix(group.mesh->bmax);
        SceneMesh sm;
        sm.mesh = group.mesh;
        sm.tex = group.tex;
        sm.material = group.material;
        sm.mr = group.mr;
        Vec3 albedo, emissive;
        surface_of(sm, linear, albedo, emissive);
        mix(albedo);
        mix(emissive);
    }
    // Over the cap: a mesh of the lists that goes leaves a row a record was waiting for.
    if (replay_.lost > 0)
        for (std::size_t i = 0; i < scene.meshes().size(); ++i)
            if (resolved_[i]) mix(scene.meshes()[i].entity.bits());
    return h ? h : 1;
}

void SoftRays::add_meshes(const RenderScene& scene, const GpuRayScene* gpuScene, bool linear) {
    const auto& meshes = scene.meshes();
    for (std::size_t i = 0; i < meshes.size(); ++i)
        if (resolved_[i]) add_mesh(meshes[i], *resolved_[i], linear);
    if (!gpuScene || gpuScene->records.empty()) {
        replay_ = {};
        return;
    }
    const std::size_t cpuEmitters = emitters_.size();
    if (replay_.key != 0 && replay_.key == record_key(scene, *gpuScene, linear, cpuEmitters)) {
        for (const soft::Source& s : replay_.sources) clip_->add(s);
        emitters_.insert(emitters_.end(), replay_.emitters.begin(), replay_.emitters.end());
        clip_->count_lost(replay_.lost);
        return;
    }
    // The records of the GPU scene, each as the SceneMesh it would have been: what a group shares is written once.
    constexpr std::size_t kLevels = GpuRayScene::kRayLevels;
    std::vector<SceneMesh> like(gpuScene->groups.size() / kLevels);
    replay_.sources.clear();
    const int lost = clip_->lost(), loading = loading_, building = fieldsBuilding_, left = fieldsLeft_;
    for (const GpuRayRecord& r : gpuScene->records) {
        ++walked_;
        const std::size_t level0 = r.group - r.group % kLevels;
        Field* f = resolved_[meshes.size() + level0];
        if (!f) continue;
        SceneMesh& sm = like[level0 / kLevels];
        if (!sm.mesh) {
            const MeshItem& group = gpuScene->groups[level0];
            sm.mesh = group.mesh;
            sm.tex = group.tex;
            sm.material = group.material;
        }
        sm.mr = r.mr;
        sm.entity = r.entity;
        sm.model = *r.model;
        add_mesh(sm, *f, linear, &replay_.sources);
    }
    replay_.emitters.assign(emitters_.begin() + std::ptrdiff_t(cpuEmitters), emitters_.end());
    replay_.lost = clip_->lost() - lost;
    // Kept only when no record waits for a field (its build or its upload).
    const bool waits = loading_ != loading || fieldsBuilding_ != building || fieldsLeft_ != left;
    replay_.key = waits ? 0 : record_key(scene, *gpuScene, linear, cpuEmitters);
}

void SoftRays::add_mesh(const SceneMesh& sm, Field& f, bool linear, std::vector<soft::Source>* kept) {
    if (f.mode == sdf::Mode::Off || f.failed) return;
    if (f.build || (f.version != f.wanted && !f.box)) ++loading_;
    if (f.build) ++fieldsBuilding_;
    if (!f.box && !f.field) return;
    const Vec3 size = sm.mesh->bmax - sm.mesh->bmin;
    const float largest = std::max({length(sm.model.transform_dir(Vec3{size.x, 0, 0})),
                                    length(sm.model.transform_dir(Vec3{0, size.y, 0})),
                                    length(sm.model.transform_dir(Vec3{0, 0, size.z}))});
    if (f.mode == sdf::Mode::Auto && !(largest >= sdf::kAutoMinSize)) return;
    if (f.field && f.offset == soft::kNoField) {
        const std::uint32_t words = field_words(*f.field);
        if (words > kFieldWords - fieldUsed_) {
            fieldsFull_ = true;
            ++fieldsLeft_;
        } else if (fieldUpload_.empty() || fieldUpload_.size() + words <= kFieldFrameWords) {
            if (fieldUpload_.empty()) fieldUploadAt_ = fieldUsed_;
            pack_field(*f.field, fieldUpload_);
            f.offset = fieldUsed_;
            f.words = words;
            fieldUsed_ += words;
        } else {
            ++loading_;  // the next frames take it
        }
    }
    soft::Source s;
    s.id = sm.entity.bits();
    s.shape = mix_hash(f.nameHash, mix_hash(f.version, reinterpret_cast<std::uintptr_t>(f.field.get())));
    s.model = sm.model;
    s.bmin = sm.mesh->bmin;
    s.bmax = sm.mesh->bmax;
    s.field = f.box ? nullptr : f.field.get();
    s.fieldOffset = f.box ? soft::kNoField : f.offset;
    surface_of(sm, linear, s.albedo, s.emissive);
    s.sampled = sample_emitter(sm, s);
    if (clip_->add(s) && kept) kept->push_back(s);
}

// A small bright mesh is found by too few of the bounce rays of the lit points (their light comes out in blotches), so it
// is also a light of the grid: a ball with the area of its box, one shadow ray from each lit point it reaches. Its own
// emission is then left out of what a bounce ray brings back (softrays.glsl).
bool SoftRays::sample_emitter(const SceneMesh& sm, const soft::Source& s) {
    const float brightest = std::max({s.emissive.x, s.emissive.y, s.emissive.z});
    if (int(emitters_.size()) >= emitterRoom_ || !(brightest > kEmitterMin)) return false;
    const Vec3 size = (s.bmax - s.bmin) * 0.5f;
    const float a = length(sm.model.transform_dir(Vec3{size.x, 0, 0})),
                b = length(sm.model.transform_dir(Vec3{0, size.y, 0})),
                c = length(sm.model.transform_dir(Vec3{0, 0, size.z}));
    if (!(std::max({a, b, c}) * 2.0f <= kEmitterLargest)) return false;
    // A flat mesh (a quad, a plane) glows from one face alone.
    const bool flat = std::min({a, b, c}) < 0.01f * std::max({a, b, c});
    const float radius2 =
        (flat ? 4.0f * std::max({a * b, b * c, c * a}) : 8.0f * (a * b + b * c + c * a)) / (4.0f * kPi);
    // As far as it still adds 0.01 of light to a surface that faces it.
    const float range = std::min(std::sqrt(brightest * radius2 / 0.01f), 20.0f);
    if (!(range >= 0.5f)) return false;
    soft::Light l;
    l.id = s.id | soft::kEmitterId;  // the mesh may carry a Light of its own
    l.position = sm.model.transform_point((s.bmin + s.bmax) * 0.5f);
    l.range = range;
    l.color = s.emissive * radius2;
    l.type = 3;
    l.cosOuter = std::sqrt(a * a + b * b + c * c);
    l.cosInner = radius2;
    emitters_.push_back(l);
    return true;
}

void SoftRays::add_lights(World& world, bool linear) {
    sunless_.clear();
    Vec3 sunDirection{0, 1, 0}, sunColor{0, 0, 0};
    bool sun = false;
    world.each<Light>([&](Entity e, Light& l) {
        if (!entity_active(world, e)) return;
        const Mat4 m = world.world_matrix(e);
        const Vec3 color = rgb(to_scene(l.color, linear)) * l.intensity;
        const Vec3 forward = normalize(m.transform_dir(kForward));
        if (l.type == LightType::Directional) {
            if (!sun) {
                sun = true;
                sunDirection = forward * -1.0f;
                sunColor = color;
            }
            return;
        }
        soft::Light out;
        out.id = e.bits();
        out.position = m.translation();
        out.range = l.range;
        out.color = color;
        out.direction = forward;
        if (l.type == LightType::Spot) {
            out.type = 2;
            out.cosOuter = std::cos(radians(l.spotAngle));
            out.cosInner =
                l.innerAngle > 0.0f ? std::cos(radians(l.innerAngle)) : out.cosOuter + (1.0f - out.cosOuter) * 0.25f;
        }
        sunless_.push_back(out);
    });
    sunless_.insert(sunless_.end(), emitters_.begin(), emitters_.end());
    clip_->set_lights(sunless_, sunDirection, sunColor);
}

void SoftRays::update_world(World& world, const RenderScene& scene, Vec3 eye, bool linear, std::uint64_t sceneKey,
                            std::uint64_t frame, bool emitters, const GpuRayScene* gpuScene) {
    if (!feature_on(player_features(), Feature::Lighting3D)) return;
    if (worldFrame_ == frame) return;
    worldFrame_ = frame;
    if (!clip_) clip_ = std::make_unique<soft::ClipWorld>();
    if (sceneKey != sceneKey_) {
        clip_->clear();
        replay_ = {};
        sceneKey_ = sceneKey;
        everything_ = true;
    }
    // The field buffer only grows; when the fields that are gone hold a quarter of it, everything is placed again.
    if (fieldsFull_) {
        std::uint64_t live = 0;
        for (const auto& [mesh, f] : fields_) live += f.offset == soft::kNoField ? 0 : f.words;
        if (fieldUsed_ > live + kFieldWords / 4) {
            fieldUsed_ = 0;
            fieldUpload_.clear();
            for (auto& [mesh, f] : fields_) f.offset = soft::kNoField;
        }
        fieldsFull_ = false;
    }
    std::erase_if(fields_, [frame](const auto& e) {
        return (!e.second.build || e.second.build->handle.done()) && e.second.used + kForgetFrames < frame + 1;
    });
    std::erase_if(orphans_, [](const auto& b) { return b->handle.done(); });
    fieldsBuilding_ = fieldsLeft_ = loading_ = 0;

    // The fields first: all the builds of the frame run side by side before an exact frame waits for them.
    const bool hurry = finish_;
    finish_ = false;
    int loads = 0;
    resolved_.clear();
    for (const SceneMesh& sm : scene.meshes())
        resolved_.push_back(in_world(sm, scene.lod_chains()) ? &drawn_field(world, *sm.mesh, frame, loads, hurry)
                                                             : nullptr);
    if (gpuScene) {
        resolved_.resize(resolved_.size() + gpuScene->groups.size(), nullptr);
        Field** of = resolved_.data() + scene.meshes().size();
        for (const std::uint32_t g : gpuScene->used) {
            const std::size_t level0 = g - g % GpuRayScene::kRayLevels;
            const MeshAsset& mesh = *gpuScene->groups[level0].mesh;
            if (!of[level0] && !mesh.placeholder) of[level0] = &drawn_field(world, mesh, frame, loads, hurry);
        }
    }
    if (exact_ || hurry)
        for (Field* f : resolved_)
            if (f && f->build) take(*f);

    // "gather" alone: a small change lights the points again without starting them over (softwareRays as before).
    clip_->set_follow(emitters);
    worldOrigin_ = world.origin();
    clip_->begin(worldOrigin_, eye);
    // Small bright meshes as lights of the grid, as many as there is room for beside the scene's own.
    emitters_.clear();
    emitterRoom_ = 0;
    if (emitters) {
        int own = 0;
        world.each<Light>(
            [&](Entity e, Light& l) { own += entity_active(world, e) && l.type != LightType::Directional ? 1 : 0; });
        emitterRoom_ = std::min(kEmitterMost, soft::kMaxLights - own);
    }
    add_meshes(scene, gpuScene, linear);

    // The terrains: the samplers first, so that none moves once a ground points at it.
    samplers_.clear();
    terrains_.clear();
    world.each<Terrain3D>([&](Entity e, Terrain3D& t) {
        if (!entity_active(world, e)) return;
        TerrainSampler sampler(world, e);
        const auto heights = world.terrain().find(e);
        if (!sampler.valid() || !heights) return;
        const Mat4 m = world.world_matrix(e);
        Terrain out;
        soft::Ground& g = out.ground;
        g.id = e.bits();
        g.version = mix_hash(heights->id, mix_hash(heights->version, heights->holesVersion));
        g.bmin = Vec3{1e30f, 1e30f, 1e30f};
        g.bmax = Vec3{-1e30f, -1e30f, -1e30f};
        for (int c = 0; c < 8; ++c) {
            const Vec3 p = m.transform_point(Vec3{(c & 1 ? 0.5f : -0.5f) * t.size.x,
                                                  t.heightOffset + (c & 2 ? t.heightScale : 0.0f),
                                                  (c & 4 ? 0.5f : -0.5f) * t.size.y});
            g.bmin = fa::min(g.bmin, p);
            g.bmax = fa::max(g.bmax, p);
        }
        samplers_.push_back(std::move(sampler));
        terrains_.push_back(out);
    });
    for (std::size_t i = 0; i < terrains_.size(); ++i) {
        terrains_[i].ground.sampler = &samplers_[i];
        clip_->add_ground(terrains_[i].ground, Vec3{0.25f, 0.22f, 0.17f});
    }

    add_lights(world, linear);
    clip_->set_sky(skyKey_, skyBig_);
    clip_->compose();
    const std::span<const soft::CacheEntry> list = clip_->light_pages();
    lightList_.assign(list.begin(), list.end());
    lightPages_ = int(lightList_.size());
    pendingUpload_ = true;
}

bool SoftRays::make_shaders(Gpu& gpu) {
    if (state_ != 0) return state_ > 0;
    gpu::Device& dev = gpu.device();
    lightShader_ = make_shader(dev, gpu::generated_shader_desc(dev, softrays_light_shader_desc), "softrays-light");
    gatherShader_ = make_shader(dev, gpu::generated_shader_desc(dev, softrays_gather_shader_desc), "softrays-gather");
    applyShader_ = make_shader(dev, gpu::generated_shader_desc(dev, softrays_apply_shader_desc), "softrays-apply");
    const bool ok = dev.state(lightShader_) == gpu::ResourceState::Valid &&
                    dev.state(gatherShader_) == gpu::ResourceState::Valid &&
                    dev.state(applyShader_) == gpu::ResourceState::Valid;
    state_ = ok ? 1 : -1;
    if (!ok)
        FA_ERROR(
            "render",
            "softwareRays: a shader of shaders/softrays.glsl did not compile on this device; nothing is traced. Hint: "
            "set SceneSettings.softwareRays to \"off\"");
    return ok;
}

bool SoftRays::make_buffers(gpu::Device& device) {
    if (table_.id) return true;
    bool ok = true;
    const auto make = [&](std::size_t size, bool target, bool source, const char* label) {
        gpu::BufferDesc bd;
        bd.size = size;
        bd.usage.storageBuffer = true;
        bd.usage.copyDst = target;
        bd.usage.copySrc = source;
        bd.label = label;
        const gpu::Buffer b = device.make_buffer(bd);
        ok = ok && device.state(b) == gpu::ResourceState::Valid;
        return b;
    };
    const auto view = [&](gpu::Buffer b) {
        gpu::ViewDesc vd;
        vd.storageBuffer.buffer = b;
        return ok ? device.make_view(vd) : gpu::View{};
    };
    table_ = make(kTableBytes, true, false, "softrays table");
    pool_ = make(kPoolBytes, true, false, "softrays pages");
    inst_ = make(kInstanceBytes, true, false, "softrays instances");
    lights_ = make(kLightBytes, true, false, "softrays lights");
    field_ = make(std::size_t(kFieldWords) * 4, true, false, "softrays fields");
    cache_ = make(kCacheBytes, true, false, "softrays lit points");
    next_ = make(kCacheBytes, false, true, "softrays lit points next");
    list_ = make(kListBytes, true, false, "softrays list");
    tableView_ = view(table_);
    poolView_ = view(pool_);
    instView_ = view(inst_);
    lightView_ = view(lights_);
    fieldView_ = view(field_);
    cacheView_ = view(cache_);
    nextView_ = view(next_);
    listView_ = view(list_);
    staging_ = make_staging_buffer(device, kStagingBytes, "softrays staging");
    ok = ok && device.state(staging_) == gpu::ResourceState::Valid;
    everything_ = true;
    if (!ok) release();
    return ok;
}

void SoftRays::upload(gpu::CommandList& list) {
    bytes_.clear();
    copies_.clear();
    const auto put = [&](const void* data, std::size_t size) {
        const std::size_t from = bytes_.size();
        bytes_.resize(from + size);
        std::memcpy(bytes_.data() + from, data, size);
        return from;
    };
    const auto copy = [&](gpu::Buffer to, std::size_t at, const void* data, std::size_t size) {
        if (size == 0 || bytes_.size() + size > kStagingBytes) return;
        copies_.push_back({to, at, put(data, size), size});
    };
    for (const int slot : clip_->rewritten())
        copy(pool_, std::size_t(slot) * soft::kPageWords * 4, clip_->page_words(slot),
             std::size_t(soft::kPageWords) * 4);
    for (const int slot : clip_->headers())
        copy(pool_, std::size_t(slot) * soft::kPageWords * 4, clip_->page_words(slot),
             std::size_t(soft::kHeaderWords) * 4);
    if (!clip_->fresh().empty()) {
        static const std::uint32_t zero[kCachePageBytes / 4] = {};
        const std::size_t from = put(zero, kCachePageBytes);
        for (const int slot : clip_->fresh())
            copies_.push_back({cache_, std::size_t(slot) * kCachePageBytes, from, kCachePageBytes});
    }
    if (everything_ || clip_->table_changed()) copy(table_, 0, clip_->table().data(), clip_->table().size_bytes());
    if (everything_ || clip_->instances_upload())
        copy(inst_, 0, clip_->instance_words().data(), clip_->instance_words().size_bytes());
    if (everything_ || clip_->lights_changed()) {
        std::vector<float>& packed = packedLights_;
        packed.assign(std::size_t(soft::kMaxLights) * 16, 0.0f);
        std::size_t i = 0;
        for (const soft::Light& l : clip_->lights()) {
            if (i + 16 > packed.size()) break;
            const float one[16] = {l.position.x, l.position.y,  l.position.z,  l.range,       l.color.x,     l.color.y,
                                   l.color.z,    float(l.type), l.direction.x, l.direction.y, l.direction.z, l.cosOuter,
                                   l.cosInner,   0.0f,          0.0f,          0.0f};
            std::copy(one, one + 16, packed.begin() + static_cast<std::ptrdiff_t>(i));
            i += 16;
        }
        copy(lights_, 0, packed.data(), packed.size() * sizeof(float));
    }
    copy(list_, 0, lightList_.data(), lightList_.size() * sizeof(soft::CacheEntry));
    if (!fieldUpload_.empty()) {
        const std::size_t size = fieldUpload_.size() * 4;
        copy(field_, std::size_t(fieldUploadAt_) * 4, fieldUpload_.data(), size);
        fieldUpload_.clear();
    }
    everything_ = false;
    if (bytes_.empty()) return;
    gpu::BufferWrite w;
    w.data = gpu::Range{bytes_.data(), bytes_.size()};
    w.buffer = staging_;
    list.write_buffer(w);
    for (const Copy& c : copies_) {
        gpu::BufferCopy bc;
        bc.src = staging_;
        bc.srcOffset = c.from;
        bc.dst = c.to;
        bc.dstOffset = c.at;
        bc.size = c.size;
        list.copy_buffer_to_buffer(bc);
    }
}

void SoftRays::destroy(ProbeSet& set) {
    if (!device_) return;
    for (gpu::View* v : {&set.metaView[0], &set.metaView[1], &set.atlasView[0], &set.atlasView[1], &set.rayView,
                         &set.shView, &set.pastView[0], &set.pastView[1]})
        if (v->id) device_->destroy_view(*v);
    for (gpu::Buffer* b :
         {&set.meta[0], &set.meta[1], &set.atlas[0], &set.atlas[1], &set.ray, &set.sh, &set.past[0], &set.past[1]})
        if (b->id) device_->destroy_buffer(*b);
    set = {};
}

bool SoftRays::make_probes(ProbeSet& set, int across, int down, int rays, int width, int height) {
    if (set.across == across && set.down == down && set.rays == rays && set.width == width && set.height == height)
        return true;
    destroy(set);
    if (refuseProbes_) return false;
    // Two slots a tile (the second one where an edge cuts it): meta 32 B, 64 directions of 8 B, a ray 8 B, nine
    // coefficients of 16 B.
    const std::size_t slots = std::size_t(across) * std::size_t(down) * 2;
    bool ok = true;
    const auto make = [&](std::size_t size, gpu::Buffer& buffer, gpu::View& view, const char* label) {
        if (!ok) return;
        gpu::BufferDesc bd;
        bd.size = size;
        bd.usage.storageBuffer = true;
        bd.label = label;
        buffer = device_->make_buffer(bd);
        ok = device_->state(buffer) == gpu::ResourceState::Valid;
        if (!ok) return;
        gpu::ViewDesc vd;
        vd.storageBuffer.buffer = buffer;
        view = device_->make_view(vd);
        set.bytes += size;
    };
    for (int i = 0; i < 2; ++i) {
        make(slots * 32, set.meta[i], set.metaView[i], "softrays probes");
        make(slots * 64 * 8, set.atlas[i], set.atlasView[i], "softrays probe light");
        make(std::size_t((width + 1) / 2) * std::size_t((height + 1) / 2) * 16, set.past[i], set.pastView[i],
             "softrays past blocks");
    }
    make(slots * std::size_t(rays) * 8, set.ray, set.rayView, "softrays probe rays");
    make(slots * 9 * 16, set.sh, set.shView, "softrays probe harmonics");
    if (!ok) {
        destroy(set);
        return false;
    }
    set.across = across;
    set.down = down;
    set.rays = rays;
    set.width = width;
    set.height = height;
    return true;
}

bool SoftRays::make_probe_shaders(Gpu& gpu) {
    if (probeState_ != 0) return probeState_ > 0;
    gpu::Device& dev = gpu.device();
    placeShader_ = make_shader(dev, gpu::generated_shader_desc(dev, softrays_place_shader_desc), "softrays-place");
    traceShader_ = make_shader(dev, gpu::generated_shader_desc(dev, softrays_trace_shader_desc), "softrays-trace");
    updateShader_ = make_shader(dev, gpu::generated_shader_desc(dev, softrays_update_shader_desc), "softrays-update");
    projectShader_ =
        make_shader(dev, gpu::generated_shader_desc(dev, softrays_project_shader_desc), "softrays-project");
    resolveShader_ =
        make_shader(dev, gpu::generated_shader_desc(dev, softrays_resolve_shader_desc), "softrays-resolve");
    bool ok = true;
    for (const gpu::Shader s : {placeShader_, traceShader_, updateShader_, projectShader_, resolveShader_})
        ok = ok && dev.state(s) == gpu::ResourceState::Valid;
    probeState_ = ok ? 1 : -1;
    if (!ok)
        FA_ERROR("render",
                 "globalIllumination gather: a shader of shaders/softrays.glsl did not compile on this device; "
                 "\"screen\" is drawn instead. Hint: set SceneSettings.globalIllumination to \"screen\"");
    return ok;
}

void SoftRays::destroy(CamImage& img) {
    destroy(img.probes);
    if (!device_ || !img.image.id) return;
    device_->destroy_view(img.storage);
    device_->destroy_view(img.texture);
    device_->destroy_image(img.image);
    img.image = {};
}

SoftRays::CamImage* SoftRays::image_of(const SoftFrame& f) {
    CamImage* img = nullptr;
    for (CamImage& c : images_)
        if (c.key == f.camKey) img = &c;
    if (!img) {
        images_.push_back({});
        img = &images_.back();
        img->key = f.camKey;
    }
    img->used = f.frame;
    if (img->image.id && (img->width != f.width || img->height != f.height)) destroy(*img);
    if (!img->image.id) {
        gpu::ImageDesc id{};
        id.type = gpu::ImageType::Tex2d;
        id.width = f.width;
        id.height = f.height;
        id.numMipmaps = 1;
        id.sampleCount = 1;
        id.pixelFormat = kImageFormat;
        id.usage.storageImage = true;
        id.label = "softrays light";
        img->image = device_->make_image(id);
        if (device_->state(img->image) != gpu::ResourceState::Valid) {
            device_->destroy_image(img->image);
            img->image = {};
            return nullptr;
        }
        gpu::ViewDesc vd;
        vd.storageImage.image = img->image;
        img->storage = device_->make_view(vd);
        img->texture = make_texture_view(*device_, img->image, "softrays light");
        img->width = f.width;
        img->height = f.height;
    }
    return img;
}

namespace {

void set_ambient(softrays_soft_params_t& u, const SsgiAmbient* a) {
    if (!a) return;
    for (int i = 0; i < 3; ++i) u.ambient[i] = a->color[i];
    const bool sky = a->sky && a->atlas.id != 0;
    u.ambient[3] = sky ? 1.0f : 0.0f;
    u.sky[0] = a->skyTileX;
    u.sky[1] = a->skyTileY;
    u.sky[2] = std::max(a->atlasSize, 1.0f);
    u.sky[3] = a->rgba8 ? 1.0f : 0.0f;
    u.flash[0] = a->flash;
    for (int i = 0; i < 4; ++i) u.fog[i] = a->fog[i];
}

}  // namespace

bool SoftRays::add_passes(FrameGraph& graph, TransientTargets& targets, Gpu& gpu, RtDenoiser& denoiser,
                          const SoftFrame& f, int* drawCalls, const std::string& job, SoftApply* out) {
    if (!feature_on(player_features(), Feature::Lighting3D)) return false;
    *out = SoftApply{};
    device_ = &gpu.device();
    gpu_ = &gpu;
    if (f.width <= 0 || f.height <= 0 || !f.prepass.valid() || (f.debug == 0 && !f.albedo.valid())) return false;
    if (!make_shaders(gpu) || !make_buffers(*device_)) {
        gatherFailed_ = gatherFailed_ || f.gather > 0;  // the next frame takes "screen"
        return false;
    }
    CamImage* img = image_of(f);
    if (!img) {
        gatherFailed_ = gatherFailed_ || f.gather > 0;
        if (!warned_)
            FA_WARN("render", "softwareRays: no {}x{} image could be made; nothing is traced", f.width, f.height);
        warned_ = true;
        return false;
    }

    softrays_soft_params_t u{};
    for (int l = 0; l < soft::kLevels; ++l) {
        const Vec3 corner = clip_->window_min(l);
        const int* base = clip_->window_base(l);
        u.level_min[l][0] = corner.x;
        u.level_min[l][1] = corner.y;
        u.level_min[l][2] = corner.z;
        u.level_min[l][3] = soft::kVoxel * float(1 << l);
        for (int c = 0; c < 3; ++c) u.level_base[l][c] = float(base[c]);
    }
    float cam[4] = {f.camera.halfX, f.camera.halfY, f.camera.ortho ? 1.0f : 0.0f, gpu.is_gl() ? 1.0f : 0.0f};
    std::memcpy(u.cam, cam, sizeof(cam));
    u.lean[0] = f.camera.leanX;
    u.lean[1] = f.camera.leanY;
    u.size[0] = float(f.width);
    u.size[1] = float(f.height);
    float* rows[3] = {u.to_world0, u.to_world1, u.to_world2};
    for (int i = 0; i < 3; ++i) {
        for (int c = 0; c < 3; ++c) rows[i][c] = f.view.at(i, c);
        u.eye[i] = -(f.view.at(i, 0) * f.view.at(3, 0) + f.view.at(i, 1) * f.view.at(3, 1) +
                     f.view.at(i, 2) * f.view.at(3, 2));
    }
    u.misc[0] = float(f.frame % 65536);
    u.misc[1] = float(f.debug);
    u.misc[2] = 1.0f;
    u.trace[0] = f.fine ? 2.0f : 4.0f;

    const std::string prefix = job + "/";
    const bool lights = pendingUpload_;
    pendingUpload_ = false;
    const std::size_t listed = lights ? lightList_.size() : 0;
    const Vec3 sunDirection = clip_->sun_direction(), sunColor = clip_->sun_color(),
               groundColor = clip_->terrain_albedo();
    u.sun_dir[0] = sunDirection.x;
    u.sun_dir[1] = sunDirection.y;
    u.sun_dir[2] = sunDirection.z;
    u.sun_dir[3] = sunColor.x + sunColor.y + sunColor.z > 0.0f ? 1.0f : 0.0f;
    u.sun_color[0] = sunColor.x;
    u.sun_color[1] = sunColor.y;
    u.sun_color[2] = sunColor.z;
    u.ground[0] = groundColor.x;
    u.ground[1] = groundColor.y;
    u.ground[2] = groundColor.z;
    u.ground[3] = f.gather > 0 ? 0.8f : 0.5f;  // of a relit point, the least a new value takes while the bounces travel

    const SsgiAmbient* ambient = f.ambient;
    const std::function<void()> prepare = f.prepare;
    // What the lit points take from the sky, for the next update_world (set_sky).
    // The sky's and the ambient light's sum: a jump of more than three times is a big change.
    float skyPower = 0.0f;
    if (ambient) {
        for (int i = 0; i < 3; ++i) skyPower += ambient->color[i] + f.skyTop[i] + f.skyHorizon[i];
        skyPower *= ambient->flash;
    }
    const auto sky_key = [this, ambient, skyPower] {
        if (!ambient) return;
        std::uint64_t key = mix_hash(14695981039346656037ull, std::uint64_t(ambient->sky) * 2 + ambient->atlas.id * 4);
        for (const float v : {ambient->color[0], ambient->color[1], ambient->color[2], ambient->skyTileX,
                              ambient->skyTileY, ambient->flash}) {
            std::uint32_t bits = 0;
            std::memcpy(&bits, &v, 4);
            key = mix_hash(key, bits);
        }
        const std::uint64_t shown = mix_hash(key, ambient->skyBake);
        if (shown != skyShown_) {
            const float most = std::max(skyPower, skyPower_), least = std::min(skyPower, skyPower_);
            skyBig_ = ambient->sky != skyTile_ || (most > 3.0f * least && most - least > 0.01f);
        }
        skyPower_ = skyPower;
        skyTile_ = ambient->sky;
        skyKey_ = key;
        skyShown_ = shown;
    };
    if (lights) {
        GraphPass pass;
        pass.name = prefix + "soft-update";
        pass.sideEffect = true;
        pass.reads = f.reads;
        const gpu::View noSky = img->texture;
        pass.execute = [this, u, ambient, prepare, sky_key, listed, noSky, drawCalls](const PassContext&) {
            gpu::CommandList& list = gpu_->commands();
            upload(list);
            if (prepare) prepare();
            sky_key();
            if (listed == 0) return;
            softrays_soft_params_t params = u;
            set_ambient(params, ambient);
            const gpu::Pipeline pipeline = gpu_->compute_pipeline(lightShader_);
            gpu::Bindings b;
            b.views[VIEW_softrays_soft_table_buf] = tableView_;
            b.views[VIEW_softrays_soft_pool_buf] = poolView_;
            b.views[VIEW_softrays_soft_inst_buf] = instView_;
            b.views[VIEW_softrays_soft_field_buf] = fieldView_;
            b.views[VIEW_softrays_soft_cache_buf] = cacheView_;
            b.views[VIEW_softrays_soft_light_buf] = lightView_;
            b.views[VIEW_softrays_soft_list_buf] = listView_;
            b.views[VIEW_softrays_soft_next_buf] = nextView_;
            // With no sky the slot still needs a float image; the shader does not read it then.
            const bool sky = ambient && ambient->sky && ambient->atlas.id != 0;
            b.views[VIEW_softrays_soft_sky_tex] = sky ? ambient->atlas : noSky;
            b.samplers[SMP_softrays_soft_smp] = gpu_->sampler(SamplerKind::Nearest);
            list.begin_compute_pass("softrays-light");
            list.set_pipeline(pipeline);
            list.set_bindings(b);
            list.set_uniforms(UB_softrays_soft_params, gpu::Range{&params, sizeof(params)});
            list.dispatch(8, int(listed), 1);
            list.end_pass();
            for (std::size_t i = 0; i < listed; ++i) {
                gpu::BufferCopy c;
                c.src = next_;
                c.dst = cache_;
                c.srcOffset = c.dstOffset = std::size_t(lightList_[i].slot) * kCachePageBytes;
                c.size = kCachePageBytes;
                list.copy_buffer_to_buffer(c);
            }
            gpu_->note_work();
            ++*drawCalls;
        };
        graph.add_pass(std::move(pass));
    }

    const bool probes = f.gather > 0 && f.debug == 0;
    int across = 0, down = 0, rays = 0;
    softrays_soft_probe_params_t p{};
    if (probes) {
        // A probe for each tile: fewer probes at the low quality, more rays of each at the high one.
        const int tile = f.gather == 1 ? 24 : 16;
        across = (f.width + tile - 1) / tile;
        down = (f.height + tile - 1) / tile;
        rays = f.gather >= 3 ? 16 : 8;
        if (!make_probe_shaders(gpu) || !make_probes(img->probes, across, down, rays, f.width, f.height)) {
            if (!warned_)
                FA_WARN("render",
                        "globalIllumination gather: no probes of {}x{} could be made; from the next frame the "
                        "technique below it is drawn (\"screen\", else the probes of the scene)",
                        across, down);
            warned_ = true;
            gatherFailed_ = true;
            return false;
        }
        ProbeSet& set = img->probes;
        const bool before = set.filled && set.frame + 2 >= f.frame && set.sceneKey == f.denoise.sceneKey &&
                            set.originShifts == f.denoise.originShifts;
        const bool moved =
            std::memcmp(&set.view, &f.view, sizeof(Mat4)) != 0 || set.cam[0] != u.cam[0] || set.cam[1] != u.cam[1];
        // How much of its memory the light keeps, until the lit points rest again: little after a big change (a light on or
        // off, a jump of the sky), a middle one after something moved, most of it after a colour or an intensity varied.
        const bool big = !before || clip_->big_change() || (set.sky != skyShown_ && skyBig_);
        const bool slid = clip_->moved();
        const bool drift = clip_->lights_changed() || clip_->surfaces_changed() || set.sky != skyShown_;
        const bool busy = clip_->counts().unsettled > 0;
        const auto keep = [busy](bool now, int& left, int& held) {
            if (now) {
                left = kLightHold;
                held = 0;
            } else if (left > 0) {
                left = busy && ++held < kLightHoldMost ? kLightHold : left - 1;
            }
        };
        keep(big, set.hold, set.held);
        keep(slid, set.slide, set.slid);
        keep(drift, set.vary, set.varied);
        const bool changed = big || slid || drift || moved || busy || set.hold > 0 || set.slide > 0 || set.vary > 0;
        set.settling = changed ? kProbeSettle : std::max(set.settling - 1, 0);
        // How many frames a value may remember: of one direction of a probe, and of the resolve's blocks.
        const float probeCap = set.hold > 0    ? 2.0f
                               : set.slide > 0 ? 6.0f
                               : set.vary > 0  ? 10.0f
                               : f.gather == 1 ? 12.0f
                                               : 10.0f;
        const float blockCap = set.hold > 0 ? 4.0f : set.slide > 0 ? 10.0f : set.vary > 0 ? 24.0f : 32.0f;
        p.grid[0] = float(across);
        p.grid[1] = float(down);
        p.grid[2] = float(tile);
        p.grid[3] = float(rays);
        p.probe[0] = float(f.frame % 65536);
        p.probe[1] = f.gather >= 2 ? 1.0f : 0.0f;
        p.probe[2] = before ? 1.0f : 0.0f;
        p.probe[3] = probeCap;  // fewer rays, a longer history
        float* prevRows[3] = {p.prev0, p.prev1, p.prev2};
        for (int r = 0; r < 3; ++r)
            for (int c = 0; c < 4; ++c) prevRows[r][c] = set.view.at(c, r);
        std::memcpy(p.prev_cam, set.cam, sizeof(p.prev_cam));
        p.output_[0] = f.raw ? 1.0f : 0.0f;
        p.output_[1] = before && !set.raw ? 1.0f : 0.0f;  // the past blocks are there to read
        p.output_[2] = blockCap;
        set.raw = f.raw;
        set.view = f.view;
        set.cam[0] = u.cam[0];
        set.cam[1] = u.cam[1];
        set.cam[2] = u.lean[0];
        set.cam[3] = u.lean[1];
        set.frame = f.frame;
        set.sceneKey = f.denoise.sceneKey;
        set.originShifts = f.denoise.originShifts;
        set.sky = skyShown_;
        set.filled = true;
    } else {
        destroy(img->probes);
    }

    TransientDesc imp;
    imp.width = f.width;
    imp.height = f.height;
    imp.format = TargetFormat{kImageFormat, gpu::PixelFormat::None, 1};
    imp.label = prefix + "soft-light";
    const ResourceId noisy = graph.import_target(imp.label, std::uint64_t(img->image.id), imp);
    if (probes) {
        ProbeSet& set = img->probes;
        const int now = 1 - set.last;
        set.last = now;
        GraphPass pass;
        pass.name = prefix + "soft-probes";
        pass.reads = f.reads;
        pass.reads.push_back(f.prepass.res);
        pass.writes = {noisy};
        if (lights) pass.after = {prefix + "soft-update"};
        const gpu::View storage = img->storage, meta = set.metaView[now], prevMeta = set.metaView[1 - now],
                        atlas = set.atlasView[now], prevAtlas = set.atlasView[1 - now], ray = set.rayView,
                        sh = set.shView, past = set.pastView[now], prevPast = set.pastView[1 - now];
        const PrepassRef prepass = f.prepass;
        const int w = f.width, h = f.height, block = f.raw ? 1 : 2;
        const int slots = across * down * 2;
        pass.execute = [this, u, p, ambient, prepare, storage, meta, prevMeta, atlas, prevAtlas, ray, sh, past,
                        prevPast, prepass, w, h, block, across, down, rays, slots, drawCalls](const PassContext& pc) {
            const Target* pre = prepass.target(pc);
            if (!pre) return;
            if (prepare) prepare();
            softrays_soft_params_t params = u;
            set_ambient(params, ambient);
            gpu::CommandList& list = gpu_->commands();
            const bool sky = ambient && ambient->sky && ambient->atlas.id != 0;
            const gpu::View skyView = sky ? ambient->atlas : pre->texView;
            const auto run = [&](const char* name, gpu::Shader shader, const gpu::Bindings& b, bool world, int x,
                                 int y) {
                list.begin_compute_pass(name);
                list.set_pipeline(gpu_->compute_pipeline(shader));
                list.set_bindings(b);
                if (world) list.set_uniforms(UB_softrays_soft_params, gpu::Range{&params, sizeof(params)});
                list.set_uniforms(UB_softrays_soft_probe_params, gpu::Range{&p, sizeof(p)});
                list.dispatch(x, y, 1);
                list.end_pass();
                ++*drawCalls;
            };
            // A dispatch has at most 65535 groups a side: long lists go in rows of 1024.
            const auto in_rows = [&](const char* name, gpu::Shader shader, const gpu::Bindings& b, bool world,
                                     int groups) {
                run(name, shader, b, world, std::min(groups, 1024), (groups + 1023) / 1024);
            };
            const gpu::Sampler nearest = gpu_->sampler(SamplerKind::Nearest);
            {
                gpu::Bindings b;
                b.views[VIEW_softrays_soft_meta_out_buf] = meta;
                b.views[VIEW_softrays_soft_prev_meta_buf] = prevMeta;
                b.views[VIEW_softrays_soft_pre_tex] = pre->texView;
                b.samplers[SMP_softrays_soft_smp] = nearest;
                run("softrays-place", placeShader_, b, true, (across + 7) / 8, (down + 7) / 8);
            }
            {
                gpu::Bindings b;
                b.views[VIEW_softrays_soft_table_buf] = tableView_;
                b.views[VIEW_softrays_soft_pool_buf] = poolView_;
                b.views[VIEW_softrays_soft_inst_buf] = instView_;
                b.views[VIEW_softrays_soft_field_buf] = fieldView_;
                b.views[VIEW_softrays_soft_cache_buf] = cacheView_;
                b.views[VIEW_softrays_soft_meta_buf] = meta;
                b.views[VIEW_softrays_soft_prev_atlas_buf] = prevAtlas;
                b.views[VIEW_softrays_soft_ray_out_buf] = ray;
                b.views[VIEW_softrays_soft_pre_tex] = pre->texView;
                b.views[VIEW_softrays_soft_sky_tex] = skyView;
                b.samplers[SMP_softrays_soft_smp] = nearest;
                in_rows("softrays-trace", traceShader_, b, true, (slots * rays + 63) / 64);
            }
            {
                gpu::Bindings b;
                b.views[VIEW_softrays_soft_meta_buf] = meta;
                b.views[VIEW_softrays_soft_prev_atlas_buf] = prevAtlas;
                b.views[VIEW_softrays_soft_ray_buf] = ray;
                b.views[VIEW_softrays_soft_atlas_out_buf] = atlas;
                in_rows("softrays-update", updateShader_, b, false, slots);
            }
            {
                gpu::Bindings b;
                b.views[VIEW_softrays_soft_meta_buf] = meta;
                b.views[VIEW_softrays_soft_atlas_buf] = atlas;
                b.views[VIEW_softrays_soft_sh_out_buf] = sh;
                run("softrays-project", projectShader_, b, false, (slots + 63) / 64, 1);
            }
            {
                gpu::Bindings b;
                b.views[VIEW_softrays_soft_meta_buf] = meta;
                b.views[VIEW_softrays_soft_sh_buf] = sh;
                b.views[VIEW_softrays_soft_prev_past_buf] = prevPast;
                b.views[VIEW_softrays_soft_past_out_buf] = past;
                b.views[VIEW_softrays_soft_out_img] = storage;
                b.views[VIEW_softrays_soft_pre_tex] = pre->texView;
                b.views[VIEW_softrays_soft_sky_tex] = skyView;
                b.samplers[SMP_softrays_soft_smp] = nearest;
                run("softrays-resolve", resolveShader_, b, true, ((w + block - 1) / block + 7) / 8,
                    ((h + block - 1) / block + 7) / 8);
            }
            gpu_->note_work();
        };
        graph.add_pass(std::move(pass));
    } else {
        GraphPass pass;
        pass.name = prefix + "soft-gather";
        pass.reads = f.reads;
        pass.reads.push_back(f.prepass.res);
        pass.writes = {noisy};
        if (lights) pass.after = {prefix + "soft-update"};
        const gpu::View storage = img->storage;
        const PrepassRef prepass = f.prepass;
        const int w = f.width, h = f.height, each = f.debug != 0 ? 1 : f.fine ? 2 : 4;
        pass.execute = [this, u, ambient, prepare, storage, prepass, w, h, each, drawCalls](const PassContext& pc) {
            const Target* pre = prepass.target(pc);
            if (!pre) return;
            if (prepare) prepare();
            softrays_soft_params_t params = u;
            set_ambient(params, ambient);
            gpu::CommandList& list = gpu_->commands();
            gpu::Bindings b;
            b.views[VIEW_softrays_soft_table_buf] = tableView_;
            b.views[VIEW_softrays_soft_pool_buf] = poolView_;
            b.views[VIEW_softrays_soft_inst_buf] = instView_;
            b.views[VIEW_softrays_soft_field_buf] = fieldView_;
            b.views[VIEW_softrays_soft_cache_buf] = cacheView_;
            b.views[VIEW_softrays_soft_out_img] = storage;
            b.views[VIEW_softrays_soft_pre_tex] = pre->texView;
            const bool sky = ambient && ambient->sky && ambient->atlas.id != 0;
            b.views[VIEW_softrays_soft_sky_tex] = sky ? ambient->atlas : pre->texView;
            b.samplers[SMP_softrays_soft_smp] = gpu_->sampler(SamplerKind::Nearest);
            list.begin_compute_pass("softrays-gather");
            list.set_pipeline(gpu_->compute_pipeline(gatherShader_));
            list.set_bindings(b);
            list.set_uniforms(UB_softrays_soft_params, gpu::Range{&params, sizeof(params)});
            const int cellsX = (w + each - 1) / each, cellsY = (h + each - 1) / each;
            list.dispatch((cellsX + 7) / 8, (cellsY + 7) / 8, 1);
            list.end_pass();
            gpu_->note_work();
            ++*drawCalls;
        };
        graph.add_pass(std::move(pass));
    }

    out->ambient = f.ambient;
    out->prepass = f.prepass;
    out->albedo = f.albedo;
    out->material = f.material;
    for (int c = 0; c < 4; ++c) {
        out->to_world[0][c] = u.to_world0[c];
        out->to_world[1][c] = u.to_world1[c];
        out->to_world[2][c] = u.to_world2[c];
        out->cam[c] = u.cam[c];
        out->lean[c] = u.lean[c];
    }
    out->width = f.width;
    out->height = f.height;
    out->debug = f.debug;
    out->blocks = probes && !f.raw;
    out->glossy = probes && f.glossy;
    std::memcpy(out->skyTop, f.skyTop, sizeof(out->skyTop));
    std::memcpy(out->skyHorizon, f.skyHorizon, sizeof(out->skyHorizon));
    // The resolve of the probes averages over frames by itself (`soft_pasts`): the denoiser of M79 is not run on them.
    if (f.debug != 0 || probes) {
        out->signal = noisy;
        out->view = img->texture;
        out->valid = true;
        return true;
    }
    DenoiseSignal signal;
    signal.kind = DenoiseKind::Diffuse;
    signal.id = kSignalId;
    signal.name = "softrays";
    signal.halfRes = true;
    DenoiseInputs in;
    in.noisy.res = noisy;
    in.noisy.view = img->texture;
    in.prepass.res = f.prepass.res;
    in.prepass.targets = f.prepass.targets;
    if (f.velocity.valid()) {
        in.velocity.res = f.velocity.res;
        in.velocity.targets = f.velocity.targets;
    }
    in.width = f.width;
    in.height = f.height;
    const DenoiseOutput denoised = denoiser.add_passes(graph, targets, gpu, f.denoise, signal, in, drawCalls, job);
    out->transient = denoised.valid;
    out->signal = denoised.valid ? denoised.res : noisy;  // without the denoiser the grain stays, the light is right
    out->view = img->texture;
    out->valid = true;
    return true;
}

void SoftRays::draw_apply(gpu::CommandList& list, Gpu& gpu, const SoftApply& apply, const PassContext& pc,
                          const TransientTargets& targets, const TargetFormat& format, int* drawCalls) {
    if (!feature_on(player_features(), Feature::Lighting3D)) return;
    if (!apply.valid || state_ <= 0) return;
    gpu::Device& dev = gpu.device();
    gpu::View signal = apply.view;
    if (apply.transient) {
        const Target* t = targets.get(pc.handle(apply.signal));
        if (!t) return;
        signal = t->texView;
    }
    const Target* pre = apply.prepass.target(pc);
    const Target* albedo = apply.albedo.target(pc);
    const Target* material = apply.material.target(pc);
    if (!pre || (apply.debug == 0 && (!albedo || !material))) return;

    softrays_soft_apply_params_t u{};
    softrays_soft_params_t ambient{};
    set_ambient(ambient, apply.ambient);
    std::memcpy(u.ambient, ambient.ambient, sizeof(u.ambient));
    std::memcpy(u.sky, ambient.sky, sizeof(u.sky));
    std::memcpy(u.flash, ambient.flash, sizeof(u.flash));
    std::memcpy(u.fog, ambient.fog, sizeof(u.fog));
    std::memcpy(u.cam, apply.cam, sizeof(u.cam));
    std::memcpy(u.lean, apply.lean, sizeof(u.lean));
    std::memcpy(u.to_world0, apply.to_world[0], sizeof(u.to_world0));
    std::memcpy(u.to_world1, apply.to_world[1], sizeof(u.to_world1));
    std::memcpy(u.to_world2, apply.to_world[2], sizeof(u.to_world2));
    u.size[0] = float(apply.width);
    u.size[1] = float(apply.height);
    u.misc[0] = apply.blocks ? 1.0f : 0.0f;
    u.misc[1] = float(apply.debug);
    u.misc[2] = 1.0f;
    u.trace[1] = apply.glossy ? 1.0f : 0.0f;
    std::memcpy(u.gloss_top, apply.skyTop, sizeof(apply.skyTop));
    std::memcpy(u.gloss_horizon, apply.skyHorizon, sizeof(apply.skyHorizon));
    u.gloss_top[3] = ambient.ambient[3];  // a skybox: its smoothed light stands for it
    const softrays_soft_vs_params_t vs{{gpu.is_gl() ? 1.0f : 0.0f, 0.0f, 0.0f, 0.0f}};
    const bool sky = apply.ambient && apply.ambient->sky && apply.ambient->atlas.id != 0;
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_softrays_soft_apply_pre_tex] = pre->texView;
    b.views[VIEW_softrays_soft_signal_tex] = signal;
    b.views[VIEW_softrays_soft_alb_tex] = albedo ? albedo->texView : pre->texView;
    b.views[VIEW_softrays_soft_mat_tex] = material ? material->texView : pre->texView;
    // The fallback must be a picture that filters too (the atlas is read with a bilinear sampler): the light's image.
    b.views[VIEW_softrays_soft_apply_sky_tex] = sky ? apply.ambient->atlas : apply.view;
    b.samplers[SMP_softrays_soft_apply_smp] = gpu.sampler(SamplerKind::Nearest);
    b.samplers[SMP_softrays_soft_apply_lin_smp] = gpu.sampler(SamplerKind::LinearClamp);
    // A float target takes the signed change in one draw; a normalised one cannot blend a negative source.
    const bool isSigned = format.color == gpu::PixelFormat::Rgba16F || format.color == gpu::PixelFormat::Rgba32F;
    const int draws = apply.debug != 0 || isSigned ? 1 : 2;
    for (int i = 0; i < draws; ++i) {
        const int kind = apply.debug != 0 ? 2 : i;
        u.misc[3] = isSigned ? 0.0f : (i == 0 ? 1.0f : -1.0f);
        gpu::Pipeline pipeline{};
        for (const ApplyPipeline& p : pipelines_)
            if (p.kind == kind && p.format == format) pipeline = p.pipeline;
        if (!pipeline.id) {
            gpu::PipelineDesc d{};
            d.shader = applyShader_;
            d.layout.attrs[0].format = gpu::VertexFormat::Float2;
            d.depth.compare = gpu::CompareFunc::Always;
            d.depth.writeEnabled = false;
            d.depth.pixelFormat = format.depth;
            d.colors[0].pixelFormat = format.color;
            d.colors[0].blend.enabled = kind != 2;
            d.colors[0].blend.srcFactorRgb = gpu::BlendFactor::One;
            d.colors[0].blend.dstFactorRgb = gpu::BlendFactor::One;
            d.colors[0].blend.opRgb = kind == 1 ? gpu::BlendOp::ReverseSubtract : gpu::BlendOp::Add;
            d.colors[0].blend.srcFactorAlpha = gpu::BlendFactor::Zero;  // the picture's alpha stays
            d.colors[0].blend.dstFactorAlpha = gpu::BlendFactor::One;
            d.sampleCount = format.samples;
            d.faceWinding = gpu::FaceWinding::Ccw;
            d.label = "softrays-apply";
            pipeline = dev.make_pipeline(d);
            if (dev.state(pipeline) != gpu::ResourceState::Valid)
                FA_ERROR("render", "failed to create pipeline 'softrays-apply'");
            pipelines_.push_back({format, kind, pipeline});
        }
        list.set_pipeline(pipeline);
        list.set_bindings(b);
        list.set_uniforms(UB_softrays_soft_vs_params, gpu::Range{&vs, sizeof(vs)});
        list.set_uniforms(UB_softrays_soft_apply_params, gpu::Range{&u, sizeof(u)});
        list.draw(0, 3, 1);
        ++*drawCalls;
    }
}

void SoftRays::sweep(std::uint64_t frame) {
    if (!feature_on(player_features(), Feature::Lighting3D)) return;
    std::erase_if(images_, [this, frame](CamImage& c) {
        if (c.used + 2 >= frame) return false;
        destroy(c);
        return true;
    });
}

void SoftRays::release() {
    // A build in flight is waited for, so no job writes into a project's cache after this returns.
    for (auto& [mesh, f] : fields_)
        if (f.build) f.build->cancel = true;
    for (const auto& build : orphans_) build->cancel = true;
    for (auto& [mesh, f] : fields_)
        if (f.build) (void)jobs::wait(f.build->handle);
    for (const auto& build : orphans_) (void)jobs::wait(build->handle);
    orphans_.clear();
    fields_.clear();
    resolved_ = {};
    loading_ = 0;
    finish_ = false;
    skyKey_ = 0;
    terrains_ = {};
    sunless_ = {};
    copies_ = {};
    packedLights_ = {};
    fieldUpload_ = {};
    fieldUsed_ = 0;
    fieldsFull_ = false;
    fieldsBuilding_ = fieldsLeft_ = 0;
    clip_.reset();
    replay_ = {};
    samplers_ = {};
    lightList_ = {};
    lightPages_ = 0;
    bytes_ = {};
    worldFrame_ = ~std::uint64_t(0);
    pendingUpload_ = false;
    everything_ = true;
    if (!device_) return;
    for (CamImage& c : images_) destroy(c);
    images_.clear();
    if (probeState_ != 0) {
        for (gpu::Shader* s : {&placeShader_, &traceShader_, &updateShader_, &projectShader_, &resolveShader_}) {
            device_->destroy_shader(*s);
            *s = {};
        }
        probeState_ = 0;
    }
    for (const ApplyPipeline& p : pipelines_) device_->destroy_pipeline(p.pipeline);
    pipelines_.clear();
    for (gpu::View* v :
         {&tableView_, &poolView_, &instView_, &lightView_, &fieldView_, &cacheView_, &nextView_, &listView_}) {
        if (v->id) device_->destroy_view(*v);
        *v = {};
    }
    for (gpu::Buffer* b : {&table_, &pool_, &inst_, &lights_, &field_, &cache_, &next_, &list_, &staging_}) {
        if (b->id) device_->destroy_buffer(*b);
        *b = {};
    }
    if (state_ != 0) {
        for (gpu::Shader* s : {&lightShader_, &gatherShader_, &applyShader_}) {
            device_->destroy_shader(*s);
            *s = {};
        }
        state_ = 0;
    }
    device_ = nullptr;
    gpu_ = nullptr;
}

SoftStats SoftRays::stats() const {
    SoftStats s;
    s.on = table_.id != 0;
    if (!s.on) return s;
    const soft::Counts c = clip_->counts();
    s.instances = c.instances;
    s.pages = c.pages;
    s.updated = c.updated;
    s.pending = c.pending;
    s.dropped = c.dropped;
    s.instancesLost = c.instancesLost;
    s.unsettled = c.unsettled;
    s.lightPages = lightPages_;
    for (const auto& [mesh, f] : fields_) s.fields += f.field ? 1 : 0;
    s.fieldsBuilding = fieldsBuilding_;
    s.fieldsLeft = fieldsLeft_;
    s.fieldBytes = std::uint64_t(fieldUsed_) * 4;
    s.gpuBytes = kTableBytes + kPoolBytes + kInstanceBytes + kLightBytes + std::uint64_t(kFieldWords) * 4 +
                 2 * kCacheBytes + kListBytes + kStagingBytes;
    for (const CamImage& img : images_) {
        s.gpuBytes += std::uint64_t(img.width) * std::uint64_t(img.height) * 8 + img.probes.bytes;
        s.unsettled += img.probes.settling > 0 ? 1 : 0;  // a view whose probes have not filled in yet
    }
    s.cpuBytes = clip_->bytes();
    for (const auto& [mesh, f] : fields_) s.cpuBytes += f.field ? f.field->bytes() : 0;
    return s;
}

}  // namespace fa::render
