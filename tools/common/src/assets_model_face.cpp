// model.face: the `face` section of a model document (docs/MODELING.md, "Face regions"): find the eyes, mouth, jaw, brows and nose from the
// parts named like them (or from the front of a head part), set or remove landmarks by hand. The section is fa_scene's (model_face.h).
#include <algorithm>
#include <cctype>
#include <cmath>
#include <format>
#include <map>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/model_face.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "model.face";

double round4(double v) { return std::round(v * 1e4) / 1e4; }
Json vec_json(Vec3 v) { return Json::array({round4(v.x), round4(v.y), round4(v.z)}); }

std::string face_doc_path(const std::string& arg) {
    auto norm = fs::normalize_checked(arg);
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/"))
        fail("invalid_argument", "`path` '" + arg + "' is not a model document under assets/.",
             "Model documents live in assets/, e.g. \"assets/models/hero.model.json\".");
    if (!ends_with(to_lower(*norm), kModelDocSuffix))
        fail("invalid_argument", "'" + *norm + "' does not end in .model.json.",
             "Name model documents <name>.model.json, e.g. \"assets/models/hero.model.json\".");
    return *norm;
}

Json issues_json(const std::vector<ModelIssue>& issues) {
    Json list = Json::array();
    for (const ModelIssue& i : issues)
        list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
    return list;
}

// ---- reading the part names ------------------------------------------------------------------------------------------------

// The words of a part name: "eye_L", "EyeBall", "left-eye" -> lowercase words split at non-letters and at lowercase->Uppercase.
std::vector<std::string> words_of(const std::string& name) {
    std::vector<std::string> out;
    std::string cur;
    auto flush = [&] {
        if (!cur.empty()) out.push_back(cur);
        cur.clear();
    };
    for (std::size_t i = 0; i < name.size(); ++i) {
        const unsigned char c = static_cast<unsigned char>(name[i]);
        if (!std::isalnum(c)) {
            flush();
            continue;
        }
        if (std::isupper(c) && i > 0 && std::islower(static_cast<unsigned char>(name[i - 1]))) flush();
        cur += char(std::tolower(c));
    }
    flush();
    return out;
}

bool has_word(const std::vector<std::string>& w, std::initializer_list<const char*> set) {
    for (const std::string& x : w)
        for (const char* s : set)
            if (x == s) return true;
    return false;
}

enum class Kind { None, Eye, Brow, Mouth, Jaw, Nose, Head };

Kind kind_of(const std::vector<std::string>& w) {
    if (has_word(w, {"eyebrow", "eyebrows", "brow", "brows"})) return Kind::Brow;
    if (has_word(w, {"eye", "eyes", "eyeball", "eyeballs", "pupil", "pupils", "iris"})) return Kind::Eye;
    if (has_word(w, {"mouth", "lips", "lip"})) return Kind::Mouth;
    if (has_word(w, {"jaw", "chin", "mandible"})) return Kind::Jaw;
    if (has_word(w, {"nose"})) return Kind::Nose;
    if (has_word(w, {"head", "face", "skull"})) return Kind::Head;
    return Kind::None;
}

// 'l' (left, +X), 'r' (right, -X) or 0
char side_of(const std::vector<std::string>& w) {
    if (has_word(w, {"l", "left"})) return 'l';
    if (has_word(w, {"r", "right"})) return 'r';
    return 0;
}

struct PartPoints {
    std::string name;
    Kind kind = Kind::None;
    char side = 0;
    std::vector<Vec3> pts;
    Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
    void add(Vec3 p) {
        pts.push_back(p);
        lo = min(lo, p);
        hi = max(hi, p);
    }
    Vec3 centre() const { return (lo + hi) * 0.5f; }
    Vec3 size() const { return hi - lo; }
};

struct Box {
    Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
    bool any = false;
    void add(Vec3 p) {
        lo = min(lo, p);
        hi = max(hi, p);
        any = true;
    }
    Vec3 centre() const { return (lo + hi) * 0.5f; }
    Vec3 size() const { return hi - lo; }
};

