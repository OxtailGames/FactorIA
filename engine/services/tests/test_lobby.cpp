// Lobbies (fa/services/lobby.h): the server's side as the relay and the fake platform run it.
#include <doctest.h>

#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/services/fake_platform.h"
#include "fa/services/lobby.h"
#include "fa/services/platform.h"

using namespace fa;

namespace {

struct Rig {
    lobby::Book book;
    u64 now = 1'000'000;
    u64 next = 0;
    std::vector<std::vector<Json>> heard{1};

    explicit Rig(lobby::Config config = {}) : book(std::move(config)) {}

    u64 open(const std::string& game = "com.example.game", const std::string& version = "1",
             const std::string& address = {}) {
        const u64 id = ++next;
        heard.emplace_back();
        book.connect(id, address.empty() ? "host " + std::to_string(id) : address, now);
        const Json hello = ask(id, Json::object({{"op", "hello"}, {"game", game}, {"version", version}}));
        REQUIRE(hello.value("op", "") == "ok");
        nonces.push_back(hello.value("nonce", ""));
        return id;
    }
    void raw(u64 id, const std::string& text) {
        now += 100'000;
        book.receive(id, crypto::as_bytes(text), now);
        collect();
    }
    // Sends and returns the answer to it ("ok" or "error").
    Json ask(u64 id, Json message) {
        const std::size_t before = heard[id].size();
        raw(id, message.dump());
        for (std::size_t i = before; i < heard[id].size(); ++i) {
            const std::string op = heard[id][i].value("op", "");
            if (op == "ok" || op == "error") return heard[id][i];
        }
        return Json::object();
    }
    void collect() {
        for (const lobby::Outgoing& o : book.take()) {
            REQUIRE(o.connection < heard.size());
            heard[o.connection].push_back(Json::parse(o.text));
        }
    }
    // Sends without any time passing, so no limit refills.
    void at_once(u64 id, const Json& message) {
        const std::string text = message.dump();
        book.receive(id, crypto::as_bytes(text), now);
        collect();
    }
    int count(u64 id, const std::string& op) const {
        int n = 0;
        for (const Json& message : heard[id])
            if (message.value("op", "") == op) ++n;
        return n;
    }
    Json last(u64 id, const std::string& op) const {
        for (auto it = heard[id].rbegin(); it != heard[id].rend(); ++it)
            if (it->value("op", "") == op) return *it;
        return Json::object();
    }
    std::vector<std::string> nonces;
};

Json op(const char* name, Json more = Json::object()) {
    more["op"] = name;
    return more;
}
std::string code_of(const Json& answer) { return answer.value("code", ""); }

}  // namespace

