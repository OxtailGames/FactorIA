#include "vehicle_fit.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <initializer_list>
#include <utility>

namespace fa::vehicle_fit {

namespace {

constexpr float kRoundBox = 0.15f;              // how far height and length of a wheel's box may differ
constexpr float kRoundRim = 1.12f;              // how far a point may be from the hub, in radii (a box has 1.41)
constexpr float kRoundNamed = 0.35f;            // the same as kRoundBox for a part that is named a wheel
constexpr std::size_t kRimBudget = 40'000'000;  // parts and points looked at over all the candidates of one model
constexpr std::size_t kMaxCandidates = 512;     // more round parts than this are not wheels
constexpr std::size_t kMaxReported = 32;        // ignored parts listed

// The name in lower case (ASCII) without spaces or punctuation.
std::string squash(std::string_view name) {
    std::string out;
    for (char c : name) {
        const auto u = static_cast<unsigned char>(c);
        if (u >= 0x80 || (u >= 'a' && u <= 'z') || (u >= '0' && u <= '9'))
            out += c;
        else if (u >= 'A' && u <= 'Z')
            out += static_cast<char>(u - 'A' + 'a');
    }
    return out;
}

// The words of a name: split at punctuation, digits and camelCase humps, lower case.
std::vector<std::string> words(std::string_view name) {
    std::vector<std::string> out;
    std::string word;
    auto flush = [&] {
        if (!word.empty()) out.push_back(word);
        word.clear();
    };
    bool lower = false;  // the last character was a small letter
    for (std::size_t i = 0; i < name.size(); ++i) {
        const auto u = static_cast<unsigned char>(name[i]);
        const bool lowercase = u >= 'a' && u <= 'z', capital = u >= 'A' && u <= 'Z';
        if (u >= 0x80 || lowercase) {
            word += name[i];
        } else if (capital) {
            const bool hump = i + 1 < name.size() && name[i + 1] >= 'a' && name[i + 1] <= 'z';
            if (lower || (hump && word.size() > 1)) flush();
            word += static_cast<char>(u - 'A' + 'a');
        } else {
            flush();
        }
        lower = lowercase;
    }
    flush();
    return out;
}

bool has_word(const std::vector<std::string>& all, std::initializer_list<std::string_view> wanted) {
    for (const std::string& w : all)
        for (std::string_view x : wanted)
            if (w == x) return true;
    return false;
}

bool contains(std::string_view text, std::initializer_list<std::string_view> wanted) {
    for (std::string_view x : wanted)
        if (text.find(x) != std::string_view::npos) return true;
    return false;
}

bool says_steering(std::string_view name) {
    // "volant" is a whole word only: a car can be a Volante, and other words hold it.
    return has_word(words(name), {"volant", "volants", "volante", "volanti"}) ||
           contains(squash(name), {"steering", "lenkrad"});
}

float axis(Vec3 v, int a) { return a == 0 ? v.x : a == 1 ? v.y : v.z; }

struct Tree {
    std::vector<std::vector<int>> children;
    std::vector<Box> box;           // of each part with everything below it
    std::vector<int> order;         // parents before children
    std::vector<char> excluded;     // it, or something above it, is never a road wheel
    std::vector<char> caliper;      // says_caliper of its name
    std::vector<std::size_t> cost;  // parts and points of it and everything below it, calipers left out
};

// Whether the centres in `named` lie on both sides of the middle, a quarter of the model's size away or more.
bool both_sides(const Box& named, const Box& all, int a);

Tree tree_of(const std::vector<Part>& parts) {
    const auto n = static_cast<int>(parts.size());
    Tree t;
    t.children.resize(parts.size());
    t.box.resize(parts.size());
    t.excluded.assign(parts.size(), 0);
    t.caliper.assign(parts.size(), 0);
    t.cost.assign(parts.size(), 0);
    t.order.reserve(parts.size());
    for (int i = 0; i < n; ++i) {
        const int p = parts[std::size_t(i)].parent;
        if (p >= 0 && p < n && p != i)
            t.children[std::size_t(p)].push_back(i);
        else
            t.order.push_back(i);
    }
    for (std::size_t k = 0; k < t.order.size(); ++k)
        for (int c : t.children[std::size_t(t.order[k])]) t.order.push_back(c);
    std::vector<char> own(parts.size(), 0);
    std::vector<Box> named(parts.size());  // the centres of the parts called wheels, with everything below each
    Box all;
    for (auto it = t.order.rbegin(); it != t.order.rend(); ++it) {
        const auto at = std::size_t(*it);
        const Part& part = parts[at];
        own[at] = says_not_a_wheel(part.name);
        t.caliper[at] = says_caliper(part.name);
        t.cost[at] = 1 + part.points.size();
        for (const Vec3& q : part.points) t.box[at].add(q);
        for (int c : t.children[at]) {
            t.box[at].add(t.box[std::size_t(c)]);
            named[at].add(named[std::size_t(c)]);
            if (!t.caliper[std::size_t(c)]) t.cost[at] += t.cost[std::size_t(c)];
        }
        if (!own[at] && !t.box[at].empty && says_wheel(part.name)) named[at].add(t.box[at].centre());
        if (part.parent < 0 || part.parent >= n) all.add(t.box[at]);
    }
    // A name that says "not a wheel" also leaves out what hangs below, unless that is the car itself: a car called
    // Volante, or a body kit's root, holds the road wheels.
    std::vector<char> passes(parts.size(), 0);
    for (int i : t.order) {
        const auto at = std::size_t(i);
        const int p = parts[at].parent;
        const bool inherited = p >= 0 && p < n && passes[std::size_t(p)] != 0;
        const Vec3 size = t.box[at].size(), whole = all.size();
        const bool car = (size.x > 0.5f * whole.x && size.z > 0.5f * whole.z) || both_sides(named[at], all, 0) ||
                         both_sides(named[at], all, 2);
        t.excluded[at] = own[at] || inherited;
        passes[at] = inherited || (own[at] && !car);
    }
    return t;
}

// `root` and everything below it, calipers and what hangs from them left out.
std::vector<int> subtree(const Tree& t, int root) {
    std::vector<int> out{root};
    for (std::size_t k = 0; k < out.size(); ++k)
        for (int c : t.children[std::size_t(out[k])])
            if (!t.caliper[std::size_t(c)]) out.push_back(c);
    return out;
}

struct Candidate {
    std::vector<int> roots;
    Box box;
    int axle = 0;
    bool named = false, round = false;

