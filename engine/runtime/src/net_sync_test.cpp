// net.sync_test: a game is run the way a rollback or lockstep match runs it, and whatever would make two machines
// disagree shows here, on one (docs/design/NETWORK_MATCH.md, "The sync test").
#include <algorithm>
#include <chrono>
#include <cmath>
#include <memory>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/strings.h"
#include "fa/scene/particle_store.h"
#include "fa/scene/serialize.h"
#include "fa/script/snapshot.h"
#include "net_match.h"
#include "resimulation.h"

namespace fa::net {

namespace {

constexpr int kMaxSyncSteps = 36000;  // ten minutes of a game at 60 Hz
constexpr std::size_t kMaxScriptErrors = 5;

// What every player holds, step by step: given, or made up from the seed. A new one gives the same from step 0.
class InputScript {
public:
    InputScript(const SyncTestOptions& options, const std::vector<std::string>& actions)
        : options_(options), actions_(actions), rng_(options.seed * 0x9e3779b97f4a7c15ULL + 1) {
        for (auto& held : held_) held.assign(actions.size(), false);
    }

    std::array<MatchFrame, kMaxPlayers> frames(std::uint64_t step) {
        const auto before = held_;
        std::array<MatchFrame, kMaxPlayers> out;
        if (options_.inputs.empty() && options_.random) {
            for (int p = 0; p < options_.players; ++p) {
                if (step < until_[static_cast<std::size_t>(p)]) continue;
                until_[static_cast<std::size_t>(p)] = step + static_cast<std::uint64_t>(rng_.range_int(3, 30));
                auto& held = held_[static_cast<std::size_t>(p)];
                for (std::size_t i = 0; i < held.size(); ++i) held[i] = rng_.chance(0.25f);
            }
        }
        for (const SyncTestOptions::Input& in : options_.inputs) {
            if (in.step != step) continue;
            auto& held = held_[static_cast<std::size_t>(in.player)];
            for (const auto& [name, down] : in.actions)
                if (const auto it = std::find(actions_.begin(), actions_.end(), name); it != actions_.end())
                    held[static_cast<std::size_t>(it - actions_.begin())] = down;
            if (!in.command.empty()) out[static_cast<std::size_t>(in.player)].commands.push_back({in.command, in.args});
        }
        for (std::size_t p = 0; p < kMaxPlayers; ++p) {
            out[p].input.actions.resize(std::min(actions_.size(), InputState::kMaxActions));
            for (std::size_t i = 0; i < out[p].input.actions.size(); ++i) {
                InputState::Action& a = out[p].input.actions[i];
                a.value = held_[p][i] ? 255 : 0;
                a.pressed = held_[p][i] && !before[p][i];
                a.released = !held_[p][i] && before[p][i];
            }
        }
        return out;
    }

private:
    const SyncTestOptions& options_;
    const std::vector<std::string>& actions_;
    Rng rng_;
    std::array<std::vector<bool>, kMaxPlayers> held_;
    std::array<std::uint64_t, kMaxPlayers> until_{};
};

}  // namespace

// Drives a match with every player local, outside any session.
class SyncDriver {
public:
    SyncDriver(Replication::State& s, const SyncTestOptions& options, std::string scene)
        : s_(s), I_(s.game), options_(options), scene_(std::move(scene)) {}
    ~SyncDriver() { end(); }
    SyncDriver(const SyncDriver&) = delete;
    SyncDriver& operator=(const SyncDriver&) = delete;

    // A run from the start of the scene. "" or why it cannot start.
    std::string start() {
        end();
        // A run that asked for another scene left that one current.
        I_.currentScene = scene_;
        I_.sceneFromJson = false;
        MatchOptions match;
        match.mode = SessionMode::Rollback;
        match.players = options_.players;
        match.inputDelay = 0;
        match.seed = options_.seed;
        s_.match = std::make_unique<NetMatch>(s_, match);
        NetMatch& m = *s_.match;
        m.noSnapshots_ = true;  // the ones for going back are this test's own
        for (int p = 0; p < options_.players; ++p) m.tracks_[static_cast<std::size_t>(p)].playing = true;
        m.phase_ = NetMatch::Phase::Starting;
        const std::string why = m.begin();
        if (why.empty()) inputs_ = std::make_unique<InputScript>(options_, m.actions_);
        return why;
    }

