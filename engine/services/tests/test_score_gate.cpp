// Scores with a proof (platform.leaderboards.submit with {proof}): the score gate of PlatformServices holds the submit until its verdict, and
// the catalog's "proof" and "limits" are checked. The gate is scripted (no network): the verdict is given by the test, when it chooses.
#include <doctest.h>

#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/services/fake_platform.h"
#include "fa/services/platform.h"

using namespace fa;

namespace {

const char* kCatalog = R"({
  "validator": { "url": "https://validator.example.com" },
  "leaderboards": [
    { "id": "arcade", "name": "Arcade", "proof": "replay" },
    { "id": "speed", "name": "Speed", "proof": "limits",
      "limits": { "maxScore": 9000, "minScore": 0, "minTimeMs": { "forest": 30000, "cave": 45000 } } },
    { "id": "casual", "name": "Casual" }
  ]
})";

class ScriptedScoreGate final : public ScoreGate {
public:
    struct Held {
        ScoreGateRequest request;
        std::function<void(ScoreGateVerdict)> done;
    };
    void submit(ScoreGateRequest request, std::function<void(ScoreGateVerdict)> done) override {
        std::lock_guard<std::mutex> lock(mutex);
        held.push_back({std::move(request), std::move(done)});
    }
    std::size_t waiting() {
        std::lock_guard<std::mutex> lock(mutex);
        return held.size() - answered;
    }
    ScoreGateRequest answer(ScoreGateVerdict verdict) {
        Held h;
        {
            std::lock_guard<std::mutex> lock(mutex);
            REQUIRE(held.size() > answered);
            h = held[answered++];
        }
        h.done(std::move(verdict));
        return h.request;
    }
    static ScoreGateVerdict accepted(bool forwarded, bool verified = true) {
        ScoreGateVerdict v;
        v.outcome = ScoreGateVerdict::Outcome::Accepted;
        v.forwarded = forwarded;
        v.verified = verified;
        if (forwarded) v.info = Json::object({{"best", 77}, {"rank", 2}});
        return v;
    }
    static ScoreGateVerdict refused(const std::string& code, const std::string& why) {
        ScoreGateVerdict v;
        v.outcome = ScoreGateVerdict::Outcome::Refused;
        v.code = code;
        v.message = why;
        return v;
    }
    static ScoreGateVerdict pending(const std::string& why) {
        ScoreGateVerdict v;
        v.outcome = ScoreGateVerdict::Outcome::Pending;
        v.code = "busy";
        v.message = why;
        return v;
    }
    std::mutex mutex;
    std::vector<Held> held;
    std::size_t answered = 0;
};

struct Game {
    PlatformServices ps;
    std::shared_ptr<ScriptedScoreGate> gate = std::make_shared<ScriptedScoreGate>();
    explicit Game(bool withGate = true) {
        auto c = load_platform_catalog(Json::parse(kCatalog));
        REQUIRE_MESSAGE(c.ok(), (c.ok() ? std::string() : c.error().to_string()));
        ps.set_catalog(c.value());
        ps.set_backend(std::make_unique<FakeBackend>());
        if (withGate) ps.set_score_gate(gate);
    }
    std::uint64_t start_held(const Json& args) {
        auto r = ps.start("leaderboards.submit", args);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        CHECK_FALSE(r->answer.has_value());
        return r->id;
    }
    std::vector<PlatformAnswer> settle() {
        std::vector<PlatformAnswer> all;
        for (int i = 0; i < 4; ++i) {
            ps.frame();
            for (auto& a : ps.take_answers()) all.push_back(std::move(a));
        }
        return all;
    }
};

}  // namespace

TEST_CASE("score gate: a proof submit is held, handed to the gate at the next frame, and answered with the verdict") {
    Game g;
    const std::uint64_t id = g.start_held(Json::object({{"id", "arcade"}, {"score", 1234}}));
    CHECK(g.gate->waiting() == 0);  // the gate is asked on the next frame: the recording of this frame is then whole
    CHECK(g.ps.pending() == 1);
    g.ps.frame();
    REQUIRE(g.gate->waiting() == 1);
    CHECK(g.settle().empty());

    const ScoreGateRequest sent = g.gate->answer(ScriptedScoreGate::accepted(true));
    CHECK(sent.store == "fake");
    CHECK(sent.boardId == "arcade");
    CHECK(sent.score == 1234);
    CHECK(sent.proof == "replay");  // the board's own default
    CHECK(sent.level.empty());
    CHECK_FALSE(sent.timeMs.has_value());

    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK(answers[0].id == id);
    REQUIRE_MESSAGE(answers[0].ok, answers[0].error.message);
    CHECK(answers[0].result["id"] == "arcade");
    CHECK(answers[0].result["score"] == 1234);
    CHECK(answers[0].result["proof"] == "replay");
    CHECK(answers[0].result["verified"] == true);
    CHECK(answers[0].result["forwarded"] == true);
    CHECK(answers[0].result["best"] == 77);
    CHECK(g.ps.pending() == 0);
}

