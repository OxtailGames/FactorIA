// The skeleton a .vmd is evaluated against (the data assets_mmd.cpp keeps in an imported model) and the evaluation of
// one frame the way the program does it: bones by (after physics, layer, index), appended transforms, then IK by cyclic
// coordinate descent with limits. In the model file's space. Deterministic (fa::det). Tooling only.
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "mmd_model.h"

namespace fa::mmd {

struct RigMorph {
    std::string name;      // the engine's
    std::string original;  // the model's
};

struct RigBoneMorph {
    std::string original;
    std::vector<BoneOffset> bones;
};

struct Rig {
    double scale = 0.08;
    std::string meshNode;            // the node the morph weights drive
    std::vector<Bone> bones;         // `name` is the model's; indices as in the file
    std::vector<std::string> nodes;  // the node of each bone
    std::vector<RigMorph> morphs;
    std::vector<RigBoneMorph> boneMorphs;
};

// The rig of an imported .pmx or .pmd, from the JSON of its .glb. Every index and count is checked: the file is the
// project's and may have been edited.
Result<Rig> read_rig(const Json& gltf, std::string_view file);

// `ratio` times the turn of `q`; a negative ratio turns the other way.
Quat share(Quat q, float ratio);

struct BonePose {
    Vec3 translation;  // from the bone's rest place, in its parent's axes
    Quat rotation;
};

class Solver {
public:
    explicit Solver(const Rig& rig);
    // `animated` is what the motion keys give each bone, `ikOn` whether each IK bone solves. `out` gets what each bone
    // does in all: the keys, what it takes from another bone and what IK turns it.
    void evaluate(std::span<const BonePose> animated, std::span<const char> ikOn, std::vector<BonePose>& out);
    // A bound on the steps of one frame, for the importer's cap.
    std::uint64_t frame_cost() const;

private:
    Quat rotation_of(int bone) const;
    Vec3 translation_of(int bone) const;
    void global(int bone, Vec3& position, Quat& rotation) const;
    void solve_ik(int bone);
    int depth(int bone) const;

    const Rig& rig_;
    std::vector<int> order_;
    std::span<const BonePose> animated_;
    std::vector<Quat> appendRotation_, ik_;
    std::vector<Vec3> appendTranslation_;
};

}  // namespace fa::mmd
