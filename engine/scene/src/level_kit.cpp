// Fitting a modular kit to a greybox level (M113.4b). See fa/scene/level_kit.h for the conventions.
#include "fa/scene/level_kit.h"

#include <algorithm>
#include <cctype>
#include <climits>
#include <cmath>
#include <cstdlib>
#include <functional>
#include <map>
#include <format>
#include <optional>
#include <utility>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr std::int64_t kMaxPreplacedUnits = 100000;  // mm: a run longer than this starts with the biggest pieces
constexpr std::size_t kMaxDistinctLengths = 32;

std::string fmt_m(double v) { return std::format("{:.2f} m", v); }

std::vector<std::string> words_of(const std::string& tag) {
    std::vector<std::string> out;
    std::string cur;
    for (char ch : tag) {
        if (std::isalnum(static_cast<unsigned char>(ch))) {
            cur.push_back(char(std::tolower(static_cast<unsigned char>(ch))));
        } else if (!cur.empty()) {
            out.push_back(cur);
            cur.clear();
        }
    }
    if (!cur.empty()) out.push_back(cur);
    return out;
}

double round_to(double v, double step) { return std::round(v / step) * step; }

}  // namespace

const char* kit_piece_kind_name(KitPieceKind kind) {
    switch (kind) {
        case KitPieceKind::Wall: return "wall";
        case KitPieceKind::Floor: return "floor";
        case KitPieceKind::Corner: return "corner";
        case KitPieceKind::Door: return "door";
        case KitPieceKind::Window: return "window";
        case KitPieceKind::Stair: return "stair";
        case KitPieceKind::Other: break;
    }
    return "other";
}

std::vector<std::string> kit_piece_kind_names() {
    return {"wall", "floor", "corner", "door", "window", "stair", "other"};
}

bool kit_kind_from_tags(const std::vector<std::string>& tags, KitTagKind& out) {
    out = KitTagKind{};
    bool found = false;
    for (const std::string& tag : tags) {
        for (const std::string& w : words_of(tag)) {
            if (w == "inner") out.inner = true;
            if (w == "outer") out.outer = true;
            if (found) continue;
            KitPieceKind k = KitPieceKind::Other;
            if (w == "wall" || w == "walls")
                k = KitPieceKind::Wall;
            else if (w == "floor" || w == "floors")
                k = KitPieceKind::Floor;
            else if (w == "corner" || w == "corners")
                k = KitPieceKind::Corner;
            else if (w == "door" || w == "doorway")
                k = KitPieceKind::Door;
            else if (w == "window")
                k = KitPieceKind::Window;
            else if (w == "stair" || w == "stairs")
                k = KitPieceKind::Stair;
            if (k != KitPieceKind::Other) {
                out.kind = k;
                found = true;
            }
        }
    }
    return found;
}

KitPieceKind kit_kind_from_shape(Vec3 bmin, Vec3 bmax) {
    const double sx = double(bmax.x) - bmin.x, sy = double(bmax.y) - bmin.y, sz = double(bmax.z) - bmin.z;
    const double a = std::max(sx, sz), b = std::min(sx, sz);
    if (!(sx > 0 && sy > 0 && sz > 0)) return KitPieceKind::Other;
    if (sy <= 0.25 * b) return KitPieceKind::Floor;
    if (b <= 0.35 * a && sy >= 0.5 * a) return KitPieceKind::Wall;
    return KitPieceKind::Other;
}

KitPiece make_kit_piece(const std::string& name, Vec3 bmin, Vec3 bmax, const std::vector<std::string>& tags) {
    KitPiece p;
    p.name = name;
    p.bmin = bmin;
    p.bmax = bmax;
    p.tags = tags;
    KitTagKind tk;
    if (kit_kind_from_tags(tags, tk)) {
        p.kind = tk.kind;
        p.kindSource = "tag";
        p.inner = tk.inner && !tk.outer;
        p.outer = tk.outer && !tk.inner;
    } else {
        p.kind = kit_kind_from_shape(bmin, bmax);
        p.kindSource = "shape";
    }
    return p;
}

