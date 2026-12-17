// The `face` section of a model document: reading it with teaching errors, writing it back, and its JSON schema.
#include "fa/scene/model_face.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/strings.h"
#include "fa/scene/model_doc.h"

namespace fa {

namespace {

const std::vector<std::string>& section_keys() {
    static const std::vector<std::string> v = {"eyeL",  "eyeR", "mouth",   "jaw", "browL",
                                               "browR", "nose", "forward", "up"};
    return v;
}
const std::vector<std::string>& landmark_keys() {
    static const std::vector<std::string> v = {"at", "radius", "part"};
    return v;
}

double round6(double v) { return std::round(v * 1e6) / 1e6; }

std::optional<Vec3> read_vec3(const Json& v) {
    if (!v.is_array() || v.size() != 3) return std::nullopt;
    float c[3];
    for (std::size_t i = 0; i < 3; ++i) {
        if (!v[i].is_number()) return std::nullopt;
        const double d = v[i].get<double>();
        if (!std::isfinite(d) || std::fabs(d) > 1e6) return std::nullopt;
        c[i] = float(d);
    }
    return Vec3{c[0], c[1], c[2]};
}

Json vec_json(Vec3 v) { return Json::array({round6(v.x), round6(v.y), round6(v.z)}); }

}  // namespace

const std::vector<std::string>& model_face_landmark_names() {
    static const std::vector<std::string> v = {"eyeL", "eyeR", "mouth", "jaw", "browL", "browR", "nose"};
    return v;
}

const ModelFaceLandmark* ModelFace::find(std::string_view name) const {
    for (const ModelFaceLandmark& l : landmarks)
        if (l.name == name) return &l;
    return nullptr;
}

std::optional<ModelFace> parse_model_face(const Json& json, std::vector<ModelIssue>& issues) {
    const std::size_t before = issues.size();
    auto err = [&](std::string pointer, std::string message, std::string hint) {
        issues.push_back({std::move(pointer), std::move(message), std::move(hint)});
    };
    if (!json.is_object()) {
        err("/face",
            "face must be an object like {\"eyeL\": {\"at\": [0.03, 1.6, 0.1], \"radius\": 0.02}}, got " +
                describe_json_value(json),
            "Leave it out when the model has no face. `model.face {detect: true}` fills it; docs/MODELING.md, \"Face "
            "regions\".");
        return std::nullopt;
    }
    ModelFace face;
    for (auto it = json.begin(); it != json.end(); ++it)
        if (std::find(section_keys().begin(), section_keys().end(), it.key()) == section_keys().end())
            err("/face/" + it.key(), "\"" + it.key() + "\" is not a landmark or a field of the face section",
                did_you_mean(it.key(), section_keys()) + " Landmarks: " + join(model_face_landmark_names(), ", ") +
                    "; fields: forward, up.");
    for (const std::string& name : model_face_landmark_names()) {
        auto it = json.find(name);
        if (it == json.end()) continue;
        const std::string at = "/face/" + name;
        if (!it->is_object()) {
            err(at,
                name + " must be an object like {\"at\": [x, y, z], \"radius\": 0.02}, got " + describe_json_value(*it),
                "`at` is a point of the model's space in metres; `radius` how far the region reaches.");
            continue;
        }
        ModelFaceLandmark l;
        l.name = name;
        for (auto k = it->begin(); k != it->end(); ++k)
            if (std::find(landmark_keys().begin(), landmark_keys().end(), k.key()) == landmark_keys().end())
                err(at + "/" + k.key(), "\"" + k.key() + "\" is not a field of a face landmark",
                    did_you_mean(k.key(), landmark_keys()) + " Fields: at, radius, part.");
        bool ok = true;
        if (auto a = it->find("at"); a == it->end()) {
            err(at + "/at", name + " has no `at`", "Give the point in model space: \"at\": [x, y, z].");
            ok = false;
        } else if (auto v = read_vec3(*a)) {
            l.at = *v;
        } else {
            err(at + "/at", "at must be [x, y, z] with finite numbers, got " + describe_json_value(*a),
                "Metres, in the model's space (+Y up, the face looks towards +Z, character-left is +X).");
            ok = false;
        }
        if (auto r = it->find("radius"); r == it->end()) {
            err(at + "/radius", name + " has no `radius`",
                "Give how far the region reaches in metres, e.g. \"radius\": 0.02.");
            ok = false;
        } else if (!r->is_number() || !std::isfinite(r->get<double>()) || r->get<double>() <= 0 ||
                   r->get<double>() > 1e4) {
            err(at + "/radius", "radius must be a number above 0, got " + describe_json_value(*r),
                "Use metres: about 0.01 to 0.03 for an eye, a few centimetres for a mouth or a jaw.");
            ok = false;
        } else {
            l.radius = float(r->get<double>());
        }
        if (auto p = it->find("part"); p != it->end()) {
            if (!p->is_string() || p->get<std::string>().empty()) {
                err(at + "/part", "part must be a part name, got " + describe_json_value(*p),
                    "Name a `part` of a node of this document, or leave `part` out.");
                ok = false;
            } else {
                l.part = p->get<std::string>();
            }
        }
        if (ok) face.landmarks.push_back(std::move(l));
    }
    auto direction = [&](const char* key, Vec3 def, Vec3& out) {
        auto it = json.find(key);
        if (it == json.end()) {
            out = def;
            return;
        }
        auto v = read_vec3(*it);
        if (!v) {
            err(std::string("/face/") + key,
                std::string(key) + " must be [x, y, z] with finite numbers, got " + describe_json_value(*it),
                "A direction such as [0, 0, 1].");
            return;
        }
        const float len = length(*v);
        if (len < 1e-6f) {
            err(std::string("/face/") + key, std::string(key) + " is the zero vector",
                "Give a direction such as [0, 0, 1].");
            return;
        }
        out = *v * (1.0f / len);
    };
    direction("forward", Vec3{0, 0, 1}, face.forward);
    direction("up", Vec3{0, 1, 0}, face.up);
    if (std::fabs(dot(face.forward, face.up)) > 0.99f)
        err("/face/up", "forward and up point the same way (or opposite ways)",
            "`forward` is where the face looks ([0, 0, 1]), `up` the top of the head ([0, 1, 0]): they must differ.");
    if (face.landmarks.empty() && issues.size() == before)
        err("/face", "the face section has no landmark",
            "Give at least one of " + join(model_face_landmark_names(), ", ") + ", or leave the section out.");
    if (json.contains("browL") || json.contains("browR")) {
        std::vector<std::string> missing;
        for (const char* eye : {"eyeL", "eyeR"})
            if (!json.contains(eye)) missing.push_back(eye);
        if (!missing.empty())
            err("/face/" + missing[0], "the brows are given but " + join(missing, " and ") + " is missing",
                "A brow is placed relative to its eye: add the missing eye landmark, or remove the brows.");
    }
    if (issues.size() != before) return std::nullopt;
    return face;
}

Json model_face_to_json(const ModelFace& face) {
    Json out = Json::object();
    for (const ModelFaceLandmark& l : face.landmarks) {
        Json o = Json::object({{"at", vec_json(l.at)}, {"radius", round6(l.radius)}});
        if (l.part) o["part"] = *l.part;
        out[l.name] = std::move(o);
    }
    out["forward"] = vec_json(face.forward);
    out["up"] = vec_json(face.up);
    return out;
}

ModelFace model_face_translated(const ModelFace& face, Vec3 offset) {
    ModelFace out = face;
    for (ModelFaceLandmark& l : out.landmarks) l.at = l.at + offset;
    return out;
}

Json model_face_schema() {
    auto vec = [](const char* doc) {
        return Json::object({{"type", "array"},
                             {"items", Json::object({{"type", "number"}})},
                             {"minItems", 3},
                             {"maxItems", 3},
                             {"description", doc}});
    };
    auto landmark = [&](const char* doc) {
        return Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"required", Json::array({"at", "radius"})},
             {"description", doc},
             {"properties",
              Json::object(
                  {{"at", vec("The landmark's point in the model's space, metres.")},
                   {"radius",
                    Json::object({{"type", "number"},
                                  {"exclusiveMinimum", 0},
                                  {"description", "How far the region reaches around `at`, metres (above 0)."}})},
                   {"part", Json::object({{"type", "string"},
                                          {"description", "A part of this document that is the region (an eyeball). "
                                                          "Left out: the region is the sphere."}})}})}});
    };
    return Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"minProperties", 1},
         {"description",
          "Where the face is, for the tools that make expressions (rig face bones, morph targets, look-at): "
          "landmarks in the model's space (+Y up, the face looks towards +Z, character-left is +X). `model.face` fills "
          "it. The brows need both eyes."},
         {"properties",
          Json::object(
              {{"eyeL", landmark("The character's left eye (larger x): the pivot of the eye bone and the "
                                 "vertices it moves.")},
               {"eyeR", landmark("The character's right eye.")},
               {"mouth", landmark("The centre of the mouth opening; the jaw bone moves what is below its line.")},
               {"jaw", landmark("The pivot of the jaw (the hinge, near the ear) and how far the jaw reaches.")},
               {"browL", landmark("The left brow.")},
               {"browR", landmark("The right brow.")},
               {"nose", landmark("The tip of the nose (optional).")},
               {"forward", vec("Unit direction the face looks. Default [0, 0, 1].")},
               {"up", vec("Unit direction of the top of the head. Default [0, 1, 0].")}})}});
}

}  // namespace fa
