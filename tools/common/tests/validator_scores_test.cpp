// POST /v1/score (fa/tooling/validator_scores.h): the build lookup, the limits, the bounded child, the answer and the Steam forward.
// The child is a small shell script that stands in for `factoria run` (it prints a canned report), so these cases are fast and need no
// engine; tools/cli/tests/score_proof_test.cpp runs the real thing. The shell script cases run where /bin/sh exists (not on Windows).
#include <doctest.h>

#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <cstdlib>
#include <ctime>
#include <future>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/runtime/score_gate.h"
#include "fa/runtime/validator_client.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/net.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/validator.h"
#include "fa/tooling/validator_scores.h"
#include "fa/tooling/validator_steam.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kPublicHex = "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a";
constexpr const char* kGame = "com.example.scoretest";
constexpr const char* kSteamKey = "test-publisher-key";

crypto::Ed25519PublicKey public_key() {
    auto k = crypto::public_key_from_hex(kPublicHex);
    REQUIRE(k.ok());
    return *k;
}

void write_text(const stdfs::path& p, const std::string& text) {
    std::error_code ec;
    stdfs::create_directories(p.parent_path(), ec);
    std::ofstream out(p, std::ios::binary);
    out << text;
}

// The UTC date `offsetDays` from today as "YYYY-MM-DD" (the route checks the key against the validator's own clock).
[[maybe_unused]] std::string utc_date(int offsetDays) {
    std::time_t t = std::time(nullptr) + static_cast<std::time_t>(offsetDays) * 86400;
    std::tm tm{};
#ifdef _WIN32
    gmtime_s(&tm, &t);
#else
    gmtime_r(&t, &tm);
#endif
    char buf[16];
    std::strftime(buf, sizeof buf, "%Y-%m-%d", &tm);
    return buf;
}

std::string read_text(const stdfs::path& p) {
    std::ifstream in(p, std::ios::binary);
    return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
}

// What a Steam server would answer, and what it was asked.
class FakeSteam final : public HttpClient {
public:
    std::string name() const override { return "fake-steam"; }
    bool available() const override { return true; }
    void send(HttpRequest request, HttpDone done) override {
        HttpResponse r;
        {
            std::lock_guard<std::mutex> lock(mutex);
            requests.push_back(request);
            r.ok = true;
            if (request.url.find("GetLeaderboardsForGame") != std::string::npos) {
                r.status = lookupStatus;
                r.body = R"({"response":{"leaderboards":[{"id":77,"name":"main"},{"id":78,"name":")" + dailyName +
                         R"("}]}})";
            } else {
                r.status = setStatus;
                r.body = setBody;
            }
        }
        if (hold->load()) {  // answer later, from another thread, when the test lets go (never more than 20 s)
            std::thread([done = std::move(done), r = std::move(r), hold = hold]() mutable {
                for (int i = 0; i < 4000 && hold->load(); ++i)
                    std::this_thread::sleep_for(std::chrono::milliseconds(5));
                done(std::move(r));
            }).detach();
            return;
        }
        done(std::move(r));
    }
    std::shared_ptr<std::atomic<bool>> hold = std::make_shared<std::atomic<bool>>(false);
    std::mutex mutex;
    std::vector<HttpRequest> requests;
    int lookupStatus = 200, setStatus = 200;
    std::string dailyName = "daily " + utc_date(0);  // the Steam board the test lists for the "daily" board
    std::string setBody = R"({"result":{"result":1,"score_changed":true,"global_rank_new":3}})";
    int count(const std::string& part) {
        std::lock_guard<std::mutex> lock(mutex);
        int n = 0;
        for (const auto& q : requests) n += q.url.find(part) != std::string::npos;
        return n;
    }
};

// A real HTTP server on a loopback port that answers like Steam's Web API, for the system's client to talk to.
class SteamServer {
public:
    SteamServer() {
        auto l = net::listen_tcp_on("127.0.0.1", 0);
        REQUIRE(l.ok());
        listener_ = *l;
        thread_ = std::thread([this] { serve(); });
    }
    ~SteamServer() {
        stop_ = true;
        const net::Socket wake = net::connect_loopback(listener_.port);  // wakes accept()
        if (wake != net::kNoSocket) net::close_socket(wake);
        if (thread_.joinable()) thread_.join();
        net::close_socket(listener_.socket);
    }
    int port() const { return listener_.port; }
    std::vector<std::string> requests() {
        std::lock_guard<std::mutex> lock(mutex_);
        return requests_;
    }

private:
    void serve() {
        for (;;) {
            net::Socket s = net::accept_connection(listener_.socket);
            if (s == net::kNoSocket || stop_) {
                if (s != net::kNoSocket) net::close_socket(s);
                return;
            }
            std::string buf;
            char chunk[4096];
            std::size_t headEnd = std::string::npos;
            while ((headEnd = buf.find("\r\n\r\n")) == std::string::npos) {
                const auto n = net::recv_some(s, chunk, sizeof chunk);
                if (n <= 0) break;
                buf.append(chunk, static_cast<std::size_t>(n));
            }
            if (headEnd != std::string::npos) {
                std::size_t want = 0;
                const auto cl = buf.find("Content-Length: ");
                if (cl != std::string::npos) want = static_cast<std::size_t>(std::atoll(buf.c_str() + cl + 16));
                while (buf.size() < headEnd + 4 + want) {
                    const auto n = net::recv_some(s, chunk, sizeof chunk);
                    if (n <= 0) break;
                    buf.append(chunk, static_cast<std::size_t>(n));
                }
                {
                    std::lock_guard<std::mutex> lock(mutex_);
                    requests_.push_back(buf);
                }
                const bool lookup = buf.find("GetLeaderboardsForGame") != std::string::npos;
                const std::string body = lookup ? R"({"response":{"leaderboards":[{"id":77,"name":"main"}]}})"
                                                : R"({"result":{"result":1,"score_changed":true,"global_rank_new":1}})";
                net::send_all(s, "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: " +
                                     std::to_string(body.size()) + "\r\nConnection: close\r\n\r\n" + body);
            }
            net::close_socket(s);
        }
    }
    net::SocketRuntime sockets_;
    net::Listener listener_;
    std::thread thread_;
    std::atomic<bool> stop_{false};
    std::mutex mutex_;
    std::vector<std::string> requests_;
};

