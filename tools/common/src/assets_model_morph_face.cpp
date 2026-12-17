// model.morph.face: the face morph targets of a model document, made from its `face` landmarks (docs/MODELING.md, "Face morph targets").
// The shapes are fa/tooling/model_morph_face.h's; the entries go to the `morphs` section as `generator: "face"` sources, so the .glb of
// model.bake and rig.bake carries them and a changed landmark makes the .glb stale.
#include <algorithm>
#include <cmath>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/model_morph.h"
#include "fa/tooling/model_morph_face.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kFace = "model.morph.face";

bool is_face_entry(const ModelMorph& m) {
    return m.kind == "generator" && m.from.contains("generator") && m.from["generator"].is_string() &&
           m.from["generator"].get<std::string>() == "face";
}

std::string join_list(const std::vector<std::string>& v) {
    std::string out;
    for (const std::string& s : v) out += (out.empty() ? "" : ", ") + s;
    return out;
}

Json face_command(const std::string& projectDir, const Json& a) {
    using namespace model_morph_detail;
    check_arg_keys(kFace, a, "", {"path", "set", "strength", "replace", "bake", "dryRun"});
    const std::string rel = morph_doc_path(tooling_detail::arg_string(a, "path", true));
    const bool replace = tooling_detail::arg_bool(a, "replace", false);
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    double strength = 1.0;
    if (a.contains("strength")) {
        if (!a["strength"].is_number() || !std::isfinite(a["strength"].get<double>()) ||
            a["strength"].get<double>() <= 0.0 || a["strength"].get<double>() > 4.0)
            arg_error(kFace, "/strength",
                      "`strength` must be a number greater than 0 and at most 4, got " +
                          describe_json_value(a["strength"]),
                      "1 is the natural size of every shape; 0.5 makes them half as strong (0 would move nothing: "
                      "leave the shapes out of `set` instead).");
        strength = a["strength"].get<double>();
    }

    // which shapes
    const std::vector<std::string> groups = {"all", "expressions", "visemes", "eyes"};
    std::vector<const FaceMorphShape*> want;
    bool explicitList = false;
    if (!a.contains("set") || a["set"].is_null()) {
        for (const FaceMorphShape& s : face_morph_shapes()) want.push_back(&s);
    } else if (a["set"].is_string()) {
        const std::string g = a["set"].get<std::string>();
        if (std::find(groups.begin(), groups.end(), g) == groups.end())
            arg_error(kFace, "/set", "'" + g + "' is not a set of face shapes",
                      did_you_mean(g, groups) + " Sets: all, expressions, visemes, eyes; or a list of shape names: " +
                          join_list(face_morph_shape_names()) + ".");
        for (const FaceMorphShape& s : face_morph_shapes())
            if (g == "all" || s.group == g) want.push_back(&s);
    } else if (a["set"].is_array() && !a["set"].empty()) {
        explicitList = true;
        for (std::size_t i = 0; i < a["set"].size(); ++i) {
            const Json& n = a["set"][i];
            const std::string at = "/set/" + std::to_string(i);
            if (!n.is_string())
                arg_error(kFace, at, "a shape name must be a string, got " + describe_json_value(n),
                          "Shapes: " + join_list(face_morph_shape_names()) + ".");
            const FaceMorphShape* s = face_morph_shape(n.get<std::string>());
            if (!s)
                arg_error(kFace, at, "'" + n.get<std::string>() + "' is not a face shape",
                          did_you_mean(n.get<std::string>(), face_morph_shape_names()) +
                              " Shapes: " + join_list(face_morph_shape_names()) + ".");
            if (std::find(want.begin(), want.end(), s) == want.end()) want.push_back(s);
        }
    } else {
        arg_error(
            kFace, "/set",
            "`set` must be \"all\", \"expressions\", \"visemes\", \"eyes\" or a non-empty list of shape names, got " +
                describe_json_value(a["set"]),
            "Shapes: " + join_list(face_morph_shape_names()) + ".");
    }

    Json json = read_document(projectDir, rel);
    const ModelDoc before = parse_document(json, rel, false);
    if (!before.face)
        arg_error(kFace, "/path",
                  "'" + rel + "' has no `face` section: the shapes need to know where the eyes, mouth and jaw are",
                  "Run model.face {\"path\":\"" + rel +
                      "\",\"detect\":true} first (it finds them from parts named eye, mouth, jaw, brow, "
                      "head, else from the head's front), then model.morph.face again.");
    reject_merge_with_morphs(
        kFace,
        [&] {
            ModelDoc d = before;
            if (d.morphs.empty()) d.morphs.push_back(ModelMorph{"face", "generator", Json::object(), 0.0f});
            return d;
        }(),
        rel);
    const ModelBuild base = build_base(projectDir, rel, before);

    // which of them can be made, and what to do with an existing entry of the same name
    struct Plan {
        const FaceMorphShape* shape;
        int existing;  // index into before.morphs, or -1
    };
    std::vector<Plan> plans;
    Json skipped = Json::array();
    auto skip = [&](const std::string& name, const std::string& why) {
        skipped.push_back(Json::object({{"name", name}, {"why", why}}));
    };
    bool alreadyThere = false;
    for (const FaceMorphShape* s : want) {
        int existing = -1;
        for (std::size_t i = 0; i < before.morphs.size(); ++i)
            if (before.morphs[i].name == s->name) existing = int(i);
        if (existing >= 0 && !is_face_entry(before.morphs[std::size_t(existing)]) && !replace)
            arg_error(kFace, "/set",
                      "the document already has a morph named '" + s->name + "' that is not a face target (source " +
                          before.morphs[std::size_t(existing)].kind + ")",
                      "`replace: true` overwrites it with the face shape; or model.morph.remove it, or leave this "
                      "shape out of `set`.");
        const std::vector<std::string> missing = face_morph_missing(*s, before, base);
        if (!missing.empty()) {
            const bool partMissing = missing[0].find(".part") != std::string::npos;
            const std::string why = partMissing ? "the eyes are not separate parts (" + join_list(missing) +
                                                      "): the look is done by 3D eye bones or by Puppet2D"
                                                : "the face section has no landmark " + join_list(missing) +
                                                      ": model.face {\"path\":\"" + rel +
                                                      "\",\"detect\":true} finds it, or set it by hand";
            if (explicitList)
                arg_error(kFace, "/set", "the shape '" + s->name + "' cannot be made: " + why,
                          partMissing ? "Leave the look shapes out of `set`, or make each eye its own part and run "
                                        "model.face {detect: true}."
                                      : "Run model.face {\"path\":\"" + rel +
                                            "\",\"detect\":true}, then model.morph.face again.");
            skip(s->name, why);
            continue;
        }
        if (existing >= 0 && is_face_entry(before.morphs[std::size_t(existing)]) && !replace) {
            skip(s->name, "already a face target of the document (replace: true makes it again)");
            alreadyThere = true;
            continue;
        }
        // a shape that moves no vertex (a landmark whose region holds none of the head) is not written
        Json from = Json::object({{"generator", "face"}, {"shape", s->name}});
        const std::string nm = s->name;
        auto made = face_morph_make({projectDir, before, base, from, nm});
        if (!made.ok()) {
            if (explicitList) fail("invalid_morph", made.error().message, made.error().hint);
            skip(s->name, made.error().message);
            continue;
        }
        bool moves = false;
        for (float v : made->positions)
            if (v != 0.0f) {
                moves = true;
                break;
            }
        if (!moves) {
            const std::string why = "it moves no vertex of the model: its landmark's region holds none of the head's "
                                    "vertices at that size (the head is the "
                                    "parts named head, face or skull, or with a whole word like eye, mouth, jaw; name "
                                    "the head part `head` when the "
                                    "face is in the body's mesh)";
            if (explicitList)
                arg_error(kFace, "/set", "the shape '" + s->name + "' " + why,
                          "Check the landmark's `at` and `radius` with model.face (a radius too small or a point off "
                          "the surface).");
            skip(s->name, why);
            continue;
        }
        plans.push_back({s, existing});
    }
    if (plans.empty() && !alreadyThere) {
        std::string reasons;
        for (const Json& s : skipped)
            reasons +=
                (reasons.empty() ? "" : "; ") + s["name"].get<std::string>() + ": " + s["why"].get<std::string>();
        arg_error(kFace, "/set",
                  "no face shape can be made from this document" +
                      (reasons.empty() ? std::string() : " (" + reasons + ")"),
                  "Run model.face {\"path\":\"" + rel +
                      "\",\"detect\":true}; the shapes need the eye, brow, nose, mouth and jaw landmarks.");
    }

    // the entries
    Json morphs = json.contains("morphs") && json["morphs"].is_array() ? json["morphs"] : Json::array();
    for (const Plan& p : plans) {
        Json from = Json::object({{"generator", "face"}, {"shape", p.shape->name}});
        if (strength != 1.0) from["strength"] = strength;
        if (p.existing >= 0) {
            morphs[std::size_t(p.existing)]["from"] = from;
        } else {
            morphs.push_back(Json::object({{"name", p.shape->name}, {"from", from}}));
        }
    }
    if (int(morphs.size()) > kMorphMaxTargets)
        arg_error(
            kFace, "/set",
            "the document would have " + std::to_string(morphs.size()) + " morph targets, over the " +
                std::to_string(kMorphMaxTargets) + " the renderer keeps",
            "Make fewer shapes (set: \"visemes\" or a list of names) or model.morph.remove targets you do not use.");

    Json result = Json::object({{"path", rel}, {"changed", false}});
    Json targets = Json::array();
    std::vector<std::string> steps;
    ModelDoc doc = before;
    if (!plans.empty()) {
        json["morphs"] = morphs;
        doc = parse_document(json, rel, true);
        reject_merge_with_morphs(kFace, doc, rel);
        auto eval = evaluate_model_morphs(projectDir, rel, doc, base, {}, &json);
        if (!eval.ok())
            throw CommandError("invalid_morph", eval.error().message + " Nothing was written.", eval.error().hint,
                               Json::object({{"path", rel}}));
        for (const Plan& p : plans)
            for (const ModelMorphInfo& info : eval->info)
                if (info.name == p.shape->name) {
                    Json t = Json::object({{"name", info.name},
                                           {"movedVertices", info.movedVertices},
                                           {"maxDisplacement", info.maxDisplacement},
                                           {"group", p.shape->group},
                                           {"how", p.shape->how}});
                    if (p.existing >= 0) t["replaced"] = true;
                    if (p.shape->channel == FaceChannel::blinkL || p.shape->channel == FaceChannel::blinkR) {
                        const ModelFaceLandmark* e =
                            doc.face->find(p.shape->channel == FaceChannel::blinkL ? "eyeL" : "eyeR");
                        t["how"] = (e && e->part)
                                       ? "the eyeball part '" + *e->part +
                                             "' is squashed towards its middle line (the model has no lid geometry)"
                                       : "the upper lid region of the head's surface comes down to the lower lid line "
                                         "(no eye part)";
                    }
                    targets.push_back(t);
                }
        result["changed"] = !dryRun;
        if (dryRun) {
            result["dryRun"] = true;
            result["wouldChange"] = true;
            steps.push_back("Nothing was written (dryRun). Run it again without dryRun to add these targets.");
        } else {
            write_and_bake(projectDir, rel, json, a, result, steps);
        }
    }
    result["targets"] = targets;
    result["skipped"] = skipped;
    result["count"] = doc.morphs.size();
    std::vector<std::string> names;
    for (const ModelMorph& m : doc.morphs) names.push_back(m.name);
    const FaceMorphBudget budget = face_morph_budget(names);
    result["budgets"] = budgets_json(doc.morphs.size());
    result["budget"] = face_morph_budget_json(budget);
    if (!budget.note.empty()) steps.push_back(budget.note);
    if (!plans.empty() && !dryRun)
        steps.push_back(
            "Speak with a LipSync component and move the face with the Face component: they find these targets by name "
            "(docs/animation/ANIMATION_FACES.md).");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_model_morph_face_command(CommandRegistry& registry, const std::string& projectDir) {
    register_face_morph_generator();
    CommandInfo info;
    info.name = kFace;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Make the face morph targets of a model (blinks, brows, jaw, smile, mouth, look and the 14 visemes) "
                   "from its face landmarks, "
                   "ready for LipSync and Face.";
    info.description =
        "Adds the face shapes to the document's `morphs` section as `{generator: \"face\", shape}` entries, evaluated "
        "against the model "
        "before anything is written, and bakes an existing .glb again. It never touches hand-made morphs and rejects a "
        "model with "
        "gameReady `merge` before writing. Example: {\"path\":\"assets/models/hero.model.json\"}. More: "
        "docs/MODELING.md, "
        "\"Face morph targets\"." FA_COMMAND_DETAILS " The shapes are region moves around the `face` landmarks "
        "(model.face {detect: true} makes them) with a smooth falloff along the face's forward and up: blinkL/R, "
        "squintL/R, browUpL/R, "
        "browDown, browInnerUp, jawOpen (the head's vertices below the mouth line turn about the jaw hinge; a neck "
        "that is its own part never moves), smile, "
        "frown, mouthRound, mouthWide, sneer, cheekPuff, lookLeft/Right/Up/Down (only when the eyes are separate "
        "parts; otherwise "
        "skipped), and viseme_pp, viseme_aa... (14: each is the blend of the mouth shapes the visemes table gives, so "
        "a viseme and its "
        "channels agree; `sil` is the rest shape). The names are the ones LipSync and Face find. `set` is \"all\" "
        "(default), "
        "\"expressions\", \"visemes\", \"eyes\" or a list of shape names; a shape whose landmark is missing is skipped "
        "with the reason "
        "(an explicit name is an error naming the landmark and model.face). It never touches hand-made morphs: a name "
        "that is one is an "
        "error unless `replace: true`, which also makes face targets again (`strength` above 0, up to 4, written into "
        "the entry). Returns per "
        "target the vertices it moves and the longest move in metres, the skipped shapes with why, and the budget: all "
        "targets against "
        "each graphics preset's maxActiveMorphTargets, and the targets a speaking face shows at once (up to 3 visemes, "
        "the mood, the "
        "blinks, the looks) with a note when a preset cannot show them all. A model with gameReady `merge` cannot "
        "carry morphs and is "
        "rejected before writing. `dryRun` writes nothing.";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path"})},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"path",
                Json::object(
                    {{"type", "string"},
                     {"description",
                      "The model document, project-relative, under assets/, ending in .model.json; it needs a `face` "
                      "section (model.face)."}})},
               {"set",
                Json::object(
                    {{"oneOf",
                      Json::array(
                          {Json::object(
                               {{"type", "string"}, {"enum", Json::array({"all", "expressions", "visemes", "eyes"})}}),
                           Json::object(
                               {{"type", "array"}, {"items", Json::object({{"type", "string"}})}, {"minItems", 1}})})},
                     {"default", "all"},
                     {"description",
                      "Which shapes: \"all\", \"expressions\" (brows, jaw, mouth, nose, cheeks), \"visemes\" (14), "
                      "\"eyes\" (blinks, squints, looks) or a list of shape names (blinkL, jawOpen, viseme_aa...)."}})},
               {"strength",
                Json::object({{"type", "number"},
                              {"exclusiveMinimum", 0},
                              {"maximum", 4},
                              {"default", 1},
                              {"description", "How far every shape goes: 1 is the natural size, 0.5 half of it."}})},
               {"replace",
                Json::object(
                    {{"type", "boolean"},
                     {"default", false},
                     {"description",
                      "Make again the face targets that exist, and overwrite a hand-made morph of the same name. "
                      "Without it an existing face target is skipped and a hand-made one is an error."}})},
               {"bake", Json::object({{"type", "boolean"},
                                      {"default", true},
                                      {"description", "Bake an existing .glb again after the change (without it the "
                                                      ".glb is stale until model.bake)."}})},
               {"dryRun", Json::object({{"type", "boolean"},
                                        {"default", false},
                                        {"description", "Evaluate and report, write nothing."}})}})}});
    mark_paths(info.inputSchema, "write", {"path"});
    registry.add(info, [projectDir](const Json& args) {
        return face_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kFace, writes_project()}});
}

}  // namespace fa::assets_detail
