#include "fa/platform/anchors.h"

#include <algorithm>
#include <cmath>
#include <utility>

namespace fa::anchors {

namespace {

constexpr float kMaxDistance = 1000.0f;
constexpr std::string_view kSimulated = "sim:";

constexpr std::string_view kStates[] = {"pending", "tracked", "lost", "notFound", "failed"};

// [x, y, z(, w)] of finite numbers, none beyond kMaxDistance.
bool numbers(const Json& j, const char* key, float* out, std::size_t count) {
    const auto it = j.find(key);
    if (it == j.end() || !it->is_array() || it->size() != count) return false;
    for (std::size_t i = 0; i < count; ++i) {
        if (!(*it)[i].is_number()) return false;
        const double n = (*it)[i].get<double>();
        if (!std::isfinite(n) || std::fabs(n) > double(kMaxDistance)) return false;
        out[i] = static_cast<float>(n);
    }
    return true;
}

bool usable(const Quat& q) { return dot(q, q) >= 0.25f && dot(q, q) <= 4.0f; }

std::string text(const Json& j, const char* key, std::size_t most) {
    const auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>().substr(0, most) : std::string();
}

}  // namespace

std::string_view to_string(State state) {
    const std::size_t i = static_cast<std::size_t>(state);
    return i < std::size(kStates) ? kStates[i] : kStates[0];
}

const Anchor* Set::find(std::string_view name) const {
    for (const Anchor& a : anchors)
        if (a.name == name) return &a;
    return nullptr;
}

std::vector<Change> changes(const SetPtr& previous, const SetPtr& next) {
    std::vector<Change> out;
    if (previous == next) return out;
    const auto say = [&out](Change::Kind kind, const Anchor& a) {
        out.push_back({kind, a.name, a.saved, a.error});
    };
    if (next) {
        for (const Anchor& now : next->anchors) {
            const Anchor* was = previous ? previous->find(now.name) : nullptr;
            const State before = was ? was->state : State::Pending;
            if (now.state != before || !was) {
                if (now.state == State::Tracked) say(Change::Kind::Found, now);
                if (now.state == State::Lost) say(Change::Kind::Lost, now);
                if (now.state == State::NotFound) say(Change::Kind::NotFound, now);
            }
            if (!now.saved.empty() && (!was || was->saved != now.saved)) say(Change::Kind::Saved, now);
            if (!now.error.empty() && now.state != State::NotFound &&
                (!was || was->error != now.error || was->state != now.state))
                say(Change::Kind::Failed, now);
        }
    }
    if (previous) {
        for (const Anchor& was : previous->anchors) {
            if (next && next->find(was.name)) continue;
            if (next)
                say(Change::Kind::Removed, was);
            else if (was.state == State::Tracked)
                say(Change::Kind::Lost, was);
        }
    }
    return out;
}

Json to_json(const SetPtr& set) {
    Json out = Json::array();
    if (!set) return out;
    for (const Anchor& a : set->anchors) {
        Json j = {{"name", a.name},
                  {"state", std::string(to_string(a.state))},
                  {"position", Json::array({a.position.x, a.position.y, a.position.z})},
                  {"rotation", Json::array({a.orientation.x, a.orientation.y, a.orientation.z, a.orientation.w})}};
        if (!a.saved.empty()) j["saved"] = a.saved;
        if (!a.error.empty()) j["error"] = a.error;
        out.push_back(std::move(j));
    }
    return out;
}

Result<SetPtr> from_json(const Json& list, const std::string& pointer) {
    if (!list.is_array() || list.size() > kMaxAnchors)
        return Error{pointer + " must be an array of at most " + std::to_string(kMaxAnchors) + " anchors",
                     R"([{"name": "poster", "state": "tracked", "position": [0, 1, -2], "rotation": [0, 0, 0, 1]}])"};
    Book book;
    for (std::size_t i = 0; i < list.size(); ++i) {
        const Json& j = list[i];
        const std::string at = pointer + "/" + std::to_string(i);
        if (!j.is_object()) return Error{at + " must be an object", "{\"name\": ..., \"state\": ...}"};
        Anchor a;
        const auto name = j.find("name");
        if (name == j.end() || !name->is_string() || name->get<std::string>().empty() ||
            name->get<std::string>().size() > kMaxName || book.find(name->get<std::string>()))
            return Error{at + "/name must be 1 to " + std::to_string(kMaxName) + " bytes, different for each anchor",
                         "The name the game gave the anchor."};
        a.name = name->get<std::string>();
        const std::string state = text(j, "state", 16);
        const auto known = std::find(std::begin(kStates), std::end(kStates), state);
        if (known == std::end(kStates))
            return Error{at + "/state: there is no anchor state '" + state + "'",
                         "pending, tracked, lost, notFound or failed"};
        a.state = static_cast<State>(known - std::begin(kStates));
        float p[3]{};
        float q[4]{0, 0, 0, 1};
        if (j.contains("position") && !numbers(j, "position", p, 3))
            return Error{at + "/position must be [x, y, z] in metres, none beyond 1000", "[0, 1, -2]"};
        if (j.contains("rotation") && !numbers(j, "rotation", q, 4))
            return Error{at + "/rotation must be a quaternion [x, y, z, w]", "[0, 0, 0, 1]"};
        a.position = {p[0], p[1], p[2]};
        a.orientation = Quat{q[0], q[1], q[2], q[3]};
        if (!usable(a.orientation)) return Error{at + "/rotation is not a rotation", "[0, 0, 0, 1]"};
        a.saved = text(j, "saved", kMaxId);
        a.error = text(j, "error", 256);
        book.put(std::move(a));
    }
    const SetPtr set = book.set();
    return set ? set : std::make_shared<const Set>();
}

bool Book::put(Anchor anchor) {
    const auto at = std::lower_bound(anchors_.begin(), anchors_.end(), anchor.name,
                                     [](const Anchor& a, const std::string& name) { return a.name < name; });
    if (at != anchors_.end() && at->name == anchor.name) {
        if (*at == anchor) return true;
        *at = std::move(anchor);
    } else {
        if (anchors_.size() >= kMaxAnchors) return false;
        anchors_.insert(at, std::move(anchor));
    }
    dirty_ = true;
    return true;
}

void Book::erase(std::string_view name) {
    for (auto it = anchors_.begin(); it != anchors_.end(); ++it)
        if (it->name == name) {
            anchors_.erase(it);
            dirty_ = true;
            return;
        }
}

void Book::clear() {
    dirty_ = dirty_ || !anchors_.empty();
    anchors_.clear();
}

const Anchor* Book::find(std::string_view name) const {
    for (const Anchor& a : anchors_)
        if (a.name == name) return &a;
    return nullptr;
}

SetPtr Book::set() const {
    if (dirty_) {
        // Empty after having been something: an empty set, so that what is gone reads as removed.
        published_ = std::make_shared<const Set>(Set{anchors_});
        dirty_ = false;
    }
    return published_;
}

void Simulated::apply(const Request& request) {
    const Anchor* there = book_.find(request.name);
    switch (request.kind) {
        case Request::Kind::Create: {
            book_.put({request.name, State::Tracked, request.position, normalize(request.orientation), {}, {}});
            break;
        }
        case Request::Kind::Load: {
            Anchor a{request.name, State::NotFound, {}, {}, {}, {}};
            const Json pose = request.id.starts_with(kSimulated) && request.id.size() <= kMaxId
                                  ? Json::parse(request.id.substr(kSimulated.size()), nullptr, false)
                                  : Json();
            const Json wrapped = {{"p", pose}};
            float v[7]{};
            if (!missing_.contains(request.name) && numbers(wrapped, "p", v, 7) &&
                usable(Quat{v[3], v[4], v[5], v[6]})) {
                a.state = State::Tracked;
                a.position = {v[0], v[1], v[2]};
                a.orientation = normalize(Quat{v[3], v[4], v[5], v[6]});
                a.saved = request.id;
            }
            book_.put(std::move(a));
            break;
        }
        case Request::Kind::Save: {
            Anchor a = there ? *there : Anchor{request.name, State::Failed, {}, {}, {}, {}};
            if (!there || a.state != State::Tracked) {
                a.error = "only a tracked anchor can be saved";
            } else {
                Json pose = Json::array();
                for (const float f : {a.position.x, a.position.y, a.position.z, a.orientation.x, a.orientation.y,
                                      a.orientation.z, a.orientation.w})
                    pose.push_back(std::round(double(f) * 1e4) / 1e4);
                a.saved = std::string(kSimulated) + pose.dump();
                a.error.clear();
            }
            book_.put(std::move(a));
            break;
        }
        case Request::Kind::Remove: book_.erase(request.name); break;
    }
}

bool Simulated::move(std::string_view name, Vec3 position, Quat orientation) {
    const Anchor* there = book_.find(name);
    if (!there) return false;
    Anchor a = *there;
    a.position = position;
    a.orientation = normalize(orientation);
    return book_.put(std::move(a));
}

bool Simulated::set_tracked(std::string_view name, bool tracked) {
    const Anchor* there = book_.find(name);
    if (!there || (there->state != State::Tracked && there->state != State::Lost)) return false;
    Anchor a = *there;
    a.state = tracked ? State::Tracked : State::Lost;
    return book_.put(std::move(a));
}

void Simulated::set_missing(std::set<std::string> names) {
    missing_ = std::move(names);
    // One that is here and now cannot be placed any more stays where the script left it: missing is about loading.
}

}  // namespace fa::anchors