struct Fixture {
    testing::TempDir tmp;
    stdfs::path child;        // the stand-in for `factoria`
    stdfs::path argsFile;     // what it was run with
    stdfs::path reportFile;   // what it prints
    stdfs::path releaseFile;  // while a "hold" child runs it waits for this file
    Json scores = Json::object();
    std::shared_ptr<FakeSteam> steam = std::make_shared<FakeSteam>();
    std::string steamKey = kSteamKey;
    std::unique_ptr<ValidatorApp> app;
    int nonceCounter = 0;
    bool hooked = false;

    ~Fixture() {
        if (hooked) set_steam_hooks({});
    }
    Fixture(const Fixture&) = delete;
    Fixture& operator=(const Fixture&) = delete;

    Fixture() {
        argsFile = tmp.path / "args.txt";
        reportFile = tmp.path / "report.json";
        releaseFile = tmp.path / "release";
        child = tmp.path / "factoria-stub.sh";
        set_child("");
        write_build("1.0.0");
        write_build("2.0.0");
        scores = Json::object({{"builds", Json::object({{"1.0.0", "builds/1.0.0"}, {"2.0.0", "builds/2.0.0"}})},
                               {"factoria", fs::path_to_utf8(child)},
                               {"wallSeconds", 20}});
        set_report(Json::object({{"scores", Json::array({score_entry("main", 42, "replay", 9)})}}));
    }

    // `extra` is a shell line run before the report is printed.
    void set_child(const std::string& extra) {
        write_text(child, "#!/bin/sh\necho \"$@\" > '" + fs::path_to_utf8(argsFile) + "'\n" + extra + "cat '" +
                              fs::path_to_utf8(reportFile) + "'\n");
        std::error_code ec;
        stdfs::permissions(child, stdfs::perms::owner_all, stdfs::perm_options::add, ec);
    }
    void set_report(const Json& j) { write_text(reportFile, j.dump()); }

    static Json score_entry(const std::string& board, long long score, const std::string& proof, int frame) {
        return Json::object({{"boardId", board}, {"score", score}, {"proof", proof}, {"frame", frame}});
    }

    void write_build(const std::string& version) {
        Json project = Json::object(
            {{"format", "factoria.project/1"},
             {"id", kGame},
             {"name", "scores"},
             {"version", version},
             {"platform",
              Json::object(
                  {{"validator", Json::object({{"url", "https://validator.example.com"}})},
                   {"leaderboards",
                    Json::array(
                        {Json::object({{"id", "main"},
                                       {"name", "main"},
                                       {"proof", "replay"},
                                       {"limits", Json::object({{"maxScore", 100}})}}),
                         Json::object({{"id", "run"},
                                       {"name", "run"},
                                       {"proof", "replay"},
                                       {"limits", Json::object({{"minTimeMs", Json::object({{"l1", 1000}})}})}}),
                         Json::object({{"id", "lim"},
                                       {"name", "lim"},
                                       {"proof", "limits"},
                                       {"limits", Json::object({{"maxScore", 1000}, {"minScore", 0}})}}),
                         Json::object({{"id", "daily"},
                                       {"name", "daily"},
                                       {"proof", "limits"},
                                       {"period", "daily"},
                                       {"limits", Json::object({{"maxScore", 1000}})}}),
                         Json::object({{"id", "free"}, {"name", "free"}})})}})}});
        write_text(tmp.path / "builds" / version / "factoria.json", project.dump(2));
    }

    void start(bool withSteam = false) {
        if (withSteam && !scores.contains("steam"))
            scores["steam"] =
                Json::object({{"appId", "480"}, {"baseUrl", "http://127.0.0.1:9"}, {"boards", Json::object()}});
        Json config = Json::object({{"fake", Json::object({{"enabled", true}})}, {"scores", scores}});
        if (scores.contains("steam") && !steamKey.empty()) {
            // The store's own Steam section: a score for Steam names its player by the session ticket (the fake Web API
            // below answers a ticket with the SteamID64 it is made of).
            config["steam"] = Json::object({{"appId", "480"}, {"publisherKeyEnv", "STEAM_PUBLISHER_KEY"}});
            SteamHooks hooks;
            hooks.baseUrl = "http://steam.invalid";
            hooks.transport = [](const HttpRequest& r) {
                HttpResponse out;
                out.ok = true;
                out.status = 200;
                const auto at = r.url.find("ticket=");
                std::string ticket = at == std::string::npos ? std::string() : r.url.substr(at + 7);
                ticket = ticket.substr(0, ticket.find('&'));
                if (r.url.find("AuthenticateUserTicket") == std::string::npos || ticket.rfind("7656", 0) != 0 ||
                    ticket.size() != 18) {
                    out.body = R"({"response":{"error":{"errorcode":3,"errordesc":"Invalid ticket"}}})";
                    return out;
                }
                out.body = Json::object({{"response",
                                          Json::object({{"params", Json::object({{"result", "OK"},
                                                                                 {"steamid", ticket.substr(0, 17)},
                                                                                 {"ownersteamid", ticket.substr(0, 17)},
                                                                                 {"vacbanned", false},
                                                                                 {"publisherbanned", false}})}})}})
                               .dump();
                return out;
            };
            set_steam_hooks(std::move(hooks));
            hooked = true;
        }
        write_text(tmp.path / "validator.json", config.dump());
        ValidatorOptions o;
        o.dataDir = fs::path_to_utf8(tmp.path / "data");
        o.configPath = fs::path_to_utf8(tmp.path / "validator.json");
        o.gameId = kGame;
        const std::string key = steamKey;
        o.env = [key](const std::string& name) -> std::string {
            if (name == kPackSigningSeedEnv) return kSeedHex;
            if (name == "STEAM_PUBLISHER_KEY") return key;
            return "";
        };
        auto r = ValidatorApp::create(o, nullptr);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        app = std::move(*r);
        REQUIRE(app->scores() != nullptr);
        app->scores()->set_http_client(steam);
    }

