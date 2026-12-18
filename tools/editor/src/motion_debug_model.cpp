#include "motion_debug_model.h"

#include <cmath>
#include <cstdio>

namespace fa::editor {

namespace {

// A number of `j` under `key` (0 when it is missing or not a number). Never indexes a key that may be missing.
double number(const Json& j, const char* key) {
    if (!j.is_object()) return 0.0;
    const auto it = j.find(key);
    return it != j.end() && it->is_number() ? it->get<double>() : 0.0;
}
std::string text(const Json& j, const char* key) {
    if (!j.is_object()) return {};
    const auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}
bool flag(const Json& j, const char* key) {
    if (!j.is_object()) return false;
    const auto it = j.find(key);
    return it != j.end() && it->is_boolean() && it->get<bool>();
}
const Json* child(const Json& j, const char* key) {
    if (!j.is_object()) return nullptr;
    const auto it = j.find(key);
    return it != j.end() ? &*it : nullptr;
}
std::string fmt(const char* format, double a = 0, double b = 0, double c = 0, double d = 0) {
    char buf[200];
    std::snprintf(buf, sizeof buf, format, a, b, c, d);
    return buf;
}
Vec3 vec3_of(const Json& j) {
    if (!j.is_array() || j.size() != 3) return {0, 0, 0};
    auto n = [&](std::size_t i) { return j[i].is_number() ? j[i].get<float>() : 0.0f; };
    return {n(0), n(1), n(2)};
}
std::string clip_name(const std::string& path) {
    const std::size_t slash = path.find_last_of('/');
    return slash == std::string::npos ? path : path.substr(slash + 1);
}

}  // namespace

std::vector<std::string> motion_debug_lines(const Json& d) {
    std::vector<std::string> out;
    out.push_back(text(d, "entity") + ": " + (text(d, "database").empty() ? "no database" : text(d, "database")));
    if (!flag(d, "ready")) {
        if (!text(d, "error").empty())
            out.push_back("The database does not load: " + text(d, "error"));
        else if (!text(d, "hint").empty())
            out.push_back(text(d, "hint"));
        else
            out.push_back("No row is playing.");
        return out;
    }
    if (const Json* p = child(d, "playing")) {
        std::string tags;
        if (const Json* t = child(*p, "tags"); t && t->is_array())
            for (const Json& tag : *t)
                if (tag.is_string()) tags += (tags.empty() ? "" : ", ") + tag.get<std::string>();
        out.push_back("Playing " + clip_name(text(*p, "clip")) + (flag(*p, "mirrored") ? " (mirrored)" : "") +
                      fmt(", frame %.0f, %.2f s of %.2f s, row %.0f", number(*p, "frame"), number(*p, "time"),
                          number(*p, "duration"), number(*p, "row")));
        if (!tags.empty()) out.push_back("Tags: " + tags);
    }
    if (const Json* c = child(d, "cost"))
        out.push_back(fmt("Cost %.3f = trajectory %.3f + feet %.3f + hips %.3f", number(*c, "total"),
                          number(*c, "trajectory"), number(*c, "feet"), number(*c, "hips")));
    out.push_back(fmt("%.0f searches, %.0f jumps, %.0f rows weighed by the last", number(d, "searches"),
                      number(d, "jumps"), number(d, "rowsVisited")));
    if (const Json* w = child(d, "desired")) {
        const Vec3 v = vec3_of(w->is_object() && w->contains("velocity") ? w->at("velocity") : Json());
        out.push_back(fmt("Wants %.2f m/s along x, %.2f m/s along z, facing %.0f deg", v.x, v.z, number(*w, "facing")));
    }
    if (flag(d, "footLock")) {
        std::string feet = "Foot lock:";
        if (const Json* f = child(d, "feet"); f && f->is_array())
            for (const Json& foot : *f) {
                const std::string side = text(foot, "foot") == "l" ? "left" : "right";
                feet +=
                    " " + side + (flag(foot, "pinned") ? " pinned" : (flag(foot, "contact") ? " planted" : " free"));
                if (!flag(foot, "pinned") && number(foot, "weight") > 0.0)
                    feet += fmt(" (letting go %.0f%%)", number(foot, "weight") * 100.0);
                feet += ";";
            }
        out.push_back(feet);
    } else {
        out.push_back("Foot lock is off.");
    }
    return out;
}

std::vector<std::string> motion_debug_jump_lines(const Json& d) {
    std::vector<std::string> out;
    const Json* jumps = child(d, "recentJumps");
    if (!jumps || !jumps->is_array()) return out;
    for (std::size_t i = jumps->size(); i-- > 0;) {
        const Json& j = (*jumps)[i];
        const std::string from = text(j, "fromClip").empty()
                                     ? "start"
                                     : clip_name(text(j, "fromClip")) + fmt(" row %.0f", number(j, "from"));
        std::string line = fmt("step %.0f: ", number(j, "step")) + from + " -> " + clip_name(text(j, "toClip")) +
                           fmt(" row %.0f, cost %.3f", number(j, "to"), number(j, "cost"));
        if (const Json* stay = child(j, "stayCost"); stay && stay->is_number())
            line += fmt(" (staying %.3f)", stay->get<double>());
        out.push_back(line);
    }
    return out;
}

MotionDebugPath motion_debug_path(const Json& d, const char* which) {
    MotionDebugPath out;
    const Json* part = child(d, which);
    const Json* list = part ? child(*part, "trajectory") : nullptr;
    if (!list || !list->is_array() || list->empty()) return out;
    const Json* pos = child(d, "position");
    out.points.push_back(pos ? vec3_of(*pos) : Vec3{0, 0, 0});
    out.facing.push_back(0.0f);
    for (const Json& p : *list) {
        const Json* w = child(p, "world");
        out.points.push_back(w ? vec3_of(*w) : Vec3{0, 0, 0});
        out.facing.push_back(float(number(p, "facing")));
    }
    return out;
}

}  // namespace fa::editor