TEST_CASE("net lobby: made, listed, joined by id and by code, private ones by their code only") {
    Rig rig;
    const u64 a = rig.open(), b = rig.open(), c = rig.open(), other = rig.open("com.example.other");

    CHECK(code_of(rig.ask(a, op("setData"))) == "notInLobby");
    const Json made = rig.ask(
        a, op("create",
              {{"name", "Arena"}, {"player", "Ana"}, {"maxPlayers", 2}, {"data", {{"map", "docks"}, {"level", 3}}}}));
    REQUIRE(made.value("op", "") == "ok");
    CHECK(made["you"] == 1);
    CHECK(made["lobby"]["owner"] == 1);
    const std::string code = made["lobby"]["code"];
    CHECK(code.size() == lobby::kCodeLength);
    CHECK(lobby::normal_code(code) == code);
    const u64 id = made["lobby"]["id"].get<u64>();

    Json list = rig.ask(b, op("list", {{"filter", {{"map", "docks"}}}}));
    REQUIRE(list["lobbies"].size() == 1);
    CHECK(list["lobbies"][0]["name"] == "Arena");
    CHECK(list["lobbies"][0]["players"] == 1);
    CHECK(rig.ask(b, op("list", {{"filter", {{"map", "hills"}}}}))["lobbies"].empty());
    CHECK(rig.ask(other, op("list"))["lobbies"].empty());
    CHECK(code_of(rig.ask(other, op("join", {{"code", code}}))) == "notFound");

    std::string typed = code;
    for (char& ch : typed)
        if (ch >= 'A' && ch <= 'Z') ch = char(ch - 'A' + 'a');
    const Json joined = rig.ask(b, op("join", {{"code", typed}, {"player", "Bo"}}));
    REQUIRE(joined.value("op", "") == "ok");
    CHECK(joined["you"] == 2);
    CHECK(rig.last(a, "lobby")["lobby"]["members"].size() == 2);
    CHECK(rig.last(a, "lobby")["you"] == 1);
    CHECK(code_of(rig.ask(c, op("join", {{"id", id}}))) == "full");
    CHECK(rig.ask(c, op("list"))["lobbies"].empty());  // a full one is not offered

    // Data, ready and chat reach everybody; only the owner changes the lobby's.
    CHECK(code_of(rig.ask(b, op("setData", {{"data", {{"map", "hills"}}}}))) == "notOwner");
    CHECK(code_of(rig.ask(b, op("kick", {{"member", 1}}))) == "notOwner");
    REQUIRE(rig.ask(b, op("setMember", {{"ready", true}, {"data", {{"car", "red"}}}})).value("op", "") == "ok");
    CHECK(rig.last(a, "lobby")["lobby"]["members"][1]["ready"] == true);
    CHECK(rig.last(a, "lobby")["lobby"]["members"][1]["data"]["car"] == "red");
    REQUIRE(rig.ask(b, op("chat", {{"text", "hi"}})).value("op", "") == "ok");
    CHECK(rig.last(a, "chat")["name"] == "Bo");
    CHECK(rig.last(a, "chat")["text"] == "hi");
    CHECK(rig.last(b, "chat")["from"] == 2);
    CHECK(rig.last(c, "chat").empty());

    REQUIRE(rig.ask(a, op("setData", {{"public", false}})).value("op", "") == "ok");
    CHECK(code_of(rig.ask(a, op("kick", {{"member", 1}}))) == "notFound");  // not oneself
    REQUIRE(rig.ask(a, op("kick", {{"member", 2}})).value("op", "") == "ok");
    CHECK(rig.last(b, "left")["reason"] == "kicked");
    CHECK(code_of(rig.ask(b, op("chat", {{"text", "hey"}}))) == "notInLobby");
    CHECK(rig.ask(c, op("list"))["lobbies"].empty());
    CHECK(code_of(rig.ask(c, op("join", {{"id", id}}))) == "notFound");
    CHECK(rig.ask(c, op("join", {{"code", code}})).value("op", "") == "ok");

    // The owner leaves: the lobby is the next member's. The last one gone, it is gone.
    rig.book.disconnect(a, rig.now);
    rig.collect();
    CHECK(rig.last(c, "lobby")["lobby"]["owner"] == rig.last(c, "lobby")["you"]);
    CHECK(rig.ask(c, op("leave")).value("op", "") == "ok");
    CHECK(rig.book.lobbies() == 0);
}

