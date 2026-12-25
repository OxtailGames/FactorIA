#include "fa/scene/anim3d_gen.h"

#include "anim3d_gen_internal.h"

namespace fa::anim3d_gen_detail {

Anim3DClip build_clip(const Rig3D& rig, float duration, float fps, bool loop, const PoseFn& posing, bool quat) {
    Anim3DClip clip;
    clip.duration = duration;
    clip.loop = loop;
    clip.quat = quat;
    clip.templateName = rig.templateName;
    clip.rig = rig.skeleton->path;
    const int n = std::max(2, int(std::ceil(duration * fps - 1e-4f)));
    const std::size_t nodes = rig.skeleton->nodes.size();
    std::vector<std::vector<Vec3>> rot(nodes), tr(nodes);
    std::vector<std::vector<Quat>> quats(nodes);
    std::vector<float> times;
    for (int i = 0; i <= n; ++i) {
        const float u = float(i) / float(n);
        const float t = i == n ? duration : duration * u;
        times.push_back(t);
        Pose pose = rig.rest;
        posing(u, t, pose);
        for (int node : rig.bones) {
            const std::size_t k = std::size_t(node);
            Quat d = normalize(rig.rest.rotation[k].conjugate() * pose.rotation[k]);
            if (quat) {  // of q and -q, the one next to the key before, so linear keys take the short way
                const Quat p = quats[k].empty() ? Quat{} : quats[k].back();
                if (d.x * p.x + d.y * p.y + d.z * p.z + d.w * p.w < 0.0f) d = {-d.x, -d.y, -d.z, -d.w};
                quats[k].push_back(d);
            }
            rot[k].push_back(d.to_euler_deg());
            tr[k].push_back(pose.translation[k] - rig.rest.translation[k]);
        }
    }
    for (int node : rig.bones) {
        const std::size_t k = std::size_t(node);
        const std::string& name = rig.skeleton->nodes[k].name;
        float dev = 0.0f, tdev = 0.0f;
        for (const Vec3& e : rot[k]) dev = std::max({dev, std::fabs(e.x), std::fabs(e.y), std::fabs(e.z)});
        for (const Vec3& v : tr[k]) tdev = std::max({tdev, std::fabs(v.x), std::fabs(v.y), std::fabs(v.z)});
        if (dev > 1e-3f && quat) {
            Anim3DTrack track;
            track.bone = name;
            track.channel = Anim3DChannel::Rotation;
            for (std::size_t i = 0; i < quats[k].size(); ++i) {
                ClipKey key;
                key.t = times[i];
                key.value = {quats[k][i].x, quats[k][i].y, quats[k][i].z, quats[k][i].w};
                track.keys.push_back(key);
            }
            clip.tracks.push_back(std::move(track));
        } else if (dev > 1e-3f) {
            Anim3DTrack track;
            track.bone = name;
            track.channel = Anim3DChannel::Rotation;
            Vec3 prev{};
            for (std::size_t i = 0; i < rot[k].size(); ++i) {
                Vec3 e = rot[k][i];
                if (i >
                    0) {  // keep each angle within 180 degrees of the previous key, so linear keys take the short way
                    auto wrap = [](float v, float p) {
                        while (v - p > 180.0f) v -= 360.0f;
                        while (v - p < -180.0f) v += 360.0f;
                        return v;
                    };
                    // Near a pitch of 90 degrees (x, y, z) and (180 - x, y + 180, z + 180) are the same rotation: take the
                    // triple closer to the previous key, so linear keys do not swing through the other one.
                    const Vec3 same{wrap(e.x, prev.x), wrap(e.y, prev.y), wrap(e.z, prev.z)};
                    const Vec3 other{wrap(180.0f - e.x, prev.x), wrap(e.y + 180.0f, prev.y),
                                     wrap(e.z + 180.0f, prev.z)};
                    e = length_sq(other - prev) < length_sq(same - prev) ? other : same;
                }
                prev = e;
                ClipKey key;
                key.t = times[i];
                key.value = {e.x, e.y, e.z, 0.0f};
                track.keys.push_back(key);
            }
            clip.tracks.push_back(std::move(track));
        }
        if (tdev > 1e-6f) {
            Anim3DTrack track;
            track.bone = name;
            track.channel = Anim3DChannel::Translation;
            for (std::size_t i = 0; i < tr[k].size(); ++i) {
                ClipKey key;
                key.t = times[i];
                key.value = {tr[k][i].x, tr[k][i].y, tr[k][i].z, 0.0f};
                track.keys.push_back(key);
            }
            clip.tracks.push_back(std::move(track));
        }
    }
    return clip;
}

void set_euler(Pose& pose, int node, Vec3 e) { pose.rotation[std::size_t(node)] = Quat::from_euler_deg(e); }

void aim(const Rig3D& rig, Pose& pose, PoseFrame& frame, int node, Vec3 dir) {
    if (length_sq(rig.axis[std::size_t(node)]) < 0.5f) return;
    set_global_rotation(*rig.skeleton, pose, frame, node, rotation_between(rig.axis[std::size_t(node)], dir));
}

int first_of(const Rig3D& rig, const char* role, const std::string& side) {
    const auto c = rig.chain(role, side);
    return c.empty() ? -1 : c.front();
}

std::string generator_name(const std::string& kind) { return "anim3d.generate " + kind; }

Json catalog_param(const char* name, const char* doc, Json def, Json lo, Json hi) {
    Json j = Json::object();
    j["name"] = name;
    j["doc"] = doc;
    j["default"] = def;
    if (!lo.is_null()) j["min"] = lo;
    if (!hi.is_null()) j["max"] = hi;
    return j;
}

const std::vector<GenKind>& gen_kinds() {
    static const std::vector<GenKind> kinds = [] {
        std::vector<GenKind> v;
        append_kinds_core(v);
        append_kinds_actions_a(v);
        append_kinds_actions_b(v);
        append_kinds_getup(v);
        append_kinds_additive(v);
        return v;
    }();
    return kinds;
}

}  // namespace fa::anim3d_gen_detail

