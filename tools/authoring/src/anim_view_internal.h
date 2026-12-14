// What anim_view_commands.cpp (anim.list, anim.pose, anim.filmstrip, anim.check) shares with anim_exposure_commands.cpp
// (anim.exposure): posing an entity and putting it back, finding clips and the baked rig of a 3D clip.
#pragma once

#include <memory>
#include <string>
#include <vector>

#include "authoring_internal.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim_clip.h"

namespace fa {

namespace anim_internal {

// A foot that slides this much of its leg length while it is planted is a `warning`; this much, an `error`.
inline constexpr double kSlideWarning = 0.05, kSlideError = 0.25;

// Everything a posing session changes: the Animator's clip, time and playing, the fields the clips drive and the bones'
// Transform (the IK writes them). Put back by the destructor, so a failed command leaves the entity as it was.
class PoseGuard {
public:
    PoseGuard(World& w, Entity root, const std::vector<const ClipAsset*>& clips);
    ~PoseGuard();
    PoseGuard(const PoseGuard&) = delete;
    PoseGuard& operator=(const PoseGuard&) = delete;

private:
    struct Saved {
        Entity e;
        const TypeInfo* type;
        const FieldInfo* field;
        Json value;
    };
    World& w_;
    Entity root_;
    std::vector<Saved> saved_;
    std::string clip_;
    float time_ = 0;
    bool playing_ = true, hasAnimator_ = false;
};

double round3(double v);
std::string abs_path(const std::string& p);
Animator& need_animator(Engine::Impl& I, Entity e, const char* command);
std::string clip_name_of(Entity e, const Animator& a, const Json& clip, const World& w);
void collect_subtree(const World& w, Entity e, std::vector<Entity>& out);
std::string part_path(const World& w, Entity root, Entity e);
void pose_entity(World& w, Entity e, const std::string& clip, float t);
std::shared_ptr<const ClipAsset> load_clip_or_throw(const std::string& file, const std::string& what);
bool is_anim3d_file(const std::string& file);
float leg_length(const Rig3D& rig, int node);
// The baked rig of a 3D clip (see anim_view_commands.cpp); `root` may be kNullEntity. `rigArg` is the caller's `rig`; `command` names the caller in errors.
std::shared_ptr<const SkeletonAsset> rig_for_anim3d_check(Engine::Impl& I, Entity root, const std::string& label,
                                                          const std::string& command, const std::string& rigArg,
                                                          const Anim3DClip& clip, const Animator* animator,
                                                          std::string& rigPath, std::vector<std::string>& notes);

}  // namespace anim_internal

void register_anim_exposure_commands(Engine& engine, Engine::Impl& I);  // anim_exposure_commands.cpp

}  // namespace fa