namespace {

// The wall-like measures of a piece: its length runs along x, or along z (then it is turned 90 degrees more).
struct Geometry {
    bool zlong = false;
    double length = 0, thickness = 0, height = 0;
    Vec3 ref{};  // the local point that goes on the start of the run, on the wall plane, at the bottom
};

Geometry wall_geometry(const KitPiece& p) {
    Geometry g;
    const Vec3 s = p.size();
    g.zlong = s.z > s.x;
    g.length = g.zlong ? s.z : s.x;
    g.thickness = g.zlong ? s.x : s.z;
    g.height = s.y;
    g.ref = g.zlong ? Vec3{p.bmin.x, p.bmin.y, p.bmin.z} : Vec3{p.bmin.x, p.bmin.y, p.bmax.z};
    return g;
}

double wrap_degrees(double d) {
    d = std::fmod(d, 360.0);
    if (d < 0) d += 360.0;
    if (d >= 360.0 - 0.005) d = 0;
    return std::round(d * 100.0) / 100.0;
}

bool multiple_of_90(double yaw) {
    const double r = std::fmod(yaw, 90.0);
    return r < 0.011 || r > 90.0 - 0.011;
}

Vec3 mk(double x, double y, double z) { return Vec3{float(x), float(y), float(z)}; }

// position of the root so that the prefab's point `ref` (scaled) lands on `target` after the turn `yawDeg` about y.
Vec3 root_for(double yawDeg, Vec3 scale, Vec3 ref, double tx, double ty, double tz) {
    const double a = yawDeg * kPi / 180.0;
    const double c = det::f64::cos(a), s = det::f64::sin(a);
    const double px = double(scale.x) * ref.x, py = double(scale.y) * ref.y, pz = double(scale.z) * ref.z;
    return mk(tx - (c * px + s * pz), ty - py, tz - (-s * px + c * pz));
}

std::string brush_list(const std::vector<std::string>& ids) {
    std::string s;
    for (std::size_t i = 0; i < ids.size() && i < 3; ++i) s += (i ? ", " : "") + ids[i];
    if (ids.size() > 3) s += ", ...";
    return s.empty() ? "no brush" : s;
}

struct Combo {
    std::vector<std::int64_t> lengthsMm;  // descending
    std::int64_t totalMm = 0;
};

// The combination of `lens` (distinct lengths, mm, descending) whose sum is closest to `target` (mm), smaller on a tie.
Combo solve_run(std::int64_t target, const std::vector<std::int64_t>& lens) {
    Combo out;
    if (lens.empty() || target <= 0) return out;
    std::int64_t remaining = target;
    while (remaining > kMaxPreplacedUnits && lens[0] <= remaining) {
        out.lengthsMm.push_back(lens[0]);
        remaining -= lens[0];
    }
    const std::int64_t maxLen = lens[0];
    const std::size_t limit = std::size_t(remaining + maxLen);
    std::vector<int> cnt(limit + 1, INT_MAX);
    std::vector<int> prev(limit + 1, -1);
    cnt[0] = 0;
    for (std::size_t u = 1; u <= limit; ++u)
        for (std::size_t j = 0; j < lens.size(); ++j) {
            const std::size_t l = std::size_t(lens[j]);
            if (l > u || cnt[u - l] == INT_MAX) continue;
            if (cnt[u - l] + 1 < cnt[u]) {
                cnt[u] = cnt[u - l] + 1;
                prev[u] = int(j);
            }
        }
    std::size_t best = 0;
    std::int64_t bestD = remaining;  // u = 0
    for (std::size_t u = 1; u <= limit; ++u) {
        if (cnt[u] == INT_MAX) continue;
        const std::int64_t d = std::llabs(std::int64_t(u) - remaining);
        if (d < bestD) {
            bestD = d;
            best = u;
        }
    }
    for (std::size_t u = best; u > 0; u -= std::size_t(lens[std::size_t(prev[u])]))
        out.lengthsMm.push_back(lens[std::size_t(prev[u])]);
    std::sort(out.lengthsMm.begin(), out.lengthsMm.end(), std::greater<>());
    for (std::int64_t l : out.lengthsMm) out.totalMm += l;
    return out;
}

class Fitter {
public:
    Fitter(const LevelDoc& doc, const LevelRoles& roles, const std::vector<KitPiece>& kit, const LevelKitOptions& opt)
        : doc_(doc), roles_(roles), kit_(kit), opt_(opt), tol_(double(opt.tolerance)) {}

    Result<LevelKitResult> run() {
        (void)doc_;
        for (const LevelWallSpan& sp : roles_.spans)
            for (const LevelOpening& o : sp.openings)
                if (o.door) doorways_.push_back({&sp, &o});
        select_spans();
        plan_corners();
        for (std::size_t i = 0; i < roles_.spans.size(); ++i) {
            if (!included_[i]) continue;
            fit_span(i);
            if (fail_) return *fail_;
        }
        place_corners();
        if (fail_) return *fail_;
        fit_floors();
        if (fail_) return *fail_;
        if (out_.spansSkipped > 0)
            out_.notes.push_back(std::to_string(out_.spansSkipped) +
                                 " wall span(s) were left out: they do not stand on a floor or face the ground outside "
                                 "(`exterior: true` fits them too).");
        if (anyOpening_)
            out_.notes.push_back("The wall above, below and beside a door or window piece is not filled: the piece "
                                 "covers the opening only.");
        return std::move(out_);
    }

private:
    const LevelDoc& doc_;
    const LevelRoles& roles_;
    const std::vector<KitPiece>& kit_;
    const LevelKitOptions& opt_;
    double tol_;
    LevelKitResult out_;
    std::optional<Error> fail_;
    std::vector<char> included_;
    std::vector<double> shrinkL_, shrinkR_;
    bool anyOpening_ = false;
    struct CornerPlan {
        std::size_t corner = 0;
        std::size_t piece = 0;
        std::size_t frame = 0;
        bool ok = false;
    };
    std::vector<CornerPlan> corners_;
    // solve_run is a table of target + longest length units: the runs of a level often repeat (same wall lengths, same kit), so each
    // (target, lengths) pair is solved once.
    std::map<std::pair<std::int64_t, std::vector<std::int64_t>>, Combo> combos_;
    // Every doorway of every span (is_sill asks for each floor surface, so it must not walk the spans each time).
    struct Doorway {
        const LevelWallSpan* span;
        const LevelOpening* opening;
    };
    std::vector<Doorway> doorways_;