    std::string nonce() { return "score-nonce-00000" + std::to_string(1000 + nonceCounter++); }

    Json request(const std::string& board, long long score, const std::string& proof = "replay", int frame = 9,
                 const std::string& version = "1.0.0") {
        Json b = Json::object({{"v", 1},
                               {"gameId", kGame},
                               {"nonce", nonce()},
                               {"store", "fake"},
                               {"boardId", board},
                               {"storeBoardId", board},
                               {"score", score},
                               {"proof", proof},
                               {"order", "desc"},
                               {"period", "none"},
                               {"frame", frame},
                               {"seed", 7},
                               {"build", Json::object({{"version", version}})}});
        if (proof == "replay") {
            std::size_t bytes = 0;
            std::string why;
            const Json recording = Json::object(
                {{"frames", Json::object({{"3", Json::object({{"keys", Json::object({{"Space", true}})}})}})},
                 {"timing", Json::array({Json::array({0.0166667, 1})})}});
            b["recording"] = Json::object({{"encoding", "zlib+base64url"},
                                           {"frames", 10},
                                           {"bytes", 0},
                                           {"data", pack_score_recording(recording, &bytes, &why)}});
            b["recording"]["bytes"] = bytes;
        }
        return b;
    }

    // A score for Steam carries the session ticket of its player; the fake Web API takes the SteamID64 and a "0" as the ticket. A request that
    // names a player and no ticket gets that player's ticket, so the cases about something else keep reading as they did.
    ValidatorResponse post(const Json& body) {
        Json b = body;
        if (b.value("store", std::string()) == "steam" && !b.contains("ticket") &&
            !b.value("playerId", std::string()).empty())
            b["ticket"] = b["playerId"].get<std::string>() + "0";
        return app->handle("POST", "/v1/score", b.dump(), "10.0.0.1", 0);
    }

    static ValidatorResult verify(const ValidatorResponse& r, const Json& body, const std::string& kind) {
        return validator_verify_answer(r.body, public_key(), kind, body["nonce"].get<std::string>(), kGame);
    }
    // A refusal: its status and the code it carries.
    static void expect_refused(const ValidatorResponse& r, const Json& body, int status, const std::string& code,
                               bool retryable) {
        CHECK(r.status == status);
        const auto v = verify(r, body, "error");
        CHECK(v.code == code);
        CHECK(v.retryable == retryable);
        CHECK(!v.message.empty());
    }
};

}  // namespace

TEST_CASE("scores: the route's own body cap is the recording's, the others keep the server's") {
    Fixture f;
    f.start();
    CHECK(f.app->body_limit("POST", "/v1/score") == kScoreMaxBodyBytes);
    CHECK(f.app->body_limit("POST", "/v1/purchase") == f.app->options().maxBodyBytes);
    CHECK(f.app->body_limit("GET", "/v1/health") == f.app->options().maxBodyBytes);
}

TEST_CASE("scores: a validator.json without the scores section refuses a score and says how to add it") {
    Fixture f;
    write_text(f.tmp.path / "validator.json", R"({"fake":{"enabled":true}})");
    ValidatorOptions o;
    o.dataDir = fs::path_to_utf8(f.tmp.path / "data");
    o.configPath = fs::path_to_utf8(f.tmp.path / "validator.json");
    o.gameId = kGame;
    o.env = [](const std::string& n) -> std::string { return n == kPackSigningSeedEnv ? kSeedHex : ""; };
    auto app = ValidatorApp::create(o, nullptr);
    REQUIRE(app.ok());
    const Json body = f.request("main", 42);
    const auto r = (*app)->handle("POST", "/v1/score", body.dump(), "10.0.0.1", 0);
    Fixture::expect_refused(r, body, 403, "scores_not_configured", false);
}

TEST_CASE("scores: the scores section is checked, with a JSON pointer and a suggestion") {
    const auto create = [](Fixture& f) {
        write_text(f.tmp.path / "validator.json", Json::object({{"scores", f.scores}}).dump());
        ValidatorOptions o;
        o.dataDir = fs::path_to_utf8(f.tmp.path / "data");
        o.configPath = fs::path_to_utf8(f.tmp.path / "validator.json");
        o.gameId = kGame;
        o.env = [](const std::string& n) -> std::string { return n == kPackSigningSeedEnv ? kSeedHex : ""; };
        return ValidatorApp::create(o, nullptr);
    };
    {
        Fixture f;
        f.scores["wallSecond"] = 5;
        const auto r = create(f);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("/scores/wallSecond") != std::string::npos);
        CHECK(r.error().hint.find("wallSeconds") != std::string::npos);
    }
    {
        Fixture f;
        f.scores["builds"]["3.0.0"] = "builds/missing";
        const auto r = create(f);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("/scores/builds/3.0.0") != std::string::npos);
        CHECK(r.error().message.find("factoria.json") != std::string::npos);
    }
    {
        Fixture f;
        f.scores["maxConcurrent"] = 99;
        const auto r = create(f);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("/scores/maxConcurrent") != std::string::npos);
    }
    {
        Fixture f;  // a build of another game
        Json other = Json::parse(read_text(f.tmp.path / "builds" / "1.0.0" / "factoria.json"));
        other["id"] = "com.example.other";
        write_text(f.tmp.path / "builds" / "1.0.0" / "factoria.json", other.dump());
        const auto r = create(f);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("com.example.other") != std::string::npos);
    }
}