    std::uint64_t step() const { return s_.match->step_; }
    // The step asked for another scene: it is made after it, and such a step is never taken back.
    bool changing_scene() const { return I_.hasPendingScene; }

    // The next step, run once. A change of scene it asked for is made after `after_step`.
    void run() {
        NetMatch& m = *s_.match;
        const auto frames = inputs_->frames(m.step_);
        for (int p = 0; p < options_.players; ++p) {
            NetMatch::Track& t = m.tracks_[static_cast<std::size_t>(p)];
            while (t.have() <= m.step_) t.frames.push_back(frames[static_cast<std::size_t>(p)]);
        }
        m.run_step(false);
    }

    // The step just run again, from `before`, as a rollback does it. "" or why it cannot be taken back.
    std::string again(const EngineSnapshot& before) {
        NetMatch& m = *s_.match;
        if (const std::string why = restore(before); !why.empty()) return why;
        --m.step_;
        I_.audio.redo_from(m.step_);  // the step's one-shots go on, they do not start a second time
        const Resimulation quiet(I_);
        m.replaying_ = true;
        m.run_step(true);
        m.replaying_ = false;
        return {};
    }

    void after_step() {
        NetMatch& m = *s_.match;
        m.trim();
        if (m.holdStep_ == 0) return;
        m.holdStep_ = 0;
        std::swap(I_.input, *m.framed_);
        m.applying_ = true;
        {
            const Engine::Impl::MatchView view(I_);
            I_.apply_scene_change();
        }
        m.applying_ = false;
        std::swap(I_.input, *m.framed_);
    }

    std::string capture(EngineSnapshot& into) {
        const bool inFrame = std::exchange(I_.inFrame, false);
        std::swap(I_.input, *s_.match->framed_);
        const Result<void> ok = I_.self->capture(into);
        std::swap(I_.input, *s_.match->framed_);
        I_.inFrame = inFrame;
        return ok ? std::string() : ok.error().message;
    }

    std::string restore(const EngineSnapshot& from) {
        const bool inFrame = std::exchange(I_.inFrame, false);
        std::swap(I_.input, *s_.match->framed_);
        RestoreOptions options;
        options.keepRecording = true;
        I_.audio.set_replaying(true);
        const Result<void> ok = I_.self->restore(from, options);
        I_.audio.set_replaying(false);
        std::swap(I_.input, *s_.match->framed_);
        I_.inFrame = inFrame;
        return ok ? std::string() : ok.error().message;
    }

    StateHash hash() const {
        StateHashOptions options;
        options.includeRuntime = false;
        options.perEntity = true;
        options.portable = &I_.world;
        return world_state_hash(I_.world, options);
    }

    // What is not an entity's, and every entity by id, as they would be saved.
    std::unordered_map<std::string, Json> dump(const StateHash& state) const {
        std::unordered_map<std::string, Json> out;
        out.emplace("", Json::object({{"random generator", state_hash_hex(I_.world.rng().state())},
                                      {"clock", I_.world.time()},
                                      {"particles", I_.world.particles().particle_count()}}));
        EntityJsonOptions options;
        options.includeChildren = false;
        options.includeDefaults = true;
        for (const EntityHash& e : state.perEntity)
            if (I_.world.alive(e.entity))
                out.emplace(e.id, Json::object({{"entity", entity_to_json(I_.world, e.entity, options)}}));
        return out;
    }

    const std::vector<std::string>& actions() const { return s_.match->actions_; }

private:
    void end() {
        if (s_.match) s_.match.reset();
    }