TEST_CASE("net lobby: quick match meets, start sends everybody into the game, idle lobbies expire") {
    lobby::Config config;
    config.idleSeconds = 60;
    Rig rig(config);
    const u64 a = rig.open(), b = rig.open(), c = rig.open();

    const Json first = rig.ask(a, op("quick", {{"players", 2}, {"data", {{"mode", "race"}}}}));
    REQUIRE(first.value("op", "") == "ok");
    CHECK(first["created"] == true);
    const Json second = rig.ask(b, op("quick", {{"players", 2}, {"data", {{"mode", "race"}}}}));
    CHECK(second["created"] == false);
    CHECK(second["lobby"]["id"] == first["lobby"]["id"]);
    const Json third = rig.ask(c, op("quick", {{"players", 2}, {"data", {{"mode", "race"}}}}));
    CHECK(third["created"] == true);  // the first one is full

    CHECK(code_of(rig.ask(b, op("start", {{"join", {{"address", "10.0.0.1:7777"}}}}))) == "notOwner");
    CHECK(code_of(rig.ask(a, op("start"))) == "badRequest");
    CHECK(code_of(rig.ask(a, op("start", {{"join", {{"room", "ABCDEF"}}}}))) == "badRequest");
    const Json way = Json::object({{"relay", "relay.example:7778"}, {"room", "ABCDEF"}});
    REQUIRE(rig.ask(a, op("start", {{"join", way}})).value("op", "") == "ok");
    CHECK(rig.last(b, "started")["join"] == way);
    CHECK(rig.last(a, "started").empty());
    CHECK(rig.book.lobbies() == 1);

    rig.book.update(rig.now + 59'000'000);
    CHECK(rig.book.lobbies() == 1);
    rig.book.update(rig.now + 61'000'000);
    rig.collect();
    CHECK(rig.book.lobbies() == 0);
    CHECK(rig.last(c, "left")["reason"] == "expired");
}

TEST_CASE("net lobby: a server with a token asks for its proof to make one, and has a cap") {
    lobby::Config config;
    config.token = "secret";
    config.maxLobbies = 1;
    Rig rig(config);
    const u64 a = rig.open(), b = rig.open();
    CHECK(code_of(rig.ask(a, op("create"))) == "badToken");
    CHECK(code_of(rig.ask(a, op("quick"))) == "badToken");
    CHECK(code_of(rig.ask(a, op("create", {{"proof", lobby::token_proof("secret", rig.nonces[1])}}))) == "badToken");
    CHECK(rig.ask(a, op("create", {{"proof", lobby::token_proof("secret", rig.nonces[0])}})).value("op", "") == "ok");
    // Joining needs no token, and a quick match finds what is there.
    CHECK(rig.ask(b, op("quick")).value("op", "") == "ok");
    CHECK(code_of(rig.ask(b, op("create", {{"proof", lobby::token_proof("secret", rig.nonces[1])}}))) == "busy");
}

TEST_CASE("net lobby: what comes from the network is bounded and refused, never trusted") {
    Rig rig;
    const u64 a = rig.open();
    for (const std::string& text :
         {std::string("nonsense"), std::string("[1,2]"), std::string("{\"op\":5}"),
          std::string(lobby::kMaxMessageBytes + 1, ' '), std::string(4000, '['),
          std::string("{\"op\":\"create\",\"data\":{\"a\":{\"b\":1}}}"),
          std::string("{\"op\":\"create\",\"maxPlayers\":1e300}"),
          std::string("{\"op\":\"create\",\"maxPlayers\":2.5}"), std::string("{\"op\":\"create\",\"name\":\"\\n\"}"),
          std::string("{\"op\":\"join\",\"id\":-1}"), std::string("{\"op\":\"list\",\"limit\":0}")}) {
        rig.now += 1'000'000;
        const std::size_t before = rig.heard[a].size();
        rig.raw(a, text);
        REQUIRE(rig.heard[a].size() == before + 1);
        CHECK_MESSAGE(rig.heard[a].back().value("op", "") == "error", text);
    }
    CHECK(rig.book.lobbies() == 0);

    // Guessing codes: so many joins a minute from one address.
    int tooMany = 0;
    for (int i = 0; i < 40; ++i)
        if (code_of(rig.ask(a, op("join", {{"code", "ABCDEF"}}))) == "tooMany") ++tooMany;
    CHECK(tooMany >= 5);

    // A flood of messages is answered with tooMany, not acted on.
    const u64 b = rig.open();
    const std::string list = op("list").dump();
    for (int i = 0; i < 100; ++i) rig.book.receive(b, crypto::as_bytes(list), rig.now);
    rig.collect();
    CHECK(rig.last(b, "error")["code"] == "tooMany");

    CHECK_FALSE(lobby::data_problem(Json::array(), 100).empty());
    CHECK_FALSE(lobby::data_problem(Json::object({{"k", std::string(200, 'x')}}), 100).empty());
    CHECK(lobby::data_problem(Json::object({{"k", 1}}), 100).empty());
    CHECK(lobby::join_problem(Json::object({{"address", "10.0.0.1:1"}})).empty());
    CHECK_FALSE(lobby::join_problem(Json::object({{"address", "a"}, {"relay", "b"}, {"room", "ABCDEF"}})).empty());
    CHECK_FALSE(lobby::join_problem(Json::object({{"address", "a"}, {"serverKey", "zz"}})).empty());
    CHECK_FALSE(lobby::join_problem(Json::object({{"address", 4}})).empty());
}

