#include "net_hits.h"

#include <algorithm>
#include <cmath>

#include "engine_impl.h"
#include "fa/scene/components.h"
#include "net_input.h"
#include "net_internal.h"
#include "net_predict.h"

namespace fa::net {

namespace {

bool by_entity(const Entity a, const Entity b) { return a.bits() < b.bits(); }

// How far the colliders of `e` reach from its position; negative: it has none that queries see.
float collider_reach(const World& world, Entity e, const Mat4& m) {
    float scale = 0.0f;
    for (int c = 0; c < 3; ++c) scale = std::max(scale, length(Vec3{m.at(c, 0), m.at(c, 1), m.at(c, 2)}));
    float reach = -1.0f;
    if (const Collider2D* c = world.get<Collider2D>(e); c && c->enabled) {
        const float own = c->shape == ColliderShape::Circle ? c->radius : length(c->size) * 0.5f;
        reach = (own + length(c->offset)) * scale;
    }
    if (const CharacterController3D* c = world.get<CharacterController3D>(e)) {
        // Its capsule is what physics has for it, with or without a Collider3D.
        const float own = std::max(c->height * 0.5f, c->radius);
        reach = std::max(reach, (own + length(c->center)) * scale);
    } else if (const Collider3D* body = world.get<Collider3D>(e); body && body->enabled) {
        float own = 1e9f;  // a mesh, a hull or a heightfield: every query asks it
        if (body->shape == ColliderShape3D::Box) own = length(body->size) * 0.5f;
        if (body->shape == ColliderShape3D::Sphere) own = body->radius;
        if (body->shape == ColliderShape3D::Capsule) own = body->height * 0.5f + body->radius;
        reach = std::max(reach, (own + length(body->offset)) * scale);
    }
    return reach;
}

}  // namespace

void HitHistory::record(World& world, std::uint64_t tick, int tickRate) {
    const auto size = static_cast<std::size_t>(std::ceil(kSeconds * std::clamp(tickRate, 1, 1000))) + 2;
    if (ring_.size() != size) ring_.assign(size, {});
    latest_ = static_cast<std::size_t>(tick % size);
    Frame& frame = ring_[latest_];
    frame.tick = tick;
    frame.samples.clear();
    world.each<Networked>([&](Entity root, const Networked& n) {
        if (!n.rewindHits) return;
        stack_.clear();
        stack_.push_back(root);
        while (!stack_.empty()) {
            const Entity e = stack_.back();
            stack_.pop_back();
            if (e != root && world.get<Networked>(e)) continue;  // its own flag decides
            const Mat4 m = world.world_matrix(e);
            const float reach = collider_reach(world, e, m);
            if (reach >= 0.0f) frame.samples.push_back({{e, m, reach}, n.owner});
            for (const Entity child : world.children(e)) stack_.push_back(child);
        }
    });
    std::sort(frame.samples.begin(), frame.samples.end(),
              [](const Sample& a, const Sample& b) { return by_entity(a.pose.entity, b.pose.entity); });
}

void HitHistory::at(double view, std::int32_t peer, std::vector<PastPose>& out) const {
    out.clear();
    const Frame* before = nullptr;
    const Frame* after = nullptr;
    for (const Frame& f : ring_) {
        if (f.tick == 0) continue;
        const double tick = static_cast<double>(f.tick);
        if (tick <= view && (!before || f.tick > before->tick)) before = &f;
        if (tick >= view && (!after || f.tick < after->tick)) after = &f;
    }
    if (!before) before = after;
    if (!after) after = before;
    if (!before) return;
    const float t = after->tick == before->tick ? 0.0f
                                                : static_cast<float>((view - static_cast<double>(before->tick)) /
                                                                     static_cast<double>(after->tick - before->tick));
    for (const Sample& s : before->samples) {
        if (s.owner == peer) continue;  // its own: its machine draws them in the present
        PastPose pose = s.pose;
        const auto next = std::lower_bound(after->samples.begin(), after->samples.end(), pose.entity,
                                           [](const Sample& a, Entity e) { return by_entity(a.pose.entity, e); });
        if (next != after->samples.end() && next->pose.entity == pose.entity)
            for (int i = 0; i < 16; ++i) pose.transform.m[i] = lerp(pose.transform.m[i], next->pose.transform.m[i], t);
        out.push_back(pose);
    }
}

void HitHistory::clear() {
    for (Frame& f : ring_) {
        f.tick = 0;
        f.samples.clear();
    }
}

std::size_t HitHistory::kept() const { return ring_.empty() ? 0 : ring_[latest_].samples.size(); }

// ---------------------------------------------------------------------------------------------------------------------
// The session's end.
// ---------------------------------------------------------------------------------------------------------------------

void Replication::past_begin(Entity by) {
    State& s = *s_;
    if (s.role != SessionRole::Server) return;
    const Networked* n = networked_of(s.world(), by);
    if (!n || n->owner <= 0) return;
    ServerState& server = *s.server;
    const auto it = server.peers.find(static_cast<std::uint32_t>(n->owner));
    if (it == server.peers.end() || !it->second.input || it->second.input->view == 0) return;
    const Peer& peer = it->second;
    const PeerInput& input = *peer.input;
    // A player cannot claim it saw further back than its connection explains (earliest_view).
    const int sendRate = std::max(1, server.options.sendRate);
    const double between = std::max(1, (s.tick_rate() + sendRate - 1) / sendRate);
    const double waiting = input.newest > input.used ? static_cast<double>(input.newest - input.used) : 0.0;
    const double most = longest_view_delay(peer.rttFloor.value(peer.rtt), peer.rttVar, between, waiting,
                                           HitHistory::kSeconds * s.tick_rate());
    const auto now = static_cast<double>(s.tick);
    const double view = std::clamp(static_cast<double>(input.view) / kViewSteps, std::max(0.0, now - most), now);
    server.hits.at(view, n->owner, server.past);
    if (!server.past.empty()) s.game.physics.set_query_past(server.past);
}

void Replication::past_end() {
    if (s_->role == SessionRole::Server) s_->game.physics.clear_query_past();
}

}  // namespace fa::net
