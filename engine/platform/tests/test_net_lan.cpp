// LAN discovery (fa/platform/net/lan.h) on a network in memory, and once over real sockets of the loopback: nothing here
// sends a datagram to the machine's own network.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <string>
#include <thread>

#include "fa/platform/net/lan.h"

using namespace fa;
using namespace fa::net;

namespace {

constexpr const char* kGame = "com.example.race";

Address at(const char* text) {
    auto a = Address::parse(text);
    REQUIRE_MESSAGE(a.ok(), text);
    return *a;
}

lan::Advert advert(const std::string& name, u16 port = 7777) {
    lan::Advert a;
    a.name = name;
    a.version = "1.2";
    a.extra = "map=harbour";
    a.players = 1;
    a.maxPlayers = 4;
    a.port = port;
    return a;
}

struct World {
    MemoryNetwork net;
    std::vector<std::unique_ptr<lan::Host>> hosts;
    std::unique_ptr<lan::Browser> browser;
    u64 now = 1'000'000;

    World() = default;
    // The transports say goodbye as they go, and by then what a test's filter looks at (its locals) is gone.
    ~World() { net.set_intercept({}); }

    lan::Host& host(const char* where, const lan::Advert& a, const char* game = kGame) {
        std::vector<std::unique_ptr<DatagramSocket>> sockets;
        sockets.push_back(net.open(at(where)));
        auto made = lan::Host::make(game, a, std::move(sockets));
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        hosts.push_back(std::move(*made));
        return *hosts.back();
    }
    void browse(std::vector<const char*> targets, const char* from = "192.168.1.20:5000") {
        std::vector<lan::Link> links(1);
        links[0].socket = net.open(at(from));
        for (const char* t : targets) links[0].targets.push_back(at(t));
        auto made = lan::Browser::make(kGame, std::move(links));
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        browser = std::move(*made);
    }
    void run(double seconds) {
        for (u64 i = 0; i < u64(seconds * 100); ++i) {
            now += 10'000;
            if (browser) browser->update(now);
            for (auto& h : hosts)
                if (h) h->update(now);
        }
    }
};

NetworkInterface card(const char* address, const char* broadcast = nullptr, bool loopback = false) {
    NetworkInterface c;
    c.address = at(address);
    if (broadcast) c.broadcast = at(broadcast);
    c.loopback = loopback;
    return c;
}

// A socket whose card is gone under it: nothing leaves.
class Cut final : public DatagramSocket {
public:
    Cut(std::unique_ptr<DatagramSocket> inner, std::shared_ptr<bool> cut)
        : inner_(std::move(inner)), cut_(std::move(cut)) {}
    Address local_address() const override { return inner_->local_address(); }
    bool send(const Address& to, std::span<const u8> data) override { return !*cut_ && inner_->send(to, data); }
    bool receive(Address& from, std::vector<u8>& data) override { return inner_->receive(from, data); }

private:
    std::unique_ptr<DatagramSocket> inner_;
    std::shared_ptr<bool> cut_;
};

// The system of Host::open and Browser::open, in memory: its cards are whatever the test says.
struct FakeSystem {
    MemoryNetwork net;
    std::vector<NetworkInterface> cards;
    std::vector<std::string> opened, joined;
    std::vector<std::shared_ptr<bool>> cut;  // one per opened socket

    lan::System system() {
        lan::System s;
        s.cards = [this] { return cards; };
        s.open = [this](const Address& bind, const UdpSocketOptions&) -> Result<std::unique_ptr<DatagramSocket>> {
            auto socket = net.open(bind);
            if (!socket) return make_error("in use");
            opened.push_back(bind.to_string());
            cut.push_back(std::make_shared<bool>(false));
            return std::unique_ptr<DatagramSocket>(std::make_unique<Cut>(std::move(socket), cut.back()));
        };
        s.join = [this](DatagramSocket&, const Address& group, const Address& via) {
            joined.push_back(group.to_string() + " " + via.to_string());
        };
        return s;
    }
};

using Strings = std::vector<std::string>;

}  // namespace