    const Combo& solve_cached(std::int64_t target, const std::vector<std::int64_t>& lens) {
        auto key = std::make_pair(target, lens);
        auto it = combos_.find(key);
        if (it == combos_.end()) it = combos_.emplace(std::move(key), solve_run(target, lens)).first;
        return it->second;
    }

    std::vector<std::string> span_brushes(const LevelWallSpan& s) const {
        std::vector<std::string> ids;
        for (std::size_t si : s.surfaces) {
            if (si >= roles_.surfaces.size()) continue;
            const std::string& id = roles_.surfaces[si].brushId;
            if (std::find(ids.begin(), ids.end(), id) == ids.end()) ids.push_back(id);
        }
        return ids;
    }

    void find(KitFinding f) {
        ++out_.findingCount;
        if (out_.findings.size() < kLevelKitMaxFindings) out_.findings.push_back(std::move(f));
    }

    bool add(KitPlacement p) {
        if (out_.placements.size() >= kLevelKitMaxPlacements) {
            fail_ = Error{std::format("the fit needs more than {} pieces", kLevelKitMaxPlacements),
                          "Fit a smaller level, or use bigger pieces: a kit piece 4 m long needs half the placements "
                          "of a 2 m one."};
            return false;
        }
        out_.placements.push_back(std::move(p));
        return true;
    }

    void select_spans() {
        included_.assign(roles_.spans.size(), 0);
        shrinkL_.assign(roles_.spans.size(), 0.0);
        shrinkR_.assign(roles_.spans.size(), 0.0);
        for (std::size_t i = 0; i < roles_.spans.size(); ++i) {
            const LevelWallSpan& s = roles_.spans[i];
            if (s.reveal) continue;
            if (!opt_.exterior && !stands_inside(s)) {
                ++out_.spansSkipped;
                continue;
            }
            included_[i] = 1;
        }
    }

    bool stands_inside(const LevelWallSpan& s) const {
        bool onFloor = false;
        for (std::size_t si : s.surfaces) {
            if (si >= roles_.surfaces.size()) continue;
            const auto& h = roles_.surfaces[si].heightAboveFloor;
            if (h && *h <= 0.05) onFloor = true;
        }
        if (!onFloor) return false;
        const double px = double(s.origin.x) + double(s.along.x) * s.length / 2 + double(s.normal.x) * 0.5;
        const double pz = double(s.origin.z) + double(s.along.z) * s.length / 2 + double(s.normal.z) * 0.5;
        for (const LevelRegion& g : roles_.regions) {
            if (g.role != LevelRole::Ground) continue;
            if (px >= g.bmin.x - 0.01 && px <= g.bmax.x + 0.01 && pz >= g.bmin.z - 0.01 && pz <= g.bmax.z + 0.01 &&
                std::fabs(double(g.bmin.y) - s.origin.y) <= 0.1)
                return false;
        }
        return true;
    }

    // ---- walls ----
    std::vector<std::size_t> wall_candidates(double height) const {
        std::vector<std::size_t> v;
        for (std::size_t i = 0; i < kit_.size(); ++i)
            if (kit_[i].kind == KitPieceKind::Wall && std::fabs(double(kit_[i].size().y) - height) <= tol_)
                v.push_back(i);
        return v;
    }

    // Places piece `pi` (a wall-like piece) on span `si` with its start at `u` along the wall and its bottom `yOff` above the span's
    // lowest point; the length axis scaled by `factor`.
    void put_on_span(std::size_t si, std::size_t pi, const std::string& role, double u, double yOff, double factor) {
        const LevelWallSpan& s = roles_.spans[si];
        const Geometry g = wall_geometry(kit_[pi]);
        const double yaw =
            wrap_degrees(det::f64::atan2(-double(s.along.z), double(s.along.x)) * 180.0 / kPi + (g.zlong ? 90.0 : 0.0));
        KitPlacement p;
        p.piece = pi;
        p.prefab = kit_[pi].name;
        p.role = role;
        p.yaw = yaw;
        p.turned = !multiple_of_90(yaw);
        p.scale = g.zlong ? Vec3{1, 1, float(factor)} : Vec3{float(factor), 1, 1};
        const double tx = double(s.origin.x) + double(s.along.x) * u;
        const double tz = double(s.origin.z) + double(s.along.z) * u;
        p.position = root_for(yaw, p.scale, g.ref, tx, double(s.origin.y) + yOff, tz);
        p.brushes = span_brushes(s);
        p.span = int(si);
        add(std::move(p));
    }

    std::string where_span(std::size_t si, double u0, double u1) const {
        return std::format("wall span {} (brush {}), {} to {} along the wall", si,
                           brush_list(span_brushes(roles_.spans[si])), fmt_m(u0), fmt_m(u1));
    }

