// A MikuMikuDance model (.pmx, .pmd) -> a .glb at rest, its toon materials and a prefab (docs/assets/
// ASSETS_CHARACTERS.md, "MMD"). The file is left-handed and faces -Z: Z is mirrored (and each triangle turned over), so the
// character faces +Z with its left side on +X. Every node keeps only an offset from its parent, as a VRM does. What the
// engine has no runtime for (IK, appended transforms, bone morphs) is kept in the extras of the mesh node, in the file's
// own space, for the .vmd import to evaluate (assets_vmd.cpp).
#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_store.h"  // kMorphMaxTargets
#include "fa/scene/skeleton.h"    // kSkinMaxJoints
#include "mmd_import.h"
#include "mmd_names.h"
#include "vrm_import.h"  // tag_bones, rounded, unique_name

namespace fa::mmd {

namespace {

using assets_detail::ImportOutput;
using assets_detail::ImportRequest;
using assets_detail::OutFile;
using vrm_detail::rounded;
using vrm_detail::unique_name;

constexpr std::size_t kMaxReadmes = 20;

Json triple(Vec3 v) { return Json::array({rounded(v.x, 6), rounded(v.y, 6), rounded(v.z, 6)}); }

struct Converter {
    float scale = float(kDefaultScale);
    Vec3 point(Vec3 v) const { return {v.x * scale, v.y * scale, -v.z * scale}; }
    static Vec3 direction(Vec3 v) { return {v.x, v.y, -v.z}; }
};

// Up to four bones a vertex, their weights adding up to 1 (all 0 when the vertex has none).
struct Skinning {
    std::vector<std::array<int, 4>> bones;
    std::vector<std::array<float, 4>> weights;
};

Skinning skin_of(const Model& model) {
    Skinning s;
    s.bones.resize(model.vertices.size(), {-1, -1, -1, -1});
    s.weights.resize(model.vertices.size(), {0.0f, 0.0f, 0.0f, 0.0f});
    for (std::size_t i = 0; i < model.vertices.size(); ++i) {
        const Vertex& v = model.vertices[i];
        int used = 0;
        float sum = 0.0f;
        for (int k = 0; k < 4; ++k) {
            const int bone = v.bones[std::size_t(k)];
            const float w = v.weights[std::size_t(k)];
            if (bone < 0 || !(w > 0.0f)) continue;
            int at = 0;
            while (at < used && s.bones[i][std::size_t(at)] != bone) ++at;
            if (at == used) s.bones[i][std::size_t(used++)] = bone;
            s.weights[i][std::size_t(at)] += w;
            sum += w;
        }
        if (sum > 0.0f)
            for (float& w : s.weights[i]) w /= sum;
    }
    return s;
}

// The skin weight each bone holds, over all vertices.
std::vector<double> bone_weights(const Model& model, const Skinning& skinning) {
    std::vector<double> total(model.bones.size(), 0.0);
    for (std::size_t i = 0; i < skinning.bones.size(); ++i)
        for (std::size_t k = 0; k < 4; ++k)
            if (skinning.bones[i][k] >= 0) total[std::size_t(skinning.bones[i][k])] += skinning.weights[i][k];
    return total;
}

// The bones that are joints of the skin: those with weights and those the rig needs. Over the renderer's count, the
// bones with the least weight hand it to their parents.
std::vector<int> choose_joints(const Model& model, Skinning& skinning, const std::vector<double>& total,
                               const std::set<int>& needed, std::vector<std::string>& warnings) {
    const int bones = int(model.bones.size());
    std::vector<char> joint(model.bones.size(), 0);
    std::size_t count = 0;
    for (int b = 0; b < bones; ++b)
        if (total[std::size_t(b)] > 0.0 || needed.count(b)) {
            joint[std::size_t(b)] = 1;
            ++count;
        }
    if (count > std::size_t(kSkinMaxJoints)) {
        // The roots become joints, so that there is always one above to take the weight.
        for (const int root : roots_of(model, joint)) {
            count += joint[std::size_t(root)] ? 0u : 1u;
            joint[std::size_t(root)] = 1;
        }
        std::vector<std::pair<double, int>> spare;
        for (int b = 0; b < bones; ++b)
            if (joint[std::size_t(b)] && !needed.count(b) && model.bones[std::size_t(b)].parent >= 0)
                spare.push_back({total[std::size_t(b)], b});
        std::sort(spare.begin(), spare.end());
        std::size_t moved = 0;
        for (std::size_t k = 0; k < spare.size() && count > std::size_t(kSkinMaxJoints); ++k, --count, ++moved)
            joint[std::size_t(spare[k].second)] = 0;
        std::vector<int> to(model.bones.size(), -1);
        for (int b = 0; b < bones; ++b) {
            int p = b;
            while (p >= 0 && !joint[std::size_t(p)]) p = model.bones[std::size_t(p)].parent;
            to[std::size_t(b)] = p;
        }
        for (auto& v : skinning.bones)
            for (int& b : v)
                if (b >= 0) b = to[std::size_t(b)];
        if (moved)
            warnings.push_back(std::format("The model skins to more than {} bones: {} with the least weight handed it "
                                           "to their parents.",
                                           kSkinMaxJoints, moved));
    }
    std::vector<int> out;
    for (int b = 0; b < bones; ++b)
        if (joint[std::size_t(b)]) out.push_back(b);
    return out;
}

struct Offsets {
    std::map<int, Vec3> vertices;     // vertex -> offset in the file's space
    std::map<int, BoneOffset> bones;  // bone -> what a morph does to it
};

// A morph with the morphs it groups, each times its weight. `work` bounds the offsets added over the whole model.
bool flatten(const Model& model, int index, float weight, int depth, std::vector<char>& open, std::uint64_t& work,
             Offsets& out) {
    if (depth > 8 || open[std::size_t(index)]) return true;
    const Morph& m = model.morphs[std::size_t(index)];
    const std::uint64_t cost = m.vertices.size() + m.bones.size() + m.group.size() + 1;
    if (work < cost) return false;
    work -= cost;
    for (const VertexOffset& o : m.vertices) out.vertices[o.vertex] += o.offset * weight;
    for (const BoneOffset& o : m.bones) {
        BoneOffset& sum = out.bones[o.bone];
        sum.bone = o.bone;
        sum.translation += o.translation * weight;
        sum.rotation = normalize(sum.rotation * slerp(Quat{}, normalize(o.rotation), weight));
    }
    open[std::size_t(index)] = 1;
    bool fine = true;
    if (m.type == 0)
        for (const GroupEntry& e : m.group)
            fine = fine && flatten(model, e.morph, weight * e.weight, depth + 1, open, work, out);
    open[std::size_t(index)] = 0;
    return fine;
}

std::vector<std::string> read_me_files(const assets_detail::stdfs::path& folder) {
    std::vector<std::string> out;
    if (folder.empty()) return out;
    std::error_code ec;
    std::size_t entries = 0;
    for (assets_detail::stdfs::directory_iterator it(folder, ec), end; !ec && it != end && entries < 20000;
         it.increment(ec), ++entries)
        if (to_lower(fs::path_to_utf8(it->path().extension())) == ".txt" && it->is_regular_file(ec))
            out.push_back(fs::path_to_utf8(it->path().filename()));
    std::sort(out.begin(), out.end());
    if (out.size() > kMaxReadmes) out.resize(kMaxReadmes);
    return out;
}

// The data a motion is evaluated against, in the file's space.
Json rig_extras(const Model& model, const std::vector<std::string>& nodes, double scale) {
    Json bones = Json::array();
    for (std::size_t i = 0; i < model.bones.size(); ++i) {
        const Bone& b = model.bones[i];
        Json j = Json::object(
            {{"name", nodes[i]}, {"original", b.name}, {"position", triple(b.position)}, {"parent", b.parent}});
        if (b.layer) j["layer"] = b.layer;
        if (b.afterPhysics) j["afterPhysics"] = true;
        if (b.translatable) j["translatable"] = true;
        if (b.appendSource >= 0 && (b.appendRotate || b.appendTranslate))
            j["append"] = Json::object({{"source", b.appendSource},
                                        {"ratio", rounded(b.appendRatio, 6)},
                                        {"rotate", b.appendRotate},
                                        {"translate", b.appendTranslate},
                                        {"local", b.appendLocal}});
        if (b.ikTarget >= 0) {
            Json links = Json::array();
            for (const IkLink& l : b.links) {
                Json link = Json::object({{"bone", l.bone}});
                if (l.limited) {
                    link["min"] = triple(l.min);
                    link["max"] = triple(l.max);
                }
                links.push_back(std::move(link));
            }
            j["ik"] = Json::object({{"target", b.ikTarget},
                                    {"loops", b.ikLoops},
                                    {"limit", rounded(b.ikLimit, 6)},
                                    {"links", std::move(links)}});
        }
        bones.push_back(std::move(j));
    }
    return Json::object({{"version", 1}, {"scale", rounded(scale, 8)}, {"bones", std::move(bones)}});
}

}  // namespace

Result<ImportOutput> build_model(const Model& model, const ImportRequest& request) {
    const std::string file = fs::path_to_utf8(request.source.filename());
    const assets_detail::stdfs::path folder = request.source.parent_path();
    const std::size_t slash = request.dest.find_last_of('/');
    const std::string dir = slash == std::string::npos ? std::string() : request.dest.substr(0, slash + 1);
    std::string stem = request.dest.substr(dir.size());
    if (const std::size_t dot = stem.find_last_of('.'); dot != std::string::npos) stem.resize(dot);

    if (auto ok = check_scale(request.scale); !ok.ok()) return ok.error();
    const double scale = request.scaleGiven ? request.scale : kDefaultScale;
    Converter convert{float(scale)};
    std::vector<std::string> warnings = model.warnings;

    // Node names: a bone's node has the bone's index.
    std::map<std::string, int> used;
    std::vector<std::string> nodes;
    Json renamed = Json::object();
    for (std::size_t i = 0; i < model.bones.size(); ++i) {
        nodes.push_back(unique_name(cut_text(engine_bone_name(model.bones[i], i), 80), used));
        if (!model.bones[i].name.empty() && model.bones[i].name != nodes.back())
            renamed[nodes.back()] = model.bones[i].name;
    }
    const std::string meshNode = unique_name("Mesh", used);

    const std::map<std::string, int> humanoid = humanoid_bones(model);
    std::vector<Json> extras(model.bones.size());
    const bool eyes = humanoid.count("leftEye") || humanoid.count("rightEye");
    vrm_detail::tag_bones(humanoid, eyes, extras);

    GltfScene scene;
    scene.nodes.resize(model.bones.size() + 1);
    for (std::size_t i = 0; i < model.bones.size(); ++i) {
        const Bone& b = model.bones[i];
        GltfSceneNode& n = scene.nodes[i];
        n.name = nodes[i];
        n.parent = b.parent;
        n.translation = b.parent < 0
                            ? convert.point(b.position)
                            : convert.point(b.position) - convert.point(model.bones[std::size_t(b.parent)].position);
        n.extras = std::move(extras[i]);
    }

    Skinning skinning = skin_of(model);
    std::set<int> needed;
    for (const auto& [role, bone] : humanoid) needed.insert(bone);
    std::vector<Json> chainExtras(model.bones.size());
    const std::vector<double> weight = bone_weights(model, skinning);
    Physics physics = read_physics(model, nodes, needed, weight, float(scale), chainExtras);
    for (const int bone : physics.bones) {
        Json& e = scene.nodes[std::size_t(bone)].extras;
        if (!e.is_object()) e = Json::object();
        e.update(chainExtras[std::size_t(bone)]);
        needed.insert(bone);
    }
    warnings.insert(warnings.end(), physics.warnings.begin(), physics.warnings.end());
    const std::vector<int> joints = choose_joints(model, skinning, weight, needed, warnings);
    std::vector<int> slot(model.bones.size(), -1);
    for (std::size_t j = 0; j < joints.size(); ++j) slot[std::size_t(joints[j])] = int(j);

    // The mesh: every vertex once, a submesh per material.
    const std::size_t vertices = model.vertices.size();
    GltfSceneMesh mesh;
    mesh.name = clean_name(stem);
    MeshData& d = mesh.data;
    d.positions.reserve(vertices * 3);
    d.normals.reserve(vertices * 3);
    d.uvs.reserve(vertices * 2);
    d.hasUvs = true;
    std::size_t edgeScaled = 0;
    for (std::size_t i = 0; i < vertices; ++i) {
        const Vertex& v = model.vertices[i];
        const Vec3 p = convert.point(v.position);
        Vec3 n = Converter::direction(v.normal);
        n = length(n) > 1e-6f ? normalize(n) : Vec3{0.0f, 1.0f, 0.0f};
        d.positions.insert(d.positions.end(), {p.x, p.y, p.z});
        d.normals.insert(d.normals.end(), {n.x, n.y, n.z});
        d.uvs.insert(d.uvs.end(), {v.uv.x, v.uv.y});
        edgeScaled += std::abs(v.edge - 1.0f) > 0.01f ? 1u : 0u;
        for (std::size_t k = 0; k < 4 && !joints.empty(); ++k) {
            const int bone = skinning.bones[i][k];
            const int at = bone < 0 ? -1 : slot[std::size_t(bone)];
            mesh.joints.push_back(at < 0 ? 0u : std::uint32_t(at));
            mesh.weights.push_back(at < 0 ? 0.0f : skinning.weights[i][k]);
        }
    }

    auto look = read_look(model, folder, dir, stem, file, request.limits);
    if (!look.ok()) return look.error();
    std::uint32_t first = 0;
    for (std::size_t m = 0; m < model.materials.size(); ++m) {
        const std::uint32_t count = model.materials[m].indexCount;
        if (count == 0) continue;
        MeshSubmesh run;
        run.start = std::uint32_t(d.indices.size());
        run.count = count;
        d.submeshes.push_back(std::move(run));
        mesh.materials.push_back(int(m));
        for (std::uint32_t k = first; k + 2 < first + count; k += 3)
            d.indices.insert(d.indices.end(), {model.indices[k], model.indices[k + 2], model.indices[k + 1]});
        first += count;
    }
    if (d.indices.empty())
        return make_error(file + ": the model has no triangles that a material draws.", "Export the model again.");

    // Morphs: vertex and group morphs become targets, the named expressions first so that a cap keeps them.
    std::vector<int> order;
    for (std::size_t i = 0; i < model.morphs.size(); ++i) order.push_back(int(i));
    std::stable_partition(order.begin(), order.end(),
                          [&](int i) { return !known_morph_name(model.morphs[std::size_t(i)].name).empty(); });
    std::map<std::string, int> morphUsed;
    std::vector<std::string> morphNames;
    Json boneMorphs = Json::array(), morphList = Json::array();
    std::vector<char> open(model.morphs.size(), 0);
    std::uint64_t work = std::uint64_t(request.limits.maxVertices) * 16u;
    std::size_t skipped = 0, over = 0, uv = 0, material = 0, flip = 0, impulse = 0;
    std::uint64_t morphBytes = 0;
    for (const int i : order) {
        const Morph& m = model.morphs[std::size_t(i)];
        uv += m.type >= 3 && m.type <= 7 ? 1u : 0u;
        material += m.type == 8 ? 1u : 0u;
        flip += m.type == 9 ? 1u : 0u;
        impulse += m.type == 10 ? 1u : 0u;
        if (m.type > 2) continue;
        Offsets offsets;
        if (!flatten(model, i, 1.0f, 0, open, work, offsets)) {
            ++skipped;
            continue;
        }
        const std::string name = unique_name(cut_text(engine_morph_name(m, std::size_t(i)), 80), morphUsed);
        if (!offsets.bones.empty()) {
            Json list = Json::array();
            for (const auto& [bone, o] : offsets.bones)
                list.push_back(
                    Json::object({{"bone", bone},
                                  {"translation", triple(o.translation)},
                                  {"rotation", Json::array({rounded(o.rotation.x, 6), rounded(o.rotation.y, 6),
                                                            rounded(o.rotation.z, 6), rounded(o.rotation.w, 6)})}}));
            boneMorphs.push_back(Json::object({{"name", name}, {"original", m.name}, {"bones", std::move(list)}}));
        }
        if (offsets.vertices.empty()) continue;
        if (mesh.morphs.targets.size() >= std::size_t(kMorphMaxTargets)) {
            ++over;
            continue;
        }
        morphBytes += std::uint64_t(vertices) * 3u * sizeof(float);
        if (auto ok = check_import_limit(request.limits, ImportLimit::DecompressedBytes, morphBytes, file,
                                         "the morph targets (vertices x morphs)");
            !ok.ok())
            return ok.error();
        MeshMorphTarget target;
        target.name = name;
        target.positions.assign(vertices * 3, 0.0f);
        for (const auto& [vertex, offset] : offsets.vertices) {
            const Vec3 o = convert.point(offset);
            float* p = &target.positions[std::size_t(vertex) * 3];
            p[0] = o.x;
            p[1] = o.y;
            p[2] = o.z;
        }
        mesh.morphs.targets.push_back(std::move(target));
        morphNames.push_back(name);
        morphList.push_back(Json::object({{"name", name}, {"original", m.name}}));
    }

    Json rig = rig_extras(model, nodes, scale);
    rig["morphs"] = morphList;
    rig["boneMorphs"] = boneMorphs;
    Json meshExtras = Json::object({{kRigExtras, std::move(rig)}});
    if (!physics.raw.is_null()) meshExtras["factoriaMmdPhysics"] = physics.raw;

    GltfSceneNode& drawn = scene.nodes.back();
    drawn.name = meshNode;
    drawn.mesh = 0;
    drawn.extras = std::move(meshExtras);
    if (!joints.empty()) {
        drawn.skin = 0;
        GltfSceneSkin skin;
        skin.name = "Skin";
        skin.joints = joints;
        for (const int b : joints)
            skin.inverseBind.push_back(Mat4::translate(convert.point(model.bones[std::size_t(b)].position) * -1.0f));
        if (!humanoid.empty()) skin.extras = Json::object({{"factoriaRig", Json::object({{"template", "humanoid"}})}});
        scene.skins.push_back(std::move(skin));
        // glTF wants a skin's joints in one tree, and an MMD model may have several: they hang from one node then.
        std::vector<char> isJoint(model.bones.size(), 0);
        for (const int b : joints) isJoint[std::size_t(b)] = 1;
        if (roots_of(model, isJoint).size() > 1) {
            const int armature = int(scene.nodes.size());
            for (std::size_t i = 0; i < model.bones.size(); ++i)
                if (model.bones[i].parent < 0) scene.nodes[i].parent = armature;
            GltfSceneNode top;
            top.name = unique_name("Armature", used);
            scene.nodes.push_back(std::move(top));  // `drawn` is not valid after this
        }
    }
    scene.meshes.push_back(std::move(mesh));
    scene.materials = std::move(look->materials);
    scene.images = std::move(look->images);

    GltfSceneOptions options;
    options.limits = request.limits;
    auto written = write_gltf_scene(scene, options);
    if (!written.ok()) return written.error();

    ImportOutput out;
    out.files.push_back({request.dest, std::move(written->bytes)});
    for (OutFile& f : look->files) out.files.push_back(std::move(f));

    Json components =
        Json::object({{"Transform", Json::object()}, {"MeshRenderer", Json::object({{"mesh", request.dest}})}});
    if (!look->assignment.empty()) components["MeshRenderer"]["materials"] = look->assignment;
    if (!morphNames.empty()) components["MorphWeights"] = Json::object({{"names", morphNames}});
    if (!morphNames.empty() || eyes) components["Face"] = Json::object();
    components["Animator"] = Json::object();
    if (!physics.component.is_null()) components["SpringBones"] = physics.component;
    const std::string shown = !model.name.empty() ? model.name : stem;
    const Json prefab = Json::object(
        {{"format", "factoria.prefab/1"}, {"entity", Json::object({{"name", shown}, {"components", components}})}});
    const std::string prefabPath = dir + stem + ".prefab.json";
    const std::string text = prefab.dump(2) + "\n";
    out.files.push_back({prefabPath, std::vector<std::uint8_t>(text.begin(), text.end())});

    warnings.insert(warnings.end(), look->warnings.begin(), look->warnings.end());
    if (model.sdef + model.qdef)
        warnings.push_back(std::format("{} vertices use spherical (SDEF) and {} dual quaternion (QDEF) blending: they "
                                       "blend linearly here.",
                                       model.sdef, model.qdef));
    if (uv + material + flip + impulse)
        warnings.push_back(std::format("Morphs with no equivalent here were left out: {} of UVs, {} of materials, {} "
                                       "flip, {} impulse.",
                                       uv, material, flip, impulse));
    if (over)
        warnings.push_back(
            std::format("A mesh holds up to {} morph targets: {} more morphs were left out.", kMorphMaxTargets, over));
    if (skipped) warnings.push_back(std::format("{} group morphs add up to too much work and were left out.", skipped));
    if (edgeScaled)
        warnings.push_back(
            std::format("{} vertices scale the outline width, which the toon material does not.", edgeScaled));
    if (model.softBodies) warnings.push_back(std::format("{} soft bodies were not read.", model.softBodies));
    if (humanoid.empty() && !model.bones.empty())
        warnings.push_back("The bones are not those of a humanoid by their usual names: no roles for anim3d.retarget.");
    warnings.push_back(
        "The model's licence is undetermined: the format states none. Read the author's notes before you "
        "publish it (many models may not be redistributed) and record it in assets.json.");

    Json bones = Json::object();
    for (const auto& [role, bone] : humanoid) bones[role] = nodes[std::size_t(bone)];
    std::size_t chains = 0;
    for (const Bone& b : model.bones) chains += b.ikTarget >= 0 ? 1u : 0u;
    out.details = Json::object({{"format", model.format},
                                {"name", model.name},
                                {"scale", rounded(scale, 8)},
                                {"vertices", vertices},
                                {"triangles", scene.meshes[0].data.indices.size() / 3},
                                {"bones", model.bones.size()},
                                {"joints", joints.size()},
                                {"humanoidBones", std::move(bones)},
                                {"ikChains", chains},
                                {"morphTargets", morphNames},
                                {"springChains", physics.chains},
                                {"colliders", physics.colliders},
                                {"boneMorphs", boneMorphs.size()},
                                {"originalNames", std::move(renamed)},
                                {"toonMaterials", look->assignment.size()},
                                {"sdefVertices", model.sdef},
                                {"qdefVertices", model.qdef},
                                {"license", "undetermined"},
                                {"prefab", prefabPath}});
    if (!model.nameEnglish.empty()) out.details["nameEnglish"] = model.nameEnglish;
    if (!model.comment.empty()) out.details["comment"] = model.comment;
    if (!model.commentEnglish.empty()) out.details["commentEnglish"] = model.commentEnglish;
    if (!look->missing.empty()) out.details["missingTextures"] = look->missing;
    const std::vector<std::string> readmes = read_me_files(folder);
    if (!readmes.empty()) out.details["readmeFiles"] = readmes;
    out.provenance =
        Json::object({{"license", "undetermined: an MMD model states no licence; see the author's notes"}});
    out.warnings = std::move(warnings);
    out.warnings.insert(out.warnings.end(), written->warnings.begin(), written->warnings.end());
    out.nextSteps = assets_detail::default_next_steps(request.dest);
    out.nextSteps.push_back("The character with its face: instantiate \"" + prefabPath + "\".");
    out.nextSteps.push_back("Its motions: assets.import a .vmd with \"model\": \"" + request.dest + "\".");
    if (!humanoid.empty())
        out.nextSteps.push_back("Clips of another humanoid: anim3d.retarget with \"to\": \"" + request.dest +
                                "\" (this model rests with its arms down, in an A pose).");
    return out;
}

}  // namespace fa::mmd

namespace fa::assets_detail {

namespace {

Result<ImportOutput> from_model(Result<mmd::Model> model, const ImportRequest& request) {
    if (!model.ok()) return model.error();
    return mmd::build_model(*model, request);
}

}  // namespace

Result<ImportOutput> import_pmx_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request) {
    return from_model(mmd::read_pmx(bytes, fs::path_to_utf8(request.source.filename()), request.limits), request);
}

Result<ImportOutput> import_pmd_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request) {
    return from_model(mmd::read_pmd(bytes, fs::path_to_utf8(request.source.filename()), request.limits), request);
}

Result<ImportOutput> import_pmx(const ImportRequest& request) {
    if (auto fits = check_file_size(request.source, request.limits); !fits.ok()) return fits.error();
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    return import_pmx_bytes(*bytes, request);
}

Result<ImportOutput> import_pmd(const ImportRequest& request) {
    if (auto fits = check_file_size(request.source, request.limits); !fits.ok()) return fits.error();
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    return import_pmd_bytes(*bytes, request);
}

}  // namespace fa::assets_detail
