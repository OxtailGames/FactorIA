// Face bones of a rig and the weights they take (rig_face.h).
#include "fa/scene/rig_face.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>

#include "fa/scene/skeleton.h"

namespace fa {

namespace {

float smooth_fade(float edge0, float edge1, float x) {  // 1 at or below edge0, 0 at or above edge1
    if (edge1 <= edge0) return x <= edge0 ? 1.0f : 0.0f;
    const float t = std::clamp((x - edge0) / (edge1 - edge0), 0.0f, 1.0f);
    return 1.0f - t * t * (3.0f - 2.0f * t);
}

RigBoneFit face_bone(const char* name, const char* role, const char* side, int parent, Vec3 head, Vec3 tail,
                     const std::vector<std::string>& parts) {
    RigBoneFit b;
    b.name = name;
    b.role = role;
    b.side = side;
    b.parent = parent >= 0 ? "head" : "";
    b.parentIndex = parent;
    b.head = head;
    b.tail = tail;
    b.leaf = true;
    b.headSource = RigSource::Override;
    b.tailSource = RigSource::Override;
    b.parts = parts;
    return b;
}

}  // namespace

int rig_add_face_bones(RigFit& fit, const ModelFace& face, std::vector<std::string>& warnings) {
    const ModelFaceLandmark* eyeL = face.find("eyeL");
    const ModelFaceLandmark* eyeR = face.find("eyeR");
    const ModelFaceLandmark* jaw = face.find("jaw");
    const ModelFaceLandmark* mouth = face.find("mouth");
    const int want = (eyeL ? 1 : 0) + (eyeR ? 1 : 0) + (jaw ? 1 : 0);
    if (want == 0) return 0;
    const int head = fit.find("head");
    if (head < 0) {
        warnings.push_back(
            "The model has face landmarks but the rig has no `head` bone, so the face bones (jaw, eye_l, eye_r) "
            "were not added. Use a template with a head (humanoid, quadruped, bird) or a generic rig with a "
            "bone named head.");
        return 0;
    }
    if (fit.bones.size() + std::size_t(want) > kRigMaxBones) {
        warnings.push_back(
            std::format("The face bones were not added: the rig has {} bones and the face needs {} more, "
                        "the most a generated rig may have is {}. Lower the spine, neck or tail options.",
                        fit.bones.size(), want, kRigMaxBones));
        return 0;
    }
    const std::pair<const char*, bool> wanted[] = {
        {"jaw", jaw != nullptr}, {"eye_l", eyeL != nullptr}, {"eye_r", eyeR != nullptr}};
    for (const auto& [name, needed] : wanted)
        if (needed && fit.find(name) >= 0) {
            warnings.push_back(std::string("The rig already has a bone named ") + name +
                               ", so the face bones were not added. Rename that bone or remove the face section.");
            return 0;
        }
    int added = 0;
    auto add = [&](RigBoneFit b) {
        fit.bones.push_back(std::move(b));
        fit.overrides += 2;  // head and tail both come from the document
        ++added;
    };
    if (jaw) {
        // the bone points from the hinge towards the mouth, or towards the front of the face
        const Vec3 tail = mouth ? mouth->at : jaw->at + face.forward * jaw->radius;
        add(face_bone("jaw", "jaw", "", head, jaw->at, tail, {}));
    }
    if (eyeL) add(face_bone("eye_l", "eye", "l", head, eyeL->at, eyeL->at + face.forward * eyeL->radius, {}));
    if (eyeR) add(face_bone("eye_r", "eye", "r", head, eyeR->at, eyeR->at + face.forward * eyeR->radius, {}));
    return added;
}

void rig_apply_face_weights(const RigFit& fit, const ModelFace& face, const MeshData& model, RigSkinResult& skin) {
    const std::size_t nv = model.vertex_count();
    RigWeights& w = skin.weights;
    if (w.vertex_count() != nv) return;  // not the weights of this model: leave them
    // the part each vertex is in (the part of the first triangle that uses it)
    std::vector<const std::string*> partOf(nv, nullptr);
    for (const MeshSubmesh& sm : model.submeshes) {
        const std::size_t end = std::min<std::size_t>(model.indices.size(), std::size_t(sm.start) + sm.count);
        for (std::size_t i = sm.start; i < end; ++i) {
            const std::uint32_t v = model.indices[i];
            if (v < nv && !partOf[v]) partOf[v] = &sm.part;
        }
    }
    struct Region {
        int bone;
        const ModelFaceLandmark* lm;
        bool isJaw;
    };
    std::vector<Region> regions;
    if (const ModelFaceLandmark* l = face.find("jaw"))
        if (int b = fit.find("jaw"); b >= 0) regions.push_back({b, l, true});
    if (const ModelFaceLandmark* l = face.find("eyeL"))
        if (int b = fit.find("eye_l"); b >= 0) regions.push_back({b, l, false});
    if (const ModelFaceLandmark* l = face.find("eyeR"))
        if (int b = fit.find("eye_r"); b >= 0) regions.push_back({b, l, false});
    if (regions.empty()) return;
    const ModelFaceLandmark* mouth = face.find("mouth");
    const float mouthLine = mouth ? dot(mouth->at, face.up) : 0.0f;
    const float mouthReach = mouth ? mouth->radius : 0.0f;

    const int headBone = fit.find("head");
    for (std::size_t v = 0; v < nv; ++v) {
        // the template's strongest bone of this vertex, before any face bone: a jaw without a part never takes the neck's
        const std::size_t at = v * w.stride;
        const int dominant = w.weights[at] > 0 ? int(w.joints[at]) : -1;
        const Vec3 p{model.positions[v * 3], model.positions[v * 3 + 1], model.positions[v * 3 + 2]};
        std::array<std::pair<std::uint16_t, float>, std::size_t(kSkinMaxInfluences) + 3> infl{};
        std::size_t n = 0;
        for (std::size_t k = 0; k < w.stride; ++k)
            if (w.weights[at + k] > 0) infl[n++] = {w.joints[at + k], w.weights[at + k]};
        bool touched = false;
        for (const Region& r : regions) {
            const ModelFaceLandmark& l = *r.lm;
            const float d = length(p - l.at);
            float a = 0;
            if (r.isJaw && !l.part && headBone >= 0 && dominant != headBone) continue;
            if (l.part) {
                if (partOf[v] && *partOf[v] == *l.part && d <= l.radius) a = 1.0f;  // the part is the region
            } else {
                a = smooth_fade(0.7f * l.radius, l.radius, d);
                if (r.isJaw && a > 0) {
                    const float below = mouth ? mouthLine - dot(p, face.up) : dot(l.at - p, face.up);
                    const float reach = mouth ? std::max(mouthReach, 1e-4f) : 0.25f * l.radius;
                    a *= 1.0f - smooth_fade(0.0f, reach, below);        // 0 at or above the line, 1 a reach below
                    const float behind = -dot(p - l.at, face.forward);  // distance behind the pivot
                    a *= smooth_fade(0.0f, 0.25f * l.radius, std::max(behind, 0.0f));
                }
            }
            if (a <= 0 || n == infl.size()) continue;  // `stride` template bones and at most 3 regions: never full
            for (std::size_t k = 0; k < n; ++k) infl[k].second *= 1.0f - a;
            infl[n++] = {std::uint16_t(r.bone), a};
            touched = true;
        }
        if (!touched) continue;
        // strongest first, ties by bone; an insertion sort over at most 11 entries (std::sort's own insertion pass makes
        // GCC's -Warray-bounds see a 16-entry reach into an array this small)
        for (std::size_t k = 1; k < n; ++k)
            for (std::size_t j = k; j > 0; --j) {
                const auto& x = infl[j];
                const auto& y = infl[j - 1];
                if (!(x.second > y.second || (x.second == y.second && x.first < y.first))) break;
                std::swap(infl[j], infl[j - 1]);
            }
        float sum = 0;
        const std::size_t keep = std::min<std::size_t>(n, w.stride);
        for (std::size_t k = 0; k < keep; ++k) sum += infl[k].second;
        for (std::size_t k = 0; k < w.stride; ++k) {
            const bool used = k < keep && sum > 0;
            w.joints[at + k] = used ? infl[k].first : std::uint16_t(0);
            w.weights[at + k] = used ? infl[k].second / sum : 0.0f;
        }
    }
    // who is the strongest of how many vertices, again for every bone
    RigSkinReport& rep = skin.report;
    std::vector<std::size_t> strongest(fit.bones.size(), 0);
    for (std::size_t v = 0; v < nv; ++v)
        if (w.weights[v * w.stride] > 0 && w.joints[v * w.stride] < strongest.size())
            ++strongest[w.joints[v * w.stride]];
    rep.boneVertices.clear();
    rep.idleBones.clear();
    for (std::size_t b = 0; b < fit.bones.size(); ++b) {
        rep.boneVertices.push_back({fit.bones[b].name, strongest[b]});
        if (!strongest[b]) rep.idleBones.push_back(fit.bones[b].name);
    }
}

}  // namespace fa
