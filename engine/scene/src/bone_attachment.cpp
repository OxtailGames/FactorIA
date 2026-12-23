#include "fa/scene/bone_attachment.h"
#include "fa/scene/bone_constraints.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <mutex>
#include <set>

#include "fa/core/asset_manifest.h"
#include "fa/core/features.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

Mat4 rest_local(const SkelNode& n) {
    return Mat4::translate(n.translation) * Mat4::from_quat(n.rotation) * Mat4::scale(n.scale);
}

// "hand_r", "spine_2", "head": how a rig role is written (role[_index][_side]); "" for a node that is no rig bone.
std::string role_name(const SkelNode& n) {
    if (n.role.empty()) return {};
    std::string out = n.role;
    if (n.roleIndex > 0) out += std::format("_{}", n.roleIndex);
    if (!n.side.empty()) out += "_" + n.side;
    return out;
}

bool has_model_extension(std::string_view path) { return ends_with(path, ".glb") || ends_with(path, ".gltf"); }

bool read_triple(const Json& entry, const char* key, Vec3& out) {
    const auto it = entry.find(key);
    if (it == entry.end()) return true;
    if (!it->is_array() || it->size() != 3) return false;
    float v[3]{};
    for (std::size_t i = 0; i < 3; ++i) {
        const Json& n = (*it)[i];
        if (!n.is_number()) return false;
        v[i] = static_cast<float>(std::clamp(n.get<double>(), -1.0e9, 1.0e9));
    }
    out = {v[0], v[1], v[2]};
    return true;
}

// Where `point` (found on `found`, the model file as it is now) is in the space of the model, posed by `pose` of `posed` (the
// skeleton the Animator loaded; the same one unless the file was written again). Socket nodes and nodes `posed` does not
// have are taken from the file, from the nearest node both have.
Mat4 place_in_model(const SkeletonAsset& found, const SkeletonAsset* posed, const Pose* pose,
                    const AttachPoint& point) {
    Mat4 local = point.local;
    int node = point.node;
    const SkeletonAsset* sk = posed ? posed : &found;
    if (sk != &found) {
        int mapped = -1;
        for (std::size_t guard = 0; node >= 0 && guard <= found.nodes.size(); ++guard) {
            const SkelNode& n = found.nodes[std::size_t(node)];
            if (!n.socket && !n.name.empty()) {
                const bool sameIndex =
                    std::size_t(node) < sk->nodes.size() && sk->nodes[std::size_t(node)].name == n.name;
                mapped = sameIndex ? node : sk->find_node(n.name);
                if (mapped >= 0) break;
            }
            local = rest_local(n) * local;
            node = n.parent;
        }
        node = mapped;
    }
    const std::size_t count = sk->nodes.size();
    if (pose && (pose->translation.size() != count || pose->rotation.size() != count || pose->scale.size() != count))
        pose = nullptr;
    for (std::size_t guard = 0; node >= 0 && guard <= count; ++guard) {
        const std::size_t u = std::size_t(node);
        const SkelNode& n = sk->nodes[u];
        local = (pose ? Mat4::translate(pose->translation[u]) * Mat4::from_quat(pose->rotation[u]) *
                            Mat4::scale(pose->scale[u])
                      : rest_local(n)) *
                local;
        node = n.parent;
    }
    return local;
}

// What update_bone_attachments reads once per model and run.
struct ModelPlaces {
    std::shared_ptr<const SkeletonAsset> skeleton;
    std::string error;
    std::vector<ModelSocket> sockets;
};

ModelPlaces read_places(const World& world, const std::string& path) {
    ModelPlaces out;
    if (auto r = load_skeleton(path, world.import_limits()))
        out.skeleton = *r;
    else
        out.error = r.error().to_string();
    out.sockets = model_sockets(path);
    return out;
}

std::string no_place(const SkeletonAsset& skeleton, const std::vector<ModelSocket>& sockets, std::string_view name,
                     const std::string& path) {
    for (const ModelSocket& s : sockets)
        if (s.name == name)
            return std::format("the socket '{}' of '{}' hangs from the bone '{}', which the model does not have. {}",
                               name, path, s.bone, did_you_mean(s.bone, attach_names(skeleton, {}).all()));
    return std::format("'{}' has no bone, rig role or socket '{}'. {}", path, name,
                       did_you_mean(name, attach_names(skeleton, sockets).all()));
}