TEST_CASE("scores: bad requests name the field") {
    Fixture f;
    f.start();
    const auto bad = [&](const Json& b, const std::string& field) {
        const auto r = f.post(b);
        CHECK(r.status == 400);
        const auto v = Fixture::verify(r, b, "error");
        CHECK(v.code == "bad_request");
        CHECK_MESSAGE(v.message.find(field) != std::string::npos, v.message);
    };
    Json b = f.request("main", 42);
    b.erase("score");
    bad(b, "/score");
    b = f.request("main", 42);
    b["score"] = 1.5;
    bad(b, "/score");
    b = f.request("main", 42);
    b["proof"] = "magic";
    bad(b, "/proof");
    b = f.request("main", 42);
    b.erase("recording");
    bad(b, "/recording");
    b = f.request("main", 42);
    b["recording"]["data"] = "!!not base64!!";
    const auto r = f.post(b);
    CHECK(r.status == 400);
    CHECK(Fixture::verify(r, b, "error").code == "bad_recording");
}

#if !defined(_WIN32)

TEST_CASE("scores: a recording the replay reproduces is accepted, and the child got the bounded command") {
    Fixture f;
    f.start();
    const Json body = f.request("main", 42);
    const auto r = f.post(body);
    REQUIRE(r.status == 200);
    const auto v = Fixture::verify(r, body, "score");
    REQUIRE_MESSAGE(v.ok, v.message);
    CHECK(v.payload["accepted"] == true);
    CHECK(v.payload["verified"] == true);
    CHECK(v.payload["forwarded"] == false);
    CHECK(v.payload["boardId"] == "main");
    CHECK(v.payload["score"] == 42);
    CHECK(v.payload["proof"] == "replay");

    const std::string args = read_text(f.argsFile);
    CHECK(args.find("run ") == 0);
    CHECK(args.find("builds/1.0.0") != std::string::npos);
    CHECK(args.find("--headless") != std::string::npos);
    CHECK(args.find("--frames 11") !=
          std::string::npos);  // the recording's 10 frames and the one that hands the score to the gate
    CHECK(args.find("--seed 7") != std::string::npos);
    CHECK(args.find("--json") != std::string::npos);
    // The recording's file is gone after the run, and nothing of the build is the request's.
    std::error_code ec;
    CHECK(stdfs::is_empty(f.tmp.path / "data" / "scores", ec));
    CHECK(f.app->scores()->running() == 0);
}

TEST_CASE("scores: an edited score, board, frame or time is refused with what the replay did submit") {
    Fixture f;
    f.start();
    {
        const Json body = f.request("main", 43);  // the replay submits 42
        const auto r = f.post(body);
        Fixture::expect_refused(r, body, 422, "score_mismatch", false);
        CHECK(Fixture::verify(r, body, "error").message.find("42 in frame 9") != std::string::npos);
    }
    {
        const Json body = f.request("main", 42, "replay", 8);  // another frame
        Fixture::expect_refused(f.post(body), body, 422, "score_mismatch", false);
    }
    {
        f.set_report(Json::object({{"scores", Json::array()}}));  // the replay never submits
        const Json body = f.request("main", 42);
        Fixture::expect_refused(f.post(body), body, 422, "score_mismatch", false);
    }
}

TEST_CASE("scores: a build this validator does not know is refused with the builds it has; another build's replay does "
          "not match") {
    Fixture f;
    f.start();
    {
        const Json body = f.request("main", 42, "replay", 9, "1.0.1");
        const auto r = f.post(body);
        Fixture::expect_refused(r, body, 403, "unknown_build", false);
        const auto v = Fixture::verify(r, body, "error");
        CHECK(v.hint.find("1.0.0") != std::string::npos);
        CHECK(v.hint.find("2.0.0") != std::string::npos);
    }
    {
        // The recording of build 1.0.0 played on build 2.0.0: the replay there reaches another score (the stand-in prints it).
        f.set_report(Json::object({{"scores", Json::array({Fixture::score_entry("main", 50, "replay", 9)})}}));
        const Json body = f.request("main", 42, "replay", 9, "2.0.0");
        Fixture::expect_refused(f.post(body), body, 422, "score_mismatch", false);
        CHECK(read_text(f.argsFile).find("builds/2.0.0") != std::string::npos);  // it ran build 2.0.0's copy
    }
}

TEST_CASE("scores: a failed replay is a refusal, not retryable, and says why") {
    Fixture f;
    f.set_child("echo 'the recording has no timing' >&2\nexit 3\n");
    f.start();
    const Json body = f.request("main", 42);
    const auto r = f.post(body);
    Fixture::expect_refused(r, body, 422, "replay_failed", false);
    CHECK(Fixture::verify(r, body, "error").message.find("exit code 3") != std::string::npos);
}

