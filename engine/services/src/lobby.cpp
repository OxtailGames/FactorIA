#include "fa/services/lobby.h"

#include <algorithm>
#include <chrono>
#include <utility>

#include "fa/core/crypto.h"

namespace fa::lobby {

namespace {

constexpr int kMaxDepth = 4;  // a message, its data, and the flat values in it; one more for "join"
constexpr double kMessagesPerSecond = 20, kMessageBurst = 40;
constexpr double kChatPerSecond = 5, kChatBurst = 10;
constexpr double kTriesPerMinute = 30;                        // joins tried per host
constexpr double kChangesPerSecond = 10, kChangeBurst = 100;  // of one lobby, by all its members
constexpr double kMovesPerSecond = 1, kMoveBurst = 10;        // into or out of a lobby, per connection
constexpr double kHostMovesPerSecond = 4, kHostMoveBurst = 40;
constexpr double kListsPerSecond = 1, kListBurst = 5;  // per connection
constexpr double kHostListsPerSecond = 4, kHostListBurst = 20;
constexpr u64 kHelloUs = 10'000'000;  // a connection that has not said hello
constexpr u64 kBarUs = 60'000'000;    // whoever was put out of a lobby stays out
constexpr std::size_t kMaxBarred = 64;

// The idle time of a lobby is the server's, not the game's: a monotonic clock.
u64 now_us() {
    return u64(
        std::chrono::duration_cast<std::chrono::microseconds>(std::chrono::steady_clock::now().time_since_epoch())
            .count());
}

std::string dump(const Json& value) { return value.dump(-1, ' ', false, Json::error_handler_t::replace); }

std::string text_of(const Json& message, const char* key) {
    const auto it = message.find(key);
    return it != message.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// A whole number in [low, high], or `fallback` when the key is absent; -1 when it is something else.
long whole_of(const Json& message, const char* key, long fallback, long low, long high) {
    const auto it = message.find(key);
    if (it == message.end() || it->is_null()) return fallback;
    if (!it->is_number()) return -1;
    const double v = it->get<double>();
    if (!(v >= double(low) && v <= double(high)) || v != double(long(v))) return -1;
    return long(v);
}

// Every key of `wanted` is in `data` with the same value.
bool matches(const Json& data, const Json& wanted) {
    for (auto it = wanted.begin(); it != wanted.end(); ++it) {
        const auto found = data.find(it.key());
        if (found == data.end() || *found != it.value()) return false;
    }
    return true;
}

}  // namespace

std::string data_problem(const Json& data, std::size_t maxBytes) {
    if (!data.is_object()) return "it is an object of strings, numbers and booleans";
    if (data.size() > kMaxDataKeys) return "it has at most " + std::to_string(kMaxDataKeys) + " keys";
    for (auto it = data.begin(); it != data.end(); ++it) {
        if (!good_text(it.key(), kMaxKeyBytes))
            return "a key has 1 to " + std::to_string(kMaxKeyBytes) + " bytes, without control characters";
        if (!it->is_string() && !it->is_number() && !it->is_boolean())
            return "the value of \"" + it.key() + "\" is not a string, a number or a boolean";
    }
    if (dump(data).size() > maxBytes) return "it is longer than " + std::to_string(maxBytes) + " bytes as JSON";
    return {};
}

std::string normal_code(std::string_view code) {
    if (code.size() != kCodeLength) return {};
    std::string out(code);
    for (char& c : out) {
        if (c >= 'a' && c <= 'z') c = char(c - 'a' + 'A');
        if (kCodeLetters.find(c) == std::string_view::npos) return {};
    }
    return out;
}

bool good_text(std::string_view text, std::size_t maxBytes) {
    if (text.empty() || text.size() > maxBytes) return false;
    return std::none_of(text.begin(), text.end(),
                        [](char c) { return static_cast<unsigned char>(c) < 0x20 || c == 0x7f; });
}

Json parse_message(std::span<const u8> bytes, std::size_t maxBytes) {
    if (bytes.empty() || bytes.size() > maxBytes) return Json();
    // How deep it goes is looked at before anything is built from it.
    int depth = 0;
    bool inString = false, escaped = false;
    for (const u8 c : bytes) {
        if (inString) {
            if (escaped)
                escaped = false;
            else if (c == '\\')
                escaped = true;
            else if (c == '"')
                inString = false;
        } else if (c == '"') {
            inString = true;
        } else if (c == '{' || c == '[') {
            if (++depth > kMaxDepth + 2) return Json();
        } else if (c == '}' || c == ']') {
            --depth;
        }
    }
    Json message = Json::parse(bytes.begin(), bytes.end(), nullptr, false);
    return message.is_object() ? message : Json();
}

bool launch_invite(int argc, const char* const* argv, int& at, std::string& invite) {
    const std::string_view flag = argv[at];
    const bool steam = flag == "+connect_lobby";
    if (!steam && flag != "+net_invite") return false;
    const std::string value = at + 1 < argc ? argv[++at] : "";
    if (!value.empty()) invite = steam ? std::string(kSteamInvitePrefix) + value : value;
    return true;
}

std::string join_problem(const Json& join) {
    if (!join.is_object()) return "it is an object {\"address\"} or {\"relay\", \"room\"}";
    for (auto it = join.begin(); it != join.end(); ++it) {
        if (it.key() != "address" && it.key() != "relay" && it.key() != "room" && it.key() != "serverKey")
            return "it has address, or relay and room, and serverKey";
        if (!it->is_string() || !good_text(it->get_ref<const std::string&>(), kMaxAddressBytes))
            return "\"" + it.key() + "\" is a short string";
    }
    const bool address = join.contains("address"), relay = join.contains("relay"), room = join.contains("room");
    if (address == relay || relay != room) return "it has either address, or relay and room";
    if (room && normal_code(join["room"].get<std::string>()).empty()) return "\"room\" is not a room code";
    if (join.contains("serverKey") && !crypto::public_key_from_hex(join["serverKey"].get<std::string>()).ok())
        return "\"serverKey\" is 64 hexadecimal digits";
    return {};
}

std::string token_proof(std::string_view token, std::string_view nonce) {
    const std::string over = "factoria lobby " + std::string(nonce);
    return crypto::hex_encode(crypto::hmac_sha256(crypto::as_bytes(token), crypto::as_bytes(over)));
}

bool Book::Bucket::take(u64 nowUs, double perSecond, double burst) {
    if (!used) {
        tokens = burst;
        atUs = nowUs;
        used = true;
    }
    tokens = std::min(burst, tokens + perSecond * double(nowUs - std::min(atUs, nowUs)) / 1e6);
    atUs = nowUs;
    if (tokens < 1) return false;
    tokens -= 1;
    return true;
}

Book::Book(Config config) : config_(std::move(config)) {
    (void)crypto::random_bytes(secret_);  // without it the slots are only guessable
}

void Book::connect(u64 connection, std::string_view address, u64 nowUs) {
    disconnect(connection, nowUs);
    Peer& peer = peers_[connection];
    peer.address = std::string(address);
    peer.seenUs = nowUs;
}

void Book::disconnect(u64 connection, u64 nowUs) {
    const auto it = peers_.find(connection);
    if (it == peers_.end()) return;
    leave(connection, it->second, nowUs);
    peers_.erase(it);
}

void Book::receive(u64 connection, std::span<const u8> bytes, u64 nowUs) {
    const auto it = peers_.find(connection);
    if (it == peers_.end()) return;
    Peer& peer = it->second;
    const Json message = parse_message(bytes, kMaxMessageBytes);
    const Json rid = message.is_object() && message.contains("rid") && message["rid"].is_number_unsigned()
                         ? message["rid"]
                         : Json(nullptr);
    if (!peer.messages.take(nowUs, kMessagesPerSecond, kMessageBurst))
        return deny(connection, rid, {"tooMany", "too many messages", "Wait a moment before the next one."});
    if (!message.is_object())
        return deny(connection, rid, {"badRequest", "not a message: one JSON object of at most 8 KB", ""});
    handle(connection, peer, message, rid, nowUs);
}

void Book::say(u64 connection, const Json& message) { out_.push_back({connection, dump(message)}); }

void Book::ok(u64 connection, const Json& rid, Json result) {
    result["op"] = "ok";
    if (!rid.is_null()) result["rid"] = rid;
    say(connection, result);
}

void Book::deny(u64 connection, const Json& rid, const Refusal& refusal) {
    Json message = Json::object({{"op", "error"}, {"code", refusal.code}, {"message", refusal.message}});
    if (!refusal.hint.empty()) message["hint"] = refusal.hint;
    if (!rid.is_null()) message["rid"] = rid;
    say(connection, message);
}

Json Book::snapshot(u64 id, const Lobby& lobby) const {
    Json members = Json::array();
    for (const auto& [number, member] : lobby.members)
        members.push_back(
            Json::object({{"id", number}, {"name", member.name}, {"data", member.data}, {"ready", member.ready}}));
    return Json::object({{"id", id},
                         {"code", lobby.code},
                         {"name", lobby.name},
                         {"public", lobby.listed},
                         {"maxPlayers", lobby.maxPlayers},
                         {"data", lobby.data},
                         {"owner", lobby.owner},
                         {"members", std::move(members)}});
}

void Book::changed(u64 id, const Lobby& lobby, u64 except) {
    // Written once and only "you" added for each: a full lobby is tens of kilobytes, and any member causes it.
    std::string head = dump(Json::object({{"op", "lobby"}, {"lobby", snapshot(id, lobby)}}));
    head.pop_back();  // the closing brace
    for (const auto& [number, member] : lobby.members)
        if (member.connection != except)
            out_.push_back({member.connection, head + ",\"you\":" + std::to_string(number) + "}"});
}

Book::Host& Book::host_of(const Peer& peer) {
    static_assert(std::tuple_size_v<decltype(hosts_)> == 256, "one byte of the digest picks the slot");
    return hosts_[crypto::hmac_sha256(secret_, crypto::as_bytes(peer.address))[0]];
}

bool Book::may_try(const Peer& peer, u64 nowUs) {
    return host_of(peer).tries.take(nowUs, kTriesPerMinute / 60.0, kTriesPerMinute);
}

bool Book::may_move(Peer& peer, u64 nowUs) {
    return peer.moves.take(nowUs, kMovesPerSecond, kMoveBurst) &&
           host_of(peer).moves.take(nowUs, kHostMovesPerSecond, kHostMoveBurst);
}

bool Book::may_list(Peer& peer, u64 nowUs) {
    return peer.lists.take(nowUs, kListsPerSecond, kListBurst) &&
           host_of(peer).lists.take(nowUs, kHostListsPerSecond, kHostListBurst);
}

bool Book::token_given(const Peer& peer, const Json& message) const {
    if (config_.token.empty()) return true;
    const std::string expected = token_proof(config_.token, peer.nonce);
    const std::string given = text_of(message, "proof");
    return given.size() == expected.size() &&
           crypto::constant_time_equal(crypto::as_bytes(expected), crypto::as_bytes(given));
}

u64 Book::make(const Peer& peer, std::string name, bool listed, int maxPlayers, Json data, u64 nowUs) {
    if (lobbies_.size() >= std::size_t(std::max(config_.maxLobbies, 0))) return 0;
    Lobby lobby;
    lobby.game = peer.game;
    lobby.version = peer.version;
    lobby.name = std::move(name);
    lobby.listed = listed;
    lobby.maxPlayers = maxPlayers;
    lobby.data = std::move(data);
    lobby.heardUs = nowUs;
    while (lobby.code.empty()) {
        std::array<u8, kCodeLength> random{};
        if (!crypto::random_bytes(random).ok()) return 0;
        std::string code;
        for (const u8 b : random) code += kCodeLetters[b % kCodeLetters.size()];
        if (codes_.count(code) == 0) lobby.code = code;
    }
    const u64 id = nextLobby_++;
    codes_[lobby.code] = id;
    lobbies_[id] = std::move(lobby);
    return id;
}

void Book::enter(u64 id, u64 connection, Peer& peer, std::string name, Json data, u64 nowUs) {
    Lobby& lobby = lobbies_.at(id);
    const u32 number = lobby.nextMember++;
    lobby.members[number] = Member{connection, std::move(name), std::move(data), false};
    if (lobby.owner == 0) lobby.owner = number;
    lobby.heardUs = nowUs;
    peer.lobby = id;
    peer.member = number;
    changed(id, lobby, connection);
}

void Book::leave(u64 connection, Peer& peer, u64 nowUs) {
    const auto it = lobbies_.find(peer.lobby);
    peer.lobby = 0;
    if (it == lobbies_.end()) return;
    Lobby& lobby = it->second;
    lobby.members.erase(peer.member);
    lobby.heardUs = nowUs;
    if (lobby.members.empty()) {
        codes_.erase(lobby.code);
        lobbies_.erase(it);
        return;
    }
    if (lobby.members.count(lobby.owner) == 0) lobby.owner = lobby.members.begin()->first;
    changed(it->first, lobby, connection);
}

void Book::handle(u64 connection, Peer& peer, const Json& message, const Json& rid, u64 nowUs) {
    const std::string op = text_of(message, "op");
    const auto bad = [&](std::string what, std::string hint = {}) {
        deny(connection, rid, {"badRequest", std::move(what), std::move(hint)});
    };
    if (op == "hello") {
        const std::string game = text_of(message, "game"), version = text_of(message, "version");
        if (!good_text(game, kMaxNameBytes) || (!version.empty() && !good_text(version, kMaxNameBytes)))
            return bad("hello names a game (1 to 64 bytes) and its version");
        if (peer.lobby != 0 && !may_move(peer, nowUs))
            return deny(connection, rid, {"tooMany", "in and out of lobbies too often", "Wait a moment."});
        leave(connection, peer, nowUs);
        peer.game = game;
        peer.version = version;
        std::array<u8, 16> random{};
        if (!crypto::random_bytes(random).ok()) return bad("the server has no random numbers");
        peer.nonce = crypto::hex_encode(random);
        return ok(connection, rid, Json::object({{"nonce", peer.nonce}}));
    }
    if (peer.game.empty()) return deny(connection, rid, {"noHello", "the first message is hello", ""});

    const auto of_text = [&](const char* key, const char* fallback, std::string& out) {
        out = message.contains(key) ? text_of(message, key) : std::string(fallback);
        if (good_text(out, kMaxNameBytes)) return true;
        bad(std::string(key) + " has 1 to 64 bytes, without control characters");
        return false;
    };
    const auto of_data = [&](const char* key, std::size_t maxBytes, Json& out) {
        const auto it = message.find(key);
        out = it != message.end() && !it->is_null() ? *it : Json::object();
        const std::string why = data_problem(out, maxBytes);
        if (why.empty()) return true;
        bad(std::string(key) + ": " + why);
        return false;
    };
    const auto players_of = [&](const char* key, long fallback) {
        const long n = whole_of(message, key, fallback, 1, kMaxPlayers);
        if (n < 0) bad(std::string(key) + " is a whole number from 1 to " + std::to_string(kMaxPlayers));
        return n;
    };
    const Refusal busy{"busy", "the server has no room for another lobby", "Join one, or try again later."};
    const Refusal badToken{"badToken", "this server asks for its token to make a lobby",
                           "Pass {token}, the one the server was started with."};
    const Refusal tooMany{"tooMany", "too many joins tried from this address", "Wait a minute."};
    const Refusal tooOften{"tooMany", "in and out of lobbies too often", "Wait a moment."};
    const auto barred = [&](const Lobby& lobby) {
        return std::any_of(lobby.barred.begin(), lobby.barred.end(),
                           [&](const auto& b) { return b.first == peer.address && nowUs < b.second; });
    };
    // Whether there is room for a lobby once this player left its own, which closes if nobody else is in it.
    const auto room_for_another = [&] {
        const auto mine = lobbies_.find(peer.lobby);
        const std::size_t closing = mine != lobbies_.end() && mine->second.members.size() == 1 ? 1 : 0;
        return lobbies_.size() - closing < std::size_t(std::max(config_.maxLobbies, 0));
    };
    const auto entered = [&](u64 id, Json extra) {
        extra["lobby"] = snapshot(id, lobbies_.at(id));
        extra["you"] = peer.member;
        ok(connection, rid, std::move(extra));
    };

    if (op == "create") {
        std::string name, player;
        Json data, memberData;
        if (!of_text("name", "Lobby", name) || !of_text("player", "Player", player) ||
            !of_data("data", kMaxDataBytes, data) || !of_data("memberData", kMaxMemberDataBytes, memberData))
            return;
        const long maxPlayers = players_of("maxPlayers", kDefaultPlayers);
        if (maxPlayers < 0) return;
        if (message.contains("public") && !message["public"].is_boolean()) return bad("public is true or false");
        // All that can refuse it comes before the player is taken out of the lobby it is in.
        if (!token_given(peer, message)) return deny(connection, rid, badToken);
        if (!room_for_another()) return deny(connection, rid, busy);
        if (!may_move(peer, nowUs)) return deny(connection, rid, tooOften);
        leave(connection, peer, nowUs);
        const u64 id = make(peer, std::move(name), message.value("public", true), static_cast<int>(maxPlayers),
                            std::move(data), nowUs);
        if (id == 0) return deny(connection, rid, busy);
        enter(id, connection, peer, std::move(player), std::move(memberData), nowUs);
        return entered(id, Json::object());
    }
    if (op == "list") {
        Json filter;
        if (!of_data("filter", kMaxDataBytes, filter)) return;
        const long limit = whole_of(message, "limit", long(kMaxListed), 1, long(kMaxListed));
        if (limit < 0) return bad("limit is a whole number from 1 to 50");
        if (!may_list(peer, nowUs))
            return deny(connection, rid, {"tooMany", "the list was asked for too often", "Wait a second."});
        peer.seenUs = nowUs;  // somebody choosing a lobby is not an idle connection
        Json list = Json::array();
        for (const auto& [id, lobby] : lobbies_) {
            if (list.size() >= std::size_t(limit)) break;
            if (!lobby.listed || lobby.game != peer.game || lobby.version != peer.version ||
                lobby.members.size() >= std::size_t(lobby.maxPlayers) || !matches(lobby.data, filter))
                continue;
            list.push_back(Json::object({{"id", id},
                                         {"code", lobby.code},
                                         {"name", lobby.name},
                                         {"players", lobby.members.size()},
                                         {"maxPlayers", lobby.maxPlayers},
                                         {"data", lobby.data}}));
        }
        return ok(connection, rid, Json::object({{"lobbies", std::move(list)}}));
    }
    if (op == "join") {
        std::string player;
        Json memberData;
        if (!of_text("player", "Player", player) || !of_data("memberData", kMaxMemberDataBytes, memberData)) return;
        if (!may_try(peer, nowUs)) return deny(connection, rid, tooMany);
        u64 id = 0;
        if (message.contains("code")) {
            const auto found = codes_.find(normal_code(text_of(message, "code")));
            if (found != codes_.end()) id = found->second;
        } else if (message.contains("invite")) {
            const std::string invite = text_of(message, "invite");
            if (invite.rfind(kSteamInvitePrefix, 0) == 0)
                return deny(connection, rid,
                            {"badRequest", "that is an invitation of Steam, not of this lobby server",
                             "It is joined with the game's Steam backend (docs/PLATFORM.md, \"Steam\")."});
            if (invite.rfind(kInvitePrefix, 0) != 0)
                return bad("invite is the text net.lobby.invite gave, \"lobby:ABC234\"");
            const auto found = codes_.find(normal_code(std::string_view(invite).substr(kInvitePrefix.size())));
            if (found != codes_.end()) id = found->second;
        } else {
            const auto it = message.find("id");
            if (it == message.end() || !it->is_number_unsigned())
                return bad("join takes the id or the code of a lobby");
            const auto found = lobbies_.find(it->get<u64>());
            // A private lobby is joined by its code only: ids can be counted through.
            if (found != lobbies_.end() && found->second.listed) id = found->first;
        }
        const auto lobby = lobbies_.find(id);
        if (lobby == lobbies_.end() || lobby->second.game != peer.game || lobby->second.version != peer.version)
            return deny(connection, rid,
                        {"notFound", "there is no such lobby", "Check the code; a lobby closes when it starts."});
        if (peer.lobby == id) return entered(id, Json::object());
        if (barred(lobby->second))
            return deny(connection, rid,
                        {"kicked", "you were put out of this lobby", "Wait a minute before you come back."});
        if (lobby->second.members.size() >= std::size_t(lobby->second.maxPlayers))
            return deny(connection, rid, {"full", "the lobby is full", ""});
        if (!may_move(peer, nowUs)) return deny(connection, rid, tooOften);
        leave(connection, peer, nowUs);
        enter(id, connection, peer, std::move(player), std::move(memberData), nowUs);
        return entered(id, Json::object());
    }
    // One step, so that two who ask at once meet: the second finds what the first made.
    if (op == "quick") {
        std::string player;
        Json data, memberData;
        if (!of_text("player", "Player", player) || !of_data("data", kMaxDataBytes, data) ||
            !of_data("memberData", kMaxMemberDataBytes, memberData))
            return;
        const long players = players_of("players", 0);
        if (players < 0) return;
        const auto fits = [&](const Lobby& lobby) {
            return lobby.listed && matches(lobby.data, data) && (players == 0 || lobby.maxPlayers == players);
        };
        // Already where a quick match would put it: leaving and coming back would only be noise to the others.
        if (const auto mine = lobbies_.find(peer.lobby); mine != lobbies_.end() && fits(mine->second)) {
            Member& member = mine->second.members.at(peer.member);
            const bool renamed = message.contains("player") && member.name != player;
            const bool redone = message.contains("memberData") && member.data != memberData;
            if (renamed || redone) {
                if (!mine->second.changes.take(nowUs, kChangesPerSecond, kChangeBurst))
                    return deny(connection, rid, tooOften);
                if (renamed) member.name = std::move(player);
                if (redone) member.data = std::move(memberData);
                changed(mine->first, mine->second, 0);
            }
            return entered(mine->first, Json::object({{"created", false}}));
        }
        for (auto& [id, lobby] : lobbies_) {
            if (lobby.game != peer.game || lobby.version != peer.version ||
                lobby.members.size() >= std::size_t(lobby.maxPlayers) || !fits(lobby) || barred(lobby))
                continue;
            const u64 found = id;
            if (!may_move(peer, nowUs)) return deny(connection, rid, tooOften);
            leave(connection, peer, nowUs);
            enter(found, connection, peer, std::move(player), std::move(memberData), nowUs);
            return entered(found, Json::object({{"created", false}}));
        }
        if (!token_given(peer, message)) return deny(connection, rid, badToken);
        if (!room_for_another()) return deny(connection, rid, busy);
        if (!may_move(peer, nowUs)) return deny(connection, rid, tooOften);
        leave(connection, peer, nowUs);
        const u64 id = make(peer, "Quick match", true, players != 0 ? static_cast<int>(players) : kDefaultPlayers,
                            std::move(data), nowUs);
        if (id == 0) return deny(connection, rid, busy);
        enter(id, connection, peer, std::move(player), std::move(memberData), nowUs);
        return entered(id, Json::object({{"created", true}}));
    }
    if (op == "leave") {
        // Counted, never refused: one kept in a lobby it wants to be out of would be taken into the game when it starts.
        // Nobody leaves more often than they enter, and entering is refused.
        if (peer.lobby != 0) (void)may_move(peer, nowUs);
        leave(connection, peer, nowUs);
        return ok(connection, rid);
    }

    const auto found = lobbies_.find(peer.lobby);
    if (found == lobbies_.end())
        return deny(connection, rid, {"notInLobby", "you are in no lobby", "Create or join one first."});
    const u64 id = found->first;
    Lobby& lobby = found->second;
    lobby.heardUs = nowUs;
    const bool owner = lobby.owner == peer.member;
    const Refusal notOwner{"notOwner", "only the lobby's owner may do that", ""};

    if (op == "invite") {
        if (message.contains("friend"))
            return deny(connection, rid,
                        {"badRequest", "this lobby server has no friends to send an invitation to",
                         "Leave friend out and share the text it answers with."});
        return ok(connection, rid, Json::object({{"invite", std::string(kInvitePrefix) + lobby.code}}));
    }

    if ((op == "setData" || op == "setMember") && !lobby.changes.take(nowUs, kChangesPerSecond, kChangeBurst))
        return deny(connection, rid, {"tooMany", "the lobby is changing too often", "Wait a moment."});
    if (op == "setData") {
        if (!owner) return deny(connection, rid, notOwner);
        Json data;
        if (message.contains("data") && !of_data("data", kMaxDataBytes, data)) return;
        std::string name;
        if (message.contains("name") && !of_text("name", "Lobby", name)) return;
        if (message.contains("public") && !message["public"].is_boolean()) return bad("public is true or false");
        if (message.contains("data")) lobby.data = std::move(data);
        if (!name.empty()) lobby.name = std::move(name);
        lobby.listed = message.value("public", lobby.listed);
        ok(connection, rid);
        return changed(id, lobby, 0);
    }
    if (op == "setMember") {
        Member& member = lobby.members.at(peer.member);
        std::string name;
        if (message.contains("name") && !of_text("name", "Player", name)) return;
        Json data;
        if (message.contains("data") && !of_data("data", kMaxMemberDataBytes, data)) return;
        if (message.contains("ready") && !message["ready"].is_boolean()) return bad("ready is true or false");
        if (!name.empty()) member.name = std::move(name);
        if (message.contains("data")) member.data = std::move(data);
        member.ready = message.value("ready", member.ready);
        ok(connection, rid);
        return changed(id, lobby, 0);
    }
    if (op == "kick") {
        if (!owner) return deny(connection, rid, notOwner);
        const long number = whole_of(message, "member", -1, 1, 0x7fffffff);
        const auto member = number < 0 ? lobby.members.end() : lobby.members.find(static_cast<u32>(number));
        if (member == lobby.members.end() || member->first == peer.member)
            return deny(connection, rid, {"notFound", "there is no such member to remove", ""});
        const u64 gone = member->second.connection;
        lobby.members.erase(member);
        if (const auto other = peers_.find(gone); other != peers_.end()) {
            other->second.lobby = 0;
            std::erase_if(lobby.barred, [&](const auto& b) { return nowUs >= b.second; });
            if (lobby.barred.size() >= kMaxBarred) lobby.barred.erase(lobby.barred.begin());
            lobby.barred.emplace_back(other->second.address, nowUs + kBarUs);
        }
        say(gone, Json::object({{"op", "left"}, {"reason", "kicked"}}));
        ok(connection, rid);
        return changed(id, lobby, 0);
    }
    if (op == "chat") {
        const std::string text = text_of(message, "text");
        if (!good_text(text, kMaxChatBytes)) return bad("text has 1 to 512 bytes, without control characters");
        if (!peer.chat.take(nowUs, kChatPerSecond, kChatBurst))
            return deny(connection, rid, {"tooMany", "too much chat at once", "Wait a moment."});
        const Json said = Json::object(
            {{"op", "chat"}, {"from", peer.member}, {"name", lobby.members.at(peer.member).name}, {"text", text}});
        ok(connection, rid);
        for (const auto& [number, member] : lobby.members) say(member.connection, said);
        return;
    }
    if (op == "start") {
        if (!owner) return deny(connection, rid, notOwner);
        const Json join = message.contains("join") ? message["join"] : Json(nullptr);
        if (const std::string why = join_problem(join); !why.empty()) return bad("join: " + why);
        ok(connection, rid);
        // The lobby has done its work: it closes, and everybody goes into the game.
        for (const auto& [number, member] : lobby.members) {
            if (const auto other = peers_.find(member.connection); other != peers_.end()) other->second.lobby = 0;
            if (member.connection != connection)
                say(member.connection, Json::object({{"op", "started"}, {"join", join}}));
        }
        codes_.erase(lobby.code);
        lobbies_.erase(found);
        return;
    }
    bad("there is no operation \"" + op.substr(0, 32) + "\"");
}

void Book::update(u64 nowUs) {
    const u64 idle = u64(std::clamp(config_.idleSeconds, 1.0, 1e7) * 1e6);
    for (auto it = lobbies_.begin(); it != lobbies_.end();) {
        if (nowUs - std::min(nowUs, it->second.heardUs) < idle) {
            ++it;
            continue;
        }
        for (const auto& [number, member] : it->second.members) {
            if (const auto peer = peers_.find(member.connection); peer != peers_.end()) peer->second.lobby = 0;
            say(member.connection, Json::object({{"op", "left"}, {"reason", "expired"}}));
        }
        codes_.erase(it->second.code);
        it = lobbies_.erase(it);
    }
}

std::vector<u64> Book::overdue(u64 nowUs) {
    const u64 alone = u64(std::clamp(config_.aloneSeconds, 1.0, 1e7) * 1e6);
    std::vector<u64> out;
    for (auto& [connection, peer] : peers_) {
        if (peer.lobby != 0)
            peer.seenUs = nowUs;
        else if (nowUs - std::min(nowUs, peer.seenUs) >= (peer.game.empty() ? kHelloUs : alone))
            out.push_back(connection);
    }
    return out;
}

std::vector<Outgoing> Book::take() { return std::exchange(out_, {}); }

Hub::Hub(Config config) : book_(std::move(config)) {}

u64 Hub::open() {
    const std::lock_guard<std::mutex> lock(mutex_);
    const u64 id = next_++;
    book_.connect(id, "memory " + std::to_string(id), now_us());
    inbox_[id];
    return id;
}

void Hub::send(u64 connection, const Json& message) {
    const std::string text = dump(message);
    const std::lock_guard<std::mutex> lock(mutex_);
    book_.receive(connection, crypto::as_bytes(text), now_us());
    deliver();
}

std::vector<Json> Hub::take(u64 connection) {
    const std::lock_guard<std::mutex> lock(mutex_);
    book_.update(now_us());
    deliver();
    const auto it = inbox_.find(connection);
    return it != inbox_.end() ? std::exchange(it->second, {}) : std::vector<Json>();
}

void Hub::close(u64 connection) {
    const std::lock_guard<std::mutex> lock(mutex_);
    book_.disconnect(connection, now_us());
    inbox_.erase(connection);
    deliver();
}

void Hub::deliver() {
    for (const Outgoing& o : book_.take())
        if (const auto it = inbox_.find(o.connection); it != inbox_.end() && it->second.size() < 4096)
            it->second.push_back(Json::parse(o.text, nullptr, false));
}

}  // namespace fa::lobby
