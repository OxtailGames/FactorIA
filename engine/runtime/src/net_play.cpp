// Several players of one game in one process (fa/runtime/net_play.h).
#include "fa/runtime/net_play.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <utility>

#include "engine_impl.h"
#include "fa/core/command.h"
#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/serialize.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
#include "fa/script/script.h"
#include "net_internal.h"

namespace fa::net {

namespace {

constexpr std::size_t kMaxLogged = 20;  // distinct warnings and errors kept per machine

const char* mode_name(SessionMode mode) {
    switch (mode) {
        case SessionMode::Rollback: return "rollback";
        case SessionMode::Lockstep: return "lockstep";
        case SessionMode::Replicate: break;
    }
    return "replicate";
}

bool read_value(Engine& engine, Entity e, const NetField& field, Json& out) {
    World& world = engine.world();
    if (field.script()) return engine.scripts().instance_field(e, field.name, out);
    const void* component = world.get(e, *field.type);
    if (!component) return false;
    out = field_to_json(*field.field, component);
    // Positions are compared as absolute ones: two machines may have moved their floating origin differently.
    if (field.name == "position" && field.type->name == "Transform" && world.parent(e) == kNullEntity &&
        out.is_array()) {
        const DVec3 origin = world.origin();
        const double add[3] = {origin.x, origin.y, origin.z};
        for (std::size_t i = 0; i < out.size() && i < 3; ++i)
            if (out[i].is_number()) out[i] = out[i].get<double>() + add[i];
    }
    return true;
}

// Every number inside a value, in order; at most 16 (a vector, a color, a small array).
void numbers_of(const Json& value, std::vector<double>& out) {
    if (out.size() >= 16) return;
    if (value.is_number()) {
        out.push_back(value.get<double>());
    } else if (value.is_array() || value.is_object()) {
        for (const Json& v : value) numbers_of(v, out);
    }
}

// The entities of `engine` that are drawn and not replicated, as their names, leaving out the ids in `skip`.
std::vector<std::pair<std::string, std::string>> drawn_alone(Engine& engine, const std::set<std::string>& skip) {
    World& world = engine.world();
    std::map<std::string, std::string> found;  // id -> name
    const auto add = [&](Entity e) {
        if (world.get<Networked>(e)) return;
        const std::string& id = world.id_of(e);
        if (!skip.contains(id)) found.emplace(id, world.info(e).name);
    };
    world.each<Sprite>([&](Entity e, Sprite&) { add(e); });
    world.each<Text>([&](Entity e, Text&) { add(e); });
    world.each<MeshRenderer>([&](Entity e, MeshRenderer&) { add(e); });
    return {found.begin(), found.end()};
}

// Whether `got` is what the server had at some time of `seen`: a number within their range (a client draws between two of
// them), anything else equal to one.
bool within(const Json& got, const std::vector<const Json*>& seen, double tolerance, bool angle) {
    if (got.is_number()) {
        const double value = got.get<double>();
        const double slack = std::max(tolerance, 1e-4 * std::max(1.0, std::abs(value)));
        double low = 0, high = 0;
        bool any = false;
        for (const Json* s : seen) {
            if (!s->is_number()) continue;
            const double v = s->get<double>();
            if (angle && std::abs(std::remainder(value - v, 360.0)) <= slack) return true;
            low = any ? std::min(low, v) : v;
            high = any ? std::max(high, v) : v;
            any = true;
        }
        return any && value >= low - slack && value <= high + slack;
    }
    if (got.is_array() || got.is_object()) {
        std::vector<const Json*> same;
        for (const Json* s : seen)
            if (s->type() == got.type() && s->size() == got.size()) same.push_back(s);
        if (same.empty()) return false;
        std::vector<const Json*> part;
        if (got.is_array()) {
            for (std::size_t i = 0; i < got.size(); ++i) {
                part.clear();
                for (const Json* s : same) part.push_back(&(*s)[i]);
                if (!within(got[i], part, tolerance, angle)) return false;
            }
            return true;
        }
        for (const auto& [key, value] : got.items()) {
            part.clear();
            for (const Json* s : same)
                if (const auto it = s->find(key); it != s->end()) part.push_back(&*it);
            if (!within(value, part, tolerance, angle)) return false;
        }
        return true;
    }
    return std::any_of(seen.begin(), seen.end(), [&got](const Json* s) { return *s == got; });
}

// Three decimals, so that a report reads and does not show the last bits of a float.
Json rounded_values(const Json& value) {
    if (value.is_number_float()) return std::round(value.get<double>() * 1000.0) / 1000.0;
    if (value.is_array() || value.is_object()) {
        Json out = value;
        for (auto& part : out) part = rounded_values(part);
        return out;
    }
    return value;
}

}  // namespace

Result<void> net_play_options_error(const NetPlayOptions& o) {
    if (o.clients < 1 || o.clients > kNetPlayMaxClients)
        return make_error(std::format("/clients: 1 to {} clients, got {}.", kNetPlayMaxClients, o.clients),
                          "The server plays too: 1 client is a game of two.");
    if (!o.mode.empty() && o.mode != "replicate" && o.mode != "rollback" && o.mode != "lockstep")
        return make_error(std::format("/mode: \"{}\" is not a mode of a session.", o.mode),
                          "Use \"replicate\", \"rollback\" or \"lockstep\".");
    if ((o.mode == "rollback" || o.mode == "lockstep") && o.clients > kNetPlayMaxMatchClients)
        return make_error(std::format("/clients: a {} match has at most {} players, so {} clients at most, got {}.",
                                      o.mode, kNetPlayMaxMatchClients + 1, kNetPlayMaxMatchClients, o.clients),
                          "Ask for fewer clients.");
    const auto outside = [](double v, double max) { return !(v >= 0.0 && v <= max); };
    if (outside(o.delayMs, kNetPlayMaxDelayMs))
        return make_error(std::format("/net/delayMs: 0 to {} milliseconds.", kNetPlayMaxDelayMs),
                          "It is the delay one way; 50 is a good connection.");
    if (outside(o.jitterMs, kNetPlayMaxDelayMs))
        return make_error(std::format("/net/jitterMs: 0 to {} milliseconds.", kNetPlayMaxDelayMs),
                          "10 is usual on wifi.");
    if (outside(o.loss, kNetPlayMaxLoss))
        return make_error(std::format("/net/loss: a chance from 0 to {}.", kNetPlayMaxLoss), "0.02 is a bad wifi.");
    return {};
}

NetPlaySession::NetPlaySession(Engine& server, const NetPlayOptions& options)
    : server_(server), options_(options), clockUs_(std::make_shared<std::uint64_t>(1'000'000)),
      logged_(static_cast<std::size_t>(options.clients) + 1) {}

Result<std::unique_ptr<NetPlaySession>> NetPlaySession::start(Engine& server, const NetPlayOptions& options) {
    if (auto ok = net_play_options_error(options); !ok) return ok.error();
    Replication& host = Replication::of(server);
    if (host.role() != SessionRole::Off || host.harnessed())
        return make_error("this engine is already in a session", "Call net.leave (or close the other one) first.");
    std::unique_ptr<NetPlaySession> session(new NetPlaySession(server, options));
    for (const auto& [id, name] : drawn_alone(server, {})) session->loaded_.insert(id);

    std::vector<std::unique_ptr<Transport>> serverEnds;
    for (int i = 0; i < options.clients; ++i) {
        auto [a, b] = make_memory_pair();
        serverEnds.push_back(std::move(a));
        session->clientEnds_.push_back(std::move(b));
    }
    const std::shared_ptr<std::uint64_t> clock = session->clockUs_;
    host.set_clock([clock] { return *clock; });
    host.set_harness(std::move(serverEnds), options.clients + 1);

    const Engine::Impl& game = server.runtime_impl();
    for (int i = 0; i < options.clients; ++i) {
        EngineConfig config = game.cfg;
        config.headless = true;
        config.graphics = false;  // one engine of a process holds graphics: the server, when the run takes pictures
        config.audioDevice = false;
        config.hotReload = false;
        config.hotReloadAssets = false;
        config.editorMode = false;
        config.memoryStorage = true;
        config.renderMode = RenderMode::OnDemand;
        config.dedicatedServer = false;
        config.traceLoads = false;
        config.loadOrderSink = nullptr;
        config.scriptDebugger = nullptr;
        config.inputReplayPath.clear();
        config.scriptErrorLabel = std::format("client {}: ", i + 1);
        if (!game.sceneFromJson && !game.currentScene.empty()) {
            config.scene = game.currentScene;
            config.sceneProps = game.sceneProps;
        }
        auto engine = std::make_unique<Engine>();
        std::string error;
        bool up = false;
        session->run_as(i + 1, [&] { up = engine->init(config, nullptr, &error); });
        if (!up)
            return make_error(std::format("client {} did not start: {}", i + 1, error),
                              "The clients load the same project and scene as the server.");
        Replication& joiner = Replication::of(*engine);
        joiner.set_clock([clock] { return *clock; });
        joiner.set_harness({}, options.clients + 1);
        const Conditions link{options.delayMs, options.jitterMs, options.loss};
        engine->net_hub().simulate(link, options.seed + static_cast<std::uint64_t>(i));
        session->clients_.push_back(std::move(engine));
    }
    return session;
}

NetPlaySession::~NetPlaySession() {
    for (std::unique_ptr<Engine>& client : clients_) {
        Replication::of(*client).leave("the test session ended");
        client->shutdown();
    }
    Replication& host = Replication::of(server_);
    host.leave("the test session ended");
    host.end_harness();
    host.set_clock({});
}

Engine& NetPlaySession::client(int n) { return *clients_.at(static_cast<std::size_t>(n - 1)); }

void NetPlaySession::run_as(int who, const std::function<void()>& work) {
    const std::vector<LogEntry> last = recent_logs(1);
    logSeq_ = last.empty() ? 0 : last.back().seq;
    work();
    std::vector<std::string>& mine = logged_[static_cast<std::size_t>(who)];
    for (const LogEntry& entry : recent_logs(200, LogLevel::Warn, logSeq_)) {
        std::string line = std::format("{} {}: {}", log_level_name(entry.level), entry.category, entry.message);
        if (mine.size() < kMaxLogged && std::find(mine.begin(), mine.end(), line) == mine.end())
            mine.push_back(std::move(line));
    }
}

Result<void> NetPlaySession::connect(const std::function<void()>& stepServer) {
    Replication& host = Replication::of(server_);
    for (int i = 0; stepServer && i < kWarmupSteps && host.role() == SessionRole::Off; ++i) run_as(0, stepServer);
    if (host.role() == SessionRole::Off) {
        if (!host.harness_asked().is_null())
            return make_error("the game's own net.host failed: " +
                                  (logged(0).empty() ? std::string("see the log") : logged(0).back()),
                              "Fix the call, or the number of clients it does not fit.");
        Json args = Json::object();
        if (!options_.mode.empty()) args["mode"] = options_.mode;
        if (!options_.mode.empty() && options_.mode != "replicate") args["players"] = options_.clients + 1;
        std::string failure, hint;
        run_as(0, [&] {
            try {
                host_session(server_, args);
            } catch (const CommandError& error) {
                failure = error.what();
                hint = error.hint;
            }
        });
        if (!failure.empty()) return make_error(failure, hint);
        notes_.push_back(std::format("The game did not call net.host when it started, so the run hosted it (mode {}).",
                                     mode_name(host.mode())));
    } else {
        hostedByGame_ = true;
        if (!options_.mode.empty() && options_.mode != mode_name(host.mode()))
            notes_.push_back(std::format("The game's own net.host says mode {}, so mode {} was not used.",
                                         mode_name(host.mode()), options_.mode));
        const Json asked = host.harness_asked();
        if (host.mode() != SessionMode::Replicate && asked.is_object() && asked["players"].is_number() &&
            asked["players"].get<double>() != options_.clients + 1)
            notes_.push_back(std::format("The match has {} players (the server and the clients), not the {} the game "
                                         "asked for.",
                                         options_.clients + 1, asked["players"].dump()));
    }
    if (host.role() != SessionRole::Server)
        return make_error("the server engine is not the server of the session",
                          "The game calls net.join on the machine that should host.");
    mode_ = mode_name(host.mode());
    for (std::size_t i = 0; i < clients_.size(); ++i) {
        Result<void> joined;
        run_as(static_cast<int>(i) + 1,
               [&] { joined = Replication::of(*clients_[i]).join(std::move(clientEnds_[i])); });
        if (!joined)
            return make_error(std::format("client {} could not join: {}", i + 1, joined.error().message),
                              joined.error().hint);
    }
    return {};
}

void NetPlaySession::advance(double seconds) {
    *clockUs_ += static_cast<std::uint64_t>(std::llround(std::max(0.0, seconds) * 1'000'000.0));
}

void NetPlaySession::clean_network() {
    for (int who = 1; who <= clients(); ++who)  // the round trip to report is that of the network the game played on
        played_.push_back(status(who).value("rttMs", Json(0)));
    for (std::unique_ptr<Engine>& client : clients_) client->net_hub().simulate({}, 0);
}

std::string NetPlaySession::mode() const { return mode_; }

void NetPlaySession::sample() {
    Replication::State& s = *Replication::of(server_).s_;
    if (!s.server || s.match) return;
    World& world = server_.world();
    for (const auto& [netId, entity] : s.server->entities) {
        if (!world.alive(entity.e)) continue;
        for (std::size_t i = 0; i < entity.fields.size(); ++i) {
            const NetField& field = entity.fields[i];
            Json value;
            if (!read_value(server_, entity.e, field, value)) continue;
            Sampled& seen = history_[{netId, i}];
            seen.entity = world.id_of(entity.e);
            seen.field = field.key();
            seen.tolerance = field.step > 0 ? static_cast<double>(field.step) * 1.5 : 1e-3;
            seen.values.push_back(std::move(value));
            if (seen.values.size() > kNetPlayHistory) seen.values.pop_front();
        }
    }
}

void NetPlaySession::watch() {
    Replication::State& s = *Replication::of(server_).s_;
    if (!s.server || s.match) return;
    World& world = server_.world();
    for (const auto& [netId, entity] : s.server->entities) {
        if (!world.alive(entity.e)) continue;
        for (std::size_t i = 0; i < entity.fields.size() && i < entity.values.size(); ++i) {
            const NetField& field = entity.fields[i];
            Json value;
            if (!read_value(server_, entity.e, field, value)) continue;
            Watched& seen = watched_[{netId, i}];
            if (seen.samples == 0) {
                seen.entity = world.id_of(entity.e);
                seen.name = world.info(entity.e).name;
                seen.field = field.key();
                seen.step = static_cast<double>(field.step);
            } else if (value != seen.last) {
                ++seen.changes;
            }
            ++seen.samples;
            seen.bytes = (entity.values[i].sentBits + 7) / 8;
            std::vector<double> numbers;
            numbers_of(value, numbers);
            for (std::size_t n = 0; n < numbers.size(); ++n) {
                if (n >= seen.low.size()) {
                    seen.low.push_back(numbers[n]);
                    seen.high.push_back(numbers[n]);
                }
                seen.low[n] = std::min(seen.low[n], numbers[n]);
                seen.high[n] = std::max(seen.high[n], numbers[n]);
            }
            seen.last = std::move(value);
        }
    }
}

Json NetPlaySession::traffic(double seconds) const {
    if (watched_.empty()) return Json::object();
    Json entities = Json::array();
    std::uint32_t current = 0;
    for (const auto& [key, seen] : watched_) {  // by net id: the fields of an entity are together
        if (entities.empty() || key.first != current) {
            current = key.first;
            entities.push_back(Json::object({{"entity", seen.entity}, {"fields", Json::array()}}));
            if (!seen.name.empty()) entities.back()["name"] = seen.name;
        }
        double range = 0;
        for (std::size_t n = 0; n < seen.low.size(); ++n) range = std::max(range, seen.high[n] - seen.low[n]);
        entities.back()["fields"].push_back(Json::object({{"field", seen.field},
                                                          {"bytes", seen.bytes},
                                                          {"samples", seen.samples},
                                                          {"changes", seen.changes},
                                                          {"range", std::round(range * 1e4) / 1e4},
                                                          {"step", std::round(seen.step * 1e5) / 1e5}}));
    }
    // What the server drew alone: more of a name than any client has.
    std::map<std::string, int> server, most;
    for (const auto& [id, name] : drawn_alone(server_, loaded_)) ++server[name];
    for (const auto& client : clients_) {
        std::map<std::string, int> here;
        for (const auto& [id, name] : drawn_alone(*client, loaded_)) ++here[name];
        for (const auto& [name, count] : here) most[name] = std::max(most[name], count);
    }
    Json unseen = Json::array();
    for (const auto& [name, count] : server) {
        const int missing = count - (most.contains(name) ? most.at(name) : 0);
        if (missing > 0 && unseen.size() < 20) unseen.push_back(Json::object({{"name", name}, {"count", missing}}));
    }
    return Json::object({{"seconds", std::round(seconds * 1000) / 1000},
                         {"clients", clients()},
                         {"entities", std::move(entities)},
                         {"unseen", std::move(unseen)}});
}

Json NetPlaySession::differences(std::size_t perClient, std::vector<std::size_t>* totals) const {
    Json out = Json::array();
    if (totals) totals->assign(clients_.size(), 0);
    Replication::State& s = *Replication::of(server_).s_;
    if (!s.server || s.match) return out;
    for (std::size_t c = 0; c < clients_.size(); ++c) {
        Engine& engine = *clients_[c];
        const Replication::State& them = *Replication::of(engine).s_;
        if (!them.client || !them.client->joined) continue;  // status() says it never joined
        const auto peer = s.server->peers.find(them.client->localPeer);
        if (peer == s.server->peers.end()) continue;
        std::size_t found = 0;
        const auto add = [&](Json entry) {
            if (found++ < perClient) out.push_back(std::move(entry));
        };
        const int who = static_cast<int>(c) + 1;
        for (const auto& [netId, entity] : s.server->entities) {
            if (!server_.world().alive(entity.e)) continue;
            const auto told = peer->second.entities.find(netId);
            if (told == peer->second.entities.end() || !told->second.relevant) continue;  // not this client's to see
            const auto remote = them.client->remotes.find(netId);
            if (remote == them.client->remotes.end() || !engine.world().alive(remote->second.e)) {
                add(Json::object({{"client", who}, {"entity", server_.world().id_of(entity.e)}, {"missing", true}}));
                continue;
            }
            for (std::size_t i = 0; i < entity.fields.size(); ++i) {
                const auto seen = history_.find({netId, i});
                if (seen == history_.end() || seen->second.values.empty()) continue;
                const Sampled& server = seen->second;
                Json got;
                if (!read_value(engine, remote->second.e, entity.fields[i], got)) {
                    add(Json::object(
                        {{"client", who}, {"entity", server.entity}, {"field", server.field}, {"missing", true}}));
                    continue;
                }
                std::vector<const Json*> values;
                for (const Json& v : server.values) values.push_back(&v);
                if (within(got, values, server.tolerance, entity.fields[i].name == "rotation")) continue;
                add(Json::object({{"client", who},
                                  {"entity", server.entity},
                                  {"field", server.field},
                                  {"serverValue", rounded_values(server.values.back())},
                                  {"clientValue", rounded_values(got)}}));
            }
        }
        for (const auto& [netId, remote] : them.client->remotes)
            if (remote.relevant && engine.world().alive(remote.e) && !s.server->entities.contains(netId))
                add(Json::object({{"client", who}, {"entity", engine.world().id_of(remote.e)}, {"extra", true}}));
        if (totals) (*totals)[c] = found;
    }
    return out;
}

Json NetPlaySession::describe() const {
    return Json::object({{"clients", clients()},
                         {"mode", mode()},
                         {"delayMs", options_.delayMs},
                         {"jitterMs", options_.jitterMs},
                         {"loss", options_.loss},
                         {"hostedBy", hostedByGame_ ? "game" : "harness"},
                         {"notes", notes_}});
}

Json NetPlaySession::status(int who) const {
    Engine& engine = who == 0 ? server_ : *clients_.at(static_cast<std::size_t>(who - 1));
    const Replication& session = Replication::of(engine);
    const Json info = session.info();
    const bool joined = session.role() == SessionRole::Server || session.joined() || session.match_running();
    Json out = Json::object({{"client", who}, {"joined", joined}});
    if (who > 0 && static_cast<std::size_t>(who) <= played_.size())
        out["rttMs"] = played_[static_cast<std::size_t>(who - 1)];
    else if (info.contains("rttMs"))
        out["rttMs"] = rounded_values(info["rttMs"]);
    if (const auto it = info.find("prediction"); it != info.end() && it->contains("corrections"))
        out["corrections"] = (*it)["corrections"];
    if (const auto it = info.find("match"); it != info.end())
        for (const char* key : {"rollbacks", "stalls", "step", "desync", "desyncStep"})
            if (it->contains(key)) out[key] = (*it)[key];
    if (info.contains("disconnected")) out["disconnected"] = info["disconnected"];
    return out;
}

std::string NetPlaySession::desync() const {
    for (int who = 0; who <= clients(); ++who) {
        const Json status_ = status(who);
        if (const auto it = status_.find("desync"); it != status_.end() && it->is_string()) {
            const std::string text = it->get<std::string>();
            if (!text.empty()) return text;
        }
        // A match that stops for it closes the session: then only the reason is left.
        if (const auto it = status_.find("disconnected"); it != status_.end() && it->is_string()) {
            const std::string text = it->get<std::string>();
            if (text.find("do not agree") != std::string::npos) return text;
        }
    }
    return {};
}

namespace {

Result<NetPlayOptions> test_options(const Json& args) {
    NetPlayOptions options;
    options.clients = 1;
    static const std::vector<std::string> names = {"clients", "mode", "delayMs", "jitterMs", "loss", "seed"};
    for (const auto& [key, value] : args.items()) {
        if (key == "op" || value.is_null()) continue;
        if (std::find(names.begin(), names.end(), key) == names.end())
            return make_error(std::format("net.testSession: '{}' is not an option. {}", key, did_you_mean(key, names)),
                              "It takes clients, mode, delayMs, jitterMs, loss and seed.");
        if (key == "mode") {
            if (!value.is_string()) return make_error("net.testSession: /mode: must be a string");
            options.mode = value.get<std::string>();
            continue;
        }
        if (!value.is_number()) return make_error(std::format("net.testSession: /{}: must be a number", key));
        const double number = value.get<double>();
        if (key == "clients") {
            if (!(number >= 1 && number <= kNetPlayMaxClients) || number != std::floor(number))
                return make_error(
                    std::format("net.testSession: /clients: must be a whole number from 1 to {}", kNetPlayMaxClients),
                    "The server plays too: 1 client is a game of two.");
            options.clients = static_cast<int>(number);
        } else if (key == "seed") {
            options.seed = static_cast<std::uint64_t>(std::clamp(number, 0.0, 9e15));
        } else {
            (key == "delayMs" ? options.delayMs : key == "jitterMs" ? options.jitterMs : options.loss) = number;
        }
    }
    if (auto ok = net_play_options_error(options); !ok)
        return make_error("net.testSession: " + ok.error().message, ok.error().hint);
    return options;
}

}  // namespace

Result<Json> net_play_test(Engine& server, const Json& args) {
    std::shared_ptr<NetPlaySession>& session = server.runtime_impl().testPlay;
    const std::string op = args.value("op", std::string());
    if (op == "start") {
        if (session) return make_error("a test session is already open", "Call close() on it: a test has one.");
        auto options = test_options(args);
        if (!options) return options.error();
        auto made = NetPlaySession::start(server, *options);
        if (!made) return made.error();
        session = std::move(made.value());
        return Json(nullptr);
    }
    if (op == "close") {
        session.reset();
        return Json(nullptr);
    }
    if (!session) return make_error("the test session is closed", "Make another one with net.testSession().");
    if (op == "hosted") return Json(Replication::of(server).role() != SessionRole::Off);
    if (op == "connect") {
        if (auto ok = session->connect(nullptr); !ok) {
            session.reset();
            return ok.error();
        }
        return session->describe();
    }
    if (op == "step") {
        for (int who = 1; who <= session->clients(); ++who)
            session->run_as(who, [&] { session->client(who).step_frames(1); });
        session->advance(server.fixed_dt());
        session->sample();
        return Json(nullptr);
    }
    if (op == "differences") return session->differences();

    const Json number = args.value("client", Json(nullptr));
    const double which = number.is_number() ? number.get<double>() : -1.0;
    const int lowest = op == "status" ? 0 : 1;
    if (!(which >= lowest && which <= session->clients()) || which != std::floor(which))
        return make_error(std::format("client {} is not in this session", number.dump()),
                          std::format("Its clients are 1 to {}.", session->clients()));
    const int who = static_cast<int>(which);
    if (op == "status") return session->status(who);
    Engine& engine = session->client(who);
    if (op == "press" || op == "release") {
        const std::string action = args.value("action", std::string());
        if (!engine.input().has_action(action))
            return make_error(std::format("unknown input action '{}'", action),
                              did_you_mean(action, engine.input().action_names()));
        engine.input().set_action_override(action, op == "press");
        return Json(nullptr);
    }
    if (op == "get") {
        const std::string id = args.value("entity", std::string());
        const Entity e = engine.world().find(id);
        if (!engine.world().alive(e)) return Json(nullptr);
        return entity_to_json(engine.world(), e);
    }
    return make_error(std::format("net.testSession has no operation '{}'", op));
}

}  // namespace fa::net