TEST_CASE("scores: limits accept a possible score without a replay and refuse an impossible one") {
    Fixture f;
    f.set_child("touch '" + fs::path_to_utf8(f.tmp.path / "child-ran") + "'\n");
    f.start();
    {
        const Json body = f.request("lim", 500, "limits");
        const auto r = f.post(body);
        REQUIRE(r.status == 200);
        const auto v = Fixture::verify(r, body, "score");
        REQUIRE_MESSAGE(v.ok, v.message);
        CHECK(v.payload["accepted"] == true);
        CHECK(v.payload["verified"] == false);
        CHECK(v.payload["proof"] == "limits");
    }
    {
        const Json body = f.request("lim", 1001, "limits");
        const auto r = f.post(body);
        Fixture::expect_refused(r, body, 422, "score_over_limit", false);
        CHECK(Fixture::verify(r, body, "error").message.find("1000") != std::string::npos);
    }
    {
        const Json body = f.request("lim", -1, "limits");
        Fixture::expect_refused(f.post(body), body, 422, "score_under_limit", false);
    }
    {  // a board that declares a replay is not proven by limits alone
        const Json body = f.request("main", 5, "limits");
        Fixture::expect_refused(f.post(body), body, 403, "proof_required", false);
    }
    {  // a board with no limits cannot be proven by them
        const Json body = f.request("free", 5, "limits");
        Fixture::expect_refused(f.post(body), body, 403, "no_limits", false);
    }
    {
        const Json body = f.request("nope", 5, "limits");
        const auto r = f.post(body);
        Fixture::expect_refused(r, body, 400, "unknown_board", false);
        CHECK(Fixture::verify(r, body, "error").hint.find("lim") != std::string::npos);
    }
    CHECK_FALSE(stdfs::exists(f.tmp.path / "child-ran"));  // none of these ran a replay
}

TEST_CASE("scores: limits also bound a replayed score and its time per level") {
    Fixture f;
    f.start();
    {
        const Json body = f.request("main", 101);  // over maxScore 100: refused before the child
        Fixture::expect_refused(f.post(body), body, 422, "score_over_limit", false);
    }
    {
        Json body = f.request("run", 42);
        body["level"] = "l1";
        body["timeMs"] = 500;  // the least time on l1 is 1000
        Fixture::expect_refused(f.post(body), body, 422, "time_under_limit", false);
    }
    {
        Json body = f.request("run", 42);
        body["level"] = "l9";
        body["timeMs"] = 5000;
        const auto r = f.post(body);
        Fixture::expect_refused(r, body, 422, "unknown_level", false);
        CHECK(Fixture::verify(r, body, "error").hint.find("l1") != std::string::npos);
    }
    {
        Json body = f.request("run", 42);
        body["level"] = "l1";  // no timeMs
        Fixture::expect_refused(f.post(body), body, 422, "time_required", false);
    }
    {  // level and time that match the replay's own report are accepted
        Json entry = Fixture::score_entry("run", 42, "replay", 9);
        entry["level"] = "l1";
        entry["timeMs"] = 4000;
        f.set_report(Json::object({{"scores", Json::array({entry})}}));
        Json body = f.request("run", 42);
        body["level"] = "l1";
        body["timeMs"] = 4000;
        const auto r = f.post(body);
        REQUIRE(r.status == 200);
        CHECK(Fixture::verify(r, body, "score").ok);
        body = f.request("run", 42);  // the same run claimed with another time does not match
        body["level"] = "l1";
        body["timeMs"] = 3000;
        body["nonce"] = f.nonce();
        Fixture::expect_refused(f.post(body), body, 422, "score_mismatch", false);
    }
}

TEST_CASE("scores: a child over its wall time is stopped and the refusal is retryable") {
    Fixture f;
    f.scores["wallSeconds"] = 1;
    f.set_child("sleep 30\n");
    f.start();
    const Json body = f.request("main", 42);
    const auto t0 = std::chrono::steady_clock::now();
    const auto r = f.post(body);
    const double seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    Fixture::expect_refused(r, body, 503, "replay_timeout", true);
    CHECK(seconds < 15.0);  // it was killed, it did not run its 30 s
    bool retryAfter = false;
    for (const auto& h : r.headers) retryAfter |= h.first == "Retry-After";
    CHECK(retryAfter);
    CHECK(f.app->scores()->running() == 0);
}

TEST_CASE("scores: more replays than the pool allows are busy, retryable, with Retry-After") {
    Fixture f;
    f.scores["maxConcurrent"] = 1;
    // The first child waits for the release file, so the second request meets a full pool without any sleep in the test.
    f.set_child("while [ ! -f '" + fs::path_to_utf8(f.releaseFile) + "' ]; do sleep 0.05; done\n");
    f.start();
    const Json first = f.request("main", 42);
    auto running = std::async(std::launch::async, [&] { return f.post(first); });
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(20);
    while (f.app->scores()->running() < 1 && std::chrono::steady_clock::now() < deadline)
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    REQUIRE(f.app->scores()->running() == 1);

    const Json second = f.request("main", 42);
    const auto busy = f.post(second);
    Fixture::expect_refused(busy, second, 503, "busy", true);
    bool retryAfter = false;
    for (const auto& h : busy.headers) retryAfter |= h.first == "Retry-After";
    CHECK(retryAfter);
    // Limits do not use the pool.
    const Json limits = f.request("lim", 5, "limits");
    CHECK(f.post(limits).status == 200);

    write_text(f.releaseFile, "go");
    const auto done = running.get();
    CHECK(done.status == 200);
    CHECK(f.app->scores()->running() == 0);
}