TEST_CASE("net: a browser lists the hosts of its game, follows what they say and forgets the silent ones") {
    World w;
    lan::Host& one = w.host("192.168.1.10:47777", advert("Zoe's race"));
    w.host("10.0.0.3:47777", advert("Ana's race", 8000));
    w.host("192.168.1.11:47777", advert("Another game"), "com.example.other");
    w.browse({"192.168.1.10:47777", "10.0.0.3:47777", "192.168.1.11:47777"});
    w.run(0.1);
    auto found = w.browser->hosts();
    REQUIRE(found.size() == 2);
    CHECK(found[0].advert.name == "Ana's race");
    CHECK(found[0].address.to_string() == "10.0.0.3:8000");
    CHECK(found[1].advert.name == "Zoe's race");
    CHECK(found[1].address.to_string() == "192.168.1.10:7777");
    CHECK(found[1].advert.version == "1.2");
    CHECK(found[1].advert.extra == "map=harbour");
    CHECK(found[1].advert.players == 1);
    CHECK(found[1].advert.maxPlayers == 4);

    lan::Advert more = advert("Zoe's race");
    more.players = 3;
    REQUIRE(one.set(more).ok());
    w.run(1.2);
    CHECK(w.browser->hosts()[1].advert.players == 3);

    w.hosts[0].reset();
    w.run(7);
    found = w.browser->hosts();
    REQUIRE(found.size() == 1);
    CHECK(found[0].advert.name == "Ana's race");
    CHECK(found[0].ageSeconds < 1.5);
}

TEST_CASE("net: a host that hears a question by two roads is listed once, at its best address") {
    World w;
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    sockets.push_back(w.net.open(at("127.0.0.1:47777")));
    sockets.push_back(w.net.open(at("192.168.1.10:47777")));
    auto host = lan::Host::make(kGame, advert("Mine"), std::move(sockets));
    REQUIRE(host.ok());
    w.hosts.push_back(std::move(*host));
    w.browse({"127.0.0.1:47777", "192.168.1.10:47777"});
    w.run(2.5);
    REQUIRE(w.browser->hosts().size() == 1);
    CHECK(w.browser->hosts()[0].address.to_string() == "192.168.1.10:7777");
}

TEST_CASE("net: discovery takes only clean texts within their sizes") {
    std::vector<std::unique_ptr<DatagramSocket>> none;
    MemoryNetwork net;
    const auto with = [&](const lan::Advert& a, const std::string& game = kGame) {
        std::vector<std::unique_ptr<DatagramSocket>> sockets;
        sockets.push_back(net.open(at("192.168.1.10:0")));
        return lan::Host::make(game, a, std::move(sockets)).ok();
    };
    CHECK(with(advert("Caf\xC3\xA9")));
    CHECK_FALSE(with(advert(std::string(lan::kMaxNameBytes + 1, 'a'))));
    CHECK_FALSE(with(advert("two\nlines")));
    CHECK_FALSE(with(advert("bad \xFF byte")));
    CHECK_FALSE(with(advert("c1 \xC2\x85 control")));
    CHECK_FALSE(with(advert("no port", 0)));
    CHECK_FALSE(with(advert("fine"), ""));
    lan::Advert a = advert("fine");
    a.extra = std::string(lan::kMaxExtraBytes + 1, 'x');
    CHECK_FALSE(with(a));
    a.extra = std::string(lan::kMaxExtraBytes, 'x');
    CHECK(with(a));
    CHECK_FALSE(lan::Host::make(kGame, a, std::move(none)).ok());
}