    Vec3 point_on_span(std::size_t si, double u) const {
        const LevelWallSpan& s = roles_.spans[si];
        return mk(double(s.origin.x) + double(s.along.x) * u, double(s.origin.y),
                  double(s.origin.z) + double(s.along.z) * u);
    }

    void fit_run(std::size_t si, const std::vector<std::size_t>& cands, double u0, double u1) {
        const double n = u1 - u0;
        if (n < 0.001) return;
        ++out_.wallRuns;
        // distinct lengths in mm, descending, each with the first piece that has it
        std::vector<std::pair<std::int64_t, std::size_t>> byLen;
        for (std::size_t pi : cands) {
            const std::int64_t mm = std::llround(wall_geometry(kit_[pi]).length * 1000.0);
            if (mm < 1 || mm > kMaxPreplacedUnits) continue;
            const bool seen = std::any_of(byLen.begin(), byLen.end(), [&](const auto& e) { return e.first == mm; });
            if (!seen) byLen.emplace_back(mm, pi);
        }
        std::sort(byLen.begin(), byLen.end(), [](const auto& a, const auto& b) { return a.first > b.first; });
        if (byLen.size() > kMaxDistinctLengths) byLen.resize(kMaxDistinctLengths);
        std::vector<std::int64_t> lens;
        for (const auto& e : byLen) lens.push_back(e.first);
        const std::int64_t targetMm = std::llround(n * 1000.0);
        const Combo& combo = solve_cached(targetMm, lens);
        const double total = double(combo.totalMm) / 1000.0;
        const double err = n - total;  // positive: a gap
        const bool fits = std::fabs(err) <= tol_ + 1e-9;
        const double factor = (opt_.scale && fits && total > 0) ? n / total : 1.0;
        double u = u0;
        for (std::int64_t mm : combo.lengthsMm) {
            std::size_t pi = 0;
            for (const auto& e : byLen)
                if (e.first == mm) pi = e.second;
            put_on_span(si, pi, "wall", u, 0.0, factor);
            if (fail_) return;
            u += double(mm) / 1000.0 * factor;
        }
        if (fits) {
            ++out_.wallRunsFit;
            return;
        }
        // the closest piece: the first of the combination, else the piece nearest the run
        std::size_t closest = byLen.empty() ? cands.front() : byLen.front().second;
        if (!combo.lengthsMm.empty()) {
            for (const auto& e : byLen)
                if (e.first == combo.lengthsMm.front()) closest = e.second;
        } else {
            double bestD = 1e18;
            for (const auto& e : byLen) {
                const double d = std::fabs(double(e.first) / 1000.0 - n);
                if (d < bestD) {
                    bestD = d;
                    closest = e.second;
                }
            }
        }
        std::string have;
        {
            std::size_t i = 0;
            while (i < combo.lengthsMm.size()) {
                std::size_t j = i;
                while (j < combo.lengthsMm.size() && combo.lengthsMm[j] == combo.lengthsMm[i]) ++j;
                have += (have.empty() ? "" : " + ") + std::to_string(j - i) + " x " +
                        fmt_m(double(combo.lengthsMm[i]) / 1000.0);
                i = j;
            }
        }
        if (have.empty()) have = "no piece";
        KitFinding f;
        f.kind = "wall_gap";
        f.span = int(si);
        f.brushes = span_brushes(roles_.spans[si]);
        f.where = where_span(si, u0, u1);
        f.needWidth = round_to(n, 0.001);
        f.needHeight = round_to(roles_.spans[si].height, 0.001);
        f.closest = kit_[closest].name;
        f.misses = round_to(err, 0.001);
        f.from = point_on_span(si, u0 + total);
        f.to = point_on_span(si, u1);
        f.message =
            std::format("a run of wall {} long cannot be covered by the kit's wall pieces within {}: the closest is {} "
                        "= {}, {} by {}.",
                        fmt_m(n), fmt_m(tol_), have, fmt_m(total), err > 0 ? "short" : "over", fmt_m(std::fabs(err)));
        f.hint = std::format("Move or resize the brush so the run is a sum of the kit's wall lengths, or add a wall "
                             "piece {} long to the kit "
                             "(the closest piece is {}).",
                             fmt_m(std::fabs(err)), kit_[closest].name);
        find(std::move(f));
    }