TEST_CASE("net lobby: going in and out of lobbies is limited per connection and per address") {
    Rig rig;
    const u64 a = rig.open(), b = rig.open();
    REQUIRE(rig.ask(a, op("create", {{"maxPlayers", 16}})).value("op", "") == "ok");
    // Each entering or leaving is a message to every member.
    for (int i = 0; i < 15; ++i) {
        rig.at_once(b, op("quick"));
        rig.at_once(b, op("leave"));
    }
    CHECK(rig.count(a, "lobby") == 10);
    CHECK(rig.last(b, "error")["code"] == "tooMany");

    // New connections of one host do not start over.
    rig.now += 60'000'000;
    std::vector<u64> crowd;
    for (int i = 0; i < 8; ++i) crowd.push_back(rig.open("com.example.game", "1", "one host"));
    const int before = rig.count(a, "lobby");
    for (const u64 c : crowd)
        for (int i = 0; i < 10; ++i) {
            rig.at_once(c, op("quick"));
            rig.at_once(c, op("leave"));
        }
    CHECK(rig.count(a, "lobby") - before <= 40 + int(crowd.size()));  // the last leave of each is never refused
}

TEST_CASE("net lobby: whoever wants to leave always can, however often it came in") {
    Rig rig;
    const u64 a = rig.open("com.example.game", "1", "one host"), b = rig.open("com.example.game", "1", "one host");
    REQUIRE(rig.ask(a, op("create", {{"maxPlayers", 16}})).value("op", "") == "ok");
    std::vector<u64> crowd;
    for (int i = 0; i < 8; ++i) crowd.push_back(rig.open("com.example.game", "1", "one host"));
    REQUIRE(rig.ask(b, op("quick")).value("op", "") == "ok");
    for (const u64 c : crowd)  // the others of its address use up what they share
        for (int i = 0; i < 10; ++i) {
            rig.at_once(c, op("quick"));
            rig.at_once(c, op("leave"));
        }
    rig.at_once(b, op("leave"));
    CHECK(rig.last(b, "error").empty());
    CHECK(code_of(rig.ask(b, op("chat", {{"text", "hi"}}))) == "notInLobby");
}

TEST_CASE("net lobby: a quick match for who is already where it would put them tells nobody") {
    Rig rig;
    const u64 a = rig.open(), b = rig.open();
    const Json first = rig.ask(a, op("quick", {{"players", 4}}));
    REQUIRE(rig.ask(b, op("quick", {{"players", 4}})).value("op", "") == "ok");
    const int told = rig.count(a, "lobby");
    const Json again = rig.ask(b, op("quick", {{"players", 4}}));
    CHECK(again["created"] == false);
    CHECK(again["lobby"]["id"] == first["lobby"]["id"]);
    CHECK(again["you"] == 2);
    CHECK(rig.count(a, "lobby") == told);

    // Unless it now calls itself something else.
    const Json renamed = rig.ask(b, op("quick", {{"players", 4}, {"player", "Bo"}, {"memberData", {{"car", 3}}}}));
    CHECK(renamed["created"] == false);
    CHECK(renamed["lobby"]["members"][1]["name"] == "Bo");
    CHECK(renamed["lobby"]["members"][1]["data"]["car"] == 3);
    CHECK(rig.count(a, "lobby") == told + 1);
}

