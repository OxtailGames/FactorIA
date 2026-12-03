// Scores with a proof, end to end (docs/platform/PLATFORM_VALIDATOR.md, "Scores"): a small deterministic game plays in an engine, its
// platform.leaderboards.submit with {proof: "replay"} sends the run's input recording to a validator (in process, no socket), and the
// validator replays it in a child process that is the real `factoria run --headless` (ctest gives it in FA_FACTORIA_EXE). Accepted: the
// recording of the run. Refused: the same request with an edited score, and the same recording on another build.
#include <doctest.h>

#include <atomic>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <mutex>
#include <thread>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/platform/http.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/validator_client.h"
#include "fa/services/network.h"
#include "fa/tooling/crypto_sign.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/validator.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kSeedHex = "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60";
constexpr const char* kPublicHex = "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a";
constexpr const char* kGame = "com.example.scoreproof";

// The validator as an HttpClient: the engine's POST goes to ValidatorApp::handle on a thread of its own (the replay takes a while and the
// game keeps stepping), and the answer comes back as the response. Keeps every request body.
class InProcessValidator final : public HttpClient {
public:
    explicit InProcessValidator(ValidatorApp& app) : app_(app) {}
    ~InProcessValidator() override {
        for (auto& t : threads_) t.join();
    }
    std::string name() const override { return "in-process-validator"; }
    bool available() const override { return true; }
    void send(HttpRequest request, HttpDone done) override {
        {
            std::lock_guard<std::mutex> lock(mutex_);
            bodies_.push_back(request.body);
        }
        std::lock_guard<std::mutex> lock(mutex_);
        threads_.emplace_back([this, request = std::move(request), done = std::move(done)]() mutable {
            const std::size_t schemeEnd = request.url.find("://");
            const std::size_t pathAt = request.url.find('/', schemeEnd + 3);
            const std::string path = pathAt == std::string::npos ? "/" : request.url.substr(pathAt);
            const ValidatorResponse r = app_.handle(request.method, path, request.body, "127.0.0.1", 0);
            HttpResponse out;
            out.ok = true;
            out.status = r.status;
            out.body = r.body;
            done(std::move(out));
        });
    }
    std::vector<std::string> bodies() {
        std::lock_guard<std::mutex> lock(mutex_);
        return bodies_;
    }

private:
    ValidatorApp& app_;
    std::mutex mutex_;
    std::vector<std::thread> threads_;
    std::vector<std::string> bodies_;
};

// Score = how many fixed steps Space was held, times `perStep`; submitted once, at the 30th step.
std::string game_script(int perStep) {
    return R"JS(import { Behaviour, input, platform } from "factoria";
export default class Run extends Behaviour {
  onStart() { this.steps = 0; this.score = 0; globalThis.RESULT = null; }
  onFixedUpdate() {
    this.steps++;
    if (input.keyDown("Space")) this.score += )JS" +
           std::to_string(perStep) + R"JS(;
    if (this.steps === 30) {
      platform.leaderboards.submit("arcade", this.score, { proof: "replay" }).then(
        (r) => { globalThis.RESULT = { ok: true, r }; },
        (e) => { globalThis.RESULT = { ok: false, code: e.code, message: e.message }; });
    }
  }
}
)JS";
}

void make_game(const stdfs::path& dir, const std::string& version, int perStep) {
    ScaffoldOptions opt;
    opt.writeTypings = false;
    opt.id = kGame;
    REQUIRE(create_project(fs::path_to_utf8(dir), "2d-empty", opt).ok());
    auto project = load_json_file(fs::path_to_utf8(dir / "factoria.json"));
    REQUIRE(project.ok());
    (*project)["version"] = version;
    (*project)["network"] =
        Json::object({{"hosts", Json::array({"validator.example.com"})}, {"purpose", "Checks scores."}});
    (*project)["platform"] = Json::object(
        {{"validator", Json::object({{"url", "https://validator.example.com"}})},
         {"leaderboards", Json::array({Json::object({{"id", "arcade"}, {"name", "Arcade"}, {"proof", "replay"}})})}});
    REQUIRE(fs::write_text(fs::path_to_utf8(dir / "factoria.json"), project->dump(2)).ok());
    REQUIRE(fs::write_text(fs::path_to_utf8(dir / "scripts" / "run.js"), game_script(perStep)).ok());
    REQUIRE(fs::write_text(fs::path_to_utf8(dir / "scenes" / "main.scene.json"),
                           R"({"format":"factoria.scene/1","entities":[
  {"id":"cam","name":"Camera","components":{"Camera":{"clearColor":"#202020"}}},
  {"id":"run","name":"Run","components":{"Script":{"path":"scripts/run.js"}}}]})")
                .ok());
}

}  // namespace