    void fit_opening(std::size_t si, const LevelOpening& o) {
        anyOpening_ = true;
        const KitPieceKind want = o.door ? KitPieceKind::Door : KitPieceKind::Window;
        const double ow = o.width(), oh = o.height();
        std::optional<std::size_t> pick, near;
        double pickErr = 1e18, nearErr = 1e18;
        for (std::size_t i = 0; i < kit_.size(); ++i) {
            if (kit_[i].kind != want) continue;
            const Geometry g = wall_geometry(kit_[i]);
            const double dw = std::fabs(g.length - ow), dh = std::fabs(g.height - oh);
            if (dw + dh < nearErr) {
                nearErr = dw + dh;
                near = i;
            }
            if (dw <= tol_ + 1e-9 && dh <= tol_ + 1e-9 && dw + dh < pickErr) {
                pickErr = dw + dh;
                pick = i;
            }
        }
        if (pick) {
            const Geometry g = wall_geometry(kit_[*pick]);
            put_on_span(si, *pick, o.door ? "door" : "window", o.uMin + (ow - g.length) / 2, o.yMin, 1.0);
            return;
        }
        KitFinding f;
        f.kind = "opening_unfit";
        f.span = int(si);
        f.brushes = span_brushes(roles_.spans[si]);
        f.where = std::format("{} in wall span {} (brush {}), {} to {} along the wall", o.door ? "doorway" : "window",
                              si, brush_list(f.brushes), fmt_m(o.uMin), fmt_m(o.uMax));
        f.needWidth = round_to(ow, 0.001);
        f.needHeight = round_to(oh, 0.001);
        f.from = point_on_span(si, o.uMin);
        f.to = point_on_span(si, o.uMax);
        if (near) {
            const Geometry g = wall_geometry(kit_[*near]);
            f.closest = kit_[*near].name;
            f.misses = round_to(std::max(std::fabs(g.length - ow), std::fabs(g.height - oh)), 0.001);
            f.message =
                std::format("no {} piece of the kit is {} wide and {} high within {}: the closest is {} ({} by {}).",
                            kit_piece_kind_name(want), fmt_m(ow), fmt_m(oh), fmt_m(tol_), kit_[*near].name,
                            fmt_m(g.length), fmt_m(g.height));
        } else {
            f.message = std::format("the kit has no {} piece, so the {} wide, {} high {} is not filled.",
                                    kit_piece_kind_name(want), fmt_m(ow), fmt_m(oh), o.door ? "doorway" : "window");
        }
        f.hint = std::format(
            "Resize the opening brush to the kit's {} piece, or add a {} piece {} wide and {} high to the kit "
            "(tag its LevelPiece \"{}\").",
            kit_piece_kind_name(want), kit_piece_kind_name(want), fmt_m(ow), fmt_m(oh), kit_piece_kind_name(want));
        find(std::move(f));
    }

    void fit_span(std::size_t si) {
        const LevelWallSpan& s = roles_.spans[si];
        const std::vector<std::size_t> cands = wall_candidates(s.height);
        std::vector<LevelOpening> ops = s.openings;
        std::stable_sort(ops.begin(), ops.end(),
                         [](const LevelOpening& a, const LevelOpening& b) { return a.uMin < b.uMin; });
        for (const LevelOpening& o : ops) {
            fit_opening(si, o);
            if (fail_) return;
        }
        const double a = shrinkL_[si], b = s.length - shrinkR_[si];
        if (cands.empty()) {
            // the wall height does not fit any wall piece
            std::optional<std::size_t> near;
            double nearErr = 1e18;
            for (std::size_t i = 0; i < kit_.size(); ++i)
                if (kit_[i].kind == KitPieceKind::Wall && std::fabs(double(kit_[i].size().y) - s.height) < nearErr) {
                    nearErr = std::fabs(double(kit_[i].size().y) - s.height);
                    near = i;
                }
            KitFinding f;
            f.kind = "wall_height";
            f.span = int(si);
            f.brushes = span_brushes(s);
            f.where = where_span(si, a, b);
            f.needWidth = round_to(b - a, 0.001);
            f.needHeight = round_to(s.height, 0.001);
            f.from = point_on_span(si, a);
            f.to = point_on_span(si, b);
            if (near) {
                f.closest = kit_[*near].name;
                f.misses = round_to(s.height - double(kit_[*near].size().y), 0.001);
                f.message = std::format(
                    "the wall is {} high but the closest wall piece ({}) is {} high, outside the tolerance {}.",
                    fmt_m(s.height), kit_[*near].name, fmt_m(kit_[*near].size().y), fmt_m(tol_));
            } else {
                f.message = "the kit has no wall piece.";
            }
            f.hint = std::format(
                "Make the wall brushes {} high to match the kit, or add a wall piece {} high to the kit.",
                near ? fmt_m(kit_[*near].size().y) : std::string("as tall as the kit's walls"), fmt_m(s.height));
            find(std::move(f));
            return;
        }
        double cursor = a;
        for (const LevelOpening& o : ops) {
            if (o.uMin > cursor) fit_run(si, cands, cursor, std::min(o.uMin, b));
            if (fail_) return;
            cursor = std::max(cursor, o.uMax);
        }
        if (b > cursor) fit_run(si, cands, cursor, b);
    }

    // ---- corners ----
    // 0 = neither end, 1 = left end (u = 0), 2 = right end (u = length)
    int end_of(std::size_t si, Vec3 base) const {
        const LevelWallSpan& s = roles_.spans[si];
        const double u = (double(base.x) - s.origin.x) * s.along.x + (double(base.z) - s.origin.z) * s.along.z;
        const double eps = std::max(0.1, tol_ * 2);
        if (std::fabs(u) <= eps) return 1;
        if (std::fabs(u - s.length) <= eps) return 2;
        return 0;
    }

