// The face morph generator (fa/tooling/model_morph_face.h): region moves from the `face` landmarks of a model document.
#include "fa/tooling/model_morph_face.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <set>

#include "fa/core/strings.h"

namespace fa {

namespace {

// ------------------------------------------------------------------------------------------------------------- the shapes --

constexpr float kLookAngle = 0.35f;  // radians (20 degrees) of a full look
constexpr float kJawAngle = 0.35f;   // radians of a fully open jaw
constexpr double kRound = 1e5;       // deltas are rounded to 0.01 mm so the last digit of a float does not show

std::string look_name(int look) {
    static const char* names[] = {"", "lookLeft", "lookRight", "lookUp", "lookDown"};
    return names[look];
}

std::vector<std::string> channel_landmarks(FaceChannel c) {
    switch (c) {
        case FaceChannel::blinkL:
        case FaceChannel::squintL: return {"eyeL"};
        case FaceChannel::blinkR:
        case FaceChannel::squintR: return {"eyeR"};
        case FaceChannel::browUpL: return {"browL"};
        case FaceChannel::browUpR: return {"browR"};
        case FaceChannel::browDown:
        case FaceChannel::browInnerUp: return {"browL", "browR"};
        case FaceChannel::jawOpen: return {"jaw"};
        case FaceChannel::sneer: return {"nose"};
        case FaceChannel::smile:
        case FaceChannel::frown:
        case FaceChannel::mouthRound:
        case FaceChannel::mouthWide:
        case FaceChannel::cheekPuff: return {"mouth"};
        default: return {};
    }
}

const char* channel_how(FaceChannel c) {
    switch (c) {
        case FaceChannel::blinkL:
            return "the left upper lid closes down to the lower lid (an eyeball part is squashed to its middle line)";
        case FaceChannel::blinkR:
            return "the right upper lid closes down to the lower lid (an eyeball part is squashed to its middle line)";
        case FaceChannel::squintL: return "the left lower lid and cheek rise, the upper lid lowers a little";
        case FaceChannel::squintR: return "the right lower lid and cheek rise, the upper lid lowers a little";
        case FaceChannel::browUpL: return "the left brow rises, more at its outer end";
        case FaceChannel::browUpR: return "the right brow rises, more at its outer end";
        case FaceChannel::browDown: return "both brows go down and towards each other";
        case FaceChannel::browInnerUp: return "the inner ends of both brows rise";
        case FaceChannel::jawOpen:
            return "the jaw below the mouth line turns about its hinge (the head's vertices only; a neck that is its "
                   "own part never moves)";
        case FaceChannel::smile: return "both mouth corners go up and out";
        case FaceChannel::frown: return "both mouth corners go down";
        case FaceChannel::mouthRound: return "the lips pull in from the sides and push forward";
        case FaceChannel::mouthWide: return "both mouth corners stretch sideways";
        case FaceChannel::sneer: return "the nose and the upper lip rise";
        case FaceChannel::cheekPuff: return "both cheeks swell outward";
        default: return "";
    }
}

std::vector<FaceMorphShape> build_shapes() {
    std::vector<FaceMorphShape> out;
    auto channel = [&](FaceChannel c, const char* group) {
        FaceMorphShape s;
        s.name = std::string(face_channel_name(c));
        s.group = group;
        s.channel = c;
        s.landmarks = channel_landmarks(c);
        s.how = channel_how(c);
        out.push_back(std::move(s));
    };
    auto look = [&](int l, const char* how) {
        FaceMorphShape s;
        s.name = look_name(l);
        s.group = "eyes";
        s.look = l;
        s.channel = l <= 2 ? FaceChannel::lookX : FaceChannel::lookY;
        s.landmarks = {"eyeL", "eyeR"};
        s.how = how;
        out.push_back(std::move(s));
    };
    channel(FaceChannel::blinkL, "eyes");
    channel(FaceChannel::blinkR, "eyes");
    channel(FaceChannel::squintL, "eyes");
    channel(FaceChannel::squintR, "eyes");
    look(1, "the eyeball parts turn to the character's left (only when the eyes are separate parts)");
    look(2, "the eyeball parts turn to the character's right (only when the eyes are separate parts)");
    look(3, "the eyeball parts turn up (only when the eyes are separate parts)");
    look(4, "the eyeball parts turn down (only when the eyes are separate parts)");
    for (FaceChannel c : {FaceChannel::browUpL, FaceChannel::browUpR, FaceChannel::browDown, FaceChannel::browInnerUp,
                          FaceChannel::jawOpen, FaceChannel::smile, FaceChannel::frown, FaceChannel::mouthRound,
                          FaceChannel::mouthWide, FaceChannel::sneer, FaceChannel::cheekPuff})
        channel(c, "expressions");
    for (int i = 1; i < kVisemeCount; ++i) {
        const Viseme v = Viseme(i);
        FaceMorphShape s;
        s.name = std::string(viseme_morph_name(v));
        s.group = "visemes";
        s.isViseme = true;
        s.viseme = v;
        const FaceWeights& w = viseme_channel_weights(v);
        std::string how = "the mouth shape of '" + std::string(viseme_name(v)) + "': ";
        bool jaw = false, mouth = false, first = true;
        for (int c = 0; c < kFaceChannelCount; ++c) {
            if (w[std::size_t(c)] <= 0.0f) continue;
            const FaceChannel fc = FaceChannel(c);
            if (fc == FaceChannel::jawOpen)
                jaw = true;
            else
                mouth = true;
            how += (first ? "" : ", ") + std::string(face_channel_name(fc)) + " x" +
                   std::to_string(int(std::lround(double(w[std::size_t(c)]) * 100))) + "%";
            first = false;
        }
        if (jaw) s.landmarks.push_back("jaw");
        if (mouth) s.landmarks.push_back("mouth");
        s.how = how;
        out.push_back(std::move(s));
    }
    return out;
}

// ------------------------------------------------------------------------------------------------------------ the geometry --

enum class Falloff { smooth, linear, narrow };

float smooth01(float t) {
    t = std::clamp(t, 0.0f, 1.0f);
    return t * t * (3.0f - 2.0f * t);
}

// The falloff at distance `d` of a region of radius `r`: 1 at the centre, 0 at the radius.
float fall(float d, float r, Falloff mode) {
    if (r <= 0.0f) return 0.0f;
    const float t = std::clamp(1.0f - d / r, 0.0f, 1.0f);
    switch (mode) {
        case Falloff::linear: return t;
        case Falloff::narrow: return smooth01(t) * smooth01(t);
        default: return smooth01(t);
    }
}

Vec3 rotate(Vec3 v, Vec3 k, float angle) {
    const float c = std::cos(angle), s = std::sin(angle);
    return v * c + cross(k, v) * s + k * (dot(k, v) * (1.0f - c));
}

// The words of a part name ("eye_L", "EyeBall", "left-eye", "head1" -> eye, l / eye, ball / left, eye / head): lowercase, split at
// non-alphanumerics (a digit is a separator too: Blender numbers its copies) and at lowercase->Uppercase (the way model.face reads
// part names, so `clip`, `machine` or `headphones` are not a lip, a chin or a head).
bool has_word(const std::string& name, std::initializer_list<const char*> words) {
    std::vector<std::string> parts;
    std::string cur;
    auto flush = [&] {
        if (!cur.empty()) parts.push_back(cur);
        cur.clear();
    };
    for (std::size_t i = 0; i < name.size(); ++i) {
        const unsigned char ch = static_cast<unsigned char>(name[i]);
        if (!std::isalpha(ch)) {
            flush();
            continue;
        }
        if (std::isupper(ch) && i > 0 && std::islower(static_cast<unsigned char>(name[i - 1]))) flush();
        cur += char(std::tolower(ch));
    }
    flush();
    for (const std::string& x : parts)
        for (const char* w : words)
            if (x == w) return true;
    return false;
}

struct Ctx {
    const ModelBuild& base;
    const ModelFace& face;
    std::size_t n = 0;
    Vec3 s{1, 0, 0}, u{0, 1, 0}, f{0, 0, 1};  // the character's left, up and forward
    std::vector<char> head;                   // the vertices the face shapes may move (the head's, never the neck's)
    Falloff mode = Falloff::smooth;

