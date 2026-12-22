// review.build_to: the loop of review.fix_step steps under a budget. A scripted provider plays the critic, the artist and the judge;
// review.compare is a fake that "captures" a grey picture whose brightness is the number in scenes/state.txt, so the artist's edit
// changes the picture. Not tested here: how a real model words a fix or judges two pictures, and the real review.compare.
#include <doctest.h>

#include <cmath>
#include <functional>

#include "fa/ai/asset_cost.h"
#include "fa/ai/commands.h"
#include "fa/core/command.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/tooling/checkpoint.h"
#include "test_common.h"

using namespace fa;
using namespace fa::ai;
using namespace fa::ai::test;

namespace {

namespace stdfs = std::filesystem;

void write_grey(const stdfs::path& p, int level) {
    Image img;
    img.width = 8;
    img.height = 8;
    img.rgba.assign(std::size_t(8) * 8 * 4, 255);
    for (std::size_t i = 0; i < img.rgba.size(); i += 4)
        img.rgba[i] = img.rgba[i + 1] = img.rgba[i + 2] = std::uint8_t(level);
    const auto png = encode_png(img);
    stdfs::create_directories(p.parent_path());
    std::ofstream(p, std::ios::binary).write(reinterpret_cast<const char*>(png.data()), std::streamsize(png.size()));
}

std::string slurp(const stdfs::path& p) {
    std::ifstream f(p, std::ios::binary);
    std::stringstream ss;
    ss << f.rdbuf();
    return ss.str();
}

bool is_vision_judge(const ChatRequest& req) { return req.system.find("you judge two pictures") != std::string::npos; }

int grey_level_of(const std::string& base64) {
    const std::vector<unsigned char> bytes = base64_decode(base64);
    auto img = decode_image(bytes.data(), bytes.size());
    return img.ok() ? int(img->rgba[0]) : -1;
}

// Answers the blind A/B by what the pictures are: the "after" picture is the one whose grey level is the last review.compare capture, the
// "before" one the capture before it. mode "after"/"before" picks that picture whichever place it is shown in, "garbage" answers with prose.
class JudgeProvider : public FakeProvider {
public:
    Result<ChatResponse> chat(const ChatRequest& req, const ChatHooks& hooks, const CancelFlag* cancel) override {
        if (!is_vision_judge(req)) return FakeProvider::chat(req, hooks, cancel);
        requests.push_back(req);
        ++judgeCalls;
        const auto& images = req.messages[0].images;
        REQUIRE(images.size() == 3);
        REQUIRE(levels != nullptr);
        REQUIRE(levels->size() >= 2);
        const int afterLevel = levels->back(), beforeLevel = (*levels)[levels->size() - 2];
        std::string answer;
        if (garbageFrom > 0 && judgeCalls >= garbageFrom) {
            answer = "Both look lovely to me, I could not choose.";
        } else {
            std::string m = beforeFrom > 0 && judgeCalls >= beforeFrom ? "before" : mode;
            if (!pattern
                     .empty()) {  // the step (two judge calls each) that this call belongs to: K keeps it, U does not
                const std::size_t step = std::size_t(judgeCalls - 1) / 2;
                m = pattern[std::min(step, pattern.size() - 1)] == 'K' ? "after" : "before";
            }
            const int want = m == "after" ? afterLevel : beforeLevel;
            answer = std::string(R"({"closer":)") + (grey_level_of(images[1].base64) == want ? "1" : "2") +
                     R"(,"dimension":"value","why":"a judgement"})";
        }
        return text_response("```json\n" + answer + "\n```");
    }
    std::string mode = "after";
    std::string pattern;  // one letter per step: K = the judge keeps it, U = it does not; empty = `mode`
    int garbageFrom = 0;  // the judge call (1-based) from which the answers are prose; 0 = never
    int beforeFrom = 0;   // the judge call (1-based) from which the judge picks the old picture; 0 = never
    const std::vector<int>* levels = nullptr;
    int judgeCalls = 0;
};

struct Fixture {
    TempDir dir;
    CommandRegistry registry = make_registry();
    std::shared_ptr<JudgeProvider> provider = std::make_shared<JudgeProvider>();
    AiConfig cfg = default_config();
    CancelFlag cancel{false};
    int sheets = 0;
    int edits = 0;
    int cancelOnEdit = 0;  // the edit (1-based) that sets the cancel flag; 0 = none
    int breakOnEdit =
        0;              // the edit (1-based) after which the step's checkpoint is gone, so its restore fails; 0 = none
    bool flat = false;  // every difference measured at 0
    std::vector<int> compareLevels;