    std::optional<std::size_t> corner_piece(const LevelCorner& c, std::size_t& closestOut) const {
        std::optional<std::size_t> pick;
        double pickErr = 1e18, nearErr = 1e18;
        closestOut = kit_.size();
        for (std::size_t i = 0; i < kit_.size(); ++i) {
            const KitPiece& p = kit_[i];
            if (p.kind != KitPieceKind::Corner) continue;
            if (p.inner && c.kind != LevelCornerKind::Inner) continue;
            if (p.outer && c.kind != LevelCornerKind::Outer) continue;
            const double d = std::fabs(double(p.size().y) - c.height);
            if (d < nearErr) {
                nearErr = d;
                closestOut = i;
            }
            if (d <= tol_ + 1e-9 && d < pickErr) {
                pickErr = d;
                pick = i;
            }
        }
        return pick;
    }

    void plan_corners() {
        for (std::size_t ci = 0; ci < roles_.corners.size(); ++ci) {
            const LevelCorner& c = roles_.corners[ci];
            if (c.spanA >= roles_.spans.size() || c.spanB >= roles_.spans.size()) continue;
            if (!included_[c.spanA] || !included_[c.spanB]) continue;
            const char* kindName = c.kind == LevelCornerKind::Inner ? "inner" : "outer";
            std::vector<std::string> brushes = span_brushes(roles_.spans[c.spanA]);
            for (const std::string& b : span_brushes(roles_.spans[c.spanB]))
                if (std::find(brushes.begin(), brushes.end(), b) == brushes.end()) brushes.push_back(b);
            std::size_t closest = kit_.size();
            const auto piece = corner_piece(c, closest);
            KitFinding f;
            f.span = int(c.spanA);
            f.brushes = brushes;
            f.where = std::format("{} corner of wall spans {} and {} (brush {}), at ({:.2f}, {:.2f}, {:.2f})", kindName,
                                  c.spanA, c.spanB, brush_list(brushes), c.base.x, c.base.y, c.base.z);
            f.needHeight = round_to(c.height, 0.001);
            f.from = f.to = c.base;
            if (!piece) {
                f.kind = "corner_missing";
                if (closest < kit_.size()) {
                    f.closest = kit_[closest].name;
                    f.misses = round_to(c.height - double(kit_[closest].size().y), 0.001);
                    f.message =
                        std::format("no corner piece of the kit is {} high within {}: the closest is {} ({} high).",
                                    fmt_m(c.height), fmt_m(tol_), kit_[closest].name, fmt_m(kit_[closest].size().y));
                } else {
                    f.message = std::format("the kit has no {} corner piece.", kindName);
                }
                f.hint = std::format("Add a corner piece {} high to the kit (tag its LevelPiece \"corner\"; \"{}\" "
                                     "restricts it to {} corners).",
                                     fmt_m(c.height), kindName, kindName);
                find(std::move(f));
                continue;
            }
            const int ea = end_of(c.spanA, c.base), eb = end_of(c.spanB, c.base);
            CornerPlan plan;
            plan.corner = ci;
            plan.piece = *piece;
            if (ea == 2 && eb == 1) {
                plan.frame = c.spanA;
                plan.ok = true;
            } else if (eb == 2 && ea == 1) {
                plan.frame = c.spanB;
                plan.ok = true;
            }
            if (!plan.ok) {
                f.kind = "corner_position";
                f.message = std::format(
                    "the corner is not at the end of both wall spans (a T junction, or a wall that goes on past the "
                    "corner), so the corner piece {} cannot be placed.",
                    kit_[*piece].name);
                f.hint = "Make the two walls meet at their ends (split the longer wall brush at the corner), or place "
                         "the piece by hand.";
                find(std::move(f));
                continue;
            }
            const Vec3 sz = kit_[*piece].size();
            const std::size_t other = plan.frame == c.spanA ? c.spanB : c.spanA;
            shrinkR_[plan.frame] = std::max(shrinkR_[plan.frame], double(sz.x));
            shrinkL_[other] = std::max(shrinkL_[other], double(sz.z));
            corners_.push_back(plan);
        }
    }

    void place_corners() {
        for (const CornerPlan& plan : corners_) {
            const LevelCorner& c = roles_.corners[plan.corner];
            const LevelWallSpan& s = roles_.spans[plan.frame];
            const KitPiece& piece = kit_[plan.piece];
            const double yaw = wrap_degrees(det::f64::atan2(-double(s.along.z), double(s.along.x)) * 180.0 / kPi);
            KitPlacement p;
            p.piece = plan.piece;
            p.prefab = piece.name;
            p.role = "corner";
            p.yaw = yaw;
            p.turned = !multiple_of_90(yaw);
            // outer (convex) corner: the box is in the solid, its front-right corner (max x, max z) on the corner; inner corner: the box is on
            // the room side, its back face (min z) on the plane of the wall that ends here and its right face (max x) on the plane of the
            // wall that starts here, so the piece's (max x, min z) corner is on the corner.
            const Vec3 ref = c.kind == LevelCornerKind::Outer ? Vec3{piece.bmax.x, piece.bmin.y, piece.bmax.z}
                                                              : Vec3{piece.bmax.x, piece.bmin.y, piece.bmin.z};
            p.position = root_for(yaw, p.scale, ref, c.base.x, c.base.y, c.base.z);
            p.brushes = span_brushes(s);
            for (const std::string& b : span_brushes(roles_.spans[c.spanA == plan.frame ? c.spanB : c.spanA]))
                if (std::find(p.brushes.begin(), p.brushes.end(), b) == p.brushes.end()) p.brushes.push_back(b);
            p.span = int(plan.frame);
            if (!add(std::move(p))) return;
        }
    }