TEST_CASE("scores: an accepted Steam score is forwarded with the publisher key, the board looked up by name once") {
    Fixture f;
    f.start(true);
    const std::string player = "76561198000000001";
    Json body = f.request("main", 42);
    body["store"] = "steam";
    body["playerId"] = player;
    auto r = f.post(body);
    REQUIRE(r.status == 200);
    auto v = Fixture::verify(r, body, "score");
    REQUIRE_MESSAGE(v.ok, v.message);
    CHECK(v.payload["forwarded"] == true);
    CHECK(v.payload["verified"] == true);
    CHECK(v.payload["rank"] == 3);
    REQUIRE(f.steam->count("SetLeaderboardScore") == 1);
    REQUIRE(f.steam->count("GetLeaderboardsForGame") == 1);
    HttpRequest set;
    for (const auto& q : f.steam->requests)
        if (q.url.find("SetLeaderboardScore") != std::string::npos) set = q;
    CHECK(set.method == "POST");
    CHECK(set.url.find("http://127.0.0.1:9/ISteamLeaderboards/SetLeaderboardScore/v1/") == 0);
    CHECK(set.body.find(std::string("key=") + kSteamKey) != std::string::npos);
    CHECK(set.body.find("appid=480") != std::string::npos);
    CHECK(set.body.find("leaderboardid=77") != std::string::npos);
    CHECK(set.body.find("steamid=" + player) != std::string::npos);
    CHECK(set.body.find("score=42") != std::string::npos);
    CHECK(set.body.find("scoremethod=KeepBest") != std::string::npos);

    body = f.request("main", 42);  // the id is remembered
    body["store"] = "steam";
    body["playerId"] = player;
    CHECK(f.post(body).status == 200);
    CHECK(f.steam->count("GetLeaderboardsForGame") == 1);
    CHECK(f.steam->count("SetLeaderboardScore") == 2);
    // The child never saw the publisher key.
    CHECK(read_text(f.argsFile).find(kSteamKey) == std::string::npos);
}

TEST_CASE("scores: Steam refusals, missing player and a store that is down") {
    Fixture f;
    f.start(true);
    const auto steam_body = [&](const std::string& player, long long score = 42) {
        Json b = f.request("main", score);
        b["store"] = "steam";
        if (!player.empty()) b["playerId"] = player;
        return b;
    };
    {  // no player and no ticket: the validator cannot tell whose score it is
        const Json b = steam_body("");
        Fixture::expect_refused(f.post(b), b, 403, "invalid_ticket", false);
    }
    {
        f.steam->setStatus = 503;
        const Json b = steam_body("76561198000000001");
        Fixture::expect_refused(f.post(b), b, 502, "store_rejected", true);
        f.steam->setStatus = 200;
    }
    {
        f.steam->setBody = R"({"result":{"result":2}})";
        const Json b = steam_body("76561198000000001");
        Fixture::expect_refused(f.post(b), b, 403, "store_rejected", false);
    }
    {  // a board the store does not have: the name is the catalog's ("lim"), whatever the request says
        f.steam->setBody = R"({"result":{"result":1}})";
        Json b = f.request("lim", 5, "limits");
        b["store"] = "steam";
        b["storeBoardId"] = "main";
        b["playerId"] = "76561198000000001";
        const auto r = f.post(b);
        Fixture::expect_refused(r, b, 404, "unknown_store_board", false);
        CHECK(Fixture::verify(r, b, "error").message.find("\"lim\"") != std::string::npos);
    }
    {  // a daily board is one Steam board per day
        f.steam->setBody = R"({"result":{"result":1}})";
        Json b = f.request("daily", 5, "limits");
        b["store"] = "steam";
        b["period"] = "daily";
        b["periodKey"] = utc_date(0);
        b["playerId"] = "76561198000000001";
        const auto r = f.post(b);
        REQUIRE(r.status == 200);
        CHECK(f.steam->requests.back().body.find("leaderboardid=78") != std::string::npos);
    }
    {  // another store than Steam is not forwarded
        const Json b = f.request("main", 42);
        const auto v = Fixture::verify(f.post(b), b, "score");
        REQUIRE(v.ok);
        CHECK(v.payload["forwarded"] == false);
    }
}

TEST_CASE("scores: a Steam score belongs to the player of the session ticket, never to the id of the body") {
    Fixture f;
    f.start(true);
    const std::string mine = "76561198000000001", other = "76561198000000002";
    // The body claims another player: the ticket decides.
    Json b = f.request("main", 42);
    b["store"] = "steam";
    b["playerId"] = other;
    b["ticket"] = mine + "0";
    b["identity"] = "challenge-0000000000";
    auto r = f.post(b);
    REQUIRE(r.status == 200);
    REQUIRE(f.steam->count("SetLeaderboardScore") == 1);
    HttpRequest set;
    for (const auto& q : f.steam->requests)
        if (q.url.find("SetLeaderboardScore") != std::string::npos) set = q;
    CHECK(set.body.find("steamid=" + mine) != std::string::npos);
    CHECK(set.body.find("steamid=" + other) == std::string::npos);

    // No ticket, or a ticket Steam does not know: refused before the replay, nothing is sent.
    Json none = f.request("main", 42);
    none["store"] = "steam";
    none["playerId"] = other;
    auto refused = f.app->handle("POST", "/v1/score", none.dump(), "10.0.0.1", 0);
    Fixture::expect_refused(refused, none, 403, "invalid_ticket", false);
    Json bad = f.request("main", 42);
    bad["store"] = "steam";
    bad["ticket"] = "dead";
    refused = f.post(bad);
    Fixture::expect_refused(refused, bad, 403, "invalid_ticket", false);
    CHECK(f.steam->count("SetLeaderboardScore") == 1);
}

