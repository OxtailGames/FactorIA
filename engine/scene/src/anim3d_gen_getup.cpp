// Generator kinds that bring a body up from the ground: get_up_front and get_up_back (anim3d_gen.h,
// docs/animation/ANIMATION_3D.md "Generators"). A game starts them where a ragdoll came to rest, so the clip begins with a
// still resting pose and ends in the first pose of the rig's `idle`.
//
// HOW IT IS MADE. A clip is a few key states (where the hips are and how they are turned, where each hand and foot is,
// which side the knee or elbow points) joined with monotone cubics, so a value two keys share stays exactly the same
// between them: a planted limb has one target while it carries weight. Each sample then (1) moves the hips so no planted
// limb is out of reach, (2) lifts the body off the ground if anything would sink into it, (3) solves every limb with the
// two-bone solver, turning a knee or elbow around its limb when it would go below the floor.
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <format>
#include <utility>
#include <vector>

#include "anim3d_gen_body.h"
#include "fa/core/det_math.h"

namespace fa::anim3d_gen_detail {

namespace {

// One limb of a key state. Floats only: a State is interpolated as an array of floats.
struct LimbState {
    Vec3 target{};  // where the hand or ankle is, model space
    Vec3 pole{};    // the direction the elbow or knee points from the middle of the limb
    Vec3 dir{};     // hands: the direction the hand points, mixed with the forearm's by `dirWeight`
    Vec3 turn{};    // feet: the global rotation of the foot, degrees (pitch, yaw, roll)
    float dirWeight = 0.0f;
    Vec3 offset{};         // hands: from the shoulder to the hand, used instead of `target` by `free`
    float free = 0.0f;     // hands: 1 while the hand hangs from the body instead of reaching for a place
    float planted = 0.0f;  // 1 while the limb carries weight: the hips stay within its reach
};

struct State {
    Vec3 root{};  // where the hips are, model space
    Vec3 rot{};   // the body, degrees (pitch, yaw, roll)
    Vec3 spine{};
    Vec3 neck{};
    Vec3 head{};
    float tail = 0.0f;
    float wingFold = 0.0f, wingOpen = 0.0f;
    std::array<LimbState, 2> hand{};
    std::array<LimbState, 4> foot{};
};

constexpr std::size_t kChannels = sizeof(State) / sizeof(float);
using Channels = std::array<float, kChannels>;
static_assert(sizeof(Channels) == sizeof(State), "State holds floats only");

struct Key {
    float u = 0.0f;
    State s;
};

// The state at `u`: a monotone cubic through every channel of the keys (Fritsch and Carlson), so nothing overshoots and
// equal neighbouring keys give a constant.
State state_at(const std::vector<Key>& keys, float u) {
    std::size_t i = 0;
    while (i + 2 < keys.size() && u > keys[i + 1].u) ++i;
    const float h = keys[i + 1].u - keys[i].u;
    const float x = clamp((u - keys[i].u) / h, 0.0f, 1.0f);
    const Channels a = std::bit_cast<Channels>(keys[i].s), b = std::bit_cast<Channels>(keys[i + 1].s);
    const Channels before = std::bit_cast<Channels>(keys[i > 0 ? i - 1 : i].s);
    const Channels after = std::bit_cast<Channels>(keys[std::min(i + 2, keys.size() - 1)].s);
    const float hBefore = i > 0 ? keys[i].u - keys[i - 1].u : h;
    const float hAfter = i + 2 < keys.size() ? keys[i + 2].u - keys[i + 1].u : h;
    Channels out{};
    for (std::size_t k = 0; k < kChannels; ++k) {
        const float d = (b[k] - a[k]) / h;
        auto tangent = [](float l, float r) { return l * r > 0.0f ? 2.0f * l * r / (l + r) : 0.0f; };
        const float m0 = i > 0 ? tangent((a[k] - before[k]) / hBefore, d) : 0.0f;
        const float m1 = i + 2 < keys.size() ? tangent(d, (after[k] - b[k]) / hAfter) : 0.0f;
        if (a[k] == b[k]) {
            out[k] = a[k];
            continue;
        }
        const float x2 = x * x, x3 = x2 * x;
        out[k] = a[k] * (2.0f * x3 - 3.0f * x2 + 1.0f) + m0 * h * (x3 - 2.0f * x2 + x) +
                 b[k] * (-2.0f * x3 + 3.0f * x2) + m1 * h * (x3 - x2);
    }
    return std::bit_cast<State>(out);
}

struct Limb3 {
    int a = -1, b = -1, c = -1;
    float l1 = 0.0f, l2 = 0.0f;
    Vec3 hinge{};            // the normal of the plane the limb bends in, at rest
    std::vector<int> below;  // the end bone and everything under it
};

struct Rise {
    const Body* b = nullptr;
    std::vector<Limb3> hands, feet;
    std::vector<int> body;  // every bone no limb solver places: these lift the hips off the floor
    float lie = 0.0f;
};

// `bend` is where the knee or elbow points at rest.
Limb3 make_limb(const Rig3D& rig, int a, int b, int c, Vec3 bend) {
    Limb3 l;
    l.a = a;
    l.b = b;
    l.c = c;
    l.l1 = length(rig.rest_head(b) - rig.rest_head(a));
    l.l2 = length(rig.rest_head(c) - rig.rest_head(b));
    l.hinge = cross(rig.rest_head(c) - rig.rest_head(a), bend);
    const SkeletonAsset& sk = *rig.skeleton;
    for (int n : rig.bones) {
        for (int p = n; p >= 0; p = sk.nodes[std::size_t(p)].parent)
            if (p == c) {
                l.below.push_back(n);
                break;
            }
    }
    return l;
}

// The body without its limbs solved.
void pose_trunk(const Rise& r, const State& s, Pose& pose) {
    const Body& b = *r.b;
    const Rig3D& rig = *b.rig;
    set_euler(pose, b.root, s.rot);
    const float ns = float(std::max<std::size_t>(b.spine.size(), 1));
    for (int n : b.spine) set_euler(pose, n, s.spine / ns);
    for (int n : b.neck) set_euler(pose, n, s.neck / float(b.neck.size()));
    if (b.head >= 0) set_euler(pose, b.head, s.head);
    for (int n : b.tail) set_euler(pose, n, {s.tail / float(b.tail.size()), 0.0f, 0.0f});
    pose.translation[std::size_t(b.root)] += s.root - b.rootRest;
    if (!b.bird) return;
    PoseFrame frame = pose_frame(*rig.skeleton, pose);
    for (int side = 0; side < 2; ++side) {
        const float sgn = side == 0 ? 1.0f : -1.0f;
        const Vec3 open = normalize(Vec3{sgn * 1.0f, 0.35f, -0.05f});
        const Vec3 fold = normalize(Vec3{sgn * 0.15f, -0.05f, -1.0f});
        for (int bone : b.arm[side]) {
            if (bone < 0 || length_sq(rig.axis[std::size_t(bone)]) < 0.5f) continue;
            const Vec3 rest = rig.axis[std::size_t(bone)];
            const Vec3 local =
                normalize(rest * (1.0f - s.wingOpen - s.wingFold) + open * s.wingOpen + fold * s.wingFold);
            aim(rig, pose, frame, bone, frame.rot[std::size_t(b.root)].rotate(local));
        }
    }
}

// Which side of the line from `a` to `end` the elbow or knee is on: towards `pole`, turned just enough to keep the joint
// at `floor` or above.
Vec3 joint_side(Vec3 a, Vec3 axis, float along, float radius, Vec3 pole, float floor) {
    Vec3 want = pole - axis * dot(pole, axis);
    if (length_sq(want) < 1e-8f) want = Vec3{0.0f, 1.0f, 0.0f} - axis * axis.y;
    want = normalize(want);
    Vec3 up = Vec3{0.0f, 1.0f, 0.0f} - axis * axis.y;
    const float upLen = length(up);
    if (upLen > 0.05f && radius > 1e-5f) {
        up = up / upLen;
        const Vec3 side = cross(axis, up);
        const float cosWant = dot(want, up), sinWant = dot(want, side);
        const float lowest = clamp((floor - a.y - axis.y * along) / (radius * up.y), -1.0f, 1.0f);
        if (cosWant < lowest) {
            const float sn = std::sqrt(std::max(1.0f - lowest * lowest, 0.0f));
            want = up * lowest + side * (sinWant < 0.0f ? -sn : sn);
        }
    }
    return want;
}

// Turns the two bones of a limb so its end is at `target` (or as near as they reach). Each bone is turned with the plane
// the limb bends in, so the elbow or knee works as a hinge and no bone twists on its own.
void bend_limb(const Rig3D& rig, const Limb3& l, Pose& pose, PoseFrame& frame, Vec3 target, Vec3 pole, float floor) {
    const SkeletonAsset& sk = *rig.skeleton;
    const Vec3 a = frame.pos[std::size_t(l.a)];
    Vec3 axis = target - a;
    float d = length(axis);
    axis = d > 1e-6f ? axis / d : Vec3{0.0f, -1.0f, 0.0f};
    d = clamp(d, std::max(std::fabs(l.l1 - l.l2), 1e-4f), l.l1 + l.l2);
    const float along = (l.l1 * l.l1 - l.l2 * l.l2 + d * d) / (2.0f * d);
    const float radius = std::sqrt(std::max(l.l1 * l.l1 - along * along, 0.0f));
    const Vec3 side = joint_side(a, axis, along, radius, pole, floor);
    const Vec3 mid = a + axis * along + side * radius, end = a + axis * d;
    const Vec3 hinge = normalize(cross(axis, side));
    auto turn = [&](int node, Vec3 restDir, Vec3 dir) {
        const Vec3 r = normalize(restDir), t = normalize(dir);
        const Quat aimed = rotation_between(r, t);
        Vec3 from = aimed.rotate(normalize(l.hinge - r * dot(l.hinge, r)));
        from = from - t * dot(from, t);
        const Vec3 to = hinge - t * dot(hinge, t);
        const float angle = degrees(det::atan2(dot(cross(from, to), t), dot(from, to)));
        set_global_rotation(sk, pose, frame, node, Quat::axis_angle_deg(t, angle) * aimed);
    };
    turn(l.a, rig.rest_head(l.b) - rig.rest_head(l.a), mid - a);
    turn(l.b, rig.rest_head(l.c) - rig.rest_head(l.b), end - mid);
}

void pose_rise(const Rise& r, State s, Pose& pose) {
    const Body& b = *r.b;
    const Rig3D& rig = *b.rig;
    const SkeletonAsset& sk = *rig.skeleton;
    // Every end stays above the floor with all that hangs from it.
    auto end_floor = [&](const Limb3& l, Quat turn, float base) {
        float need = base;
        for (int n : l.below) need = std::max(need, -turn.rotate(rig.rest_head(n) - rig.rest_head(l.c)).y);
        return need;
    };
    for (std::size_t i = 0; i < r.feet.size(); ++i)
        s.foot[i].target.y =
            std::max(s.foot[i].target.y, end_floor(r.feet[i], Quat::from_euler_deg(s.foot[i].turn), 0.4f * r.lie));
    for (std::size_t i = 0; i < r.hands.size(); ++i) s.hand[i].target.y = std::max(s.hand[i].target.y, 0.4f * r.lie);
    const Pose start = pose;
    Vec3 root = s.root;
    PoseFrame frame;
    auto trunk = [&]() {
        pose = start;
        State t = s;
        t.root = root;
        pose_trunk(r, t, pose);
        frame = pose_frame(sk, pose);
    };
    trunk();
    std::array<Vec3, 2> world{};
    for (int pass = 0; pass < 6; ++pass) {
        Vec3 move{};
        auto reach = [&](const Limb3& l, const LimbState& ls) {
            const Vec3 to = ls.target - frame.pos[std::size_t(l.a)];
            const float d = length(to), most = 0.98f * (l.l1 + l.l2);
            // Nor folded tight: near its least length a small move of the hips spins the limb around.
            const float least = std::max(1.05f * std::fabs(l.l1 - l.l2), 0.3f * (l.l1 + l.l2));
            const float want = clamp(d, least, most);
            if (d > 1e-5f && want != d && ls.planted > 0.0f)
                move += to * ((d - want) / d * clamp(ls.planted, 0.0f, 1.0f));
        };
        for (std::size_t i = 0; i < r.hands.size(); ++i) {  // a free hand goes where its shoulder goes
            LimbState& h = s.hand[i];
            const float w = clamp(h.free, 0.0f, 1.0f);
            const Vec3 carried = frame.pos[std::size_t(r.hands[i].a)] + h.offset;
            if (pass == 0) world[i] = h.target;
            h.target = world[i] * (1.0f - w) + carried * w;
            h.target.y = std::max(h.target.y, 0.4f * r.lie);
        }
        for (std::size_t i = 0; i < r.feet.size(); ++i) reach(r.feet[i], s.foot[i]);
        for (std::size_t i = 0; i < r.hands.size(); ++i) reach(r.hands[i], s.hand[i]);
        root += move * 0.6f;
        frame.pos.clear();
        trunk();
        float low = 1e9f;
        for (int n : r.body) low = std::min(low, frame.pos[std::size_t(n)].y);
        if (low < r.lie) {
            root.y += r.lie - low;
            trunk();
        }
    }
    auto limb = [&](const Limb3& l, const LimbState& ls, bool foot) {
        // An arm that carries nothing stops short of straight, and eases into it: near straight the elbow's angle runs
        // away with the distance.
        Vec3 target = ls.target;
        if (!foot) {
            const Vec3 to = target - frame.pos[std::size_t(l.a)];
            const float full = l.l1 + l.l2, part = length(to) / full, over = part - 0.85f;
            if (over > 0.0f) {
                const float eased = 0.85f + 0.12f * over / (over + 0.12f);
                target -= to * ((1.0f - eased / part) * (1.0f - clamp(ls.planted, 0.0f, 1.0f)));
            }
        }
        bend_limb(rig, l, pose, frame, target, ls.pole, 0.6f * r.lie);
        if (foot) {
            set_global_rotation(sk, pose, frame, l.c, Quat::from_euler_deg(ls.turn));
            return;
        }
        const Vec3 fore = frame.pos[std::size_t(l.c)] - frame.pos[std::size_t(l.b)];
        const float w = clamp(ls.dirWeight, 0.0f, 1.0f);
        const Vec3 dir = normalize(fore) * (1.0f - w) + ls.dir * w;
        // The smallest turn from where the hand points as it hangs from the forearm: the forearm's twist stays.
        const Vec3 now = frame.rot[std::size_t(l.c)].rotate(rig.axis[std::size_t(l.c)]);
        if (length_sq(dir) > 1e-6f && length_sq(now) > 0.5f)
            set_global_rotation(sk, pose, frame, l.c,
                                rotation_between(now, normalize(dir)) * frame.rot[std::size_t(l.c)]);
    };
    for (std::size_t i = 0; i < r.feet.size(); ++i) limb(r.feet[i], s.foot[i], true);
    for (std::size_t i = 0; i < r.hands.size(); ++i) limb(r.hands[i], s.hand[i], false);
}

struct Plant {
    int bone = -1;
    float from = 0.0f, to = 1.0f;
};

constexpr float kDone = 0.9f;  // the body stands from here on; the last tenth settles into the idle pose

// The trunk of a key state, for placing limbs from where its shoulders and hips are.
PoseFrame trunk_frame(const Rise& r, const State& s) {
    Pose pose = r.b->rig->rest;
    pose_trunk(r, s, pose);
    return pose_frame(*r.b->rig->skeleton, pose);
}

State standing(const Rise& r) {
    const Body& b = *r.b;
    const Rig3D& rig = *b.rig;
    State s;
    s.root = b.rootRest;
    for (std::size_t i = 0; i < r.feet.size(); ++i) {
        LimbState& f = s.foot[i];
        f.target = rig.rest_head(r.feet[i].c);
        // A humanoid's also points up, so that it still says where the knee goes when the leg lies along the ground (a
        // sitting one). A hind leg reaches down and back, the very direction an upward pole would leave undecided.
        f.pole = Vec3{0.0f, b.humanoid ? 0.7f : 0.0f, b.legs[i].poleSign};
        f.planted = 1.0f;
    }
    for (std::size_t i = 0; i < r.hands.size(); ++i) {
        LimbState& h = s.hand[i];
        h.target = rig.rest_head(r.hands[i].c);
        h.pole = Vec3{0.0f, 0.0f, -1.0f};
        h.dir = rig.axis[std::size_t(r.hands[i].c)];
        h.dirWeight = 1.0f;
    }
    return s;
}

// A humanoid from its front (`front`) or its back. `lead` is the side (0 left, 1 right) whose foot gets under the body
// first; `arms` is how much the hands take.
void humanoid_keys(const Rise& r, bool front, int lead, float arms, float hold, std::vector<Key>& keys,
                   std::vector<Plant>& plants) {
    const Body& b = *r.b;
    const Rig3D& rig = *b.rig;
    const int trail = 1 - lead;
    const float s = lead == 0 ? 1.0f : -1.0f;
    const float L = b.L, lie = r.lie, H = b.rootRest.y;
    const float L1 = r.feet[0].l1, L2 = r.feet[0].l2;
    const float A = r.hands[0].l1 + r.hands[0].l2;
    const float ay = rig.rest_head(r.feet[0].c).y;
    const float torso = std::max(rig.rest_head(r.hands[0].a).y - H, 0.1f * L);
    const float handY = 0.5f * lie;
    const bool hands = arms >= 0.2f;
    auto sx = [](int side) { return side == 0 ? 1.0f : -1.0f; };
    auto si = [](int side) { return std::size_t(side); };
    auto shoulder = [&](const State& st, int side) { return trunk_frame(r, st).pos[std::size_t(r.hands[si(side)].a)]; };
    // A free hand, placed from its shoulder.
    auto free_hand = [&](State& st, int side, Vec3 offset, Vec3 pole) {
        LimbState& h = st.hand[si(side)];
        h.target = shoulder(st, side) + offset;
        h.offset = offset;
        h.free = 1.0f;
        h.pole = pole;
        h.dir = Vec3{};
        h.dirWeight = 0.0f;
        h.planted = 0.0f;
    };
    const State up = standing(r);

    if (front) {
        const float zp = -0.45f * L;
        State lying = up;
        lying.root = {0.0f, lie, zp};
        lying.rot = {90.0f, 3.0f * s, -4.0f * s};
        lying.spine = {0.0f, 4.0f * s, 3.0f * s};
        lying.neck = {-6.0f, 16.0f * s, 0.0f};
        lying.head = {-4.0f, 38.0f * s, 0.0f};
        for (int side = 0; side < 2; ++side) {
            LimbState& f = lying.foot[si(side)];
            const float back = side == lead ? 0.86f : 0.96f;
            f.target = {rig.rest_head(r.feet[si(side)].c).x + sx(side) * (side == lead ? 0.14f : 0.04f) * L, lie,
                        zp - back * L};
            f.pole = {sx(side), 0.0f, 0.1f};
            f.turn = {155.0f, 0.0f, 0.0f};
            f.planted = 0.0f;
        }
        free_hand(lying, lead, {s * 0.35f * A, 0.0f, 0.45f * A}, {s, 0.3f, -0.2f});
        free_hand(lying, trail, {sx(trail) * 0.22f * A, 0.0f, -0.6f * A}, {sx(trail), 0.6f, 0.0f});
        for (int side = 0; side < 2; ++side) {
            lying.hand[si(side)].target.y = handY;
            lying.hand[si(side)].dir = side == lead ? Vec3{0.0f, 0.0f, 1.0f} : Vec3{sx(side), 0.0f, -0.4f};
            lying.hand[si(side)].dirWeight = 1.0f;
        }

        // Hands under the shoulders.
        State ready = lying;
        ready.rot = {90.0f, 0.0f, 0.0f};
        ready.spine = {-6.0f, 0.0f, 0.0f};
        ready.neck = {-14.0f, 0.0f, 0.0f};
        ready.head = {-8.0f, 6.0f * s, 0.0f};
        for (int side = 0; side < 2; ++side) {
            const Vec3 sh = shoulder(ready, side);
            LimbState& h = ready.hand[si(side)];
            if (hands) {
                h.target = {sh.x + sx(side) * 0.14f * A, handY, sh.z - 0.06f * A};
                h.free = 0.0f;
                h.pole = {sx(side), 0.7f, -0.8f};
                h.dir = {0.0f, 0.0f, 1.0f};
                h.dirWeight = 1.0f;
                h.planted = 1.0f;
            } else {
                free_hand(ready, side, {sx(side) * 0.25f * A, 0.0f, -0.7f * A}, {sx(side), 0.8f, 0.0f});
                ready.hand[si(side)].target.y = handY;
            }
        }
        State lifting = lying;
        lifting.rot = {90.0f, 1.0f * s, -2.0f * s};
        lifting.head = {-8.0f, 20.0f * s, 0.0f};
        lifting.neck = {-12.0f, 8.0f * s, 0.0f};
        for (int side = 0; side < 2; ++side) {
            LimbState& h = lifting.hand[si(side)];
            h.target = (lying.hand[si(side)].target + ready.hand[si(side)].target) * 0.5f;
            h.target.x += sx(side) * 0.2f * A;
            h.target.y += 0.14f * A;
            h.free = 0.0f;
            h.pole = {sx(side), 0.8f, -0.4f};
            h.dir = {sx(side), 0.0f, side == lead ? 0.7f : 0.2f};
        }

        // On hands and knees.
        const float kneeY = 0.8f * lie, kz = zp - 0.1f * L;
        State fours = ready;
        fours.root = {0.0f, kneeY + 0.95f * L1, kz + 0.08f * L1};
        const float shoulderY = handY + std::min(0.93f * A, fours.root.y - handY + 0.25f * torso);
        float pitch = degrees(det::acos(clamp((shoulderY - fours.root.y) / torso, -0.2f, 0.85f)));
        pitch += 15.0f * (1.0f - arms);
        fours.rot = {pitch, 0.0f, 3.0f * s};
        fours.spine = {4.0f, 0.0f, 0.0f};
        fours.neck = {-0.25f * pitch, 0.0f, 0.0f};
        fours.head = {-0.25f * pitch, 0.0f, 0.0f};
        for (int side = 0; side < 2; ++side) {
            LimbState& f = fours.foot[si(side)];
            f.target = {rig.rest_head(r.feet[si(side)].c).x * 1.2f, lie, kz - 0.95f * L2};
            f.pole = {sx(side) * 0.15f, -1.0f, 0.4f};
            f.turn = {150.0f, 0.0f, 0.0f};
            if (!hands) free_hand(fours, side, {sx(side) * 0.3f * A, -0.8f * A, 0.3f * A}, {sx(side), 0.2f, -1.0f});
        }

        // Half kneeling: the leading foot is planted where it will stand.
        State kneel = fours;
        kneel.root = {s * 0.02f * L, kneeY + 0.93f * L1, kz + 0.38f * L1};
        kneel.rot = {28.0f, -4.0f * s, 0.0f};
        kneel.spine = {8.0f, -4.0f * s, 0.0f};
        kneel.neck = {-8.0f, 0.0f, 0.0f};
        kneel.head = {-10.0f, 0.0f, 0.0f};
        kneel.foot[si(lead)] = up.foot[si(lead)];
        if (hands) {  // the leading hand on its knee, the other free
            LimbState& h = kneel.hand[si(lead)];
            h.target = {rig.rest_head(r.feet[si(lead)].c).x * 1.3f, ay + 0.97f * L2 + lie, 0.12f * L2};
            h.free = 0.0f;
            h.pole = {s, 0.0f, -0.8f};
            h.dir = {0.0f, -0.4f, 1.0f};
            h.dirWeight = 0.8f;
            h.planted = 0.0f;
        } else {
            free_hand(kneel, lead, {s * 0.3f * A, -0.8f * A, 0.35f * A}, {s, 0.0f, -1.0f});
        }
        free_hand(kneel, trail, {sx(trail) * 0.3f * A, -0.85f * A, 0.2f * A}, {sx(trail), 0.0f, -1.0f});

        State swing = fours;
        swing.root = (fours.root + kneel.root) * 0.5f;
        swing.rot = {0.55f * pitch + 14.0f, -2.0f * s, 4.0f * s};
        LimbState& step = swing.foot[si(lead)];
        step.target = (fours.foot[si(lead)].target + up.foot[si(lead)].target) * 0.5f;
        step.target.x += s * 0.34f * L;
        step.target.y += 0.07f * L;
        step.pole = {s * 0.3f, 0.3f, 1.0f};
        step.turn = {55.0f, 0.0f, 0.0f};
        free_hand(swing, lead, {s * 0.35f * A, -0.75f * A, 0.25f * A}, {s, 0.2f, -1.0f});
        if (hands) {  // the trailing hand still pushes
            swing.hand[si(trail)] = ready.hand[si(trail)];
        } else {
            free_hand(swing, trail, {sx(trail) * 0.3f * A, -0.8f * A, 0.3f * A}, {sx(trail), 0.2f, -1.0f});
        }

        State rising = kneel;
        rising.root = {s * 0.04f * L, ay + 0.76f * (H - ay), -0.14f * L};
        rising.rot = {26.0f, -2.0f * s, 0.0f};
        rising.spine = {6.0f, 0.0f, 0.0f};
        rising.neck = {-6.0f, 0.0f, 0.0f};
        rising.head = {-8.0f, 0.0f, 0.0f};
        for (int side = 0; side < 2; ++side)
            free_hand(rising, side, {sx(side) * 0.3f * A, -0.9f * A, 0.15f * A}, {sx(side), 0.0f, -1.0f});

        LimbState& follow = rising.foot[si(trail)];  // the trailing foot leaves the ground as the hips rise
        follow.target = fours.foot[si(trail)].target * 0.65f + up.foot[si(trail)].target * 0.35f;
        follow.target.y = lie + 0.09f * L;
        follow.pole = {sx(trail) * 0.1f, -0.3f, 1.0f};
        follow.turn = {120.0f, 0.0f, 0.0f};

        State passing = rising;
        passing.root = (rising.root + up.root) * 0.5f;
        passing.rot = {14.0f, 0.0f, 0.0f};
        passing.spine = {3.0f, 0.0f, 0.0f};
        passing.neck = {-3.0f, 0.0f, 0.0f};
        passing.head = {-3.0f, 0.0f, 0.0f};
        LimbState& last = passing.foot[si(trail)];
        last.target = (fours.foot[si(trail)].target + up.foot[si(trail)].target) * 0.5f;
        last.target.y = ay + 0.12f * L;
        last.pole = {0.0f, 0.3f, 1.0f};
        last.turn = {50.0f, 0.0f, 0.0f};
        last.planted = 0.0f;
        for (int side = 0; side < 2; ++side)
            free_hand(passing, side, {sx(side) * 0.6f * A, -0.7f * A, 0.1f * A}, {sx(side) * 0.3f, 0.0f, -1.0f});

        const float release = 0.43f;
        auto offsets = [&]() {
            for (Key& k : keys)
                for (int side = 0; side < 2; ++side) {
                    LimbState& h = k.s.hand[si(side)];
                    if (h.free < 0.5f) h.offset = h.target - shoulder(k.s, side);
                }
        };
        State leaving = fours;  // the hips leave all fours while the hands still carry them
        keys = {{0.0f, lying},  {hold, lying},   {0.18f, lifting}, {0.3f, ready}, {0.44f, leaving}, {0.54f, swing},
                {0.64f, kneel}, {0.71f, rising}, {0.81f, passing}, {kDone, up},   {1.0f, up}};
        if (hands) {
            keys[4].s.hand = ready.hand;
            plants.push_back({r.hands[si(lead)].c, 0.3f, release});
            plants.push_back({r.hands[si(trail)].c, 0.3f, 0.54f});
        }
        offsets();
        plants.push_back({r.feet[si(lead)].c, 0.64f, 1.0f});
        plants.push_back({r.feet[si(trail)].c, kDone, 1.0f});
        return;
    }

    // From the back.
    const float zs = -0.5f * L;
    State lying = up;
    lying.root = {0.0f, lie, zs};
    lying.rot = {-90.0f, 3.0f * s, 5.0f * s};
    lying.spine = {0.0f, -3.0f * s, 2.0f * s};
    lying.neck = {4.0f, 14.0f * s, 0.0f};
    lying.head = {2.0f, 24.0f * s, 0.0f};
    for (int side = 0; side < 2; ++side) {
        LimbState& f = lying.foot[si(side)];
        const float out = side == lead ? 0.86f : 0.96f;
        f.target = {rig.rest_head(r.feet[si(side)].c).x + sx(side) * (side == lead ? 0.1f : 0.04f) * L, lie,
                    zs + out * L};
        f.pole = {sx(side) * 0.4f, 1.0f, 0.0f};
        f.turn = {-65.0f, sx(side) * 18.0f, 0.0f};
        f.planted = 0.0f;
    }
    free_hand(lying, lead, {s * 0.3f * A, 0.0f, 0.82f * A}, {s, 0.2f, 0.0f});
    free_hand(lying, trail, {sx(trail) * 0.72f * A, 0.0f, 0.3f * A}, {sx(trail), 0.2f, -0.5f});
    for (int side = 0; side < 2; ++side) {
        lying.hand[si(side)].target.y = handY;
        lying.hand[si(side)].dir = {sx(side) * 0.3f, 0.0f, 1.0f};
        lying.hand[si(side)].dirWeight = 1.0f;
    }

    // Sitting up, the leading foot drawn in: a long torso on short arms leans further back to reach the ground.
    State sit = lying;
    sit.root = {0.0f, lie, zs};
    const float lean = std::max(28.0f, degrees(det::acos(clamp(0.75f * A / torso, 0.0f, 1.0f))));
    sit.rot = {-std::min(lean, 72.0f), -5.0f * s, -5.0f * s};
    sit.spine = {26.0f + 10.0f * (1.0f - arms), -8.0f * s, 0.0f};
    sit.neck = {8.0f, 0.0f, 0.0f};
    sit.head = {4.0f, 0.0f, 0.0f};
    sit.foot[si(lead)] = up.foot[si(lead)];
    while (hands && shoulder(sit, trail).y - handY > 0.75f * A && sit.rot.x > -82.0f) {
        sit.rot.x -= 3.0f;
        sit.spine.x = std::max(sit.spine.x - 3.0f, 0.0f);
    }
    sit.foot[si(trail)].pole = {sx(trail), 0.5f, 0.0f};
    free_hand(sit, lead, {s * 0.2f * A, -0.45f * A, 0.75f * A}, {s, -0.2f, -0.8f});
    if (hands) {
        LimbState& h = sit.hand[si(trail)];
        const Vec3 sh = shoulder(sit, trail);
        const float dy = sh.y - handY;
        const float room = std::sqrt(std::max(0.81f * A * A - dy * dy, 0.0f));
        h.target = {sh.x + sx(trail) * 0.3f * room, handY, sh.z - 0.75f * room};
        h.free = 0.0f;
        h.pole = {sx(trail) * 0.4f, 0.2f, -1.0f};
        h.dir = normalize(Vec3{sx(trail), 0.0f, -0.6f});
        h.dirWeight = 1.0f;
        h.planted = 1.0f;
    } else {
        free_hand(sit, trail, {sx(trail) * 0.2f * A, -0.45f * A, 0.75f * A}, {sx(trail), -0.2f, -0.8f});
    }

    State curl = lying;  // the head and shoulders come off the ground, the leading knee rises
    curl.root = {0.0f, lie, zs};
    curl.rot = {-72.0f, 0.0f, 2.0f * s};
    curl.spine = {20.0f, -4.0f * s, 0.0f};
    curl.neck = {20.0f, 4.0f * s, 0.0f};
    curl.head = {10.0f, 4.0f * s, 0.0f};
    LimbState& draw = curl.foot[si(lead)];
    draw.target = (lying.foot[si(lead)].target + up.foot[si(lead)].target) * 0.5f;
    draw.target.y = ay + 0.14f * L;
    draw.turn = {-25.0f, 0.0f, 0.0f};
    for (int side = 0; side < 2; ++side) {
        LimbState& h = curl.hand[si(side)];
        h.target = (lying.hand[si(side)].target + sit.hand[si(side)].target) * 0.5f;
        h.target.x += sx(side) * 0.15f * A;
        h.target.y += 0.15f * A;
        h.free = 0.0f;
        h.pole = {sx(side), 0.3f, -0.8f};
        h.dir = sit.hand[si(side)].dir;
    }

    State rock = sit;  // the weight comes forward over the leading foot, the other leg folds in
    rock.root = {s * 0.05f * L, lie + 0.22f * (H - lie), zs * 0.72f};
    rock.rot = {4.0f, -3.0f * s, -3.0f * s};
    rock.spine = {26.0f, -4.0f * s, 0.0f};
    rock.neck = {-6.0f, 0.0f, 0.0f};
    rock.head = {-8.0f, 0.0f, 0.0f};
    LimbState& fold = rock.foot[si(trail)];
    fold.target = (lying.foot[si(trail)].target + up.foot[si(trail)].target) * 0.5f;
    fold.target.x += sx(trail) * 0.24f * L;
    fold.target.y = ay + 0.16f * L;
    fold.pole = {sx(trail) * 0.3f, 1.0f, 0.4f};
    fold.turn = {-15.0f, sx(trail) * 15.0f, 0.0f};
    free_hand(rock, lead, {s * 0.2f * A, -0.35f * A, 0.85f * A}, {s, -0.4f, -0.6f});
    free_hand(rock, trail, {sx(trail) * 0.2f * A, -0.35f * A, 0.85f * A}, {sx(trail), -0.4f, -0.6f});

    State push = sit;  // the chest starts forward while the hand is still on the ground
    push.root = sit.root * 0.85f + rock.root * 0.15f;
    push.rot = sit.rot * 0.85f + rock.rot * 0.15f;
    push.spine = sit.spine * 0.85f + rock.spine * 0.15f;

    State squat = up;
    squat.root = {0.0f, ay + 0.46f * (H - ay), -0.24f * L};
    squat.rot = {24.0f, 0.0f, 2.0f * s};
    squat.spine = {16.0f, 0.0f, 0.0f};
    squat.neck = {-12.0f, 0.0f, 0.0f};
    squat.head = {-12.0f, 0.0f, 0.0f};
    for (int side = 0; side < 2; ++side)
        free_hand(squat, side, {sx(side) * 0.18f * A, -0.45f * A, 0.82f * A}, {sx(side), -0.6f, -0.4f});

    State rising = squat;
    rising.root = {0.0f, ay + 0.82f * (H - ay), -0.09f * L};
    rising.rot = {13.0f, 0.0f, 0.0f};
    rising.spine = {6.0f, 0.0f, 0.0f};
    rising.neck = {-5.0f, 0.0f, 0.0f};
    rising.head = {-5.0f, 0.0f, 0.0f};
    for (int side = 0; side < 2; ++side)
        free_hand(rising, side, {sx(side) * 0.5f * A, -0.75f * A, 0.35f * A}, {sx(side) * 0.3f, -0.2f, -1.0f});

    keys = {{0.0f, lying}, {hold, lying},  {0.19f, curl},   {0.34f, sit}, {0.41f, push},
            {0.52f, rock}, {0.66f, squat}, {0.78f, rising}, {kDone, up},  {1.0f, up}};
    for (Key& k : keys)
        for (int side = 0; side < 2; ++side) {
            LimbState& h = k.s.hand[si(side)];
            if (h.free < 0.5f) h.offset = h.target - shoulder(k.s, side);
        }
    if (hands) plants.push_back({r.hands[si(trail)].c, 0.34f, 0.41f});
    plants.push_back({r.feet[si(lead)].c, 0.34f, 1.0f});
    plants.push_back({r.feet[si(trail)].c, 0.66f, 1.0f});
}

// A quadruped or a bird from its side (`s` 1: lying on its left, -1: on its right): the head lifts, the body rolls onto
// its chest, the front legs prop it up, the hind legs raise it.
void side_keys(const Rise& r, float s, int lead, float arms, float hold, std::vector<Key>& keys,
               std::vector<Plant>& plants) {
    const Body& b = *r.b;
    const Rig3D& rig = *b.rig;
    const float L = b.L, lie = r.lie, H = b.rootRest.y;
    const State up = standing(r);
    float ay = 1e9f;
    for (const Limb3& l : r.feet) ay = std::min(ay, rig.rest_head(l.c).y);

    State lying = up;
    lying.root = {s * 0.2f * L, lie, b.rootRest.z};
    lying.rot = {0.0f, 3.0f * s, -88.0f * s};
    lying.spine = {0.0f, 5.0f * s, 0.0f};
    lying.neck = {6.0f, 20.0f * s, 0.0f};
    lying.head = {4.0f, 12.0f * s, 0.0f};
    lying.tail = -10.0f;
    lying.wingFold = b.bird ? 0.95f : 0.0f;
    {
        const PoseFrame fr = trunk_frame(r, lying);
        float low = 1e9f;
        for (int n : r.body) low = std::min(low, fr.pos[std::size_t(n)].y);
        lying.root.y += std::max(lie - low, 0.0f);
    }
    const Quat onSide = Quat::from_euler_deg(lying.rot);
    const PoseFrame fr = trunk_frame(r, lying);
    for (std::size_t i = 0; i < r.feet.size(); ++i) {
        LimbState& f = lying.foot[i];
        const Leg& leg = b.legs[i];
        const bool upper = leg.left != (s > 0.0f);
        const Vec3 hip = fr.pos[std::size_t(r.feet[i].a)];
        const Vec3 rest = rig.rest_head(r.feet[i].c) - rig.rest_head(r.feet[i].a);
        const float ahead = (upper ? 0.34f : 0.14f) * leg.len;
        f.target = hip + onSide.rotate(rest * (upper ? 0.82f : 0.92f)) + Vec3{0.0f, 0.0f, ahead};
        f.target.y = upper ? 1.2f * lie : 0.6f * lie;
        f.pole = {0.0f, 0.8f, leg.poleSign};
        f.turn = {upper ? 20.0f : 10.0f, 0.0f, lying.rot.z};
        f.planted = 0.0f;
    }

    State look = lying;  // the head comes up, the upper legs gather
    look.rot = {0.0f, 2.0f * s, -74.0f * s};
    look.spine = {0.0f, 2.0f * s, -6.0f * s};
    look.neck = {-8.0f, -12.0f * s, 14.0f * s};
    look.head = {0.0f, -4.0f * s, 20.0f * s};

    const float chestY = std::max(lie, ay + 0.3f * (H - ay));
    State chest = up;
    chest.root = {s * 0.06f * L, chestY, b.rootRest.z};
    chest.rot = {0.0f, 0.0f, -6.0f * s};
    chest.spine = {0.0f, 0.0f, 0.0f};
    chest.neck = {-12.0f, 0.0f, 0.0f};
    chest.head = {10.0f, 0.0f, 0.0f};
    chest.tail = -6.0f;
    chest.wingFold = b.bird ? 0.5f * (1.0f - arms) : 0.0f;
    chest.wingOpen = b.bird ? 0.6f * arms : 0.0f;
    for (std::size_t i = 0; i < r.feet.size(); ++i) {
        const Leg& leg = b.legs[i];
        const float side = leg.left ? 1.0f : -1.0f;
        LimbState& f = chest.foot[i];
        const Vec3 rest = rig.rest_head(r.feet[i].c);
        const float ahead = leg.front
                                ? (leg.left == (lead == 0) ? 0.65f : 0.5f)
                                : (b.bird ? 0.4f : 0.15f);  // a bird's well ahead: under its hips it would fold flat
        f.target = {rest.x * (leg.front ? 1.2f : 1.7f), rest.y, rest.z + ahead * leg.len};
        f.pole = leg.front ? Vec3{side, 0.4f, 0.5f * leg.poleSign} : Vec3{side, 0.2f, 0.5f * leg.poleSign};
        if (b.bird) f.pole = Vec3{side, 0.6f, 0.0f};  // its feet lie ahead of the hips: fore and aft says nothing
        f.planted = 0.0f;
    }

    State roll = lying;  // half way onto the chest, the legs swinging in under the body
    roll.root = (look.root + chest.root) * 0.5f;
    roll.rot = {0.0f, 0.0f, -40.0f * s};
    roll.spine = {0.0f, 0.0f, -4.0f * s};
    roll.neck = {-14.0f, -6.0f * s, 8.0f * s};
    roll.head = {4.0f, 0.0f, 8.0f * s};
    roll.wingFold = b.bird ? 0.7f : 0.0f;
    roll.wingOpen = b.bird ? 0.25f * arms : 0.0f;
    for (std::size_t i = 0; i < r.feet.size(); ++i) {
        LimbState& f = roll.foot[i];
        f.target = (lying.foot[i].target + chest.foot[i].target) * 0.5f;
        f.pole = chest.foot[i].pole;
        f.turn = {10.0f, 0.0f, -35.0f * s};
    }

    // The front legs straighten under the chest (a quadruped sits); a bird only gathers its feet.
    float frontZ = 0.0f, hindZ = 0.0f;
    for (std::size_t i = 0; i < r.feet.size(); ++i)
        (b.legs[i].front ? frontZ : hindZ) += 0.5f * rig.rest_head(r.feet[i].a).z;
    const float span = std::max(frontZ - hindZ, 0.3f * L);
    const float rise = b.quad ? (0.2f + 0.2f * arms) * (H - chestY) : 0.0f;
    State sit = up;
    // The hips go back and stay off the ground: the hind feet are where they will stand, so under or ahead of the hips.
    float hindLen = 0.0f;
    for (const Leg& leg : b.legs)
        if (!leg.front) hindLen = leg.len;
    sit.root = {0.0f, chestY + 0.35f * (H - ay), b.rootRest.z - 0.25f * hindLen};
    sit.rot = {-degrees(det::atan2(rise, span)), 0.0f, 0.0f};
    sit.neck = {8.0f, 0.0f, 0.0f};
    sit.head = {4.0f, 0.0f, 0.0f};
    sit.tail = -12.0f;
    sit.wingOpen = b.bird ? 0.4f * arms : 0.0f;
    for (std::size_t i = 0; i < r.feet.size(); ++i) {
        const float side = b.legs[i].left ? 1.0f : -1.0f;
        if (b.bird)
            sit.foot[i].pole = {side, 0.6f, 0.3f * b.legs[i].poleSign};
        else
            sit.foot[i].pole.x = 0.3f * side;
    }

    State half = up;
    half.root = {0.0f, ay + 0.85f * (H - ay), b.rootRest.z - 0.08f * hindLen};
    half.rot = {b.quad ? -5.0f : 12.0f, 0.0f, 0.0f};
    half.neck = {4.0f, 0.0f, 0.0f};
    half.wingOpen = b.bird ? 0.25f * arms : 0.0f;

    // The legs that step into place lift on the way.
    State step = sit;
    step.root = (chest.root + sit.root) * 0.5f;
    step.rot = sit.rot * 0.4f;
    step.neck = {-4.0f, 0.0f, 0.0f};
    step.wingOpen = b.bird ? 0.55f * arms : 0.0f;
    for (std::size_t i = 0; i < r.feet.size(); ++i) {
        step.foot[i].target = (chest.foot[i].target + sit.foot[i].target) * 0.5f;
        step.foot[i].target.x *= 1.35f;  // out to the side, not up: a paw under its own hip would swing fast
        step.foot[i].target.y += 0.04f * L;
        step.foot[i].planted = 0.0f;
    }

    keys = {{0.0f, lying}, {hold, lying}, {0.2f, look},  {0.34f, roll}, {0.48f, chest},
            {0.58f, step}, {0.68f, sit},  {0.78f, half}, {kDone, up},   {1.0f, up}};
    for (const Limb3& l : r.feet) plants.push_back({l.c, 0.68f, 1.0f});
}

Result<Anim3DClip> make_get_up(const Rig3D& rig, const Json& paramsIn, const char* kind, bool front) {
    auto bodyR = make_body(rig, kind);
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    Params p(paramsIn);
    const float duration = p.num("duration", b.humanoid ? 2.8f : 2.4f, 1.0f, 8.0f);
    const std::string side = p.str("side", "r", {"l", "r"});
    const float arms = p.num("arms", 1.0f, 0.0f, 1.0f);
    // A default of four decimals is the same float when the recorded parameters are read back.
    const float lie =
        p.num("lieHeight", std::round(400.0f * b.height) / 10000.0f, 0.0f, 0.2f * std::max(b.height, 0.1f));
    const std::string event = p.str("event", "up");
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();

    Rise r;
    r.b = &b;
    r.lie = lie;
    for (const Leg& l : b.legs) r.feet.push_back(make_limb(rig, l.a, l.b, l.c, Vec3{0.0f, 0.0f, l.poleSign}));
    if (b.humanoid) {
        for (int s = 0; s < 2; ++s) {
            if (b.arm[s][0] < 0 || b.arm[s][1] < 0 || b.arm[s][2] < 0 ||
                rig.skeleton->nodes[std::size_t(b.arm[s][1])].parent != b.arm[s][0] ||
                rig.skeleton->nodes[std::size_t(b.arm[s][2])].parent != b.arm[s][1])
                return make_error(std::format("{} needs both arms of the rig (arm_upper, arm_lower and hand), and the "
                                              "{} one is incomplete",
                                              kind, s == 0 ? "left" : "right"),
                                  "Bake the rig with the humanoid template (rig.create).");
            r.hands.push_back(make_limb(rig, b.arm[s][0], b.arm[s][1], b.arm[s][2], Vec3{0.0f, 0.0f, -1.0f}));
        }
    }
    for (const auto* limbs : {&r.feet, &r.hands})
        for (const Limb3& l : *limbs)
            if (l.l1 < 1e-3f || l.l2 < 1e-3f)
                return make_error(
                    std::format("{} needs limbs with a length: '{}' or '{}' starts where the next bone does", kind,
                                rig.skeleton->nodes[std::size_t(l.a)].name, rig.skeleton->nodes[std::size_t(l.b)].name),
                    "Check the rig fit with rig.info.");
    for (int n : rig.bones) {
        bool limb = false;
        for (const auto* limbs : {&r.feet, &r.hands})
            for (const Limb3& l : *limbs)
                limb = limb || n == l.b || std::find(l.below.begin(), l.below.end(), n) != l.below.end();
        if (!limb) r.body.push_back(n);
    }

    // The pose the clip ends in: the first one of the rig's idle.
    auto idle = generate_anim3d(rig, "idle");
    if (!idle) return idle.error();
    Pose last = rig.rest;
    sample_anim3d(*idle, bind_anim3d(*idle, *rig.skeleton), *rig.skeleton, 0.0f, last);

    std::vector<Key> keys;
    std::vector<Plant> plants;
    // The resting pose does not move for 0.12 s, up to the next sample (build_clip's count); with very few samples a second
    // it stops at 0.15 of the clip, before the first movement.
    const float samples = std::max(2.0f, std::ceil(duration * fps - 1e-4f));
    const float hold = std::min(std::ceil(0.12f / duration * samples - 1e-4f) / samples, 0.15f);
    const int lead = side == "l" ? 0 : 1;
    if (b.humanoid)
        humanoid_keys(r, front, lead, arms, hold, keys, plants);
    else
        side_keys(r, front ? 1.0f : -1.0f, lead, arms, hold, keys, plants);

    PoseFn posing = [&](float u, float, Pose& pose) {
        pose_rise(r, state_at(keys, u), pose);
        const float w = smooth((u - kDone) / (1.0f - kDone));
        if (w <= 0.0f) return;
        for (std::size_t i = 0; i < pose.rotation.size(); ++i) {
            pose.rotation[i] = w >= 1.0f ? last.rotation[i] : slerp(pose.rotation[i], last.rotation[i], w);
            pose.translation[i] += (last.translation[i] - pose.translation[i]) * w;
        }
    };
    Anim3DClip clip = build_clip(rig, duration, fps, false, posing, true);
    for (const Plant& pl : plants) {
        Anim3DContact c;
        c.bone = rig.skeleton->nodes[std::size_t(pl.bone)].name;
        c.from = pl.from * duration;
        c.to = pl.to * duration;
        clip.contacts.push_back(c);
    }
    add_event(clip, event, kDone * duration);
    const char* from = b.humanoid ? (front ? "lying face down" : "lying on the back")
                                  : (front ? "lying on the left side" : "lying on the right side");
    finish_clip(clip, kind, p, doc, std::format("{}: gets up from {} in {:.2f} s", kind, from, duration));
    // Where the hips lie in the clip's first pose, for whoever places the entity over a body at rest.
    Pose lying = rig.rest;
    sample_anim3d(clip, bind_anim3d(clip, *rig.skeleton), *rig.skeleton, 0.0f, lying);
    const Vec3 hips = pose_frame(*rig.skeleton, lying).pos[std::size_t(b.root)];
    Json at = Json::array();
    for (int i = 0; i < 3; ++i) at.push_back(std::round(double(hips[i]) * 1e4) / 1e4);
    clip.generated["lyingHips"] = std::move(at);
    return clip;
}

}  // namespace

void append_kinds_getup(std::vector<GenKind>& out) {
    Json params = Json::array();
    params.push_back(catalog_param("duration", "Seconds from the resting pose to standing.",
                                   "2.8 (humanoid), 2.4 (quadruped, bird)", 1, 8));
    params.push_back(catalog_param("side",
                                   "The leading side, l or r: a humanoid's foot that gets under the body first (and "
                                   "from the front, the hand that reaches up), a quadruped's front leg that reaches "
                                   "furthest. A bird is not changed by it.",
                                   "r"));
    params.push_back(catalog_param("arms",
                                   "How much the arms help. A humanoid below 0.2 gets up without leaning on its "
                                   "hands; a quadruped with more sits up higher on its front legs; a bird with "
                                   "more opens its wings further.",
                                   1, 0, 1));
    params.push_back(catalog_param("lieHeight",
                                   "Height of the lowest bone of the body above the ground (y = 0) while it lies, "
                                   "model units, as in death; at most 0.2 x the height of the rig.",
                                   "0.04 x the height of the rig", 0, 100));
    params.push_back(
        catalog_param("event", "Name of the clip event when the body stands (0.9 of the clip); empty = none.", "up"));
    auto add = [&](const char* name, const char* doc, bool front) {
        GenKind k;
        k.name = name;
        k.doc = doc;
        k.templatesText = "humanoid, quadruped, bird";
        k.templates = {"humanoid", "quadruped", "bird"};
        k.params = params;
        k.make = [name, front](const Rig3D& rig, const Json& pr) { return make_get_up(rig, pr, name, front); };
        out.push_back(std::move(k));
    };
    add("get_up_front",
        "Gets up from the ground and plays once: a humanoid lying face down puts its hands under its shoulders, pushes "
        "up, brings a knee forward and stands; a quadruped or bird lying on its LEFT side rolls onto its chest and "
        "rises, front legs first. Starts still, in a resting pose, and ends in the first pose of idle. Play it with "
        "Animator.rootMotion off.",
        true);
    add("get_up_back",
        "Gets up from the ground and plays once: a humanoid lying on its back sits up, leans on a hand, gets its feet "
        "under it and stands; a quadruped or bird lying on its RIGHT side rolls onto its chest and rises, front legs "
        "first. Starts still, in a resting pose, and ends in the first pose of idle. Play it with Animator.rootMotion "
        "off.",
        false);
}

}  // namespace fa::anim3d_gen_detail
