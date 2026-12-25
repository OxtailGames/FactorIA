#include "fa/platform/anchors.h"

#include <algorithm>
#include <cmath>
#include <utility>

namespace fa::anchors {

namespace {

constexpr float kMaxDistance = 1000.0f;
constexpr std::string_view kSimulated = "sim:";

constexpr std::string_view kStates[] = {"pending", "tracked", "lost", "notFound", "failed"};
constexpr const char* kAnswerNames[kAnswers] = {"found", "saved", "notFound", "failed"};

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

// A whole number that fits an answer's; anything else is 0.
std::uint32_t number_of(const Json& j, const char* key) {
    const auto it = j.find(key);
    if (it == j.end() || !it->is_number_integer()) return 0;
    // A negative number is not unsigned, and read as one it is far past the bound.
    const std::uint64_t value = it->get<std::uint64_t>();
    return value <= 0xffffffffu ? static_cast<std::uint32_t>(value) : 0;
}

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
    const auto say = [&out](Change::Kind kind, const Anchor& a) { out.push_back({kind, a.name, a.saved, a.error}); };
    if (next) {
        for (const Anchor& now : next->anchors) {
            const Anchor* was = previous ? previous->find(now.name) : nullptr;
            const auto answered = [&](Answer what) {
                const std::size_t n = static_cast<std::size_t>(what);
                return now.answers[n] != 0 && (!was || was->answers[n] != now.answers[n]);
            };
            if (answered(Answer::Found) || (was && was->state == State::Lost && now.state == State::Tracked))
                say(Change::Kind::Found, now);
            if (now.state == State::Lost && (!was || was->state != State::Lost)) say(Change::Kind::Lost, now);
            if (answered(Answer::Saved)) say(Change::Kind::Saved, now);
            if (answered(Answer::NotFound)) say(Change::Kind::NotFound, now);
            if (answered(Answer::Failed)) say(Change::Kind::Failed, now);
        }
        for (const Reply& r : next->replies) {
            const bool known = previous && std::any_of(previous->replies.begin(), previous->replies.end(),
                                                       [&r](const Reply& had) { return had == r; });
            if (!known) out.push_back({r.removed ? Change::Kind::Removed : Change::Kind::Failed, r.name, {}, r.error});
        }
    } else if (previous) {
        for (const Anchor& was : previous->anchors)
            if (was.state == State::Tracked) say(Change::Kind::Lost, was);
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
        for (std::size_t n = 0; n < kAnswers; ++n)
            if (a.answers[n] != 0) j["answers"][kAnswerNames[n]] = a.answers[n];
        out.push_back(std::move(j));
    }
    if (set->replies.empty()) return out;
    Json replies = Json::array();
    for (const Reply& r : set->replies) {
        Json j = {{"number", r.number}, {"name", r.name}};
        if (r.removed) j["removed"] = true;
        if (!r.error.empty()) j["error"] = r.error;
        replies.push_back(std::move(j));
    }
    return Json{{"anchors", std::move(out)}, {"replies", std::move(replies)}};
}

Result<SetPtr> from_json(const Json& value, const std::string& pointer) {
    const bool wrapped = value.is_object() && value.contains("anchors");
    const Json& list = wrapped ? value.at("anchors") : value;
    if (!list.is_array() || list.size() > kMaxAnchors)
        return Error{pointer + " must be an array of at most " + std::to_string(kMaxAnchors) + " anchors",
                     R"([{"name": "poster", "state": "tracked", "position": [0, 1, -2], "rotation": [0, 0, 0, 1]}])"};
    Book book;
    Set read;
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
        if (const auto answers = j.find("answers"); answers != j.end() && answers->is_object())
            for (std::size_t n = 0; n < kAnswers; ++n) a.answers[n] = number_of(*answers, kAnswerNames[n]);
        book.put(std::move(a));
    }
    if (const SetPtr kept = book.set()) read.anchors = kept->anchors;
    if (wrapped && value.contains("replies")) {
        const Json& replies = value.at("replies");
        if (!replies.is_array() || replies.size() > kMaxReplies)
            return Error{pointer + "/replies must be an array of at most " + std::to_string(kMaxReplies) + " replies",
                         R"([{"number": 3, "name": "poster", "removed": true}])"};
        for (std::size_t i = 0; i < replies.size(); ++i) {
            const Json& j = replies[i];
            const auto name = j.is_object() ? j.find("name") : j.end();
            if (!j.is_object() || name == j.end() || !name->is_string() || name->get<std::string>().size() > kMaxName ||
                number_of(j, "number") == 0)
                return Error{pointer + "/replies/" + std::to_string(i) + " must have a number and a name",
                             R"({"number": 3, "name": "poster", "removed": true})"};
            const auto removed = j.find("removed");
            read.replies.push_back({number_of(j, "number"),
                                    removed != j.end() && removed->is_boolean() && removed->get<bool>(),
                                    name->get<std::string>(), text(j, "error", 256)});
        }
    }
    return std::make_shared<const Set>(std::move(read));
}

