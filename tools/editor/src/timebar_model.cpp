#include "timebar_model.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdio>
#include <format>
#include <utility>

namespace fa::editor {
namespace {

double clamp_to(double v, double lo, double hi) { return v >= lo ? std::min(v, hi) : lo; }  // NaN: lo

std::uint64_t step_of(const Json& j, const char* key, std::uint64_t fallback) {
    const auto it = j.find(key);
    return it != j.end() && it->is_number_unsigned() ? it->get<std::uint64_t>() : fallback;
}

}  // namespace

TimebarPrefs timebar_clamped(TimebarPrefs prefs) {
    prefs.seconds = clamp_to(prefs.seconds, kTimebarMinSeconds, kTimebarMaxSeconds);
    prefs.memoryMB = clamp_to(prefs.memoryMB, kTimebarMinMB, kTimebarMaxMB);
    return prefs;
}

std::string timebar_prefs_line(const TimebarPrefs& prefs) {
    return std::format("Rewind={},{},{}", prefs.keep ? 1 : 0, prefs.seconds, prefs.memoryMB);
}

bool timebar_read_prefs(const char* line, TimebarPrefs& prefs) {
    int keep = 1;
    double seconds = 0.0, memoryMB = 0.0;
    if (std::sscanf(line, "Rewind=%d,%lf,%lf", &keep, &seconds, &memoryMB) != 3) return false;
    prefs = timebar_clamped({keep != 0, seconds, memoryMB});
    return true;
}

void TimebarModel::reset() { *this = TimebarModel(); }

void TimebarModel::update(const Json& status, double fixedDt) {
    const Json empty = Json::object();
    const auto ringAt = status.find("rewind");
    const Json& ring = ringAt != status.end() && ringAt->is_object() ? *ringAt : empty;
    fixedDt_ = fixedDt > 0.0 ? fixedDt : 1.0 / 60.0;
    const std::uint64_t reloads = step_of(ring, "reloads", 0);
    if (reloads_ && reloads > *reloads_) {
        lost_ = "A script or tool was reloaded: what was kept of the game before is gone.";
        note_ = behind_ ? lost_ + " The game goes on from the moment shown." : lost_;
        edits_.clear();
        editedPast_.reset();
        asked_.reset();
        keptEdits_ = 0;
        told_ = false;
    }
    reloads_ = reloads;
    kept_ = ring.value("enabled", false);
    behind_ = ring.contains("latestStep");
    otherRun_ = ring.value("otherRun", false);
    now_ = step_of(ring, "step", 0);
    latest_ = step_of(ring, "latestStep", now_);
    oldest_ = std::min(step_of(ring, "oldestStep", now_), latest_);
    const std::uint64_t captures = step_of(ring, "captures", 0);

    const std::string refused = ring.value("unavailable", std::string());
    why_.clear();
    if (!kept_) {
        why_ = "The past is not kept: see \"Keep the past while playing\" in the Play menu.";
    } else if (!refused.empty()) {
        why_ = refused;
        why_[0] = static_cast<char>(std::toupper(static_cast<unsigned char>(why_[0])));
    } else if (latest_ <= oldest_) {
        why_ = lost_.empty() ? std::string("Nothing to go back to yet.") : lost_;
    } else {
        lost_.clear();
    }

    constexpr double kMiB = 1024.0 * 1024.0;
    memory_ = std::format("{} captures). Memory: {:.1f} of {:g} MB.", captures,
                          static_cast<double>(step_of(ring, "bytes", 0)) / kMiB, ring.value("memoryMB", 0.0));

    marks_.clear();
    names_.clear();
    const auto shots = status.find("snapshots");
    if (shots == status.end() || !shots->is_array()) return;
    std::uint64_t named = 0;  // bytes, which the ring's limit does not count
    for (const Json& s : *shots) {
        if (!s.is_object()) continue;
        named += step_of(s, "bytes", 0);
        TimebarMark m;
        m.name = s.value("name", std::string());
        m.step = step_of(s, "step", 0);
        m.at = at_step(m.step);
        m.secondsAgo = (static_cast<double>(latest_) - static_cast<double>(m.step)) * fixedDt_;
        m.beforeReach = m.step < oldest_;
        m.otherRun = s.value("otherRun", false);
        names_.push_back(m.name);
        marks_.push_back(std::move(m));
    }
    const double namedMB = static_cast<double>(named) / kMiB;
    if (namedMB >= 0.05) memory_ += std::format(" Moments kept by name: {:.1f} MB more.", namedMB);
}

float TimebarModel::at_step(std::uint64_t step) const {
    if (latest_ <= oldest_) return 1.0f;
    const std::uint64_t s = std::clamp(step, oldest_, latest_);
    return static_cast<float>(static_cast<double>(s - oldest_) / static_cast<double>(latest_ - oldest_));
}

std::uint64_t TimebarModel::step_at(float at) const {
    if (latest_ <= oldest_) return latest_;
    const double f = clamp_to(at, 0.0, 1.0);
    return oldest_ + static_cast<std::uint64_t>(std::llround(f * static_cast<double>(latest_ - oldest_)));
}

std::string TimebarModel::when(std::uint64_t step) const {
    if (otherRun_ && step == now_) return "another run";
    if (step == latest_) return behind_ && step == now_ ? "kept" : "now";
    const bool before = step < latest_;
    const double s = static_cast<double>(before ? latest_ - step : step - latest_) * fixedDt_;
    // Under a second two decimals, or one step back would read as none.
    return s < 1.0 ? std::format("{}{:.2f} s", before ? "-" : "+", s)
                   : std::format("{}{:.1f} s", before ? "-" : "+", s);
}

std::string TimebarModel::reach_text() const {
    return std::format("Reaches {:.1f} s back ({} steps, {}", reach_seconds(), latest_ - oldest_, memory_);
}

std::string TimebarModel::free_name() const {
    for (std::size_t n = 1;; ++n) {
        std::string name = std::format("moment {}", n);
        if (std::find(names_.begin(), names_.end(), name) == names_.end()) return name;
    }
}

void TimebarModel::ask_step(std::uint64_t step) {
    const std::uint64_t target = std::clamp(step, oldest_, std::max(oldest_, latest_));
    if (target == now_ && !behind_)
        asked_.reset();
    else
        asked_ = TimebarRequest{false, target, {}};
}

void TimebarModel::ask_mark(const std::string& name) { asked_ = TimebarRequest{true, 0, name}; }

bool TimebarModel::ask_step_back() {
    if (otherRun_ && !asked_) return false;
    const std::uint64_t from = asked_ && !asked_->byName ? asked_->step : now_;
    if (from <= oldest_) return false;
    ask_step(from - 1);
    return true;
}

std::optional<TimebarRequest> TimebarModel::take() {
    std::optional<TimebarRequest> out = std::move(asked_);
    asked_.reset();
    return out;
}

void TimebarModel::edited() {
    if (looking_back())
        editedPast_ = now_;
    else
        edits_.push_back(now_);
}

void TimebarModel::kept_moment() {
    if (!behind_) keptEdits_ = edits_.size();
}

void TimebarModel::resumed() {
    asked_.reset();
    if (!looking_back()) return;
    std::erase_if(edits_, [this](std::uint64_t s) { return otherRun_ || s > now_; });
    if (editedPast_ == now_) edits_.push_back(now_);
    editedPast_.reset();
    keptEdits_ = edits_.size();
    told_ = false;
    behind_ = otherRun_ = false;
    latest_ = now_;  // what came after it is gone
}

std::string TimebarModel::take_note() { return std::exchange(note_, {}); }

std::string TimebarModel::jumped() {
    if (editedPast_ && (*editedPast_ != now_ || !looking_back())) {
        editedPast_.reset();
        return "The edits made while looking back were dropped: only Play from that moment keeps them.";
    }
    if (!looking_back()) {
        told_ = false;
        return "";
    }
    bool missing = false;  // an edit of the newest moment that this picture does not have
    for (std::size_t i = 0; i < edits_.size(); ++i)
        missing = missing || edits_[i] > now_ || (edits_[i] == now_ && now_ == latest_ && i >= keptEdits_);
    if (told_ || !missing) return "";
    told_ = true;
    return "Edits made after this moment are not in this picture: Play from here drops them; the newest moment still "
           "has them.";
}

}  // namespace fa::editor
