// Pixel grid detection and snapping (fa/tooling/image_clean.h, "the pixel grid"), and the command image.detect_pixel_grid.
//
// Detection works on one axis at a time. The colour change between each pair of neighbouring columns (rows) is summed over the
// rows (columns) into a profile; a picture drawn on a grid has its changes only on the grid lines. Two detectors read the profile:
//   * "edges": the strong changes (OKLab distance over kStrongEdge) as a list of positions. Every candidate period P gets the
//     fraction of the edge weight that fits in one picture pixel of the comb `phase + k * P` (circular residues, two pointers);
//     fractional periods are found because the comb is not limited to whole pixels.
//   * "frequency": for blurred or anti-aliased edges. The soft profile (the sum of the changes) less its mean is read with a DFT
//     (written here, a rotation recurrence): the magnitude names the period and the argument of the spectrum the phase. Its
//     confidence is the share of the variance of the profile that folding it at that period explains.
// Both pick the largest period among those that explain the edges equally well (a grid of 4 also fits cells of 2), refine the
// period on the whole axis and measure a confidence from how well the profile lines up, lowered by the chance that a random
// picture would line up as well. Nothing here uses a random number or the clock.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <limits>
#include <vector>

#include "assets_internal.h"
#include "fa/core/det_math.h"
#include "fa/tooling/image_clean.h"
#include "image_edit.h"
#include "image_frames.h"