TEST_CASE("net: a discovery answer is no larger than the question, rate-limited and only for the local network") {
    World w;
    lan::Advert big = advert(std::string(lan::kMaxNameBytes, 'n'));
    big.version = std::string(lan::kMaxVersionBytes, 'v');
    big.extra = std::string(lan::kMaxExtraBytes, 'x');
    const std::string game(lan::kMaxGameIdBytes, 'g');
    std::vector<u8> question, answer;
    w.net.set_intercept([&](const Address&, const Address& to, std::vector<u8>& data) {
        if (to.port == 47777)
            question = data;
        else
            answer = data;
        return true;
    });
    w.host("192.168.1.10:47777", big, game.c_str());
    std::vector<lan::Link> links(1);
    links[0].socket = w.net.open(at("192.168.1.20:5000"));
    links[0].targets.push_back(at("192.168.1.10:47777"));
    auto browser = lan::Browser::make(game, std::move(links));
    REQUIRE(browser.ok());
    w.browser = std::move(*browser);
    w.run(0.05);
    CHECK(question.size() == lan::kQueryBytes);
    CHECK(answer.size() > 400);
    CHECK(answer.size() <= question.size());
    REQUIRE(w.browser->hosts().size() == 1);

    // The same question over and over, from one asker and then from many.
    const std::vector<u8> asked = question;
    w.net.set_intercept(nullptr);
    w.browser.reset();
    auto one = w.net.open(at("192.168.1.30:6000"));
    std::size_t answers = 0;
    Address from;
    std::vector<u8> in;
    const auto ask = [&](DatagramSocket& socket, const std::vector<u8>& datagram) {
        socket.send(at("192.168.1.10:47777"), datagram);
        w.run(0.01);
        while (socket.receive(from, in)) ++answers;
    };
    for (int i = 0; i < 100; ++i) ask(*one, asked);  // 1 s
    CHECK(answers >= 8);
    CHECK(answers <= 13);
    answers = 0;
    w.run(5);
    std::vector<std::unique_ptr<DatagramSocket>> many;
    for (int i = 0; i < 100; ++i) many.push_back(w.net.open(at(("10.1.0." + std::to_string(i + 1) + ":6000").c_str())));
    for (auto& socket : many) ask(*socket, asked);
    CHECK(answers >= 20);
    CHECK(answers <= 61);

    // A stranger from outside, a short question and a changed one get nothing.
    answers = 0;
    w.run(5);
    auto outside = w.net.open(at("203.0.113.5:6000"));
    ask(*outside, asked);
    std::vector<u8> short_one(asked.begin(), asked.end() - 1);
    ask(*one, short_one);
    std::vector<u8> changed = asked;
    changed[3] = 9;
    ask(*one, changed);
    CHECK(answers == 0);
    ask(*one, asked);
    CHECK(answers == 1);
}

