#include "perf_model.h"

#include <algorithm>

namespace fa::editor {

PerfSample& PerfHistory::push() {
    if (size_ < kPerfHistory)
        ++size_;
    else
        head_ = (head_ + 1) % kPerfHistory;
    PerfSample& s = ring_[(head_ + size_ - 1) % kPerfHistory];
    s = PerfSample{};
    return s;
}

std::size_t PerfHistory::worst() const {
    std::size_t at_ = 0;
    for (std::size_t i = 1; i < size_; ++i)
        if (at(i).totalMs >= at(at_).totalMs) at_ = i;
    return at_;
}

PerfCut perf_cut(const PerfHistory& history, const std::vector<PerfScriptName>& names, std::size_t first,
                 std::size_t last) {
    PerfCut cut;
    if (history.size() == 0) return cut;
    last = std::min(last, history.size() - 1);
    first = std::min(first, last);
    cut.first = history.at(first).number;
    cut.last = history.at(last).number;
    cut.frames = last - first + 1;
    std::vector<double> script(names.size(), 0.0);
    for (std::size_t i = first; i <= last; ++i) {
        const PerfSample& s = history.at(i);
        cut.totalMs += s.totalMs;
        cut.worstMs = std::max(cut.worstMs, double(s.totalMs));
        cut.editorMs += s.editorMs;
        for (std::size_t k = 0; k < cut.systemMs.size(); ++k) cut.systemMs[k] += s.systemMs[k];
        for (const PerfScript& p : s.scripts)
            if (p.script < script.size()) script[p.script] += p.ms;
    }
    const double n = double(cut.frames);
    cut.totalMs /= n;
    cut.editorMs /= n;
    for (double& ms : cut.systemMs) ms /= n;
    for (std::size_t i = 0; i < script.size(); ++i)
        if (script[i] > 0.0) cut.scripts.push_back({names[i].className, names[i].path, script[i] / n});
    std::stable_sort(cut.scripts.begin(), cut.scripts.end(),
                     [](const PerfCut::Script& x, const PerfCut::Script& y) { return x.ms > y.ms; });
    return cut;
}

std::uint16_t ProfilerView::script_index(const ProfClassSample& sample) {
    for (std::size_t i = 0; i < scripts.size(); ++i)
        if (scripts[i].className == sample.className && scripts[i].path == sample.path)
            return static_cast<std::uint16_t>(i);
    if (scripts.size() >= kPerfMaxScripts) return kPerfNoScript;
    scripts.push_back({sample.className, sample.path});
    return static_cast<std::uint16_t>(scripts.size() - 1);
}

void ProfilerView::add_frame(const ProfFrame& f) {
    const double a = frames == 0 ? 1.0 : kSmooth;
    ++frames;
    smoothFrameMs += (f.totalMs - smoothFrameMs) * a;
    if (f.latencyMs >= 0) {
        latencyMs = haveLatency ? latencyMs + (f.latencyMs - latencyMs) * a : f.latencyMs;
        haveLatency = true;
    }
    for (const ProfBudgetSample& b : f.overBudget)
        if (b.name == "scripts") {
            ++framesOverScriptBudget;
            worstOverScriptBudgetMs = std::max(worstOverScriptBudgetMs, b.ms);
            scriptBudgetMs = b.limitMs;
        }
    for (std::size_t i = 0; i < systemMs.size(); ++i) systemMs[i] += (f.systemMs[i] - systemMs[i]) * a;

    PerfSample& kept = history.push();
    kept.number = frames;
    kept.totalMs = static_cast<float>(f.totalMs);
    kept.editorMs = static_cast<float>(lastEditorMs);  // this turn's is written over it once it is known (add_editor)
    for (std::size_t i = 0; i < kept.systemMs.size(); ++i) kept.systemMs[i] = static_cast<float>(f.systemMs[i]);

    // A class that did not run this frame decays towards 0 and disappears when it is negligible.
    for (Row& r : rows) {
        r.ms *= 1.0 - a;
        r.calls *= 1.0 - a;
    }
    for (const ProfClassSample& c : f.classes) {
        auto it = std::find_if(rows.begin(), rows.end(),
                               [&](const Row& r) { return r.className == c.className && r.path == c.path; });
        if (it == rows.end()) {
            rows.push_back(Row{c.className, c.path, 0, 0});
            it = rows.end() - 1;
        }
        it->ms += c.ms * a;
        it->calls += double(c.calls) * a;
        // The frame keeps its slowest: each one takes the place of the fastest kept when it is slower.
        const float ms = static_cast<float>(c.ms);
        auto slot = std::min_element(kept.scripts.begin(), kept.scripts.end(),
                                     [](const PerfScript& x, const PerfScript& y) { return x.ms < y.ms; });
        if (ms > slot->ms) {
            if (const std::uint16_t index = script_index(c); index != kPerfNoScript) *slot = {index, ms};
        }
    }
    std::sort(kept.scripts.begin(), kept.scripts.end(),
              [](const PerfScript& x, const PerfScript& y) { return x.ms > y.ms; });
    rows.erase(std::remove_if(rows.begin(), rows.end(), [](const Row& r) { return r.ms < 1e-4 && r.calls < 0.01; }),
               rows.end());
    std::sort(rows.begin(), rows.end(),
              [](const Row& x, const Row& y) { return x.ms != y.ms ? x.ms > y.ms : x.className < y.className; });

    // Threads: the frame's lanes in its order, carrying each one's smoothed numbers; lanes it no longer has fade out.
    // In place: a frame with the threads and jobs of the one before moves and asks for nothing.
    auto decay = [&](LaneRow& l) {
        l.jobMs *= 1.0 - a;
        l.jobs *= 1.0 - a;
        for (JobRow& j : l.top) {
            j.ms *= 1.0 - a;
            j.count *= 1.0 - a;
        }
    };
    std::size_t placed = 0;
    for (const ProfLane& fl : f.lanes) {
        std::size_t at_ = placed;
        while (at_ < lanes.size() && lanes[at_].name != fl.name) ++at_;
        if (at_ == lanes.size()) lanes.push_back(LaneRow{fl.name, 0, 0, {}});
        if (at_ != placed)
            std::rotate(lanes.begin() + std::ptrdiff_t(placed), lanes.begin() + std::ptrdiff_t(at_),
                        lanes.begin() + std::ptrdiff_t(at_) + 1);
        LaneRow& l = lanes[placed++];
        decay(l);
        l.jobMs += fl.jobMs * a;
        l.jobs += double(fl.jobs) * a;
        for (const ProfJobSample& js : fl.samples) {
            auto it = std::find_if(l.top.begin(), l.top.end(), [&](const JobRow& j) { return j.name == js.name; });
            if (it == l.top.end()) {
                l.top.push_back(JobRow{js.name, 0, 0});
                it = l.top.end() - 1;
            }
            it->ms += js.ms * a;
            it->count += double(js.count) * a;
        }
    }
    // Lanes the frame did not have ("other", workers of a pool that shrank).
    for (std::size_t i = placed; i < lanes.size(); ++i) decay(lanes[i]);
    lanes.erase(std::remove_if(lanes.begin() + std::ptrdiff_t(placed), lanes.end(),
                               [](const LaneRow& l) { return l.jobMs < 1e-4 && l.jobs < 0.01; }),
                lanes.end());
    for (LaneRow& l : lanes) {
        l.top.erase(
            std::remove_if(l.top.begin(), l.top.end(), [](const JobRow& j) { return j.ms < 1e-4 && j.count < 0.01; }),
            l.top.end());
        std::sort(l.top.begin(), l.top.end(),
                  [](const JobRow& x, const JobRow& y) { return x.ms != y.ms ? x.ms > y.ms : x.name < y.name; });
    }
}

void ProfilerView::add_gpu_ms(double ms) {
    gpuMs = haveGpu ? gpuMs + (ms - gpuMs) * kSmooth : ms;
    haveGpu = true;
}

void ProfilerView::add_editor(double interfaceMs, double panel, bool sampled) {
    editorMs = editorMs < 0 ? interfaceMs : editorMs + (interfaceMs - editorMs) * kSmooth;
    panelMs = panelMs < 0 ? panel : panelMs + (panel - panelMs) * kSmooth;
    lastEditorMs = interfaceMs;
    if (!sampled) return;
    if (PerfSample* s = history.newest()) s->editorMs = static_cast<float>(interfaceMs);
}

}  // namespace fa::editor
