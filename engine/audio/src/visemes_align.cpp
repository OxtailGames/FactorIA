// See visemes_align.h.
#include "visemes_align.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <limits>

namespace fa::audio_detail {

// ------------------------------------------------------------------------------------------------------------ voice map --

void VoiceMap::build() {
    before.assign(segments.size(), 0.0);
    total = 0.0;
    for (std::size_t i = 0; i < segments.size(); ++i) {
        before[i] = total;
        total += std::max(0.0, segments[i].end - segments[i].start);
    }
}

std::size_t VoiceMap::segment_at(double t) const {
    // The last segment that starts at or before t, else the first.
    const auto it = std::upper_bound(segments.begin(), segments.end(), t,
                                     [](double v, const VoiceSegment& s) { return v < s.start; });
    return it == segments.begin() ? 0 : std::size_t(it - segments.begin()) - 1;
}

double VoiceMap::voiced_at(double t) const {
    if (segments.empty()) return 0.0;
    const std::size_t i = segment_at(t);
    return before[i] + std::clamp(t - segments[i].start, 0.0, segments[i].end - segments[i].start);
}

double VoiceMap::time_at(double voiced) const {
    if (segments.empty()) return 0.0;
    const auto it = std::upper_bound(before.begin(), before.end(), voiced);
    const std::size_t i = it == before.begin() ? 0 : std::size_t(it - before.begin()) - 1;
    return segments[i].start + std::clamp(voiced - before[i], 0.0, segments[i].end - segments[i].start);
}

// ---------------------------------------------------------------------------------------------------------------- nuclei --

std::vector<Nucleus> find_nuclei(const std::vector<float>& env, double hop, const VoiceMap& map) {
    std::vector<Nucleus> out;
    if (env.empty() || map.segments.empty() || !(hop > 0.0)) return out;
    const std::int64_t frames = std::int64_t(env.size());
    // Smooth over 5 frames inside each segment; the loudest smoothed value decides what counts as a peak at all.
    std::vector<float> sm(env.size(), -120.0f);
    std::vector<std::pair<std::int64_t, std::int64_t>> range(map.segments.size());
    float top = -120.0f;
    for (std::size_t s = 0; s < map.segments.size(); ++s) {
        const std::int64_t f0 =
            std::clamp<std::int64_t>(std::int64_t(std::ceil(map.segments[s].start / hop)), 0, frames - 1);
        const std::int64_t f1 =
            std::clamp<std::int64_t>(std::int64_t(std::floor(map.segments[s].end / hop)), f0, frames - 1);
        range[s] = {f0, f1};
        for (std::int64_t f = f0; f <= f1; ++f) {
            double sum = 0.0;
            int count = 0;
            for (std::int64_t g = std::max(f0, f - 2); g <= std::min(f1, f + 2); ++g, ++count)
                sum += env[std::size_t(g)];
            sm[std::size_t(f)] = float(sum / count);
            top = std::max(top, sm[std::size_t(f)]);
        }
    }
    for (std::size_t s = 0; s < map.segments.size(); ++s) {
        const auto [f0, f1] = range[s];
        std::vector<std::int64_t> peaks;
        for (std::int64_t f = f0; f <= f1; ++f) {
            const float c = sm[std::size_t(f)];
            const float l = f > f0 ? sm[std::size_t(f - 1)] : -1000.0f, r = f < f1 ? sm[std::size_t(f + 1)] : -1000.0f;
            if (c > l && c >= r && c >= top - 30.0f) peaks.push_back(f);
        }
        if (peaks.empty()) {  // a stretch with no clear peak (a hiss, a click): its loudest frame
            std::int64_t best = f0;
            for (std::int64_t f = f0; f <= f1; ++f)
                if (sm[std::size_t(f)] > sm[std::size_t(best)]) best = f;
            peaks.push_back(best);
        }
        auto valley = [&](std::int64_t a, std::int64_t b) {  // the lowest frame strictly between
            std::int64_t v = a + 1 <= b ? a + 1 : a;
            for (std::int64_t f = a; f <= b; ++f)
                if (sm[std::size_t(f)] < sm[std::size_t(v)]) v = f;
            return v;
        };
        // Merge peaks closer than 60 ms or separated by a dip of under 2.5 dB: the lower one goes.
        const std::int64_t minDist = std::max<std::int64_t>(1, std::int64_t(std::lround(0.06 / hop)));
        for (int pass = 0; pass < 8 && peaks.size() > 1; ++pass) {
            bool changed = false;
            std::vector<std::int64_t> kept;
            for (const std::int64_t p : peaks) {
                if (!kept.empty()) {
                    const std::int64_t q = kept.back();
                    const float dip = std::min(sm[std::size_t(p)], sm[std::size_t(q)]) - sm[std::size_t(valley(q, p))];
                    if (p - q < minDist || dip < 2.5f) {
                        if (sm[std::size_t(p)] > sm[std::size_t(q)]) kept.back() = p;
                        changed = true;
                        continue;
                    }
                }
                kept.push_back(p);
            }
            peaks = std::move(kept);
            if (!changed) break;
        }
        const double segStart = map.segments[s].start, segEnd = map.segments[s].end;
        const bool gapAfterSegment = s + 1 >= map.segments.size() || map.segments[s + 1].start - segEnd >= 0.2;
        for (std::size_t i = 0; i < peaks.size(); ++i) {
            Nucleus n;
            n.t = double(peaks[i]) * hop;
            n.segment = s;
            const std::int64_t vl = i > 0 ? valley(peaks[i - 1], peaks[i]) : -1;
            const std::int64_t vr = i + 1 < peaks.size() ? valley(peaks[i], peaks[i + 1]) : -1;
            n.a = vl >= 0 ? double(vl) * hop : segStart;
            n.b = vr >= 0 ? double(vr) * hop : segEnd;
            const float peak = sm[std::size_t(peaks[i])];
            const float lv = vl >= 0 ? sm[std::size_t(vl)] : peak - 12.0f,
                        rv = vr >= 0 ? sm[std::size_t(vr)] : peak - 12.0f;
            n.prominence = peak - std::max(lv, rv);
            n.gapAfter = i + 1 == peaks.size() && gapAfterSegment;
            n.t = std::clamp(n.t, segStart, segEnd);
            n.a = std::clamp(n.a, segStart, n.t);
            n.b = std::clamp(n.b, n.t, segEnd);
            n.voiced = map.voiced_at(n.t);
            out.push_back(n);
        }
    }
    return out;
}

// -------------------------------------------------------------------------------------------------------------- alignment --

namespace {

constexpr float kInf = 1e30f;
constexpr std::size_t kMaxCells = 24'000'000;
constexpr double kSigma = 0.3;  // seconds of voiced time a syllable may be off its expected place at a cost of 1
constexpr float kSkipSyllable = 3.0f;

struct Band {
    std::vector<std::size_t> lo, hi;  // per row 0..M: the cells (count of nuclei consumed) kept
    std::vector<std::size_t> start;   // offset of each row in the cell arrays
    std::size_t cells = 0;
};

// Rows 0..M of the DP table, each kept only within `window` seconds of voiced time around where the text puts its syllable.
bool make_band(const std::vector<double>& expect, const std::vector<double>& v, double window, Band& band) {
    const std::size_t m = expect.size(), n = v.size();
    band.lo.assign(m + 1, 0);
    band.hi.assign(m + 1, 0);
    for (std::size_t k = 1; k <= m; ++k) {
        band.lo[k] = std::size_t(std::lower_bound(v.begin(), v.end(), expect[k - 1] - window) - v.begin());
        band.hi[k] = std::size_t(std::upper_bound(v.begin(), v.end(), expect[k - 1] + window) - v.begin());
        band.hi[k] = std::max(band.hi[k], band.hi[k - 1]);
        band.lo[k] = std::max(band.lo[k], k > 1 ? band.lo[k - 1] : std::size_t(0));
        if (k > 1)
            band.lo[k] = std::min(band.lo[k], band.hi[k - 1]);
        else
            band.lo[k] = std::min(band.lo[k], band.hi[1]);
        band.lo[k] = std::min(band.lo[k], band.hi[k]);
    }
    band.hi[0] = band.hi[1];
    band.lo[0] = 0;
    band.hi[m] = n;
    band.lo[m] = std::min(band.lo[m], n);
    band.start.assign(m + 2, 0);
    std::size_t cells = 0;
    for (std::size_t k = 0; k <= m; ++k) {
        band.start[k] = cells;
        cells += band.hi[k] - band.lo[k] + 1;
        if (cells > kMaxCells) return false;
    }
    band.start[m + 1] = cells;
    band.cells = cells;
    return true;
}

// For each syllable the index of the nucleus it lies on, or -1.
std::vector<int> align(const std::vector<double>& expect, const std::vector<int>& pauseAfter,
                       const std::vector<Nucleus>& nuclei, double window) {
    const std::size_t m = expect.size(), n = nuclei.size();
    std::vector<int> match(m, -1);
    std::vector<double> v(n);
    for (std::size_t i = 0; i < n; ++i) v[i] = nuclei[i].voiced;
    Band band;
    int tries = 0;
    while (!make_band(expect, v, window, band)) {
        window *= 0.5;
        if (++tries > 6) return match;  // the table would not fit: lay the text out by its own timing alone
    }
    std::vector<float> skipNuc(n), prefix(n + 1, 0.0f);
    for (std::size_t i = 0; i < n; ++i) {
        skipNuc[i] = 1.5f + 3.0f * std::clamp(nuclei[i].prominence / 12.0f, 0.0f, 1.0f);
        prefix[i + 1] = prefix[i] + skipNuc[i];
    }
    std::vector<float> cost(band.cells, kInf);
    std::vector<std::uint8_t> move(band.cells,
                                   0);  // 1 diagonal (match), 2 skip the nucleus (left), 3 skip the syllable (up)
    auto cell = [&](std::size_t k, std::size_t j) { return band.start[k] + (j - band.lo[k]); };
    auto in_row = [&](std::size_t k, std::size_t j) { return j >= band.lo[k] && j <= band.hi[k]; };
    for (std::size_t k = 0; k <= m; ++k) {
        for (std::size_t j = band.lo[k]; j <= band.hi[k]; ++j) {
            float best = kInf;
            std::uint8_t mv = 0;
            if (k == 0) {
                best = prefix[j];
                mv = 2;
            } else {
                if (j >= 1 && in_row(k - 1, j - 1) && cost[cell(k - 1, j - 1)] < kInf) {
                    const Nucleus& nu = nuclei[j - 1];
                    const double d = (nu.voiced - expect[k - 1]) / kSigma;
                    float c = float(d * d);
                    const int pause =
                        pauseAfter[k - 1];  // a full stop wants a pause after its syllable, a bare word does not
                    if (pause >= 2 && !nu.gapAfter)
                        c += 0.6f;
                    else if (pause == 0 && nu.gapAfter)
                        c += 0.3f;
                    c += cost[cell(k - 1, j - 1)];
                    if (c < best) {
                        best = c;
                        mv = 1;
                    }
                }
                if (in_row(k - 1, j) && cost[cell(k - 1, j)] < kInf) {
                    const float c = cost[cell(k - 1, j)] + kSkipSyllable;
                    if (c < best) {
                        best = c;
                        mv = 3;
                    }
                }
                if (j >= 1 && j - 1 >= band.lo[k] && cost[cell(k, j - 1)] < kInf) {
                    const float c = cost[cell(k, j - 1)] + skipNuc[j - 1];
                    if (c < best) {
                        best = c;
                        mv = 2;
                    }
                }
            }
            cost[cell(k, j)] = best;
            move[cell(k, j)] = mv;
        }
    }
    std::size_t k = m, j = n;
    if (!in_row(k, j) || cost[cell(k, j)] >= kInf) return match;
    while (k > 0 || j > 0) {
        if (!in_row(k, j)) break;
        const std::uint8_t mv = move[cell(k, j)];
        if (mv == 1) {
            match[k - 1] = int(j - 1);
            --k;
            --j;
        } else if (mv == 3) {
            --k;
        } else if (mv == 2 && j > 0) {
            --j;
        } else {
            break;
        }
    }
    return match;
}

bool is_lips(Viseme v) { return v == Viseme::PP || v == Viseme::FF || v == Viseme::sil; }

void add_event(std::vector<CueEvent>& out, double t, Viseme v, float w) {
    CueEvent e;
    e.t = t;
    e.viseme = v;
    e.weight = w;
    e.priority = v == Viseme::aa || v == Viseme::E || v == Viseme::I || v == Viseme::O || v == Viseme::U ? 3
                 : is_lips(v)                                                                            ? 2
                                                                                                         : 1;
    out.push_back(e);
}

// The phonemes of one syllable laid on [start, end] with the nucleus' energy peak at `peak`.
void emit_syllable(const TextSyllable& syl, double start, double peak, double end, std::vector<CueEvent>& out) {
    std::vector<Ph> onset, coda;
    for (const Ph p : syl.onset)
        if (!ph_info(p).silent) onset.push_back(p);
    for (const Ph p : syl.coda)
        if (!ph_info(p).silent) coda.push_back(p);
    const double vowelStart =
        onset.empty() ? start : start + std::min(0.06 * double(onset.size()), 0.6 * std::max(0.0, peak - start));
    const double vowelEnd = std::min(end, std::max(vowelStart + 0.04, peak + 0.4 * std::max(0.0, end - peak)));
    for (std::size_t i = 0; i < onset.size(); ++i) {
        const PhInfo& pi = ph_info(onset[i]);
        add_event(out, start + (vowelStart - start) * double(i) / double(onset.size()), pi.viseme, pi.weight);
    }
    const PhInfo& vi = ph_info(syl.nucleus);
    add_event(out, vowelStart, vi.viseme, vi.weight);
    if (vi.viseme2 != Viseme::sil) add_event(out, vowelStart + 0.55 * (vowelEnd - vowelStart), vi.viseme2, vi.weight2);
    for (std::size_t i = 0; i < coda.size(); ++i) {
        const PhInfo& pi = ph_info(coda[i]);
        const double span = std::max(0.0, end - vowelEnd);
        add_event(out, vowelEnd + span * double(i) / double(coda.size()), pi.viseme, pi.weight);
    }
}

}  // namespace

AlignResult lay_text_on_voice(const TextPlan& plan, const VoiceMap& map, const std::vector<Nucleus>& nuclei) {
    AlignResult result;
    const std::size_t m = plan.syllables.size(), n = nuclei.size();
    if (m == 0 || n == 0 || map.segments.empty() || !(map.total > 0.0)) return result;

    // Where the text puts each syllable in voiced time: in proportion to how long it takes to say.
    std::vector<double> weight(m), expect(m);
    std::vector<int> pauseAfter(m);
    double sum = 0.0;
    for (std::size_t k = 0; k < m; ++k) {
        const TextSyllable& s = plan.syllables[k];
        weight[k] = 1.0 + 0.15 * double(s.onset.size() + s.coda.size());
        pauseAfter[k] = s.pauseAfter;
        sum += weight[k];
    }
    double run = 0.0;
    for (std::size_t k = 0; k < m; ++k) {
        expect[k] = map.total * (run + 0.5 * weight[k]) / sum;
        run += weight[k];
    }
    const double window = std::clamp(0.1 * map.total, 1.5, 20.0);
    const std::vector<int> match = align(expect, pauseAfter, nuclei, window);

    std::size_t matched = 0;
    for (const int j : match) matched += j >= 0 ? 1 : 0;
    if (matched * 2 < std::min(m, n))
        result.warnings.push_back(
            std::format("Only {} of the {} syllables of the text found a syllable of the voice to lie on ({} were "
                        "heard): check that the "
                        "text is what is said and that `language` is right. The rest are spread evenly.",
                        matched, m, n));
    else if (m > n * 3 / 2 + 3 || n > m * 3 / 2 + 3)
        result.warnings.push_back(
            std::format("The text has {} syllables but {} were heard in the voice: the timing between the "
                        "matched ones is interpolated.",
                        m, n));

    // Voiced-time position of every syllable's peak: the nucleus' when it has one, else interpolated between its neighbours.
    std::vector<double> pos(m, 0.0);
    std::vector<std::size_t> anchors;
    for (std::size_t k = 0; k < m; ++k)
        if (match[k] >= 0) {
            pos[k] = nuclei[std::size_t(match[k])].voiced;
            anchors.push_back(k);
        }
    if (anchors.empty()) {
        pos = expect;
    } else {
        const double rate = anchors.size() > 1 && run > 0.0
                                ? (pos[anchors.back()] - pos[anchors.front()]) /
                                      std::max(1e-6, (expect[anchors.back()] - expect[anchors.front()]))
                                : 1.0;
        std::size_t next = 0;  // the first anchor at or after k
        for (std::size_t k = 0; k < m; ++k) {
            while (next < anchors.size() && anchors[next] < k) ++next;
            if (match[k] >= 0) continue;
            if (next == 0)
                pos[k] = pos[anchors.front()] - rate * (expect[anchors.front()] - expect[k]);
            else if (next == anchors.size())
                pos[k] = pos[anchors.back()] + rate * (expect[k] - expect[anchors.back()]);
            else {
                const std::size_t a0 = anchors[next - 1], a1 = anchors[next];
                const double u = (expect[k] - expect[a0]) / std::max(1e-9, expect[a1] - expect[a0]);
                pos[k] = pos[a0] + u * (pos[a1] - pos[a0]);
            }
        }
    }
    for (std::size_t k = 0; k < m; ++k) {
        pos[k] = std::clamp(pos[k], 0.0, map.total);
        if (k > 0) pos[k] = std::max(pos[k], pos[k - 1]);
    }

    std::vector<double> peak(m);
    std::vector<std::size_t> seg(m);
    for (std::size_t k = 0; k < m; ++k) {
        peak[k] = match[k] >= 0 ? nuclei[std::size_t(match[k])].t : map.time_at(pos[k]);
        seg[k] = map.segment_at(peak[k]);
    }
    // The stretch of each syllable: between the valleys of the voice when both neighbours are real peaks, else half way.
    std::vector<double> start(m), end(m);
    for (std::size_t k = 0; k < m; ++k) {
        const VoiceSegment& vs = map.segments[seg[k]];
        start[k] = vs.start;
        end[k] = vs.end;
        if (k > 0 && seg[k - 1] == seg[k]) {
            const bool real = match[k - 1] >= 0 && match[k] >= 0 && match[k - 1] + 1 == match[k];
            start[k] = real ? nuclei[std::size_t(match[k])].a : 0.5 * (peak[k - 1] + peak[k]);
        }
        if (k + 1 < m && seg[k + 1] == seg[k]) {
            const bool real = match[k + 1] >= 0 && match[k] >= 0 && match[k] + 1 == match[k + 1];
            end[k] = real ? nuclei[std::size_t(match[k])].b : 0.5 * (peak[k] + peak[k + 1]);
        }
        start[k] = std::min(start[k], peak[k] - 0.01);
        end[k] = std::max(end[k], peak[k] + 0.01);
        start[k] = std::max(start[k], vs.start);
        end[k] = std::min(end[k], std::max(vs.end, peak[k] + 0.01));
    }
    for (std::size_t k = 0; k < m; ++k) {
        emit_syllable(plan.syllables[k], start[k], peak[k], end[k], result.events);
        if (k + 1 == m || seg[k + 1] != seg[k]) add_event(result.events, end[k], Viseme::sil, 1.0f);
    }
    return result;
}

// --------------------------------------------------------------------------------------------------------------- cues --

void finalize_cues(std::vector<CueEvent>& events, VisemeTrack& track) {
    std::stable_sort(events.begin(), events.end(), [](const CueEvent& a, const CueEvent& b) { return a.t < b.t; });
    const double seconds = track.seconds;
    std::vector<CueEvent> kept;
    kept.push_back({0.0, Viseme::sil, 1.0f, 2});
    for (CueEvent e : events) {
        if (!std::isfinite(e.t)) continue;
        e.t = std::clamp(std::round(e.t * 1000.0) / 1000.0, 0.0, seconds);
        e.weight = std::clamp(std::round(e.weight * 20.0f) / 20.0f, 0.05f, 1.0f);
        CueEvent& prev = kept.back();
        if (e.viseme == prev.viseme) {  // the same shape again: it only keeps the larger opening
            prev.weight = std::max(prev.weight, e.weight);
            continue;
        }
        if (e.t - prev.t < 0.02) {
            if (kept.size() == 1) {  // the voice starts at once: the mouth leaves `sil` a moment after 0
                e.t = std::min(seconds, 0.02);
            } else if (e.priority >= prev.priority) {
                prev = e;  // the new one replaces the one it crowds out (and keeps its own time)
                if (kept.size() >= 2 && kept[kept.size() - 2].viseme == prev.viseme) kept.pop_back();
                continue;
            } else {
                continue;
            }
        }
        if (e.t - prev.t < 0.002) continue;
        kept.push_back(e);
    }
    // Where the voice stops the mouth closes: when the last event is a `sil` that a vowel crowded out (it was within 20 ms), the
    // closing `sil` is kept a moment after the vowel (or at the end of the clip).
    if (!events.empty() && events.back().viseme == Viseme::sil && kept.back().viseme != Viseme::sil) {
        const double t =
            std::min(seconds, std::max(std::clamp(std::round(events.back().t * 1000.0) / 1000.0, 0.0, seconds),
                                       kept.back().t + 0.02));
        if (t - kept.back().t >= 0.002) kept.push_back({t, Viseme::sil, 1.0f, 2});
    }
    track.cues.clear();
    for (const CueEvent& e : kept) {
        if (!track.cues.empty() && e.t - track.cues.back().t < 0.002) continue;  // never closer than 2 ms
        VisemeCue c;
        c.t = e.t;
        c.viseme = e.viseme;
        c.weight = e.viseme == Viseme::sil ? 1.0f : e.weight;
        track.cues.push_back(c);
    }
}

}  // namespace fa::audio_detail
