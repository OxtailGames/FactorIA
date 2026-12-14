// Private to fa_tooling: the 2D rig templates, the reader of a 2D rig prefab and the interface of the part builder
// (rig2d.create, rig2d.split) and of the 2D clip generators (anim2d.generate). A 2D rig is a prefab of Bone2D entities
// whose names are the template's canonical role names (`arm_upper_l`, `leg_lower_r`, `spine`, `tail_1`...): the name IS the
// role, so the template is found again from the names (detect_rig2d_template) and no second file is needed.
//
// Conventions of the template data: the figure box is the picture of the whole character; x is a fraction of its width from
// the left, y a fraction of its height from the TOP (picture space); lengths are fractions of the height; angles are degrees
// in the world with y up (0 = towards +x, 90 = up, -90 = down). `l` is the character's own left: on the right of the picture
// in a front view, the near side in a side view. x, y and the lengths are PROPORTIONS inside the figure box, not absolute
// positions: a quadruped or a bird does not fill its box (its feet are not at y = 1, its tail may leave it), and nothing
// renormalises them; the part builder places the bones from the parts and uses these only as defaults and as ratios.
#pragma once

#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::assets_detail {

// ============================================================================================================ templates ==
enum class Rig2DSide { None, Left, Right };

struct Rig2DBoneDef {
    std::string name;    // canonical name, also the entity name in the prefab: "arm_upper_l"
    std::string role;    // the name without its side: "arm_upper"
    std::string parent;  // "" for the root
    Rig2DSide side = Rig2DSide::None;
    double x = 0, y = 0;     // the joint (the bone's start) in the figure box, see the file comment
    double length = 0;       // fraction of the figure height
    double angle = 0;        // the bone's direction at rest, degrees in the world (y up)
    double minAngle = -180;  // limits of the local rotation.z (Bone2D.minAngle / maxAngle)
    double maxAngle = 180;
    std::vector<std::string> words;  // compact lowercase words in a part or layer name that mean this bone ("upperarm")
    bool spring = false;             // hair, cape, tail, ear: a chain that swings (SpringBones2D)
    bool optional = false;           // a figure may lack it: the template is valid without it
};

struct Rig2DIkDef {
    std::string target;         // the name of the target entity: "ik_foot_l"
    std::string bone;           // the bone that carries the IK2D (the last of the chain): "leg_lower_l"
    int chainLength = 2;        // bones of the chain, counting `bone`
    bool bendNegative = false;  // IK2D.bend: negative = the joint folds clockwise (a knee)
    std::string kind;           // "foot" (planted on the ground by walk and run) or "hand"
    bool byDefault = true;      // rig2d.create adds it when `ik` is not asked for explicitly
};

struct Rig2DTemplate {
    std::string id;  // humanoid_side, humanoid_front, quadruped, bird, chain
    std::string summary;
    std::string facing;               // "side" (looking towards +x), "front" or "chain"
    double aspect = 0.5;              // figure width / height, to turn a length into a width fraction
    std::vector<Rig2DBoneDef> bones;  // parents before children
    std::vector<Rig2DIkDef> ik;
    const Rig2DBoneDef* find(std::string_view name) const;
    int index(std::string_view name) const;  // -1 when the template has no such bone
};

const std::vector<Rig2DTemplate>& rig2d_templates();
// nullptr for an unknown id; rig2d_template_ids() feeds did_you_mean.
const Rig2DTemplate* find_rig2d_template(std::string_view id);
std::vector<std::string> rig2d_template_ids();
// The template whose bones the names are: the one with most names in common (at least two and half of the names), the one
// with fewer bones left over on a tie, the first on a still tie. humanoid_side and humanoid_front share their names, so
// that tie is humanoid_side: read_rig2d tells them apart by the rest pose.
std::optional<std::string> detect_rig2d_template(const std::vector<std::string>& boneNames);
// The bone of `tmpl` that a part or layer named `partName` is ("Upper Arm L", "leg_lower.r", "hairBack"): the side is read from
// the name (l, left, r, right as a word or a camelCase suffix), then the words of the bones decide: an exact word first, else
// the longest word the name contains (at least three letters). A part with no side matches a bone with none; in a side view
// also the near (`_l`) bone of a pair. nullptr when no bone matches.
const Rig2DBoneDef* match_part_to_bone(const Rig2DTemplate& tmpl, std::string_view partName);