    Replication::State& s_;
    Engine::Impl& I_;
    const SyncTestOptions& options_;
    const std::string scene_;
    std::unique_ptr<InputScript> inputs_;
};

namespace {

// Where `a` and `b` first differ, in words.
std::string difference(const StateHash& a, const std::unordered_map<std::string, Json>& dumpA, const StateHash& b,
                       const std::unordered_map<std::string, Json>& dumpB, const std::string& nameA,
                       const std::string& nameB) {
    std::unordered_map<std::string_view, std::uint64_t> others;
    for (const EntityHash& e : b.perEntity) others.emplace(e.id, e.hash);
    std::string id;
    for (const EntityHash& e : a.perEntity) {
        const auto it = others.find(e.id);
        if (it != others.end() && it->second == e.hash) continue;
        id = e.id;
        break;
    }
    if (id.empty()) {
        std::unordered_map<std::string_view, std::uint64_t> mine;
        for (const EntityHash& e : a.perEntity) mine.emplace(e.id, e.hash);
        for (const EntityHash& e : b.perEntity)
            if (!mine.contains(e.id)) {
                id = e.id;
                break;
            }
    }
    const auto of = [&id](const std::unordered_map<std::string, Json>& dump) {
        const auto it = dump.find(id);
        return it != dump.end() ? it->second : Json::object();
    };
    return describe_difference(id, of(dumpA), of(dumpB), nameA, nameB);
}

double tenths(double v) { return std::round(v * 10.0) / 10.0; }

}  // namespace

Result<Json> Replication::sync_test(const SyncTestOptions& options) {
    State& s = *s_;
    Engine::Impl& I = s.game;
    if (s.role != SessionRole::Off || s.match)
        return Error{"net.sync_test runs a game of its own, and a session is running", "Call net.leave first."};
    if (ScriptSnapshotAccess::running(I.scripts))
        return Error{"net.sync_test cannot run from a script: it runs the game itself",
                     "Call it from the CLI (factoria call net.sync_test), the editor or MCP, not from a test or a JS "
                     "tool."};
    if (options.steps < 1 || options.steps > kMaxSyncSteps)
        return Error{"steps is 1 to " + std::to_string(kMaxSyncSteps), "600 is ten seconds of game."};
    if (options.players < 1 || options.players > kMaxPlayers)
        return Error{"players is 1 to " + std::to_string(kMaxPlayers), ""};
    for (const SyncTestOptions::Input& in : options.inputs) {
        if (in.player < 0 || in.player >= options.players)
            return Error{"inputs: player " + std::to_string(in.player) + " of " + std::to_string(options.players),
                         "Players count from 0; raise 'players' to add one."};
        const std::vector<std::string> names = I.input.action_names();
        for (const auto& [name, down] : in.actions)
            if (std::find(names.begin(), names.end(), name) == names.end()) {
                return Error{"inputs: there is no input action '" + name + "'. " + did_you_mean(name, names),
                             "Actions are declared in factoria.json \"input\"."};
            }
    }
    const std::string back = I.currentScene;
    const std::string scene = options.scene.empty() ? back : options.scene;
    if (scene.empty() || (options.scene.empty() && I.sceneFromJson))
        return Error{"net.sync_test starts from a scene file, and this world did not come from one",
                     "Give 'scene', e.g. \"scenes/main.scene.json\"."};
    // It loads scenes of its own and afterwards the one that was running, from its file: what the file lacks is gone.
    const std::size_t entitiesBefore = I.world.entity_count();
    if (entitiesBefore > 0 && (I.world.revision() != I.savedRevision || entitiesBefore != I.savedEntities))
        return Error{"net.sync_test loads scenes, and this world has changes its scene file does not hold",
                     "Load the scene again (scene.reload), or save it if the changes are meant to stay (scene.save)."};

    const auto began = std::chrono::steady_clock::now();
    I.scripts.forget_logged_errors();  // one logged before the test is one the test must see
    const std::uint64_t eventsBefore = I.scripts.error_events();
    const std::vector<ScriptError>& errors = I.scripts.errors();
    std::uint64_t seenError = errors.empty() ? 0 : errors.back().serial;
    Json scriptErrors = Json::array();
    const auto take_errors = [&](std::uint64_t step) {
        for (const ScriptError& e : errors) {
            if (e.serial <= seenError) continue;
            seenError = e.serial;
            if (scriptErrors.size() < kMaxScriptErrors)
                scriptErrors.push_back(
                    Json::object({{"step", step}, {"file", e.file}, {"line", e.line}, {"message", e.message}}));
        }
    };

    SyncDriver driver(s, options, scene);
    const bool fromJson = I.sceneFromJson;
    // What the steps may change outside the scene: given back with it.
    const Input inputBefore = I.input;
    const std::string languageBefore = I.i18n.language();
    const float textScaleBefore = I.self->text_scale(), uiScaleBefore = I.self->ui_scale();
    // The test's runs must not write the player's saves, and the first one starts with nothing saved: two calls give the
    // same hashes on every machine.
    const StorageMode storage = I.scripts.storage_mode();
    const auto empty_storage = [&] { I.scripts.set_storage_mode(StorageMode::Memory); };
    empty_storage();
    I.scripts.set_outside_muted(true);  // nor send anything anywhere
    const auto put_back = [&] {
        I.scripts.set_outside_muted(false);
        I.scripts.set_storage_mode(storage);
        I.input.keep_settings_of(inputBefore);
        if (I.i18n.language() != languageBefore) {
            (void)I.i18n.set_language(languageBefore);
            I.apply_localization();
        }
        if (I.self->text_scale() != textScaleBefore) I.self->set_text_scale(textScaleBefore);
        if (I.self->ui_scale() != uiScaleBefore) I.self->set_ui_scale(uiScaleBefore);
        if (back.empty() || (fromJson && entitiesBefore == 0)) return;
        std::string error;
        if (!I.load_scene_impl(back, &error, false, 0))
            FA_WARN("net", "net.sync_test: the scene '{}' could not be loaded again: {}", back, error);
    };
    const auto fail = [&](const std::string& why) {
        put_back();
        return Error{why, ""};
    };

    // Run 1: every step, and (rollback) the same step again from the state before it.
    std::vector<std::uint64_t> hashes;
    Json rollback = Json::object({{"checked", options.rollback}});
    bool checking = options.rollback;
    std::uint64_t finalHash = 0;
    if (const std::string why = driver.start(); !why.empty()) {
        s.match.reset();
        I.scripts.set_storage_mode(storage);
        I.currentScene = back;
        I.sceneFromJson = fromJson;
        return Error{why, ""};
    }
    EngineSnapshot before, after;
    // The first step of the first run, whole: what a game has left behind from earlier shows there.
    StateHash opening;
    decltype(driver.dump(opening)) openingDump{};
    for (int i = 0; i < options.steps; ++i) {
        const std::uint64_t step = driver.step();
        if (checking) {
            if (const std::string why = driver.capture(before); !why.empty()) {
                checking = false;
                rollback["checked"] = false;
                rollback["why"] = "this game cannot be taken back, so a rollback match waits for every input: " + why;
            }
        }
        driver.run();
        StateHash state = driver.hash();
        if (i == 0) {
            opening = state;
            openingDump = driver.dump(opening);
        }
        if (checking && !driver.changing_scene()) {
            if (const std::string why = driver.capture(after); !why.empty()) return fail(why);
            if (const std::string why = driver.again(before); !why.empty()) return fail(why);
            const StateHash repeated = driver.hash();
            if (repeated.hash != state.hash) {
                const auto dumpRepeated = driver.dump(repeated);
                if (const std::string why = driver.restore(after); !why.empty()) return fail(why);
                const StateHash first = driver.hash();
                const std::string what = "step " + std::to_string(step) +
                                         difference(first, driver.dump(first), repeated, dumpRepeated, "the first run",
                                                    "the step run again");
                rollback["step"] = step;
                rollback["difference"] = what;
                checking = false;
                if (const std::string again = driver.restore(after); !again.empty()) return fail(again);
            }
        }
        take_errors(step);
        hashes.push_back(state.hash);
        finalHash = state.hash;
        driver.after_step();
    }
    rollback["ok"] = !rollback.contains("difference");

    // Run 2: from the start again, with what the first one left in storage, as a machine that has played before would
    // have it. What differs here is kept between runs, or read from outside the game.
    Json runs = Json::object({{"ok", true}});
    if (const std::string why = driver.start(); !why.empty()) return fail(why);
    for (int i = 0; i < options.steps; ++i) {
        const std::uint64_t step = driver.step();
        driver.run();
        const StateHash second = driver.hash();
        if (second.hash != hashes[static_cast<std::size_t>(i)]) {
            const auto dumpSecond = driver.dump(second);
            // Run 3, the first one again up to the same step, for the values to hold the second run's against.
            empty_storage();
            if (const std::string why = driver.start(); !why.empty()) return fail(why);
            for (int k = 0; k < i; ++k) {
                driver.run();
                driver.after_step();
            }
            driver.run();
            const StateHash third = driver.hash();
            std::string what;
            if (third.hash != second.hash)
                what = difference(third, driver.dump(third), second, dumpSecond, "one run", "another");
            else {
                // The first run cannot be had again: something it found when it started, and no later run finds.
                if (i == 0) what = difference(opening, openingDump, second, dumpSecond, "the first run", "a later one");
                what += " (the two runs made after the first agree with each other and not with it: something the "
                        "game keeps from one run to the next)";
                for (const Json& error : scriptErrors)
                    if (error["step"] == step) {
                        what +=
                            ". A script threw in this step of the first run: " + error["message"].get<std::string>();
                        break;
                    }
            }
            runs = Json::object({{"ok", false}, {"step", step}, {"difference", "step " + std::to_string(step) + what}});
            break;
        }
        take_errors(step);
        driver.after_step();
    }
    s.match.reset();
    put_back();

    // Past the list of errors the engine keeps, only the count says that something threw.
    if (scriptErrors.empty() && I.scripts.error_events() != eventsBefore)
        scriptErrors.push_back(Json::object(
            {{"step", 0}, {"file", ""}, {"line", 0}, {"message", "a script threw during the test: see the log"}}));
    const bool ok = rollback["ok"].get<bool>() && runs["ok"].get<bool>() && scriptErrors.empty();
    Json out = Json::object({{"ok", ok},
                             {"scene", scene},
                             {"steps", options.steps},
                             {"seed", options.seed},
                             {"players", options.players},
                             {"inputs", !options.inputs.empty() ? "given"
                                        : options.random        ? "random"
                                                                : "none"},
                             {"rollback", std::move(rollback)},
                             {"twoRuns", std::move(runs)},
                             {"finalHash", state_hash_hex(finalHash)},
                             {"scriptErrors", std::move(scriptErrors)}});
    if (!ok) {
        Json reasons = Json::array();
        for (const ScriptSnapshotIssue& issue : ScriptSnapshotAccess::issues(I.scripts))
            reasons.push_back(
                (issue.file.empty() ? std::string() : issue.file + ":" + std::to_string(issue.line) + ": ") +
                issue.what + "; " + issue.fix);
        reasons.push_back(
            "a step must compute only from the scene, the entities' fields, what the scripts keep in memory, the input "
            "and Math.random: not from the machine's clock, storage, the screen, the language, an answer that arrives "
            "when it arrives (a promise, fetch, an async load), an order that depends on entity handles, or a timer on "
            "frame time");
        out["likelyReasons"] = std::move(reasons);
    }
    out["ms"] = tenths(std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - began).count());
    return out;
}

}  // namespace fa::net
