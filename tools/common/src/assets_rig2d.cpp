// rig2d.templates, rig2d.create, rig2d.restore and rig2d.split (docs/animation/ANIMATION_2D.md): 2D rigs from named parts. The
// templates are data (rig2d_templates.cpp), the reader is rig2d_reader.cpp, the part builder rig2d_build.cpp and the handlers of
// create and restore rig2d_create.cpp. rig2d.split is a STUB from the scaffold (M106 P0): its arguments are final, its handler
// says it is not implemented yet.
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "rig2d_build.h"
#include "rig2d_internal.h"

namespace fa::assets_detail {

Json rig2d_split(const std::string& projectDir, const Json& args);  // assets_rig2d_split.cpp

namespace {

// Schema helpers for the input schemas.
Json obj(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}
Json str(const char* what) { return Json::object({{"type", "string"}, {"description", what}}); }
Json number(const char* what, double lo, double hi) {
    return Json::object({{"type", "number"}, {"minimum", lo}, {"maximum", hi}, {"description", what}});
}
Json integer(const char* what, long lo, long hi) {
    return Json::object({{"type", "integer"}, {"minimum", lo}, {"maximum", hi}, {"description", what}});
}
Json json_types_nullable_object() { return Json::array({"object", "null"}); }
Json boolean(const char* what, bool def) {
    return Json::object({{"type", "boolean"}, {"default", def}, {"description", what}});
}

const char* side_name(Rig2DSide s) { return s == Rig2DSide::Left ? "left" : s == Rig2DSide::Right ? "right" : "none"; }

Json ik_json(const Rig2DIkDef& d) {
    return Json::object({{"target", d.target},
                         {"bone", d.bone},
                         {"chainLength", d.chainLength},
                         {"bend", d.bendNegative ? "negative" : "positive"},
                         {"kind", d.kind},
                         {"byDefault", d.byDefault}});
}

Json bone_json(const Rig2DBoneDef& b) {
    Json j = Json::object({{"name", b.name},
                           {"role", b.role},
                           {"side", side_name(b.side)},
                           {"x", b.x},
                           {"y", b.y},
                           {"length", b.length},
                           {"angle", b.angle},
                           {"minAngle", b.minAngle},
                           {"maxAngle", b.maxAngle},
                           {"spring", b.spring},
                           {"optional", b.optional},
                           {"partWords", b.words}});
    j["parent"] = b.parent.empty() ? Json(nullptr) : Json(b.parent);
    return j;
}

Json templates_command(const Json& a) {
    check_arg_keys("rig2d.templates", a, "", {"template"});
    Json r = Json::object();
    if (!a.contains("template") || a["template"].is_null()) {
        Json list = Json::array();
        for (const Rig2DTemplate& t : rig2d_templates()) {
            Json ik = Json::array();
            for (const Rig2DIkDef& d : t.ik) ik.push_back(d.target);
            Json names = Json::array();
            for (const Rig2DBoneDef& b : t.bones) names.push_back(b.name);
            list.push_back(Json::object({{"id", t.id},
                                         {"summary", t.summary},
                                         {"facing", t.facing},
                                         {"bones", std::move(names)},
                                         {"ik", std::move(ik)}}));
        }
        r["templates"] = std::move(list);
        r["nextSteps"] =
            Json::array({"rig2d.templates {\"template\":\"humanoid_side\"} lists the bones of one with the words in a "
                         "part or layer name that mean each bone, the angle limits and the IK chains."});
        return r;
    }
    if (!a["template"].is_string())
        arg_error("rig2d.templates", "/template", "must be a string, got " + describe_json_value(a["template"]),
                  "Write one of the ids rig2d.templates {} lists.");
    const std::string id = a["template"].get<std::string>();
    const Rig2DTemplate* t = find_rig2d_template(id);
    if (!t) fail("not_found", "There is no 2D rig template '" + id + "'.", did_you_mean(id, rig2d_template_ids()));
    Json bones = Json::array(), ik = Json::array();
    for (const Rig2DBoneDef& b : t->bones) bones.push_back(bone_json(b));
    for (const Rig2DIkDef& d : t->ik) ik.push_back(ik_json(d));
    r["template"] = Json::object({{"id", t->id},
                                  {"summary", t->summary},
                                  {"facing", t->facing},
                                  {"aspect", t->aspect},
                                  {"bones", std::move(bones)},
                                  {"ik", std::move(ik)}});
    r["nextSteps"] =
        Json::array({"Name the parts of the picture (or the layers of the PSD) with these words, then rig2d.create "
                     "{\"template\":\"" +
                     t->id + "\",...} builds the rig."});
    return r;
}

Json part_schema() {
    return Json::object(
        {{"type", "object"},
         {"required", Json::array({"name", "image"})},
         {"additionalProperties", false},
         {"properties",
          obj({{"name",
                str("The part's name; its words pick the bone (\"upper arm L\", \"leg_lower_r\", \"hair back\").")},
               {"image", str("The part's PNG, project-relative.")},
               {"bone", str("The template's bone name this part is (\"arm_upper_l\"), when its name does not say.")},
               {"x",
                Json::object({{"type", "integer"},
                              {"description", "Whole pixels: where its top-left corner sits in the figure (y down). "
                                              "Every part has x and y, or none does: then the template lays "
                                              "them out."}})},
               {"y", Json::object({{"type", "integer"}, {"description", "Whole pixels, the same, downwards."}})},
               {"pivot",
                Json::object(
                    {{"type", "array"},
                     {"items", Json::object({{"type", "number"}})},
                     {"minItems", 2},
                     {"maxItems", 2},
                     {"description",
                      "[x, y] of the joint in figure pixels. It wins over the overlap with the parent part, which wins "
                      "over the template's place."}})},
               {"layer",
                Json::object(
                    {{"type", "integer"},
                     {"description",
                      "Draw order, higher in front (default: the part's place in the list; a folder is ordered by the "
                      "template: far-side limbs, tail and cape, body, near-side limbs, head)."}})}})}});
}

}  // namespace

void register_rig2d_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo info;
        info.name = "rig2d.templates";
        info.category = "assets";
        info.readOnly = true;
        info.summary =
            "List the 2D rig templates (humanoid_side, humanoid_front, quadruped, bird, chain); with `template`, "
            "the bones, the words in a part name that mean each one, the angle limits and the IK chains.";
        info.description =
            "rig2d.create builds a Bone2D tree from named parts by fitting one of these templates, and anim2d.generate "
            "reads "
            "the template back from the bone names. Every bone is named by its role (`hips`, `spine`, `chest`, `neck`, "
            "`head`, `arm_upper_l`, `arm_lower_l`, `hand_l`, `leg_upper_r`, `leg_lower_r`, `foot_r`, `tail_1`, "
            "`wing_l`...; "
            "`_l` is the character's left): the name IS the role. With no argument this returns the catalog: id, what "
            "it is "
            "for, which way it faces, its bones and its IK targets. With `template` it returns each bone with its "
            "parent, "
            "side, rest joint (x from the left and y from the top as fractions of the figure box), length (fraction of "
            "the "
            "height), rest angle (degrees, y up), minAngle and maxAngle, the `partWords` (compact lowercase words that "
            "mean "
            "the bone when they are in a part or layer name: \"upperarm\", \"bicep\", \"forearm\"), whether it is "
            "`spring` "
            "(hair, cape, tail, ears: SpringBones2D) or `optional` (a figure may lack it), and the IK2D chains with "
            "their "
            "target entity, bend and kind (foot or hand). Example: {\"template\":\"humanoid_side\"}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"properties",
              obj({{"template",
                    str("humanoid_side, humanoid_front, quadruped, bird or chain. Leave out for the catalog.")}})}});
        registry.add(info, [](const Json& args) { return templates_command(args.is_null() ? Json::object() : args); });
    }
    {
        CommandInfo info;
        info.name = "rig2d.create";
        info.category = "assets";
        info.readOnly = false;
        info.summary =
            "Build a 2D rig prefab from named parts (a PSD or layered image document, or a list of part PNGs): a "
            "Bone2D tree from a template, joints where the parts overlap, skinned parts, IK2D feet and spring chains.";
        info.description =
            "Takes the parts of a character, from `parts` ([{name, image, x, y, pivot, bone}]) or from `image` (a "
            "layered "
            "image document, e.g. an imported PSD, or a folder of PNGs), and writes `out`, a prefab: a Bone2D tree "
            "named "
            "as the `template` names its bones, a Sprite per part with its pivot at the joint, SpriteSkin on the parts "
            "that bend, IK2D on the legs with their targets (`ik`) and SpringBones2D on tails, ears and hair "
            "(`springs`). A part is matched to a bone by the words in its name, or by `bone`. A part that matches no "
            "bone is listed in `unmatched`; a required bone with no part is an error that says what to add. "
            "An existing `out` needs `overwrite`. Returns the bones, `unmatched`, `ik`, `springs`, `puppet` ({params, "
            "deformations}: the Puppet2D parameters and how many deformations were written) and `undo`. By default a "
            "Puppet2D with the template's face and head deformations is added to the root; pass `puppet:false` for "
            "none. "
            "Details and example: docs/animation/ANIMATION_2D.md, \"Bones and IK\"." FA_COMMAND_DETAILS
            "With no `template` the one most parts fit is used (on a tie the first of the catalog, never "
            "humanoid_front, "
            "and a warning says so). A folder of PNGs or a list of parts with no x and y "
            "is laid out where the template puts each bone. The joint of a bone is its part's `pivot`, else the centre "
            "of where the visible pixels of the part overlap the parent's (not when that is 60% or more of the part), "
            "else "
            "the template's place scaled into the figure's box. The prefab root sits at the bottom centre of the "
            "figure "
            "and world units are pixels divided by `pixelsPerUnit` (default 100). A folder's layers follow the "
            "template: "
            "far-side limbs, tail and cape, body, near-side limbs, head. Part fields: `bone` names the bone when the "
            "name does not, `pivot` the joint, `layer` the draw order; `skin`, `pixelArt` and `name` are the options. "
            "Each bone has a child `<bone>_art` with the Sprite, so the picture stays upright while the bone points "
            "along the template's rest angle; Bone2D limits are the template's, around the rest angle. Hand IK is "
            "not added. Optional bones with no part are skipped (`skippedBones`). A recipe is recorded in assets.json "
            "(assets.regenerate remakes it); `undo` is a rig2d.restore call. `overwrite` replaces the whole prefab. "
            "Example: {\"template\":\"humanoid_side\",\"image\":\"assets/hero.image.json\","
            "\"out\":\"prefabs/hero.prefab.json\"}.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"out"})},
             {"additionalProperties", false},
             {"properties",
              obj({{"out", path_property("write", "The prefab to write, project-relative, ending in .prefab.json.")},
                   {"template", str("humanoid_side, humanoid_front, quadruped, bird or chain; leave out to pick the "
                                    "one the part names fit best.")},
                   {"image", path_property("read", "A layered image document (*.image.json, e.g. from assets.import of "
                                                   "a PSD): each layer is a part. Give this or `parts`.")},
                   {"parts", Json::object({{"type", "array"},
                                           {"items", part_schema()},
                                           {"description",
                                            "The parts, when there is no layered document. Give this or `image`."}})},
                   {"name", str("The prefab root's name (default: the file's name).")},
                   {"pixelsPerUnit", number("World units are pixels divided by this (default 100).", 1, 10000)},
                   {"ik", boolean("Add IK2D on the legs with foot target entities.", true)},
                   {"springs", boolean("Add SpringBones2D on hair, cape, tail and ear chains.", true)},
                   {"puppet",
                    boolean(
                        "Add a Puppet2D on the root with the template's default deformations "
                        "(headTurn, headTilt, breath, lean, and face parameters for bones the rig has). headTurn -1 "
                        "moves the head and the face parts toward +x (the viewer's right), +1 toward -x; in a "
                        "front view the head leans the way it slides.",
                        true)},
                   {"skin",
                    boolean("Add a SpriteSkin (outline mesh, automatic weights) to the parts that bend.", true)},
                   {"pixelArt", boolean("Draw the parts with nearest-neighbour filtering (pixel art).", false)},
                   {"overwrite", boolean("Replace a prefab that is already there (the whole file: entities added "
                                         "to it by hand are not kept).",
                                         false)}})}});
        registry.add(info, [projectDir](const Json& args) { return rig2d_create_command(projectDir, args); });
    }
    {
        CommandInfo info;
        info.name = "rig2d.restore";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Put a prefab back to the document it had (the undo of rig2d.create), or delete it.";
        info.description =
            "Writes `prefab` (a whole prefab document) to `path`, or deletes the file when `prefab` is null, and sets "
            "the prefab's provenance in assets.json to `provenance` (null removes it). rig2d.create returns the exact "
            "call as `undo`; the answer of this command carries the call that goes forward again. Example: "
            "{\"path\":\"prefabs/hero.prefab.json\",\"prefab\":null,\"provenance\":null}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path", "prefab"})},
             {"additionalProperties", false},
             {"properties",
              obj({{"path", path_property("write", "The prefab, project-relative, ending in .prefab.json.")},
                   {"prefab",
                    Json::object({{"type", json_types_nullable_object()},
                                  {"description", "The whole prefab document to write, or null to delete the file."}})},
                   {"provenance",
                    Json::object(
                        {{"type", json_types_nullable_object()},
                         {"description", "The assets.json provenance record to put back, or null for none."}})}})}});
        registry.add(info, [projectDir](const Json& args) { return rig2d_restore_command(projectDir, args); });
    }
    {
        CommandInfo info;
        info.name = "rig2d.split";
        info.category = "assets";
        info.readOnly = false;
        info.summary =
            "Cut one flat picture of a character into parts at the joints you mark, extend each part under its "
            "child so a bent joint shows no hole, and build the rig from them.";
        info.description =
            "For a character drawn as one picture (a generated image, a sketch): `joints` is [{name, x, y}] in pixels, "
            "the "
            "bone names of the `template` (rig2d.templates) and where each joint is. The opaque pixels are divided "
            "between "
            "the bones along the joints; each part is cut to its own PNG, and each parent part is carried under its "
            "child (its edge colours continue past the whole cut, `extend` pixels deep, by default half the cut's "
            "width; "
            "the parent is drawn behind the child) so rotating the joint shows no gap. A pixel goes to the nearest "
            "bone "
            "segment, so a limb drawn over the body may lose pixels to it near the joint: put each joint on its own "
            "limb. "
            "The part pictures are written before the rig is built and stay if the build fails. Then it "
            "builds the rig like rig2d.create (`out`, `ik`, `springs`, `skin`); like it, the root gets a Puppet2D by "
            "default (the answer's `puppet` is {params, deformations}; `puppet:false` adds none). The answer lists "
            "the parts, how many pixels "
            "each extension filled, the joints that fall outside the figure and the warnings. Example: "
            "{\"image\":\"assets/"
            "hero.png\",\"template\":\"humanoid_front\",\"joints\":[{\"name\":\"arm_upper_l\",\"x\":210,\"y\":96}],"
            "\"out\":"
            "\"prefabs/hero.prefab.json\"}.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"image", "joints", "out"})},
             {"additionalProperties", false},
             {"properties",
              obj({{"image", path_property("read", "The flat picture (PNG), project-relative.")},
                   {"template", str("humanoid_side, humanoid_front, quadruped, bird or chain; leave out to pick the "
                                    "one the joint names fit best.")},
                   {"joints",
                    Json::object(
                        {{"type", "array"},
                         {"items",
                          Json::object({{"type", "object"},
                                        {"required", Json::array({"name", "x", "y"})},
                                        {"description",
                                         "{name, x, y}: a bone of the template and its joint in pixels (y down)."}})},
                         {"description", "Where the joints are."}})},
                   {"out", path_property("write", "The prefab to write, project-relative, ending in .prefab.json; the "
                                                  "part PNGs go next to it in a folder named like it.")},
                   {"extend", integer("How deep, in pixels, each parent part is carried under its child across the cut "
                                      "(default: half the cut's width, at least 4% of the figure's height, at most 128 "
                                      "when automatic; an explicit value goes up to 64). Less than "
                                      "half the width leaves the cut's outer corners open.",
                                      0, 64)},
                   {"ik", boolean("Add IK2D on the legs with foot target entities.", true)},
                   {"springs", boolean("Add SpringBones2D on hair, cape, tail and ear chains.", true)},
                   {"puppet",
                    boolean(
                        "Add a Puppet2D on the root with the template's default deformations "
                        "(headTurn, headTilt, breath, lean, and face parameters for bones the rig has). headTurn -1 "
                        "moves the head and the face parts toward +x (the viewer's right), +1 toward -x; in a "
                        "front view the head leans the way it slides.",
                        true)},
                   {"skin", boolean("Add a SpriteSkin to the parts that bend.", true)},
                   {"name", str("The prefab root's name (default: the file's stem).")},
                   {"pixelArt", boolean("The picture is pixel art: no smoothing.", false)},
                   {"overwrite", boolean("Replace files that are already there.", false)}})}});
        registry.add(info, [projectDir](const Json& a) -> Json { return rig2d_split(projectDir, a); });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"rig2d.templates", reads()},
                                            {"rig2d.create", writes_project()},
                                            {"rig2d.restore", writes_project()},
                                            {"rig2d.split", writes_project()}});
}

}  // namespace fa::assets_detail
