// design.review (fa/tooling/design_review.h): the rule table, and the command on generated play sessions.
#include <doctest.h>

#include <set>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/design_review.h"
#include "fa/tooling/docs.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using fa::testing::TempDir;

namespace {

struct Review {
    TempDir dir;
    CommandRegistry reg;
    Review() {
        write(
            "factoria.json",
            R"({"format":"factoria.project/1","name":"R","id":"com.example.r","mainScene":"scenes/main.scene.json"})");
        register_tooling_commands(reg, dir.str());
    }
    void write(const std::string& rel, const std::string& text) const {
        REQUIRE(fs::write_text((dir.path / rel).generic_string(), text).ok());
    }
    // A play.auto session: `ended`, the phases as {name, time}, and extra members merged in.
    void session(const std::string& name, const std::string& ended, double duration, Json phases,
                 Json extra = Json::object()) const {
        Json j = Json::object({{"format", "factoria.playsession/1"},
                               {"source", "auto"},
                               {"durationSec", duration},
                               {"ended", ended},
                               {"endedWhy", "because"},
                               {"perf", Json::object({{"p95Ms", 4.0}, {"maxMs", 9.0}})},
                               {"marks", Json::array()},
                               {"scriptErrors", Json::array()},
                               {"phases", phases}});
        for (auto it = extra.begin(); it != extra.end(); ++it) j[it.key()] = it.value();
        write(".factoria/sessions/" + name + "/session.json", j.dump());
    }
    // Like play.auto's: the first phase is the scene at time 0 (kind "scene"), the others are game.phase marks.
    static Json phases(std::initializer_list<std::pair<const char*, double>> list) {
        Json a = Json::array({Json::object({{"name", "scenes/main.scene.json"}, {"kind", "scene"}, {"time", 0.0}})});
        for (const auto& p : list) a.push_back(Json::object({{"name", p.first}, {"kind", "mark"}, {"time", p.second}}));
        return a;
    }
    CommandResult review(Json args = Json::object()) { return reg.call("design.review", args); }
};

bool has_rule(const Json& result, const std::string& id) {
    for (const Json& f : result["findings"])
        if (f["rule"] == id) return true;
    return false;
}

}  // namespace

TEST_CASE("design.review: every rule names a section that exists in docs/GAME_DESIGN.md") {
    auto doc = read_doc("game-design");
    REQUIRE(doc.ok());
    std::set<std::string> ids;
    for (const design_review::Rule& r : design_review::rules()) {
        CAPTURE(r.id);
        CHECK(ids.insert(r.id).second);
        CHECK(doc.value().find(std::string("\n## ") + r.section + "\n") != std::string::npos);
        CHECK(std::string(r.fix).size() > 20);
    }
}

TEST_CASE("design.review: no sessions says to run play.auto first") {
    Review p;
    auto r = p.review();
    CHECK_FALSE(r.ok);
    CHECK(r.error.value("code", std::string()) == "not_found");
    CHECK(r.error.value("hint", std::string()).find("play.auto") != std::string::npos);
}

TEST_CASE("design.review: a clean session has no findings") {
    Review p;
    p.session("20260101-100000-auto", "won", 50, Review::phases({{"level 1", 12}, {"victory", 40}}));
    auto r = p.review();
    REQUIRE(r.ok);
    CHECK(r.result["verdict"] == "ok");
    CHECK(r.result["findings"].empty());
    CHECK(r.result["graded"] == 1);
}

TEST_CASE("design.review: a stuck session and a broken one are errors with the evidence and the doc section") {
    Review p;
    p.session(
        "20260101-100000-auto", "stuck", 20, Review::phases({{"b", 5}}),
        Json::object(
            {{"scriptErrors", Json::array({"TypeError: x"})},
             {"marks", Json::array({Json::object({{"n", 1}, {"kind", "fall"}, {"time", 4.0}, {"note", "fell"}})})}}));
    auto r = p.review();
    REQUIRE(r.ok);
    CHECK(r.result["verdict"] == "errors");
    CHECK(has_rule(r.result, "D02"));
    CHECK(has_rule(r.result, "D03"));
    CHECK(has_rule(r.result, "D04"));
    CHECK(r.result["findings"][0]["severity"] == "error");  // errors first
    CHECK(r.result["findings"][0]["evidence"]["endedWhy"] == "because");
    CHECK(r.result["findings"][0]["doc"].get<std::string>().find("docs/GAME_DESIGN.md") == 0);
    p.session("20260101-110000-auto", "broken", 20, Review::phases({{"b", 5}}));
    CHECK(has_rule(p.review().result, "D01"));
}

TEST_CASE("design.review: a slow first stage and a lopsided phase") {
    Review p;
    p.session("20260101-100000-auto", "won", 200, Review::phases({{"first goal", 45}, {"b", 55}, {"c", 65}}));
    auto r = p.review();
    REQUIRE(r.ok);
    CHECK(has_rule(r.result, "D05"));
    CHECK(has_rule(r.result, "D07"));  // the last stage lasts 135 s against a median of 10
    for (const Json& f : r.result["findings"])
        if (f["rule"] == "D05") {
            CHECK(f["phase"] == 2);
            CHECK(f["evidence"]["atSec"] == 45.0);
        }
}