std::string full_error() {
    return "there are already " + std::to_string(kMaxAnchors) + " anchors: remove one (game.xr.anchors.remove)";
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

void Book::answer(std::string_view name, Answer what) {
    for (Anchor& a : anchors_)
        if (a.name == name) {
            a.answers[static_cast<std::size_t>(what)] = ++number_;
            dirty_ = true;
            return;
        }
}

void Book::fail(const std::string& name, const std::string& error) {
    const Anchor* there = find(name);
    Anchor a = there ? *there : Anchor{name, State::Failed, {}, {}, {}, {}, {}};
    a.error = error;
    if (put(std::move(a)))
        answer(name, Answer::Failed);
    else
        refuse(name, error);
}

void Book::refuse(const std::string& name, const std::string& error) { reply({0, false, name, error}); }

void Book::remove(const std::string& name) {
    erase(name);
    reply({0, true, name, {}});
}

void Book::reply(Reply reply) {
    reply.number = ++number_;
    if (replies_.size() >= kMaxReplies) replies_.erase(replies_.begin());
    replies_.push_back(std::move(reply));
    dirty_ = true;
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

void Book::reset() {
    anchors_.clear();
    replies_.clear();
    published_ = nullptr;
    dirty_ = false;
}

const Anchor* Book::find(std::string_view name) const {
    for (const Anchor& a : anchors_)
        if (a.name == name) return &a;
    return nullptr;
}

SetPtr Book::set() const {
    if (dirty_) {
        // Empty after having been something: an empty set, not null, so that a session's anchors stay told.
        published_ = std::make_shared<const Set>(Set{anchors_, replies_});
        dirty_ = false;
    }
    return published_;
}

void Simulated::apply(const Request& request) {
    const Anchor* there = book_.find(request.name);
    switch (request.kind) {
        case Request::Kind::Create: {
            if (book_.put({request.name, State::Tracked, request.position, normalize(request.orientation), {}, {}, {}}))
                book_.answer(request.name, Answer::Found);
            else
                book_.refuse(request.name, full_error());
            break;
        }
        case Request::Kind::Load: {
            Anchor a{request.name, State::NotFound, {}, {}, {}, {}, {}};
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
            const Answer what = a.state == State::Tracked ? Answer::Found : Answer::NotFound;
            if (book_.put(std::move(a)))
                book_.answer(request.name, what);
            else
                book_.refuse(request.name, full_error());
            break;
        }
        case Request::Kind::Save: {
            if (!there || there->state != State::Tracked) {
                book_.fail(request.name, "only a tracked anchor can be saved");
                break;
            }
            Anchor a = *there;
            Json pose = Json::array();
            for (const float f : {a.position.x, a.position.y, a.position.z, a.orientation.x, a.orientation.y,
                                  a.orientation.z, a.orientation.w})
                pose.push_back(std::round(double(f) * 1e4) / 1e4);
            a.saved = std::string(kSimulated) + pose.dump();
            a.error.clear();
            book_.put(std::move(a));
            book_.answer(request.name, Answer::Saved);
            break;
        }
        case Request::Kind::Remove: book_.remove(request.name); break;
    }
}

void Simulated::deny(const Request& request, const std::string& error) {
    if (request.kind == Request::Kind::Remove)
        book_.remove(request.name);
    else
        book_.fail(request.name, error);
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