namespace fa {

Json PixelGrid::to_json() const {
    auto round4 = [](double v) { return std::round(v * 10000.0) / 10000.0; };
    return Json::object({{"cellWidth", round4(cellWidth)},
                         {"cellHeight", round4(cellHeight)},
                         {"offsetX", round4(offsetX)},
                         {"offsetY", round4(offsetY)},
                         {"columns", columns},
                         {"rows", rows},
                         {"confidence", round4(confidence)},
                         {"method", method}});
}

namespace {

constexpr double kStrongEdge = 0.05;      // OKLab distance between neighbours that counts as a colour change
constexpr int kMaxProfileSamples = 2048;  // rows (columns) read per axis: more is skipped by a fixed stride
constexpr int kWindow = 1024;             // boundaries of the coarse search (the refinement uses the whole axis)
constexpr int kMaxPeriods = 16000;        // candidate periods of the coarse search at most (a work count, not a time)
constexpr double kCoarseStep = 0.25;      // the coarse grid drifts at most this many picture pixels over the window
constexpr double kFineStep = 0.2;         // the same for the refinement, over the whole axis
constexpr double kChanceZ = 2.5;          // how many standard deviations of luck the confidence subtracts
constexpr double kPi = 3.14159265358979323846;

// ---- colours ----------------------------------------------------------------------------------------------------------

struct Lab {
    float l = 0, a = 0, b = 0;
    bool opaque = false;
};

// The OKLab of RGBA pixels, memoised: art has few colours, and the conversion is the slowest step of a profile.
class LabCache {
public:
    Lab of(const std::uint8_t* p) {
        const std::uint32_t key = std::uint32_t(p[0]) | std::uint32_t(p[1]) << 8 | std::uint32_t(p[2]) << 16 |
                                  std::uint32_t(p[3] >= 128 ? 1 : 0) << 24;
        Entry& e = table_[std::size_t((key * 2654435761u) >> 20)];
        if (e.valid && e.key == key) return e.lab;
        Lab lab;
        lab.opaque = p[3] >= 128;
        if (lab.opaque) {
            const float rgb[3] = {p[0] / 255.0f, p[1] / 255.0f, p[2] / 255.0f};
            const auto o = oklab_from_srgb(rgb);
            lab.l = o[0];
            lab.a = o[1];
            lab.b = o[2];
        }
        e = {true, key, lab};
        return lab;
    }

private:
    struct Entry {
        bool valid = false;
        std::uint32_t key = 0;
        Lab lab;
    };
    std::vector<Entry> table_ = std::vector<Entry>(4096);
};

double lab_distance(const Lab& p, const Lab& q) {
    if (!p.opaque && !q.opaque) return 0;
    if (p.opaque != q.opaque) return 1;  // a silhouette is the strongest edge there is
    const double dl = p.l - q.l, da = p.a - q.a, db = p.b - q.b;
    return std::sqrt(dl * dl + da * da + db * db);
}

// ---- profiles ---------------------------------------------------------------------------------------------------------

// Index i (1..n-1) is the boundary between pixel i - 1 and pixel i of the axis.
struct Profile {
    std::vector<double> strong;  // how many sampled rows (columns) change by more than kStrongEdge across it
    std::vector<double> soft;    // the sum of those changes
};

Profile axis_profile(const Image& img, bool columns) {
    const int n = columns ? img.width : img.height, other = columns ? img.height : img.width;
    Profile out;
    out.strong.assign(std::size_t(n) + 1, 0.0);
    out.soft.assign(std::size_t(n) + 1, 0.0);
    const int stride = std::max(1, (other + kMaxProfileSamples - 1) / kMaxProfileSamples);
    LabCache cache;
    auto add = [&](int i, const Lab& p, const Lab& q) {
        const double d = lab_distance(p, q);
        out.soft[std::size_t(i)] += d;
        if (d > kStrongEdge) out.strong[std::size_t(i)] += 1.0;
    };
    const std::uint8_t* data = img.rgba.data();
    if (columns) {  // boundaries between columns: along every sampled row
        std::vector<Lab> row(std::size_t(n), Lab{});
        for (int y = 0; y < img.height; y += stride) {
            for (int x = 0; x < n; ++x) row[std::size_t(x)] = cache.of(data + (std::size_t(y) * img.width + x) * 4);
            for (int x = 1; x < n; ++x) add(x, row[std::size_t(x) - 1], row[std::size_t(x)]);
        }
    } else {  // boundaries between rows: down every sampled column
        const int count = (img.width + stride - 1) / stride;
        std::vector<Lab> prev(std::size_t(count), Lab{}), cur(std::size_t(count), Lab{});
        for (int y = 0; y < n; ++y) {
            for (int c = 0; c < count; ++c)
                cur[std::size_t(c)] = cache.of(data + (std::size_t(y) * img.width + std::size_t(c) * stride) * 4);
            if (y > 0)
                for (int c = 0; c < count; ++c) add(y, prev[std::size_t(c)], cur[std::size_t(c)]);
            std::swap(prev, cur);
        }
    }
    return out;
}

// A list of edge positions (boundary indices) with weights.
struct EdgeSet {
    std::vector<double> pos, w;
    double total = 0;
    void add(double p, double weight) {
        pos.push_back(p);
        w.push_back(weight);
        total += weight;
    }
};

EdgeSet strong_edges(const Profile& p) {
    EdgeSet es;
    double top = 0;
    for (double v : p.strong) top = std::max(top, v);
    const double cut = std::max(1.0, 0.04 * top);  // rows that change by chance (noise, ringing) do not make an edge
    for (std::size_t i = 1; i + 1 < p.strong.size(); ++i)
        if (p.strong[i] >= cut) es.add(double(i), p.strong[i]);
    return es;
}

// The edges of the stretch of kWindow boundaries with the most edge weight (all of them on a short axis).
EdgeSet window_of(const EdgeSet& all, int n) {
    if (n <= kWindow) return all;
    double best = -1;
    int bestLo = 0;
    for (int lo = 0; lo + kWindow <= n; lo += 128) {
        double sum = 0;
        for (std::size_t j = 0; j < all.pos.size(); ++j)
            if (all.pos[j] >= lo && all.pos[j] < lo + kWindow) sum += all.w[j];
        if (sum > best) best = sum, bestLo = lo;
    }
    EdgeSet es;
    for (std::size_t j = 0; j < all.pos.size(); ++j)
        if (all.pos[j] >= bestLo && all.pos[j] < bestLo + kWindow) es.add(all.pos[j], all.w[j]);
    return es;
}

// ---- the comb ---------------------------------------------------------------------------------------------------------

struct Fit {
    double period = 0;
    double phase = 0;
    double fraction = 0;  // the share of the edge weight inside one comb tooth
};

// The tooth `width` pixels wide that holds most of the edge weight when the edges are folded modulo `period`.
Fit best_tooth(const EdgeSet& es, double period, double width) {
    Fit fit;
    fit.period = period;
    const std::size_t n = es.pos.size();
    if (n == 0 || es.total <= 0 || width >= period) return fit;
    std::vector<std::pair<double, double>> r(n);
    for (std::size_t j = 0; j < n; ++j) r[j] = {std::fmod(es.pos[j], period), es.w[j]};
    std::sort(r.begin(), r.end());
    auto at = [&](std::size_t k) { return r[k % n].first + (k >= n ? period : 0.0); };
    double sum = 0, bestSum = -1, bestSpread = 0, bestFirst = 0;
    std::size_t k = 0;
    for (std::size_t j = 0; j < n; ++j) {
        if (k < j) k = j, sum = 0;
        while (k < j + n && at(k) < r[j].first + width) sum += r[k % n].second, ++k;
        const double spread = at(k - 1) - r[j].first;
        if (sum > bestSum + 1e-9 || (sum > bestSum - 1e-9 && spread < bestSpread)) {
            bestSum = sum;
            bestSpread = spread;
            bestFirst = r[j].first;
        }
        sum -= r[j].second;
    }
    fit.fraction = bestSum / es.total;
    fit.phase = std::fmod(bestFirst + bestSpread / 2.0 + period, period);
    return fit;
}

// 0 for a comb that catches no more than chance, 1 for one that catches every edge.
double chance_score(double fraction, double period, double width) {
    const double d = width / period;
    if (d >= 0.95) return 0;
    return (fraction - d) / (1.0 - d);
}

// The score lowered by what a random picture with `edges` edges would reach by luck.
double confidence_of(double fraction, double period, double width, std::size_t edges) {
    const double d = std::min(width / period, 0.95);
    if (edges < 3) return 0;
    const double luck = kChanceZ * std::sqrt(d * (1.0 - d) / double(edges)) / (1.0 - d);
    return std::clamp(chance_score(fraction, period, width) - luck, 0.0, 1.0);
}

std::vector<double> period_grid(double lo, double hi, double rel) {
    std::vector<double> g;
    for (double p = lo; p <= hi; p *= 1.0 + rel) g.push_back(p);
    return g;
}

// Of the candidates that score within `slack` of the best (or, `relative`, at least 0.8 of it), the largest period: a grid of 4
// also fits cells of 2, and the art pixel is the biggest cell that explains every edge. Candidates closer than 2% are one.
// Returns 0 when nothing scores.
double pick_period(const std::vector<double>& periods, const std::vector<double>& score, double slack, bool relative) {
    double top = 0;
    for (double s : score) top = std::max(top, s);
    const double floorValue = relative ? 0.8 * top : top - slack;
    double chosen = 0, clusterStart = 0;
    std::size_t clusterBest = 0;
    bool open = false;
    auto close = [&] {
        if (open && periods[clusterBest] > chosen) chosen = periods[clusterBest];
        open = false;
    };
    for (std::size_t i = 0; i < periods.size(); ++i) {
        if (score[i] < floorValue || score[i] <= 0) continue;
        if (open && periods[i] > clusterStart * 1.02) close();
        if (!open) open = true, clusterStart = periods[i], clusterBest = i;
        if (score[i] > score[clusterBest]) clusterBest = i;
    }
    close();
    return chosen;
}

// The period around `period0` that puts the most edge weight in one tooth; the middle of the stretch of periods that tie.
Fit refine(const EdgeSet& es, double period0, double coarseRel, int n, double width) {
    const double fine = kFineStep / double(n);
    const int radius = int(std::min(400.0, std::ceil(6.0 * coarseRel / fine)));
    std::vector<double> frac(std::size_t(2 * radius + 1));
    double top = -1;
    int first = radius;
    for (int u = -radius; u <= radius; ++u) {
        const double p = period0 * (1.0 + u * fine);
        const double f = p > width ? best_tooth(es, p, width).fraction : 0.0;
        frac[std::size_t(u + radius)] = f;
        if (f > top + 1e-9) top = f, first = u + radius;
    }
    int lo = first, hi = first;
    while (lo > 0 && frac[std::size_t(lo) - 1] >= top - 1e-9) --lo;
    while (hi + 1 < int(frac.size()) && frac[std::size_t(hi) + 1] >= top - 1e-9) ++hi;
    const double mid = (lo + hi) / 2.0 - radius;
    return best_tooth(es, period0 * (1.0 + mid * fine), width);
}

// ---- the spectrum -----------------------------------------------------------------------------------------------------

struct Spectrum {
    double re = 0, im = 0;
    double magnitude() const { return std::sqrt(re * re + im * im); }
};

// sum of g[i] * exp(-2 pi i k / period) for i in [lo, hi); a rotation recurrence, no trigonometry per element.
Spectrum dft_at(const std::vector<double>& g, int lo, int hi, double period) {
    const double w = 2.0 * kPi / period;
    const double c = det::f64::cos(w), s = det::f64::sin(w);
    double cr = det::f64::cos(std::fmod(w * lo, 2.0 * kPi)), ci = -det::f64::sin(std::fmod(w * lo, 2.0 * kPi));
    Spectrum m;
    for (int i = lo; i < hi; ++i) {
        const double v = g[std::size_t(i)];
        m.re += v * cr;
        m.im += v * ci;
        const double ncr = cr * c + ci * s;
        ci = cr * -s + ci * c;
        cr = ncr;
    }
    return m;
}

// Where the boundaries of a signal with the spectrum `m` sit modulo `period`.
double spectral_phase(const Spectrum& m, double period) {
    const double ph = -det::f64::atan2(m.im, m.re) * period / (2.0 * kPi);
    return std::fmod(std::fmod(ph, period) + period, period);
}

// The share of the variance of `g` that the profile folded at `period` (about one bin per pixel) explains, less what noise
// would explain by luck, scaled to 0..1.
double fold_confidence(const std::vector<double>& g, double period, double phase) {
    const int bins = std::max(2, int(std::ceil(period - 1e-9)));
    std::vector<double> sum(std::size_t(bins), 0.0);
    std::vector<int> cnt(std::size_t(bins), 0);
    double energy = 0;
    int n = 0;
    for (std::size_t i = 1; i + 1 < g.size(); ++i) {
        double u = std::fmod((double(i) - phase) / period + 0.5 / bins, 1.0);
        if (u < 0) u += 1.0;
        const int b = std::min(bins - 1, int(u * bins));
        sum[std::size_t(b)] += g[i];
        ++cnt[std::size_t(b)];
        energy += g[i] * g[i];
        ++n;
    }
    if (energy <= 0 || n < 8) return 0;
    double explained = 0;
    for (int b = 0; b < bins; ++b)
        if (cnt[std::size_t(b)] > 0) explained += sum[std::size_t(b)] * sum[std::size_t(b)] / cnt[std::size_t(b)];
    const double v = explained / energy;
    const double noise = double(bins) / n + kChanceZ * std::sqrt(2.0 * bins) / n;
    if (noise >= 0.95) return 0;
    return std::clamp((v - noise) / (1.0 - noise), 0.0, 1.0);
}

// ---- one axis ---------------------------------------------------------------------------------------------------------

struct AxisFit {
    bool found = false;
    std::string why;  // when not found
    Fit fit;
    double confidence = 0;
    double width = 1;  // the comb tooth of the detector that won
    const char* method = "edges";
    EdgeSet edges;                // the edges of the detector that won (for a second fit at a shared period)
    std::vector<double> centred;  // the frequency detector: the soft profile less its mean
    double density = 0;           // the share of boundaries that carry a strong edge
};

AxisFit fit_axis(const Profile& prof, int n, double minCell, double maxCell, const char* axisName) {
    AxisFit out;
    const double maxP = std::min(maxCell, n / 4.0);
    if (maxP < minCell) {
        out.why =
            std::format("the {} is only {} pixels, too small for at least 4 cells of {} pixels", axisName, n, minCell);
        return out;
    }
    const EdgeSet strong = strong_edges(prof);
    out.density = double(strong.pos.size()) / std::max(1, n - 1);
    if (strong.pos.size() < 3) {
        out.why = std::format("the {} has {} colour changes, too few to show a grid", axisName, strong.pos.size());
        return out;
    }
    const int nw = std::min(n, kWindow);
    const double coarseRel =
        std::max(kCoarseStep / double(nw), det::f64::log(std::max(1.0, maxP / minCell)) / double(kMaxPeriods));
    const std::vector<double> periods = period_grid(minCell, maxP, coarseRel);

    AxisFit edgesFit;  // detector 1: edges
    {
        const EdgeSet win = window_of(strong, n);
        std::vector<double> score(periods.size());
        for (std::size_t i = 0; i < periods.size(); ++i)
            score[i] = chance_score(best_tooth(win, periods[i], 1.0).fraction, periods[i], 1.0);
        const double p0 = pick_period(periods, score, 0.03, false);
        if (p0 > 0) {
            edgesFit.fit = refine(strong, p0, coarseRel, n, 1.0);
            edgesFit.confidence = confidence_of(edgesFit.fit.fraction, edgesFit.fit.period, 1.0, strong.pos.size());
            edgesFit.width = 1.0;
            edgesFit.method = "edges";
            edgesFit.edges = strong;
            edgesFit.found = true;
        }
    }
    AxisFit freqFit;  // detector 2: frequency (a spectrum of the soft profile, for blurred edges)
    {
        std::vector<double> g(prof.soft.size(), 0.0);
        double mean = 0;
        for (int i = 1; i < n; ++i) mean += prof.soft[std::size_t(i)];
        mean /= std::max(1, n - 1);
        for (int i = 1; i < n; ++i) g[std::size_t(i)] = prof.soft[std::size_t(i)] - mean;
        int lo = 1, len = n - 1;
        if (n - 1 > nw) {  // the stretch of nw boundaries with the most change
            std::vector<double> pre(g.size() + 1, 0.0);
            for (std::size_t i = 0; i < g.size(); ++i) pre[i + 1] = pre[i] + prof.soft[i];
            double best = -1;
            for (int s = 1; s + nw <= n; s += 32)
                if (pre[std::size_t(s + nw)] - pre[std::size_t(s)] > best)
                    best = pre[std::size_t(s + nw)] - pre[std::size_t(s)], lo = s;
            len = nw;
        }
        std::vector<double> mag(periods.size());
        for (std::size_t i = 0; i < periods.size(); ++i) mag[i] = dft_at(g, lo, lo + len, periods[i]).magnitude();
        const double p0 = pick_period(periods, mag, 0, true);
        if (p0 > 2.0) {
            const double fine = kFineStep / double(n);
            const int radius = int(std::min(400.0, std::ceil(6.0 * coarseRel / fine)));
            double bestMag = -1, bestP = p0;
            Spectrum bestM;
            for (int u = -radius; u <= radius; ++u) {
                const double p = p0 * (1.0 + u * fine);
                if (p < 2.0) continue;
                const Spectrum m = dft_at(g, 1, n, p);
                if (m.magnitude() > bestMag) bestMag = m.magnitude(), bestP = p, bestM = m;
            }
            freqFit.fit.period = bestP;
            freqFit.fit.phase = spectral_phase(bestM, bestP);
            freqFit.confidence = fold_confidence(g, bestP, freqFit.fit.phase);
            freqFit.width = 2.0;
            freqFit.method = "frequency";
            freqFit.centred = std::move(g);
            freqFit.found = true;
        }
    }
    const double density = out.density;
    if (freqFit.found &&
        (!edgesFit.found || (edgesFit.confidence < 0.5 && freqFit.confidence > edgesFit.confidence + 0.05)))
        out = freqFit;
    else if (edgesFit.found)
        out = edgesFit;
    else {
        out.why = std::format("no repeating spacing in the colour changes of the {}", axisName);
        return out;
    }
    out.density = density;
    out.found = true;
    return out;
}

// The fit of an axis at a given period (the phase of the detector that won).
Fit refit_at(const AxisFit& a, double period) {
    if (a.centred.empty()) return best_tooth(a.edges, period, a.width);
    Fit f;
    f.period = period;
    f.phase = spectral_phase(dft_at(a.centred, 1, int(a.centred.size()) - 1, period), period);
    return f;
}

double confidence_at(const AxisFit& a, const Fit& f) {
    if (a.centred.empty()) return confidence_of(f.fraction, f.period, a.width, a.edges.pos.size());
    return fold_confidence(a.centred, f.period, f.phase);
}

// How many cells of `cell` pixels, the first full one starting at `offset`, cover `size` pixels; a cell cut by the edge counts when
// at least half of it is inside. `first` is -1 when the cell before the offset is kept.
struct CellRange {
    int first = 0;
    int count = 0;
};

CellRange cell_range(int size, double offset, double cell) {
    CellRange r;
    if (offset > 1e-9 && offset / cell >= 0.5 - 1e-9) r.first = -1;
    const double span = (double(size) - offset) / cell;
    const int full = int(std::floor(span + 1e-9));
    const double rest = span - full;
    const int last = rest >= 0.5 - 1e-9 ? full : full - 1;
    r.count = last - r.first + 1;
    return r;
}

std::string no_grid_hint(bool dense) {
    return dense
               ? "Nearly every pixel boundary holds a colour change: the picture may already be one pixel per art "
                 "pixel, "
                 "so there is nothing to snap. Otherwise give the cell size yourself (image.to_pixel_art `pixelSize`)."
               : "A photo, a painting or a smooth gradient has no grid. If the art really is pixel art, give the cell "
                 "size yourself (image.to_pixel_art `pixelSize`), or pass `minCell` / `maxCell` to narrow the search.";
}

}  // namespace

Result<PixelGrid> detect_pixel_grid(const Image& image, const PixelGridOptions& options) {
    if (image.empty() || image.rgba.size() < std::size_t(image.width) * std::size_t(image.height) * 4)
        return make_error("the picture is empty.", "Give a picture with at least one pixel.");
    if (options.minCell < 2 || options.maxCell < options.minCell)
        return make_error(
            std::format("minCell {} and maxCell {} are not a usable range of cell sizes.", options.minCell,
                        options.maxCell),
            "Use 2 <= minCell <= maxCell (a cell of 1 pixel matches every picture), e.g. minCell 2, maxCell 64.");
    if (!(options.minConfidence >= 0.0f && options.minConfidence <= 1.0f))
        return make_error("minConfidence must be between 0 and 1.", "The default is 0.5.");

    const Profile profX = axis_profile(image, true), profY = axis_profile(image, false);
    const AxisFit fx = fit_axis(profX, image.width, options.minCell, options.maxCell, "width");
    const AxisFit fy = fit_axis(profY, image.height, options.minCell, options.maxCell, "height");
    if (!fx.found || !fy.found)
        return make_error(std::format("no pixel grid found: {}.", !fx.found ? fx.why : fy.why),
                          no_grid_hint(fx.density > 0.6 && fy.density > 0.6));

    double cw = fx.fit.period, ch = fy.fit.period, ox = fx.fit.phase, oy = fy.fit.phase;
    double confidence = std::min(fx.confidence, fy.confidence);
    if (std::abs(cw - ch) <= 0.02 * std::max(cw, ch)) {  // square cells: one size, the phases are fitted again at it
        const double shared = fx.confidence >= fy.confidence ? cw : ch;
        const Fit sx = refit_at(fx, shared), sy = refit_at(fy, shared);
        cw = ch = shared;
        ox = sx.phase;
        oy = sy.phase;
        confidence = std::min(confidence_at(fx, sx), confidence_at(fy, sy));
    }
    if (confidence < double(options.minConfidence))
        return make_error(
            std::format(
                "no pixel grid found: the best candidate (cells of {:.2f} x {:.2f} pixels) lines up with the colour "
                "changes only to a confidence of {:.2f}, below the {:.2f} needed.",
                cw, ch, confidence, double(options.minConfidence)),
            no_grid_hint(fx.density > 0.6 && fy.density > 0.6));

    PixelGrid g;
    g.cellWidth = cw;
    g.cellHeight = ch;
    g.offsetX = ox;
    g.offsetY = oy;
    g.columns = cell_range(image.width, ox, cw).count;
    g.rows = cell_range(image.height, oy, ch).count;
    g.confidence = float(confidence);
    g.method = (std::string(fx.method) == "frequency" || std::string(fy.method) == "frequency") ? "frequency" : "edges";
    if (g.columns < 1 || g.rows < 1)
        return make_error("the grid has no cell inside the picture.", "Pass a smaller maxCell.");
    return g;
}

// ---- snapping ---------------------------------------------------------------------------------------------------------

namespace {

struct Sample {
    std::uint8_t r, g, b, a;
    float l, ka, kb;
};

// The colour of a cell: the dominant cluster of the samples (leader clustering in OKLab), as the sample nearest to the median of
// that cluster, so a colour the cell does not hold is never invented. `samples` is not empty.
Sample cell_colour(const std::vector<Sample>& samples, bool denoise) {
    if (!denoise) {  // the commonest exact colour, the first seen on a tie
        std::vector<std::pair<std::uint32_t, std::size_t>> keyed(samples.size());
        for (std::size_t i = 0; i < samples.size(); ++i)
            keyed[i] = {std::uint32_t(samples[i].r) << 24 | std::uint32_t(samples[i].g) << 16 |
                            std::uint32_t(samples[i].b) << 8 | samples[i].a,
                        i};
        std::sort(keyed.begin(), keyed.end());
        std::size_t best = 0, bestCount = 0;
        for (std::size_t i = 0; i < keyed.size();) {
            std::size_t j = i;
            while (j < keyed.size() && keyed[j].first == keyed[i].first) ++j;
            if (j - i > bestCount || (j - i == bestCount && keyed[i].second < best))
                bestCount = j - i, best = keyed[i].second;
            i = j;
        }
        return samples[best];
    }
    struct Cluster {
        double l, a, b;
        std::vector<std::size_t> members;
    };
    std::vector<Cluster> clusters;
    constexpr double kRadius = 0.05;
    constexpr std::size_t kMaxClusters = 64;  // noise beyond this joins the nearest cluster
    for (std::size_t i = 0; i < samples.size(); ++i) {
        const Sample& s = samples[i];
        Cluster* home = nullptr;
        bool matched = false;  // the sample is within kRadius of a cluster
        double nearest = std::numeric_limits<double>::max();
        for (Cluster& c : clusters) {
            const double dl = c.l - s.l, da = c.a - s.ka, db = c.b - s.kb, d = std::sqrt(dl * dl + da * da + db * db);
            if (d <= kRadius) {
                home = &c;
                matched = true;
                break;
            }
            if (d < nearest) nearest = d, home = &c;
        }
        if (!home || (!matched && clusters.size() < kMaxClusters)) {
            clusters.push_back({s.l, s.ka, s.kb, {}});
            home = &clusters.back();
        }
        const double k = double(home->members.size());
        home->l = (home->l * k + s.l) / (k + 1);
        home->a = (home->a * k + s.ka) / (k + 1);
        home->b = (home->b * k + s.kb) / (k + 1);
        home->members.push_back(i);
    }
    const Cluster* dom = &clusters.front();
    for (const Cluster& c : clusters)
        if (c.members.size() > dom->members.size()) dom = &c;
    auto median = [&](auto channel) {
        std::vector<int> v;
        for (std::size_t m : dom->members) v.push_back(channel(samples[m]));
        std::sort(v.begin(), v.end());
        return v[v.size() / 2];
    };
    const int mr = median([](const Sample& s) { return int(s.r); }),
              mg = median([](const Sample& s) { return int(s.g); }),
              mb = median([](const Sample& s) { return int(s.b); });
    std::size_t best = dom->members.front();
    int bestD = std::numeric_limits<int>::max();
    for (std::size_t m : dom->members) {
        const int dr = samples[m].r - mr, dg = samples[m].g - mg, db = samples[m].b - mb,
                  d = dr * dr + dg * dg + db * db;
        if (d < bestD) bestD = d, best = m;
    }
    return samples[best];
}

// The pixels of one cell's span on one axis whose centres lie in its inner part (the outer quarter, where blur lives, is skipped);
// the pixel at the middle when the inner part holds none.
void inner_span(double start, double end, int size, int& lo, int& hi) {
    const double margin = 0.25 * (end - start);
    lo = std::max(int(std::ceil(start + margin - 0.5)), 0);
    hi = std::min(int(std::floor(end - margin - 0.5)), size - 1);
    if (lo > hi) {
        const double mid = (std::max(start, 0.0) + std::min(end, double(size))) / 2.0;
        lo = hi = std::clamp(int(std::floor(mid)), 0, size - 1);
    }
}

}  // namespace

Result<Image> snap_to_pixel_grid(const Image& image, const PixelGrid& grid, const SnapOptions& options) {
    if (image.empty() || image.rgba.size() < std::size_t(image.width) * std::size_t(image.height) * 4)
        return make_error("the picture is empty.", "Give a picture with at least one pixel.");
    if (!std::isfinite(grid.cellWidth) || !std::isfinite(grid.cellHeight) || !std::isfinite(grid.offsetX) ||
        !std::isfinite(grid.offsetY) || !(grid.cellWidth >= 1.0 && grid.cellHeight >= 1.0))
        return make_error(std::format("the grid has cells of {} x {} pixels.", grid.cellWidth, grid.cellHeight),
                          "A cell is at least 1 x 1 picture pixels; use image.detect_pixel_grid to find the grid.");
    if (!(options.alphaThreshold > 0.0f && options.alphaThreshold <= 1.0f))
        return make_error("alphaThreshold must be above 0 and at most 1.", "The default is 0.5.");
    const double offX = std::fmod(std::max(grid.offsetX, 0.0), grid.cellWidth),
                 offY = std::fmod(std::max(grid.offsetY, 0.0), grid.cellHeight);
    const CellRange cx = cell_range(image.width, offX, grid.cellWidth),
                    cy = cell_range(image.height, offY, grid.cellHeight);
    if (cx.count < 1 || cy.count < 1)
        return make_error("the grid has no cell inside the picture.", "Check the cell size and offset of the grid.");

    Image out;
    out.width = cx.count;
    out.height = cy.count;
    out.rgba.assign(std::size_t(out.width) * std::size_t(out.height) * 4, 0);
    LabCache cache;
    std::vector<Sample> samples;
    for (int j = 0; j < cy.count; ++j) {
        const double y0 = offY + (cy.first + j) * grid.cellHeight, y1 = y0 + grid.cellHeight;
        int ylo = 0, yhi = 0;
        inner_span(y0, y1, image.height, ylo, yhi);
        for (int i = 0; i < cx.count; ++i) {
            const double x0 = offX + (cx.first + i) * grid.cellWidth, x1 = x0 + grid.cellWidth;
            int xlo = 0, xhi = 0;
            inner_span(x0, x1, image.width, xlo, xhi);
            samples.clear();
            int total = 0;
            for (int y = ylo; y <= yhi; ++y)
                for (int x = xlo; x <= xhi; ++x) {
                    const std::uint8_t* p = &image.rgba[(std::size_t(y) * image.width + x) * 4];
                    ++total;
                    if (p[3] < 128) continue;
                    const Lab lab = cache.of(p);
                    samples.push_back({p[0], p[1], p[2], p[3], lab.l, lab.a, lab.b});
                }
            if (samples.empty() || float(samples.size()) / float(total) < options.alphaThreshold) continue;
            const Sample c = cell_colour(samples, options.denoise);
            std::uint8_t* o = &out.rgba[(std::size_t(j) * out.width + i) * 4];
            o[0] = c.r;
            o[1] = c.g;
            o[2] = c.b;
            o[3] = c.a;
        }
    }
    return out;
}

}  // namespace fa