    int state() const { return std::stoi(slurp(dir.path / "scenes/state.txt")); }
    void set_state(int v) {
        stdfs::create_directories(dir.path / "scenes");
        // trailing spaces make consecutive states differ in size, so a checkpoint cannot take two of them for one file
        std::ofstream(dir.path / "scenes/state.txt") << v << std::string(std::size_t(v / 10 % 9), ' ');
    }

    Fixture() {
        for (auto& entry : cfg.providers)
            entry.second.pricing = Pricing{1.0, 5.0, 0, 0, true};  // $1 per million input tokens
        cfg.limits.askAboveUsd = 1000;                             // the tests that ask lower it
        set_state(60);
        write_grey(dir.path / "references/ref.png", 220);
        std::ofstream(dir.path / "assets.json")
            << R"({"style":{"references":[{"path":"references/ref.png","authority":["look","palette"],"note":"dusk market"}]}})";
        provider->levels = &compareLevels;
        CommandInfo compare;
        compare.name = "review.compare";
        compare.category = "review";
        compare.summary = "fake";
        compare.inputSchema =
            Json::parse(R"({"type":"object","properties":{"reference":{},"scene":{},"at":{},"size":{}}})");
        registry.add(compare, [this](const Json&) {
            const std::string id = "sheet-" + std::to_string(++sheets);
            const std::string rel = ".factoria/review/" + id;
            write_grey(dir.path / rel / "pair-01-game.png", state());
            write_grey(dir.path / rel / "pair-01-reference.png", 220);
            compareLevels.push_back(state());
            auto row = [](const char* dimension, double severity, const char* summary) {
                return Json::object({{"dimension", dimension},
                                     {"measured", true},
                                     {"game", 0.1},
                                     {"reference", 0.2},
                                     {"severity", severity},
                                     {"summary", summary},
                                     {"fix", "change it"},
                                     {"details", Json::object()}});
            };
            const double gap = flat ? 0.0 : std::abs(220.0 - state()) / 255.0;
            return Json::object(
                {{"id", id},
                 {"reference",
                  Json::object({{"path", "references/ref.png"}, {"kind", "image"}, {"authority", "look"}})},
                 {"pairs", Json::array({Json::object({{"at", 0},
                                                      {"game", rel + "/pair-01-game.png"},
                                                      {"reference", rel + "/pair-01-reference.png"},
                                                      {"differences", Json::array()}})})},
                 {"differences",
                  Json::array({row("value", gap, "the game is darker than the reference"),
                               row("palette", flat ? 0.0 : 0.1, "a little cooler"),
                               row("saturation", flat ? 0.0 : 0.05, "a little flat"),
                               Json::object(
                                   {{"dimension", "uiScale"},
                                    {"measured", false},
                                    {"game", 0.0},
                                    {"reference", 0.0},
                                    {"severity", 0.0},
                                    {"summary", "not measured"},
                                    {"fix", ""},
                                    {"details", Json::object({{"reason", "a picture has no widgets to measure"}})}})})},
                 {"complete", true},
                 {"warnings", Json::array()}});
        });
        CommandInfo edit;
        edit.name = "scene.set_color";
        edit.category = "scene";
        edit.summary = "fake edit";
        edit.readOnly = false;
        edit.inputSchema = Json::parse(R"({"type":"object","properties":{"level":{"type":"integer"}}})");
        registry.add(edit, [this](const Json& args) {
            set_state(int(args.value("level", 0)));
            if (++edits == cancelOnEdit) cancel.store(true);
            if (edits == breakOnEdit) {
                const auto list = checkpoint_list(dir.str());  // newest first: the checkpoint this step made
                REQUIRE_FALSE(list.empty());
                stdfs::remove(dir.path / ".factoria/checkpoints" / (list.front().id + ".json"));
            }
            return Json::object({{"ok", true}});
        });
        AiCommandOptions opt;
        opt.loadConfig = [this] { return Result<AiConfig>(cfg); };
        opt.projectDir = [this] { return dir.str(); };
        opt.cancel = &cancel;
        opt.providerFactory = [this](const ProviderConfig&) -> Result<std::shared_ptr<ChatProvider>> {
            return std::static_pointer_cast<ChatProvider>(provider);
        };
        register_ai_commands(registry, opt);
    }