Vec3 finite_or(Vec3 v, float fallback) {
    const auto f = [fallback](float x) { return std::isfinite(x) ? x : fallback; };
    return {f(v.x), f(v.y), f(v.z)};
}

// The frame of `e`, or why it has none. An empty string and no frame: nothing was asked for yet (`bone` is "").
std::string frame_of(World& world, Entity e, const BoneAttachment& a,
                     std::map<std::string, ModelPlaces, std::less<>>& models, std::optional<World::BoneFrame>& out) {
    if (a.bone.empty()) return {};
    const Entity target = bone_attachment_target(world, e, a);
    if (target.is_null())
        return a.target.is_null() ? "no ancestor has an Animator: parent it under the character, or set `target`"
                                  : "the entity `target` names is gone";
    if (target == e) return "`target` is the entity itself: name the model it hangs from";
    const std::string path = skinned_model_path(world, target);
    if (path.empty())
        return std::format("'{}' has no glTF model (its Animator `model` or MeshRenderer `mesh` must be a .gltf/.glb; "
                           "a 2D character: make "
                           "this entity a child of the Bone2D entity instead)",
                           world.id_of(target));
    auto it = models.find(path);
    if (it == models.end()) it = models.emplace(path, read_places(world, path)).first;
    const ModelPlaces& places = it->second;
    if (!places.skeleton) return places.error;
    const auto point = find_attach_point(*places.skeleton, places.sockets, a.bone);
    if (!point) return no_place(*places.skeleton, places.sockets, a.bone, path);
    const Animator* an = world.get<Animator>(target);
    World::BoneFrame f;
    f.target = target;
    f.bone = place_in_model(*places.skeleton, an ? an->rt.skeleton.get() : nullptr, animator_final_pose(world, target),
                            *point);
    f.offset = finite_or(a.offset, 0.0f);
    f.rotation = finite_or(a.rotation, 0.0f);
    f.scale = finite_or(a.scale, 1.0f);
    f.inheritScale = a.inheritScale;
    out = f;
    return {};
}

}  // namespace

std::vector<ModelSocket> parse_model_sockets(const Json& value, std::vector<std::string>* problems) {
    std::vector<ModelSocket> out;
    const auto problem = [&](const std::string& text) {
        if (problems) problems->push_back(text);
    };
    if (value.is_null()) return out;
    if (!value.is_array()) {
        problem("/sockets: must be an array of {name, bone, offset?, rotation?, scale?}");
        return out;
    }
    std::set<std::string> names;
    for (std::size_t i = 0; i < value.size(); ++i) {
        const Json& j = value[i];
        ModelSocket s;
        const auto text = [&](const char* key, std::string& into) {
            const auto it = j.find(key);
            if (it == j.end() || !it->is_string() || it->get_ref<const std::string&>().empty()) return false;
            into = it->get<std::string>();
            return true;
        };
        if (!j.is_object() || !text("name", s.name) || !text("bone", s.bone)) {
            problem(std::format("/sockets/{}: needs a `name` and a `bone` (non-empty strings)", i));
        } else if (!read_triple(j, "offset", s.offset) || !read_triple(j, "rotation", s.rotation) ||
                   !read_triple(j, "scale", s.scale)) {
            problem(std::format("/sockets/{}: `offset`, `rotation` and `scale` are arrays of 3 numbers", i));
        } else if (!names.insert(s.name).second) {
            problem(std::format("/sockets/{}: a socket '{}' is already listed", i, s.name));
        } else {
            out.push_back(std::move(s));
        }
    }
    return out;
}

std::vector<ModelSocket> model_sockets(std::string_view modelPath) {
    // Reading the settings copies the manifest, and attachments ask every step: kept per model until the manifest changes.
    struct Kept {
        std::uint64_t version = 0;
        std::vector<ModelSocket> sockets;
    };
    static std::mutex mutex;
    static std::map<std::string, Kept, std::less<>> cache;
    const std::uint64_t version = assets::manifest_version();
    std::lock_guard lock(mutex);
    auto it = cache.find(modelPath);
    if (it != cache.end() && it->second.version == version) return it->second.sockets;
    const Json settings = assets::import_settings(modelPath);
    std::vector<std::string> problems;
    Kept kept{version, {}};
    if (const auto s = settings.find("sockets"); s != settings.end()) kept.sockets = parse_model_sockets(*s, &problems);
    for (const std::string& p : problems)
        FA_WARN("animation", "assets.json, import settings of '{}': {}", modelPath, p);
    return (cache[std::string(modelPath)] = std::move(kept)).sockets;
}