TEST_CASE("scores: a Steam validator without the publisher key refuses and puts nothing on the board") {
    Fixture f;
    f.steamKey.clear();
    f.start(true);
    Json b = f.request("main", 42);
    b["store"] = "steam";
    b["playerId"] = "76561198000000001";
    // No key and so no "steam" store section either: the player cannot be told, and nothing is sent to Steam.
    Fixture::expect_refused(f.post(b), b, 403, "store_not_configured", false);
    CHECK(f.steam->count("SetLeaderboardScore") == 0);
}

TEST_CASE("scores: the Steam forward over real HTTP against a local fake of the Web API") {
#if defined(_WIN32) || defined(__EMSCRIPTEN__)
    return;
#else
    std::shared_ptr<HttpClient> client(make_curl_http_client().release());
    if (!client->available()) {
        MESSAGE("no libcurl on this machine: the injected-client cases cover the forward");
        return;
    }
    SteamServer server;
    Fixture f;
    f.scores["steam"] =
        Json::object({{"appId", "480"}, {"baseUrl", "http://127.0.0.1:" + std::to_string(server.port())}});
    f.start(true);
    f.app->scores()->set_http_client(client);
    Json b = f.request("main", 42);
    b["store"] = "steam";
    b["playerId"] = "76561198000000001";
    const auto r = f.post(b);
    REQUIRE(r.status == 200);
    const auto v = Fixture::verify(r, b, "score");
    REQUIRE_MESSAGE(v.ok, v.message);
    CHECK(v.payload["forwarded"] == true);
    CHECK(v.payload["rank"] == 1);
    const auto seen = server.requests();
    REQUIRE(seen.size() == 2);
    CHECK(seen[0].find("GET /ISteamLeaderboards/GetLeaderboardsForGame/v2/?key=test-publisher-key&appid=480") == 0);
    CHECK(seen[1].find("POST /ISteamLeaderboards/SetLeaderboardScore/v1/") == 0);
    CHECK(seen[1].find("leaderboardid=77&steamid=76561198000000001&score=42&scoremethod=KeepBest") !=
          std::string::npos);
#endif
}

TEST_CASE("scores: the store's board and period come from the build's catalog, never from the request") {
    Fixture f;
    f.start(true);
    const std::string player = "76561198000000001";
    const auto last_set = [&]() {
        HttpRequest set;
        for (const auto& q : f.steam->requests)
            if (q.url.find("SetLeaderboardScore") != std::string::npos) set = q;
        return set;
    };
    {  // a valid replay of "main" naming another Steam board still writes to "main"
        Json b = f.request("main", 42);
        b["store"] = "steam";
        b["storeBoardId"] = "daily " + utc_date(0);
        b["playerId"] = player;
        REQUIRE(f.post(b).status == 200);
        CHECK(last_set().body.find("leaderboardid=77") != std::string::npos);
        CHECK(last_set().body.find("leaderboardid=78") == std::string::npos);
    }
    {  // an allTime board sent as "daily" with a key stays the allTime board
        Json b = f.request("main", 42);
        b["store"] = "steam";
        b["period"] = "daily";
        b["periodKey"] = utc_date(0);
        b["playerId"] = player;
        REQUIRE(f.post(b).status == 200);
        CHECK(last_set().body.find("leaderboardid=77") != std::string::npos);
    }
    {  // a daily board sent as allTime still needs its key: the request cannot pick the cheaper board
        Json b = f.request("daily", 5, "limits");
        b["store"] = "steam";
        b["period"] = "none";
        b["playerId"] = player;
        Fixture::expect_refused(f.post(b), b, 400, "bad_period_key", false);
    }
    for (const char* key : {"12/03/2026", "2026-12-3", "2026-13-01", "daily", "2026-12-03 ", "../../x"}) {
        Json b = f.request("daily", 5, "limits");
        b["store"] = "steam";
        b["periodKey"] = key;
        b["playerId"] = player;
        INFO("periodKey " << key);
        Fixture::expect_refused(f.post(b), b, 400, "bad_period_key", false);
    }
    {  // a well-formed date far from today names a board that does not exist: refused before any lookup
        Json b = f.request("daily", 5, "limits");
        b["store"] = "steam";
        b["periodKey"] = utc_date(-60);
        b["playerId"] = player;
        const int lookups = f.steam->count("GetLeaderboardsForGame");
        Fixture::expect_refused(f.post(b), b, 400, "bad_period_key", false);
        CHECK(f.steam->count("GetLeaderboardsForGame") == lookups);
    }
}

TEST_CASE("scores: yesterday's daily board is inside the window") {
    Fixture f;
    f.start(true);
    f.steam->dailyName = "daily " + utc_date(-1);
    Json b = f.request("daily", 5, "limits");
    b["store"] = "steam";
    b["periodKey"] = utc_date(-1);
    b["playerId"] = "76561198000000001";
    CHECK(f.post(b).status == 200);
}

TEST_CASE("scores: a Steam board the store does not list is looked up once per half minute, not once per request") {
    Fixture f;
    f.start(true);
    for (int i = 0; i < 3; ++i) {
        Json b = f.request("lim", 5, "limits");
        b["store"] = "steam";
        b["playerId"] = "76561198000000001";
        Fixture::expect_refused(f.post(b), b, 404, "unknown_store_board", false);
    }
    CHECK(f.steam->count("GetLeaderboardsForGame") == 1);
}