TEST_CASE("design.review: a set that is always won is too easy, one that is never won is too hard, two sessions grade "
          "neither") {
    Review p;
    const Json ph = Review::phases({{"b", 10}});
    p.session("20260101-100000-auto", "won", 30, ph);
    p.session("20260101-100001-auto", "won", 30, ph);
    CHECK_FALSE(has_rule(p.review(Json::object({{"last", 2}})).result, "D10"));
    p.session("20260101-100002-auto", "won", 30, ph);
    auto easy = p.review(Json::object({{"last", 3}}));
    REQUIRE(easy.ok);
    CHECK(has_rule(easy.result, "D10"));
    CHECK(easy.result["findings"][0]["sessions"].size() == 3);
    CHECK(easy.result["verdict"] == "ok");

    Review q;
    for (const char* n : {"20260101-100000-auto", "20260101-100001-auto", "20260101-100002-auto"})
        q.session(n, "timeout", 30, ph);
    auto hard = q.review(Json::object({{"last", 3}}));
    CHECK(has_rule(hard.result, "D11"));
    CHECK(hard.result["verdict"] == "warnings");
}

TEST_CASE("design.review: slow frames, an editor session and bad arguments") {
    Review p;
    p.session("20260101-100000-auto", "won", 30, Review::phases({{"b", 10}}),
              Json::object({{"perf", Json::object({{"p95Ms", 40.0}, {"maxMs", 300.0}})}}));
    p.write(".factoria/sessions/20260101-090000/session.json", R"({"scene":"a","durationSec":5})");
    auto r = p.review(Json::object({{"sessions", Json::array({"20260101-100000-auto", "20260101-090000"})}}));
    REQUIRE(r.ok);
    CHECK(has_rule(r.result, "D08"));
    CHECK(has_rule(r.result, "D09"));
    CHECK(has_rule(r.result, "D12"));
    auto both = p.review(Json::object({{"session", "20260101-100000-auto"}, {"last", 2}}));
    CHECK_FALSE(both.ok);
    CHECK(both.error.value("message", std::string()).find("/session") == 0);
    auto missing = p.review(Json::object({{"session", "20260101-10000"}}));
    CHECK_FALSE(missing.ok);
    CHECK(missing.error.value("message", std::string()).find("20260101-100000-auto") != std::string::npos);
    CHECK_FALSE(p.review(Json::object({{"last", 0}})).ok);
}

TEST_CASE("design.review: a long run with no stage marks is a note (D06), a short one is not") {
    Review p;
    p.session("20260101-100000-auto", "timeout", 90, Review::phases({}));
    auto r = p.review();
    REQUIRE(r.ok);
    CHECK(has_rule(r.result, "D06"));
    CHECK(r.result["verdict"] == "ok");  // a note does not change the verdict
    p.session("20260101-100001-auto", "timeout", 30, Review::phases({}));
    CHECK_FALSE(has_rule(p.review(Json::object({{"session", "20260101-100001-auto"}})).result, "D06"));
}

TEST_CASE("design.review: the scene phase at time 0 does not count as a stage for the pacing") {
    Review p;
    // zero-length phases (the scene phase and marks at t=0) must not drag the median to 0: stages of 35 s and 100 s are in
    // proportion (100 < 4 x 35), which a median of 0 would flag
    p.session("20260101-100000-auto", "won", 170,
              Review::phases({{"s1", 0}, {"s2", 0}, {"s3", 0}, {"a", 35}, {"c", 70}}));
    CHECK_FALSE(has_rule(p.review().result, "D07"));
}

TEST_CASE("design.review: a session with no perf and no phases is graded without error") {
    Review p;
    p.write(".factoria/sessions/20260101-100000-auto/session.json",
            R"({"source":"auto","ended":"won","durationSec":10})");
    auto r = p.review();
    REQUIRE(r.ok);
    CHECK(r.result["verdict"] == "ok");
}

TEST_CASE("design.review: an unreadable or non-object session.json is a teaching error naming the session") {
    Review p;
    p.write(".factoria/sessions/20260101-100000-auto/session.json", "{ not json");
    auto a = p.review();
    CHECK_FALSE(a.ok);
    CHECK(a.error.value("message", std::string()).find("20260101-100000-auto") != std::string::npos);
    p.write(".factoria/sessions/20260101-100001-auto/session.json", "[1,2]");
    auto b = p.review();
    CHECK_FALSE(b.ok);
    CHECK(b.error.value("message", std::string()).find("not a JSON object") != std::string::npos);
}

TEST_CASE("design.review: too easy still fires when a run also carries a note, and too hard ignores aborted runs") {
    Review p;
    // no game.phase marks and 90 s: each run carries the info finding D06
    for (const char* n : {"20260101-100000-auto", "20260101-100001-auto", "20260101-100002-auto"})
        p.session(n, "won", 90, Review::phases({}));
    auto easy = p.review(Json::object({{"last", 3}}));
    REQUIRE(easy.ok);
    CHECK(has_rule(easy.result, "D10"));

    Review q;
    const Json ph = Review::phases({{"b", 10}});
    q.session("20260101-100000-auto", "timeout", 30, ph);
    q.session("20260101-100001-auto", "lost", 30, ph);
    q.session("20260101-100002-auto", "aborted", 30, ph);
    q.session("20260101-100003-auto", "quit", 30, ph);
    CHECK_FALSE(has_rule(q.review(Json::object({{"last", 4}})).result, "D11"));  // only 2 lost or timed out
    q.session("20260101-100004-auto", "lost", 30, ph);
    auto hard = q.review(Json::object({{"last", 5}}));
    REQUIRE(hard.ok);
    CHECK(has_rule(hard.result, "D11"));
    CHECK(hard.result["findings"][0]["sessions"].size() == 3);
}