TEST_CASE("net lobby: a create or a quick match that is refused leaves the player where it was") {
    lobby::Config config;
    config.token = "secret";
    config.maxLobbies = 1;
    Rig rig(config);
    const u64 a = rig.open(), b = rig.open();
    const std::string proofA = lobby::token_proof("secret", rig.nonces[0]);
    const std::string proofB = lobby::token_proof("secret", rig.nonces[1]);
    REQUIRE(rig.ask(a, op("create", {{"proof", proofA}})).value("op", "") == "ok");
    REQUIRE(rig.ask(b, op("quick")).value("op", "") == "ok");

    const Json other = Json::object({{"mode", "other"}});
    CHECK(code_of(rig.ask(b, op("quick", {{"data", other}}))) == "badToken");
    CHECK(code_of(rig.ask(b, op("create", {{"proof", proofB}}))) == "busy");
    CHECK(code_of(rig.ask(b, op("quick", {{"data", other}, {"proof", proofB}}))) == "busy");
    CHECK(rig.ask(b, op("chat", {{"text", "still here"}})).value("op", "") == "ok");
    CHECK(rig.last(a, "lobby")["lobby"]["members"].size() == 2);

    // Alone in the only lobby there is room for, its player may trade it for another.
    REQUIRE(rig.ask(a, op("leave")).value("op", "") == "ok");
    CHECK(rig.ask(b, op("create", {{"proof", proofB}})).value("op", "") == "ok");
    CHECK(rig.book.lobbies() == 1);
}

TEST_CASE("net lobby: lists are limited, and a connection in no lobby is not kept for ever") {
    Rig rig;
    const u64 a = rig.open();
    for (int i = 0; i < 10; ++i) rig.at_once(a, op("list"));
    CHECK(rig.count(a, "error") == 5);
    CHECK(rig.last(a, "error")["code"] == "tooMany");

    Rig idle;
    const u64 start = idle.now;
    idle.book.connect(100, "silent", start);
    const u64 browsing = idle.open(), playing = idle.open();
    REQUIRE(idle.ask(playing, op("create")).value("op", "") == "ok");
    CHECK(idle.book.overdue(start + 9'000'000).empty());
    CHECK(idle.book.overdue(start + 11'000'000) == std::vector<u64>{100});
    idle.book.disconnect(100, start + 11'000'000);
    CHECK(idle.book.overdue(start + 119'000'000).empty());
    CHECK(idle.book.overdue(start + 121'000'000) == std::vector<u64>{browsing});
    // Who leaves a lobby has its time again.
    REQUIRE(idle.ask(playing, op("leave")).value("op", "") == "ok");
    idle.book.disconnect(browsing, start + 121'000'000);
    CHECK(idle.book.overdue(start + 200'000'000).empty());
    CHECK(idle.book.overdue(start + 300'000'000) == std::vector<u64>{playing});
}

TEST_CASE("net lobby: who is put out of a lobby stays out of it for a minute") {
    Rig rig;
    const u64 a = rig.open(), b = rig.open();
    const Json made = rig.ask(a, op("create"));
    const std::string code = made["lobby"]["code"];
    const u64 id = made["lobby"]["id"].get<u64>();
    REQUIRE(rig.ask(b, op("join", {{"code", code}})).value("op", "") == "ok");
    REQUIRE(rig.ask(a, op("kick", {{"member", 2}})).value("op", "") == "ok");
    CHECK(code_of(rig.ask(b, op("join", {{"code", code}}))) == "kicked");
    CHECK(code_of(rig.ask(b, op("join", {{"id", id}}))) == "kicked");
    // The address is what the server can tell: another connection from it is the same player.
    const u64 again = rig.open("com.example.game", "1", "host 2");
    CHECK(code_of(rig.ask(again, op("join", {{"code", code}}))) == "kicked");
    const Json quick = rig.ask(b, op("quick"));
    CHECK(quick["created"] == true);
    CHECK(quick["lobby"]["id"] != made["lobby"]["id"]);
    rig.now += 61'000'000;
    CHECK(rig.ask(b, op("join", {{"code", code}})).value("op", "") == "ok");
}

