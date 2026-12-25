// Steam's lobbies for the engine's net.lobby.* (docs/MULTIPLAYER.md, "Lobbies and matchmaking"). The engine sends one JSON
// message per "lobby.send" request and hears back through "lobby" events, in the protocol of its own lobby server
// (fa/services/lobby.h): {"op", "rid"} is answered by {"op": "ok" | "error", "rid"}, and what happens in the lobby comes as
// {"op": "lobby" | "chat" | "left" | "started" | "invite"}.
//
// Steam keeps the lobby; this file keeps how it is read. In the lobby's data: fa_game, fa_version, fa_code, fa_public,
// fa_name, fa_data (the game's own, JSON; each key again as fa_d_<key> so Steam can filter by it), fa_kicked (who the owner
// put out: Steam has no kick, so their plugin leaves by itself) and fa_start (the way into the game). In a member's data:
// fa_name, fa_data, fa_ready. All of it is written by other people's computers, so it is checked and bounded when read.
#include <algorithm>
#include <cstdint>
#include <deque>
#include <random>
#include <set>
#include <utility>

#include "backend.h"

namespace steam_plugin {

namespace {

using Clock = std::chrono::steady_clock;

constexpr std::size_t kNameBytes = 64, kDataBytes = 2048, kMemberDataBytes = 512, kChatBytes = 512, kDataKeys = 32;
constexpr std::size_t kInviteBytes = 128, kJoinBytes = 1024;
constexpr int kMaxPlayers = 64, kDefaultPlayers = 8, kMaxListed = 50;
constexpr std::size_t kMaxWaiting = 64, kMaxKicked = 64, kMaxHandles = 4096;
#ifndef FA_STEAM_KICK_SECONDS
#define FA_STEAM_KICK_SECONDS 60  // the tests build the plugin with a shorter one
#endif
// A call result Steam never gives: under the 10 s the engine waits for an answer, so that the game hears the plugin's.
constexpr auto kSteamWait = std::chrono::seconds(8);
constexpr auto kKickTime = std::chrono::seconds(FA_STEAM_KICK_SECONDS);
constexpr const char* kCodeLetters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
constexpr const char* kConnectPrefix = "+connect_lobby ";

struct Kick {
    u32 member = 0;
    Clock::time_point until;
};

struct Lobbies {
    std::string game, version;  // of the hello; "" before it
    u64 lobby = 0;              // the one this player is in
    std::string name = "Player";
    Json data = Json::object();
    bool ready = false;
    std::string sent;  // the last lobby pushed, to push changes only
    std::vector<Kick> kicks;
    std::deque<Json> waiting;  // messages are answered in order: these wait for the one Steam is working on
    bool busy = false;
    Json rid;  // of that one
    Clock::time_point since;
    std::uint64_t generation = 0;  // a result of an earlier one is stale
    std::map<u64, u32> handles;    // lobby SteamID -> the small id the game knows (64 bits do not fit a JS number)
    u32 nextHandle = 0;
    std::set<std::string> gamePresence;  // the rich presence keys the game set itself
    bool launchChecked = false;
};

Lobbies& state() {
    static Lobbies instance;
    return instance;
}

void* matchmaking() { return steam().matchmaking; }
u32 member_id(u64 steamId) { return static_cast<u32>(steamId & 0xFFFFFFFFull); }

// ------------------------------------------------------------------------------------------------- what may be said --
// 1 to `most` bytes of UTF-8 without control characters.
bool good_text(const std::string& text, std::size_t most) {
    if (text.empty() || text.size() > most) return false;
    for (std::size_t i = 0; i < text.size();) {
        const auto c = static_cast<unsigned char>(text[i]);
        if (c < 0x20 || c == 0x7f) return false;
        const std::size_t more = c < 0x80 ? 0 : (c >> 5) == 0x6 ? 1 : (c >> 4) == 0xe ? 2 : (c >> 3) == 0x1e ? 3 : 4;
        if (more == 4 || i + more >= text.size()) return false;
        for (std::size_t k = 1; k <= more; ++k)
            if ((static_cast<unsigned char>(text[i + k]) & 0xc0) != 0x80) return false;
        i += more + 1;
    }
    return true;
}

// A flat object of strings, numbers and booleans from JSON text; {} for anything else.
Json flat_data(const std::string& text, std::size_t most) {
    Json value;
    std::string error;
    if (text.empty() || text.size() > most || !Json::parse(text, value, error) || !value.is_object() ||
        value.members().size() > kDataKeys)
        return Json::object();
    for (const auto& m : value.members()) {
        const Json::Type type = m.second.type();
        if (!good_text(m.first, kNameBytes) ||
            (type != Json::Type::String && type != Json::Type::Number && type != Json::Type::Bool))
            return Json::object();
    }
    return value;
}

std::string code_of(const std::string& text) {
    std::string out;
    for (char c : text) {
        const char upper = c >= 'a' && c <= 'z' ? static_cast<char>(c - 'a' + 'A') : c;
        if (std::string(kCodeLetters).find(upper) == std::string::npos) return {};
        out.push_back(upper);
    }
    return out.size() == 6 ? out : std::string();
}

std::string new_code() {
    std::random_device random;
    std::string out;
    for (int i = 0; i < 6; ++i) out.push_back(kCodeLetters[random() % 32u]);
    return out;
}

// A whole number of a message, within [low, high]; `fallback` when it is anything else.
int number_of(const Json& message, const char* key, int fallback, int low, int high) {
    const double v = message.number_or(key, fallback);
    return v >= low && v <= high ? static_cast<int>(v) : fallback;
}

// The lobby of "+connect_lobby <SteamID>", 0 when `text` is not that.
u64 lobby_of_invite(const std::string& text) {
    const std::string prefix = kConnectPrefix;
    if (text.rfind(prefix, 0) != 0 || text.size() == prefix.size() || text.size() > prefix.size() + 20) return 0;
    u64 value = 0;
    for (std::size_t i = prefix.size(); i < text.size(); ++i) {
        if (text[i] < '0' || text[i] > '9') return 0;
        const u64 digit = static_cast<u64>(text[i] - '0');
        if (value > (~0ull - digit) / 10) return 0;
        value = value * 10 + digit;
    }
    return value;
}

u64 number_text(const std::string& text) { return lobby_of_invite(kConnectPrefix + text); }

// -------------------------------------------------------------------------------------------------------- answering --
void push(Json message) { emit("lobby", message); }

void answer(const Json& rid, Json message) {
    message.set("op", "ok").set("rid", rid);
    push(std::move(message));
}

void refuse(const Json& rid, const char* code, const std::string& message, const std::string& hint = std::string()) {
    Json out = Json::object();
    out.set("op", "error").set("rid", rid).set("code", code).set("message", message);
    if (!hint.empty()) out.set("hint", hint);
    push(std::move(out));
}

// --------------------------------------------------------------------------------------------------- reading Steam --
std::string lobby_data(u64 lobby, const std::string& key) {
    const char* v = steam().SteamAPI_ISteamMatchmaking_GetLobbyData(matchmaking(), lobby, key.c_str());
    return v ? v : "";
}

std::string member_data(u64 lobby, u64 member, const char* key) {
    const char* v = steam().SteamAPI_ISteamMatchmaking_GetLobbyMemberData(matchmaking(), lobby, member, key);
    return v ? v : "";
}

void set_lobby_data(u64 lobby, const std::string& key, const std::string& value) {
    if (!steam().SteamAPI_ISteamMatchmaking_SetLobbyData(matchmaking(), lobby, key.c_str(), value.c_str()))
        warn_once("lobbydata", "Steam refused to set the lobby data \"" + key + "\"");
}

std::vector<u64> members_of(u64 lobby) {
    const SteamApi& s = steam();
    const int count = std::min(s.SteamAPI_ISteamMatchmaking_GetNumLobbyMembers(matchmaking(), lobby), kMaxPlayers);
    std::vector<u64> out;
    for (int i = 0; i < count; ++i)
        out.push_back(s.SteamAPI_ISteamMatchmaking_GetLobbyMemberByIndex(matchmaking(), lobby, i));
    return out;
}

u64 owner_of(u64 lobby) { return steam().SteamAPI_ISteamMatchmaking_GetLobbyOwner(matchmaking(), lobby); }

int limit_of(u64 lobby) {
    const int limit = steam().SteamAPI_ISteamMatchmaking_GetLobbyMemberLimit(matchmaking(), lobby);
    return std::max(1, std::min(limit, kMaxPlayers));
}

u32 handle_of(u64 lobby) {
    Lobbies& st = state();
    if (const auto it = st.handles.find(lobby); it != st.handles.end()) return it->second;
    if (st.handles.size() >= kMaxHandles) {  // only the current one has to stay
        const auto mine = st.handles.find(st.lobby);
        const u32 kept = mine == st.handles.end() ? 0 : mine->second;
        st.handles.clear();
        if (kept != 0) st.handles[st.lobby] = kept;
    }
    st.handles[lobby] = ++st.nextHandle;
    return st.nextHandle;
}

bool is_kicked(u64 lobby, u64 member) {
    const std::string ids = "," + lobby_data(lobby, "fa_kicked") + ",";
    return ids.find("," + std::to_string(member_id(member)) + ",") != std::string::npos;
}

std::string lobby_name(u64 lobby) {
    const std::string name = lobby_data(lobby, "fa_name");
    return good_text(name, kNameBytes) ? name : "Lobby";
}

std::string lobby_code(u64 lobby) { return code_of(lobby_data(lobby, "fa_code")); }

Json snapshot(u64 lobby) {
    const Lobbies& st = state();
    Json members = Json::array();
    for (const u64 id : members_of(lobby)) {
        if (is_kicked(lobby, id)) continue;
        Json member = Json::object();
        member.set("id", member_id(id));
        if (id == backend().selfId) {  // what this player said, which Steam may not have given back yet
            member.set("name", st.name).set("data", st.data).set("ready", st.ready);
        } else {
            std::string name = member_data(lobby, id, "fa_name");
            if (!good_text(name, kNameBytes)) name = display_name(id);
            if (!good_text(name, kNameBytes)) name = "Player";
            member.set("name", name)
                .set("data", flat_data(member_data(lobby, id, "fa_data"), kMemberDataBytes))
                .set("ready", member_data(lobby, id, "fa_ready") == "1");
        }
        members.push(std::move(member));
    }
    Json out = Json::object();
    out.set("id", handle_of(lobby))
        .set("code", lobby_code(lobby))
        .set("name", lobby_name(lobby))
        .set("public", lobby_data(lobby, "fa_public") != "0")
        .set("maxPlayers", limit_of(lobby))
        .set("data", flat_data(lobby_data(lobby, "fa_data"), kDataBytes))
        .set("owner", member_id(owner_of(lobby)))
        .set("members", std::move(members));
    return out;
}

// --------------------------------------------------------------------------------------------------- rich presence --
// What lets a friend join from Steam's friends list: the connect string, and the group they are shown in.
void show_presence() {
    const Lobbies& st = state();
    if (st.lobby == 0) return;
    const std::string id = std::to_string(st.lobby);
    const std::pair<const char*, std::string> keys[] = {
        {"connect", kConnectPrefix + id},
        {"steam_player_group", id},
        {"steam_player_group_size", std::to_string(members_of(st.lobby).size())}};
    for (const auto& [key, value] : keys)
        if (!st.gamePresence.count(key))
            steam().SteamAPI_ISteamFriends_SetRichPresence(steam().friends, key, value.c_str());
}

void hide_presence() {
    for (const char* key : {"connect", "steam_player_group", "steam_player_group_size"})
        if (!state().gamePresence.count(key)) steam().SteamAPI_ISteamFriends_SetRichPresence(steam().friends, key, "");
}

// ----------------------------------------------------------------------------------------------- in and out, pushes --
void leave_current() {
    Lobbies& st = state();
    if (st.lobby == 0) return;
    steam().SteamAPI_ISteamMatchmaking_LeaveLobby(matchmaking(), st.lobby);
    hide_presence();
    st.lobby = 0;
    st.ready = false;
    st.sent.clear();
    st.kicks.clear();
}

void left(const char* reason) {
    leave_current();
    Json message = Json::object();
    message.set("op", "left").set("reason", reason);
    push(std::move(message));
}

void remember(const Json& lobby) { state().sent = lobby.dump(); }

// Only the owner can let a player who was put out come in again: who becomes it takes over the ids it has no time for.
void adopt_kicks() {
    Lobbies& st = state();
    if (owner_of(st.lobby) != backend().selfId) return;
    const std::string ids = lobby_data(st.lobby, "fa_kicked");
    u64 id = 0;
    for (std::size_t i = 0; i <= ids.size() && i <= kMaxKicked * 11; ++i) {
        if (i < ids.size() && ids[i] >= '0' && ids[i] <= '9') {
            if (id <= 0xFFFFFFFFull) id = id * 10 + static_cast<u64>(ids[i] - '0');
            continue;
        }
        const bool known =
            std::any_of(st.kicks.begin(), st.kicks.end(), [id](const Kick& k) { return k.member == id; });
        if (id != 0 && id <= 0xFFFFFFFFull && !known && st.kicks.size() < kMaxKicked)
            st.kicks.push_back({static_cast<u32>(id), Clock::now() + kKickTime});
        id = 0;
    }
}

// The lobby's data or members changed: the game is told, or taken into the game, or out.
void changed() {
    Lobbies& st = state();
    if (st.lobby == 0) return;
    const std::string start = lobby_data(st.lobby, "fa_start");
    if (!start.empty()) {
        Json way;
        std::string error;
        if (start.size() > kJoinBytes || !Json::parse(start, way, error)) way = Json();
        leave_current();
        Json message = Json::object();
        message.set("op", "started").set("join", std::move(way));  // the engine checks what it says
        push(std::move(message));
        return;
    }
    if (is_kicked(st.lobby, backend().selfId)) return left("kicked");
    adopt_kicks();
    const Json lobby = snapshot(st.lobby);
    if (lobby.dump() == st.sent) return;
    remember(lobby);
    show_presence();
    Json message = Json::object();
    message.set("op", "lobby").set("lobby", lobby).set("you", member_id(backend().selfId));
    push(std::move(message));
}

void send_member() {
    const Lobbies& st = state();
    const SteamApi& s = steam();
    s.SteamAPI_ISteamMatchmaking_SetLobbyMemberData(matchmaking(), st.lobby, "fa_name", st.name.c_str());
    s.SteamAPI_ISteamMatchmaking_SetLobbyMemberData(matchmaking(), st.lobby, "fa_data", st.data.dump().c_str());
    s.SteamAPI_ISteamMatchmaking_SetLobbyMemberData(matchmaking(), st.lobby, "fa_ready", st.ready ? "1" : "0");
}

void set_data(u64 lobby, const Json& data) {
    const Json before = flat_data(lobby_data(lobby, "fa_data"), kDataBytes);
    for (const auto& m : before.members())
        if (!data.find(m.first))
            steam().SteamAPI_ISteamMatchmaking_DeleteLobbyData(matchmaking(), lobby, ("fa_d_" + m.first).c_str());
    set_lobby_data(lobby, "fa_data", data.dump());
    for (const auto& m : data.members()) set_lobby_data(lobby, "fa_d_" + m.first, m.second.dump());
}

// The object `key` of `message` ({} without one) as the lobby's or a member's data: false, and nothing is to change, when
// it does not fit in `most` bytes or is not flat.
bool take_data(const Json& message, const char* key, std::size_t most, Json& out) {
    const Json* v = message.find(key);
    out = Json::object();
    if (!v || !v->is_object() || v->members().empty()) return true;
    out = flat_data(v->dump(), most);
    return !out.members().empty();
}

std::string data_refusal(const char* key, std::size_t most) {
    return std::string(key) + ": it is an object of up to " + std::to_string(kDataKeys) +
           " strings, numbers and booleans, at most " + std::to_string(most) + " bytes as JSON";
}

// "" when the player and memberData of `message` can be used (they become this player's), or what is wrong.
std::string take_player(const Json& message, Json& name, Json& data) {
    const Json* player = message.find("player");
    if (player && (!player->is_string() || !good_text(player->str(), kNameBytes)))
        return "player has 1 to 64 bytes, without control characters";
    name = player ? *player : Json("Player");
    return take_data(message, "memberData", kMemberDataBytes, data) ? std::string()
                                                                    : data_refusal("memberData", kMemberDataBytes);
}

// This player is in `lobby` now (the one before is left).
void enter(u64 lobby, const Json& name, const Json& data) {
    Lobbies& st = state();
    if (st.lobby != lobby) leave_current();
    st.lobby = lobby;
    st.name = name.str();
    st.data = data;
    st.ready = false;
    send_member();
    show_presence();
}

void answer_entered(const Json& rid, Json extra) {
    const Json lobby = snapshot(state().lobby);
    remember(lobby);
    extra.set("lobby", lobby).set("you", member_id(backend().selfId));
    answer(rid, std::move(extra));
}

// ---------------------------------------------------------------------------------------------------- Steam's calls --
void pump();
void finish() { state().busy = false; }

// Continues the message being worked on when Steam completes `call`; `then` gets null when it failed. `stale`, when given,
// undoes a result that arrives after the message was already answered.
template <class T, class Then, class Stale>
void await(u64 call, Then then, Stale stale) {
    Lobbies& st = state();
    st.busy = true;
    st.since = Clock::now();
    const std::uint64_t generation = ++st.generation;
    if (call == 0) {
        refuse(st.rid, "failed", "Steam refused to start the request", "Try again in a moment.");
        finish();
        return;
    }
    backend().calls[call] = {T::kCallback, [generation, then, stale](const std::uint8_t* bytes, int size, bool failed) {
                                 T value{};
                                 const bool got = !failed && size >= static_cast<int>(sizeof value);
                                 if (got) std::memcpy(&value, bytes, sizeof value);
                                 if (generation != state().generation) {
                                     if (got) stale(value);
                                     return;
                                 }
                                 then(got ? &value : nullptr);
                                 pump();
                             }};
}

void lost_call() {
    refuse(state().rid, "network", "Steam could not complete the request",
           "Check that Steam is online (not in Offline Mode) and offer the player a retry.");
    finish();
}

using Found = std::function<void(const std::vector<u64>&)>;

// Lobbies of this game and version with room whose data has `filters`.
void search(std::vector<std::pair<std::string, std::string>> filters, int limit, Found found) {
    const Lobbies& st = state();
    const SteamApi& s = steam();
    filters.emplace_back("fa_game", st.game);
    filters.emplace_back("fa_version", st.version);
    for (const auto& [key, value] : filters)
        s.SteamAPI_ISteamMatchmaking_AddRequestLobbyListStringFilter(matchmaking(), key.c_str(), value.c_str(), 0);
    s.SteamAPI_ISteamMatchmaking_AddRequestLobbyListFilterSlotsAvailable(matchmaking(), 1);
    s.SteamAPI_ISteamMatchmaking_AddRequestLobbyListDistanceFilter(matchmaking(), 3);  // worldwide
    s.SteamAPI_ISteamMatchmaking_AddRequestLobbyListResultCountFilter(matchmaking(), limit);
    await<LobbyMatchList>(
        s.SteamAPI_ISteamMatchmaking_RequestLobbyList(matchmaking()),
        [filters, limit, found](const LobbyMatchList* r) {
            if (!r) return lost_call();
            std::vector<u64> out;
            const int count = static_cast<int>(std::min<u32>(r->count, static_cast<u32>(limit)));
            for (int i = 0; i < count; ++i) {
                const u64 lobby = steam().SteamAPI_ISteamMatchmaking_GetLobbyByIndex(matchmaking(), i);
                const bool fits = std::all_of(filters.begin(), filters.end(), [lobby](const auto& f) {
                    return lobby_data(lobby, f.first) == f.second;
                });
                if (lobby != 0 && fits) out.push_back(lobby);
            }
            found(out);
        },
        [](const LobbyMatchList&) {});
}

// Joins `lobby`. A refusal is given to `refused` (code, message); otherwise `entered` runs with the player in it.
void join(u64 lobby, const Json& name, const Json& data, std::function<void()> entered,
          std::function<void(const char*, const std::string&)> refused) {
    await<LobbyEnter>(
        steam().SteamAPI_ISteamMatchmaking_JoinLobby(matchmaking(), lobby),
        [lobby, name, data, entered, refused](const LobbyEnter* r) {
            if (!r) return lost_call();
            // EChatRoomEnterResponse: 1 success, 2 does not exist, 4 full, 6 banned.
            if (r->response == 4) return refused("full", "the lobby is full");
            if (r->response == 2) return refused("notFound", "there is no such lobby");
            if (r->response != 1)
                return refused("failed",
                               "Steam did not let this player in (response " + std::to_string(r->response) + ")");
            const char* code = nullptr;
            std::string why;
            if (lobby_data(lobby, "fa_game") != state().game || lobby_data(lobby, "fa_version") != state().version ||
                !lobby_data(lobby, "fa_start").empty()) {
                code = "notFound";
                why = "there is no such lobby for this game and version";
            } else if (is_kicked(lobby, backend().selfId)) {
                code = "kicked";
                why = "you were put out of this lobby";
            }
            if (code) {
                if (lobby != state().lobby) steam().SteamAPI_ISteamMatchmaking_LeaveLobby(matchmaking(), lobby);
                return refused(code, why);
            }
            enter(lobby, name, data);
            entered();
        },
        [lobby](const LobbyEnter& r) {
            if (r.response == 1 && lobby != state().lobby)
                steam().SteamAPI_ISteamMatchmaking_LeaveLobby(matchmaking(), lobby);
        });
}

void create(const Json& name, int maxPlayers, bool listed, const Json& data, const Json& player, const Json& own,
            const Json& extra) {
    const SteamApi& s = steam();
    // ELobbyType: 2 public, 3 invisible (found by a search for its code, shown to no friend).
    await<LobbyCreated>(
        s.SteamAPI_ISteamMatchmaking_CreateLobby(matchmaking(), listed ? 2 : 3, maxPlayers),
        [name, listed, data, player, own, extra](const LobbyCreated* r) {
            if (!r) return lost_call();
            if (r->result != kResultOk) {
                refuse(state().rid, "failed",
                       "Steam could not make the lobby (EResult " + std::to_string(r->result) + ")",
                       "Check that the player is online.");
                return finish();
            }
            const u64 lobby = r->lobby;
            set_lobby_data(lobby, "fa_game", state().game);
            set_lobby_data(lobby, "fa_version", state().version);
            set_lobby_data(lobby, "fa_code", new_code());
            set_lobby_data(lobby, "fa_public", listed ? "1" : "0");
            set_lobby_data(lobby, "fa_name", name.str());
            set_data(lobby, data);
            enter(lobby, player, own);
            answer_entered(state().rid, extra);
            finish();
        },
        [](const LobbyCreated& r) {
            if (r.result == kResultOk) steam().SteamAPI_ISteamMatchmaking_LeaveLobby(matchmaking(), r.lobby);
        });
}

void join_and_answer(u64 lobby, const Json& name, const Json& data) {
    join(
        lobby, name, data,
        [] {
            answer_entered(state().rid, Json::object());
            finish();
        },
        [](const char* code, const std::string& message) {
            refuse(state().rid, code, message);
            finish();
        });
}

// ------------------------------------------------------------------------------------------------------- operations --
void bad(const std::string& message) { refuse(state().rid, "badRequest", message); }

std::vector<std::pair<std::string, std::string>> filters_of(const Json& data) {
    std::vector<std::pair<std::string, std::string>> out{{"fa_public", "1"}};
    for (const auto& m : data.members()) out.emplace_back("fa_d_" + m.first, m.second.dump());
    return out;
}

// The next of a quick match's candidates, and a lobby of its own when none lets the player in.
void quick_next(std::vector<u64> candidates, std::size_t at, const Json& player, const Json& own, const Json& data,
                int players) {
    while (at < candidates.size() && players != 0 && limit_of(candidates[at]) != players) ++at;
    if (at >= candidates.size()) {
        Json extra = Json::object();
        extra.set("created", true);
        create(Json("Quick match"), players != 0 ? players : kDefaultPlayers, true, data, player, own, extra);
        return;
    }
    const u64 lobby = candidates[at];
    join(
        lobby, player, own,
        [] {
            Json extra = Json::object();
            extra.set("created", false);
            answer_entered(state().rid, std::move(extra));
            finish();
        },
        [candidates, at, player, own, data, players](const char*, const std::string&) {
            quick_next(candidates, at + 1, player, own, data, players);
        });
}

void quick(const Json& message, const Json& data, const Json& player, const Json& own) {
    Lobbies& st = state();
    const int players = number_of(message, "players", 0, 0, kMaxPlayers);
    // Already where a quick match would put it.
    if (st.lobby != 0 && lobby_data(st.lobby, "fa_public") != "0" && (players == 0 || limit_of(st.lobby) == players)) {
        const auto filters = filters_of(data);
        if (std::all_of(filters.begin(), filters.end(),
                        [&st](const auto& f) { return lobby_data(st.lobby, f.first) == f.second; })) {
            if (message.find("player")) st.name = player.str();
            if (message.find("memberData")) st.data = own;
            send_member();
            Json extra = Json::object();
            extra.set("created", false);
            return answer_entered(st.rid, std::move(extra));
        }
    }
    search(filters_of(data), kMaxListed, [message, player, own, data, players](const std::vector<u64>& found) {
        std::vector<u64> candidates;
        for (const u64 lobby : found)
            if (lobby != state().lobby) candidates.push_back(lobby);
        quick_next(candidates, 0, player, own, data, players);
    });
}

void enter_op(const std::string& op, const Json& message) {
    Lobbies& st = state();
    Json player, own, data;
    if (const std::string wrong = take_player(message, player, own); !wrong.empty()) return bad(wrong);
    if ((op == "create" || op == "quick") && !take_data(message, "data", kDataBytes, data))
        return bad(data_refusal("data", kDataBytes));
    if (op == "create") {
        const Json* name = message.find("name");
        if (name && (!name->is_string() || !good_text(name->str(), kNameBytes)))
            return bad("name has 1 to 64 bytes, without control characters");
        const Json* listed = message.find("public");
        return create(name ? *name : Json("Lobby"), number_of(message, "maxPlayers", kDefaultPlayers, 1, kMaxPlayers),
                      !listed || listed->boolean(), data, player, own, Json::object());
    }
    if (op == "quick") return quick(message, data, player, own);
    // join: by invitation, by the id of a list, or by code.
    if (message.find("invite")) {
        const u64 lobby = lobby_of_invite(message.string_or("invite"));
        if (lobby == 0)
            return refuse(st.rid, "badRequest", "that is not an invitation of Steam",
                          "An invitation of a lobby server of your own is joined with that server.");
        return join_and_answer(lobby, player, own);
    }
    if (const Json* id = message.find("id")) {
        u64 lobby = 0;
        for (const auto& [steamLobby, handle] : st.handles)
            if (static_cast<double>(handle) == id->num()) lobby = steamLobby;
        if (lobby == 0) return refuse(st.rid, "notFound", "there is no such lobby", "Take the id from net.lobby.list.");
        return join_and_answer(lobby, player, own);
    }
    const std::string code = code_of(message.string_or("code"));
    if (code.empty()) return refuse(st.rid, "notFound", "there is no such lobby", "A code has 6 letters and digits.");
    if (st.lobby != 0 && lobby_code(st.lobby) == code) return answer_entered(st.rid, Json::object());
    search({{"fa_code", code}}, 1, [player, own](const std::vector<u64>& found) {
        if (found.empty()) {
            refuse(state().rid, "notFound", "there is no such lobby",
                   "Check the code; a lobby closes when it starts, and a full one is not found.");
            return finish();
        }
        join_and_answer(found.front(), player, own);
    });
}

void list(const Json& message) {
    Json filter;
    if (!take_data(message, "filter", kDataBytes, filter)) return bad(data_refusal("filter", kDataBytes));
    auto filters = filters_of(filter);
    search(std::move(filters), number_of(message, "limit", kMaxListed, 1, kMaxListed),
           [](const std::vector<u64>& found) {
               Json lobbies = Json::array();
               for (const u64 lobby : found) {
                   Json entry = Json::object();
                   entry.set("id", handle_of(lobby))
                       .set("code", lobby_code(lobby))
                       .set("name", lobby_name(lobby))
                       .set("players", static_cast<int>(members_of(lobby).size()))
                       .set("maxPlayers", limit_of(lobby))
                       .set("data", flat_data(lobby_data(lobby, "fa_data"), kDataBytes));
                   lobbies.push(std::move(entry));
               }
               Json out = Json::object();
               out.set("lobbies", std::move(lobbies));
               answer(state().rid, std::move(out));
               finish();
           });
}

void invite(const Json& message) {
    Lobbies& st = state();
    const SteamApi& s = steam();
    bool sent = false;
    if (message.find("friend")) {
        const u64 guest = number_text(message.string_or("friend"));
        if (guest == 0) return bad("friend is a SteamID: the 17 digits of a friend, as text");
        sent = s.SteamAPI_ISteamMatchmaking_InviteUserToLobby(matchmaking(), st.lobby, guest);
    } else {
        sent = s.SteamAPI_ISteamUtils_IsOverlayEnabled(s.utils);
        if (sent) s.SteamAPI_ISteamFriends_ActivateGameOverlayInviteDialog(s.friends, st.lobby);
    }
    const std::string text = kConnectPrefix + std::to_string(st.lobby);
    Json out = Json::object();
    out.set("invite", text).set("sent", sent);
    answer(st.rid, std::move(out));
}

void kick(const Json& message) {
    Lobbies& st = state();
    const double wanted = message.number_or("member", -1);
    for (const u64 id : members_of(st.lobby)) {
        if (id == backend().selfId || static_cast<double>(member_id(id)) != wanted || is_kicked(st.lobby, id)) continue;
        if (st.kicks.size() >= kMaxKicked) st.kicks.erase(st.kicks.begin());
        st.kicks.push_back({member_id(id), Clock::now() + kKickTime});
        std::string ids = lobby_data(st.lobby, "fa_kicked");
        if (ids.size() > kMaxKicked * 11) ids.clear();
        set_lobby_data(st.lobby, "fa_kicked", ids + (ids.empty() ? "" : ",") + std::to_string(member_id(id)));
        answer(st.rid, Json::object());
        return changed();
    }
    refuse(st.rid, "notFound", "there is no such member to remove");
}

void in_lobby_op(const std::string& op, const Json& message) {
    Lobbies& st = state();
    if (st.lobby == 0) return refuse(st.rid, "notInLobby", "you are in no lobby", "Create or join one first.");
    if (op == "invite") return invite(message);
    const bool owner = owner_of(st.lobby) == backend().selfId;
    if ((op == "setData" || op == "kick" || op == "start") && !owner)
        return refuse(st.rid, "notOwner", "only the lobby's owner may do that");
    if (op == "kick") return kick(message);
    if (op == "setData") {
        const Json* name = message.find("name");
        if (name && (!name->is_string() || !good_text(name->str(), kNameBytes)))
            return bad("name has 1 to 64 bytes, without control characters");
        Json data;
        if (!take_data(message, "data", kDataBytes, data)) return bad(data_refusal("data", kDataBytes));
        if (name) set_lobby_data(st.lobby, "fa_name", name->str());
        if (message.find("data")) set_data(st.lobby, data);
        if (const Json* listed = message.find("public")) {
            set_lobby_data(st.lobby, "fa_public", listed->boolean() ? "1" : "0");
            steam().SteamAPI_ISteamMatchmaking_SetLobbyType(matchmaking(), st.lobby, listed->boolean() ? 2 : 3);
        }
        answer(st.rid, Json::object());
        return changed();
    }
    if (op == "setMember") {
        const Json* name = message.find("name");
        if (name && (!name->is_string() || !good_text(name->str(), kNameBytes)))
            return bad("name has 1 to 64 bytes, without control characters");
        Json data;
        if (!take_data(message, "data", kMemberDataBytes, data)) return bad(data_refusal("data", kMemberDataBytes));
        if (name) st.name = name->str();
        if (message.find("data")) st.data = data;
        if (const Json* ready = message.find("ready")) st.ready = ready->boolean();
        send_member();
        answer(st.rid, Json::object());
        return changed();
    }
    if (op == "chat") {
        const std::string text = message.string_or("text");
        if (!good_text(text, kChatBytes)) return bad("text has 1 to 512 bytes, without control characters");
        if (!steam().SteamAPI_ISteamMatchmaking_SendLobbyChatMsg(matchmaking(), st.lobby, text.data(),
                                                                 static_cast<int>(text.size())))
            return refuse(st.rid, "failed", "Steam did not take the message");
        return answer(st.rid, Json::object());
    }
    if (op == "start") {
        const Json* way = message.find("join");
        if (!way || !way->is_object() || way->dump().size() > kJoinBytes) return bad("join: it is an object");
        set_lobby_data(st.lobby, "fa_start", way->dump());
        steam().SteamAPI_ISteamMatchmaking_SetLobbyJoinable(matchmaking(), st.lobby, false);
        answer(st.rid, Json::object());
        return leave_current();  // the lobby has done its work; its data stays for those still in it
    }
    bad("there is no operation \"" + op.substr(0, 32) + "\"");
}

void handle(const Json& message) {
    Lobbies& st = state();
    const Json* rid = message.find("rid");
    st.rid = rid ? *rid : Json();
    const std::string op = message.string_or("op");
    if (op == "hello") {
        const std::string game = message.string_or("game"), version = message.string_or("version");
        if (!good_text(game, kNameBytes) || (!version.empty() && !good_text(version, kNameBytes)))
            return bad("hello names a game (1 to 64 bytes) and its version");
        leave_current();
        st.game = game;
        st.version = version;
        Json out = Json::object();
        out.set("nonce", "");  // Steam asks for no token
        return answer(st.rid, std::move(out));
    }
    if (st.game.empty()) return refuse(st.rid, "noHello", "the first message is hello");
    if (op == "create" || op == "join" || op == "quick") return enter_op(op, message);
    if (op == "list") return list(message);
    if (op == "leave") {
        leave_current();
        return answer(st.rid, Json::object());
    }
    in_lobby_op(op, message);
}

void pump() {
    Lobbies& st = state();
    while (!st.busy && !st.waiting.empty()) {
        const Json message = std::move(st.waiting.front());
        st.waiting.pop_front();
        handle(message);
    }
}

void lobby_send(FaRequest* request, const Json& args) {
    resolve(request, Json());  // what comes of it is told by events
    const Json* message = args.find("message");
    if (!message || !message->is_object()) return;
    Lobbies& st = state();
    if (st.waiting.size() >= kMaxWaiting) {
        const Json* rid = message->find("rid");
        return refuse(rid ? *rid : Json(), "tooMany", "too many lobby requests at once", "Wait for the answers.");
    }
    st.waiting.push_back(*message);
    pump();
}

void invited(u64 lobby, u64 by) {
    if (lobby == 0) return;
    Json message = Json::object();
    message.set("op", "invite").set("invite", kConnectPrefix + std::to_string(lobby));
    const std::string from = by != 0 ? display_name(by) : std::string();
    if (good_text(from, kNameBytes)) message.set("from", from);
    push(std::move(message));
}

template <class T>
bool read(const std::vector<std::uint8_t>& data, T& out) {
    if (data.size() < sizeof(T)) return false;
    std::memcpy(&out, data.data(), sizeof out);
    return true;
}

void chat_message(const LobbyChatMsg& r) {
    if (r.lobby != state().lobby || r.lobby == 0) return;
    char buffer[4096];
    u64 user = 0;
    int type = 0;
    const int size = steam().SteamAPI_ISteamMatchmaking_GetLobbyChatEntry(
        matchmaking(), r.lobby, static_cast<int>(r.chatId), &user, buffer, static_cast<int>(sizeof buffer), &type);
    if (type != 1 || size <= 0 || size > static_cast<int>(sizeof buffer) || is_kicked(r.lobby, user)) return;
    std::string text(buffer, static_cast<std::size_t>(size));
    text = text.substr(0, text.find('\0'));
    if (!good_text(text, kChatBytes)) return;
    std::string name = user == backend().selfId ? state().name : member_data(r.lobby, user, "fa_name");
    if (!good_text(name, kNameBytes)) name = "Player";
    Json message = Json::object();
    message.set("op", "chat").set("from", member_id(user)).set("name", name).set("text", text);
    push(std::move(message));
}

}  // namespace

bool lobbies_available(const SteamApi& s) {
    return s.matchmaking && s.SteamAPI_ISteamMatchmaking_RequestLobbyList &&
           s.SteamAPI_ISteamMatchmaking_AddRequestLobbyListStringFilter &&
           s.SteamAPI_ISteamMatchmaking_AddRequestLobbyListFilterSlotsAvailable &&
           s.SteamAPI_ISteamMatchmaking_AddRequestLobbyListDistanceFilter &&
           s.SteamAPI_ISteamMatchmaking_AddRequestLobbyListResultCountFilter &&
           s.SteamAPI_ISteamMatchmaking_GetLobbyByIndex && s.SteamAPI_ISteamMatchmaking_CreateLobby &&
           s.SteamAPI_ISteamMatchmaking_JoinLobby && s.SteamAPI_ISteamMatchmaking_LeaveLobby &&
           s.SteamAPI_ISteamMatchmaking_InviteUserToLobby && s.SteamAPI_ISteamMatchmaking_GetNumLobbyMembers &&
           s.SteamAPI_ISteamMatchmaking_GetLobbyMemberByIndex && s.SteamAPI_ISteamMatchmaking_GetLobbyData &&
           s.SteamAPI_ISteamMatchmaking_SetLobbyData && s.SteamAPI_ISteamMatchmaking_DeleteLobbyData &&
           s.SteamAPI_ISteamMatchmaking_GetLobbyMemberData && s.SteamAPI_ISteamMatchmaking_SetLobbyMemberData &&
           s.SteamAPI_ISteamMatchmaking_SendLobbyChatMsg && s.SteamAPI_ISteamMatchmaking_GetLobbyChatEntry &&
           s.SteamAPI_ISteamMatchmaking_SetLobbyType && s.SteamAPI_ISteamMatchmaking_SetLobbyJoinable &&
           s.SteamAPI_ISteamMatchmaking_GetLobbyOwner && s.SteamAPI_ISteamMatchmaking_GetLobbyMemberLimit &&
           s.SteamAPI_ISteamFriends_ActivateGameOverlayInviteDialog && s.SteamAPI_ISteamApps_GetLaunchCommandLine;
}

const std::map<std::string, Handler>& lobby_methods() {
    static const std::map<std::string, Handler> methods = {{"lobby.send", lobby_send}};
    return methods;
}

bool lobby_callback(int id, const std::vector<std::uint8_t>& data) {
    if (!lobbies_available(steam())) return false;
    Lobbies& st = state();
    switch (id) {
        case kLobbyDataUpdate: {
            LobbyDataUpdate r{};
            if (read(data, r) && r.success != 0 && r.lobby == st.lobby) changed();
            return true;
        }
        case kLobbyChatUpdate: {
            LobbyChatUpdate r{};
            if (!read(data, r) || r.lobby != st.lobby || st.lobby == 0) return true;
            // EChatMemberStateChange: 1 entered; 2 left, 4 disconnected, 8 kicked, 16 banned.
            if (r.userChanged == backend().selfId && (r.stateChange & 0x1e) != 0)
                left("disconnected");
            else
                changed();
            return true;
        }
        case kLobbyChatMsg: {
            LobbyChatMsg r{};
            if (read(data, r)) chat_message(r);
            return true;
        }
        case kLobbyKicked: {
            LobbyKicked r{};
            if (read(data, r) && r.lobby == st.lobby && st.lobby != 0) left("disconnected");
            return true;
        }
        case kGameLobbyJoinRequested: {  // the player accepted an invitation, or chose "Join game", while this runs
            GameLobbyJoinRequested r{};
            if (read(data, r)) invited(r.lobby, r.friendId);
            return true;
        }
        case kGameRichPresenceJoinRequested: {
            GameRichPresenceJoinRequested r{};
            if (!read(data, r)) return true;
            r.connect[sizeof r.connect - 1] = '\0';
            const std::string text = r.connect;
            if (text.size() <= kInviteBytes) invited(lobby_of_invite(text), r.friendId);
            return true;
        }
        default: return false;
    }
}

void lobby_frame() {
    if (!lobbies_available(steam())) return;
    Lobbies& st = state();
    if (!st.launchChecked) {  // the game was started by accepting an invitation
        st.launchChecked = true;
        char line[1024] = {};
        steam().SteamAPI_ISteamApps_GetLaunchCommandLine(steam().apps, line, static_cast<int>(sizeof line) - 1);
        const std::string text = line;
        const std::size_t at = text.find(kConnectPrefix);
        if (at != std::string::npos) {
            const std::size_t digits = at + std::string(kConnectPrefix).size();
            const std::size_t end = text.find_first_not_of("0123456789", digits);
            invited(lobby_of_invite(text.substr(at, end == std::string::npos ? end : end - at)), 0);
        }
    }
    if (st.busy && Clock::now() - st.since > kSteamWait) {
        ++st.generation;
        lost_call();
        pump();
    }
    const auto expired = [](const Kick& k) { return Clock::now() >= k.until; };
    if (st.lobby == 0 || std::none_of(st.kicks.begin(), st.kicks.end(), expired)) return;
    st.kicks.erase(std::remove_if(st.kicks.begin(), st.kicks.end(), expired), st.kicks.end());
    std::string ids;
    for (const Kick& k : st.kicks) ids += (ids.empty() ? "" : ",") + std::to_string(k.member);
    set_lobby_data(st.lobby, "fa_kicked", ids);
}

void lobby_presence_replaced(const std::set<std::string>& gameKeys) {
    state().gamePresence = gameKeys;
    if (lobbies_available(steam())) show_presence();
}

}  // namespace steam_plugin