    Vec3 pos(std::size_t i) const {
        return {base.data.positions[3 * i], base.data.positions[3 * i + 1], base.data.positions[3 * i + 2]};
    }
    const ModelFaceLandmark& lm(const char* name) const { return *face.find(name); }
    bool has_part(const std::string& part) const {
        for (const MeshSubmesh& sm : base.data.submeshes)
            if (sm.part == part && sm.count > 0) return true;
        return false;
    }
    // The vertices of the triangles of `part`.
    std::vector<char> part_mask(const std::string& part) const {
        std::vector<char> m(n, 0);
        for (const MeshSubmesh& sm : base.data.submeshes) {
            if (sm.part != part) continue;
            const std::size_t end = std::min<std::size_t>(base.data.indices.size(), std::size_t(sm.start) + sm.count);
            for (std::size_t k = sm.start; k < end; ++k)
                if (base.data.indices[k] < n) m[base.data.indices[k]] = 1;
        }
        return m;
    }
};

// The vertices that belong to the head: the parts with a whole word of a head, face, eye, mouth, jaw, brow or nose in their name. A model
// with no such part (one unnamed mesh) is all head.
std::vector<char> head_mask(const Ctx& c) {
    std::vector<char> m(c.n, 0);
    bool any = false;
    for (const MeshSubmesh& sm : c.base.data.submeshes) {
        if (!has_word(sm.part, {"head",  "face",   "skull",  "jaw",     "chin",     "mandible", "mouth",   "lip",
                                "lips",  "tooth",  "teeth",  "tongue",  "brow",     "brows",    "eyebrow", "eyebrows",
                                "nose",  "eye",    "eyes",   "eyeball", "eyeballs", "pupil",    "pupils",  "iris",
                                "cheek", "cheeks", "eyelid", "eyelids", "eyelash",  "eyelashes"}))
            continue;
        any = true;
        const std::size_t end = std::min<std::size_t>(c.base.data.indices.size(), std::size_t(sm.start) + sm.count);
        for (std::size_t k = sm.start; k < end; ++k)
            if (c.base.data.indices[k] < c.n) m[c.base.data.indices[k]] = 1;
    }
    if (!any) std::fill(m.begin(), m.end(), char(1));
    return m;
}

struct Out {
    std::vector<float>& d;
    void add(std::size_t i, Vec3 v) {
        d[3 * i] += v.x;
        d[3 * i + 1] += v.y;
        d[3 * i + 2] += v.z;
    }
};

float side_sign(bool left) { return left ? 1.0f : -1.0f; }

// Adds `amount` x the delta of channel `ch` (or of the look `look`, 1..4) to `out`.
void add_channel(const Ctx& c, FaceChannel ch, int look, float amount, Out out) {
    if (amount <= 0.0f) return;
    const Vec3 s = c.s, u = c.u, f = c.f;
    auto each_head = [&](auto&& fn) {
        for (std::size_t i = 0; i < c.n; ++i)
            if (c.head[i]) fn(i, c.pos(i));
    };
    // regions around the mouth corners
    auto corner_shape = [&](auto&& fn) {
        const ModelFaceLandmark& m = c.lm("mouth");
        const float mr = m.radius;
        for (bool left : {true, false}) {
            const float sg = side_sign(left);
            const Vec3 cc = m.at + s * (sg * 0.6f * mr);
            const float rr = 0.55f * mr;
            each_head([&](std::size_t i, Vec3 p) {
                const Vec3 d = p - cc;
                const float w = fall(length(d), rr, c.mode);
                if (w <= 0.0f || dot(d, f) < -mr) return;
                fn(i, sg, w, mr);
            });
        }
    };
    switch (ch) {
        case FaceChannel::blinkL:
        case FaceChannel::blinkR: {
            const ModelFaceLandmark& e = c.lm(ch == FaceChannel::blinkL ? "eyeL" : "eyeR");
            if (e.part && c.has_part(*e.part)) {
                // no lid geometry: the eyeball part is squashed towards its middle line, its front most
                const std::vector<char> m = c.part_mask(*e.part);
                float rz = 1e-4f;
                for (std::size_t i = 0; i < c.n; ++i)
                    if (m[i]) rz = std::max(rz, std::fabs(dot(c.pos(i) - e.at, f)));
                for (std::size_t i = 0; i < c.n; ++i) {
                    if (!m[i]) continue;
                    const Vec3 d = c.pos(i) - e.at;
                    const float wf = std::clamp(0.5f + 0.5f * dot(d, f) / rz, 0.0f, 1.0f);
                    out.add(i, u * (-dot(d, u) * 0.85f * wf * amount));
                }
            } else {
                // the upper lid region comes down to the lower lid line
                const float r = e.radius, lid = -0.35f * r;
                each_head([&](std::size_t i, Vec3 p) {
                    const Vec3 d = p - e.at;
                    const float w = fall(length(d), r, c.mode);
                    const float du = dot(d, u);
                    if (w <= 0.0f || dot(d, f) < -0.25f * r || du <= lid) return;
                    out.add(i, u * (-(du - lid) * 0.9f * w * amount));
                });
            }
            break;
        }
        case FaceChannel::squintL:
        case FaceChannel::squintR: {
            const ModelFaceLandmark& e = c.lm(ch == FaceChannel::squintL ? "eyeL" : "eyeR");
            const float r = 1.5f * e.radius;
            each_head([&](std::size_t i, Vec3 p) {
                const Vec3 d = p - e.at;
                const float w = fall(length(d), r, c.mode);
                if (w <= 0.0f || dot(d, f) < -0.25f * r) return;
                const float lift = dot(d, u) < 0.0f ? 0.3f * e.radius : -0.15f * e.radius;
                out.add(i, u * (lift * w * amount));
            });
            break;
        }
        case FaceChannel::browUpL:
        case FaceChannel::browUpR: {
            const bool left = ch == FaceChannel::browUpL;
            const ModelFaceLandmark& b = c.lm(left ? "browL" : "browR");
            each_head([&](std::size_t i, Vec3 p) {
                const Vec3 d = p - b.at;
                const float w = fall(length(d), b.radius, c.mode);
                if (w <= 0.0f || dot(d, f) < -b.radius) return;
                const float outer = std::clamp(0.7f + 0.3f * side_sign(left) * dot(d, s) / b.radius, 0.4f, 1.0f);
                out.add(i, u * (0.6f * b.radius * w * outer * amount));
            });
            break;
        }
        case FaceChannel::browDown:
        case FaceChannel::browInnerUp: {
            for (bool left : {true, false}) {
                const ModelFaceLandmark& b = c.lm(left ? "browL" : "browR");
                const float sg = side_sign(left);
                each_head([&](std::size_t i, Vec3 p) {
                    const Vec3 d = p - b.at;
                    const float w = fall(length(d), b.radius, c.mode);
                    if (w <= 0.0f || dot(d, f) < -b.radius) return;
                    if (ch == FaceChannel::browDown) {
                        out.add(i, (u * -0.45f + s * (-sg * 0.25f)) * (b.radius * w * amount));
                    } else {
                        const float inner = std::clamp(0.5f - sg * dot(d, s) / (2.0f * b.radius), 0.0f, 1.0f);
                        out.add(i, u * (0.6f * b.radius * w * inner * amount));
                    }
                });
            }
            break;
        }
        case FaceChannel::jawOpen: {
            const ModelFaceLandmark& j = c.lm("jaw");
            const ModelFaceLandmark* m = c.face.find("mouth");
            if (j.part && c.has_part(*j.part)) {
                const std::vector<char> pm = c.part_mask(*j.part);
                for (std::size_t i = 0; i < c.n; ++i)
                    if (pm[i]) {
                        const Vec3 d = c.pos(i) - j.at;
                        out.add(i, rotate(d, s, kJawAngle * amount) - d);
                    }
                break;
            }
            const float lineU = dot(m ? m->at : j.at, u);
            const float lineFade = m ? m->radius : 0.25f * j.radius;
            each_head([&](std::size_t i, Vec3 p) {
                const Vec3 d = p - j.at;
                // full weight up to 0.7 of the radius (the chin sits at about 0.77 of it, and must turn the whole angle), then the falloff
                float w = fall(std::max(length(d) - 0.7f * j.radius, 0.0f) / 0.3f, j.radius, c.mode);
                if (w <= 0.0f) return;
                w *= smooth01((lineU - dot(p, u)) / std::max(lineFade, 1e-6f));
                w *= smooth01(1.0f + dot(d, f) / (0.25f * j.radius));
                if (w <= 0.0f) return;
                out.add(i, rotate(d, s, kJawAngle * w * amount) - d);
            });
            break;
        }
        case FaceChannel::smile:
        case FaceChannel::frown:
        case FaceChannel::mouthWide:
            corner_shape([&](std::size_t i, float sg, float w, float mr) {
                if (ch == FaceChannel::smile)
                    out.add(i, (u * 0.35f + s * (sg * 0.15f)) * (mr * w * amount));
                else if (ch == FaceChannel::frown)
                    out.add(i, u * (-0.3f * mr * w * amount));
                else
                    out.add(i, s * (sg * 0.4f * mr * w * amount));
            });
            break;
        case FaceChannel::mouthRound: {
            const ModelFaceLandmark& m = c.lm("mouth");
            each_head([&](std::size_t i, Vec3 p) {
                const Vec3 d = p - m.at;
                const float w = fall(length(d), m.radius, c.mode);
                if (w <= 0.0f || dot(d, f) < -0.5f * m.radius) return;
                out.add(i, (s * (-0.35f * dot(d, s)) + f * (0.25f * m.radius)) * (w * amount));
            });
            break;
        }
        case FaceChannel::sneer: {
            const ModelFaceLandmark& nz = c.lm("nose");
            const ModelFaceLandmark* m = c.face.find("mouth");
            each_head([&](std::size_t i, Vec3 p) {
                const Vec3 d = p - nz.at;
                const float w = fall(length(d), nz.radius, c.mode);
                if (w > 0.0f && dot(d, f) >= -nz.radius) out.add(i, u * (0.35f * nz.radius * w * amount));
                if (m) {
                    const Vec3 dm = p - m->at;
                    const float wm = fall(length(dm), m->radius, c.mode);
                    if (wm > 0.0f && dot(dm, u) > 0.0f && dot(dm, f) >= -0.5f * m->radius)
                        out.add(i, u * (0.2f * m->radius * wm * amount));
                }
            });
            break;
        }
        case FaceChannel::cheekPuff: {
            const ModelFaceLandmark& m = c.lm("mouth");
            const ModelFaceLandmark* e = c.face.find("eyeL");
            const float off = e ? std::max(std::fabs(dot(e->at - m.at, s)), 0.5f * m.radius) : m.radius;
            const float rc = std::max(0.6f * off, 0.7f * m.radius);
            for (bool left : {true, false}) {
                const Vec3 cc = m.at + s * (side_sign(left) * off) + u * (0.1f * m.radius);
                each_head([&](std::size_t i, Vec3 p) {
                    const Vec3 d = p - cc;
                    const float len = length(d);
                    const float w = fall(len, rc, c.mode);
                    if (w <= 0.0f || dot(d, f) < -0.5f * rc) return;
                    out.add(i, normalize(d) * (0.25f * rc * w * amount));
                });
            }
            break;
        }
        case FaceChannel::lookX:
        case FaceChannel::lookY: {
            // the eyeball parts turn about their own centres
            const Vec3 axis = look <= 2 ? u : s;
            const float angle = (look == 1 ? 1.0f : look == 2 ? -1.0f : look == 3 ? -1.0f : 1.0f) * kLookAngle * amount;
            for (const char* name : {"eyeL", "eyeR"}) {
                const ModelFaceLandmark& e = c.lm(name);
                const std::vector<char> pm = c.part_mask(*e.part);
                for (std::size_t i = 0; i < c.n; ++i)
                    if (pm[i]) {
                        const Vec3 d = c.pos(i) - e.at;
                        out.add(i, rotate(d, axis, angle) - d);
                    }
            }
            break;
        }
        default: break;
    }
}

std::string join_names(const std::vector<std::string>& v) {
    std::string out;
    for (const std::string& s : v) out += (out.empty() ? "" : ", ") + s;
    return out;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------------ public --

const std::vector<FaceMorphShape>& face_morph_shapes() {
    static const std::vector<FaceMorphShape> shapes = build_shapes();
    return shapes;
}

const FaceMorphShape* face_morph_shape(const std::string& name) {
    for (const FaceMorphShape& s : face_morph_shapes())
        if (s.name == name) return &s;
    return nullptr;
}

std::vector<std::string> face_morph_shape_names() {
    std::vector<std::string> out;
    for (const FaceMorphShape& s : face_morph_shapes()) out.push_back(s.name);
    return out;
}

std::vector<std::string> face_morph_missing(const FaceMorphShape& shape, const ModelDoc& doc, const ModelBuild& base) {
    std::vector<std::string> out;
    if (!doc.face) return {"face"};
    for (const std::string& l : shape.landmarks)
        if (!doc.face->find(l)) out.push_back(l);
    if (shape.look != 0 && out.empty()) {
        for (const char* name : {"eyeL", "eyeR"}) {
            const ModelFaceLandmark* e = doc.face->find(name);
            bool exists = false;
            if (e && e->part)
                for (const ModelPartInfo& p : base.parts)
                    if (p.part == *e->part && p.triangles > 0) exists = true;
            if (!exists) out.push_back(std::string(name) + ".part");
        }
    }
    return out;
}

Result<MeshMorphTarget> face_morph_make(const ModelMorphGeneratorInput& in) {
    const Json& from = in.from;
    for (auto it = from.begin(); it != from.end(); ++it) {
        const std::string k = it.key();
        if (k != "generator" && k != "shape" && k != "strength" && k != "falloff")
            return make_error("/from/" + k + ": '" + k + "' is not a field of the face generator",
                              did_you_mean(k, std::vector<std::string>{"shape", "strength", "falloff"}) +
                                  " Fields: shape, strength, falloff.");
    }
    if (!from.contains("shape") || !from["shape"].is_string())
        return make_error("/from/shape: the face generator needs a `shape`, a face channel or viseme name",
                          "Shapes: " + join_names(face_morph_shape_names()) +
                              ". model.morph.face writes these entries for you.");
    const std::string shapeName = from["shape"].get<std::string>();
    const FaceMorphShape* shape = face_morph_shape(shapeName);
    if (!shape)
        return make_error("/from/shape: '" + shapeName + "' is not a face shape",
                          did_you_mean(shapeName, face_morph_shape_names()) +
                              " Shapes: " + join_names(face_morph_shape_names()) + ".");
    double strength = 1.0;
    if (from.contains("strength")) {
        if (!from["strength"].is_number() || !std::isfinite(from["strength"].get<double>()) ||
            from["strength"].get<double>() <= 0.0 || from["strength"].get<double>() > 4.0)
            return make_error("/from/strength: strength must be a number greater than 0 and at most 4, got " +
                                  describe_json_value(from["strength"]),
                              "1 is the natural size of the shape; 0.5 is half of it (0 would move nothing: leave the "
                              "shape out instead).");
        strength = from["strength"].get<double>();
    }
    Falloff mode = Falloff::smooth;
    if (from.contains("falloff")) {
        const std::string name = from["falloff"].is_string() ? from["falloff"].get<std::string>() : std::string();
        if (name == "smooth")
            mode = Falloff::smooth;
        else if (name == "linear")
            mode = Falloff::linear;
        else if (name == "narrow")
            mode = Falloff::narrow;
        else
            return make_error("/from/falloff: falloff must be \"smooth\", \"linear\" or \"narrow\", got " +
                                  describe_json_value(from["falloff"]),
                              "smooth (the default) eases to nothing at the landmark's radius; narrow keeps the move "
                              "near the centre.");
    }
    const std::vector<std::string> missing = face_morph_missing(*shape, in.doc, in.base);
    if (!missing.empty()) {
        if (missing[0] == "face")
            return make_error("the shape '" + shapeName + "' needs the document's `face` section, which it has not",
                              "Run model.face {\"path\":\"<this document>\",\"detect\":true} to find the landmarks, or "
                              "set them by hand.");
        const bool partMissing = missing[0].find(".part") != std::string::npos;
        if (partMissing)
            return make_error("the shape '" + shapeName + "' turns separate eyeball parts, and the landmark " +
                                  missing[0].substr(0, missing[0].find('.')) + " has no `part` naming one",
                              "Make each eye its own part (named like eye_l / eye_r) and run model.face {detect: "
                              "true}, or leave the look shapes "
                              "out: the look of a face with fused eyes is done by 3D eye bones or by Puppet2D.");
        return make_error("the shape '" + shapeName + "' needs the face landmark " + join_names(missing) +
                              ", which the document's `face` has not",
                          "Run model.face {\"path\":\"<this document>\",\"detect\":true} to find it from the parts or "
                          "the head's front, or set it "
                          "by hand with model.face {\"set\":{\"" +
                              missing[0] + "\":{...}}}.");
    }

    Ctx c{in.base, *in.doc.face, in.base.data.vertex_count()};
    c.mode = mode;
    c.f = normalize(in.doc.face->forward);
    c.u = normalize(in.doc.face->up);
    c.s = normalize(cross(c.u, c.f));
    if (length(c.f) < 0.5f || length(c.u) < 0.5f || length(c.s) < 0.5f)
        return make_error(
            "the `face` section's forward and up are parallel or zero",
            "Set forward and up to two different unit vectors, e.g. forward [0,0,1] and up [0,1,0] (model.face).");
    // an orthonormal frame: up made square to forward, so a slightly tilted `up` does not shear the shapes
    c.u = normalize(c.u - c.f * dot(c.u, c.f));
    c.s = normalize(cross(c.u, c.f));
    c.head = head_mask(c);
    std::vector<float> delta(c.n * 3, 0.0f);
    Out out{delta};
    if (shape->isViseme) {
        // the linear sum of the channel targets (what LipSync blends at run time): a turn of the jaw part is not linear in its angle
        const FaceWeights& w = viseme_channel_weights(shape->viseme);
        for (int ch = 0; ch < kFaceChannelCount; ++ch) {
            if (w[std::size_t(ch)] <= 0.0f) continue;
            std::vector<float> one(c.n * 3, 0.0f);
            Out oneOut{one};
            add_channel(c, FaceChannel(ch), 0, 1.0f, oneOut);
            for (std::size_t k = 0; k < one.size(); ++k) delta[k] += w[std::size_t(ch)] * one[k];
        }
    } else {
        add_channel(c, shape->channel, shape->look, 1.0f, out);
    }
    for (float& v : delta) v = float(std::round(double(v) * strength * kRound) / kRound);
    MeshMorphTarget target;
    target.positions = std::move(delta);
    return target;
}

void register_face_morph_generator() { register_model_morph_generator("face", face_morph_make); }

FaceMorphBudget face_morph_budget(const std::vector<std::string>& names) {
    FaceMorphBudget b;
    b.targets = names.size();
    const FaceMorphMap map = resolve_face_morphs(names);
    std::set<int> visemes, channels, looks;
    for (int v = 1; v < kVisemeCount; ++v)
        for (int i : map.viseme[std::size_t(v)]) visemes.insert(i);
    for (int ch = 0; ch < kFaceChannelCount; ++ch) {
        const bool isLook = ch == int(FaceChannel::lookX) || ch == int(FaceChannel::lookY);
        for (int i : map.channel[std::size_t(ch)]) (isLook ? looks : channels).insert(i);
        for (int i : map.channelNegative[std::size_t(ch)]) (isLook ? looks : channels).insert(i);
    }
    b.visemeTargets = int(visemes.size());
    b.channelTargets = int(channels.size() + looks.size());
    b.activeEstimate = std::min(3, b.visemeTargets) + int(channels.size()) + std::min(2, int(looks.size()));
    b.presets = model_morph_budgets(std::size_t(b.activeEstimate));
    std::vector<std::string> over;
    for (const ModelMorphBudget& p : b.presets)
        if (!p.fits) over.push_back(p.preset + " (" + std::to_string(p.maxActiveMorphTargets) + ")");
    if (b.activeEstimate > 0 && !over.empty())
        b.note = "The full face can show about " + std::to_string(b.activeEstimate) +
                 " targets at once (up to 3 visemes while it speaks, the mood's brows, mouth and squints, the blinks "
                 "and the looks), over "
                 "maxActiveMorphTargets of " +
                 join_names(over) +
                 ": there the renderer keeps the targets with the largest weights and drops the rest. Make fewer "
                 "shapes (set: \"visemes\" "
                 "alone, or a list of names), or accept the loss on those presets.";
    return b;
}

Json face_morph_budget_json(const FaceMorphBudget& b) {
    Json presets = Json::array();
    for (const ModelMorphBudget& p : b.presets)
        presets.push_back(
            Json::object({{"preset", p.preset}, {"maxActiveMorphTargets", p.maxActiveMorphTargets}, {"fits", p.fits}}));
    Json out = Json::object({{"targets", b.targets},
                             {"visemeTargets", b.visemeTargets},
                             {"channelTargets", b.channelTargets},
                             {"activeEstimate", b.activeEstimate},
                             {"presets", presets}});
    if (!b.note.empty()) out["note"] = b.note;
    return out;
}

}  // namespace fa