TEST_CASE("net lobby: an invitation is the lobby's code, and joins like it; another platform's is refused") {
    Rig rig;
    const u64 a = rig.open(), b = rig.open(), c = rig.open();
    CHECK(code_of(rig.ask(a, op("invite"))) == "notInLobby");
    const Json made = rig.ask(a, op("create", {{"public", false}}));
    const std::string invite = rig.ask(a, op("invite")).value("invite", std::string());
    CHECK(invite == "lobby:" + made["lobby"].value("code", std::string()));
    CHECK(code_of(rig.ask(a, op("invite", {{"friend", "76561198000000002"}}))) == "badRequest");

    CHECK(rig.ask(b, op("join", {{"invite", invite}}))["lobby"]["members"].size() == 2);
    CHECK(code_of(rig.ask(c, op("join", {{"invite", "lobby:ZZZZZZ"}}))) == "notFound");
    CHECK(code_of(rig.ask(c, op("join", {{"invite", "ABC234"}}))) == "badRequest");
    const Json steam = rig.ask(c, op("join", {{"invite", "+connect_lobby 109775240000000123"}}));
    CHECK(code_of(steam) == "badRequest");
    CHECK(steam.value("message", std::string()).find("Steam") != std::string::npos);
}

TEST_CASE("net lobby: the fake platform keeps lobbies, two that share a hub see each other") {
    const auto hub = std::make_shared<lobby::Hub>();
    PlatformServices one, two;
    CHECK_FALSE(one.lobby_send(op("list")).ok());  // no platform, no lobbies
    one.set_backend(std::make_unique<FakeBackend>());
    two.set_backend(std::make_unique<FakeBackend>());
    one.fake()->set_lobbies(hub);
    two.fake()->set_lobbies(hub);
    const auto send = [](PlatformServices& services, Json message) {
        REQUIRE(services.lobby_send(message).ok());
        services.frame();
        return services.take_lobby_messages();
    };
    for (PlatformServices* services : {&one, &two})
        CHECK(send(*services, op("hello", {{"game", "com.example.game"}})).size() == 1);
    const std::vector<Json> made = send(one, op("create", {{"name", "Here"}}));
    REQUIRE(made.size() == 1);
    CHECK(made[0]["lobby"]["name"] == "Here");
    const std::vector<Json> list = send(two, op("list"));
    REQUIRE(list.size() == 1);
    CHECK(list[0]["lobbies"].size() == 1);
    CHECK(one.take_events().empty());  // the lobby's messages are not the game's platform events

    two.fake()->set_lobbies(nullptr);  // one of its own: nothing there
    CHECK(send(two, op("hello", {{"game", "com.example.game"}})).size() == 1);
    CHECK(send(two, op("list"))[0]["lobbies"].empty());
}

TEST_CASE("net lobby: the invitation a game is started with is read from its arguments") {
    // What the player program is given, argument by argument.
    const auto read = [](std::vector<const char*> args) {
        std::string invite;
        std::vector<std::string> others;
        const int count = static_cast<int>(args.size());
        for (int i = 0; i < count; ++i)
            if (!lobby::launch_invite(count, args.data(), i, invite))
                others.emplace_back(args[static_cast<std::size_t>(i)]);
        return std::pair{invite, others};
    };
    CHECK(read({"-novid", "+connect_lobby", "109775240000000123", "-x"}) ==
          std::pair{std::string("+connect_lobby 109775240000000123"), std::vector<std::string>{"-novid", "-x"}});
    CHECK(read({"+net_invite", "lobby:ABC234"}).first == "lobby:ABC234");
    CHECK(read({"+net_invite"}).first.empty());
    CHECK(read({"+connect_lobby", ""}).first.empty());
    CHECK(read({"+connect", "10.0.0.1"}).second.size() == 2);
}