TEST_CASE("score proof: a recorded run is replayed by the real factoria and accepted; an edited score and another "
          "build are refused") {
    const char* exe = std::getenv("FA_FACTORIA_EXE");
    if (!exe || !*exe) {
        MESSAGE("FA_FACTORIA_EXE is not set (run this through ctest): the end-to-end score proof is skipped");
        return;
    }
    const stdfs::path tmp = fs::make_temp_dir("fa_cli_score_proof").value();
    struct Cleanup {
        stdfs::path dir;
        ~Cleanup() {
            std::error_code ec;
            fs::remove_tree(dir, ec);
        }
    } cleanup{tmp};
    make_game(tmp / "game", "1.0.0", 7);
    make_game(tmp / "other", "2.0.0", 8);  // another build: the same inputs score differently

    Json config = Json::object(
        {{"scores",
          Json::object({{"builds", Json::object({{"1.0.0", "game"}, {"2.0.0", "other"}})},
                        {"factoria", exe},
                        {"wallSeconds", 120},
                        {"cpuSeconds", 0},
                        {"memoryMB", 0}})}});  // no address-space cap: a Mesa/llvmpipe child maps far more than it uses
    REQUIRE(fs::write_text(fs::path_to_utf8(tmp / "validator.json"), config.dump()).ok());
    ValidatorOptions options;
    options.dataDir = fs::path_to_utf8(tmp / "data");
    options.configPath = fs::path_to_utf8(tmp / "validator.json");
    options.gameId = kGame;
    options.env = [](const std::string& name) -> std::string { return name == kPackSigningSeedEnv ? kSeedHex : ""; };
    auto created = ValidatorApp::create(options, nullptr);
    REQUIRE_MESSAGE(created.ok(), (created.ok() ? "" : created.error().to_string()));
    std::unique_ptr<ValidatorApp> validator = std::move(*created);
    auto publicKey = crypto::public_key_from_hex(kPublicHex);
    REQUIRE(publicKey.ok());
    auto http = std::make_shared<InProcessValidator>(*validator);

    // The player's run: hold Space from the 5th frame to the 15th, and keep stepping until the validator answers.
    EngineConfig cfg;
    cfg.projectDir = fs::path_to_utf8(tmp / "game");
    cfg.headless = true;
    cfg.graphics = false;
    cfg.audioDevice = false;
    cfg.hotReload = false;
    cfg.validatorPublicKey = *publicKey;
    cfg.validatorHttp = http;
    Json result;
    {
        Engine engine;
        std::string err;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
        std::vector<std::string> problems;
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(120);
        for (int frame = 0; frame < 100000 && std::chrono::steady_clock::now() < deadline; ++frame) {
            if (frame == 5) engine.apply_input_entry(Json::object({{"press", Json::array({"Space"})}}), problems);
            if (frame == 15) engine.apply_input_entry(Json::object({{"release", Json::array({"Space"})}}), problems);
            engine.step(1);
            if (frame >= 31) {
                const CommandResult r =
                    engine.commands().call("script.eval", Json::object({{"code", "globalThis.RESULT"}}));
                REQUIRE_MESSAGE(r.ok, r.error.dump());
                if (r.result["value"].is_object()) {
                    result = r.result["value"];
                    break;
                }
                std::this_thread::sleep_for(std::chrono::milliseconds(20));  // the replay runs in a child process
            }
        }
        CHECK(problems.empty());
    }
    REQUIRE_MESSAGE(result.is_object(), "the validator never answered");
    REQUIRE_MESSAGE(result["ok"] == true, result.dump());
    const Json answer = result["r"];
    CHECK(answer["id"] == "arcade");
    CHECK(answer["proof"] == "replay");
    CHECK(answer["verified"] == true);
    CHECK(answer["forwarded"] == false);  // the fake store takes it from the game
    const long long score = answer["score"].get<long long>();
    CHECK(score > 0);
    CHECK(score % 7 == 0);

    // What was sent: the recording is compressed, the seed and the build identity are in the request.
    const auto bodies = http->bodies();
    REQUIRE(bodies.size() == 1);
    const Json sent = Json::parse(bodies[0]);
    CHECK(sent["proof"] == "replay");
    CHECK(sent["build"]["version"] == "1.0.0");
    CHECK(sent["recording"]["encoding"] == "zlib+base64url");
    CHECK(sent["recording"]["frames"].get<int>() >= 30);

    const auto post = [&](Json body) {
        body["nonce"] = "edited-nonce-000000" + std::to_string(body["score"].get<long long>());
        return validator->handle("POST", "/v1/score", body.dump(), "127.0.0.1", 0);
    };
    const auto verdict = [&](const ValidatorResponse& r, const Json& body, const std::string& kind) {
        return validator_verify_answer(r.body, *publicKey, kind, body["nonce"].get<std::string>(), kGame);
    };
    {  // the same request again is accepted (a replay is deterministic), with an edited score it is not
        Json edited = sent;
        edited["score"] = score + 7;
        const auto r = post(edited);
        CHECK(r.status == 422);
        edited["nonce"] = "edited-nonce-000000" + std::to_string(score + 7);
        const auto v = verdict(r, edited, "error");
        CHECK(v.code == "score_mismatch");
        CHECK_FALSE(v.retryable);
        CHECK(v.message.find(std::to_string(score)) != std::string::npos);  // it says what the replay did submit
    }
    {  // the recording of build 1.0.0 played on build 2.0.0 does not reach the same score
        Json other = sent;
        other["build"]["version"] = "2.0.0";
        const auto r = post(other);
        CHECK(r.status == 422);
        other["nonce"] = "edited-nonce-000000" + std::to_string(score);
        CHECK(verdict(r, other, "error").code == "score_mismatch");
    }
    {  // the unedited request is accepted a second time, with the replay's own answer
        const auto r = post(sent);
        CHECK(r.status == 200);
    }
}