// ---- image.detect_pixel_grid ------------------------------------------------------------------------------------------

namespace fa::imgedit {

namespace {

using assets_detail::arg_error;
using assets_detail::check_arg_keys;

int small_int(const Json& a, const char* cmd, const char* key, int fallback, int lo, int hi) {
    if (!a.contains(key) || a[key].is_null()) return fallback;
    const Json& v = a[key];
    const std::string pointer = std::string("/") + key;
    if (!v.is_number() || v.get<double>() != std::floor(v.get<double>()))
        arg_error(cmd, pointer, std::string("`") + key + "` must be a whole number, got " + v.dump() + ".",
                  std::string("Example: \"") + key + "\":" + std::to_string(fallback) + ".");
    const double d = v.get<double>();
    if (d < lo || d > hi)
        arg_error(cmd, pointer,
                  std::string("`") + key + "` is " + v.dump() + ", outside " + std::to_string(lo) + ".." +
                      std::to_string(hi) + ".",
                  "Use a value from " + std::to_string(lo) + " to " + std::to_string(hi) + ".");
    return int(d);
}

Json image_detect_pixel_grid(const std::string& projectDir, const Json& a) {
    const char* cmd = "image.detect_pixel_grid";
    std::vector<std::string> keys = {"path", "source", "png", "minCell", "maxCell", "minConfidence"};
    add_frame_keys(keys);
    check_arg_keys(cmd, a, "", keys);
    const bool hasLayer = a.contains("source") && !a["source"].is_null(),
               hasPng = a.contains("png") && !a["png"].is_null();
    if (hasLayer == hasPng)
        arg_error(
            cmd, hasLayer ? "/png" : "/source",
            "give `source` (a layer of the document `path`) or `png` (a PNG of the project), not both and not neither.",
            "Example: {\"png\":\"assets/art/render.png\"} or "
            "{\"path\":\"assets/art/hero.image.json\",\"source\":\"painting\"}.");
    const PixelGridOptions options = grid_options_from_args(cmd, a);

    Image src;
    if (hasLayer) {
        if (!a.contains("path") || !a["path"].is_string())
            arg_error(cmd, "/path", "`source` names a layer, so `path` (the image document) is required.",
                      "Example: {\"path\":\"assets/art/hero.image.json\",\"source\":\"painting\"}.");
        DocFile d = open_doc(projectDir, a["path"].get<std::string>(), cmd, false);
        FrameScope frameScope(projectDir, d.rel, d.json, a, cmd);
        const int W = d.json.value("width", 0), H = d.json.value("height", 0);
        LayerRef ref = find_layer(d.json, a["source"], cmd, "source");
        std::vector<std::string> warnings;
        const Image whole =
            render_layer_alone(projectDir, *ref.layer, W, H, ref.parentX, ref.parentY, &warnings, &d.json);
        int x0 = whole.width, y0 = whole.height, x1 = -1, y1 = -1;
        for (int y = 0; y < whole.height; ++y)
            for (int x = 0; x < whole.width; ++x)
                if (whole.rgba[(std::size_t(y) * whole.width + x) * 4 + 3])
                    x0 = std::min(x0, x), x1 = std::max(x1, x), y0 = std::min(y0, y), y1 = std::max(y1, y);
        if (x1 < 0)
            arg_error(cmd, "/source", "layer " + a["source"].dump() + " shows nothing, so it has no grid.",
                      "Pick a layer with pixels.");
        src.width = x1 - x0 + 1;
        src.height = y1 - y0 + 1;
        src.rgba.resize(std::size_t(src.width) * std::size_t(src.height) * 4);
        for (int y = 0; y < src.height; ++y)
            std::copy_n(&whole.rgba[(std::size_t(y + y0) * whole.width + x0) * 4], std::size_t(src.width) * 4,
                        &src.rgba[std::size_t(y) * src.width * 4]);
    } else {
        if (!a["png"].is_string())
            arg_error(cmd, "/png", "`png` is a project path, got " + a["png"].dump() + ".",
                      "Example: \"assets/art/render.png\".");
        auto img = read_project_picture(projectDir, a["png"].get<std::string>(),
                                        assets_detail::project_import_limits_or_default(projectDir));
        if (!img.ok()) arg_error(cmd, "/png", img.error().message, img.error().hint);
        src = std::move(*img);
    }

    auto grid = detect_pixel_grid(src, options);
    if (!grid.ok()) arg_error(cmd, hasLayer ? "/source" : "/png", grid.error().message, grid.error().hint);
    Json out = grid->to_json();
    out["sourceSize"] = Json::object({{"width", src.width}, {"height", src.height}});
    out["artSize"] = Json::object({{"width", grid->columns}, {"height", grid->rows}});
    const std::string from = hasLayer ? "\"source\":" + a["source"].dump() : "\"png\":" + a["png"].dump();
    Json steps = Json::array();
    steps.push_back(
        "Turn the picture into pixel art on this grid: image.to_pixel_art {\"path\":\"<document>.image.json\"," + from +
        ",\"into\":\"sprite\",\"pixelSize\":\"auto\"}. It detects and snaps in one step, then applies the "
        "palette, the orphan clean-up and the outline.");
    if (std::abs(grid->cellWidth - grid->cellHeight) < 0.01 &&
        std::abs(grid->cellWidth - std::round(grid->cellWidth)) < 0.01)
        steps.push_back(std::format(
            "The cells are {} pixels: `pixelSize` {} also works, but it cuts from the corner of the "
            "picture and this grid starts at ({:.2f}, {:.2f}); `auto` honours the offset.",
            int(std::lround(grid->cellWidth)), int(std::lround(grid->cellWidth)), grid->offsetX, grid->offsetY));
    if (grid->confidence < 0.7f)
        steps.push_back("The confidence is lowish: look at the snapped result before you build on it.");
    out["nextSteps"] = steps;
    return out;
}

}  // namespace

PixelGridOptions grid_options_from_args(const char* cmd, const Json& a) {
    PixelGridOptions options;
    options.minCell = small_int(a, cmd, "minCell", options.minCell, 2, 4096);
    options.maxCell = small_int(a, cmd, "maxCell", options.maxCell, 2, 4096);
    if (options.maxCell < options.minCell)
        arg_error(cmd, "/maxCell",
                  "`maxCell` " + std::to_string(options.maxCell) + " is below `minCell` " +
                      std::to_string(options.minCell) + ".",
                  "Use minCell <= maxCell, e.g. minCell 2 and maxCell 64.");
    if (a.contains("minConfidence") && !a["minConfidence"].is_null()) {
        const Json& mc = a["minConfidence"];
        if (!mc.is_number() || mc.get<double>() < 0.0 || mc.get<double>() > 1.0)
            arg_error(cmd, "/minConfidence", "`minConfidence` is " + mc.dump() + ".",
                      "A number from 0 to 1 (default 0.5).");
        options.minConfidence = float(mc.get<double>());
    }
    return options;
}

void register_pixel_grid_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "image.detect_pixel_grid";
    info.category = "assets";
    info.readOnly = true;
    info.summary =
        "Find the pixel grid of art that was scaled up or generated at a high resolution (cell size, offset, "
        "confidence), or say there is none.";
    info.description =
        "Reads a picture (`png`: a PNG, JPG, BMP or TGA of the project; or `source`: a layer of the image document "
        "`path`, drawn alone) and looks for the grid of cells it was drawn on: pixel art scaled up by 3 or 4.5, or a "
        "generator's \"pixel art\" at 1024 px. Result: `cellWidth`, `cellHeight` (may be fractional), `offsetX`, "
        "`offsetY`, `columns`, `rows` (the size of the art), `confidence` 0..1, `method`, `sourceSize`, `artSize` and "
        "`nextSteps`. A photo, a painting or a smooth gradient gives the error \"no pixel grid found\" with a hint, "
        "never a made-up grid. Nothing is written. image.to_pixel_art with `pixelSize: \"auto\"` snaps the picture "
        "to the grid. Example: {\"png\":\"assets/art/render.png\"}. More: docs.read IMAGES_PIXEL_ART, "
        "\"Commands\"." FA_COMMAND_DETAILS
        "Two detectors run on each axis: `edges` (the colour changes line up on a comb of the cell size, also for "
        "fractional sizes) and `frequency` (blurred or JPEG-ringed edges: the spectrum of the colour change along the "
        "axis); the better one wins per axis, and one size is used when both axes agree within 2%. `offsetX` / "
        "`offsetY` are where the first full cell starts. `confidence` is how well the colour changes line up, lowered "
        "by the chance that a random picture lines up too. A picture that already has one pixel per art pixel also "
        "gives \"no pixel grid found\"; `minConfidence` (default 0.5) moves the line.";
    info.inputSchema = Json::parse(R"({"type":"object","properties":{
      "png":{"type":"string","description":"A picture of the project (PNG, JPG, BMP or TGA) to analyse. Give this or `source`."},
      "path":{"type":"string","description":"The image document, project-relative, ending in .image.json. Needed with `source`."},
      "source":{"description":"The layer of `path` to analyse: its name or an index path. Give this or `png`."},
      "minCell":{"type":"integer","minimum":2,"maximum":4096,"default":2,"description":"The smallest cell to look for, in picture pixels (1 would match every picture)."},
      "maxCell":{"type":"integer","minimum":2,"maximum":4096,"default":64,"description":"The largest cell to look for, in picture pixels; also at most a quarter of the picture."},
      "minConfidence":{"type":"number","minimum":0,"maximum":1,"default":0.5,"description":"A grid below this confidence is reported as not found."}}})");
    add_frame_support(info, "to analyse (a layer of an animated document)", false,
                      "that picture is analysed; nothing is written");
    info.inputSchema["properties"]["frame"]["description"] =
        "Which frame of an animated document to analyse (0 = the first; default 0). Only with `source`: a `png` is one "
        "picture.";
    add_image_command(
        registry, info, [projectDir](const Json& args) { return image_detect_pixel_grid(projectDir, args); }, false);
}

}  // namespace fa::imgedit