TEST_CASE("score gate: an accepted score the validator did not forward goes to the store from the game, with the proof "
          "merged in") {
    Game g;
    g.start_held(Json::object({{"id", "arcade"}, {"score", 500}}));
    g.ps.frame();
    g.gate->answer(ScriptedScoreGate::accepted(false));
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    REQUIRE_MESSAGE(answers[0].ok, answers[0].error.message);
    CHECK(answers[0].result["score"] == 500);
    CHECK(answers[0].result["best"] == 500);  // the fake store's own answer
    CHECK(answers[0].result["proof"] == "replay");
    CHECK(answers[0].result["verified"] == true);
    CHECK(answers[0].result["forwarded"] == false);
}

TEST_CASE("score gate: limits send level and time and say verified false") {
    Game g;
    g.start_held(Json::object({{"id", "speed"}, {"score", 800}, {"level", "forest"}, {"timeMs", 31000}}));
    g.ps.frame();
    const ScoreGateRequest sent = g.gate->answer(ScriptedScoreGate::accepted(false, false));
    CHECK(sent.proof == "limits");
    CHECK(sent.level == "forest");
    REQUIRE(sent.timeMs.has_value());
    CHECK(*sent.timeMs == 31000);
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    REQUIRE_MESSAGE(answers[0].ok, answers[0].error.message);
    CHECK(answers[0].result["proof"] == "limits");
    CHECK(answers[0].result["verified"] == false);
}

TEST_CASE("score gate: a refusal fails the submit with the validator's words, a busy validator is a network error") {
    {
        Game g;
        g.start_held(Json::object({{"id", "arcade"}, {"score", 9999}}));
        g.ps.frame();
        g.gate->answer(ScriptedScoreGate::refused("score_mismatch", "the replay reaches 100, not 9999"));
        const auto answers = g.settle();
        REQUIRE(answers.size() == 1);
        CHECK_FALSE(answers[0].ok);
        CHECK(answers[0].error.code == "failed");
        CHECK(answers[0].error.message.find("the replay reaches 100") != std::string::npos);
    }
    {
        Game g;
        g.start_held(Json::object({{"id", "arcade"}, {"score", 5}}));
        g.ps.frame();
        g.gate->answer(ScriptedScoreGate::pending("the validator is busy, try again"));
        const auto answers = g.settle();
        REQUIRE(answers.size() == 1);
        CHECK_FALSE(answers[0].ok);
        CHECK(answers[0].error.code == "network");
        CHECK(answers[0].error.message.find("busy") != std::string::npos);
    }
}

TEST_CASE("score gate: without a gate a proof submit fails closed; without a proof nothing changes") {
    Game g(false);
    g.start_held(Json::object({{"id", "arcade"}, {"score", 5}}));
    const auto answers = g.settle();
    REQUIRE(answers.size() == 1);
    CHECK_FALSE(answers[0].ok);
    CHECK(answers[0].error.code == "unavailable");
    CHECK(answers[0].error.message.find("platform.validator.url") != std::string::npos);
    CHECK(g.ps.pending() == 0);

    // A board with no proof, and an explicit {proof: "none"} on a board with one: the old behaviour, no gate involved.
    Game h;
    auto plain = h.ps.start("leaderboards.submit", Json::object({{"id", "casual"}, {"score", 5}}));
    REQUIRE(plain.ok());
    REQUIRE(plain->answer.has_value());
    REQUIRE_MESSAGE(plain->answer->ok, plain->answer->error.message);
    CHECK_FALSE(plain->answer->result.contains("proof"));
    auto none = h.ps.start("leaderboards.submit", Json::object({{"id", "arcade"}, {"score", 6}, {"proof", "none"}}));
    REQUIRE(none.ok());
    REQUIRE(none->answer.has_value());
    CHECK(none->answer->ok);
    CHECK(h.gate->waiting() == 0);
}