    // ---- floors ----
    void fit_floors() {
        std::vector<std::size_t> tiles;
        for (std::size_t i = 0; i < kit_.size(); ++i)
            if (kit_[i].kind == KitPieceKind::Floor && kit_[i].size().x > 0.01f && kit_[i].size().z > 0.01f)
                tiles.push_back(i);
        for (std::size_t ri = 0; ri < roles_.regions.size(); ++ri) {
            if (roles_.regions[ri].role != LevelRole::Floor) continue;
            for (const FloorUnit& g : floor_units(ri)) {
                fit_floor_unit(ri, g, tiles);
                if (fail_) return;
            }
        }
    }

    // A piece of floor to tile: a whole region when it is a rectangle, else each rectangular surface of it (a doorway's sill, which the
    // door piece covers, is left out).
    struct FloorUnit {
        Vec3 bmin{}, bmax{};
        double area = 0;
        std::vector<std::string> brushes;
    };

    bool is_sill(const LevelSurface& s) const {
        for (const Doorway& d : doorways_) {
            const LevelWallSpan& sp = *d.span;
            const LevelOpening& o = *d.opening;
            if (std::fabs(double(sp.origin.y) + o.yMin - s.bmin.y) > 0.05) continue;
            bool inside = true;
            for (const Vec3& c : {s.bmin, s.bmax}) {
                const double u = (double(c.x) - sp.origin.x) * sp.along.x + (double(c.z) - sp.origin.z) * sp.along.z;
                inside = inside && u >= o.uMin - tol_ - 1e-6 && u <= o.uMax + tol_ + 1e-6;
            }
            if (inside) return true;
        }
        return false;
    }

    std::vector<FloorUnit> floor_units(std::size_t ri) const {
        const LevelRegion& g = roles_.regions[ri];
        std::vector<FloorUnit> units;
        FloorUnit all;
        bool first = true;
        std::vector<FloorUnit> each;
        for (std::size_t si : g.surfaces) {
            if (si >= roles_.surfaces.size() || is_sill(roles_.surfaces[si])) continue;
            const LevelSurface& s = roles_.surfaces[si];
            FloorUnit u;
            u.bmin = s.bmin;
            u.bmax = s.bmax;
            u.area = s.area;
            u.brushes = {s.brushId};
            each.push_back(u);
            if (first) {
                all = u;
                first = false;
            } else {
                all.bmin = Vec3{std::min(all.bmin.x, s.bmin.x), std::min(all.bmin.y, s.bmin.y),
                                std::min(all.bmin.z, s.bmin.z)};
                all.bmax = Vec3{std::max(all.bmax.x, s.bmax.x), std::max(all.bmax.y, s.bmax.y),
                                std::max(all.bmax.z, s.bmax.z)};
                all.area += s.area;
                if (std::find(all.brushes.begin(), all.brushes.end(), s.brushId) == all.brushes.end())
                    all.brushes.push_back(s.brushId);
            }
        }
        if (each.empty()) return units;
        const double ex = double(all.bmax.x) - all.bmin.x, ez = double(all.bmax.z) - all.bmin.z;
        if (std::fabs(all.area - ex * ez) <= std::max(0.01 * ex * ez, 0.01)) return {all};
        return each;
    }

