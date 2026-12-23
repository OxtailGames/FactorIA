// A MikuMikuDance model as read from a .pmx (2.0, 2.1) or .pmd (1.0) file, in the file's own space (left-handed, Y up,
// facing -Z, the file's units): the builder (assets_mmd.cpp) converts it. Tooling only.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa::mmd {

inline constexpr std::size_t kMaxNameBytes = 120;
inline constexpr std::size_t kMaxCommentBytes = 4000;
// Work caps, all counts: a model of a real program is far below them.
inline constexpr int kMaxIkLoops = 256;
inline constexpr std::size_t kMaxIkLinks = 32;

struct Vertex {
    Vec3 position, normal;
    Vec2 uv;
    std::array<int, 4> bones{-1, -1, -1, -1};
    std::array<float, 4> weights{};
    float edge = 1.0f;  // the outline width multiplier
};

struct Material {
    std::string name, nameEnglish;
    std::array<float, 4> diffuse{1.0f, 1.0f, 1.0f, 1.0f};
    Vec3 specular, ambient;
    float shininess = 0.0f;
    bool doubleSided = false;
    bool edge = false;  // drawn with an outline
    std::array<float, 4> edgeColor{0.0f, 0.0f, 0.0f, 1.0f};
    float edgeSize = 0.0f;
    std::string texture, sphere, toon;  // paths as the file has them ("" = none)
    int sphereMode = 0;                 // 0 none, 1 multiply, 2 add, 3 second texture
    int sharedToon = -1;                // 0..9: one of the program's ten ramps
    std::uint32_t indexCount = 0;       // its share of the model's indices, in order
};

struct IkLink {
    int bone = -1;
    bool limited = false;
    Vec3 min, max;  // radians, about the bone's own X, Y and Z
};

struct Bone {
    std::string name, nameEnglish;
    Vec3 position;
    int parent = -1;
    int layer = 0;  // bones are evaluated by (afterPhysics, layer, index)
    bool translatable = false;
    bool afterPhysics = false;
    int appendSource = -1;  // takes a share of that bone's rotation and/or translation
    float appendRatio = 0.0f;
    bool appendRotate = false, appendTranslate = false, appendLocal = false;
    int ikTarget = -1;  // the bone the chain brings to this one; -1 = not an IK bone
    int ikLoops = 0;
    float ikLimit = 0.0f;       // radians a link turns in one step, at most
    std::vector<IkLink> links;  // from the target's parent towards the root
};

struct VertexOffset {
    int vertex = 0;
    Vec3 offset;
};
struct GroupEntry {
    int morph = 0;
    float weight = 0.0f;
};
struct BoneOffset {
    int bone = 0;
    Vec3 translation;
    Quat rotation;
};

struct Morph {
    std::string name, nameEnglish;
    int type = 1;  // PMX: 0 group, 1 vertex, 2 bone, 3-7 uv, 8 material, 9 flip, 10 impulse
    std::vector<VertexOffset> vertices;
    std::vector<GroupEntry> group;
    std::vector<BoneOffset> bones;
};

struct RigidBody {
    std::string name;
    int bone = -1;
    int group = 0;
    int mask = 0;
    int shape = 0;                  // 0 sphere, 1 box, 2 capsule
    Vec3 size, position, rotation;  // position and rotation in model space
    float mass = 0.0f, moveDamping = 0.0f, turnDamping = 0.0f, restitution = 0.0f, friction = 0.0f;
    int mode = 0;  // 0 follows its bone, 1 simulated, 2 simulated and kept at the bone
};

struct Joint {
    std::string name;
    int type = 0;
    int a = -1, b = -1;
    Vec3 position, rotation, positionMin, positionMax, rotationMin, rotationMax, positionSpring, rotationSpring;
};

struct Model {
    std::string format;  // "pmx 2.0", "pmd 1.0"
    std::string name, nameEnglish, comment, commentEnglish;
    std::vector<Vertex> vertices;
    std::vector<std::uint32_t> indices;  // the file's winding
    std::vector<Material> materials;
    std::vector<Bone> bones;
    std::vector<Morph> morphs;
    std::vector<RigidBody> bodies;
    std::vector<Joint> joints;
    std::size_t replacedText = 0;    // bytes that were no text
    std::size_t sdef = 0, qdef = 0;  // vertices whose blending was approximated by linear blending
    std::size_t softBodies = 0;
    std::vector<std::string> warnings;
};

Result<Model> read_pmx(std::span<const std::uint8_t> bytes, std::string_view file, const ImportLimits& limits);
Result<Model> read_pmd(std::span<const std::uint8_t> bytes, std::string_view file, const ImportLimits& limits);
// What both readers do last: references out of range are dropped (and said), cycles of parents are cut. Fails on a
// triangle that names a vertex the model lacks.
Result<void> finish_model(Model& model, std::string_view file, std::size_t badNumbers);

// `text` cut to at most `max` bytes, never inside a character.
std::string cut_text(std::string text, std::size_t max);
// A name fit for a glTF file: no control characters, '"' and '\' become '_', at most kMaxNameBytes.
std::string clean_name(std::string_view text);
// Free text (a comment): newlines stay, other control characters go, at most `max` bytes.
std::string clean_text(std::string_view text, std::size_t max);

}  // namespace fa::mmd
