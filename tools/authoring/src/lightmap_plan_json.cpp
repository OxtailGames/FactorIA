// A bake Plan as JSON and back (lightmap_bake_job.h): what the bake's helper process is given. The Plan is plain data (the World was already read), so
// the child needs nothing of the editor's memory: the same Plan gives the same bake. Floats are written as doubles, which a float converts to and
// from exactly, so the child sees the numbers the parent planned with.
#include <cctype>
#include <cmath>
#include <cstdint>
#include <string>

#include "fa/core/strings.h"
#include "fa/scene/lightmap_manifest.h"
#include "lightmap_bake_job.h"

namespace fa::lightmap_job {

namespace {

// A name the job may read through the project's file API: not absolute, no drive, no ".." segment ("mesh:3" and "cube" pass).
bool is_project_relative_name(const std::string& name) {
    if (name.empty()) return true;
    if (name[0] == '/' || name[0] == '\\') return false;
    if (name.size() >= 2 && name[1] == ':' && std::isalpha(static_cast<unsigned char>(name[0]))) return false;
    std::size_t start = 0;
    while (start <= name.size()) {
        std::size_t end = name.find_first_of("/\\", start);
        if (end == std::string::npos) end = name.size();
        if (name.compare(start, end - start, "..") == 0) return false;
        start = end + 1;
    }
    return true;
}

Json vec3_json(Vec3 v) { return Json::array({v.x, v.y, v.z}); }

struct Reader {
    std::string error;
    bool ok() const { return error.empty(); }
    void fail(const std::string& pointer, const std::string& what) {
        if (error.empty()) error = pointer + ": " + what;
    }
    const Json* member(const Json& o, const std::string& base, const char* key) {
        if (!o.is_object()) {
            fail(base, "must be an object.");
            return nullptr;
        }
        auto it = o.find(key);
        if (it == o.end()) {
            fail(base + "/" + key, "is missing.");
            return nullptr;
        }
        return &*it;
    }
    double number(const Json& o, const std::string& base, const char* key) {
        const Json* v = member(o, base, key);
        if (!v) return 0;
        if (!v->is_number()) {
            fail(base + "/" + key, "must be a number.");
            return 0;
        }
        const double d = v->get<double>();
        if (!std::isfinite(d)) fail(base + "/" + key, "must be finite.");
        return d;
    }
    float f(const Json& o, const std::string& base, const char* key) {
        const float v = float(number(o, base, key));
        if (!std::isfinite(v)) fail(base + "/" + key, "does not fit a float.");
        return std::isfinite(v) ? v : 0.0f;
    }
    int i(const Json& o, const std::string& base, const char* key) {
        const double d = number(o, base, key);
        if (std::fabs(d) > 2147483647.0 || d != std::floor(d)) {
            fail(base + "/" + key, "must be a whole number that fits 32 bits.");
            return 0;
        }
        return int(d);
    }
    std::uint64_t u64(const Json& o, const std::string& base, const char* key) {
        const Json* v = member(o, base, key);
        if (!v) return 0;
        if (!v->is_number_unsigned()) {
            fail(base + "/" + key, "must be a non-negative whole number.");
            return 0;
        }
        return v->get<std::uint64_t>();
    }
    bool b(const Json& o, const std::string& base, const char* key) {
        const Json* v = member(o, base, key);
        if (!v) return false;
        if (!v->is_boolean()) {
            fail(base + "/" + key, "must be true or false.");
            return false;
        }
        return v->get<bool>();
    }
    std::string s(const Json& o, const std::string& base, const char* key) {
        const Json* v = member(o, base, key);
        if (!v) return {};
        if (!v->is_string()) {
            fail(base + "/" + key, "must be a string.");
            return {};
        }
        return v->get<std::string>();
    }
    Vec3 v3(const Json& o, const std::string& base, const char* key) {
        const Json* v = member(o, base, key);
        if (!v) return {};
        if (!v->is_array() || v->size() != 3 || !(*v)[0].is_number() || !(*v)[1].is_number() || !(*v)[2].is_number()) {
            fail(base + "/" + key, "must be three numbers.");
            return {};
        }
        const Vec3 out{(*v)[0].get<float>(), (*v)[1].get<float>(), (*v)[2].get<float>()};
        if (!std::isfinite(out.x) || !std::isfinite(out.y) || !std::isfinite(out.z)) {
            fail(base + "/" + key, "must be finite numbers.");
            return {};
        }
        return out;
    }
    const Json* array(const Json& o, const std::string& base, const char* key) {
        const Json* v = member(o, base, key);
        if (v && !v->is_array()) {
            fail(base + "/" + key, "must be an array.");
            return nullptr;
        }
        return v;
    }
    // An enum stored as its number, checked against the last valid one.
    int en(const Json& o, const std::string& base, const char* key, int last) {
        const int v = i(o, base, key);
        if (ok() && (v < 0 || v > last))
            fail(base + "/" + key, "is not a known value (0.." + std::to_string(last) + ").");
        return v;
    }
};

Json settings_json(const BakeSettings& s) {
    return Json::object({{"samples", s.samples},
                         {"bounces", s.bounces},
                         {"shadowSamples", s.shadowSamples},
                         {"seed", s.seed},
                         {"dilatePasses", s.dilatePasses},
                         {"denoiseRadius", s.denoiseRadius},
                         {"denoiseSigma", s.denoiseSigma},
                         {"rayEpsilon", s.rayEpsilon},
                         {"shIncludeDirect", s.shIncludeDirect},
                         {"probeBackfaceTolerance", s.probeBackfaceTolerance},
                         {"maxAtlasSize", s.maxAtlasSize},
                         {"maxMemoryBytes", s.maxMemoryBytes},
                         {"maxRays", s.maxRays}});
}

BakeSettings settings_from(Reader& r, const Json& o, const std::string& base) {
    BakeSettings s;
    s.samples = r.i(o, base, "samples");
    s.bounces = r.i(o, base, "bounces");
    s.shadowSamples = r.i(o, base, "shadowSamples");
    s.seed = std::uint32_t(r.u64(o, base, "seed"));
    s.dilatePasses = r.i(o, base, "dilatePasses");
    s.denoiseRadius = r.i(o, base, "denoiseRadius");
    s.denoiseSigma = r.f(o, base, "denoiseSigma");
    s.rayEpsilon = r.f(o, base, "rayEpsilon");
    s.shIncludeDirect = r.b(o, base, "shIncludeDirect");
    s.probeBackfaceTolerance = r.f(o, base, "probeBackfaceTolerance");
    s.maxAtlasSize = r.i(o, base, "maxAtlasSize");
    s.maxMemoryBytes = r.u64(o, base, "maxMemoryBytes");
    s.maxRays = r.u64(o, base, "maxRays");
    return s;
}

Json light_json(const BakeLight& l) {
    return Json::object({{"kind", int(l.kind)},
                         {"mode", int(l.mode)},
                         {"color", vec3_json(l.color)},
                         {"intensity", l.intensity},
                         {"position", vec3_json(l.position)},
                         {"direction", vec3_json(l.direction)},
                         {"range", l.range},
                         {"falloff", int(l.falloff)},
                         {"spotAngleDeg", l.spotAngleDeg},
                         {"spotInnerDeg", l.spotInnerDeg},
                         {"softRadius", l.softRadius},
                         {"softAngleDeg", l.softAngleDeg},
                         {"width", l.width},
                         {"height", l.height},
                         {"up", vec3_json(l.up)}});
}

BakeLight light_from(Reader& r, const Json& o, const std::string& base) {
    BakeLight l;
    l.kind = BakeLightKind(r.en(o, base, "kind", int(BakeLightKind::Area)));
    l.mode = BakeLightMode(r.en(o, base, "mode", int(BakeLightMode::Realtime)));
    l.color = r.v3(o, base, "color");
    l.intensity = r.f(o, base, "intensity");
    l.position = r.v3(o, base, "position");
    l.direction = r.v3(o, base, "direction");
    l.range = r.f(o, base, "range");
    l.falloff = BakeFalloff(r.en(o, base, "falloff", int(BakeFalloff::InverseSquare)));
    l.spotAngleDeg = r.f(o, base, "spotAngleDeg");
    l.spotInnerDeg = r.f(o, base, "spotInnerDeg");
    l.softRadius = r.f(o, base, "softRadius");
    l.softAngleDeg = r.f(o, base, "softAngleDeg");
    l.width = r.f(o, base, "width");
    l.height = r.f(o, base, "height");
    l.up = r.v3(o, base, "up");
    return l;
}

Json sky_json(const BakeSky& s) {
    return Json::object({{"zenith", vec3_json(s.zenith)},
                         {"horizon", vec3_json(s.horizon)},
                         {"ground", vec3_json(s.ground)},
                         {"intensity", s.intensity}});
}

Json volume_json(const ProbeVolumeSpec& v) {
    Json hours = Json::array();
    for (float h : v.hours) hours.push_back(h);
    Json receivers = Json::array();
    for (const std::string& id : v.receivers) receivers.push_back(id);
    return Json::object({{"id", v.id},
                         {"minSpacing", v.placement.minSpacing},
                         {"maxSpacing", v.placement.maxSpacing},
                         {"density", v.placement.density},
                         {"fitScene", v.placement.fitReceivers},
                         {"boxMin", vec3_json(v.placement.boxMin)},
                         {"boxMax", vec3_json(v.placement.boxMax)},
                         {"bounce", v.bake.bounce},
                         {"backfaceTolerance", v.bake.backfaceTolerance},
                         {"maxDistance", v.bake.maxDistance},
                         {"skyOcclusion", v.bake.skySeparate},
                         {"intensity", v.intensity},
                         {"hours", hours},
                         {"receivers", receivers},
                         {"hash", v.hash}});
}

void volumes_from(Reader& r, const Json& j, Plan& plan) {
    if (const Json* vs = r.array(j, "", "volumes"); vs) {
        if (vs->size() > kMaxProbeVolumes) r.fail("/volumes", "lists more than 64 volumes.");
        for (std::size_t k = 0; k < vs->size() && r.ok(); ++k) {
            const Json& o = (*vs)[k];
            const std::string base = "/volumes/" + std::to_string(k);
            ProbeVolumeSpec v;
            v.id = r.s(o, base, "id");
            v.placement.minSpacing = r.f(o, base, "minSpacing");
            v.placement.maxSpacing = r.f(o, base, "maxSpacing");
            v.placement.density = r.f(o, base, "density");
            v.placement.fitReceivers = r.b(o, base, "fitScene");
            v.placement.boxMin = r.v3(o, base, "boxMin");
            v.placement.boxMax = r.v3(o, base, "boxMax");
            v.bake.bounce = r.f(o, base, "bounce");
            v.bake.backfaceTolerance = r.f(o, base, "backfaceTolerance");
            v.bake.maxDistance = r.f(o, base, "maxDistance");
            v.bake.skySeparate = r.b(o, base, "skyOcclusion");
            v.intensity = r.f(o, base, "intensity");
            v.hash = r.u64(o, base, "hash");
            if (const Json* hs = r.array(o, base, "hours"); hs) {
                if (hs->size() > kMaxProbeHours) r.fail(base + "/hours", "lists more than 12 hours.");
                for (std::size_t h = 0; h < hs->size() && r.ok(); ++h) {
                    const double hour = (*hs)[h].is_number() ? (*hs)[h].get<double>() : -1.0;
                    if (!(hour >= 0.0 && hour < 24.0))
                        r.fail(base + "/hours/" + std::to_string(h), "must be an hour from 0 to under 24.");
                    else
                        v.hours.push_back(float(hour));
                }
            }
            if (const Json* ids = r.array(o, base, "receivers"); ids)
                for (std::size_t i = 0; i < ids->size() && r.ok(); ++i) {
                    if (!(*ids)[i].is_string())
                        r.fail(base + "/receivers/" + std::to_string(i), "must be a string.");
                    else
                        v.receivers.push_back((*ids)[i].get<std::string>());
                }
            plan.volumes.push_back(std::move(v));
        }
    }
    if (const Json* hs = r.array(j, "", "hourScenes"); hs) {
        if (hs->size() > kMaxProbeHours * kMaxProbeVolumes) r.fail("/hourScenes", "lists too many hours.");
        for (std::size_t k = 0; k < hs->size() && r.ok(); ++k) {
            const Json& o = (*hs)[k];
            const std::string base = "/hourScenes/" + std::to_string(k);
            ProbeHourScene h;
            h.hour = r.f(o, base, "hour");
            if (const Json* ls = r.array(o, base, "lights"); ls)
                for (std::size_t i = 0; i < ls->size() && r.ok(); ++i)
                    h.lights.push_back(light_from(r, (*ls)[i], base + "/lights/" + std::to_string(i)));
            h.sky.zenith = r.v3(o, base, "zenith");
            h.sky.horizon = r.v3(o, base, "horizon");
            h.sky.ground = r.v3(o, base, "ground");
            h.sky.intensity = r.f(o, base, "intensity");
            plan.hourScenes.push_back(std::move(h));
        }
    }
    plan.linearColors = r.b(j, "", "linearColors");
    plan.cellSize = r.number(j, "", "cellSize");
    plan.cellOriginX = r.number(j, "", "cellOriginX");
    plan.cellOriginZ = r.number(j, "", "cellOriginZ");
    if (r.ok() && !(plan.cellSize >= 0.0)) r.fail("/cellSize", "must be 0 or more.");
}

}  // namespace

Json plan_to_json(const Plan& plan) {
    const Options& o = plan.options;
    Json meshes = Json::array();
    for (const PlanMesh& m : plan.meshes) {
        Json world = Json::array();
        for (float v : m.world.m) world.push_back(v);
        meshes.push_back(Json::object({{"id", m.id},
                                       {"mesh", m.mesh},
                                       {"world", world},
                                       {"albedo", vec3_json(m.albedo)},
                                       {"emissive", vec3_json(m.emissive)},
                                       {"castsShadow", m.castsShadow},
                                       {"receiver", m.receiver},
                                       {"texelsPerMeter", m.texelsPerMeter}}));
    }
    Json lights = Json::array();
    for (const BakeLight& l : plan.lights) lights.push_back(light_json(l));
    Json groups = Json::array();
    for (const ProbeGroup& g : plan.probes.groups)
        groups.push_back(Json::object({{"id", g.id},
                                       {"kind", int(g.kind)},
                                       {"first", g.first},
                                       {"count", g.count},
                                       {"nx", g.nx},
                                       {"ny", g.ny},
                                       {"nz", g.nz},
                                       {"spacing", g.spacing},
                                       {"origin", vec3_json(g.origin)}}));
    Json positions = Json::array();
    for (const Vec3& p : plan.probes.positions) positions.push_back(vec3_json(p));
    Json warnings = Json::array();
    for (const std::string& w : plan.warnings) warnings.push_back(w);
    Json volumes = Json::array();
    for (const ProbeVolumeSpec& v : plan.volumes) volumes.push_back(volume_json(v));
    Json hourScenes = Json::array();
    for (const ProbeHourScene& h : plan.hourScenes) {
        Json hourLights = Json::array();
        for (const BakeLight& l : h.lights) hourLights.push_back(light_json(l));
        Json entry = sky_json(h.sky);
        entry["hour"] = h.hour;
        entry["lights"] = hourLights;
        hourScenes.push_back(std::move(entry));
    }
    return Json::object({{"options", Json::object({{"texelsPerMeter", o.texelsPerMeter},
                                                   {"maxPageSize", o.maxPageSize},
                                                   {"sky", int(o.sky)},
                                                   {"device", int(o.device)},
                                                   {"exrPages", o.exrPages},
                                                   {"settings", settings_json(o.settings)}})},
                         {"scene", plan.scene},
                         {"manifestAbs", plan.manifestAbs},
                         {"manifestProject", plan.manifestProject},
                         {"meshes", meshes},
                         {"lights", lights},
                         {"probes", Json::object({{"groups", groups}, {"positions", positions}})},
                         {"sky", sky_json(plan.sky)},
                         {"volumes", volumes},
                         {"hourScenes", hourScenes},
                         {"linearColors", plan.linearColors},
                         {"cellSize", plan.cellSize},
                         {"cellOriginX", plan.cellOriginX},
                         {"cellOriginZ", plan.cellOriginZ},
                         {"environmentMap", plan.environmentMap},
                         {"environmentScale", plan.environmentScale},
                         {"environmentRotation", plan.environmentRotation},
                         {"settingsHash", plan.settingsHash},
                         {"warnings", warnings}});
}

Result<Plan> plan_from_json(const Json& j) {
    Reader r;
    Plan plan;
    if (!j.is_object()) return make_error("the bake plan must be a JSON object", "Pass what plan_to_json wrote.");
    if (const Json* o = r.member(j, "", "options"); o) {
        Options& op = plan.options;
        op.texelsPerMeter = r.number(*o, "/options", "texelsPerMeter");
        op.maxPageSize = r.i(*o, "/options", "maxPageSize");
        op.sky = SkyChoice(r.en(*o, "/options", "sky", int(SkyChoice::None)));
        op.device = DeviceChoice(r.en(*o, "/options", "device", int(DeviceChoice::Auto)));
        op.exrPages = r.b(*o, "/options", "exrPages");
        if (const Json* s = r.member(*o, "/options", "settings"); s)
            op.settings = settings_from(r, *s, "/options/settings");
    }
    plan.scene = r.s(j, "", "scene");
    plan.manifestAbs = r.s(j, "", "manifestAbs");
    plan.manifestProject = r.s(j, "", "manifestProject");
    if (const Json* ms = r.array(j, "", "meshes"); ms)
        for (std::size_t k = 0; k < ms->size() && r.ok(); ++k) {
            const Json& m = (*ms)[k];
            const std::string base = "/meshes/" + std::to_string(k);
            PlanMesh pm;
            pm.id = r.s(m, base, "id");
            pm.mesh = r.s(m, base, "mesh");
            if (const Json* w = r.array(m, base, "world"); w) {
                if (w->size() != 16) r.fail(base + "/world", "must be 16 numbers.");
                for (std::size_t c = 0; c < 16 && r.ok(); ++c) {
                    if (!(*w)[c].is_number())
                        r.fail(base + "/world/" + std::to_string(c), "must be a number.");
                    else if (!std::isfinite((*w)[c].get<float>()))
                        r.fail(base + "/world/" + std::to_string(c), "must be finite.");
                    else
                        pm.world.m[c] = (*w)[c].get<float>();
                }
            }
            pm.albedo = r.v3(m, base, "albedo");
            pm.emissive = r.v3(m, base, "emissive");
            pm.castsShadow = r.b(m, base, "castsShadow");
            pm.receiver = r.b(m, base, "receiver");
            pm.texelsPerMeter = r.number(m, base, "texelsPerMeter");
            plan.meshes.push_back(std::move(pm));
        }
    if (const Json* ls = r.array(j, "", "lights"); ls)
        for (std::size_t k = 0; k < ls->size() && r.ok(); ++k)
            plan.lights.push_back(light_from(r, (*ls)[k], "/lights/" + std::to_string(k)));
    if (const Json* p = r.member(j, "", "probes"); p) {
        if (const Json* gs = r.array(*p, "/probes", "groups"); gs)
            for (std::size_t k = 0; k < gs->size() && r.ok(); ++k) {
                const Json& g = (*gs)[k];
                const std::string base = "/probes/groups/" + std::to_string(k);
                ProbeGroup pg;
                pg.id = r.s(g, base, "id");
                pg.kind = ProbeGroupKind(r.en(g, base, "kind", int(ProbeGroupKind::Points)));
                pg.first = r.i(g, base, "first");
                pg.count = r.i(g, base, "count");
                pg.nx = r.i(g, base, "nx");
                pg.ny = r.i(g, base, "ny");
                pg.nz = r.i(g, base, "nz");
                pg.spacing = r.f(g, base, "spacing");
                pg.origin = r.v3(g, base, "origin");
                plan.probes.groups.push_back(std::move(pg));
            }
        if (const Json* ps = r.array(*p, "/probes", "positions"); ps)
            for (std::size_t k = 0; k < ps->size() && r.ok(); ++k) {
                const Json& v = (*ps)[k];
                if (!v.is_array() || v.size() != 3 || !v[0].is_number() || !v[1].is_number() || !v[2].is_number())
                    r.fail("/probes/positions/" + std::to_string(k), "must be three numbers.");
                else if (!std::isfinite(v[0].get<float>()) || !std::isfinite(v[1].get<float>()) ||
                         !std::isfinite(v[2].get<float>()))
                    r.fail("/probes/positions/" + std::to_string(k), "must be finite numbers.");
                else
                    plan.probes.positions.push_back({v[0].get<float>(), v[1].get<float>(), v[2].get<float>()});
            }
        if (r.ok()) {  // every group must lie inside the positions it indexes, and a grid must hold nx * ny * nz probes
            const std::int64_t total = std::int64_t(plan.probes.positions.size());
            for (std::size_t k = 0; k < plan.probes.groups.size() && r.ok(); ++k) {
                const ProbeGroup& g = plan.probes.groups[k];
                const std::string base = "/probes/groups/" + std::to_string(k);
                if (g.first < 0 || g.count < 0 || std::int64_t(g.first) + g.count > total)
                    r.fail(base, "indexes probes " + std::to_string(g.first) + ".." +
                                     std::to_string(std::int64_t(g.first) + g.count) + " but /probes/positions has " +
                                     std::to_string(total) + ": first and count must stay inside it.");
                else if (g.kind == ProbeGroupKind::Grid) {
                    if (g.nx < 1 || g.ny < 1 || g.nz < 1)
                        r.fail(base, "nx, ny and nz of a grid must be at least 1.");
                    else if (std::int64_t(g.nx) * g.ny * g.nz != std::int64_t(g.count))
                        r.fail(base + "/count", "is " + std::to_string(g.count) + " but nx * ny * nz is " +
                                                    std::to_string(std::int64_t(g.nx) * g.ny * g.nz) + ".");
                }
            }
        }
        plan.probes.build_bounds();
    }
    if (const Json* s = r.member(j, "", "sky"); s) {
        plan.sky.zenith = r.v3(*s, "/sky", "zenith");
        plan.sky.horizon = r.v3(*s, "/sky", "horizon");
        plan.sky.ground = r.v3(*s, "/sky", "ground");
        plan.sky.intensity = r.f(*s, "/sky", "intensity");
    }
    volumes_from(r, j, plan);
    plan.environmentMap = r.s(j, "", "environmentMap");
    plan.environmentScale = r.f(j, "", "environmentScale");
    plan.environmentRotation = r.f(j, "", "environmentRotation");
    plan.settingsHash = r.s(j, "", "settingsHash");
    if (const Json* ws = r.array(j, "", "warnings"); ws)
        for (std::size_t k = 0; k < ws->size() && r.ok(); ++k) {
            if (!(*ws)[k].is_string())
                r.fail("/warnings/" + std::to_string(k), "must be a string.");
            else
                plan.warnings.push_back((*ws)[k].get<std::string>());
        }
    if (r.ok()) {  // the ranges lightmap.bake_start holds its arguments to, and the names the job will read
        const Options& op = plan.options;
        if (!(op.texelsPerMeter >= 0.01 && op.texelsPerMeter <= 4096))
            r.fail("/options/texelsPerMeter", "is " + std::to_string(op.texelsPerMeter) + ", the range is 0.01..4096.");
        else if (op.maxPageSize < 16 || op.maxPageSize > kLightmapMaxPageSize)
            r.fail("/options/maxPageSize", "is " + std::to_string(op.maxPageSize) + ", the range is 16.." +
                                               std::to_string(kLightmapMaxPageSize) + ".");
        else if (auto st = check_bake_settings(op.settings); !st)
            r.fail("/options/settings", st.error().message + " (" + st.error().hint + ")");
        for (std::size_t k = 0; k < plan.meshes.size() && r.ok(); ++k)
            if (!(plan.meshes[k].texelsPerMeter >= 0 && plan.meshes[k].texelsPerMeter <= 1e6))
                r.fail("/meshes/" + std::to_string(k) + "/texelsPerMeter", "must be between 0 and 1e6.");
        if (r.ok() && !(plan.environmentScale >= 0)) r.fail("/environmentScale", "must be 0 or more.");
        if (r.ok() && !plan.environmentMap.empty() && !is_project_relative_name(plan.environmentMap))
            r.fail("/environmentMap",
                   "must be a path inside the project, relative to it (no leading slash, drive or '..').");
        for (std::size_t k = 0; k < plan.meshes.size() && r.ok(); ++k)
            if (!is_project_relative_name(plan.meshes[k].mesh))
                r.fail("/meshes/" + std::to_string(k) + "/mesh",
                       "must be a mesh name or a path inside the project (no leading slash, drive or '..').");
    }
    if (!r.ok()) return make_error("the bake plan is not valid: " + r.error, "Pass what plan_to_json wrote.");
    return plan;
}

}  // namespace fa::lightmap_job
