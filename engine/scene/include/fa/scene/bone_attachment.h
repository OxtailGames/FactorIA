// Things on bones (docs/animation/ANIMATION_3D_ATTACH.md): the places a model offers (its sockets, its bones, the roles of
// its rig), where one of them is in the pose that is drawn, and the system that keeps the entities with a BoneAttachment
// there (World::set_bone_frame). GPU-free and deterministic.
#pragma once

#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/skeleton.h"

namespace fa {

class World;

// A named place on a model: `offset`, `rotation` (degrees) and `scale` from `bone` (a node name or a rig role with side).
struct ModelSocket {
    std::string name;
    std::string bone;
    Vec3 offset{0, 0, 0};
    Vec3 rotation{0, 0, 0};
    Vec3 scale{1, 1, 1};
};

// The sockets in `value`, the `sockets` of a model's import settings (assets.json): [{name, bone, offset?, rotation?,
// scale?}]. An entry that does not parse is left out and said in `problems` ("/sockets/2: ...").
std::vector<ModelSocket> parse_model_sockets(const Json& value, std::vector<std::string>* problems = nullptr);
// parse_model_sockets of the import settings of the project's asset `modelPath`.
std::vector<ModelSocket> model_sockets(std::string_view modelPath);

// A place on a skeleton: one of its nodes, and the transform from the node to the place.
struct AttachPoint {
    int node = -1;
    Mat4 local = Mat4::identity();
};

// The node `name` stands for: the node of that name, else the joint whose rig role it spells ("hand_r", "spine_2", "head":
// role[_index][_side], docs/RIGGING.md). -1 when the model has none.
int find_bone_node(const SkeletonAsset& skeleton, std::string_view name);
// `name` as a socket of `sockets`, else as find_bone_node reads it. Nothing when the model has no such place.
std::optional<AttachPoint> find_attach_point(const SkeletonAsset& skeleton, const std::vector<ModelSocket>& sockets,
                                             std::string_view name);

// The names find_attach_point takes, by kind, in the order of the file: `sockets` (of the import settings, then the socket
// nodes of the model), `bones` (the joints of its skins; every node of a model without one) and `roles` (of a rig).
struct AttachNames {
    std::vector<std::string> sockets, bones, roles;
    std::vector<std::string> all() const;
};
AttachNames attach_names(const SkeletonAsset& skeleton, const std::vector<ModelSocket>& sockets);
// attach_names of the model of `target`, with the sockets of its import settings: what a picker offers. An error when the
// entity has no glTF model or the file cannot be read.
Result<AttachNames> model_attach_names(const World& world, Entity target);

// The model of the entity: Animator.model, else the mesh of its MeshRenderer. "" when neither names a .gltf/.glb.
std::string skinned_model_path(const World& world, Entity e);
// The entity a BoneAttachment of `e` hangs from: its `target`, else the nearest ancestor with an Animator. Null when there is
// none, or when `target` is gone (destroyed or about to be).
Entity bone_attachment_target(const World& world, Entity e, const BoneAttachment& attachment);
// The pose the palettes of the Animator of `e` hold: with IK3D, the eyes of a Face and SpringBones on top of the clip. Null when
// nothing was posed yet (the model is drawn at rest).
const Pose* animator_final_pose(const World& world, Entity e);

// Splits a TRS matrix into position, euler degrees (as Transform.rotation) and scale (defined in world.cpp).
void decompose_trs(const Mat4& m, Vec3& position, Vec3& eulerDeg, Vec3& scale);

// Where the place `name` of the model of `e` is in the world in the pose of this step. The errors list the names (did you mean).
// Asking makes the Animator build its pose every step from then on, whatever rateByDistance says.
Result<Mat4> bone_world_matrix(World& world, Entity e, std::string_view name);

// The attachment system. update_bone_attachments gives every entity with an enabled BoneAttachment its frame (and takes the
// frame from the ones that no longer have one); it runs after the last writer of the 3D poses, and once per drawn frame for
// the paused game and the editor. A problem (no such bone, no target, a cycle) is logged once and the entity stays at its parent.
void update_bone_attachments(World& world);
// The same before the step's physics and animation: it also marks the Animators things hang from, so their pose is built this
// step (rateByDistance must not reach the simulation).
void prepare_bone_attachments(World& world);

}  // namespace fa
