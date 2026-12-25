#include "xr_gizmo.h"

#include <cmath>

#include "fa/scene/components.h"
#include "fa/scene/xr_interaction.h"

namespace fa::editor {

void draw_xr_gizmo(ImDrawList* dl, const World& world, Entity entity, Vec3 eye, Vec3 forward,
                   const std::function<ImVec2(Vec3)>& project) {
    const XRGrabbable* grab = world.get<XRGrabbable>(entity);
    const XRSocket* socket = world.get<XRSocket>(entity);
    if ((!grab || !grab->attach) && !socket) return;
    const Mat4 place = world.world_matrix(entity);
    const auto line = [&](Vec3 a, Vec3 b, ImU32 color) {
        if (dot(a - eye, forward) > 0.01f && dot(b - eye, forward) > 0.01f)
            dl->AddLine(project(a), project(b), color, 2.0f);
    };
    if (grab && grab->attach) {
        Quat turn;
        for (Entity e = entity; e != kNullEntity; e = world.parent(e))
            if (const Transform* t = world.get<Transform>(e)) turn = Quat::from_euler_deg(t->rotation) * turn;
        // A hand: its point, and where it looks (-Z) and what is up for it, 8 and 4 centimetres.
        const auto hand = [&](Vec3 point, Vec3 angles, ImU32 color, const char* label) {
            const Vec3 at = place.transform_point(point);
            const Quat q = normalize(turn * Quat::from_euler_deg(angles));
            line(at, at + q.rotate({0, 0, -0.08f}), color);
            line(at, at + q.rotate({0, 0.04f, 0}), color);
            if (dot(at - eye, forward) <= 0.01f) return;
            dl->AddCircleFilled(project(at), 4.0f, color);
            dl->AddText(ImVec2(project(at).x + 6, project(at).y - 6), color, label);
        };
        Vec3 point = grab->attachPosition, angles = grab->attachRotation;
        hand(point, angles, IM_COL32(80, 200, 255, 235), "R");
        if (grab->leftAttach)
            point = grab->leftAttachPosition, angles = grab->leftAttachRotation;
        else
            point.x = -point.x, angles.y = -angles.y, angles.z = -angles.z;
        hand(point, angles, IM_COL32(230, 110, 220, 235), "L");
    }
    if (socket) {
        const Vec3 at = place.transform_point(Vec3{0, 0, 0});
        constexpr int kSides = 32;
        for (int plane = 0; plane < 3; ++plane) {
            const auto point = [&](int i) {
                const float a = 2.0f * kPi * float(i) / kSides;
                const float x = socket->radius * std::cos(a), y = socket->radius * std::sin(a);
                return at + (plane == 0 ? Vec3{x, y, 0} : plane == 1 ? Vec3{x, 0, y} : Vec3{0, x, y});
            };
            for (int i = 0; i < kSides; ++i) line(point(i), point(i + 1), IM_COL32(120, 230, 140, 200));
        }
    }
}

}  // namespace fa::editor
