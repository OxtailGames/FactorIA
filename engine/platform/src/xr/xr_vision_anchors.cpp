// The engine's anchors over ARKit's world anchors (xr_vision.h).
#include <algorithm>

#include "xr/xr_vision.h"

namespace fa::xr::vision {
namespace {

constexpr std::size_t kMaxSeen = 1024, kMaxFlights = 128;

}  // namespace

void Anchors::place(const std::string& name, const Mat4& m, bool tracked, Vec3 centre) {
    const anchors::Anchor* there = book_.find(name);
    if (!there) return;
    anchors::Anchor a = *there;
    a.state = tracked ? anchors::State::Tracked : anchors::State::Lost;
    if (tracked) {
        a.position = Vec3{m.at(3, 0), m.at(3, 1), m.at(3, 2)} - centre;
        a.orientation = rotation_of(m);
    }
    book_.put(std::move(a));
}

void Anchors::drop(const std::string& name, AnchorPlatform& platform, bool removeKept) {
    const auto it = held_.find(name);
    if (it == held_.end()) return;
    if (!it->second.id.empty() && (removeKept || !it->second.saved)) platform.remove(++serial_, it->second.id);
    held_.erase(it);
    std::erase_if(flights_, [&](const Flight& f) { return f.listing && f.name == name; });
}

void Anchors::apply(const anchors::Request& request, AnchorPlatform& platform, Vec3 centre) {
    const std::string& name = request.name;
    switch (request.kind) {
        case anchors::Request::Kind::Create:
        case anchors::Request::Kind::Load: {
            const bool load = request.kind == anchors::Request::Kind::Load;
            drop(name, platform, false);
            book_.erase(name);
            const Vec3 p = load ? Vec3{} : request.position;
            const Quat q = load ? Quat{} : request.orientation;
            if (flights_.size() >= kMaxFlights) {
                book_.refuse(name, "too many anchor requests are waiting for the headset");
                return;
            }
            if (!book_.put({name, anchors::State::Pending, p, q, {}, {}, {}})) {
                book_.refuse(name, anchors::full_error());
                return;
            }
            held_[name] = {};
            const std::uint32_t serial = ++serial_;
            if (load && request.id.empty()) {
                held_.erase(name);
                anchors::Anchor a = *book_.find(name);
                a.state = anchors::State::NotFound;
                book_.put(std::move(a));
                book_.answer(name, anchors::Answer::NotFound);
                return;
            }
            flights_.push_back({serial, name, load ? request.id : std::string(), load});
            if (load) {
                platform.list(serial);
                return;
            }
            Mat4 at = Mat4::identity();
            const Quat turn = normalize(q);
            const Vec3 columns[3] = {turn.rotate({1, 0, 0}), turn.rotate({0, 1, 0}), turn.rotate({0, 0, 1})};
            for (int c = 0; c < 3; ++c) {
                at.m[c * 4] = columns[c].x;
                at.m[c * 4 + 1] = columns[c].y;
                at.m[c * 4 + 2] = columns[c].z;
            }
            at.m[12] = p.x + centre.x;
            at.m[13] = p.y + centre.y;
            at.m[14] = p.z + centre.z;
            platform.add(serial, at);
            return;
        }
        case anchors::Request::Kind::Save: {
            const anchors::Anchor* a = book_.find(name);
            const auto held = held_.find(name);
            if (!a || held == held_.end() || held->second.id.empty() || a->state != anchors::State::Tracked) {
                book_.fail(name, "only a tracked anchor can be saved");
                return;
            }
            held->second.saved = true;  // the system keeps every world anchor: saving is naming it
            anchors::Anchor kept = *a;
            kept.saved = held->second.id;
            kept.error.clear();
            book_.put(std::move(kept));
            book_.answer(name, anchors::Answer::Saved);
            return;
        }
        case anchors::Request::Kind::Remove: {
            const auto held = held_.find(name);
            const bool other = !request.id.empty() && (held == held_.end() || held->second.id != request.id);
            drop(name, platform, true);
            if (other) platform.remove(++serial_, request.id);
            book_.remove(name);
            return;
        }
    }
}

void Anchors::deny(const anchors::Request& request, const std::string& error) {
    if (request.kind == anchors::Request::Kind::Remove) {
        held_.erase(request.name);
        book_.remove(request.name);
    } else {
        book_.fail(request.name, error);
    }
}

void Anchors::event(const AnchorEvent& e, AnchorPlatform& platform, Vec3 centre) {
    switch (e.kind) {
        case AnchorEvent::Kind::Updated: {
            if (seen_.size() < kMaxSeen || seen_.count(e.id) != 0) seen_[e.id] = e;
            for (auto& [name, held] : held_) {
                if (held.id != e.id) continue;
                if (held.loading && !e.tracked) continue;  // not placed yet: it is still pending
                place(name, e.originFromAnchor, e.tracked, centre);
                if (held.loading && e.tracked) {
                    held.loading = false;
                    book_.answer(name, anchors::Answer::Found);
                }
            }
            return;
        }
        case AnchorEvent::Kind::Gone: {
            seen_.erase(e.id);
            for (auto& [name, held] : held_)
                if (held.id == e.id && !held.loading) place(name, Mat4::identity(), false, centre);
            return;
        }
        case AnchorEvent::Kind::Added:
        case AnchorEvent::Kind::Listed: {
            const auto flight =
                std::find_if(flights_.begin(), flights_.end(), [&](const Flight& f) { return f.serial == e.serial; });
            const bool listing = e.kind == AnchorEvent::Kind::Listed;
            // Replaced or removed while the headset was at it: what it made must not stay behind.
            const auto held = flight == flights_.end() ? held_.end() : held_.find(flight->name);
            bool current = held != held_.end() && held->second.id.empty();
            if (current)
                for (auto later = std::next(flight); later != flights_.end(); ++later)
                    current = current && later->name != flight->name;
            if (!current) {
                if (!listing && e.ok) platform.remove(++serial_, e.id);
                if (flight != flights_.end()) flights_.erase(flight);
                return;
            }
            const std::string name = flight->name, wanted = flight->id;
            flights_.erase(flight);
            if (!e.ok) {
                held_.erase(name);
                anchors::Anchor a = *book_.find(name);
                a.state = anchors::State::Failed;
                book_.put(std::move(a));
                book_.fail(name, e.error.empty() ? std::string("the headset could not keep this anchor") : e.error);
                return;
            }
            if (!listing) {
                held->second.id = e.id;
                place(name, e.originFromAnchor, true, centre);
                book_.answer(name, anchors::Answer::Found);
                return;
            }
            if (std::find(e.ids.begin(), e.ids.end(), wanted) == e.ids.end()) {
                held_.erase(name);
                anchors::Anchor a = *book_.find(name);
                a.state = anchors::State::NotFound;
                book_.put(std::move(a));
                book_.answer(name, anchors::Answer::NotFound);
                return;
            }
            held->second.id = wanted;
            held->second.saved = true;
            anchors::Anchor a = *book_.find(name);
            a.saved = wanted;
            book_.put(std::move(a));
            const auto pose = seen_.find(wanted);
            if (pose != seen_.end() && pose->second.tracked) {
                place(name, pose->second.originFromAnchor, true, centre);
                book_.answer(name, anchors::Answer::Found);
            } else {
                held->second.loading = true;  // found once it is localized
            }
            return;
        }
        case AnchorEvent::Kind::Removed: return;  // the removal was answered when it was asked
    }
}

void Anchors::tick(i64 time) {
    // Only while frames come: ARKit places nothing while the headset is off the head.
    const i64 step = tickedAt_ > 0 ? std::clamp<i64>(time - tickedAt_, 0, kLongestStep) : 0;
    tickedAt_ = time;
    for (auto& [name, held] : held_) {
        if (!held.loading || held.waited < 0) continue;
        held.waited += step;
        if (held.waited < kLoadWait) continue;
        held.waited = -1;
        const anchors::Anchor* there = book_.find(name);
        if (!there) continue;
        anchors::Anchor a = *there;
        a.state = anchors::State::NotFound;
        book_.put(std::move(a));
        book_.answer(name, anchors::Answer::NotFound);
    }
}

void Anchors::end(AnchorPlatform& platform) {
    for (const auto& [name, held] : held_)
        if (!held.id.empty() && !held.saved) platform.remove(++serial_, held.id);
    held_.clear();
    flights_.clear();
    seen_.clear();
    book_.reset();
}

}  // namespace fa::xr::vision