    float radius() const { return box.size().y * 0.5f; }
    float width() const { return axis(box.size(), axle); }
};

// Parts that share a hub (a tyre, its rim and its hubcap as siblings; twin tyres) are one wheel.
void merge_hubs(std::vector<Candidate>& list) {
    for (std::size_t i = 0; i < list.size(); ++i)
        for (std::size_t j = i + 1; j < list.size();) {
            const Candidate &a = list[i], &b = list[j];
            const int across = a.axle, along = 2 - across;
            const Vec3 d = a.box.centre() - b.box.centre();
            const float r = std::max(a.radius(), b.radius());
            if (a.axle != b.axle || std::fabs(d.y) > 0.25f * r || std::fabs(axis(d, along)) > 0.25f * r ||
                std::fabs(axis(d, across)) > (a.width() + b.width()) * 0.5f * 1.05f + 0.02f * r) {
                ++j;
                continue;
            }
            list[i].roots.insert(list[i].roots.end(), b.roots.begin(), b.roots.end());
            list[i].box.add(b.box);
            list[i].named = a.named || b.named;
            list.erase(list.begin() + std::ptrdiff_t(j));
            j = i + 1;  // the box grew: look again
        }
}

Wheel wheel_of(const std::vector<Part>& parts, const Tree& t, const Candidate& c) {
    Wheel w;
    std::vector<char> in(parts.size(), 0);
    for (int root : c.roots)
        for (int i : subtree(t, root))
            if (!in[std::size_t(i)]) {
                in[std::size_t(i)] = 1;
                w.parts.push_back(i);
            }
    std::sort(w.parts.begin(), w.parts.end());
    for (int i : w.parts) {
        const int p = parts[std::size_t(i)].parent;
        if (p < 0 || !in[std::size_t(p)]) w.tops.push_back(i);
    }
    Box box;
    for (int i : w.parts)
        for (const Vec3& q : parts[std::size_t(i)].points) box.add(q);
    w.centre = box.centre();
    w.radius = box.size().y * 0.5f;
    w.width = axis(box.size(), c.axle);
    w.byName = c.named;
    return w;
}

void ignore(Detection& out, const std::string& name, const char* reason) {
    if (out.ignored.size() < kMaxReported && !name.empty()) out.ignored.push_back({name, reason});
}

std::string name_of(const std::vector<Part>& parts, const Candidate& c) {
    return parts[std::size_t(c.roots.front())].name;
}

bool both_sides(const Box& named, const Box& all, int a) {
    if (named.empty || all.empty) return false;
    const float middle = axis(all.centre(), a), far = 0.25f * axis(all.size(), a);
    return far > 0.0f && axis(named.lo, a) < middle - far && axis(named.hi, a) > middle + far;
}

// Where the value most of `at` share is: each entry is (position, how far another may be). Ties: the closest to
// `fallback`. `votes` returns how many share it.
float most_shared(const std::vector<std::pair<float, float>>& at, float fallback, std::size_t& votes) {
    std::vector<float> sorted;
    sorted.reserve(at.size());
    for (const auto& [value, slack] : at) sorted.push_back(value);
    std::sort(sorted.begin(), sorted.end());
    float best = fallback;
    votes = 0;
    for (const auto& [value, slack] : at) {
        const auto n = std::size_t(std::upper_bound(sorted.begin(), sorted.end(), value + slack) -
                                   std::lower_bound(sorted.begin(), sorted.end(), value - slack));
        if (n > votes || (n == votes && std::fabs(value - fallback) < std::fabs(best - fallback))) {
            best = value;
            votes = n;
        }
    }
    return best;
}

// The plane that mirrors the left wheels onto the right ones: the midpoint most pairs share, so that an accessory on
// one side, which moves the model's box, changes nothing. Without pairs (a motorbike), where most wheels stand in line.
float centre_plane(const std::vector<Candidate>& list, int across, float fallback) {
    const int along = 2 - across;
    std::vector<std::pair<float, float>> pairs, lines;
    for (std::size_t i = 0; i < list.size(); ++i) {
        const Vec3 a = list[i].box.centre();
        const float r = list[i].radius();
        lines.push_back({axis(a, across), std::max(0.6f * list[i].width(), 0.25f * r)});
        for (std::size_t j = i + 1; j < list.size(); ++j) {
            const Vec3 b = list[j].box.centre();
            if (std::fabs(a.y - b.y) <= 0.35f * r && std::fabs(axis(a, along) - axis(b, along)) <= 0.6f * r &&
                std::fabs(list[j].radius() - r) <= 0.25f * r && std::fabs(axis(a, across) - axis(b, across)) > 0.6f * r)
                pairs.push_back({(axis(a, across) + axis(b, across)) * 0.5f, 0.3f * r});
        }
    }
    std::size_t votes = 0;
    if (!pairs.empty()) return most_shared(pairs, fallback, votes);
    const float line = most_shared(lines, fallback, votes);
    return votes >= 2 ? line : fallback;
}

}  // namespace

void Box::add(Vec3 p) {
    if (empty) {
        lo = hi = p;
        empty = false;
        return;
    }
    lo = {std::min(lo.x, p.x), std::min(lo.y, p.y), std::min(lo.z, p.z)};
    hi = {std::max(hi.x, p.x), std::max(hi.y, p.y), std::max(hi.z, p.z)};
}

void Box::add(const Box& b) {
    if (b.empty) return;
    add(b.lo);
    add(b.hi);
}

bool says_wheel(std::string_view name) {
    const std::vector<std::string> w = words(name);
    if (has_word(w, {"wheel", "wheels", "tyre",    "tyres",  "tire",    "tires", "whl",    "rim",
                     "rims",  "rueda",  "ruedas",  "llanta", "llantas", "rad",   "raeder", "reifen",
                     "felge", "felgen", "roue",    "roues",  "pneu",    "pneus", "ruota",  "ruote",
                     "gomma", "gomme",  "cerchio", "roda",   "rodas",   "kolo",  "kola"}))
        return true;
    // Compounds and scripts without word breaks.
    return contains(squash(name), {"wheel", "vorderrad", "hinterrad", "rueda", "neumatico", "neum\xC3\xA1tico",
                                   "r\xC3\xA4"
                                   "der",
                                   "ko\xC5\x82o",
                                   "ko\xC5\x82"
                                   "a",
                                   "\xE8\xBD\xAE", "\xE8\xBC\xAA", "\xE3\x82\xBF\xE3\x82\xA4\xE3\x83\xA4",
                                   "\xE3\x83\x9B\xE3\x82\xA4\xE3\x83\xBC\xE3\x83\xAB", "\xEB\xB0\x94\xED\x80\xB4"});
}

bool says_not_a_wheel(std::string_view name) {
    if (says_steering(name)) return true;
    // Whole words: they occur inside others (Defender, Hitchcock).
    if (has_word(words(name), {"arch", "arches", "well", "wells", "spare", "fender", "fenders", "hitch", "secours",
                               "scorta", "estepe", "ersatz", "repuesto"}))
        return true;
    // Joined forms, which no other word holds.
    return contains(squash(name),
                    {"sparewheel", "sparetire",    "sparetyre",     "wheelarch",    "wheelwell",     "flywheel",
                     "fifthwheel", "wheelbase",    "mudguard",      "guardabarro",  "frontfender",   "rearfender",
                     "leftfender", "rightfender",  "towhitch",      "trailerhitch", "ruedarepuesto", "ruedaderepuesto",
                     "ersatzrad",  "ersatzreifen", "rouedesecours", "rouesecours",  "ruotadiscorta", "ruotascorta"});
}

bool says_caliper(std::string_view name) {
    return contains(squash(name), {"caliper", "calliper", "bremssattel", "etrier", "pinzafreno"});
}

int says_front_or_rear(std::string_view name) {
    const std::vector<std::string> w = words(name);
    const std::string all = squash(name);
    const bool front = has_word(w, {"f", "fl", "fr", "lf", "rf", "frt", "del", "vorn", "vorne", "vl", "vr", "avant",
                                    "av", "avg", "avd", "ant", "frente"}) ||
                       contains(all, {"front", "vorder", "delanter", "anterior", "dianteir", "\xE5\x89\x8D"});
    const bool rear =
        has_word(w, {"rl", "rr", "bl", "br", "lr", "hl", "hr", "tras", "arr", "arg", "ard", "post", "back"}) ||
        contains(all, {"rear", "hinter", "hinten", "traser", "arriere", "arri\xC3\xA8re", "posterior", "traseir",
                       "\xE5\xBE\x8C", "\xE5\x90\x8E"});
    return front == rear ? 0 : front ? 1 : -1;
}

Detection detect_wheels(const std::vector<Part>& parts) {
    Detection out;
    const Tree t = tree_of(parts);
    Box all;
    for (int i : t.order)
        if (parts[std::size_t(i)].parent < 0) all.add(t.box[std::size_t(i)]);
    if (all.empty) return out;
    const float height = std::max(all.size().y, 1e-9f);

    std::vector<Candidate> found;
    std::vector<char> below(parts.size(), 0);  // inside a candidate already
    std::size_t budget = kRimBudget;
    for (int i : t.order) {
        const auto at = std::size_t(i);
        const Part& part = parts[at];
        const int p = part.parent;
        if (p >= 0 && below[std::size_t(p)]) {
            below[at] = 1;
            continue;
        }
        const Box& box = t.box[at];
        if (box.empty) continue;
        const Vec3 s = box.size();
        Candidate c;
        c.axle = s.x <= s.z ? 0 : 2;
        const float along = c.axle == 0 ? s.z : s.x, across = c.axle == 0 ? s.x : s.z;
        const float big = std::max(along, s.y);
        if (big <= 0.0f || s.y * 0.5f < 0.06f * height) continue;
        const bool named = says_wheel(part.name);
        const bool boxRound = std::fabs(along - s.y) <= kRoundBox * big && across <= 1.1f * big;
        if (!boxRound && !(named && std::fabs(along - s.y) <= kRoundNamed * big && across <= 1.2f * big)) continue;
        if (t.excluded[at]) {
            ignore(out, part.name, "its name says it is not a road wheel (steering wheel, spare, arch...)");
            continue;
        }
        std::vector<int> under;
        // The cost is known beforehand, so a hostile hierarchy (every part a candidate over all the others) runs out
        // of budget after a few walks instead of walking once per part.
        if (boxRound && t.cost[at] <= budget) {
            budget -= t.cost[at];
            under = subtree(t, i);
            const Vec3 hub = box.centre();
            const float rim = (along + s.y) * 0.25f * kRoundRim;
            bool round = true;
            for (int k : under) {
                for (const Vec3& q : parts[std::size_t(k)].points) {
                    const float dl = c.axle == 0 ? q.z - hub.z : q.x - hub.x, dy = q.y - hub.y;
                    if (dl * dl + dy * dy > rim * rim) {
                        round = false;
                        break;
                    }
                }
                if (!round) break;
            }
            c.round = round;
        }
        if (!c.round && !named) continue;
        if (under.empty()) under = subtree(t, i);  // it becomes a candidate, so this part is walked no more
        c.roots = {i};
        c.named = named;
        for (int k : under) c.named = c.named || says_wheel(parts[std::size_t(k)].name);
        c.box = box;
        if (found.size() >= kMaxCandidates) break;
        found.push_back(std::move(c));
        below[at] = 1;
    }
    if (found.empty()) return out;
    merge_hubs(found);

    // Road wheels stand on the ground: their bottoms are level with the lowest of them, and low on the vehicle.
    float bottom = found.front().box.lo.y;
    for (const Candidate& c : found) bottom = std::min(bottom, c.box.lo.y);
    std::vector<Candidate> low;
    for (Candidate& c : found) {
        if (c.box.lo.y <= bottom + std::max(0.5f * c.radius(), 0.04f * height) &&
            c.box.lo.y <= all.lo.y + 0.25f * height)
            low.push_back(std::move(c));
        else
            ignore(out, name_of(parts, c), "it does not reach the ground (a spare, a steering wheel, a lamp)");
    }
    int alongX = 0, alongZ = 0;
    for (const Candidate& c : low) (c.axle == 0 ? alongX : alongZ) += c.named ? 3 : 1;
    out.axleAxis = alongX >= alongZ ? 0 : 2;
    std::erase_if(low, [&](const Candidate& c) {
        if (c.axle == out.axleAxis) return false;
        ignore(out, name_of(parts, c), "it turns about another axis than the other wheels");
        return true;
    });
    // Names first: when two or more parts are called wheels, what is only round is not one.
    const auto named = std::count_if(low.begin(), low.end(), [](const Candidate& c) { return c.named; });
    if (named >= 2)
        std::erase_if(low, [&](const Candidate& c) {
            if (c.named) return false;
            ignore(out, name_of(parts, c), "round, but other parts are named as wheels");
            return true;
        });

    const float middle = centre_plane(low, out.axleAxis, axis(all.centre(), out.axleAxis));
    const int along = 2 - out.axleAxis;
    std::vector<char> paired(low.size(), 0);
    for (std::size_t i = 0; i < low.size(); ++i) {
        const float r = low[i].radius(), side = axis(low[i].box.centre(), out.axleAxis) - middle;
        if (std::fabs(side) <= std::max(0.6f * low[i].width(), 0.25f * r)) {
            paired[i] = 1;  // on the centre line
            continue;
        }
        for (std::size_t j = 0; j < low.size() && !paired[i]; ++j) {
            if (j == i) continue;
            const Vec3 a = low[i].box.centre(), b = low[j].box.centre();
            const float other = axis(b, out.axleAxis) - middle;
            if (side * other < 0.0f && std::fabs(side + other) <= 0.6f * r && std::fabs(a.y - b.y) <= 0.35f * r &&
                std::fabs(axis(a, along) - axis(b, along)) <= 0.6f * r && std::fabs(low[j].radius() - r) <= 0.25f * r)
                paired[i] = paired[j] = 1;
        }
    }
    for (std::size_t i = 0; i < low.size(); ++i)
        if (!paired[i])
            ignore(out, name_of(parts, low[i]), "there is no wheel across from it");
        else
            out.wheels.push_back(wheel_of(parts, t, low[i]));
    if (out.wheels.size() < 2) out.wheels.clear();
    return out;
}

Detection chosen_wheels(const std::vector<Part>& parts, const std::vector<int>& chosen) {
    Detection out;
    const Tree t = tree_of(parts);
    std::vector<Candidate> list;
    int alongX = 0, alongZ = 0;
    for (int i : chosen) {
        const Box& box = t.box[std::size_t(i)];
        if (box.empty) continue;
        Candidate c;
        const Vec3 s = box.size();
        c.axle = s.x <= s.z ? 0 : 2;
        (c.axle == 0 ? alongX : alongZ) += 1;
        c.roots = {i};
        c.box = box;
        c.named = true;
        list.push_back(std::move(c));
    }
    out.axleAxis = alongX >= alongZ ? 0 : 2;
    for (Candidate& c : list) c.axle = out.axleAxis;
    merge_hubs(list);
    for (const Candidate& c : list) out.wheels.push_back(wheel_of(parts, t, c));
    return out;
}

Facing facing(const std::vector<Part>& parts, const Detection& found, Vec3 fallback) {
    const int along = 2 - found.axleAxis;
    auto forward = [&](int sign) {
        const float s = sign >= 0 ? 1.0f : -1.0f;
        return along == 0 ? Vec3{s, 0, 0} : Vec3{0, 0, s};
    };
    Box hubs, all;
    for (const Wheel& w : found.wheels) hubs.add(w.centre);
    for (const Part& p : parts)
        for (const Vec3& q : p.points) all.add(q);
    const float middle = hubs.empty ? axis(all.centre(), along) : axis(hubs.centre(), along);
    const float slack = std::max(1e-4f, 0.02f * axis(all.size(), along));

    // 1. The wheels' own names, and the groups above them. What a part and its groups say is worked out once.
    constexpr signed char kUnknown = 2;
    std::vector<signed char> above(parts.size(), kUnknown);
    auto group_says = [&](int i) {
        std::vector<int> chain;
        signed char says = 0;
        for (; i >= 0 && says == 0; i = parts[std::size_t(i)].parent) {
            if (above[std::size_t(i)] != kUnknown) {
                says = above[std::size_t(i)];
                break;
            }
            chain.push_back(i);
            says = static_cast<signed char>(says_front_or_rear(parts[std::size_t(i)].name));
        }
        for (int k : chain) above[std::size_t(k)] = says;
        return int(says);
    };
    int votes = 0;
    for (const Wheel& w : found.wheels) {
        const float at = axis(w.centre, along) - middle;
        if (std::fabs(at) <= slack) continue;
        int says = 0;
        for (int i : w.parts)
            if (says == 0) says = says_front_or_rear(parts[std::size_t(i)].name);
        if (says == 0) says = group_says(parts[std::size_t(w.tops.front())].parent);
        votes += says * (at > 0.0f ? 1 : -1);
    }
    if (votes != 0) return {forward(votes), "the wheels' names (front, rear)", false};

    // 2. Body parts that are only at one end, then the steering wheel, which sits towards the front.
    int body = 0, steering = 0;
    for (const Part& p : parts) {
        Box box;
        for (const Vec3& q : p.points) box.add(q);
        if (box.empty) continue;
        const float at = axis(box.centre(), along) - middle;
        if (std::fabs(at) <= slack) continue;
        const int sign = at > 0.0f ? 1 : -1;
        const Vec3 size = box.size(), whole = all.size();  // a car called Volante is not a steering wheel
        if (says_steering(p.name) && (size.x < 0.5f * whole.x || size.z < 0.5f * whole.z)) steering += sign;
        const std::vector<std::string> w = words(p.name);
        const std::string name = squash(p.name);
        const bool front =
            contains(name, {"headlight", "headlamp", "bonnet", "grille", "frontbumper", "bumperfront"}) ||
            has_word(w, {"front", "hood", "faro", "faros", "capo", "phare"});
        const bool rear = contains(name, {"taillight", "taillamp", "exhaust", "spoiler", "rearbumper", "bumperrear"}) ||
                          has_word(w, {"rear", "trunk", "tail", "maletero", "escape"});
        if (front != rear) body += front ? sign : -sign;
    }
    if (body != 0) return {forward(body), "body parts named for one end (headlight, trunk...)", false};
    if (steering != 0) return {forward(steering), "where the steering wheel is", false};
    const float f = axis(fallback, along);
    return {forward(f > 0.0f ? 1 : -1), "nothing in the model says", true};
}

}  // namespace fa::vehicle_fit