    // The scripted turns of one step per level: the critic's fix, the artist (an edit, then its report). The judge answers on its own.
    void script_steps(const std::vector<int>& levels, double artistInputTokens = 100) {
        provider->script.clear();
        int n = 0;
        for (int level : levels) {
            provider->script.push_back(text_response("```json\n{\"instruction\":\"scenes/state.txt: set the level to " +
                                                     std::to_string(level) + "\"}\n```"));
            auto edit = tool_response(
                {ToolCall{"t" + std::to_string(++n), "scene_set_color", Json::object({{"level", level}}), ""}});
            edit.usage.inputTokens = std::uint64_t(artistInputTokens);
            provider->script.push_back(edit);
            provider->script.push_back(text_response("I set the level."));
        }
    }

    CommandResult build(Json args) {
        args["reference"] = "look";
        return registry.call("review.build_to", args);
    }
};

}  // namespace

TEST_CASE("review.build_to: it stops at maxSteps, every kept step lowers the total and the run leaves its evidence") {
    Fixture f;
    f.script_steps({100, 140, 180});
    std::vector<std::string> progress;
    CommandProgressScope scope([&](std::string_view m) {
        progress.emplace_back(m);
        return true;
    });
    const auto r = f.build(Json::object({{"maxSteps", 2}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["stoppedBecause"] == "max_steps");
    REQUIRE(r.result["steps"].size() == 2);
    CHECK(f.state() == 140);
    const Json& first = r.result["steps"][0];
    CHECK(first["i"] == 1);
    CHECK(first["kept"] == true);
    CHECK(first["dimension"] == "value");
    CHECK(first["totalAfter"].get<double>() < first["totalBefore"].get<double>());
    CHECK(first["totalBefore"].get<double>() == doctest::Approx(0.7775).epsilon(0.001));  // 160/255 + 0.1 + 0.05
    CHECK(r.result["steps"][1]["totalBefore"] == first["totalAfter"]);
    CHECK(r.result["steps"][1]["totalAfter"].get<double>() < first["totalAfter"].get<double>());
    CHECK(r.result["totalCostUsd"].get<double>() > 0);
    CHECK(r.result["final"]["total"] == r.result["steps"][1]["totalAfter"]);
    CHECK(r.result["start"]["total"] == first["totalBefore"]);
    // the evidence
    const std::string dir = r.result["dir"].get<std::string>();
    CHECK(dir.rfind(".factoria/review/build-", 0) == 0);
    CHECK(stdfs::exists(f.dir.path / dir / "sheet.png"));
    CHECK(r.result["sheet"] == dir + "/sheet.png");
    const Json saved = Json::parse(slurp(f.dir.path / dir / "build.json"));
    CHECK(saved["stoppedBecause"] == "max_steps");
    CHECK(r.result["$image"]["path"].get<std::string>().find("sheet.png") != std::string::npos);
    // progress, once per step
    int stepLines = 0;
    for (const std::string& m : progress)
        if (m.find("review.build_to: step") != std::string::npos) ++stepLines;
    CHECK(stepLines == 2);
    // the start checkpoint puts the project back as it was before the run
    const std::string start = r.result["startCheckpoint"].get<std::string>();
    REQUIRE(checkpoint_restore(f.dir.str(), start).ok());
    CHECK(f.state() == 60);
}

TEST_CASE("review.build_to: kept steps that do not lower the total twice in a row are a plateau") {
    Fixture f;
    f.script_steps(
        {50, 40, 30});  // darker each time: the judge keeps them (it only answers "the new one"), the total rises
    const auto r = f.build(Json::object({{"maxSteps", 6}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["stoppedBecause"] == "plateau");
    REQUIRE(r.result["steps"].size() == 2);
    CHECK(r.result["steps"][0]["kept"] == true);
    CHECK(r.result["steps"][1]["kept"] == true);
    CHECK(r.result["steps"][1]["totalAfter"].get<double>() > r.result["steps"][0]["totalBefore"].get<double>());
    CHECK(f.state() == 40);
}

TEST_CASE("review.build_to: three steps in a row that are not kept are a plateau, each one on a different difference") {
    Fixture f;
    f.provider->mode = "before";  // the judge never likes the change
    f.script_steps({100, 140, 180, 200});
    const auto r = f.build(Json::object({{"maxSteps", 6}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["stoppedBecause"] == "plateau");
    REQUIRE(r.result["steps"].size() == 3);
    CHECK(r.result["steps"][0]["dimension"] == "value");
    CHECK(r.result["steps"][1]["dimension"] == "palette");  // the next measured one, not the same again
    CHECK(r.result["steps"][2]["dimension"] == "saturation");
    for (const Json& s : r.result["steps"]) {
        CHECK(s["kept"] == false);
        CHECK(s["totalAfter"] == s["totalBefore"]);  // the project is as it was
    }
    CHECK(r.result["keptSteps"] == 0);
    CHECK(f.state() == 60);
}

TEST_CASE("review.build_to: the budget stops the run, and the step that did not fit leaves the last kept state") {
    Fixture f;
    f.script_steps({100, 140, 180}, 1'000'000);  // the artist's first call costs $1
    const auto r = f.build(Json::object({{"maxSteps", 5}, {"maxCostUsd", 1.5}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["stoppedBecause"] == "budget");
    REQUIRE(r.result["steps"].size() == 2);
    CHECK(r.result["steps"][0]["kept"] == true);
    CHECK(r.result["steps"][1]["kept"] == false);
    CHECK(r.result["steps"][1]["outcome"] == "budget");
    CHECK(f.state() == 100);  // the second step was restored
    CHECK(r.result["maxCostUsd"] == 1.5);
    CHECK(r.result["totalCostUsd"].get<double>() >
          1.5);  // what the artist spent is counted even though its step failed
}

TEST_CASE("review.build_to: an artist that runs out of turns is a step that was not kept, not a budget stop") {
    Fixture f;
    f.script_steps({100});
    const auto r = f.build(Json::object({{"maxSteps", 1}, {"maxTurns", 1}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["stoppedBecause"] == "max_steps");
    REQUIRE(r.result["steps"].size() == 1);
    CHECK(r.result["steps"][0]["outcome"] == "budget");
    CHECK(r.result["steps"][0]["kept"] == false);
    CHECK(f.state() == 60);
}

TEST_CASE("review.build_to: above askAboveUsd it asks first and does nothing; approved:true runs it") {
    Fixture f;
    f.cfg.limits.askAboveUsd = 0.05;
    f.script_steps({100});
    auto r = f.build(Json::object({{"maxSteps", 1}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(is_needs_approval(r.result));
    CHECK(r.result["needsApproval"] == true);
    CHECK(r.result["message"].get<std::string>().find("limits.askAboveUsd") != std::string::npos);
    CHECK(r.result["plan"]["command"] == "review.build_to");
    CHECK(r.result["plan"]["count"] == 1);
    CHECK(r.result["plan"]["estimatedCostUsd"].get<double>() > 0.05);
    CHECK(r.result["next"].get<std::string>().find("approved:true") != std::string::npos);
    CHECK(f.provider->requests.empty());  // no model was asked
    CHECK(f.sheets == 0);                 // nothing was captured
    CHECK(f.state() == 60);
    CHECK(checkpoint_list(f.dir.str()).empty());  // not even the start checkpoint

    r = f.build(Json::object({{"maxSteps", 1}, {"approved", true}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK_FALSE(is_needs_approval(r.result));
    CHECK(r.result["steps"].size() == 1);
    CHECK(f.state() == 100);
}

TEST_CASE(
    "review.build_to: with an approver the person answers; the approved argument is ignored and a no changes nothing") {
    Fixture f;
    f.cfg.limits.askAboveUsd = 0.05;
    f.script_steps({100});
    AssetDecision answer = AssetDecision::Cancel;
    int asked = 0;
    ScopedAssetApprover approver([&](const AssetApprovalRequest& req) {
        ++asked;
        CHECK(req.plan["command"] == "review.build_to");
        return answer;
    });
    auto r = f.build(Json::object({{"maxSteps", 1}, {"approved", true}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "spend_declined");
    CHECK(asked == 1);
    CHECK(f.provider->requests.empty());
    CHECK(f.state() == 60);
    answer = AssetDecision::Approve;
    r = f.build(Json::object({{"maxSteps", 1}, {"approved", true}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(asked == 2);
    CHECK(r.result["steps"].size() == 1);
    bool ignored = false;
    for (const Json& w : r.result["warnings"])
        if (w.get<std::string>().find("approved argument was ignored") != std::string::npos) ignored = true;
    CHECK(ignored);
}

TEST_CASE("review.build_to: an estimate above limits.maxCostUsd is an error that names the argument to change") {
    Fixture f;
    f.cfg.limits.maxCostUsd = 0.5;
    f.script_steps({100});
    auto r = f.build(Json::object({{"maxSteps", 6}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/maxSteps") != std::string::npos);
    CHECK(r.error["message"].get<std::string>().find("limits.maxCostUsd") != std::string::npos);
    r = f.build(Json::object({{"maxSteps", 1}, {"maxCostUsd", 5}}));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/maxCostUsd") != std::string::npos);
    CHECK(f.provider->requests.empty());
    CHECK(checkpoint_list(f.dir.str()).empty());
    // a budget under the limit is the way out
    r = f.build(Json::object({{"maxSteps", 6}, {"maxCostUsd", 0.4}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["steps"].size() == 1);
}

TEST_CASE("review.build_to: maxSteps above what the checkpoint limit allows is refused with a pointer") {
    Fixture f;
    auto r = f.build(Json::object({{"maxSteps", 15}}));
    REQUIRE_FALSE(r.ok);
    INFO(r.error.dump());
    CHECK(r.error.dump().find("maxSteps") != std::string::npos);
    CHECK(f.provider->requests.empty());
}

TEST_CASE("review.build_to: a cancel during a step leaves the project as the last kept step") {
    Fixture f;
    f.script_steps({100, 140, 180}, 1'000'000);  // each artist call costs $1
    f.cancelOnEdit = 2;                          // the artist of step 2 makes its edit, then the user stops the run
    const auto r = f.build(Json::object({{"maxSteps", 4}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["stoppedBecause"] == "cancelled");
    REQUIRE(r.result["steps"].size() == 1);
    CHECK(r.result["steps"][0]["kept"] == true);
    CHECK(f.state() == 100);  // step 2's edit was put back
    CHECK(r.result["final"]["picture"] == r.result["steps"][0]["picture"]);
    CHECK(r.result["startCheckpoint"].is_string());
    // what the cancelled step spent is counted too: the kept step's dollar and the cancelled artist's
    CHECK(r.result["totalCostUsd"].get<double>() >= 1.99);
}

TEST_CASE("review.build_to: a step that fails after kept ones ends the run with its error; the first step's error is "
          "the command's") {
    {
        Fixture f;
        f.script_steps({100, 140}, 1'000'000);
        f.provider->garbageFrom = 3;  // the judge of step 2 answers prose
        const auto r = f.build(Json::object({{"maxSteps", 4}}));
        INFO(r.error.dump());
        REQUIRE(r.ok);
        CHECK(r.result["stoppedBecause"] == "step_failed");
        CHECK(r.result["error"]["code"] == "judge_failed");
        CHECK(r.result["steps"].size() == 1);
        CHECK(f.state() == 100);
        CHECK(r.result["totalCostUsd"].get<double>() >= 1.99);  // the failed step's artist counts
    }
    {
        Fixture f;
        f.script_steps({100}, 1'000'000);
        f.provider->garbageFrom = 1;
        const auto r = f.build(Json::object({{"maxSteps", 4}}));
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "judge_failed");
        CHECK(r.error["hint"].get<std::string>().find("The project was not changed") != std::string::npos);
        CHECK(f.state() == 60);
        CHECK(r.error["data"]["costUsd"].get<double>() >= 0.99);
        CHECK(r.error["data"]["startCheckpoint"].is_string());
    }
}

TEST_CASE("review.build_to: with nothing measurable left it stops without spending") {
    Fixture f;
    f.flat = true;
    const auto r = f.build(Json::object({{"maxSteps", 3}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["stoppedBecause"] == "nothing_to_fix");
    CHECK(r.result["steps"].empty());
    CHECK(f.provider->requests.empty());
    CHECK(r.result["totalCostUsd"] == 0.0);
}

TEST_CASE("review.build_to: the longest run keeps its own start checkpoint") {
    Fixture f;
    std::vector<int> levels;
    for (int level = 70; level <= 200; level += 10) levels.push_back(level);  // 14 steps, each closer to the reference
    REQUIRE(levels.size() == 14);
    f.script_steps(levels);
    const auto r = f.build(Json::object({{"maxSteps", 14}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["steps"].size() == 14);
    CHECK(f.state() == 200);
    const std::string start = r.result["startCheckpoint"].get<std::string>();
    bool found = false;
    for (const CheckpointInfo& c : checkpoint_list(f.dir.str()))
        if (c.id == start) found = true;
    CHECK(found);
}

TEST_CASE("review.build_to: a run with many steps that are not kept passes the checkpoint limit and still restores its "
          "start") {
    Fixture f;
    for (int i = 0; i < 10; ++i) {  // the project already holds 10 checkpoints: the run's own push the oldest ones out
        f.set_state(61 + i);
        REQUIRE(checkpoint_create(f.dir.str(), "earlier " + std::to_string(i)).ok());
    }
    f.set_state(60);
    f.provider->pattern = "UUKUUKUUKUUKUU";  // never 3 not kept in a row, kept ones always lower the total: no plateau
    f.script_steps({90, 90, 100, 90, 90, 140, 90, 90, 180, 90, 90, 200, 90, 90});
    const auto r = f.build(Json::object({{"maxSteps", 14}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(r.result["stoppedBecause"] == "max_steps");
    REQUIRE(r.result["steps"].size() == 14);
    CHECK(r.result["keptSteps"] == 4);
    CHECK(f.state() == 200);
    // 10 earlier + the start + 4 kept (1 each) + 10 not kept (the step's and the safety checkpoint: 2 each) = 35, the newest 30 stay
    const std::vector<CheckpointInfo> list = checkpoint_list(f.dir.str());
    CHECK(int(list.size()) == kCheckpointLimit);
    const std::string start = r.result["startCheckpoint"].get<std::string>();
    bool found = false;
    for (const CheckpointInfo& c : list) found = found || c.id == start;
    REQUIRE(found);
    REQUIRE(checkpoint_restore(f.dir.str(), start).ok());
    CHECK(f.state() == 60);
}

TEST_CASE("ask_to_spend: below askAboveUsd it goes, an unknown price always asks, and the answer has the asset shape") {
    Limits limits;
    limits.askAboveUsd = 0.5;
    SpendCall call;
    call.command = "x.y";
    call.what = "a run";
    call.usd = 0.4;
    CHECK(ask_to_spend(limits, call, false).go);
    call.usd = std::nullopt;
    const SpendDecision unknown = ask_to_spend(limits, call, false);
    CHECK_FALSE(unknown.go);
    CHECK(unknown.needsApproval["needsApproval"] == true);
    CHECK(unknown.needsApproval["plan"]["estimatedCostUsd"].is_null());
    CHECK(ask_to_spend(limits, call, true).go);  // without an approver the argument is the yes
}

TEST_CASE("review.build_to: a price that is not known always asks, whatever maxCostUsd says") {
    Fixture f;
    // Only a provider with no price table of its own leaves a price unknown: a Claude one counts at its highest.
    for (auto& entry : f.cfg.providers) {
        entry.second.pricing = Pricing{};
        entry.second.kind = ProviderKind::OpenAICompatible;
    }
    for (auto& role : f.cfg.roles) role.second.model = "unpriced-model";
    f.script_steps({100});
    auto r = f.build(Json::object({{"maxSteps", 3}, {"maxCostUsd", 0.01}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK(is_needs_approval(r.result));
    CHECK(r.result["plan"]["estimatedCostUsd"].is_null());
    CHECK(r.result["plan"]["basis"].get<std::string>().find("not known") != std::string::npos);
    CHECK(f.provider->requests.empty());
    CHECK(f.state() == 60);
    CHECK(checkpoint_list(f.dir.str()).empty());
    r = f.build(Json::object({{"maxSteps", 1}, {"maxCostUsd", 0.01}, {"approved", true}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    CHECK_FALSE(is_needs_approval(r.result));
    CHECK(r.result["estimate"]["usd"].is_null());
    CHECK(r.result["steps"].size() == 1);
}

TEST_CASE("review.build_to: a second run asked while the first waits for the user's answer is busy, not asked") {
    Fixture f;
    f.cfg.limits.askAboveUsd = 0.05;
    f.script_steps({100});
    int asked = 0;
    std::string nested;
    ScopedAssetApprover approver([&](const AssetApprovalRequest&) {
        ++asked;
        const auto inner = f.build(Json::object({{"maxSteps", 1}}));
        nested = inner.ok ? "ok" : inner.error["code"].get<std::string>();
        return AssetDecision::Cancel;
    });
    const auto r = f.build(Json::object({{"maxSteps", 1}}));
    REQUIRE_FALSE(r.ok);
    CHECK(asked == 1);  // the nested call was refused before it asked anything
    CHECK(nested == "busy");
}

TEST_CASE(
    "review.build_to: a restore that fails says the project holds the artist's edit, in the first step and later") {
    {
        Fixture f;
        f.provider->mode = "before";  // not kept, so the step restores
        f.script_steps({100}, 1'000'000);
        f.breakOnEdit = 1;
        const auto r = f.build(Json::object({{"maxSteps", 3}}));
        REQUIRE_FALSE(r.ok);
        INFO(r.error.dump());
        CHECK(r.error["code"] == "restore_failed");
        const std::string hint = r.error["hint"].get<std::string>();
        CHECK(hint.find("may still hold the artist's edit") != std::string::npos);
        CHECK(hint.find("The project was not changed") == std::string::npos);
        CHECK(r.error["data"]["costUsd"].get<double>() >= 0.99);
        CHECK(r.error["data"]["startCheckpoint"].is_string());
        CHECK(f.state() == 100);  // the edit is still there
    }
    {
        Fixture f;
        f.provider->beforeFrom = 3;  // step 1 is kept, step 2 is not and its restore fails
        f.script_steps({100, 140}, 1'000'000);
        f.breakOnEdit = 2;
        const auto r = f.build(Json::object({{"maxSteps", 4}}));
        INFO(r.error.dump());
        REQUIRE(r.ok);
        CHECK(r.result["stoppedBecause"] == "step_failed");
        CHECK(r.result["error"]["code"] == "restore_failed");
        CHECK(r.result["steps"].size() == 1);
        CHECK(f.state() == 140);
        CHECK(r.result["totalCostUsd"].get<double>() >= 1.99);
        const std::string next = r.result["nextSteps"][0].get<std::string>();
        CHECK(next.find("restore failed too") != std::string::npos);
        CHECK(next.find("is the last kept step left it") == std::string::npos);
        bool warned = false;
        for (const Json& w : r.result["warnings"])
            if (w.get<std::string>().find("is NOT the state after the last kept step") != std::string::npos)
                warned = true;
        CHECK(warned);
    }
}
