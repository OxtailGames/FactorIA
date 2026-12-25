#include "net_lobby.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <deque>
#include <memory>
#include <optional>
#include <thread>

#include "fa/core/crypto.h"
#include "fa/core/strings.h"
#include "fa/platform/net/relay.h"
#include "fa/platform/net/udp_transport.h"
#include "fa/platform/net/websocket_transport.h"
#include "fa/runtime/replication.h"
#include "fa/services/lobby.h"
#include "fa/services/network.h"
#include "net_internal.h"

namespace fa::net {

namespace {

constexpr u64 kReplyUs = 10'000'000;  // an answer, the connection included
constexpr u64 kRoomUs = 15'000'000;   // a relay's room for the game being started
constexpr u64 kIdleUs = 30'000'000;   // a connection nobody uses is closed

Json refusal(const char* code, std::string message, std::string hint = {}) {
    Json out = Json::object({{"op", "error"}, {"code", code}, {"message", std::move(message)}});
    if (!hint.empty()) out["hint"] = std::move(hint);
    return out;
}

std::string string_of(const Json& object, const char* key) {
    const auto it = object.find(key);
    return it != object.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// A whole number of what arrived; `fallback` when it is anything else.
std::uint32_t id_of(const Json& object, const char* key, std::uint32_t fallback = 0) {
    const auto it = object.find(key);
    if (it == object.end() || !it->is_number_unsigned()) return fallback;
    return static_cast<std::uint32_t>(std::min<std::uint64_t>(it->get<std::uint64_t>(), 0xffffffffU));
}

// Whether `text` can be an invitation: what a lobby server or a platform gave, short and printable.
bool is_invite(const std::string& text) { return lobby::good_text(text, lobby::kMaxInviteBytes); }

// The arguments of each operation: "name:type", type s(tring), n(umber), b(oolean), o(bject).
struct Operation {
    const char* name;
    std::vector<std::pair<const char*, char>> args;
};
const std::vector<Operation>& operations() {
    static const std::vector<Operation> list = {
        {"create",
         {{"name", 's'},
          {"maxPlayers", 'n'},
          {"public", 'b'},
          {"data", 'o'},
          {"player", 's'},
          {"memberData", 'o'},
          {"server", 's'},
          {"token", 's'}}},
        {"list", {{"filter", 'o'}, {"limit", 'n'}, {"server", 's'}}},
        {"join", {{"id", 'n'}, {"code", 's'}, {"invite", 's'}, {"player", 's'}, {"memberData", 'o'}, {"server", 's'}}},
        {"quick_match",
         {{"data", 'o'}, {"players", 'n'}, {"player", 's'}, {"memberData", 'o'}, {"server", 's'}, {"token", 's'}}},
        {"leave", {}},
        {"invite", {{"friend", 's'}}},
        {"set_data", {{"data", 'o'}, {"name", 's'}, {"public", 'b'}}},
        {"set_member", {{"name", 's'}, {"data", 'o'}, {"ready", 'b'}}},
        {"set_ready", {{"ready", 'b'}}},
        {"kick", {{"member", 'n'}}},
        {"chat", {{"text", 's'}}},
        {"start",
         {{"relay", 's'},
          {"token", 's'},
          {"code", 's'},
          {"port", 'n'},
          {"address", 's'},
          {"advertise", 's'},
          {"radius", 'n'},
          {"grabReach", 'n'},
          {"rigMaxSpeed", 'n'},
          {"rigMaxReach", 'n'},
          {"maxPeers", 'n'},
          {"kilobytesPerSecond", 'n'},
          {"sendRate", 'n'},
          {"reconnectSeconds", 'n'}}},
    };
    return list;
}

std::string named(const std::string& op) { return op == "quick_match" ? "net.quick_match" : "net.lobby." + op; }

Result<void> check_args(const std::string& op, const Json& args) {
    const std::string what = named(op);
    const Operation* found = nullptr;
    for (const Operation& o : operations())
        if (op == o.name) found = &o;
    if (!found) return Error{"there is no lobby operation '" + op + "'", ""};
    if (args.is_null()) return {};
    if (!args.is_object()) return Error{what + " takes an object of options", ""};
    std::vector<std::string> known;
    for (const auto& [name, type] : found->args) known.emplace_back(name);
    for (auto it = args.begin(); it != args.end(); ++it) {
        char type = 0;
        for (const auto& [name, t] : found->args)
            if (it.key() == name) type = t;
        if (type == 0)
            return Error{what + ": unknown option '" + it.key() + "'",
                         known.empty() ? std::string("It takes none.") : did_you_mean(it.key(), known)};
        const bool fits = type == 's'   ? it->is_string()
                          : type == 'n' ? it->is_number()
                          : type == 'b' ? it->is_boolean()
                                        : it->is_object();
        if (!fits) {
            const char* kind = type == 's'   ? "a text"
                               : type == 'n' ? "a number"
                               : type == 'b' ? "true or false"
                                             : "an object";
            return Error{what + ": " + it.key() + " is " + kind, ""};
        }
    }
    // What the server would refuse for its size is said before anything is opened.
    for (const auto& [key, limit] : {std::pair<const char*, std::size_t>{"data", lobby::kMaxDataBytes},
                                     {"filter", lobby::kMaxDataBytes},
                                     {"memberData", lobby::kMaxMemberDataBytes}}) {
        if (!args.contains(key)) continue;
        const std::size_t most = op == "set_member" ? lobby::kMaxMemberDataBytes : limit;
        if (const std::string why = lobby::data_problem(args[key], most); !why.empty())
            return Error{what + ": " + key + ": " + why, "Keep a lobby's data small: a map's name, a mode, a level."};
    }
    return {};
}

class Client final : public LobbyClient {
public:
    explicit Client(Engine& engine) : engine_(engine) {
        // The one on the command line: told to the game at its first frame.
        receive_invite(Json::object({{"invite", impl().cfg.invite}}));
    }
    ~Client() override {
        if (transport_) transport_->close("done");  // the server frees the place at once
        // The platform outlives the game's session (a reload): its lobby is left, or the others would keep waiting.
        // One it is still being let into too (`pending_`): the leave waits behind that request.
        if (open_ && !transport_ && (!lobby_.is_null() || !pending_.empty()))
            (void)impl().platform.lobby_send(Json{{"op", "leave"}, {"rid", 0}});
    }

    Result<void> request(const std::string& op, const Json& args, Done done) override;
    Result<void> request_for_script(const std::string& op, const Json& args, std::uint64_t id) override {
        return request(op, args, [this, id](const Json& reply) {
            events_.push_back(Json::object({{"k", "lobbyReply"}, {"id", id}, {"reply", reply}}));
        });
    }
    Json info() const override;
    void receive() override;

private:
    struct Pending {
        std::string op;
        Json message;  // without rid
        Done done;
        std::uint64_t rid = 0;  // 0: not sent yet
        u64 deadlineUs = 0;
    };
    struct Starting {
        Done done;
        Json join;          // without the room, for a relay
        std::string relay;  // empty: `join` is complete
        u64 deadlineUs = 0;
    };

    Engine::Impl& impl() const { return engine_.runtime_impl(); }
    u64 now() const { return Replication::of(engine_).now_us(); }
    Result<void> connect(const std::string& op, const Json& args);
    Result<void> start(const Json& args, Done done);
    void queue(const std::string& op, Json message, Done done);
    void send(Pending& pending);
    bool transmit(const Json& message);
    void handle(const Json& message);
    void left(const std::string& reason);
    void lost(const std::string& why);
    void close();
    void start_tick();
    void join_game(const Json& join);
    void event(Json item);
    void receive_invite(const Json& message);
    void receive_invites();

    Engine& engine_;
    std::string provider_, server_, token_;  // of the open connection
    bool open_ = false, greeted_ = false;
    bool byInvite_ = false;                 // open because of an invitation, not because the project or a call chose it
    std::unique_ptr<Transport> transport_;  // of the relay provider
    PeerId peer_ = 0;
    std::string nonce_;
    std::uint64_t nextRid_ = 1;
    std::uint64_t helloRid_ = 0;
    u64 helloDeadlineUs_ = 0, idleUs_ = 0;
    std::deque<Pending> pending_;
    Json lobby_;  // null: in none
    std::uint32_t you_ = 0;
    std::optional<Starting> starting_;
    Json invite_;  // the last invitation not used yet: {invite, from?}; null: none
    Json events_ = Json::array();
};

Json Client::info() const {
    Json out = Json::object({{"provider", open_ ? Json(provider_) : Json(nullptr)},
                             {"lobby", lobby_},
                             {"you", lobby_.is_null() ? Json(nullptr) : Json(you_)}});
    if (provider_ == "relay" && open_) out["server"] = server_;
    if (!invite_.is_null()) out["invite"] = invite_;
    return out;
}

Result<void> Client::connect(const std::string& op, const Json& args) {
    const std::string what = named(op);
    const Json& raw = impl().project.raw;
    const auto loaded = load_network(raw.is_object() && raw.contains(kNetworkKey) ? raw[kNetworkKey] : Json());
    const NetworkPolicy policy = loaded.ok() ? loaded.value() : NetworkPolicy{};
    std::string server = string_of(args, "server");
    // A platform's invitation is of its own lobbies, whatever the project uses for the others.
    const bool platformInvite = string_of(args, "invite").rfind(lobby::kSteamInvitePrefix, 0) == 0;
    if (platformInvite) server.clear();
    // What an invitation opened lasts while it is used: with no lobby and nothing pending, the project decides again.
    const bool again = byInvite_ && !platformInvite && lobby_.is_null() && pending_.empty() && !starting_;
    if (open_ && !again && server.empty() && (!platformInvite || provider_ == "platform"))
        return {};  // without `server`, what is open stays
    std::string provider = "relay";
    if (server.empty()) {
        if (platformInvite || policy.lobbies == "platform" || (policy.lobbies.empty() && policy.relay.empty()))
            provider = "platform";
        else
            server = policy.relay;
        if (provider == "relay" && server.empty())
            return Error{what + ": network.lobbies is \"relay\" and no relay is named",
                         "Set \"network\": {\"relay\": \"host:port\"} in factoria.json, or pass {server}."};
    }
    if (open_) {
        if (provider == provider_ && server == server_) {
            byInvite_ = byInvite_ && !again;
            return {};
        }
        if (!lobby_.is_null() || !pending_.empty())
            return Error{what + ": this game is in a lobby of " + (server_.empty() ? provider_ : server_),
                         "Call net.lobby.leave first."};
        close();
    }
    if (provider == "platform") {
        if (!impl().platform.has_service("lobbies"))
            return Error{what + ": the " + impl().platform.backend().name() + " platform has no lobbies",
                         "Use your own server: \"network\": {\"lobbies\": \"relay\", \"relay\": \"host:port\"} in "
                         "factoria.json (docs/MULTIPLAYER.md)."};
        receive_invites();  // what is left of a connection given up is dropped, an invitation is not
    } else {
        UdpConfig config;
        config.gameVersion = lobby::kTransportVersion;
        config.webrtc = false;  // lobby messages are reliable and few: no data channel for them
        const RelayDialer& dialer = Replication::of(engine_).relay_dialer();
        std::unique_ptr<UdpTransport> made;
        if (dialer.open) {
            Address at;
            std::string why;
            auto socket = dialer.open(at, why);
            if (!socket) return Error{what + ": " + server + " cannot be reached: " + why, ""};
            auto connected = UdpTransport::connect(std::move(socket), at, std::nullopt, config);
            if (!connected) return connected.error();
            made = std::move(connected.value());
        } else {
            const bool web = server.rfind("ws://", 0) == 0 || server.rfind("wss://", 0) == 0;
            auto connected =
                web ? connect_websocket(server, std::nullopt, config) : connect_udp(server, std::nullopt, config);
            if (!connected) return Error{what + ": " + connected.error().message, connected.error().hint};
            made = std::move(connected.value());
        }
        transport_ = std::move(made);
    }
    open_ = true;
    byInvite_ = platformInvite;
    greeted_ = false;
    provider_ = provider;
    server_ = provider == "relay" ? server : std::string();
    peer_ = 0;
    helloRid_ = 0;
    helloDeadlineUs_ = now() + kReplyUs;
    return {};
}

bool Client::transmit(const Json& message) {
    if (provider_ == "platform") return impl().platform.lobby_send(message).ok();
    const std::string text = message.dump(-1, ' ', false, Json::error_handler_t::replace);
    return transport_ && peer_ != 0 &&
           transport_->send(peer_, {reinterpret_cast<const u8*>(text.data()), text.size()}).ok();
}

void Client::send(Pending& pending) {
    pending.rid = nextRid_++;
    Json message = pending.message;
    message["rid"] = pending.rid;
    if ((pending.op == "create" || pending.op == "quick_match") && !token_.empty())
        message["proof"] = lobby::token_proof(token_, nonce_);
    (void)transmit(message);  // what is not sent is answered by its deadline
}

void Client::queue(const std::string& op, Json message, Done done) {
    pending_.push_back({op, std::move(message), std::move(done), 0, now() + kReplyUs});
    if (greeted_) send(pending_.back());
}

Result<void> Client::request(const std::string& op, const Json& args, Done done) {
    if (auto checked = check_args(op, args); !checked) return checked.error();
    const Json a = args.is_object() ? args : Json::object();
    const std::string what = named(op);
    if (Replication::of(engine_).harnessed())  // play.auto {clients} and net.testSession open no socket
        return Error{what + ": the test session connects its players itself: there is no lobby to go through",
                     "Try the lobbies outside play.auto {clients} and net.testSession."};
    const bool enters = op == "create" || op == "join" || op == "quick_match";
    if (enters || op == "list") {
        if (op == "join" && int(a.contains("id")) + int(a.contains("code")) + int(a.contains("invite")) != 1)
            return Error{what + " takes the id or the code of a lobby, or an invite",
                         "net.lobby.list gives ids and codes, net.lobby.invite and netInvite give invites."};
        if (a.contains("invite") && !is_invite(a["invite"].get<std::string>()))
            return Error{what + ": invite has 1 to 128 bytes, without control characters",
                         "Pass the text of net.lobby.invite or of a netInvite event."};
        if (starting_) return Error{what + ": a game is being started", "Wait for net.lobby.start to answer."};
        if (auto connected = connect(op, a); !connected) return connected.error();
        if (a.contains("token")) token_ = a["token"].get<std::string>();
    } else if (lobby_.is_null()) {
        return Error{what + ": this game is in no lobby",
                     "Call net.lobby.create, net.lobby.join or net.quickMatch first, and wait for its answer."};
    }
    if (op == "start") return start(a, std::move(done));

    Json message = a;
    message.erase("server");
    message.erase("token");
    message["op"] = op == "quick_match"                       ? "quick"
                    : op == "set_data"                        ? "setData"
                    : op == "set_member" || op == "set_ready" ? "setMember"
                                                              : op;
    if (op == "set_ready" && !message.contains("ready")) message["ready"] = true;
    queue(op, std::move(message), std::move(done));
    return {};
}

Result<void> Client::start(const Json& a, Done done) {
    const std::string what = "net.lobby.start";
    if (starting_) return Error{what + ": a game is already being started", ""};
    if (id_of(lobby_, "owner") != you_)
        return Error{what + ": only the lobby's owner starts the game", "net.lobby.info says who that is."};
    Replication& session = Replication::of(engine_);
    if (session.role() == SessionRole::Client)
        return Error{what + ": this engine is a client of a session", "Call net.leave first."};
    const bool direct = a.contains("port") || a.contains("address") || a.contains("advertise");
    Json hostArgs = Json::object();
    for (const char* key : {"radius", "grabReach", "rigMaxSpeed", "rigMaxReach", "maxPeers", "kilobytesPerSecond",
                            "sendRate", "reconnectSeconds"})
        if (a.contains(key)) hostArgs[key] = a[key];
    if (!hostArgs.contains("maxPeers")) {
        const int self = impl().cfg.dedicatedServer ? 0 : 1;
        const auto players =
            std::min<std::uint32_t>(id_of(lobby_, "maxPlayers", lobby::kDefaultPlayers), lobby::kMaxPlayers);
        hostArgs["maxPeers"] = std::max(1, static_cast<int>(players) - self);
    }
    Starting starting;
    starting.join = Json::object();
    starting.deadlineUs = now() + kRoomUs;
    bool hosted = session.role() == SessionRole::Server;
    if (direct) {
        std::string advertise = string_of(a, "advertise");
        const std::string address = string_of(a, "address");
        const double port = a.contains("port") ? a["port"].get<double>() : 7777.0;
        const bool everywhere = address == "*" || address == "0.0.0.0" || address == "::" || address == "[::]";
        if (advertise.empty() && !address.empty() && !everywhere && port >= 1 && port <= 65535)
            advertise = (address.find(':') == std::string::npos ? address : "[" + address + "]") + ":" +
                        std::to_string(static_cast<int>(port));
        if (advertise.empty())
            return Error{what + ": the others need the address they reach this machine at",
                         "Pass {advertise: \"host:port\"}, or leave port and address out to use a relay."};
        if (!hosted) {
            if (a.contains("port")) hostArgs["port"] = a["port"];
            hostArgs["address"] = address.empty() ? std::string("*") : address;
        }
        starting.join["address"] = advertise;
    } else {
        std::string relay = string_of(a, "relay");
        if (relay.empty()) relay = server_;
        if (relay.empty()) {
            const Json& raw = impl().project.raw;
            const auto policy = load_network(raw.is_object() && raw.contains(kNetworkKey) ? raw[kNetworkKey] : Json());
            if (policy.ok()) relay = policy.value().relay;
        }
        if (session.has_room()) {
            relay = session.info()["relay"].value("server", relay);
            hosted = true;
        } else if (relay.empty()) {
            return Error{what + ": no relay to start the game on",
                         "Pass {relay: \"host:port\"}, or {address, port, advertise} to be reached directly."};
        } else {
            hosted = false;
            hostArgs["relay"] = relay;
            const std::string token = a.contains("token") ? a["token"].get<std::string>() : token_;
            if (!token.empty()) hostArgs["token"] = token;
            if (a.contains("code")) hostArgs["code"] = a["code"];
        }
        starting.relay = relay;
    }
    if (!hosted) {
        const bool opens = session.role() != SessionRole::Server;  // else it only adds a way in
        try {
            host_session(engine_, hostArgs);
        } catch (const CommandError& error) {
            return Error{error.what(), error.hint};
        }
        if (opens)
            // A start that fails leaves no session behind: this one was opened for it.
            done = [this, inner = std::move(done)](const Json& reply) {
                Replication& net = Replication::of(engine_);
                if (string_of(reply, "op") != "ok" && net.role() == SessionRole::Server && net.peers().empty())
                    net.leave("the game could not be started");
                inner(reply);
            };
    }
    starting.done = std::move(done);
    const auto identity = session.identity();
    if (identity.ok()) starting.join["serverKey"] = crypto::hex_encode(identity.value().publicKey);
    starting_ = std::move(starting);
    start_tick();
    return {};
}

// A game that is being started waits for its relay's room, then the lobby is told.
void Client::start_tick() {
    if (!starting_) return;
    Starting& starting = *starting_;
    if (!starting.relay.empty()) {
        const Json info = Replication::of(engine_).info();
        const std::string room = info.contains("relay") ? info["relay"].value("room", std::string()) : std::string();
        if (room.empty()) {
            const bool ended = info.value("role", std::string()) != "server";
            if (!ended && now() < starting.deadlineUs) return;
            const Done done = std::move(starting.done);
            const std::string why = ended ? info.value("disconnected", std::string("the session ended"))
                                          : std::string("the relay did not answer");
            starting_.reset();
            done(refusal("failed", "the game could not be started: " + why));
            return;
        }
        starting.join["relay"] = starting.relay;
        starting.join["room"] = room;
    }
    Json message = Json::object({{"op", "start"}, {"join", starting.join}});
    queue("start", std::move(message), std::move(starting.done));
    starting_.reset();
}

void Client::event(Json item) {
    item["k"] = "event";
    events_.push_back(std::move(item));
}

// An invitation that arrived, from the platform or the command line: the game is told and net.lobby.info keeps it.
void Client::receive_invite(const Json& message) {
    const std::string text = string_of(message, "invite");
    if (!is_invite(text)) return;
    Json invite = Json::object({{"invite", text}});
    const std::string from = string_of(message, "from");
    if (lobby::good_text(from, lobby::kMaxNameBytes)) invite["from"] = from;
    // A game started by an invitation hears of it twice (its command line and the platform), with nobody's name: once is
    // enough. One that names a friend is something somebody just did, told every time.
    if (!invite.contains("from") && invite_.is_object() && string_of(invite_, "invite") == text) return;
    invite_ = invite;
    invite["type"] = "invite";
    event(std::move(invite));
}

// What the platform sent while no lobby connection is with it: only an invitation means something.
void Client::receive_invites() {
    for (const Json& message : impl().platform.take_lobby_messages())
        if (message.is_object() && string_of(message, "op") == "invite") receive_invite(message);
}

void Client::left(const std::string& reason) {
    if (lobby_.is_null()) return;
    lobby_ = Json();
    you_ = 0;
    event(Json::object({{"type", "lobbyLeft"}, {"reason", reason}}));
}

void Client::close() {
    if (transport_) transport_->close("done");
    transport_.reset();
    open_ = greeted_ = false;
    token_.clear();
    peer_ = 0;
}

void Client::lost(const std::string& why) {
    close();
    left("disconnected");
    const std::deque<Pending> pending = std::exchange(pending_, {});
    // A game being started has not told the lobby yet: nothing else would ever answer it.
    std::optional<Starting> starting = std::exchange(starting_, std::nullopt);
    const Json answer = refusal("disconnected", "the lobby server is gone: " + why);
    for (const Pending& p : pending)
        if (p.done) p.done(answer);
    if (starting && starting->done) starting->done(answer);
}

void Client::join_game(const Json& join) {
    Json item = Json::object({{"type", "lobbyStarted"}});
    // It comes from another player: nothing but the shapes a way in has.
    std::string why = lobby::join_problem(join);
    if (why.empty()) {
        Json args = Json::object();
        if (join.contains("address"))
            args["server"] = join["address"];
        else
            args["server"] = Json::object({{"relay", join["relay"]}, {"room", join["room"]}});
        if (join.contains("serverKey")) args["serverKey"] = join["serverKey"];
        try {
            join_session(engine_, args);
        } catch (const CommandError& error) {
            why = error.what();
        }
    }
    if (!why.empty()) item["error"] = why;
    event(std::move(item));
}

void Client::handle(const Json& message) {
    if (!message.is_object()) return;
    const std::string op = string_of(message, "op");
    const std::uint64_t rid =
        message.contains("rid") && message["rid"].is_number_unsigned() ? message["rid"].get<std::uint64_t>() : 0;
    if (op == "ok" || op == "error") {
        if (rid == helloRid_ && rid != 0 && !greeted_) {
            if (op == "error") return lost(string_of(message, "message"));
            greeted_ = true;
            nonce_ = string_of(message, "nonce");
            for (Pending& p : pending_) send(p);
            return;
        }
        // A server that forgot who is talking (the fake platform after a reset): the next request says hello again.
        if (op == "error" && string_of(message, "code") == "noHello") return lost("it no longer knows this game");
        for (auto it = pending_.begin(); it != pending_.end(); ++it) {
            if (it->rid != rid || rid == 0) continue;
            const Pending pending = std::move(*it);
            pending_.erase(it);
            if (op == "ok") {
                if (message.contains("lobby") && message["lobby"].is_object()) {
                    lobby_ = message["lobby"];
                    you_ = id_of(message, "you");
                    invite_ = Json();  // used, or old news: this player is in a lobby
                } else if (pending.op == "leave" || pending.op == "start") {
                    lobby_ = Json();
                    you_ = 0;
                }
            }
            if (pending.done) pending.done(message);
            return;
        }
        return;
    }
    if (op == "lobby" && message.contains("lobby") && message["lobby"].is_object()) {
        lobby_ = message["lobby"];
        you_ = id_of(message, "you");
        event(Json::object({{"type", "lobby"}, {"lobby", lobby_}, {"you", you_}}));
    } else if (op == "invite") {
        receive_invite(message);
    } else if (op == "chat") {
        event(Json::object({{"type", "lobbyChat"},
                            {"from", id_of(message, "from")},
                            {"name", string_of(message, "name")},
                            {"text", string_of(message, "text")}}));
    } else if (op == "left") {
        left(string_of(message, "reason"));
    } else if (op == "started" && !lobby_.is_null()) {
        lobby_ = Json();
        you_ = 0;
        join_game(message.contains("join") ? message["join"] : Json());
    }
}

void Client::receive() {
    if (open_ && transport_) {
        transport_->update(now());
        Event e;
        while (transport_ && transport_->poll(e)) {
            if (e.type == Event::Type::Connected) {
                peer_ = e.peer;
                helloRid_ = nextRid_++;
                (void)transmit(Json::object({{"op", "hello"},
                                             {"rid", helloRid_},
                                             {"game", impl().project.id.substr(0, lobby::kMaxNameBytes)},
                                             {"version", impl().project.version.substr(0, lobby::kMaxNameBytes)}}));
            } else if (e.type == Event::Type::Disconnected) {
                lost(e.text.empty() ? std::string(reason_name(e.reason)) : e.text);
            } else {
                handle(lobby::parse_message(e.data, lobby::kMaxReplyBytes));
            }
        }
    } else if (open_) {
        if (helloRid_ == 0) {  // the platform is there at once
            helloRid_ = nextRid_++;
            (void)transmit(Json::object({{"op", "hello"},
                                         {"rid", helloRid_},
                                         {"game", impl().project.id.substr(0, lobby::kMaxNameBytes)},
                                         {"version", impl().project.version.substr(0, lobby::kMaxNameBytes)}}));
        }
        for (const Json& message : impl().platform.take_lobby_messages()) handle(message);
    }
    if (!open_ || transport_) receive_invites();
    if (open_) {
        const u64 t = now();
        if (!greeted_ && t >= helloDeadlineUs_) lost("it did not answer");
        while (!pending_.empty() && t >= pending_.front().deadlineUs) {
            const Done done = std::move(pending_.front().done);
            pending_.pop_front();
            if (done) done(refusal("timeout", "the lobby server did not answer"));
        }
        start_tick();
        if (!lobby_.is_null() || !pending_.empty() || starting_)
            idleUs_ = t;
        else if (transport_ && t - std::min(t, idleUs_) >= kIdleUs)
            close();
    }
    if (!events_.empty()) impl().scripts.deliver_net(std::exchange(events_, Json::array()));
}

}  // namespace

LobbyClient& LobbyClient::of(Engine& engine) {
    Engine::Impl& I = engine.runtime_impl();
    if (!I.netLobby) I.netLobby = std::make_unique<Client>(engine);
    return static_cast<LobbyClient&>(*I.netLobby);
}

}  // namespace fa::net

namespace fa {

namespace {

// A command waits for the answer: the lobby is all it steps.
Json run(Engine& engine, const std::string& op, const Json& args) {
    net::LobbyClient& client = net::LobbyClient::of(engine);
    const std::string name = net::named(op);
    const auto answer = std::make_shared<std::optional<Json>>();
    const auto started = client.request(op, args, [answer](const Json& reply) { *answer = reply; });
    if (!started) throw CommandError("failed", started.error().message, started.error().hint);
    const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(30);
    for (;;) {
        client.receive();
        // An open session is served meanwhile: its peers would take a silent engine for a lost one, and a game being
        // started waits for its relay's room, which the session brings.
        if (engine.runtime_impl().netSession) engine.runtime_impl().netSession->receive();
        if (*answer) break;
        if (std::chrono::steady_clock::now() >= until)
            throw CommandError("failed", name + ": no answer.", "See net.lobby.info.");
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    }
    Json reply = std::move(**answer);
    if (net::string_of(reply, "op") != "ok") {
        const std::string code = net::string_of(reply, "code");
        throw CommandError(code == "notFound" ? "not_found" : "failed",
                           name + ": " + net::string_of(reply, "message") + ".", net::string_of(reply, "hint"));
    }
    reply.erase("op");
    reply.erase("rid");
    return reply;
}

}  // namespace

void register_lobby_commands(Engine& engine, Engine::Impl& I) {
    const auto add = [&](const char* name, const char* op, const char* summary, const char* description,
                         const char* schema) {
        I.commands.add({name, summary, description, Json::parse(schema), false, "net"},
                       [&engine, op = std::string(op)](const Json& a) { return run(engine, op, a); });
    };
    add("net.lobby.create", "create", "Makes a lobby, where players meet before a game, and enters it.",
        "Returns {lobby: {id, code, name, public, maxPlayers, data, owner, members: [{id, name, data, ready}]}, you}. "
        "The lobbies are the platform's or your own server's (factoria.json network.lobbies and network.relay). "
        "Example: net.lobby.create {\"name\":\"Ana's\",\"maxPlayers\":4}" FA_COMMAND_DETAILS
        "Scripts have net.lobby.create, which answers with a Promise and tells what happens in the lobby by events. "
        "See docs/MULTIPLAYER.md.",
        R"({"type":"object","properties":{
            "name":{"type":"string","description":"The lobby's name, 1 to 64 bytes; default \"Lobby\"."},
            "maxPlayers":{"type":"integer","minimum":1,"maximum":64,"description":"Players at most; default 8."},
            "public":{"type":"boolean","description":"Listed by net.lobby.list and found by net.quick_match; default true. A private one is joined by its code."},
            "data":{"type":"object","description":"The game's own, seen by who lists it: flat, strings, numbers and booleans, at most 2 KB."},
            "player":{"type":"string","description":"This player's name in the lobby, 1 to 64 bytes; default \"Player\"."},
            "memberData":{"type":"object","description":"This player's own data, at most 512 bytes."},
            "server":{"type":"string","description":"A lobby server instead of factoria.json's: \"host:port\", \"ws://...\" or \"wss://...\"."},
            "token":{"type":"string","description":"The server's secret, when it asks for one to make a lobby."}}})");
    add("net.lobby.list", "list", "The public lobbies of this game and version that have room.",
        "Returns {lobbies: [{id, code, name, players, maxPlayers, data}]}, at most 50. Example: net.lobby.list "
        "{\"filter\":{\"mode\":\"race\"}}",
        R"({"type":"object","properties":{
            "filter":{"type":"object","description":"Only lobbies whose data has these keys with these values."},
            "limit":{"type":"integer","minimum":1,"maximum":50,"description":"Lobbies at most; default 50."},
            "server":{"type":"string","description":"A lobby server instead of factoria.json's."}}})");
    add("net.lobby.join", "join", "Enters a lobby by its code or its id.",
        "Returns {lobby, you}. A private lobby is entered by its code only. Example: net.lobby.join "
        "{\"code\":\"KQ7RTM\"}",
        R"({"type":"object","properties":{
            "code":{"type":"string","description":"The lobby's code, 6 letters and digits."},
            "id":{"type":"integer","minimum":1,"description":"Or its id, from net.lobby.list."},
            "invite":{"type":"string","description":"Or an invitation: what net.lobby.invite or a netInvite event gave."},
            "player":{"type":"string","description":"This player's name in the lobby."},
            "memberData":{"type":"object","description":"This player's own data, at most 512 bytes."},
            "server":{"type":"string","description":"A lobby server instead of factoria.json's."}}})");
    add("net.quick_match", "quick_match", "Enters the first public lobby that fits, or makes one.",
        "Returns {lobby, you, created}. A lobby fits when its data has the keys of `data` with the same values and, "
        "with `players`, holds that many. It is one step of the server: two who ask at once meet. Example: "
        "net.quick_match {\"players\":2,\"data\":{\"mode\":\"duel\"}}",
        R"({"type":"object","properties":{
            "data":{"type":"object","description":"What the lobby's data has to say; a lobby made has it."},
            "players":{"type":"integer","minimum":1,"maximum":64,"description":"The lobby's size; any when left out (8 for a new one)."},
            "player":{"type":"string","description":"This player's name in the lobby."},
            "memberData":{"type":"object","description":"This player's own data, at most 512 bytes."},
            "server":{"type":"string","description":"A lobby server instead of factoria.json's."},
            "token":{"type":"string","description":"The server's secret, when it asks for one to make a lobby."}}})");
    add("net.lobby.leave", "leave", "Leaves the lobby.",
        "Returns {}. A lobby passes to its next member when its owner leaves. Example: net.lobby.leave {}",
        R"({"type":"object","properties":{}})");
    add("net.lobby.set_data", "set_data", "Changes the lobby's data, name or visibility (owner only).",
        "Returns {}; every member is told. Example: net.lobby.set_data {\"data\":{\"map\":\"docks\"}}",
        R"({"type":"object","properties":{
            "data":{"type":"object","description":"The new data, whole."},
            "name":{"type":"string","description":"The new name."},
            "public":{"type":"boolean","description":"Whether it is listed."}}})");
    add("net.lobby.set_member", "set_member", "Changes this player's name, data or readiness in the lobby.",
        "Returns {}; every member is told. Example: net.lobby.set_member {\"data\":{\"car\":\"red\"}}",
        R"({"type":"object","properties":{
            "name":{"type":"string","description":"The new name."},
            "data":{"type":"object","description":"The new data, whole, at most 512 bytes."},
            "ready":{"type":"boolean","description":"Ready to play."}}})");
    add("net.lobby.set_ready", "set_ready", "Says this player is ready to play, or not yet.",
        "Returns {}; every member is told. Example: net.lobby.set_ready {}",
        R"({"type":"object","properties":{
            "ready":{"type":"boolean","description":"Default true."}}})");
    add("net.lobby.invite", "invite", "An invitation to this lobby: a text to share, or sent to a friend.",
        "Returns {invite, sent?}: the text another player joins with (net.lobby.join {invite}). On Steam, without "
        "`friend` its invite dialog opens in the overlay, and sent says whether it could (or whether the friend was "
        "sent it). Example: net.lobby.invite {}" FA_COMMAND_DETAILS
        "A lobby server of your own has no friends list: share the text. See docs/MULTIPLAYER.md.",
        R"({"type":"object","properties":{
            "friend":{"type":"string","description":"A friend of the platform to send it to (Steam: the SteamID, 17 digits)."}}})");
    add("net.lobby.kick", "kick", "Puts a member out of the lobby (owner only).",
        "Returns {}. Example: net.lobby.kick {\"member\":2}",
        R"({"type":"object","required":["member"],"properties":{
            "member":{"type":"integer","minimum":1,"description":"The id of a member of net.lobby.info."}}})");
    add("net.lobby.chat", "chat", "Says something to everybody in the lobby.",
        "Returns {}; every member, this one too, gets netLobbyChat. Example: net.lobby.chat {\"text\":\"hi\"}",
        R"({"type":"object","required":["text"],"properties":{
            "text":{"type":"string","description":"1 to 512 bytes, without control characters."}}})");
    add("net.lobby.start", "start",
        "Turns the lobby into a game: this engine hosts and every member joins (owner only).",
        "Hosts through the relay (the lobby server, network.relay or `relay`), or listens on `address` and `port` and "
        "gives the members `advertise`. Returns {} once the members were told; the lobby is then gone. Example: "
        "net.lobby.start {}" FA_COMMAND_DETAILS
        "The members join with the server's key, so nobody else passes for it. A server already running is used as it "
        "is. See docs/MULTIPLAYER.md.",
        R"({"type":"object","properties":{
            "relay":{"type":"string","description":"A relay to open the game's room on."},
            "token":{"type":"string","description":"That relay's secret."},
            "code":{"type":"string","description":"The room code wanted."},
            "port":{"type":"integer","minimum":0,"maximum":65535,"description":"Reached directly: the UDP port to listen on (default 7777)."},
            "address":{"type":"string","description":"Reached directly: the address to listen on (default \"*\")."},
            "advertise":{"type":"string","description":"Reached directly: the \"host:port\" the members join, when address does not say it."},
            "radius":{"type":"number","minimum":0,"maximum":1000000,"description":"As in net.host."},
            "grabReach":{"type":"number","minimum":0,"maximum":1000000,"description":"As in net.host."},
            "rigMaxSpeed":{"type":"number","minimum":0,"maximum":1000000,"description":"As in net.host."},
            "rigMaxReach":{"type":"number","minimum":0,"maximum":1000000,"description":"As in net.host."},
            "maxPeers":{"type":"integer","minimum":1,"maximum":256,"description":"As in net.host; default the lobby's players."},
            "kilobytesPerSecond":{"type":"integer","minimum":1,"maximum":100000,"description":"As in net.host."},
            "sendRate":{"type":"integer","minimum":1,"maximum":120,"description":"As in net.host."},
            "reconnectSeconds":{"type":"integer","minimum":0,"maximum":600,"description":"As in net.host."}}})");
    I.commands.add({"net.lobby.info", "The lobby this game is in.",
                    "Returns {provider, server?, lobby, you, invite?}; lobby is null in none, invite is the last "
                    "invitation not used yet ({invite, from?}). Example: net.lobby.info {}",
                    Json::parse(R"({"type":"object","properties":{}})"), true, "net"},
                   [&engine](const Json&) { return net::LobbyClient::of(engine).info(); });
}

}  // namespace fa
