// A match that runs on every machine (fa/runtime/replication.h, docs/design/NETWORK_MATCH.md): start, the steps of a
// frame, going back to a step that was guessed wrong, and the inputs on the wire.
#include "net_match.h"

#include <algorithm>
#include <atomic>
#include <charconv>
#include <chrono>
#include <cmath>
#include <functional>
#include <limits>
#include <random>

#include "fa/core/build_info.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/internal/rewind.h"
#include "fa/script/snapshot.h"
#include "net_input.h"
#include "resimulation.h"

namespace fa::net {

namespace {

constexpr std::uint64_t kNever = std::numeric_limits<std::uint64_t>::max();
constexpr int kMaxLockstepDelay = 30;
constexpr std::uint64_t kLagUs = 1'000'000;
constexpr std::uint64_t kLagAgainUs = 5'000'000;
constexpr int kSyncCooldown = 8;  // frames between two steps skipped or added

using Clock = std::chrono::steady_clock;
double since_ms(Clock::time_point start) {
    return std::chrono::duration<double, std::milli>(Clock::now() - start).count();
}
double tenths(double v) { return std::round(v * 10.0) / 10.0; }

InputState neutral_input(std::size_t actions) {
    InputState out;
    out.actions.resize(std::min(actions, InputState::kMaxActions));
    return out;
}

// What `input.down(...)` and the pointer answer in a match: what any player holds, and the pointer of player 0.
InputState merged_input(const std::array<MatchFrame, kMaxPlayers>& used) {
    InputState out = used[0].input;
    for (std::size_t p = 1; p < used.size(); ++p) {
        const InputState& s = used[p].input;
        for (std::size_t i = 0; i < out.actions.size() && i < s.actions.size(); ++i) {
            out.actions[i].value = std::max(out.actions[i].value, s.actions[i].value);
            out.actions[i].pressed = out.actions[i].pressed || s.actions[i].pressed;
            out.actions[i].released = out.actions[i].released || s.actions[i].released;
        }
        out.keys |= s.keys;
        out.keysPressed |= s.keysPressed;
        out.keysReleased |= s.keysReleased;
        // Not its mouse buttons: the pointer is player 0's, and a press belongs to where it was made.
    }
    constexpr int down = static_cast<int>(Input::kActionDownThreshold * 255.0f);
    for (InputState::Action& a : out.actions)
        if (static_cast<int>(a.value) > down) a.released = false;  // somebody still holds it
    return out;
}

// This machine is one player: every key, pad and finger of it is that player's, whatever scheme or device the game
// gave each of its players.
void read_this_machine(const Input& input, const std::vector<std::string>& actions, InputState& out) {
    input.read_state(out, actions);
    for (std::size_t i = 0; i < out.actions.size(); ++i) {
        InputState::Action& a = out.actions[i];
        for (int p = 0; p < kMaxPlayers; ++p) {
            const float v = input.player_action_value(p, actions[i]);
            if (v > 0.0f)
                a.value = std::max(a.value, static_cast<std::uint8_t>(std::lround(std::min(v, 1.0f) * 255.0f)));
            a.pressed = a.pressed || input.player_action_pressed(p, actions[i]);
            a.released = a.released || input.player_action_released(p, actions[i]);
        }
    }
}

// What the tools write into a project folder is not data of the game: a replay or a recording saved there, the feedback
// log, perf budgets, the files an export leaves out. A game cannot depend on them and still be the same everywhere.
bool simulation_file(std::string_view path, const std::string& feedbackFile) {
    if (path.starts_with('.') || path.find("/.") != std::string_view::npos) return false;
    for (const std::string_view folder : {"build/", "exports/", "node_modules/", "tests/", "tools/", "replays/"})
        if (path.starts_with(folder)) return false;
    if (path.ends_with(".d.ts") || path == "tsconfig.json" || path == "jsconfig.json") return false;
    if (path == "scripts/autoplay.js" || path == feedbackFile) return false;
    const std::string name = to_lower(path.substr(path.rfind('/') + 1));  // npos + 1 is 0: the whole path
    if (name == "engine_feedback.json" || name == "engine_feedback.archive.json" || name == "perf.json" ||
        name.ends_with(".perf.json"))
        return false;
    const std::string ext = fs::extension(path);
    for (const std::string_view wanted : {".js", ".ts", ".json", ".tmj", ".tsj", ".csv"})
        if (ext == wanted) return true;
    return false;
}

// An input recording (input.record) or a match replay (net.replay_save), wherever it was saved.
bool is_recording(const std::string& text) {
    if (text.find("\"frames\"") == std::string::npos) return false;
    const Json j = Json::parse(text, nullptr, false);
    return j.is_object() && j.contains("frames") && (j.contains("match") || j.contains("timing"));
}

void fold(std::uint64_t& hash, std::string_view bytes) {
    constexpr std::uint64_t prime = 1099511628211ull;
    for (const char c : bytes) hash = (hash ^ static_cast<std::uint8_t>(c)) * prime;
    hash = (hash ^ 0xffu) * prime;  // where one ends
}

// `files` are project paths; `read` gives the text of one.
std::uint64_t hash_files(const std::vector<std::string>& files,
                         const std::function<Result<std::string>(const std::string&)>& read) {
    std::uint64_t hash = 14695981039346656037ull;
    std::string feedbackFile;
    if (auto text = read("factoria.json")) {
        const Json settings = Json::parse(text.value(), nullptr, false);
        if (settings.is_object())
            if (const auto it = settings.find("feedbackFile"); it != settings.end() && it->is_string())
                feedbackFile = it->get<std::string>();
    }
    for (const std::string& path : files) {
        if (!simulation_file(path, feedbackFile)) continue;
        auto found = read(path);
        if (!found) continue;
        std::string text = std::move(found.value());
        std::erase(text, '\r');  // the same file with the line ends of another system
        if (fs::extension(path) == ".json" && is_recording(text)) continue;
        if (path == "factoria.json") {
            Json settings = Json::parse(text, nullptr, false);
            if (settings.is_object()) {
                for (const char* key : {"export", "network", "editor"}) settings.erase(key);
                text = settings.dump(-1, ' ', false, Json::error_handler_t::replace);
            }
        }
        fold(hash, path);
        fold(hash, text);
    }
    return hash;
}

}  // namespace

std::uint64_t project_data_hash() {
    // An exported game carries the hash of the project it was made from: its scripts are compiled in there, and a host
    // that runs from the project folder has to take it for the same game.
    if (fs::exists(kDataHashFile))
        if (auto text = fs::read_text(kDataHashFile)) {
            std::uint64_t hash = 0;
            const char* end = text.value().data() + text.value().size();
            if (const auto [at, error] = std::from_chars(text.value().data(), end, hash, 16);
                error == std::errc() && at == end)
                return hash;
        }
    return hash_files(fs::list("", true), [](const std::string& path) { return fs::read_text(path); });
}

std::uint64_t project_folder_data_hash(const std::filesystem::path& folder) {
    return hash_files(fs::list_folder(folder, ""), [&folder](const std::string& path) {
        return fs::read_text(fs::path_to_utf8(folder / fs::path_from_utf8(path)));
    });
}

NetMatch::NetMatch(Replication::State& s, const MatchOptions& options, bool watching)
    : s_(s), I_(s.game), options_(options), watching_(watching) {
    delay_ = options_.inputDelay;
    actions_ = I_.input.action_names();
    framed_ = std::make_unique<Input>(I_.input);
    framed_->set_observer(nullptr);
    framed_->make_framed(actions_);
    dataHash_ = project_data_hash();
}

NetMatch::~NetMatch() {
    if (!began_) return;  // nothing was changed that has to go back
    I_.scripts.set_net_live(false);
    if (watching_) {
        I_.scripts.set_outside_muted(false);
        I_.scripts.set_storage_mode(storage_);
    }
    I_.world.set_canonical_slots(0);
    I_.matchRunning = false;
    I_.scripts.set_user_time_scale(scaleBefore_);
    I_.audio.forget_steps();
}

NetMatch::Remote* NetMatch::remote_of(std::uint32_t peer) {
    const auto it = remotes_.find(peer);
    return it == remotes_.end() ? nullptr : &it->second;
}

void NetMatch::send_to(std::uint32_t peer, const BitWriter& message, Delivery delivery) {
    const std::uint8_t channel = delivery == Delivery::Unreliable ? kStateChannel : kWorldChannel;
    if (!host()) {
        // Not before the host has answered this connection's hello (again): it would read them as noise.
        if (!s_.links.empty() && s_.client->welcomed)
            s_.send(s_.links.front(), s_.client->server, message, delivery, channel);
        return;
    }
    const auto it = s_.server->peers.find(peer);
    if (it != s_.server->peers.end() && !it->second.closing)
        s_.send(s_.links[it->second.link], it->second.remote, message, delivery, channel);
}

// ---------------------------------------------------------------------------------------------------------------------
// The start.
// ---------------------------------------------------------------------------------------------------------------------

void NetMatch::host_wait() {
    std::vector<std::uint32_t> ready;
    for (const auto& [id, peer] : s_.server->peers)
        if (peer.joined && !peer.closing && !peer.watching) ready.push_back(id);
    if (static_cast<int>(ready.size()) + 1 < options_.players) return;
    if (options_.seed == 0) {
        std::random_device random;
        options_.seed = (static_cast<std::uint64_t>(random()) << 32) | random();
        if (options_.seed == 0) options_.seed = 1;
    }
    {
        static std::atomic<std::uint32_t> matches{0};
        slotBase_ = kSyncSlotBase + 1024u * (matches.fetch_add(1) % 512u);
    }
    tracks_[0].playing = true;
    for (int slot = 1; slot < options_.players; ++slot) {
        const std::uint32_t id = ready[static_cast<std::size_t>(slot - 1)];
        tracks_[static_cast<std::size_t>(slot)].playing = true;
        tracks_[static_cast<std::size_t>(slot)].peer = id;
        remotes_[id].player = slot;
        BitWriter out;
        out.u8(static_cast<std::uint8_t>(Msg::MatchData));
        out.u8(static_cast<std::uint8_t>(Sub::Start));
        out.bits(options_.seed, 64);
        out.u8(static_cast<std::uint8_t>(options_.players));
        out.u8(static_cast<std::uint8_t>(options_.inputDelay));
        out.u8(static_cast<std::uint8_t>(options_.maxRollback));
        out.u8(static_cast<std::uint8_t>(slot));
        out.bits(slotBase_, 32);
        send_to(id, out, Delivery::ReliableOrdered);
    }
    phase_ = Phase::Starting;
}

void NetMatch::start_message(BitReader& in) {
    const std::uint64_t seed = in.bits(64);
    const int players = in.u8();
    const int delay = in.u8();
    const int rollback = in.u8();
    const int me = in.u8();
    const auto slotBase = static_cast<std::uint32_t>(in.bits(32));
    if (!in.ok() || !valid_slot_base(slotBase) || players < 2 || players > kMaxPlayers || delay > kMaxInputDelay ||
        rollback < 1 || rollback > kMaxMatchRollback || me < 1 || me >= players)
        return s_.lost("the host started a match this client cannot read");
    options_.seed = seed;
    slotBase_ = slotBase;
    options_.players = players;
    options_.inputDelay = delay_ = delay;
    options_.maxRollback = rollback;
    me_ = me;
    for (int p = 0; p < players; ++p) tracks_[static_cast<std::size_t>(p)].playing = true;
    remotes_[0].player = 0;
    phase_ = Phase::Starting;
}

std::string NetMatch::begin() {
    if (I_.sceneFromJson || I_.currentScene.empty())
        return "a match starts from a scene file, and this game's world did not come from one (scene.load it)";
    began_ = true;
    if (watching_) {  // nothing is saved, bought or unlocked on the machine that only looks
        storage_ = I_.scripts.storage_mode();
        I_.scripts.set_storage_mode(StorageMode::Memory);
        I_.scripts.set_outside_muted(true);
    }
    // Every module as new: what one machine played before the match does not come into it.
    I_.scripts.reset_modules();
    I_.world.set_canonical_slots(slotBase_);
    const InputState neutral = neutral_input(actions_.size());
    framed_->keep_settings_of(I_.input);
    std::swap(I_.input, *framed_);
    I_.input.write_state(neutral);
    for (int p = 0; p < kMaxPlayers; ++p) I_.input.write_player_state(p, neutral);
    applying_ = true;
    std::string error;
    const std::string scene = I_.currentScene;
    I_.matchRunning = true;
    I_.warnedOutsideStep = false;
    I_.matchText.reset();
    scaleBefore_ = I_.scripts.take_time_scale();
    bool ok = false;
    {
        const Engine::Impl::MatchView view(I_);
        ok = I_.load_scene_impl(scene, &error, false, 0);
    }
    applying_ = false;
    I_.input.end_framed_frame();
    std::swap(I_.input, *framed_);
    I_.input.keep_settings_of(*framed_);  // what the scene chose as it loaded (a hidden cursor)
    if (!ok) {
        I_.matchRunning = false;
        I_.scripts.set_user_time_scale(scaleBefore_);
        I_.world.set_canonical_slots(0);
        return "the match cannot start, the scene '" + scene + "' does not load: " + error;
    }
    phase_ = Phase::Running;
    scene_ = scene;
    roster_ = I_.netRoster.hash;
    I_.scripts.set_net_live(true);  // the match delivers its own events in the steps it plays again
    const std::uint64_t now = s_.now();
    for (int p = 0; p < options_.players; ++p) {
        Track& t = tracks_[static_cast<std::size_t>(p)];
        t.base = 0;
        // Everybody knows the frames of the delay; who watches gets them with the rest.
        t.frames.assign(watching_ ? 0 : static_cast<std::size_t>(delay_), MatchFrame{neutral, {}});
        t.advancedUs = now;
    }
    for (auto& [id, remote] : remotes_) remote.acked.fill(static_cast<std::uint64_t>(delay_));
    step_ = 0;
    return {};
}

void NetMatch::scene_loaded() {
    if (phase_ == Phase::Starting) {
        I_.world.rng().reseed(options_.seed);
        int networked = 0;
        I_.world.each<Networked>([&](Entity, Networked&) { ++networked; });
        if (networked > 0)
            FA_WARN("net",
                    "{} entities have a Networked component: in a rollback or lockstep match it does nothing, every "
                    "machine runs the whole game",
                    networked);
    }
    shots_.clear();  // of the scene that is gone
    holdStep_ = 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// The steps of a frame.
// ---------------------------------------------------------------------------------------------------------------------

bool NetMatch::steps(int count) {
    if (phase_ == Phase::Waiting) {
        if (host()) host_wait();
        return false;
    }
    if (phase_ == Phase::Starting) {
        if (const std::string why = begin(); !why.empty()) {
            s_.lost(why);
            return false;
        }
        send();
        return true;
    }
    if (watching_)
        watch(count);
    else
        frame(count);
    return true;
}

void NetMatch::frame(int count) {
    if (over_) {
        if (s_.now() >= endUs_) s_.lost("the match stopped, the machines do not agree: " + desync_);
        return;
    }
    drop_outside_change();
    if (!roll_back()) return;
    compare_hashes();
    watch_players();
    if (over_ || s_.leaving) return;
    adapt_delay();
    const int wanted = time_sync(count);
    bool stalled = false;
    for (int i = 0; i < wanted && !over_ && !s_.leaving; ++i) {
        if (holdStep_ != 0 && step_ >= holdStep_) {
            // Nothing before this step can be undone any more: the scene changes.
            if (confirmed() < holdStep_) {
                stalled = true;
                break;
            }
            change_scene();
        }
        // Before asking whether the step can run: with no input delay it is this very frame the others wait for.
        sample();
        if (!can_advance()) {
            stalled = true;
            break;
        }
        run_step(false);
    }
    if (stalled) {
        ++stalls_;
        if (stalledSinceUs_ == 0) stalledSinceUs_ = s_.now();
    } else if (wanted > 0) {
        stalledSinceUs_ = 0;
    }
    // The last samples still go out while the game waits.
    trim();
    send();
}

void NetMatch::drop_outside_change() {
    if (!I_.hasPendingScene || holdStep_ != 0) return;
    FA_WARN("net",
            "a change to the scene '{}' was asked for outside the match's steps: it is dropped, since the other "
            "machines would not change. Ask for it in onFixedUpdate, onUpdate or an event, without async",
            I_.pendingScene);
    I_.hasPendingScene = false;
}

// The change a step asked for, once nothing before it can be undone.
void NetMatch::change_scene() {
    holdStep_ = 0;
    framed_->keep_settings_of(I_.input);
    std::swap(I_.input, *framed_);
    applying_ = true;
    {
        const Engine::Impl::MatchView view(I_);
        I_.apply_scene_change();
    }
    applying_ = false;
    std::swap(I_.input, *framed_);
    I_.input.keep_settings_of(*framed_);
}

std::uint64_t NetMatch::confirmed() const {
    std::uint64_t out = kNever;
    // A dropped player still counts until its frames up to the drop are here: the drop may arrive before they do.
    for (const Track& t : tracks_)
        if (t.playing && (t.dropStep == kNever || t.have() < t.dropStep)) out = std::min(out, t.have());
    return out;
}

bool NetMatch::can_advance() const {
    const bool guesses = options_.mode == SessionMode::Rollback && !noSnapshots_;
    const std::uint64_t window = guesses ? static_cast<std::uint64_t>(options_.maxRollback) : 0;
    const std::uint64_t all = confirmed();
    return all == kNever || step_ < all + window;
}

int NetMatch::time_sync(int count) {
    if (cooldown_ > 0) --cooldown_;
    if (host() || options_.mode != SessionMode::Rollback || cooldown_ > 0) return count;
    const Remote* h = remote_of(0);
    if (!h || h->heardUs == 0 || h->rttMs < 0) return count;
    const double step = I_.fixedDt;
    const double theirs = static_cast<double>(h->step) + static_cast<double>(s_.now() - h->heardUs) / 1e6 / step +
                          h->rttMs / 2000.0 / step;
    const double ahead = static_cast<double>(step_) - theirs;
    if (ahead > 1.5 && count > 0) {
        cooldown_ = kSyncCooldown;
        ++skipped_;
        return count - 1;
    }
    if (ahead < -1.5) {
        cooldown_ = kSyncCooldown;
        ++extra_;
        return std::min(count + 1, 5);
    }
    return count;
}

// Lockstep waits for every input, so it takes this machine's early enough for them to have arrived when their step
// comes: the delay follows the slowest trip, a step a second.
void NetMatch::adapt_delay() {
    if (options_.mode != SessionMode::Lockstep || remotes_.empty()) return;
    const std::uint64_t now = s_.now();
    if (now - delayChangedUs_ < 1'000'000) return;
    double trip = 0;
    for (const auto& [id, r] : remotes_)
        if (r.rttMs >= 0) trip = std::max(trip, (r.rttMs + r.otherRttMs) / 2.0);
    const int wanted =
        static_cast<int>(std::clamp(std::ceil(trip / 1000.0 / I_.fixedDt) + 1.0,
                                    static_cast<double>(options_.inputDelay), static_cast<double>(kMaxLockstepDelay)));
    if (wanted == delay_) return;
    delay_ += wanted > delay_ ? 1 : -1;
    delayChangedUs_ = now;
}

void NetMatch::sample() {
    Track& mine = tracks_[static_cast<std::size_t>(me_)];
    const std::uint64_t needed = step_ + static_cast<std::uint64_t>(delay_) + 1;
    if (mine.have() >= needed) return;
    MatchFrame frame;
    {
        const Input::FixedScope view(I_.input);
        // What this machine alone knows (where its pointer is over its own screen) becomes the game's here.
        const Rng rng = I_.world.rng();
        s_.scriptEvents.push_back(Json::object({{"k", "event"},
                                                {"type", "sample"},
                                                {"peer", me_},
                                                {"entity", nullptr},
                                                {"id", ""},
                                                {"text", ""},
                                                {"data", ""}}));
        flush_scripts(s_);
        I_.world.rng() = rng;
        read_this_machine(I_.input, actions_, frame.input);
    }
    I_.to_match_space(frame.input, grabs_);
    I_.input.end_fixed_step();
    const std::size_t commands = std::min(queued_.size(), kMaxCommandsPerStep);
    frame.commands.assign(queued_.begin(), queued_.begin() + static_cast<std::ptrdiff_t>(commands));
    queued_.erase(queued_.begin(), queued_.begin() + static_cast<std::ptrdiff_t>(commands));
    while (mine.have() < needed) {
        mine.frames.push_back(frame);
        frame.input.clear_edges();
        frame.commands.clear();
    }
    mine.advancedUs = s_.now();
}

MatchFrame NetMatch::used_frame(int player, std::uint64_t step) const {
    const Track& t = tracks_[static_cast<std::size_t>(player)];
    if (t.playing && step < t.dropStep) {
        if (const MatchFrame* known = t.at(step)) return *known;
        if (!t.frames.empty()) {  // the guess: what it held goes on, nothing happens anew
            MatchFrame guess{t.frames.back().input, {}};
            guess.input.clear_edges();
            return guess;
        }
    }
    return MatchFrame{neutral_input(actions_.size()), {}};
}

bool NetMatch::capture_due() const {
    if (watching_ || (!shots_.empty() && shots_.back().step == step_)) return false;
    if (step_ % kMatchHashEvery == 0) return true;  // what a difference is named from
    if (options_.mode != SessionMode::Rollback || noSnapshots_) return false;
    // By the size of the game and not by the clock: what a match does must not depend on the machine's speed.
    const std::uint64_t every = I_.world.entity_count() > sparseAbove_ ? 4 : 1;
    return shots_.empty() || step_ >= shots_.back().step + every;
}

void NetMatch::capture() {
    std::unique_ptr<EngineSnapshot> shot = spare_ ? std::move(spare_) : std::make_unique<EngineSnapshot>();
    const Clock::time_point start = Clock::now();
    // Between two steps nothing runs: the engine can be captured in the middle of its frame.
    const bool inFrame = std::exchange(I_.inFrame, false);
    const Result<void> ok = I_.self->capture(*shot);
    I_.inFrame = inFrame;
    captureMs_ = since_ms(start);
    if (!ok) {
        if (!noSnapshots_ && options_.mode == SessionMode::Rollback)
            FA_WARN("net", "this game cannot be taken back ({}): the match waits for every input, as lockstep does",
                    ok.error().message);
        noSnapshots_ = true;
        return;
    }
    shots_.push_back({step_, std::move(shot)});
}

void NetMatch::run_step(bool replay) {
    const Clock::time_point start = Clock::now();
    framed_->keep_settings_of(I_.input);  // what this machine changed outside a step (a rebind, a pad, netSample)
    std::swap(I_.input, *framed_);        // from here to the swap back the engine's devices are the match's
    I_.enter_match_view();
    if (capture_due()) capture();
    if (step_ % kMatchHashEvery == 0) checkpoint(step_);
    if (options_.mode == SessionMode::Rollback && !watching_) I_.audio.mark_step(step_);
    std::array<MatchFrame, kMaxPlayers>& used = used_[step_];
    for (int p = 0; p < kMaxPlayers; ++p) used[static_cast<std::size_t>(p)] = used_frame(p, step_);
    I_.input.write_state(merged_input(used));
    for (int p = 0; p < kMaxPlayers; ++p) I_.input.write_player_state(p, used[static_cast<std::size_t>(p)].input);
    current_ = &used;
    inStep_ = true;
    I_.match_step();
    // What the step queued for itself (a net.call, which runs on every machine) is delivered inside it, with its input.
    flush_scripts(s_);
    inStep_ = false;
    current_ = nullptr;
    I_.leave_match_view();
    I_.input.end_framed_frame();
    std::swap(I_.input, *framed_);
    ++step_;
    if (I_.hasPendingScene && holdStep_ == 0) holdStep_ = step_;
    // A rebind or a hidden cursor the game asked for is this machine's too; a step played again may ask for the first time.
    I_.input.keep_settings_of(*framed_);
    if (!replay) stepMs_ = since_ms(start);
}

void NetMatch::before_step() {
    if (!current_) return;
    const auto emit = [this](NetEvent::Type type, int player, const std::string& text, const std::string& data) {
        NetEvent event;
        event.type = type;
        event.peer = static_cast<std::uint32_t>(player);
        event.text = text;
        event.data = data;
        s_.emit(event);
    };
    if (step_ == 0) emit(NetEvent::Type::Start, me_, "", "");
    for (int p = 0; p < options_.players; ++p) {
        if (step_ == tracks_[static_cast<std::size_t>(p)].dropStep) emit(NetEvent::Type::Left, p, "", "");
        for (const MatchCommand& c : (*current_)[static_cast<std::size_t>(p)].commands)
            emit(NetEvent::Type::Command, p, c.name, c.args);
    }
    flush_scripts(s_);
}

// ---------------------------------------------------------------------------------------------------------------------
// Going back.
// ---------------------------------------------------------------------------------------------------------------------

bool NetMatch::roll_back() {
    const std::uint64_t from = std::exchange(firstWrong_, kNever);
    if (from >= step_) return true;
    const auto after = std::find_if(shots_.begin(), shots_.end(), [from](const Shot& s) { return s.step > from; });
    if (after == shots_.begin()) {
        desynced(from, "the step " + std::to_string(from) + " was guessed wrong and cannot be taken back any more");
        return false;
    }
    const Shot& shot = *(after - 1);
    const std::uint64_t target = step_;
    if (holdStep_ > shot.step) {  // the change of scene is undone, and asked again if it still happens
        I_.hasPendingScene = false;
        holdStep_ = 0;
    }
    const Clock::time_point start = Clock::now();
    I_.audio.redo_from(shot.step);
    I_.audio.set_replaying(true);  // the restore then keeps the loops it would stop, for the replay to take up
    std::swap(I_.input, *framed_);
    RestoreOptions restore;
    restore.keepRecording = true;
    const bool inFrame = std::exchange(I_.inFrame, false);
    const Result<void> ok = I_.self->restore(*shot.snapshot, restore);
    I_.inFrame = inFrame;
    std::swap(I_.input, *framed_);
    restoreMs_ = since_ms(start);
    if (!ok) {
        I_.audio.set_replaying(false);
        desynced(from,
                 "the game cannot be taken back to step " + std::to_string(shot.step) + ": " + ok.error().message);
        return false;
    }
    step_ = shot.step;
    shots_.erase(after, shots_.end());  // taken on the wrong guess
    const Clock::time_point replay = Clock::now();
    {
        const Resimulation again(I_);
        replaying_ = true;
        while (step_ < target && holdStep_ == 0 && !s_.leaving) run_step(true);
        replaying_ = false;
    }
    replayMs_ = since_ms(replay);
    ++rollbacks_;
    const std::uint64_t replayed = step_ - std::min(step_, from);
    replayedSteps_ += step_ - std::min(step_, (after - 1)->step);
    longestRollback_ = std::max(longestRollback_, replayed);
    const double budget = I_.fixedDt * 1000.0;
    if (!warnedBudget_ && restoreMs_ + replayMs_ + stepMs_ > budget) {
        warnedBudget_ = true;
        FA_WARN("net",
                "a rollback does not fit in a frame of {:.1f} ms: restore {:.1f} ms, the steps played again {:.1f} ms, "
                "the frame's own step {:.1f} ms. Make the steps cheaper or the game smaller, or use lockstep",
                budget, restoreMs_, replayMs_, stepMs_);
    }
    return true;
}

// Only what can still be asked for is kept: a snapshot at or before the oldest step that may be wrong, the last few
// checkpoints (to name a difference) and the frames that either side may still need.
void NetMatch::trim() {
    // A step still to be played again is not settled.
    const std::uint64_t sure = std::min({confirmed(), step_, firstWrong_});
    if (!watching_) record(sure);  // before its frames are forgotten
    bool dropped = false;
    for (std::size_t i = 0; i + 1 < shots_.size() && shots_[i + 1].step <= sure;) {
        const bool checkpoint =
            shots_[i].step % kMatchHashEvery == 0 && shots_[i].step + kMatchHashEvery * kMatchCheckpoints >= step_;
        if (checkpoint) {
            ++i;
            continue;
        }
        spare_ = std::move(shots_[i].snapshot);
        shots_.erase(shots_.begin() + static_cast<std::ptrdiff_t>(i));
        dropped = true;
    }
    if (dropped && !shots_.empty())
        ScriptSnapshotAccess::forget_before(I_.scripts, snapshot_scripts(*shots_.front().snapshot));
    used_.erase(used_.begin(), used_.lower_bound(sure));
    // Going back starts at a snapshot, which may be some steps older than the step that was wrong: the frames of the
    // steps in between are read again.
    std::uint64_t replayable = sure;
    if (options_.mode == SessionMode::Rollback)
        for (const Shot& shot : shots_)
            if (shot.step <= sure) replayable = shot.step;
    for (int p = 0; p < options_.players; ++p) {
        Track& t = tracks_[static_cast<std::size_t>(p)];
        std::uint64_t keep = replayable;
        for (const auto& [id, r] : remotes_)
            if (r.player != p) keep = std::min(keep, r.acked[static_cast<std::size_t>(p)]);
        while (t.base < keep && t.frames.size() > 1) {  // the newest stays: the guess is made from it
            t.frames.pop_front();
            ++t.base;
        }
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// The other players.
// ---------------------------------------------------------------------------------------------------------------------

void NetMatch::watch_players() {
    const std::uint64_t now = s_.now();
    const std::uint64_t all = confirmed();
    for (int p = 0; p < options_.players; ++p) {
        Track& t = tracks_[static_cast<std::size_t>(p)];
        if (p == me_ || t.dropStep != kNever) continue;
        const std::uint64_t quiet = now - std::min(now, t.advancedUs);
        const bool holding = stalledSinceUs_ != 0 && t.have() == all;
        if (holding && quiet > kLagUs && (t.laggingToldUs == 0 || now - t.laggingToldUs > kLagAgainUs)) {
            t.laggingToldUs = now;
            s_.emit({NetEvent::Type::Lagging, static_cast<std::uint32_t>(p), kNullEntity, 0, {}});
            flush_scripts(s_);
        }
        if (!host()) continue;
        const bool gone = holding && options_.dropSeconds > 0 &&
                          static_cast<double>(quiet) > options_.dropSeconds * 1e6 &&
                          static_cast<double>(now - stalledSinceUs_) > options_.dropSeconds * 1e6;
        const bool behind = step_ > t.have() + kMaxMatchBehind;
        const bool deaf = not_taking(p);
        if (!gone && !behind && !deaf) continue;
        if (deaf)
            FA_WARN("net", "player {} is dropped from the match: it has not taken the others' inputs for {} steps", p,
                    kMaxMatchBehind);
        else
            FA_WARN("net", "player {} is dropped from the match: nothing of it for {:.1f} s", p,
                    static_cast<double>(quiet) / 1e6);
        const std::uint32_t peer = t.peer;
        drop_player(p, t.have());
        disconnect_player(peer, "dropped: too far behind the match");
    }
}

// Host: whether this player's machine leaves the others' inputs unacknowledged, which this one has to keep for it.
bool NetMatch::not_taking(int player) const {
    if (step_ <= kMaxMatchBehind) return false;
    const std::uint64_t oldest = step_ - kMaxMatchBehind;
    for (const auto& [id, r] : remotes_) {
        if (r.player != player) continue;
        for (int p = 0; p < options_.players; ++p)
            if (p != player &&
                r.acked[static_cast<std::size_t>(p)] < std::min(oldest, tracks_[static_cast<std::size_t>(p)].dropStep))
                return true;
    }
    return false;
}

// Host: a player that is no longer in the match leaves the session too.
void NetMatch::disconnect_player(std::uint32_t peer, const char* why) {
    s_.server->away.erase(peer);  // one that lost its connection is not taken back any more
    const auto it = s_.server->peers.find(peer);
    if (it == s_.server->peers.end()) {
        remotes_.erase(peer);
        return;
    }
    s_.links[it->second.link].transport->disconnect(it->second.remote, why);
    server_remove(s_, peer);  // some transports say nothing about a connection this end closed
}

void NetMatch::drop_player(int player, std::uint64_t from) {
    Track& t = tracks_[static_cast<std::size_t>(player)];
    if (t.dropStep != kNever) return;
    t.dropStep = from;
    if (t.have() > from && from >= t.base) t.frames.resize(static_cast<std::size_t>(from - t.base));
    const MatchFrame nothing{neutral_input(actions_.size()), {}};
    for (auto it = used_.lower_bound(from); it != used_.end() && it->first < step_; ++it) {
        // A step that has to say "it left" is played again even when the guess was right.
        if (it->first == from || !(it->second[static_cast<std::size_t>(player)] == nothing)) {
            firstWrong_ = std::min(firstWrong_, it->first);
            break;
        }
    }
    if (!host()) return;
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::MatchData));
    out.u8(static_cast<std::uint8_t>(Sub::Drop));
    out.u8(static_cast<std::uint8_t>(player));
    out.varuint(from);
    for (const auto& [id, r] : remotes_)
        if (r.player != player) send_to(id, out, Delivery::ReliableOrdered);
}

void NetMatch::player_left(std::uint32_t peer) {
    if (spectators_.erase(peer) > 0) return;
    const Remote* r = remote_of(peer);
    if (!r) return;
    const int player = r->player;
    remotes_.erase(peer);
    if (phase_ == Phase::Starting) {
        s_.lost("a player left while the match was starting");
        return;
    }
    drop_player(player, tracks_[static_cast<std::size_t>(player)].have());
}

bool NetMatch::can_return(std::uint32_t peer) const {
    return host() && phase_ == Phase::Running && !over_ && remotes_.contains(peer);
}

void NetMatch::player_back(std::uint32_t peer) {
    Remote* r = remote_of(peer);
    if (!r) return;
    r->heardUs = 0;
    tracks_[static_cast<std::size_t>(r->player)].advancedUs = s_.now();
    // Who left while it was away: said on a connection that was gone.
    for (int p = 0; p < options_.players; ++p) {
        const Track& t = tracks_[static_cast<std::size_t>(p)];
        if (t.dropStep == kNever || p == r->player) continue;
        BitWriter out;
        out.u8(static_cast<std::uint8_t>(Msg::MatchData));
        out.u8(static_cast<std::uint8_t>(Sub::Drop));
        out.u8(static_cast<std::uint8_t>(p));
        out.varuint(t.dropStep);
        send_to(peer, out, Delivery::ReliableOrdered);
    }
}

MatchHandover NetMatch::handover() const {
    MatchHandover out;
    out.options = options_;
    out.settled = logEnds_.size();
    for (int p = 0; p < options_.players; ++p)
        if (tracks_[static_cast<std::size_t>(p)].dropStep == kNever) out.players.push_back(p);
    out.logBytes = log_.size();
    out.complete = !logFull_;
    return out;
}

// ---------------------------------------------------------------------------------------------------------------------
// The wire.
// ---------------------------------------------------------------------------------------------------------------------

void NetMatch::send() {
    for (auto& [id, remote] : remotes_) send_inputs(id, remote);
    send_feed();
}

void NetMatch::send_inputs(std::uint32_t peer, Remote& remote) {
    const std::uint64_t now = s_.now();
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(host() ? Msg::MatchData : Msg::Match));
    out.u8(static_cast<std::uint8_t>(Sub::Inputs));
    out.varuint(step_);
    out.varuint((now / 1000) & 0xffffffffu);
    out.varuint(remote.theirSentMs);
    out.varuint(remote.heardUs != 0 ? (now - std::min(now, remote.heardUs)) / 1000 : 0);
    double others = 0;
    if (host())
        for (const auto& [id, r] : remotes_)
            if (id != peer) others = std::max(others, r.rttMs);
    out.varuint(static_cast<std::uint64_t>(std::clamp(others, 0.0, 60000.0)));
    for (int p = 0; p < options_.players; ++p) out.varuint(tracks_[static_cast<std::size_t>(p)].have());

    BitWriter blocks;
    int count = 0;
    for (int p = 0; p < options_.players; ++p) {
        // The host passes on everybody's but its own to whom it belongs; a client only sends its own.
        if (host() ? p == remote.player : p != me_) continue;
        const Track& t = tracks_[static_cast<std::size_t>(p)];
        const std::uint64_t first = std::max(remote.acked[static_cast<std::size_t>(p)], t.base);
        const std::uint64_t end = std::min(t.have(), t.dropStep);
        if (end <= first) continue;
        BitWriter frames;
        std::size_t n = 0;
        const InputState* previous = nullptr;
        while (first + n < end && n < kMatchFramesPerBlock && (n == 0 || frames.byte_size() < kMatchPacketBytes)) {
            const MatchFrame& f = *t.at(first + n);
            encode_input(frames, f.input, previous);
            previous = &f.input;
            frames.varuint(f.commands.size());
            for (const MatchCommand& c : f.commands) {
                frames.str(c.name);
                frames.str(c.args);
            }
            ++n;
        }
        blocks.u8(static_cast<std::uint8_t>(p));
        blocks.varuint(first);
        blocks.varuint(n);
        blocks.raw(frames.data(), frames.bit_size());
        ++count;
    }
    out.u8(static_cast<std::uint8_t>(count));
    out.raw(blocks.data(), blocks.bit_size());
    send_to(peer, out, Delivery::Unreliable);
}

void NetMatch::receive_inputs(std::uint32_t peer, Remote& remote, BitReader& in) {
    const auto bad = [&](const char* what) {
        if (!host()) return s_.lost(std::string("the host sent ") + what);
        FA_WARN("net", "player {} is dropped from the match: it sent {}", remote.player, what);
        disconnect_player(peer, what);  // `remote` is gone after it
    };
    const std::uint64_t theirStep = in.count(kMaxInputSeq);
    const std::uint32_t sentMs = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const std::uint32_t echoMs = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const std::uint64_t heldMs = in.count(kMaxInputSeq);
    const std::uint64_t otherRtt = in.count(60000);
    std::array<std::uint64_t, kMaxPlayers> have{};
    for (int p = 0; p < options_.players; ++p) have[static_cast<std::size_t>(p)] = in.count(kMaxInputSeq);
    const int count = in.u8();
    if (!in.ok() || count > options_.players) return bad("inputs that cannot be read");
    const std::uint64_t now = s_.now();
    for (int b = 0; b < count; ++b) {
        const int player = in.u8();
        const std::uint64_t first = in.count(kMaxInputSeq);
        const std::uint64_t n = in.count(kMatchFramesPerBlock);
        if (!in.ok() || player >= options_.players || (host() ? player != remote.player : player == me_))
            return bad("inputs of a player that is not its own");
        if (first + n > step_ + kMaxMatchAhead) return bad("inputs too far ahead of the match");
        Track& t = tracks_[static_cast<std::size_t>(player)];
        InputState previous;
        for (std::uint64_t i = 0; i < n; ++i) {
            MatchFrame f;
            if (!decode_input(in, f.input, i == 0 ? nullptr : &previous, actions_.size()))
                return bad("an input that cannot be read");
            const std::uint64_t commands = in.count(kMaxCommandsPerStep);
            for (std::uint64_t c = 0; in.ok() && c < commands; ++c) {
                MatchCommand command;
                command.name = in.str(kMaxCommandName);
                command.args = in.str(kMaxCommandBytes);
                f.commands.push_back(std::move(command));
            }
            if (!in.ok()) return bad("a command that cannot be read");
            previous = f.input;
            const std::uint64_t step = first + i;
            if (step != t.have() || step >= t.dropStep) continue;  // had, or a gap: it comes again
            if (step < step_) {
                const auto used = used_.find(step);
                if (used != used_.end() && !(used->second[static_cast<std::size_t>(player)] == f))
                    firstWrong_ = std::min(firstWrong_, step);
            }
            t.frames.push_back(std::move(f));
            t.advancedUs = now;
        }
    }
    remote.step = std::max(remote.step, theirStep);
    remote.theirSentMs = sentMs;
    remote.heardUs = now;
    remote.otherRttMs = static_cast<double>(otherRtt);
    for (int p = 0; p < options_.players; ++p) {
        const std::size_t i = static_cast<std::size_t>(p);
        remote.acked[i] = std::max(remote.acked[i], std::min(have[i], tracks_[i].have()));
    }
    if (echoMs != 0) {
        const std::uint32_t nowMs = static_cast<std::uint32_t>((now / 1000) & 0xffffffffu);
        const std::uint32_t rtt = nowMs - echoMs - static_cast<std::uint32_t>(std::min<std::uint64_t>(heldMs, 60000));
        if (rtt <= 60000) remote.rttMs = remote.rttMs < 0 ? rtt : remote.rttMs * 0.875 + rtt * 0.125;
    }
}

void NetMatch::message(std::uint32_t peer, BitReader& in) {
    const Sub sub = static_cast<Sub>(in.u8());
    if (!in.ok()) return;
    if (watching_) {
        if (sub == Sub::Watch && phase_ == Phase::Waiting) watch_message(in);
        if (sub == Sub::Feed && phase_ != Phase::Waiting) feed_message(in);
        return;
    }
    if (sub == Sub::Start) {
        if (!host() && phase_ == Phase::Waiting) start_message(in);
        return;
    }
    if (const auto it = spectators_.find(peer); host() && it != spectators_.end()) {
        const std::uint64_t have = in.count(kMaxInputSeq);
        if (sub == Sub::FeedAck && in.ok()) it->second.acked = std::clamp(have, it->second.acked, it->second.sent);
        return;
    }
    if (phase_ != Phase::Running) return;  // ahead of this machine's start: it is sent again
    Remote* remote = remote_of(host() ? peer : 0);
    if (!remote) return;
    switch (sub) {
        case Sub::Inputs: return receive_inputs(peer, *remote, in);
        case Sub::Drop: {
            const int player = in.u8();
            const std::uint64_t from = in.count(kMaxInputSeq);
            if (!host() && in.ok() && player < options_.players && player != me_) drop_player(player, from);
            return;
        }
        case Sub::Hash: return hash_message(peer, in);
        case Sub::DesyncAsk: return desync_ask(in);
        case Sub::DesyncDump: return desync_dump(peer, in);
        case Sub::DesyncResult: return desync_result(in);
        default: return;
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// What the game asks.
// ---------------------------------------------------------------------------------------------------------------------

Result<void> NetMatch::command(std::string_view name, const Json& args) {
    if (name.empty() || name.size() > kMaxCommandName)
        return Error{"a command needs a name of 1 to " + std::to_string(kMaxCommandName) + " bytes", ""};
    if (phase_ != Phase::Running)
        return Error{"the match has not started", "Wait for game.on('netStart'), or for net.info().match.running."};
    if (watching_) return Error{"a spectator does not play, and neither does a recording", ""};
    if (inStep_)
        return Error{"net.command says what this machine's player chose, and a step of the match runs on every machine",
                     "Call it from game.on('netSample', ...), which runs on this machine only."};
    std::string text = args.dump(-1, ' ', false, Json::error_handler_t::replace);
    if (text.size() > kMaxCommandBytes)
        return Error{"the arguments of '" + std::string(name) + "' take " + std::to_string(text.size()) +
                         " bytes, more than " + std::to_string(kMaxCommandBytes),
                     "Send what was chosen (ids and a point), not the state: every machine already has it."};
    if (queued_.size() >= kMaxQueuedCommands)
        return Error{"there are already " + std::to_string(kMaxQueuedCommands) + " commands waiting to be sent",
                     "Send one command for many units, not one for each."};
    queued_.push_back({std::string(name), std::move(text)});
    return {};
}

std::vector<std::uint32_t> NetMatch::others() const {
    std::vector<std::uint32_t> out;
    for (int p = 1; p < options_.players; ++p)
        if (step_ < tracks_[static_cast<std::size_t>(p)].dropStep) out.push_back(static_cast<std::uint32_t>(p));
    return out;
}

Json NetMatch::info() const {
    const std::uint64_t all = confirmed();
    Json dropped = Json::array();
    for (int p = 0; p < options_.players; ++p)
        if (tracks_[static_cast<std::size_t>(p)].dropStep != kNever) dropped.push_back(p);
    Json out = Json::object({{"mode", options_.mode == SessionMode::Rollback ? "rollback" : "lockstep"},
                             {"running", phase_ == Phase::Running},
                             {"player", me_},
                             {"players", options_.players},
                             {"inputDelay", delay_},
                             {"step", step_},
                             {"confirmed", std::min(all, step_)},
                             {"dropped", std::move(dropped)}});
    if (watching_) {
        out["spectating"] = true;
        out["received"] = static_cast<std::uint64_t>(logEnds_.size());
    } else if (!spectators_.empty()) {
        out["spectators"] = static_cast<std::uint64_t>(spectators_.size());
    }
    if (options_.mode == SessionMode::Rollback && !watching_) {
        out["maxRollback"] = options_.maxRollback;
        out["rollbacks"] = rollbacks_;
        out["replayedSteps"] = replayedSteps_;
        out["longestRollback"] = longestRollback_;
        out["skippedSteps"] = skipped_;
        out["restoreMs"] = tenths(restoreMs_);
        out["replayMs"] = tenths(replayMs_);
        out["captureMs"] = tenths(captureMs_);
    }
    out["extraSteps"] = extra_;
    out["stalls"] = stalls_;
    out["stepMs"] = tenths(stepMs_);
    if (!desync_.empty()) {
        out["desync"] = desync_;
        out["desyncStep"] = desyncStep_;
    }
    return out;
}

}  // namespace fa::net
