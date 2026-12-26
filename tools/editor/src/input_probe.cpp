#include "input_probe.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <ctime>

#include <sokol_app.h>

#include "fa/toolui/tree.h"

namespace fa::editor {

namespace {

constexpr const char* kNames[] = {"pointerOverPanel", "splitterDrag", "tabMove", "hierarchyScroll"};
constexpr int kEvents = 240;  // of the pointer, splitter and wheel scenarios
constexpr int kDrags = 8, kDragSteps = 30;
constexpr int kGap = 20;  // events between two scenarios that are not measured: what the last one left settles

double wall_ms() {
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// Processor time of this thread; < 0 where there is no fine clock for it (Windows counts it in 15.6 ms steps).
double cpu_ms() {
#ifdef CLOCK_THREAD_CPUTIME_ID
    timespec t{};
    if (clock_gettime(CLOCK_THREAD_CPUTIME_ID, &t) == 0) return double(t.tv_sec) * 1000.0 + double(t.tv_nsec) / 1.0e6;
#endif
    return -1.0;
}

// 0 -> 1 -> 0 as `t` goes from 0 to 2, and again.
float back_and_forth(float t) {
    const float u = std::fmod(t, 2.0f);
    return u <= 1.0f ? u : 2.0f - u;
}

Vec2 centre(const toolui::Node& n) {
    return {n.rect.x + n.rect.w * 0.5f, n.rect.y + n.rect.h * 0.5f};
}

Json stats(std::vector<double> v) {
    if (v.empty()) return Json();
    std::sort(v.begin(), v.end());
    const auto rounded = [](double x) { return std::round(x * 1000.0) / 1000.0; };
    const std::size_t p99 = std::min(v.size() - 1, std::size_t(std::ceil(double(v.size()) * 0.99)) - 1);
    return Json::object(
        {{"median", rounded(v[v.size() / 2])}, {"p99", rounded(v[p99])}, {"worst", rounded(v.back())}});
}

}  // namespace

std::unique_ptr<InputProbe> InputProbe::from_env() {
    const char* after = std::getenv("FA_EDITOR_PROBE_INPUT");
    if (!after || !*after) return nullptr;
    return std::make_unique<InputProbe>(std::clamp(std::atof(after), 0.0, 3600.0));
}

InputProbe::InputProbe(double startAfter) : startAfter_(startAfter), started_(wall_ms()) {}

void InputProbe::frame_begins() {
    waitMs_ = 0.0;
    frameWall_ = wall_ms();
    frameCpu_ = cpu_ms();
}

void InputProbe::frame_ends() {
    if (!pending_) return;
    pending_ = false;
    Samples& s = samples_[scenario_];
    s.wall.push_back(eventWall_ + std::max(wall_ms() - frameWall_ - waitMs_, 0.0));
    if (frameCpu_ >= 0.0) s.cpu.push_back(eventCpu_ + (cpu_ms() - frameCpu_));
}

void InputProbe::event_begins() {
    mark_ = wall_ms();
    markCpu_ = cpu_ms();
}

void InputProbe::event_ends() {
    eventWall_ = wall_ms() - mark_;
    eventCpu_ = markCpu_ >= 0.0 ? cpu_ms() - markCpu_ : 0.0;
    pending_ = sampled_;
}

bool InputProbe::next(const toolui::Ui& ui, sapp_event& out) {
    // The deadline that woke the editor for it is on another clock: a tenth of a second of slack.
    if (done_ || wall_ms() - started_ < startAfter_ * 1000.0 - 100.0) return false;
    out = {};
    out.mouse_button = SAPP_MOUSEBUTTON_INVALID;
    sampled_ = false;
    while (scenario_ < kScenarios) {
        if (gap_ > 0) {
            --gap_;
            out.type = SAPP_EVENTTYPE_MOUSE_MOVE;
            break;
        }
        if (make(ui, out)) {
            sampled_ = true;
            ++step_;
            break;
        }
        end_scenario();
    }
    if (scenario_ >= kScenarios) {
        done_ = true;
        return false;
    }
    out.mouse_x = pointer_.x;
    out.mouse_y = pointer_.y;
    return true;
}

void InputProbe::end_scenario() {
    ++scenario_;
    step_ = 0;
    gap_ = kGap;
}

// The event `step_` of the scenario, with pointer_ where it happens; false: the scenario is over (or cannot run).
bool InputProbe::make(const toolui::Ui& ui, sapp_event& out) {
    Samples& s = samples_[scenario_];
    const toolui::Node* hierarchy = ui.find("editor/dock/panel/hierarchy");
    const auto missing = [&](const char* what) {
        s.skipped = std::string("no ") + what + " on screen";
        return false;
    };
    if (scenario_ == 0) {
        if (step_ >= kEvents) return false;
        if (!hierarchy) return missing("Hierarchy");
        const toolui::Node& n = *hierarchy;
        pointer_ = {n.rect.x + 8.0f + (n.rect.w - 16.0f) * back_and_forth(float(step_) * 0.037f),
                    n.rect.y + 8.0f + (n.rect.h - 16.0f) * back_and_forth(float(step_) * 0.011f)};
        out.type = SAPP_EVENTTYPE_MOUSE_MOVE;
        return true;
    }
    if (scenario_ == 1) {
        if (step_ > kEvents + 1) return false;
        if (step_ == 0) {
            // The tallest upright splitter: the one between the view and a side column.
            const toolui::Node* found = nullptr;
            for (const toolui::Node& n : ui.nodes())
                if (n.kind == "splitterHandle" && n.rect.h > n.rect.w &&
                    (!found || n.rect.h > found->rect.h))
                    found = &n;
            if (!found) return missing("splitter");
            from_ = centre(*found);
            pointer_ = from_;
            out.type = SAPP_EVENTTYPE_MOUSE_DOWN;
            out.mouse_button = SAPP_MOUSEBUTTON_LEFT;
            return true;
        }
        if (step_ == kEvents + 1) {
            out.type = SAPP_EVENTTYPE_MOUSE_UP;
            out.mouse_button = SAPP_MOUSEBUTTON_LEFT;
            return true;
        }
        pointer_ = {from_.x + 150.0f * (back_and_forth(float(step_) / 60.0f + 0.5f) - 0.5f), from_.y};
        out.type = SAPP_EVENTTYPE_MOUSE_MOVE;
        return true;
    }
    if (scenario_ == 2) {
        const int drag = step_ / kDragSteps, at = step_ % kDragSteps;
        if (drag >= kDrags) return false;
        if (at == 0) {
            // Into the Hierarchy's group (the middle of its body), then out again, to the bottom of the column: the
            // Inspector's group is made and dropped every time.
            const toolui::Node* tab = ui.find("editor/dock/tab/inspector");
            const toolui::Node* inspector = ui.find("editor/dock/panel/inspector");
            if (!tab || (drag == 0 && (!hierarchy || !inspector))) return missing("Inspector tab and Hierarchy");
            if (drag == 0) {
                into_ = centre(*hierarchy);
                below_ = {centre(*inspector).x, inspector->rect.y + inspector->rect.h - 12.0f};
            }
            from_ = centre(*tab);
            to_ = drag % 2 == 0 ? into_ : below_;
            pointer_ = from_;
            out.type = SAPP_EVENTTYPE_MOUSE_DOWN;
            out.mouse_button = SAPP_MOUSEBUTTON_LEFT;
            return true;
        }
        if (at == kDragSteps - 1) {
            pointer_ = to_;
            out.type = SAPP_EVENTTYPE_MOUSE_UP;
            out.mouse_button = SAPP_MOUSEBUTTON_LEFT;
            return true;
        }
        const float t = std::min(float(at) / 20.0f, 1.0f);
        const float jiggle = at > 20 ? float(at % 2) * 6.0f : 0.0f;
        pointer_ = {from_.x + (to_.x - from_.x) * t + jiggle, from_.y + (to_.y - from_.y) * t};
        out.type = SAPP_EVENTTYPE_MOUSE_MOVE;
        return true;
    }
    if (step_ >= kEvents) return false;
    if (!hierarchy) return missing("Hierarchy");
    pointer_ = centre(*hierarchy);
    out.type = SAPP_EVENTTYPE_MOUSE_SCROLL;
    out.scroll_y = (step_ / 60) % 2 == 0 ? -1.0f : 1.0f;
    return true;
}

bool InputProbe::take_finished() {
    if (!done_ || told_) return false;
    told_ = true;
    return true;
}

Json InputProbe::results() const {
    Json scenarios = Json::object();
    for (int i = 0; i < kScenarios; ++i) {
        const Samples& s = samples_[i];
        if (!s.skipped.empty())
            scenarios[kNames[i]] = Json::object({{"skipped", s.skipped}});
        else
            scenarios[kNames[i]] =
                Json::object({{"events", s.wall.size()}, {"wallMs", stats(s.wall)}, {"cpuMs", stats(s.cpu)}});
    }
    return Json::object({{"done", done_}, {"scenarios", std::move(scenarios)}});
}

}  // namespace fa::editor