struct Found {
    ModelFaceLandmark lm;
    std::string source;      // "part" or "geometry"
    std::string confidence;  // "high", "medium" or "low"
    std::string how;         // one line: where it came from
};

int rank_of(const std::string& c) { return c == "high" ? 2 : (c == "medium" ? 1 : 0); }

// The most forward z of the points of `pts` in a window around (x, y): the surface of the face there.
float front_z(const std::vector<Vec3>& pts, float x, float y, float halfX, float halfY, float fallback) {
    float best = -1e30f;
    for (const Vec3& p : pts)
        if (std::fabs(p.x - x) <= halfX && std::fabs(p.y - y) <= halfY) best = std::max(best, p.z);
    return best > -1e29f ? best : fallback;
}

struct Detection {
    std::map<std::string, Found> found;
    std::vector<std::string> notes;
};

// Finds the landmarks from the parts of the evaluated model. See docs/MODELING.md, "Face regions", for the rules.
Detection detect_face(const MeshData& mesh) {
    Detection d;
    std::vector<PartPoints> parts;
    for (const MeshSubmesh& sm : mesh.submeshes) {
        if (sm.part.empty()) continue;
        auto it = std::find_if(parts.begin(), parts.end(), [&](const PartPoints& p) { return p.name == sm.part; });
        if (it == parts.end()) {
            parts.emplace_back();
            it = parts.end() - 1;
            it->name = sm.part;
            const std::vector<std::string> w = words_of(sm.part);
            it->kind = kind_of(w);
            it->side = side_of(w);
        }
        const std::size_t end = std::min<std::size_t>(mesh.indices.size(), std::size_t(sm.start) + sm.count);
        for (std::size_t i = sm.start; i < end; ++i) {
            const std::uint32_t v = mesh.indices[i];
            if (std::size_t(v) * 3 + 2 < mesh.positions.size())
                it->add({mesh.positions[v * 3], mesh.positions[v * 3 + 1], mesh.positions[v * 3 + 2]});
        }
    }
    Box head;
    std::vector<Vec3> headPts;
    std::vector<std::string> headNames;
    for (const PartPoints& p : parts)
        if (p.kind == Kind::Head && !p.pts.empty()) {
            head.add(p.lo);
            head.add(p.hi);
            headPts.insert(headPts.end(), p.pts.begin(), p.pts.end());
            headNames.push_back(p.name);
        }
    // the symmetry plane: the head's, else the middle of the eyes, else the middle of the model
    Box whole;
    for (std::size_t i = 0; i + 2 < mesh.positions.size(); i += 3)
        whole.add({mesh.positions[i], mesh.positions[i + 1], mesh.positions[i + 2]});
    float x0 = head.any ? head.centre().x : whole.centre().x;

    auto add = [&](const char* name, Vec3 at, float radius, std::string part, const char* source,
                   const char* confidence, std::string how) {
        Found f;
        f.lm.name = name;
        f.lm.at = {float(round4(at.x)), float(round4(at.y)), float(round4(at.z))};
        f.lm.radius = std::max(1e-4f, float(round4(radius)));
        if (!part.empty()) f.lm.part = std::move(part);
        f.source = source;
        f.confidence = confidence;
        f.how = std::move(how);
        d.found[name] = std::move(f);
    };

    // a pair (eyes or brows) from parts: sided names, or two parts apart, or one part that spans both sides
    auto pair_from_parts = [&](Kind kind, const char* nameL, const char* nameR) {
        std::vector<const PartPoints*> list;
        for (const PartPoints& p : parts)
            if (p.kind == kind && !p.pts.empty()) list.push_back(&p);
        if (list.empty()) return;
        struct Side {
            Box box;
            std::string part;
            bool named = false;
        };
        Side L, R;
        bool inferred = false;
        for (const PartPoints* p : list) {
            if (p->side) {
                Side& s = p->side == 'l' ? L : R;
                s.box.add(p->lo);
                s.box.add(p->hi);
                if (s.part.empty()) s.part = p->name;
                s.named = true;
            } else if (list.size() == 1 && p->lo.x < x0 - 0.1f * p->size().x && p->hi.x > x0 + 0.1f * p->size().x) {
                inferred = true;  // one part holding both: split at the plane
                for (const Vec3& q : p->pts) (q.x >= x0 ? L : R).box.add(q);
                L.part = R.part = p->name;
            } else {
                inferred = true;
                Side& s = p->centre().x >= x0 ? L : R;
                s.box.add(p->lo);
                s.box.add(p->hi);
                if (s.part.empty()) s.part = p->name;
            }
        }
        const char* conf = (!inferred && L.box.any && R.box.any) ? "high" : "medium";
        auto emit = [&](const char* name, const Side& s) {
            if (!s.box.any) return;
            const float radius = 0.5f * 1.05f * length(s.box.size());
            add(name, s.box.centre(), radius, s.part, "part", conf,
                "from the part '" + s.part + "'" + (inferred ? " (side taken from its position)" : ""));
        };
        emit(nameL, L);
        emit(nameR, R);
        if (L.box.any != R.box.any) {  // one side only: mirror it
            const Side& s = L.box.any ? L : R;
            Vec3 c = s.box.centre();
            c.x = 2 * x0 - c.x;
            const float radius = 0.5f * 1.05f * length(s.box.size());
            add(L.box.any ? nameR : nameL, c, radius, "", "geometry", "low",
                std::string("mirrored across the symmetry plane from the ") + (L.box.any ? nameL : nameR));
        }
    };
    pair_from_parts(Kind::Eye, "eyeL", "eyeR");
    pair_from_parts(Kind::Brow, "browL", "browR");
    if (d.found.count("eyeL") && d.found.count("eyeR") && !head.any)
        x0 = (d.found["eyeL"].lm.at.x + d.found["eyeR"].lm.at.x) * 0.5f;

    auto union_box = [&](Kind kind, std::string& partName) {
        Box b;
        int n = 0;
        for (const PartPoints& p : parts)
            if (p.kind == kind && !p.pts.empty()) {
                b.add(p.lo);
                b.add(p.hi);
                partName = p.name;
                ++n;
            }
        if (n != 1) partName.clear();
        return b;
    };
    {
        std::string part;
        const Box b = union_box(Kind::Mouth, part);
        if (b.any)
            add("mouth", b.centre(), 0.6f * std::max(b.size().x, b.size().y), part, "part", "high",
                "from the parts named like a mouth");
    }
    {
        std::string part;
        const Box b = union_box(Kind::Jaw, part);
        if (b.any) {
            const Vec3 pivot{b.centre().x, b.hi.y, b.lo.z + 0.1f * b.size().z};
            float reach = 0;
            for (const PartPoints& p : parts)
                if (p.kind == Kind::Jaw)
                    for (const Vec3& q : p.pts) reach = std::max(reach, length(q - pivot));
            add("jaw", pivot, 1.1f * reach, part, "part", "medium",
                "pivot at the top and back of the part named like a jaw");
        }
    }
    {
        std::string part;
        const Box b = union_box(Kind::Nose, part);
        if (b.any)
            add("nose", {b.centre().x, b.centre().y, b.hi.z}, 0.6f * std::max(b.size().x, b.size().y), part, "part",
                "high", "the front of the part named like a nose");
    }
    // the rest from the front of the head
    if (head.any) {
        const Vec3 sz = head.size();
        const float W = std::max(sz.x, 1e-4f), H = std::max(sz.y, 1e-4f), D = std::max(sz.z, 1e-4f);
        auto at_front = [&](float x, float y, float inset) {
            const float z = front_z(headPts, x, y, 0.1f * W, 0.05f * H, head.hi.z);
            return Vec3{x, y, z - inset};
        };
        auto from_head = [&](const char* name, Vec3 at, float radius, std::string how) {
            if (d.found.count(name)) return;
            add(name, at, radius, std::string(), "geometry", "low", std::move(how));
        };
        const float eyeY = head.lo.y + 0.6f * H, mouthY = head.lo.y + 0.3f * H, browY = head.lo.y + 0.72f * H,
                    noseY = head.lo.y + 0.45f * H;
        const float eyeDx = 0.2f * W;
        const std::string how = "from the front of the head: ";
        from_head("eyeL", at_front(x0 + eyeDx, eyeY, 0.02f * D), 0.08f * W,
                  how + "eyes at 60% of its height, 20% of its width off the centre");
        from_head("eyeR", at_front(x0 - eyeDx, eyeY, 0.02f * D), 0.08f * W,
                  how + "eyes at 60% of its height, 20% of its width off the centre");
        from_head("browL", at_front(x0 + eyeDx, browY, 0.02f * D), 0.07f * W, how + "brows at 72% of its height");
        from_head("browR", at_front(x0 - eyeDx, browY, 0.02f * D), 0.07f * W, how + "brows at 72% of its height");
        from_head("mouth", at_front(x0, mouthY, 0.02f * D), 0.15f * W, how + "mouth at 30% of its height");
        from_head("nose", at_front(x0, noseY, 0.0f), 0.06f * W, how + "nose at 45% of its height");
        if (!d.found.count("jaw")) {
            const Vec3 pivot{x0, head.lo.y + 0.4f * H, head.centre().z};
            const float zf = front_z(headPts, x0, head.lo.y + 0.1f * H, 0.1f * W, 0.1f * H, head.hi.z);
            const float chin = std::sqrt((zf - pivot.z) * (zf - pivot.z) + 0.4f * H * 0.4f * H);
            from_head("jaw", pivot, 1.3f * chin, how + "hinge at 40% of its height, in the middle of its depth");
        }
        d.notes.push_back(
            "The head part is " + join(headNames, ", ") +
            ": landmarks that came from its geometry are estimates (confidence low), check them with `set`.");
    } else if (d.found.empty()) {
        d.notes.push_back("No part is named like an eye, mouth, jaw, brow, nose or head.");
    }
    return d;
}

