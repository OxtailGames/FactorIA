// The character guides of the Level tool: the body and the maths of the overlay (level_guides.h). No ImGui, no World.
#include "level_guides.h"

#include <algorithm>
#include <cmath>

namespace fa::editor {

namespace {

constexpr float kPi = 3.14159265358979f;
constexpr float kDegrees = 57.29577951f;

float clamp_to(float v, float lo, float hi) { return std::clamp(std::isfinite(v) ? v : lo, lo, hi); }

}  // namespace

const char* level_body_source_name(LevelBodySource source) {
    switch (source) {
        case LevelBodySource::Document: return "the document's guides";
        case LevelBodySource::GuideEntity: return "the guide entity";
        case LevelBodySource::FirstCharacter: return "the first CharacterController3D";
        case LevelBodySource::Default: return "the default";
    }
    return "the default";
}

LevelBody level_guide_body(const LevelDoc& doc, const std::optional<LevelCharacterBody>& guide,
                           const std::optional<LevelCharacterBody>& first) {
    LevelBody b;
    if (guide) b.guideEntity = guide->entity;
    if (first) b.firstEntity = first->entity;
    const LevelGuides* g = doc.guides ? &*doc.guides : nullptr;
    // One number: the document's when set, else the guide entity's, else the first character's, else the default.
    auto pick = [&](std::optional<float> fromDoc, float LevelCharacterBody::* member, float dflt, float lo, float hi,
                    float& value, LevelBodySource& source) {
        if (fromDoc) {
            value = clamp_to(*fromDoc, lo, hi);
            source = LevelBodySource::Document;
        } else if (guide) {
            value = clamp_to((*guide).*member, lo, hi);
            source = LevelBodySource::GuideEntity;
        } else if (first) {
            value = clamp_to((*first).*member, lo, hi);
            source = LevelBodySource::FirstCharacter;
        } else {
            value = dflt;
            source = LevelBodySource::Default;
        }
    };
    pick(g ? g->height : std::nullopt, &LevelCharacterBody::height, kLevelDefaultCharacterHeight, 0.01f, 100.0f,
         b.height, b.heightFrom);
    pick(g ? g->radius : std::nullopt, &LevelCharacterBody::radius, kLevelDefaultCharacterRadius, 0.01f, 50.0f,
         b.radius, b.radiusFrom);
    pick(g ? g->stepHeight : std::nullopt, &LevelCharacterBody::stepHeight, kLevelDefaultCharacterStepHeight, 0.01f,
         50.0f, b.stepHeight, b.stepHeightFrom);
    pick(g ? g->slopeLimit : std::nullopt, &LevelCharacterBody::slopeLimit, kLevelDefaultCharacterSlopeLimit, 0.1f,
         89.0f, b.slopeLimit, b.slopeLimitFrom);
    const LevelGuides defaults;
    b.jumpHeight = clamp_to(g ? g->jumpHeight : defaults.jumpHeight, 0.0f, 20.0f);
    b.reach = clamp_to(g ? g->reach : defaults.reach, 0.0f, 100.0f);
    b.jumpHeightFrom = b.reachFrom = g ? LevelBodySource::Document : LevelBodySource::Default;
    return b;
}

std::string level_body_source_text(const LevelBody& body, LevelBodySource source) {
    switch (source) {
        case LevelBodySource::Document: return "the document's guides";
        case LevelBodySource::GuideEntity:
            return "CharacterController3D of " +
                   (body.guideEntity.empty() ? std::string("the guide entity") : body.guideEntity) +
                   ", the guide entity";
        case LevelBodySource::FirstCharacter:
            return "the first CharacterController3D, " +
                   (body.firstEntity.empty() ? std::string("in the scene") : body.firstEntity);
        case LevelBodySource::Default: return "default";
    }
    return "default";
}

LevelCheckOptions level_check_options_for(const LevelBody& body) {
    LevelCheckOptions o;
    o.height = clamp_to(body.height, 0.01f, 100.0f);
    o.radius = clamp_to(body.radius, 0.01f, 50.0f);
    o.stepHeight = clamp_to(body.stepHeight, 0.01f, 50.0f);
    o.slopeLimit = clamp_to(body.slopeLimit, 0.1f, 89.0f);
    o.jumpHeight = clamp_to(body.jumpHeight, 0.0f, 20.0f);
    o.reach = clamp_to(body.reach, 0.0f, 100.0f);
    return o;
}

LevelDoc level_set_guide(const LevelDoc& doc, const std::string& which, std::optional<float> value) {
    LevelDoc out = doc;
    LevelGuides g = out.guides.value_or(LevelGuides{});
    auto set_optional = [&](std::optional<float>& field, float lo, float hi) {
        if (value)
            field = clamp_to(*value, lo, hi);
        else
            field.reset();
    };
    if (which == "height")
        set_optional(g.height, 0.01f, 100.0f);
    else if (which == "radius")
        set_optional(g.radius, 0.01f, 50.0f);
    else if (which == "stepHeight")
        set_optional(g.stepHeight, 0.01f, 50.0f);
    else if (which == "slopeLimit")
        set_optional(g.slopeLimit, 0.1f, 89.0f);
    else if (which == "jumpHeight" && value)
        g.jumpHeight = clamp_to(*value, 0.0f, 20.0f);
    else if (which == "reach" && value)
        g.reach = clamp_to(*value, 0.0f, 100.0f);
    out.guides = g;
    return out;
}

// ------------------------------------------------------------------------------------------------------------- capsule --
LevelCapsuleFit level_capsule_fit(const LevelRayCast& cast, Vec3 feet, const LevelBody& body) {
    LevelCapsuleFit fit;
    fit.headroom = body.height;
    const float lift = 0.02f;  // the rays start a little over the floor, never in it
    const float r = body.radius * 0.9f;
    const Vec3 offsets[5] = {{0, 0, 0}, {r, 0, 0}, {-r, 0, 0}, {0, 0, r}, {0, 0, -r}};
    bool blocked = false;
    float lowest = 1.0e30f;
    for (int i = 0; i < 5; ++i) {
        Vec3 base = feet + offsets[i];
        float floorY = feet.y;
        if (i > 0) {  // the floor under this point of the footprint (within a step above the feet and a step below)
            const Vec3 high{base.x, feet.y + body.stepHeight, base.z};
            if (const auto down = cast(high, Vec3{0, -1, 0})) {
                const float y = high.y - *down;
                if (y >= feet.y - body.stepHeight) floorY = std::max(feet.y, y);
            }
        }
        const Vec3 origin{base.x, floorY + lift, base.z};
        if (const auto up = cast(origin, Vec3{0, 1, 0})) {
            const float top = origin.y + *up - feet.y;  // the ceiling's height over the feet
            if (top < lowest) {
                lowest = top;
                fit.blockedAt = Vec3{origin.x, origin.y + *up, origin.z};
            }
            if (top < body.height - 1.0e-4f) blocked = true;
        }
    }
    if (lowest < 1.0e29f) fit.headroom = lowest;
    fit.fits = !blocked;
    return fit;
}

std::vector<LevelSegment> level_capsule_lines(Vec3 feet, float height, float radius, int segments) {
    std::vector<LevelSegment> out;
    const int n = std::clamp(segments, 4, 64) & ~1;  // even: a half circle is n / 2 segments
    const float r = std::max(0.0f, std::min(radius, height * 0.5f));
    const float yLow = r, yHigh = std::max(r, height - r);
    auto ring = [&](float y) {
        for (int i = 0; i < n; ++i) {
            const float a0 = 2.0f * kPi * float(i) / float(n), a1 = 2.0f * kPi * float(i + 1) / float(n);
            out.push_back({feet + Vec3{r * std::cos(a0), y, r * std::sin(a0)},
                           feet + Vec3{r * std::cos(a1), y, r * std::sin(a1)}});
        }
    };
    // An arc over (or under) the ring in the plane through the axis along (dx, dz): `up` is +1 for the top hemisphere.
    auto arc = [&](float y, float up, float dx, float dz) {
        for (int i = 0; i < n / 2; ++i) {
            const float a0 = kPi * float(i) / float(n / 2), a1 = kPi * float(i + 1) / float(n / 2);
            out.push_back({feet + Vec3{dx * r * std::cos(a0), y + up * r * std::sin(a0), dz * r * std::cos(a0)},
                           feet + Vec3{dx * r * std::cos(a1), y + up * r * std::sin(a1), dz * r * std::cos(a1)}});
        }
    };
    ring(yLow);
    ring(yHigh);
    arc(yHigh, 1.0f, 1.0f, 0.0f);
    arc(yHigh, 1.0f, 0.0f, 1.0f);
    arc(yLow, -1.0f, 1.0f, 0.0f);
    arc(yLow, -1.0f, 0.0f, 1.0f);
    const Vec3 sides[4] = {{r, 0, 0}, {-r, 0, 0}, {0, 0, r}, {0, 0, -r}};
    for (const Vec3& s : sides) out.push_back({feet + Vec3{s.x, yLow, s.z}, feet + Vec3{s.x, yHigh, s.z}});
    return out;
}

// ----------------------------------------------------------------------------------------------------------------- slope --
float level_slope_degrees(Vec3 normal) {
    const float l = length(normal);
    if (!(l > 1.0e-9f)) return 90.0f;
    return std::acos(std::clamp(normal.y / l, -1.0f, 1.0f)) * kDegrees;
}

bool level_slope_walkable(Vec3 normal, float slopeLimit) { return level_slope_degrees(normal) <= slopeLimit; }

// ------------------------------------------------------------------------------------------------------------- jump arc --
std::vector<Vec3> level_jump_arc(Vec3 edge, Vec3 dir, float jumpHeight, float reach, int segments) {
    std::vector<Vec3> out;
    const int n = std::clamp(segments, 2, 128);
    out.reserve(std::size_t(n) + 1);
    for (int i = 0; i <= n; ++i) {
        const float s = float(i) / float(n);
        out.push_back(edge + dir * (reach * s) + Vec3{0, 4.0f * jumpHeight * s * (1.0f - s), 0});
    }
    return out;
}

std::optional<LevelFloorEdge> level_find_floor_edge(const LevelRayCast& cast, Vec3 from, Vec3 dir, float maxDistance,
                                                    float stepHeight, float probe) {
    if (!(probe > 1.0e-3f) || !(maxDistance > 0.0f)) return std::nullopt;
    const int steps = int(std::min(400.0f, std::floor(maxDistance / probe)));
    float lastFloor = from.y;
    for (int k = 1; k <= steps; ++k) {
        const Vec3 prev = from + dir * (float(k - 1) * probe);
        const Vec3 at = from + dir * (float(k) * probe);
        // a wall between the last place and this one (above the step the body walks up) ends the walk
        const Vec3 wallFrom{prev.x, lastFloor + stepHeight + 0.05f, prev.z};
        if (const auto wall = cast(wallFrom, dir))
            if (*wall < probe) return std::nullopt;
        const Vec3 high{at.x, lastFloor + stepHeight + 0.05f, at.z};
        const auto down = cast(high, Vec3{0, -1, 0});
        const float floorY = down ? high.y - *down : -1.0e30f;
        if (!down || floorY < lastFloor - stepHeight - 0.05f) {
            LevelFloorEdge e;
            e.point = Vec3{prev.x + (at.x - prev.x) * 0.5f, lastFloor, prev.z + (at.z - prev.z) * 0.5f};
            e.distance = (float(k) - 0.5f) * probe;
            return e;
        }
        lastFloor = floorY;
    }
    return std::nullopt;
}

// -------------------------------------------------------------------------------------------------------- play from here --
float level_character_origin_height(float height, float centerY, float scaleY) {
    return -(centerY - height * 0.5f) * scaleY;
}

float level_yaw_for_direction(Vec3 dir, float fallback) {
    if (!(dir.x * dir.x + dir.z * dir.z > 1.0e-8f)) return fallback;
    return std::atan2(-dir.x, -dir.z) * kDegrees;
}

}  // namespace fa::editor