TEST_CASE("score gate: a bad proof option is refused with a suggestion before anything is sent") {
    Game g;
    auto bad = g.ps.start("leaderboards.submit", Json::object({{"id", "arcade"}, {"score", 5}, {"proof", "reply"}}));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("replay") != std::string::npos);

    auto noReplay =
        g.ps.start("leaderboards.submit", Json::object({{"id", "casual"}, {"score", 5}, {"proof", "replay"}}));
    REQUIRE_FALSE(noReplay.ok());
    CHECK(noReplay.error().message.find("does not declare") != std::string::npos);

    auto noLimits =
        g.ps.start("leaderboards.submit", Json::object({{"id", "casual"}, {"score", 5}, {"proof", "limits"}}));
    REQUIRE_FALSE(noLimits.ok());
    CHECK(noLimits.error().message.find("limits") != std::string::npos);

    auto level = g.ps.start("leaderboards.submit", Json::object({{"id", "speed"}, {"score", 5}, {"level", "a b"}}));
    REQUIRE_FALSE(level.ok());
    auto time = g.ps.start("leaderboards.submit", Json::object({{"id", "speed"}, {"score", 5}, {"timeMs", -3}}));
    REQUIRE_FALSE(time.ok());
    CHECK(g.gate->waiting() == 0);
}

TEST_CASE("score gate: at most 16 proof submits wait at once") {
    Game g;
    for (int i = 0; i < static_cast<int>(kPlatformMaxScoreJobs); ++i)
        g.start_held(Json::object({{"id", "arcade"}, {"score", i}}));
    auto over = g.ps.start("leaderboards.submit", Json::object({{"id", "arcade"}, {"score", 99}}));
    REQUIRE(over.ok());
    REQUIRE(over->answer.has_value());  // answered at once: it is not queued
    CHECK_FALSE(over->answer->ok);
    CHECK(over->answer->error.code == "network");
    CHECK(g.ps.pending() == static_cast<std::size_t>(kPlatformMaxScoreJobs));
}

TEST_CASE("catalog: proof and limits are read, and a mistake names its pointer") {
    const auto issues = [](const std::string& json) { return parse_platform_catalog(Json::parse(json)).issues; };
    {
        const PlatformCatalogParse p = parse_platform_catalog(Json::parse(kCatalog));
        CHECK(p.ok());
        const PlatformLeaderboard* speed = p.catalog.find_leaderboard("speed");
        REQUIRE(speed != nullptr);
        CHECK(speed->proof == "limits");
        REQUIRE(speed->limits.maxScore.has_value());
        CHECK(*speed->limits.maxScore == 9000);
        CHECK(speed->limits.minTimeMsByLevel.at("cave") == 45000);
        CHECK(speed->limits.any());
        CHECK(p.catalog.find_leaderboard("casual")->proof == "none");
        CHECK_FALSE(p.catalog.find_leaderboard("casual")->limits.any());
    }
    {
        const auto i = issues(
            R"({"leaderboards":[{"id":"a","name":"A","proof":"limits"}],"validator":{"url":"https://v.example.com"}})");
        REQUIRE_FALSE(i.empty());
        CHECK(i[0].pointer == "/platform/leaderboards/0/limits");
    }
    {
        const auto i = issues(
            R"({"leaderboards":[{"id":"a","name":"A","proof":"reply"}],"validator":{"url":"https://v.example.com"}})");
        REQUIRE_FALSE(i.empty());
        CHECK(i[0].pointer == "/platform/leaderboards/0/proof");
        CHECK(i[0].message.find("replay") != std::string::npos);  // did you mean
    }
    {
        const auto i = issues(R"({"leaderboards":[{"id":"a","name":"A","limits":{"maxScore":"high"}}]})");
        REQUIRE_FALSE(i.empty());
        CHECK(i[0].pointer.find("/platform/leaderboards/0/limits") == 0);
    }
    {  // a proof with no validator to ask
        const auto i = issues(R"({"leaderboards":[{"id":"a","name":"A","proof":"replay"}]})");
        REQUIRE_FALSE(i.empty());
        CHECK(i.back().pointer == "/platform/leaderboards/0/proof");
        CHECK(i.back().message.find("platform.validator.url") != std::string::npos);
    }
}
