#include "fa/runtime/internal/rewind.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/replication.h"

namespace fa {

namespace {
// What a recorded frame costs besides its EngineSnapshot: the input of the frame, with its bindings.
constexpr std::size_t kFrameBytes = sizeof(Input) + 4096;

double round4(double v) { return std::round(v * 1e4) / 1e4; }

Json describe(const EngineSnapshot& s) {
    return Json::object({{"step", s.step()}, {"time", round4(s.time())}, {"bytes", s.bytes()}});
}

// Sets Impl::resimulating: what a step already did towards the outside is not done twice (docs/REWIND.md).
struct Resimulation {
    Engine::Impl& I;
    LogMute quiet;
    explicit Resimulation(Engine::Impl& impl) : I(impl) {
        I.resimulating = true;
        I.audio.set_replaying(true);
        I.self->speech().set_replaying(true);
    }
    ~Resimulation() {
        I.self->speech().set_replaying(false);
        I.audio.set_replaying(false);
        I.input.stop_all_rumble();
        I.resimulating = false;
    }
};
}  // namespace

const ProjectSettings::RewindSettings& PlayRewind::settings() const {
    return I.project.rewind.seconds > 0.0 || !host_ ? I.project.rewind : *host_;
}

bool PlayRewind::on() const { return settings().seconds > 0.0; }

bool PlayRewind::seen() const {
    if (I.project.rewind.seconds > 0.0) return true;
    // Inside a frame or a script it is the game that asks, and it must find what an exported game finds.
    return on() && !I.inFrame && !ScriptSnapshotAccess::running(I.scripts);
}

void PlayRewind::set_host(const std::optional<ProjectSettings::RewindSettings>& settings) {
    check_stale();  // a host says it between frames, paused or not: a reload made while paused is seen here
    // A host may say it every frame: the same again must not bring the "ring is full" line back.
    const bool same = host_.has_value() == settings.has_value() &&
                      (!settings || (host_->present == settings->present && host_->seconds == settings->seconds &&
                                     host_->every == settings->every && host_->memoryMB == settings->memoryMB));
    if (same) return;
    // Turned off while an earlier step is looked at: first back to the newest moment, which would go with the ring.
    const bool off = I.project.rewind.seconds <= 0.0 && (!settings || settings->seconds <= 0.0);
    if (present_ && off) {
        if (Result<Json> back = to_present(); !back)
            FA_WARN("rewind", "the newest moment could not be restored before the past was dropped: {}",
                    back.error().message);
    }
    host_ = settings;
    warnedBudget_ = false;
    if (!on()) {
        drop_ring();
        unavailable_.clear();
    }
}

Result<void> PlayRewind::alone() const {
    const std::string why = net::rewind_refusal(*I.self);
    if (why.empty()) return {};
    return Error{"cannot take the game back: " + why, "net.info says what session is running"};
}

void PlayRewind::check_stale() {
    if (I.resimulating || restoring_) return;
    if (scene_ != I.sceneSerial) {
        scene_ = I.sceneSerial;
        drop_ring();
        named_.clear();  // none of them could be restored in this scene
        unavailable_.clear();
        return;
    }
    // Nor after a hot reload: ScriptSnapshotAccess::can_restore refuses everything captured from the old code.
    const auto old = [this](const EngineSnapshot& s) {
        return !ScriptSnapshotAccess::same_code(I.scripts, snapshot_scripts(s));
    };
    const bool looking = present_ && old(*present_);
    bool lost = looking;
    if (looking || (!keys_.empty() && old(*keys_.front().snapshot))) {
        drop_ring();  // (the game goes on from the step looked at, if one was)
        lost = true;
    }
    lost = std::erase_if(named_, [&](const auto& m) { return old(*m.second.snapshot); }) > 0 || lost;
    if (!lost) return;
    ++reloads_;
    FA_INFO("rewind", "scripts or tools were reloaded: the past kept from the old code was dropped{}",
            looking ? "; the game goes on from the moment shown" : "");
}

bool PlayRewind::on_line(const Line& line, std::uint64_t step) const {
    const std::uint64_t own = line.back().id;
    for (const Segment& s : line_)
        if (s.id == own) return step <= s.end;
    return false;
}

void PlayRewind::branch(std::uint64_t step) {
    if (named_.empty()) {  // nothing to tell apart
        line_ = {Segment{++lines_}};
        return;
    }
    while (line_.size() > 1 && line_[line_.size() - 2].end >= step) line_.pop_back();
    line_.back().end = step;
    line_.push_back(Segment{++lines_});
}

void PlayRewind::drop_ring() {
    if (!keys_.empty()) spareSnapshot_ = std::move(keys_.back().snapshot);
    keys_.clear();
    frames_.clear();
    firstFrame_ = 0;
    captureDue_ = false;
    present_.reset();
}

void PlayRewind::cut(std::size_t frames, int lastSteps, std::size_t keys) {
    frames_.resize(frames);  // the frames that are still this game's past
    if (lastSteps >= 0 && !frames_.empty()) {
        // The step asked for is inside this frame: what stays of it in the game's past is the steps run.
        frames_.back()->steps = lastSteps;
        frames_.back()->partial = true;
    }
    keys_.resize(keys);
    captureDue_ = true;
}

void PlayRewind::commit() {
    if (!present_) return;
    spareSnapshot_ = std::move(present_);
    if (viewKeys_ == 0) line_ = viewLine_;  // a named moment was looked at: the game goes on in its run of events
    branch(I.fixedStep);
    cut(viewFrames_, viewSteps_, viewKeys_);
}

void PlayRewind::broken() {
    if (restoring_) return;
    drop_ring();
    branch(I.fixedStep);
}

void PlayRewind::frame_starts() {
    if (!on() || I.resimulating) return;
    check_stale();
    if (Result<void> ok = alone(); !ok) {  // and what was kept is not reached over a session
        drop_ring();
        unavailable_ = ok.error().message;
        return;
    }
    commit();  // the game runs: from the step looked at, if one was
    const auto every = static_cast<std::uint64_t>(settings().every);
    const bool edited = !keys_.empty() && I.world.revision() != revision_;
    captureDue_ = captureDue_ || edited;
    if (!captureDue_ && !keys_.empty() && I.fixedStep < keys_.back().snapshot->step() + every) return;

    const std::uint64_t next = firstFrame_ + frames_.size();
    std::unique_ptr<EngineSnapshot> shot = spare_snapshot();
    if (Result<void> ok = I.self->capture(*shot); !ok) {
        unavailable_ = ok.error().message;  // tried again next frame
        spareSnapshot_ = std::move(shot);
        return;
    }
    unavailable_.clear();
    captureDue_ = false;
    if (!keys_.empty() && keys_.back().frame == next) {  // two captures with no frame between them: the later one
        std::swap(keys_.back().snapshot, shot);
        spareSnapshot_ = std::move(shot);
    } else {
        keys_.push_back({std::move(shot), next});
    }
    revision_ = I.world.revision();
}

std::unique_ptr<EngineSnapshot> PlayRewind::spare_snapshot() {
    return spareSnapshot_ ? std::move(spareSnapshot_) : std::make_unique<EngineSnapshot>();
}

void PlayRewind::frame_input(double dt, int fixedSteps, bool bareStep) {
    if (!on() || I.resimulating || keys_.empty()) return;
    std::unique_ptr<Frame> f = spareFrame_ ? std::move(spareFrame_) : std::make_unique<Frame>();
    f->input = I.input;
    f->dt = dt;
    f->interpAlpha = I.interpAlpha;
    f->steps = fixedSteps;
    f->bare = bareStep;
    f->partial = false;
    frames_.push_back(std::move(f));
}

std::size_t PlayRewind::ring_bytes() const {
    std::size_t n = frames_.size() * kFrameBytes;
    for (const Key& k : keys_) n += k.snapshot->bytes();
    return n;
}

void PlayRewind::drop_oldest() {
    spareSnapshot_ = std::move(keys_.front().snapshot);
    keys_.pop_front();
    while (firstFrame_ < keys_.front().frame && !frames_.empty()) {
        spareFrame_ = std::move(frames_.front());
        frames_.pop_front();
        ++firstFrame_;
    }
}

void PlayRewind::forget_record() {
    const EngineSnapshot* oldest = keys_.empty() ? nullptr : keys_.front().snapshot.get();
    for (const auto& [name, m] : named_)
        if (!oldest || m.snapshot->step() < oldest->step()) oldest = m.snapshot.get();
    if (oldest) ScriptSnapshotAccess::forget_before(I.scripts, snapshot_scripts(*oldest));
}

void PlayRewind::frame_ran() {
    if (I.resimulating) return;
    check_stale();
    if (on() && keys_.size() > 1) {
        const auto window = static_cast<std::uint64_t>(std::llround(settings().seconds / I.fixedDt));
        const std::uint64_t cutoff = I.fixedStep > window ? I.fixedStep - window : 0;
        const auto budget = static_cast<std::size_t>(settings().memoryMB * 1024.0 * 1024.0);
        bool dropped = false;
        while (keys_.size() > 1) {
            const bool old = keys_[1].snapshot->step() <= cutoff;
            const bool full = !old && ring_bytes() > budget;
            if (!old && !full) break;
            if (full && !warnedBudget_) {
                warnedBudget_ = true;
                if (I.project.rewind.seconds > 0.0)
                    FA_WARN("rewind", "the ring is full before runtime.rewind.seconds: it reaches back less. Raise "
                                      "runtime.rewind.memoryMB or \"every\".");
                else  // the host's choice, not something wrong with the game
                    FA_INFO("rewind",
                            "the kept past is full before its seconds: it reaches back less. Its memory limit "
                            "is a setting of the host (the editor's time bar).");
            }
            drop_oldest();
            dropped = true;
        }
        if (dropped) forget_record();
    }
    revision_ = I.world.revision();

    std::vector<Request> asked;
    asked.swap(requests_);
    if (!asked.empty() && ScriptSnapshotAccess::running(I.scripts)) {
        // The frame was stepped by a script (a test's game.step): its stack is what a restore would replace.
        FA_ERROR(
            "rewind",
            "cannot capture or restore the game while a script is stepping it (game.step in a factoria test): drive "
            "the game from outside with the play.snapshot and play.restore commands");
        return;
    }
    for (const Request& r : asked) {
        Result<Json> done = r.ask == Ask::Snapshot  ? snapshot(r.name)
                            : r.ask == Ask::Restore ? restore_named(r.name, r.keepLater)
                            : r.ask == Ask::Step    ? to_step(static_cast<std::uint64_t>(r.value), r.keepLater)
                                                    : rewind(r.value, r.keepLater);
        if (!done) FA_ERROR("rewind", "{} ({})", done.error().message, done.error().hint);
    }
}

bool PlayRewind::later(Ask ask, const std::string& name, double value, bool keepLater) {
    if (!I.inFrame && !ScriptSnapshotAccess::running(I.scripts)) return false;
    // In a replayed frame the request is the one of the first time, which was carried out then.
    if (I.resimulating) return true;
    const bool back = ask != Ask::Snapshot;
    std::erase_if(requests_, [&](const Request& r) {
        return back ? r.ask != Ask::Snapshot : (r.ask == Ask::Snapshot && r.name == name);
    });
    if (requests_.size() < kMaxNamed) requests_.push_back({ask, name, value, keepLater});
    return true;
}

Result<Json> PlayRewind::snapshot(const std::string& name) {
    if (name.empty() || name.size() > kMaxNameLength)
        return Error{std::format("a snapshot name is 1 to {} characters", kMaxNameLength),
                     "e.g. play.snapshot {\"name\": \"before_jump\"}"};
    if (Result<void> ok = alone(); !ok) return ok.error();
    if (later(Ask::Snapshot, name, 0.0)) return Json::object({{"name", name}, {"pending", true}});
    check_stale();
    const auto at = named_.find(name);
    if (at == named_.end() && named_.size() >= kMaxNamed)
        return Error{std::format("there are already {} snapshots", kMaxNamed),
                     "drop one with play.forget {\"name\": ...} or all with play.forget {\"all\": true}"};
    // Into a spare image: a refused capture leaves the snapshot of that name as it was.
    std::unique_ptr<EngineSnapshot> shot = spare_snapshot();
    if (Result<void> ok = I.self->capture(*shot); !ok) {
        spareSnapshot_ = std::move(shot);
        return ok.error();
    }

    Json result = describe(*shot);
    result["name"] = name;
    Json issues = Json::array();
    for (const ScriptSnapshotIssue& i : ScriptSnapshotAccess::issues(I.scripts)) {
        Json j = Json::object({{"what", i.what}, {"fix", i.fix}});
        if (!i.file.empty()) {
            j["file"] = i.file;
            j["line"] = i.line;
        }
        issues.push_back(std::move(j));
    }
    result["issues"] = std::move(issues);
    const Line line = present_ && viewKeys_ == 0 ? viewLine_ : line_;  // of what is on screen
    if (at == named_.end()) {
        named_.emplace(name, Moment{std::move(shot), line});
    } else {
        std::swap(at->second.snapshot, shot);
        at->second.line = line;
        spareSnapshot_ = std::move(shot);
    }
    return result;
}

Result<Json> PlayRewind::restore(const std::string& name, bool keepLater) {
    check_stale();
    // (a script may ask for both in one frame; a replayed frame asks what it asked the first time)
    const bool asked = std::any_of(requests_.begin(), requests_.end(),
                                   [&](const Request& r) { return r.ask == Ask::Snapshot && r.name == name; });
    if (!I.resimulating && !asked && !named_.count(name)) {
        std::vector<std::string> names;
        for (const auto& [n, m] : named_) names.push_back(n);
        return Error{"there is no snapshot named '" + name + "'",
                     names.empty() ? std::string("take one with play.snapshot {\"name\": \"") + name +
                                         "\"} (a scene change or a reload of scripts drops them)"
                                   : did_you_mean(name, names) + " play.snapshots lists them."};
    }
    if (Result<void> ok = alone(); !ok) return ok.error();
    if (later(Ask::Restore, name, 0.0, keepLater)) return Json::object({{"name", name}, {"pending", true}});
    return restore_named(name, keepLater);
}

Result<Json> PlayRewind::restore_named(const std::string& name, bool keepLater) {
    check_stale();
    if (Result<void> ok = alone(); !ok) return ok.error();  // (one may have started in the frame that asked)
    const auto at = named_.find(name);
    if (at == named_.end()) return Error{"there is no snapshot named '" + name + "'", "play.snapshots lists them"};
    // keepLater: the game as it is and its ring stay while the snapshot is looked at, as after a restore to a step.
    const bool keepNow = keepLater && on() && !present_;
    if (keepNow) {
        std::unique_ptr<EngineSnapshot> shot = spare_snapshot();
        if (Result<void> ok = I.self->capture(*shot); !ok) {
            spareSnapshot_ = std::move(shot);
            return ok.error();
        }
        present_ = std::move(shot);
    }
    const Json kept = ScriptSnapshotAccess::kept_state(I.scripts);
    restoring_ = true;
    RestoreOptions options;
    options.devices = false;
    const Result<void> ok = I.self->restore(*at->second.snapshot, options);
    restoring_ = false;
    if (!ok) {
        if (keepNow) spareSnapshot_ = std::move(present_);
        return ok.error();
    }
    if (keepLater && present_) {
        // What the ring holds did not lead here: going on from this moment keeps none of it.
        viewFrames_ = 0;
        viewSteps_ = -1;
        viewKeys_ = 0;
        viewLine_ = at->second.line;
    } else {
        drop_ring();  // what it held led to a game that is not this one
        line_ = at->second.line;
        branch(I.fixedStep);
    }
    Json result = describe(*at->second.snapshot);
    result.erase("bytes");
    result["name"] = name;
    return went_back(kept, std::move(result));
}

Json PlayRewind::went_back(const Json& kept, Json result) {
    ScriptSnapshotAccess::apply_kept_state(I.scripts, kept);
    I.world.events().game.push_back(GameEvent{"app.restored", result, kNullEntity});
    revision_ = I.world.revision();
    return result;
}

void PlayRewind::replay(const Frame& f) {
    I.input = f.input;
    I.interpAlpha = f.interpAlpha;
    const jobs::OwnerScope jobScope(&I.jobOwner);
    if (f.bare) {
        I.inFrame = true;
        I.simulate_step();
        I.world.flush();
        I.inFrame = false;
    } else if (!f.partial) {
        I.run_frame(f.dt, f.steps);
    } else {
        I.frame_begin(f.dt, false, f.steps);
        for (int i = 0; i < f.steps; ++i) I.simulate_step();
        I.world.flush();
        I.inFrame = false;
    }
}

Result<Json> PlayRewind::to_present() {
    const Json kept = ScriptSnapshotAccess::kept_state(I.scripts);
    restoring_ = true;
    RestoreOptions options;
    options.devices = false;
    const Result<void> ok = I.self->restore(*present_, options);
    restoring_ = false;
    if (!ok) return ok.error();
    spareSnapshot_ = std::move(present_);
    captureDue_ = true;  // it may hold edits no capture of the ring has
    Json answer = went_back(kept, Json::object({{"step", I.fixedStep}, {"time", round4(I.world.time())}}));
    answer["replayed"] = 0;
    return answer;
}

Result<Json> PlayRewind::to_step(std::uint64_t step, bool keepLater) {
    check_stale();
    if (!on())
        return Error{"rewind is off: this project keeps no past to go back to",
                     "add \"runtime\": {\"rewind\": {\"seconds\": 10}} to factoria.json, or take a point with "
                     "play.snapshot and go back to it by name"};
    if (Result<void> ok = alone(); !ok) return ok.error();
    const std::uint64_t latest = present_ ? present_->step() : I.fixedStep;
    // The game kept while looking back holds its own image: it needs nothing of the ring.
    if (present_ && step == latest) return to_present();
    if (step > latest)
        return Error{std::format("step {} has not happened yet (the game is at {})", step, latest),
                     "rewind goes back only"};
    if (keys_.empty() || step < keys_.front().snapshot->step())
        return Error{std::format("the ring does not reach back to step {}", step),
                     keys_.empty()
                         ? "it holds nothing yet" + (unavailable_.empty() ? "" : ": " + unavailable_)
                         : std::format("the oldest step it can return to is {} (runtime.rewind.seconds and memoryMB)",
                                       keys_.front().snapshot->step())};
    // (not when a named moment is looked at: it may be of another run of events than the ring's)
    if (step == I.fixedStep && !(present_ && viewKeys_ == 0)) {
        if (!keepLater) commit();
        return Json::object({{"step", step}, {"time", round4(I.world.time())}, {"replayed", 0}});
    }

    // The game as it is, edits and all, so that coming forward again loses nothing.
    const bool keepNow = keepLater && !present_;
    if (keepNow) {
        std::unique_ptr<EngineSnapshot> shot = spare_snapshot();
        if (Result<void> ok = I.self->capture(*shot); !ok) {
            spareSnapshot_ = std::move(shot);
            return ok.error();
        }
        present_ = std::move(shot);
    }

    std::size_t at = keys_.size() - 1;
    while (keys_[at].snapshot->step() > step) --at;
    const Json kept = ScriptSnapshotAccess::kept_state(I.scripts);
    liveInput_ = I.input;
    liveUi_.copy_state_from(I.ui);
    // Already on: the restore then keeps the loops it would stop aside, for the played-again steps to take up.
    I.audio.set_replaying(true);
    restoring_ = true;
    const Result<void> ok = I.self->restore(*keys_[at].snapshot);
    restoring_ = false;
    if (!ok) {
        I.audio.set_replaying(false);
        if (keepNow) spareSnapshot_ = std::move(present_);
        return ok.error();
    }

    const std::uint64_t from = I.fixedStep;
    std::size_t i = static_cast<std::size_t>(keys_[at].frame - firstFrame_);
    int lastSteps = -1;
    {
        const Resimulation again(I);
        while (I.fixedStep < step && i < frames_.size()) {
            const Frame& f = *frames_[i++];
            const std::uint64_t left = step - I.fixedStep;
            if (!f.bare && left < static_cast<std::uint64_t>(f.steps)) {
                // The step asked for is inside this frame: only the steps up to it run (the record keeps the rest).
                Frame part = f;
                part.steps = lastSteps = static_cast<int>(left);
                part.partial = true;
                replay(part);
            } else {
                replay(f);
            }
        }
    }
    if (keepLater) {
        viewFrames_ = i;
        viewSteps_ = lastSteps;
        viewKeys_ = at + 1;
    } else {
        if (present_) spareSnapshot_ = std::move(present_);
        branch(I.fixedStep);
        cut(i, lastSteps, at + 1);
    }
    I.input = liveInput_;
    I.ui.copy_state_from(liveUi_);
    I.input.discard_pending_edges();
    I.input.stop_all_rumble();
    if (I.fixedStep != step)
        return Error{std::format("the replay stopped at step {} of {}", I.fixedStep, step),
                     "the frames recorded after it do not reach further"};
    Json result = Json::object({{"step", step}, {"time", round4(I.world.time())}});
    Json answer = went_back(kept, result);
    answer["replayed"] = step - from;
    return answer;
}

Result<Json> PlayRewind::restore_step(std::uint64_t step, bool keepLater) {
    if (Result<void> ok = alone(); !ok) return ok.error();
    if (!seen())
        return Error{"rewind is off: this project keeps no past to go back to",
                     "add \"runtime\": {\"rewind\": {\"seconds\": 10}} to factoria.json, or take a point with "
                     "play.snapshot and go back to it by name"};
    if (later(Ask::Step, {}, static_cast<double>(step), keepLater))
        return Json::object({{"step", step}, {"pending", true}});
    return to_step(step, keepLater);
}

Result<Json> PlayRewind::rewind(double seconds, bool keepLater) {
    if (!(seconds >= 0.0) || !std::isfinite(seconds))
        return Error{"the seconds to go back are a number, 0 or more", "e.g. game.rewind(2)"};
    if (!seen())
        return Error{"rewind is off: this project keeps no past to go back to",
                     "add \"runtime\": {\"rewind\": {\"seconds\": 10}} to factoria.json"};
    if (Result<void> ok = alone(); !ok) return ok.error();
    if (later(Ask::Rewind, {}, seconds, keepLater)) return Json::object({{"pending", true}});
    check_stale();
    const double steps = std::min(std::round(seconds / I.fixedDt), static_cast<double>(I.fixedStep));
    std::uint64_t target = I.fixedStep - static_cast<std::uint64_t>(steps);
    const bool clamped = !keys_.empty() && target < keys_.front().snapshot->step();
    if (clamped) target = keys_.front().snapshot->step();
    Result<Json> done = to_step(target, keepLater);
    if (done && clamped) done.value()["clamped"] = true;
    return done;
}

Json PlayRewind::list() {
    check_stale();
    Json shots = Json::array();
    std::vector<std::pair<std::string, const Moment*>> sorted;
    for (const auto& [name, m] : named_) sorted.emplace_back(name, &m);
    std::stable_sort(sorted.begin(), sorted.end(), [](const auto& a, const auto& b) {
        return a.second->snapshot->step() < b.second->snapshot->step();
    });
    for (const auto& [name, m] : sorted) {
        Json j = describe(*m->snapshot);
        j["name"] = name;
        if (!on_line(m->line, m->snapshot->step())) j["otherRun"] = true;
        shots.push_back(std::move(j));
    }
    const bool kept = seen();
    Json ring = Json::object({{"enabled", kept}, {"step", I.fixedStep}});
    if (kept) {
        ring["seconds"] = settings().seconds;
        ring["every"] = settings().every;
        ring["memoryMB"] = settings().memoryMB;
        if (present_) ring["latestStep"] = present_->step();
        // What is looked at is a named moment of another run than the newest moment's: the ring holds no step of it.
        if (present_ && viewKeys_ == 0 && !on_line(viewLine_, I.fixedStep)) ring["otherRun"] = true;
        const bool reaches = !keys_.empty();
        if (reaches) {
            ring["oldestStep"] = keys_.front().snapshot->step();
            ring["reachSeconds"] =
                round4(static_cast<double>(I.fixedStep - keys_.front().snapshot->step()) * I.fixedDt);
        }
        ring["captures"] = reaches ? keys_.size() : 0;
        ring["bytes"] = reaches ? ring_bytes() : 0;  // what memoryMB limits
        if (!unavailable_.empty()) ring["unavailable"] = unavailable_;
    }
    if (reloads_ > 0) ring["reloads"] = reloads_;
    return Json::object({{"snapshots", std::move(shots)}, {"rewind", std::move(ring)}});
}

Result<Json> PlayRewind::rename(const std::string& name, const std::string& to) {
    if (to.empty() || to.size() > kMaxNameLength)
        return Error{std::format("a snapshot name is 1 to {} characters", kMaxNameLength),
                     "e.g. play.rename {\"name\": \"default\", \"to\": \"before_jump\"}"};
    // A replayed frame asks what it asked the first time, which was done then.
    Json result = Json::object({{"name", to}});
    if (I.resimulating) return result;
    check_stale();
    const auto at = named_.find(name);
    if (at == named_.end()) {
        std::vector<std::string> names;
        for (const auto& [n, m] : named_) names.push_back(n);
        return Error{"there is no snapshot named '" + name + "'",
                     names.empty() ? std::string("there is none to rename")
                                   : did_you_mean(name, names) + " play.snapshots lists them."};
    }
    if (to == name) return result;
    if (named_.count(to))
        return Error{"there is already a snapshot named '" + to + "'", "pick another name, or play.forget that one"};
    Moment moment = std::move(at->second);
    named_.erase(at);
    named_.emplace(to, std::move(moment));
    return result;
}

Result<Json> PlayRewind::forget(const std::string& name, bool all) {
    check_stale();
    std::size_t gone = 0;
    if (all) {
        gone = named_.size();
        named_.clear();
    } else {
        gone = named_.erase(name);
        if (!gone) {
            std::vector<std::string> names;
            for (const auto& [n, m] : named_) names.push_back(n);
            return Error{"there is no snapshot named '" + name + "'",
                         names.empty() ? std::string("there is none to forget")
                                       : did_you_mean(name, names) + " play.snapshots lists them."};
        }
    }
    if (!I.resimulating) forget_record();
    return Json::object({{"forgot", gone}});
}

}  // namespace fa