int find_bone_node(const SkeletonAsset& skeleton, std::string_view name) {
    if (name.empty()) return -1;
    if (const int n = skeleton.find_node(name); n >= 0) return n;
    for (std::size_t i = 0; i < skeleton.nodes.size(); ++i)
        if (role_name(skeleton.nodes[i]) == name) return int(i);
    return -1;
}

std::optional<AttachPoint> find_attach_point(const SkeletonAsset& skeleton, const std::vector<ModelSocket>& sockets,
                                             std::string_view name) {
    for (const ModelSocket& s : sockets) {
        if (s.name != name) continue;
        const int node = find_bone_node(skeleton, s.bone);
        if (node < 0) return std::nullopt;
        return AttachPoint{node, Mat4::trs(s.offset, s.rotation, s.scale)};
    }
    const int node = find_bone_node(skeleton, name);
    if (node < 0) return std::nullopt;
    return AttachPoint{node, Mat4::identity()};
}

std::vector<std::string> AttachNames::all() const {
    std::vector<std::string> out = sockets;
    out.insert(out.end(), bones.begin(), bones.end());
    out.insert(out.end(), roles.begin(), roles.end());
    return out;
}

AttachNames attach_names(const SkeletonAsset& skeleton, const std::vector<ModelSocket>& sockets) {
    AttachNames out;
    std::set<std::string> seen;
    for (const ModelSocket& s : sockets)
        if (seen.insert(s.name).second) out.sockets.push_back(s.name);
    std::vector<bool> joint(skeleton.nodes.size(), false);
    for (const SkelSkin& skin : skeleton.skins)
        for (int j : skin.joints)
            if (j >= 0 && std::size_t(j) < joint.size()) joint[std::size_t(j)] = true;
    for (std::size_t i = 0; i < skeleton.nodes.size(); ++i) {
        const SkelNode& n = skeleton.nodes[i];
        if (n.name.empty()) continue;
        if (n.socket || (!skeleton.skins.empty() && !joint[i])) {
            // A node of a character that is no joint counts as a socket when it hangs from one.
            bool underJoint = n.socket;
            int p = n.parent;
            for (std::size_t guard = 0; !underJoint && p >= 0 && guard <= skeleton.nodes.size(); ++guard) {
                underJoint = joint[std::size_t(p)];
                p = skeleton.nodes[std::size_t(p)].parent;
            }
            if (underJoint && seen.insert(n.name).second) out.sockets.push_back(n.name);
        } else {
            out.bones.push_back(n.name);
        }
    }
    std::set<std::string> roles;
    for (const SkelNode& n : skeleton.nodes) {
        const std::string r = role_name(n);
        if (!r.empty() && skeleton.find_node(r) < 0 && roles.insert(r).second) out.roles.push_back(r);
    }
    return out;
}

std::string skinned_model_path(const World& world, Entity e) {
    if (const Animator* an = world.get<Animator>(e); an && !an->model.empty())
        return has_model_extension(an->model) ? an->model : std::string();
    const MeshRenderer* mr = world.get<MeshRenderer>(e);
    return mr && has_model_extension(mr->mesh) ? mr->mesh : std::string();
}

Result<AttachNames> model_attach_names(const World& world, Entity target) {
    const std::string path = skinned_model_path(world, target);
    if (path.empty()) return make_error(std::format("'{}' has no glTF model", world.id_of(target)));
    const ModelPlaces places = read_places(world, path);
    if (!places.skeleton) return make_error(places.error);
    return attach_names(*places.skeleton, places.sockets);
}

Entity bone_attachment_target(const World& world, Entity e, const BoneAttachment& attachment) {
    if (!attachment.target.is_null())
        return world.alive(attachment.target) && !world.pending_destroy(attachment.target) ? attachment.target
                                                                                           : kNullEntity;
    for (Entity p = world.parent(e); !p.is_null(); p = world.parent(p))
        if (world.get<Animator>(p)) return world.pending_destroy(p) ? kNullEntity : p;
    return kNullEntity;
}