TEST_CASE("net: a browser ignores answers it did not ask for and hostile ones") {
    World w;
    std::vector<u8> question, answer;
    Address asker;
    w.net.set_intercept([&](const Address& from, const Address& to, std::vector<u8>& data) {
        if (to.port == 47777) {
            question = data;
            asker = from;
        } else {
            answer = data;
        }
        return true;
    });
    w.host("192.168.1.10:47777", advert("Real"));
    w.browse({"192.168.1.10:47777"});
    w.run(0.05);
    REQUIRE(w.browser->hosts().size() == 1);
    const std::vector<u8> real = answer;
    w.net.set_intercept(nullptr);
    w.hosts.clear();
    w.run(6);
    REQUIRE(w.browser->hosts().empty());

    // Old: its question is no longer among the last ones.
    w.run(10);
    auto liar = w.net.open(at("192.168.1.66:47777"));
    liar->send(asker, real);
    w.run(0.05);
    CHECK(w.browser->hosts().empty());

    // The same answer to the latest question is taken: what follows reaches the reader of the answer, not only the check
    // of its number.
    w.net.set_intercept([&](const Address&, const Address& to, std::vector<u8>& data) {
        if (to.port == 47777) question = data;
        return true;
    });
    w.run(1.2);
    const auto answering = [&] {
        std::vector<u8> a = real;
        std::copy_n(question.begin() + 4, 8, a.begin() + 4);
        return a;
    };
    liar->send(asker, answering());
    w.run(0.05);
    REQUIRE(w.browser->hosts().size() == 1);
    CHECK(w.browser->hosts()[0].advert.name == "Real");
    w.run(6);
    REQUIRE(w.browser->hosts().empty());

    // A cut answer is none.
    for (std::size_t n = 0; n < real.size(); ++n) {
        std::vector<u8> cut = answering();
        cut.resize(n);
        liar->send(asker, cut);
        w.run(0.01);
    }
    CHECK(w.browser->hosts().empty());

    // A changed byte may still make a legal answer (another name, another port): what is listed keeps to the limits, and
    // one address gets no more than its four places.
    u32 seed = 7;
    std::size_t listed = 0;
    for (std::size_t n = 12; n < real.size(); ++n) {
        std::vector<u8> changed = answering();
        changed[n] ^= u8((seed = seed * 1103515245u + 12345u) >> 16);
        liar->send(asker, changed);
        w.run(0.01);
        const auto found = w.browser->hosts();
        CHECK(found.size() <= 4);
        listed = std::max(listed, found.size());
        for (const lan::FoundHost& h : found) {
            CHECK(h.advert.name.size() <= lan::kMaxNameBytes);
            CHECK(h.advert.version.size() <= lan::kMaxVersionBytes);
            CHECK(h.advert.extra.size() <= lan::kMaxExtraBytes);
            CHECK(std::none_of(h.advert.name.begin(), h.advert.name.end(), [](char c) { return u8(c) < 0x20; }));
            CHECK(h.address.port != 0);
            CHECK(lan::local_network(h.address));
        }
    }
    CHECK(listed > 0);
    liar->send(asker, std::vector<u8>(2000, 0x46));
    w.run(0.05);
}

TEST_CASE("net: one address that answers as many hosts does not hide the games of the others") {
    const auto crowd = [](int sources, int each) {
        std::vector<std::string> where;
        for (int s = 0; s < sources; ++s)
            for (int i = 0; i < each; ++i)
                where.push_back("10.0.0." + std::to_string(s + 1) + ":" + std::to_string(2000 + i));
        where.push_back("192.168.1.10:47777");  // the honest one answers last
        return where;
    };
    const auto look = [](World& w, const std::vector<std::string>& where) {
        std::vector<const char*> targets;
        for (std::size_t i = 0; i < where.size(); ++i) {
            const bool honest = i + 1 == where.size();
            w.host(where[i].c_str(), advert(honest ? "Honest" : "Noise"));
            targets.push_back(where[i].c_str());
        }
        w.browse(targets);
        w.run(3.5);
        return w.browser->hosts();
    };
    {
        World w;
        const auto found = look(w, crowd(1, 10));
        REQUIRE(found.size() == 5);
        CHECK(found[0].advert.name == "Honest");
    }
    {
        World w;  // a full list
        const auto found = look(w, crowd(16, 4));
        REQUIRE(found.size() == lan::kMaxFoundHosts);
        CHECK(found[0].advert.name == "Honest");
    }
}

TEST_CASE("net: the address a browser shows stays while it answers") {
    World w;
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    sockets.push_back(w.net.open(at("192.168.1.10:47777")));
    sockets.push_back(w.net.open(at("10.0.0.3:47777")));
    auto host = lan::Host::make(kGame, advert("Twice"), std::move(sockets));
    REQUIRE(host.ok());
    w.hosts.push_back(std::move(*host));
    w.browse({"192.168.1.10:47777", "10.0.0.3:47777"});
    w.run(0.1);
    REQUIRE(w.browser->hosts().size() == 1);
    const Address first = w.browser->hosts()[0].address;
    for (int i = 0; i < 50; ++i) {
        w.run(0.1);
        CHECK(w.browser->hosts()[0].address == first);
    }
    w.net.set_intercept([&](const Address& from, const Address&, std::vector<u8>&) { return !from.same_host(first); });
    w.run(4.5);
    REQUIRE(w.browser->hosts().size() == 1);
    CHECK_FALSE(w.browser->hosts()[0].address.same_host(first));
}