namespace fa {

using namespace anim3d_gen_detail;

const std::vector<std::string>& anim3d_generator_kinds() {
    static const std::vector<std::string> kinds = [] {
        std::vector<std::string> names;
        for (const GenKind& k : gen_kinds()) names.push_back(k.name);
        return names;
    }();
    return kinds;
}

Result<Anim3DClip> generate_anim3d(const Rig3D& rig, std::string_view kindView, const Json& params) {
    const std::string kind(kindView);
    const GenKind* found = nullptr;
    for (const GenKind& k : gen_kinds())
        if (k.name == kind) found = &k;
    if (!found)
        return make_error(std::format("unknown generator '{}'", kind), did_you_mean(kind, anim3d_generator_kinds()));
    if (!params.is_object())
        return make_error("generator parameters must be an object, got " + describe_json_value(params),
                          "Pass {} or {\"strideLength\": 1.2}.");
    if (std::string problem = rig_generator_problem(rig); !problem.empty())
        return make_error(std::format("{} cannot make a clip for this model: {}", generator_name(kind), problem),
                          "Bake the skeleton with rig.create / rig.bake (docs/RIGGING.md): its bones carry the roles "
                          "the generators look for.");
    return found->make(rig, params);
}

Json anim3d_generator_catalog() {
    Json common = Json::array();
    common.push_back(catalog_param("fps", "Keys per second of the clip.", 30, 4, 120));
    common.push_back(catalog_param("doc", "The clip's description; empty = a summary of the parameters.", ""));
    Json out = Json::array();
    for (const GenKind& k : gen_kinds()) {
        Json params = k.params;
        for (const Json& c : common) params.push_back(c);
        Json j = Json::object();
        j["kind"] = k.name;
        j["doc"] = k.doc;
        j["templates"] = k.templatesText;
        j["params"] = params;
        out.push_back(j);
    }
    return out;
}

}  // namespace fa