Json landmark_json(const ModelFaceLandmark& l) {
    Json o = Json::object({{"at", vec_json(l.at)}, {"radius", round4(l.radius)}});
    if (l.part) o["part"] = *l.part;
    return o;
}

// The `set` of model.face merged over the section: a landmark's fields replace, null removes a field or a landmark.
void merge_set(Json& face, const Json& set) {
    for (auto it = set.begin(); it != set.end(); ++it) {
        if (it.value().is_null()) {
            face.erase(it.key());
        } else if (it.value().is_object() && face.contains(it.key()) && face[it.key()].is_object()) {
            Json one = face[it.key()];
            for (auto f = it.value().begin(); f != it.value().end(); ++f) {
                if (f.value().is_null())
                    one.erase(f.key());
                else
                    one[f.key()] = f.value();
            }
            face[it.key()] = one;
        } else {
            face[it.key()] = it.value();
        }
    }
}

Json model_face_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "", {"path", "detect", "replace", "set", "remove", "bake"});
    const std::string rel = face_doc_path(tooling_detail::arg_string(a, "path", true));
    const bool detect = tooling_detail::arg_bool(a, "detect", false);
    const bool replace = tooling_detail::arg_bool(a, "replace", false);
    if (a.contains("set") && !a["set"].is_object())
        arg_error(
            kCommand, "/set", "`set` must be an object such as {\"mouth\": {\"at\": [0, 1.5, 0.1], \"radius\": 0.03}}.",
            "Keys: " + join(model_face_landmark_names(), ", ") + ", forward, up. A null value removes the entry.");
    if (a.contains("remove") && !(a["remove"].is_array()))
        arg_error(kCommand, "/remove", "`remove` must be a list of landmark names.",
                  "Names: " + join(model_face_landmark_names(), ", ") + ".");
    if (replace && !detect)
        arg_error(kCommand, "/replace",
                  "`replace` needs `detect: true`: it makes detect overwrite landmarks the document already has.",
                  "Example: {\"detect\": true, \"replace\": true}.");
    std::vector<std::string> removeNames;
    if (a.contains("remove"))
        for (std::size_t i = 0; i < a["remove"].size(); ++i) {
            const Json& n = a["remove"][i];
            const std::string at = "/remove/" + std::to_string(i);
            if (!n.is_string())
                arg_error(kCommand, at, "a landmark name must be a string, got " + describe_json_value(n),
                          "Names: " + join(model_face_landmark_names(), ", ") + ".");
            const std::string s = n.get<std::string>();
            if (std::find(model_face_landmark_names().begin(), model_face_landmark_names().end(), s) ==
                model_face_landmark_names().end())
                arg_error(kCommand, at, "'" + s + "' is not a face landmark.",
                          did_you_mean(s, model_face_landmark_names()) +
                              " Names: " + join(model_face_landmark_names(), ", ") + ".");
            removeNames.push_back(s);
        }

    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) {
        const std::vector<std::string> all = list_model_documents(projectDir);
        fail("not_found", "'" + rel + "' does not exist.",
             all.empty() ? "Make one with model.create {\"path\":\"" + rel + "\"}."
                         : did_you_mean(rel, all) + " Model documents: " + join(all, ", ") + ".");
    }
    auto parsed = parse_json(*text, rel);
    if (!parsed.ok())
        fail("invalid_document", parsed.error().message,
             parsed.error().hint.empty() ? "Fix the JSON syntax; schemas/model.schema.json describes the format."
                                         : parsed.error().hint);
    Json json = std::move(*parsed);
    if (!json.is_object())
        fail("invalid_document", rel + ": the document is not an object.",
             "Fix it by hand or write it again with model.create overwrite: true.");

    const Json before = json.contains("face") ? json["face"] : Json();
    Json face = before.is_object() ? before : Json::object();
    std::map<std::string, std::string> source;      // landmark -> manual | part | geometry
    std::map<std::string, std::string> confidence;  // detected ones only
    std::map<std::string, std::string> how;
    for (const std::string& n : model_face_landmark_names())
        if (face.contains(n)) source[n] = "manual";
    std::vector<std::string> notes;
    std::string overall = "high";

    if (detect) {
        ModelDoc doc;
        {
            std::vector<ModelIssue> issues;
            auto d = parse_model_doc(json, rel, &issues);
            if (!d.ok())
                throw CommandError("invalid_document", d.error().message + " Nothing was written.",
                                   d.error().hint.empty() ? "Fix the document first (model.info lists the problems)."
                                                          : d.error().hint,
                                   Json::object({{"path", rel}, {"issues", issues_json(issues)}}));
            doc = std::move(*d);
        }
        ModelBuild build;
        {
            ProjectRootGuard root(projectDir);
            auto built = evaluate_model(doc, model_project_eval_options(projectDir));
            if (!built.ok()) fail("failed", rel + ": " + built.error().message, built.error().hint);
            build = std::move(*built);
        }
        Detection det = detect_face(build.data);
        if (det.found.empty())
            fail("not_found", rel + ": no face region could be found.",
                 "Name the nodes' `part` like what they are (\"head\", \"eye_l\", \"eye_r\", \"mouth\", \"jaw\", "
                 "\"brow_l\", "
                 "\"nose\") with model.edit, or give the landmarks with `set`.");
        notes = det.notes;
        for (const std::string& n : model_face_landmark_names()) {
            auto it = det.found.find(n);
            if (it == det.found.end()) continue;
            if (face.contains(n) && !replace) {
                notes.push_back(n +
                                ": kept as the document has it (`replace: true` overwrites it with the detected one).");
                continue;
            }
            face[n] = landmark_json(it->second.lm);
            source[n] = it->second.source;
            confidence[n] = it->second.confidence;
            how[n] = it->second.how;
            if (rank_of(it->second.confidence) < rank_of(overall)) overall = it->second.confidence;
        }
    }
    if (a.contains("set")) {
        merge_set(face, a["set"]);
        for (auto it = a["set"].begin(); it != a["set"].end(); ++it) {
            source[it.key()] = "manual";
            confidence.erase(it.key());
            how.erase(it.key());
        }
    }
    for (const std::string& n : removeNames) {
        face.erase(n);
        source.erase(n);
        confidence.erase(n);
        how.erase(n);
    }
    if (face.empty())
        json.erase("face");
    else
        json["face"] = face;
    const bool changed = (json.contains("face") ? json["face"] : Json()) != before;

    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(json, rel, &issues);
    if (!doc.ok()) {
        Error e = doc.error();
        if (changed)
            e.message +=
                std::string(e.message.empty() || e.message.back() == '.' ? " " : ". ") + "Nothing was written.";
        throw CommandError("invalid_document", e.message,
                           e.hint.empty() ? "docs/MODELING.md, \"Face regions\", lists the fields of the face section."
                                          : e.hint,
                           Json::object({{"path", rel}, {"issues", issues_json(issues)}}));
    }
    // the parts a landmark names must exist
    if (doc->face) {
        ModelBuild build;
        {
            ProjectRootGuard root(projectDir);
            auto built = evaluate_model(*doc, model_project_eval_options(projectDir));
            if (!built.ok()) fail("failed", rel + ": " + built.error().message, built.error().hint);
            build = std::move(*built);
        }
        std::vector<std::string> names;
        for (const ModelPartInfo& p : build.parts)
            if (!p.part.empty()) names.push_back(p.part);
        for (const ModelFaceLandmark& l : doc->face->landmarks)
            if (l.part && std::find(names.begin(), names.end(), *l.part) == names.end())
                throw CommandError("invalid_document",
                                   "/face/" + l.name + "/part: the model has no part '" + *l.part +
                                       "'. Nothing was written.",
                                   did_you_mean(*l.part, names) + " The parts of the model: " + join(names, ", ") + ".",
                                   Json::object({{"path", rel}}));
    }
    const ModelBakeStatus bakeBefore = model_bake_status(projectDir, rel);
    if (changed) {
        require_usable_manifest(projectDir);
        std::string err;
        if (!tooling_detail::write_file(project_write_file(projectDir, rel), dump_json(json), &err))
            fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
    }

    Json result = Json::object({{"path", rel}, {"changed", changed}});
    Json list = Json::array();
    if (doc->face) {
        for (const ModelFaceLandmark& l : doc->face->landmarks) {
            Json o = landmark_json(l);
            o["name"] = l.name;
            o["source"] = source.count(l.name) ? source[l.name] : "manual";
            if (confidence.count(l.name)) o["confidence"] = confidence[l.name];
            if (how.count(l.name)) o["how"] = how[l.name];
            list.push_back(o);
        }
        result["face"] = model_face_to_json(*doc->face);
    } else {
        result["face"] = Json();
    }
    result["landmarks"] = list;
    if (detect) result["confidence"] = overall;
    if (!notes.empty()) result["notes"] = notes;
    std::vector<std::string> steps;
    if (!doc->face)
        steps.push_back("The model has no face section: model.face {\"path\":\"" + rel +
                        "\",\"detect\":true} fills it.");
    else
        steps.push_back("rig.create / rig.bake add the face bones (jaw, eye_l, eye_r) of these landmarks.");
    // The document's hash is a recipe input of the .glb: a changed document makes an existing .glb stale.
    const bool hadGlb = bakeBefore.state == ModelBakeState::Fresh || bakeBefore.state == ModelBakeState::Stale;
    if (changed && hadGlb && tooling_detail::arg_bool(a, "bake", true)) {
        auto b = bake_model_document(projectDir, rel, {false, false});
        if (!b.ok()) {
            result["bake"] =
                Json::object({{"state", "failed"}, {"message", b.error().message}, {"hint", b.error().hint}});
            steps.push_back("The document was written but could not be baked: " + b.error().message + " " +
                            b.error().hint);
        } else {
            result["bake"] = Json::object({{"state", "baked"}, {"output", b->output}, {"bytes", b->bytes}});
        }
    } else {
        const ModelBakeStatus status = model_bake_status(projectDir, rel);
        result["bake"] = Json::object(
            {{"state", model_bake_state_name(status.state)}, {"output", status.output}, {"reason", status.reason}});
        if (changed && hadGlb)
            steps.push_back("The .glb is stale until it is baked again: model.bake {\"path\":\"" + rel + "\"}.");
    }
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_model_face_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary =
        "Set where a model's eyes, mouth, jaw, brows and nose are (the `face` section of its document): detect them "
        "from the parts or the head's front, set or remove them by hand.";
    info.description =
        "A model document's `face` section holds landmarks in the model's space (+Y up, the face looks towards +Z, "
        "character-left is +X): eyeL, eyeR, mouth, jaw (the hinge of the jaw), browL, browR and nose, each {at: [x, y, "
        "z], "
        "radius, part?}, plus `forward` and `up`. Rig bones (jaw, eye_l, eye_r) and expression tools use them. "
        "`detect: "
        "true` finds them from the parts or the head's front. Example: "
        "{\"path\":\"assets/models/hero.model.json\",\"detect\":true}." FA_COMMAND_DETAILS
        "Detection reads: from the parts named like what they are (eye, eyes, eyeball, pupil, iris, brow, eyebrow, "
        "mouth, "
        "lips, jaw, chin, nose; _l / _r / left / right say the side, one part that spans both sides is split at the "
        "head's plane), and, for what no part gives and when a part named head, face or skull exists, from the head's "
        "front: eyes at 60% of its height and 20% of its width off the centre, brows at 72%, nose at 45%, mouth at "
        "30%, the "
        "jaw hinge at 40% in the middle of its depth. Each landmark reports `source` (part, geometry or manual) and "
        "`confidence` (high: named parts on both sides; medium: inferred sides; low: head geometry, an estimate to "
        "check). "
        "A landmark the document already has is kept (source manual) unless `replace: true`. `set` merges landmarks "
        "({\"mouth\": {\"radius\": 0.04}}; null removes a field or a landmark) and `remove` lists landmarks to drop. "
        "The "
        "document is checked as a whole and a mistake returns every issue with its JSON pointer and writes nothing. "
        "The geometry does not change, but the document does, so an existing .glb is baked again (unless `bake` is "
        "false: it is then stale until model.bake). No picture is returned: model.preview shows the model. "
        "More: docs/MODELING.md, \"Face regions\".";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path"})},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"path",
                Json::object(
                    {{"type", "string"},
                     {"description", "The model document, project-relative, under assets/, ending in .model.json."}})},
               {"detect",
                Json::object({{"type", "boolean"},
                              {"default", false},
                              {"description", "Find the landmarks from the parts named like eye, mouth, jaw, brow, "
                                              "nose or head, else from the head's front geometry."}})},
               {"replace",
                Json::object({{"type", "boolean"},
                              {"default", false},
                              {"description", "With detect: overwrite the landmarks the document already has."}})},
               {"set", Json::object(
                           {{"type", "object"},
                            {"description", "Landmarks to change: {eyeL: {at, radius, part}, ..., forward, up}. Fields "
                                            "merge; a null value removes a field or the landmark."}})},
               {"bake",
                Json::object(
                    {{"type", "boolean"},
                     {"default", true},
                     {"description",
                      "Bake an existing .glb again after a change (the document's hash is part of its recipe)."}})},
               {"remove",
                Json::object(
                    {{"type", "array"},
                     {"items", Json::object({{"type", "string"}})},
                     {"description", "Landmark names to remove: eyeL, eyeR, mouth, jaw, browL, browR, nose."}})}})}});
    mark_paths(info.inputSchema, "write", {"path"});
    registry.add(info, [projectDir](const Json& args) {
        return model_face_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;  // capability.h: changes the document's face section
    declare_command_capabilities(registry, {{kCommand, writes_project()}});
}

}  // namespace fa::assets_detail