TEST_CASE("net: a browser asks about once a second, not on a beat") {
    World w;
    std::vector<u64> asked;
    w.net.set_intercept([&](const Address&, const Address&, std::vector<u8>&) {
        asked.push_back(w.now);
        return true;
    });
    w.browse({"192.168.1.10:47777"});
    w.run(20);
    REQUIRE(asked.size() >= 18);
    u64 least = ~0ull, most = 0;
    for (std::size_t i = 1; i < asked.size(); ++i) {
        least = std::min(least, asked[i] - asked[i - 1]);
        most = std::max(most, asked[i] - asked[i - 1]);
    }
    CHECK(least >= 900'000);
    CHECK(most <= 1'110'000);
    CHECK(most > least);
}

TEST_CASE("net: a host follows the network cards and opens its sockets anew after the app was away") {
    FakeSystem sys;
    sys.cards = {card("192.168.1.10:0")};
    auto host = lan::Host::open(kGame, advert("Mine"), 47777, sys.system());
    REQUIRE_MESSAGE(host.ok(), host.error().message);
    CHECK(sys.opened == Strings{"0.0.0.0:47777", "[::]:47777"});
    CHECK(sys.joined == Strings{"239.255.70.65:47777 192.168.1.10:0"});
    u64 now = 1'000'000;
    const auto run = [&](double seconds) {
        for (u64 i = 0; i < u64(seconds * 10); ++i) (*host)->update(now += 100'000);
    };
    run(12);
    CHECK(sys.opened.size() == 2);

    sys.cards.push_back(card("10.0.0.2:0"));
    sys.joined.clear();
    run(5.2);
    CHECK(sys.opened == Strings{"0.0.0.0:47777", "[::]:47777", "0.0.0.0:47777"});
    CHECK(sys.joined == Strings{"239.255.70.65:47777 10.0.0.2:0", "239.255.70.65:47777 192.168.1.10:0"});

    now += 30'000'000;  // in the background
    run(0.1);
    CHECK(sys.opened.size() == 5);
}

TEST_CASE("net: a browser follows the network cards and opens a socket that stopped sending anew") {
    FakeSystem sys;
    sys.cards = {card("127.0.0.1:0", nullptr, true)};
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    sockets.push_back(sys.net.open(at("127.0.0.1:47777")));
    auto host = lan::Host::make(kGame, advert("Here"), std::move(sockets));
    REQUIRE(host.ok());
    auto browser = lan::Browser::open(kGame, 47777, sys.system());
    REQUIRE_MESSAGE(browser.ok(), browser.error().message);
    u64 now = 1'000'000;
    const auto run = [&](double seconds) {
        for (u64 i = 0; i < u64(seconds * 100); ++i) {
            now += 10'000;
            (*browser)->update(now);
            (*host)->update(now);
        }
    };
    run(1);
    REQUIRE((*browser)->hosts().size() == 1);
    CHECK(sys.opened == Strings{"127.0.0.1:0"});

    sys.cards.push_back(card("192.168.1.20:0", "192.168.1.255:0"));
    run(5);
    CHECK(sys.opened == Strings{"127.0.0.1:0", "192.168.1.20:0"});  // the link that was there stays

    *sys.cut[0] = true;
    run(6.5);
    CHECK(sys.opened == Strings{"127.0.0.1:0", "192.168.1.20:0", "127.0.0.1:0"});
    CHECK((*browser)->hosts().size() == 1);

    sys.cards.erase(sys.cards.begin());
    run(11);
    CHECK((*browser)->hosts().empty());
    CHECK(sys.opened.size() == 3);
}

TEST_CASE("net: a browser updated every few seconds still lists the hosts") {
    FakeSystem sys;
    sys.cards = {card("127.0.0.1:0", nullptr, true)};
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    sockets.push_back(sys.net.open(at("127.0.0.1:47777")));
    auto host = lan::Host::make(kGame, advert("Here"), std::move(sockets));
    REQUIRE(host.ok());
    auto browser = lan::Browser::open(kGame, 47777, sys.system());
    REQUIRE_MESSAGE(browser.ok(), browser.error().message);
    for (u64 now = 1'000'000; now < 12'000'000; now += 2'500'000) {
        (*browser)->update(now);
        (*host)->update(now);
    }
    CHECK((*browser)->hosts().size() == 1);
}

TEST_CASE("net: with more cards than links the IPv4 ones are asked through first") {
    FakeSystem sys;
    for (int i = 1; i <= 20; ++i) sys.cards.push_back(card(("[fe80::" + std::to_string(i) + "]:0").c_str()));
    sys.cards.push_back(card("192.168.1.20:0", "192.168.1.255:0"));
    auto browser = lan::Browser::open(kGame, 47777, sys.system());
    REQUIRE_MESSAGE(browser.ok(), browser.error().message);
    REQUIRE(sys.opened.size() == 16);
    CHECK(sys.opened[0] == "192.168.1.20:0");
}

TEST_CASE("net: the addresses discovery talks to") {
    for (const char* yes : {"127.0.0.1:1", "[::1]:1", "10.2.3.4:1", "172.16.0.1:1", "172.31.255.255:1", "192.168.0.1:1",
                            "169.254.1.1:1", "100.100.0.1:1", "[fe80::1]:1", "[fd00::5]:1"})
        CHECK_MESSAGE(lan::local_network(at(yes)), yes);
    for (const char* no : {"8.8.8.8:1", "172.32.0.1:1", "172.15.0.1:1", "100.128.0.1:1", "192.169.0.1:1",
                           "[2001:db8::1]:1", "224.0.0.1:1", "0.0.0.0:1"})
        CHECK_FALSE_MESSAGE(lan::local_network(at(no)), no);
    CHECK(lan::multicast_group(Address::Family::IPv4, 47777).to_string() == "239.255.70.65:47777");
    CHECK(lan::multicast_group(Address::Family::IPv6, 47777).to_string() == "[ff02::4641]:47777");
}

TEST_CASE("net: discovery over real sockets of the loopback") {
    if (!UdpSocket::supported()) return;
    for (const auto family : {Address::Family::IPv4, Address::Family::IPv6}) {
        auto listening = UdpSocket::open(Address::loopback(family, 0));
        auto asking = UdpSocket::open(Address::loopback(family, 0));
        if (family == Address::Family::IPv6 && (!listening.ok() || !asking.ok())) continue;  // a machine without IPv6
        REQUIRE(listening.ok());
        REQUIRE(asking.ok());
        const Address where = (*listening)->local_address();
        std::vector<std::unique_ptr<DatagramSocket>> sockets;
        sockets.push_back(std::move(*listening));
        auto host = lan::Host::make(kGame, advert("Here"), std::move(sockets));
        REQUIRE(host.ok());
        std::vector<lan::Link> links(1);
        links[0].socket = std::move(*asking);
        links[0].targets.push_back(where);
        auto browser = lan::Browser::make(kGame, std::move(links));
        REQUIRE(browser.ok());
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(20);
        u64 now = 1'000'000;
        while ((*browser)->hosts().empty() && std::chrono::steady_clock::now() < deadline) {
            now += 10'000;
            (*browser)->update(now);
            (*host)->update(now);
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        REQUIRE((*browser)->hosts().size() == 1);
        CHECK((*browser)->hosts()[0].address.is_loopback());
        CHECK((*browser)->hosts()[0].address.port == 7777);
    }
    const auto cards = network_interfaces();
    CHECK(std::any_of(cards.begin(), cards.end(), [](const NetworkInterface& c) {
        return c.loopback && c.address == Address::loopback(Address::Family::IPv4, 0);
    }));
}