// ================================================================================================================ reader ==
struct Rig2DBoneInfo {
    std::string name;
    std::string role;      // the template's role for this bone ("" when the template has no bone of that name)
    std::string parent;    // the parent BONE ("" for a root)
    int parentIndex = -1;  // index in Rig2D::bones
    Rig2DSide side = Rig2DSide::None;
    std::string path;  // the entity's path under the prefab root, what a clip track's `path` names: "hips/spine/chest"
    double x = 0, y = 0;  // rest Transform.position in the parent's space
    double rotation = 0;  // rest Transform.rotation.z, degrees
    double length = 0;    // Bone2D.length
    bool hasLimits = false;
    double minAngle = 0, maxAngle = 0;              // Bone2D limits (valid when hasLimits)
    double worldX = 0, worldY = 0, worldAngle = 0;  // the joint and the direction at rest, relative to the prefab root
    bool spring = false;                            // the template says it is a spring chain bone
};

struct Rig2DIkChain {
    std::string bone;  // the bone that carries IK2D
    int boneIndex = -1;
    std::string target;                         // the target entity's name
    std::string targetPath;                     // its path under the prefab root
    double targetX = 0, targetY = 0;            // Transform.position of the target in its parent's space
    double targetWorldX = 0, targetWorldY = 0;  // at rest, relative to the prefab root
    int chainLength = 2;
    bool bendNegative = false;
    std::string kind;  // the template's kind for the chain ("foot", "hand"), "" if the template does not list it
};

struct Rig2D {
    std::string prefab;                // project-relative path as given
    std::string rootName;              // the prefab root entity's name
    std::string templateId;            // the template used
    bool puppetEyeOpen = false;        // the prefab root has a Puppet2D (its `eyeOpen` field is what blink keys)
    bool templateDetected = false;     // true when it was found from the bone names
    std::vector<Rig2DBoneInfo> bones;  // parents first
    std::vector<Rig2DIkChain> ik;
    double minX = 0, maxX = 0, minY = 0, maxY = 0;  // the bones' joints and tips at rest (world units, y up)
    double height() const { return maxY - minY; }
    double width() const { return maxX - minX; }
    int find_bone(std::string_view name) const;  // -1 when missing
    const Rig2DIkChain* find_ik(std::string_view boneName) const;
};

// Reads the prefab (`factoria.prefab/1`, entity tree) at project-relative `prefabPath`: every entity with a Bone2D is a bone,
// IK2D components give the chains, their targets are entities found by name. `templateId` empty = detect it from the bone
// names (humanoid_side or humanoid_front by where the shoulders are). Errors teach: a bone the template needs that the rig
// lacks (with "did you mean" against the rig's names), a rig that matches no template, an IK target that is not in the prefab.
Result<Rig2D> read_rig2d(const std::string& projectDir, const std::string& prefabPath,
                         std::optional<std::string> templateId);

// ====================================================================================================== building (P3, P4) ==
// One part of the figure: its picture and where it sits. rig2d.create makes them from layers, a folder or an explicit list,
// rig2d.split from the pieces it cut; both give them to build_rig2d.
struct Rig2DPart {
    std::string name;           // the name the user gave (a layer name): matched to a bone with match_part_to_bone
    std::string bone;           // the canonical bone it is, when the caller knows (else matched from `name`)
    std::string image;          // project-relative PNG of the part, trimmed to its pixels
    int x = 0, y = 0;           // where the PNG's top-left corner sits in the figure, in figure pixels (y down)
    int width = 0, height = 0;  // the PNG's size in pixels
    std::optional<std::pair<double, double>>
        pivot;      // the joint in figure pixels, when known (else found from the overlap with the parent)
    int layer = 0;  // draw order: higher is in front
};

struct Rig2DBuildOptions {
    std::string out;      // project-relative path of the prefab to write
    std::string name;     // the prefab root's name (default: the file's stem)
    int figureWidth = 0;  // the whole figure's size in pixels (0 = the bounds of the parts)
    int figureHeight = 0;
    double pixelsPerUnit = 100;  // world units = pixels / pixelsPerUnit
    bool ik = true;              // add the template's IK2D chains and target entities
    bool springs = true;         // add SpringBones2D on the template's spring chains
    bool puppet = true;  // a Puppet2D on the root with the template's default deformations (headTurn, breath...)
    bool skin = true;    // SpriteSkin (outline mesh, automatic weights) on the parts that bend
    bool pixelArt = false;
    bool overwrite = false;
};

// Builds the prefab (and records what it needs in the project) from the parts: bones from `tmpl` where the parts are, joints
// at the overlap or the pivot hint. Returns the command result ({prefab, root, bones, parts, warnings, nextSteps...}).
// STUB (assets_rig2d.cpp) until rig2d.create lands: it returns an error that says so.
Result<Json> build_rig2d(const std::string& projectDir, const Rig2DTemplate& tmpl, const std::vector<Rig2DPart>& parts,
                         const Rig2DBuildOptions& options);

}  // namespace fa::assets_detail