    void fit_floor_unit(std::size_t ri, const FloorUnit& g, const std::vector<std::size_t>& tiles) {
        {
            const std::vector<std::string>& brushes = g.brushes;
            const double ex = double(g.bmax.x) - g.bmin.x, ez = double(g.bmax.z) - g.bmin.z;
            KitFinding f;
            f.region = int(ri);
            f.brushes = brushes;
            f.where =
                std::format("floor region {} (brush {}), {} by {}", ri, brush_list(brushes), fmt_m(ex), fmt_m(ez));
            f.needWidth = round_to(ex, 0.001);
            f.needHeight = 0;
            f.from = g.bmin;
            f.to = g.bmax;
            if (double(g.bmax.y) - g.bmin.y > tol_ || std::fabs(g.area - ex * ez) > std::max(0.01 * ex * ez, 0.01)) {
                f.kind = "floor_shape";
                f.message = "the floor is not a flat rectangle (it is sloped, or it has a hole or an L shape), so it "
                            "is not tiled.";
                f.hint = "Build the floor from rectangular, level brushes (one per room), or place its tiles by hand.";
                find(std::move(f));
                return;
            }
            if (tiles.empty()) {
                f.kind = "floor_missing";
                f.message = "the kit has no floor piece.";
                f.hint = std::format("Add a floor tile to the kit (tag its LevelPiece \"floor\"), e.g. {} by {}.",
                                     fmt_m(std::min(ex, 2.0)), fmt_m(std::min(ez, 2.0)));
                find(std::move(f));
                return;
            }
            std::size_t best = tiles[0];
            double bestScore = 1e18;
            for (std::size_t ti : tiles) {
                const Vec3 sz = kit_[ti].size();
                const double nx = std::floor((ex + tol_) / sz.x), nz = std::floor((ez + tol_) / sz.z);
                const double score = std::fabs(ex - nx * sz.x) + std::fabs(ez - nz * sz.z);
                if (score < bestScore - 1e-9) {
                    bestScore = score;
                    best = ti;
                }
            }
            const KitPiece& tile = kit_[best];
            const Vec3 sz = tile.size();
            const double rawX = std::floor((ex + tol_) / sz.x), rawZ = std::floor((ez + tol_) / sz.z);
            if (rawX * rawZ > double(kLevelKitMaxPlacements)) {
                fail_ = Error{std::format("floor region {} needs about {} tiles of {} by {}", ri,
                                          std::llround(rawX * rawZ), fmt_m(sz.x), fmt_m(sz.z)),
                              "Use a bigger floor piece, or fit a smaller level."};
                return;
            }
            const std::int64_t nx = std::int64_t(rawX), nz = std::int64_t(rawZ);
            const double rx = ex - double(nx) * sz.x, rz = ez - double(nz) * sz.z;
            const bool fitX = nx > 0 && std::fabs(rx) <= tol_ + 1e-9, fitZ = nz > 0 && std::fabs(rz) <= tol_ + 1e-9;
            const double sx = (opt_.scale && fitX) ? ex / (double(nx) * sz.x) : 1.0;
            const double sz2 = (opt_.scale && fitZ) ? ez / (double(nz) * sz.z) : 1.0;
            for (std::int64_t i = 0; i < nx; ++i)
                for (std::int64_t j = 0; j < nz; ++j) {
                    KitPlacement p;
                    p.piece = best;
                    p.prefab = tile.name;
                    p.role = "floor";
                    p.yaw = 0;
                    p.scale = Vec3{float(sx), 1, float(sz2)};
                    p.position = root_for(0, p.scale, Vec3{tile.bmin.x, tile.bmax.y, tile.bmin.z},
                                          double(g.bmin.x) + double(i) * sz.x * sx, double(g.bmin.y),
                                          double(g.bmin.z) + double(j) * sz.z * sz2);
                    p.brushes = brushes;
                    p.region = int(ri);
                    if (!add(std::move(p))) return;
                }
            if (fitX && fitZ) return;
            f.kind = "floor_gap";
            f.closest = tile.name;
            const bool xBad = !fitX;
            f.misses = round_to(xBad ? rx : rz, 0.001);
            f.needWidth = round_to(xBad ? ex : ez, 0.001);
            f.from = mk(double(g.bmin.x) + (xBad ? double(nx) * sz.x : 0.0), g.bmin.y,
                        double(g.bmin.z) + (xBad ? 0.0 : double(nz) * sz.z));
            f.to = g.bmax;
            f.message = std::format("the floor {} cannot be tiled with {} ({} by {}): {} of {} is left over on {}.",
                                    xBad ? "width" : "depth", tile.name, fmt_m(sz.x), fmt_m(sz.z),
                                    fmt_m(std::fabs(xBad ? rx : rz)), fmt_m(xBad ? ex : ez), xBad ? "x" : "z");
            f.hint = std::format("Resize the floor brush to a multiple of {}, or add a floor tile {} wide to the kit.",
                                 fmt_m(xBad ? sz.x : sz.z), fmt_m(std::fabs(xBad ? rx : rz)));
            find(std::move(f));
        }
    }
};

}  // namespace

Result<LevelKitResult> level_kit_fit(const LevelDoc& doc, const LevelRoles& roles, const std::vector<KitPiece>& kit,
                                     const LevelKitOptions& options) {
    if (!(options.tolerance >= 0.0f && options.tolerance <= 1.0f))
        return Error{std::format("tolerance is {}", options.tolerance),
                     "Pass a tolerance from 0 to 1 metre, e.g. 0.05."};
    if (kit.size() > kLevelKitMaxPieces)
        return Error{std::format("the kit has {} pieces", kit.size()),
                     std::format("At most {} pieces are used: keep one prefab per size.", kLevelKitMaxPieces)};
    const bool anyWall =
        std::any_of(kit.begin(), kit.end(), [](const KitPiece& p) { return p.kind == KitPieceKind::Wall; });
    if (!anyWall)
        return Error{"the kit has no wall piece", "Tag the wall prefabs' LevelPiece \"wall\" (or make them thin and "
                                                  "tall: a wall piece's depth is at most a third "
                                                  "of its length), then run level.kit_fit again."};
    Fitter fitter(doc, roles, kit, options);
    return fitter.run();
}

}  // namespace fa