TEST_CASE(
    "scores: a build whose catalog has an error does not start the validator, and the section's limits are bounded") {
    const auto create = [](Fixture& f) {
        write_text(f.tmp.path / "validator.json", Json::object({{"scores", f.scores}}).dump());
        ValidatorOptions o;
        o.dataDir = fs::path_to_utf8(f.tmp.path / "data");
        o.configPath = fs::path_to_utf8(f.tmp.path / "validator.json");
        o.gameId = kGame;
        o.env = [](const std::string& n) -> std::string { return n == kPackSigningSeedEnv ? kSeedHex : ""; };
        return ValidatorApp::create(o, nullptr);
    };
    {  // a limit that is not a number would drop the limit: the board would be served with a weaker policy
        Fixture f;
        Json project = Json::parse(read_text(f.tmp.path / "builds" / "1.0.0" / "factoria.json"));
        project["platform"]["leaderboards"][0]["limits"]["maxScore"] = "one hundred";
        write_text(f.tmp.path / "builds" / "1.0.0" / "factoria.json", project.dump());
        const auto r = create(f);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("/scores/builds/1.0.0") != std::string::npos);
        CHECK(r.error().message.find("maxScore") != std::string::npos);
    }
    {
        Fixture f;
        f.scores["maxConcurrent"] = kScoresMaxConcurrent;
        CHECK(create(f).ok());
        f.scores["maxConcurrent"] =
            kScoresMaxConcurrent + 1;  // the server has 8 workers: two stay free for the other routes
        const auto r = create(f);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("/scores/maxConcurrent") != std::string::npos);
    }
    {  // the publisher key never travels in clear text to a remote host
        Fixture f;
        f.scores["steam"] = Json::object({{"appId", "480"}, {"baseUrl", "http://partner.steam-api.com"}});
        const auto r = create(f);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("/scores/steam/baseUrl") != std::string::npos);
        f.scores["steam"]["baseUrl"] = "https://partner.steam-api.com";
        CHECK(create(f).ok());
        f.scores["steam"]["baseUrl"] = "http://127.0.0.1:1";
        CHECK(create(f).ok());
    }
    {  // an orphan recording of a crashed run is removed at start; a fresh one is a sibling validator's replay and stays
        Fixture f;
        const stdfs::path dir = f.tmp.path / "data" / "scores";
        write_text(dir / "run-0-old.json", "{}");
        write_text(dir / "run-1-fresh.json", "{}");
        write_text(dir / "keep.txt", "x");
        std::error_code ec;
        stdfs::last_write_time(dir / "run-0-old.json", stdfs::file_time_type::clock::now() - std::chrono::hours(2), ec);
        REQUIRE_FALSE(ec);
        REQUIRE(create(f).ok());
        CHECK_FALSE(stdfs::exists(dir / "run-0-old.json"));
        CHECK(stdfs::exists(dir / "run-1-fresh.json"));
        CHECK(stdfs::exists(dir / "keep.txt"));
    }
}

TEST_CASE("scores: stopping the validator kills a running replay at once and answers shutting_down") {
    Fixture f;
    f.scores["wallSeconds"] = 120;
    f.set_child("while [ ! -f '" + fs::path_to_utf8(f.releaseFile) + "' ]; do sleep 0.05; done\n");
    f.start();
    const Json first = f.request("main", 42);
    const auto t0 = std::chrono::steady_clock::now();
    auto running = std::async(std::launch::async, [&] { return f.post(first); });
    const auto deadline = t0 + std::chrono::seconds(20);
    while (f.app->scores()->running() < 1 && std::chrono::steady_clock::now() < deadline)
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    REQUIRE(f.app->scores()->running() == 1);
    f.app->cancel_work();
    const auto r = running.get();
    CHECK(std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count() <
          60.0);  // not the 120 s of the wall time
    Fixture::expect_refused(r, first, 503, "shutting_down", true);
    CHECK(f.app->scores()->running() == 0);
    const Json second = f.request("main", 42);  // and a request after the stop is not run
    Fixture::expect_refused(f.post(second), second, 503, "shutting_down", true);
}

TEST_CASE("scores: the child's lines about its limits are warnings of the validator, not the replay's words") {
    Fixture f;
    f.set_child("echo fa-validator-limit-not-set:cpu >&2\necho fa-validator-limit-not-set:memory >&2\necho the "
                "recording is broken >&2\nexit 3\n");
    f.start();
    const Json body = f.request("main", 42);
    const auto r = f.post(body);
    Fixture::expect_refused(r, body, 422, "replay_failed", false);
    const std::string message = Fixture::verify(r, body, "error").message;
    CHECK(message.find("the recording is broken") != std::string::npos);
    CHECK(message.find("fa-validator-limit-not-set") == std::string::npos);
}

TEST_CASE("scores: a Steam forward holds a slot of the pool, and stopping ends its wait at once") {
    Fixture f;
    f.scores["maxConcurrent"] = 1;
    f.start(true);
    f.steam->hold->store(true);
    Json first = f.request("lim", 5, "limits");
    first["store"] = "steam";
    first["playerId"] = "76561198000000001";
    const auto t0 = std::chrono::steady_clock::now();
    auto forwarding = std::async(std::launch::async, [&] { return f.post(first); });
    const auto deadline = t0 + std::chrono::seconds(20);
    while (f.app->scores()->running() < 1 && std::chrono::steady_clock::now() < deadline)
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    REQUIRE(f.app->scores()->running() == 1);
    Json second = f.request("lim", 5, "limits");
    second["store"] = "steam";
    second["playerId"] = "76561198000000001";
    Fixture::expect_refused(f.post(second), second, 503, "busy", true);
    const Json other = f.request("lim", 5, "limits");  // a score for another store does not wait for the pool
    CHECK(f.post(other).status == 200);

    f.app->cancel_work();
    const auto r = forwarding.get();
    f.steam->hold->store(false);
    CHECK(std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count() <
          15.0);  // not the 15 s of the HTTP call
    Fixture::expect_refused(r, first, 503, "shutting_down", true);
    CHECK(f.app->scores()->running() == 0);
}

#endif