const Pose* animator_final_pose(const World& world, Entity e) {
    const Animator* an = world.get<Animator>(e);
    if (!an || !an->rt.skeleton) return nullptr;
    const std::size_t nodes = an->rt.skeleton->nodes.size();
    const auto whole = [nodes](const Pose& p) {
        return p.translation.size() == nodes && p.rotation.size() == nodes && p.scale.size() == nodes;
    };
    const SpringBones* sb = world.get<SpringBones>(e);
    if (sb && sb->rt.started && sb->rt.serial == an->rt.poseSerial && whole(sb->rt.pose)) return &sb->rt.pose;
    if (const BoneConstraints* bc = world.get<BoneConstraints>(e))
        if (const Pose* constrained = bone_constraints_pose(*bc, *an, sb)) return constrained;
    if (whole(an->rt.solvedPose)) return &an->rt.solvedPose;
    return whole(an->rt.pose) ? &an->rt.pose : nullptr;
}

Result<Mat4> bone_world_matrix(World& world, Entity e, std::string_view name) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("Asking where a bone is", Feature::Mesh3D, "a child entity at a fixed place");
    const std::string path = skinned_model_path(world, e);
    if (path.empty())
        return make_error(std::format("'{}' has no glTF model, so it has no bones", world.id_of(e)),
                          "Set Animator.model or MeshRenderer.mesh to a .gltf/.glb file.");
    const ModelPlaces places = read_places(world, path);
    if (!places.skeleton) return make_error(places.error);
    const auto point = find_attach_point(*places.skeleton, places.sockets, name);
    if (!point) return make_error(no_place(*places.skeleton, places.sockets, name, path));
    const SkeletonAsset* posed = nullptr;
    if (Animator* an = world.get<Animator>(e)) {
        an->rt.boneQueried = true;  // from now on its pose is built every step
        animator_catch_up(world, e);
        posed = an->rt.skeleton.get();
    }
    return world.world_matrix(e) * place_in_model(*places.skeleton, posed, animator_final_pose(world, e), *point);
}

void update_bone_attachments(World& world) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return;
    for (Entity e : world.bone_frame_entities()) {  // the component went away
        const BoneAttachment* a = world.get<BoneAttachment>(e);
        if (!a || !a->enabled) world.clear_bone_frame(e);
    }
    std::map<std::string, ModelPlaces, std::less<>> models;
    world.each<BoneAttachment>([&](Entity e, BoneAttachment& a) {
        if (!a.enabled) return;
        std::optional<World::BoneFrame> frame;
        std::string problem = frame_of(world, e, a, models, frame);
        if (frame && !world.set_bone_frame(e, *frame))
            problem = std::format("it would hang from itself (through '{}'): break the loop of targets and parents",
                                  world.id_of(frame->target));
        else if (!frame)
            world.clear_bone_frame(e);
        if (problem.empty()) {
            a.rt.warned.clear();
        } else if (a.rt.warned != problem) {
            a.rt.warned = problem;
            FA_WARN("animation", "BoneAttachment on '{}': {}", world.id_of(e), problem);
        }
    });
}

void prepare_bone_attachments(World& world) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return;
    std::vector<Entity>& targets = world.bone_targets();
    // Nothing uses the component and nothing did: a step of such a world costs these three tests.
    if (targets.empty() && world.count<BoneAttachment>() == 0 && world.bone_frame_entities().empty()) return;
    for (const Entity t : targets)
        if (Animator* an = world.get<Animator>(t)) an->rt.boneTarget = false;
    targets.clear();
    world.each<BoneAttachment>([&](Entity e, BoneAttachment& a) {
        if (!a.enabled) return;
        if (const Entity target = bone_attachment_target(world, e, a); !target.is_null())
            if (Animator* an = world.get<Animator>(target)) {
                an->rt.boneTarget = true;
                if (world.get<IK3D>(target)) an->rt.needsSolvedPose = true;  // IK3D keeps what it solves for us
                targets.push_back(target);
            }
    });
    // A pose rateByDistance had skipped is built now: where the bone is must not depend on the camera.
    for (const Entity t : targets) animator_catch_up(world, t);
    update_bone_attachments(world);
}

}  // namespace fa
