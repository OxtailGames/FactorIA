#include "review_build_to.h"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <memory>
#include <optional>
#include <set>

#include "fa/ai/asset_cost.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/image_tools.h"
#include "fa/core/strings.h"
#include "fa/tooling/checkpoint.h"
#include "util.h"

namespace fa::ai {

using namespace util;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kCommand = "review.build_to";
constexpr int kDefaultSteps = 6;
// A step makes at most two checkpoints (its own, and the safety one of a restore) and the run one more at its start. The project keeps the
// newest kCheckpointLimit: 1 + 2 x 14 = 29 leaves the start checkpoint in, which is what undoes the whole run.
constexpr int kMaxSteps = (kCheckpointLimit - 1) / 2;
constexpr int kDefaultTurns = 12;
constexpr int kMaxTurns = 200;
constexpr int kMaxKeptNoFall = 2;  // kept steps in a row that did not lower the total: the differences stopped falling
constexpr int kMaxNotKept = 3;     // steps in a row that were not kept
constexpr double kMaxAtSeconds = 600;
constexpr int kTileWidth = 320;  // the contact sheet's tiles
constexpr int kSheetColumns = 4;

// What one step is expected to cost, in tokens. A rough ceiling of ordinary use, only for the question "may this run start?": the budget
// that stops the run is what the steps really cost.
constexpr double kCriticIn = 3000,
                 kCriticOut = 400;  // the critic's wording: the reference, the game picture, the numbers
constexpr double kJudgeIn = 4500, kJudgeOut = 300;             // one blind A/B answer (it is asked twice)
constexpr double kArtistTurnIn = 12000, kArtistTurnOut = 600;  // one turn of the artist

// One run at a time per process: each step restores the project when it does not win, so two runs would undo each other.
std::atomic<bool> g_running{false};
struct RunningGuard {
    bool acquired = false;
    RunningGuard() {
        bool expected = false;
        acquired = g_running.compare_exchange_strong(expected, true);
    }
    ~RunningGuard() {
        if (acquired) g_running.store(false);
    }
    RunningGuard(const RunningGuard&) = delete;
    RunningGuard& operator=(const RunningGuard&) = delete;
};

[[noreturn]] void bad_arg(const std::string& pointer, const std::string& what, const std::string& hint) {
    throw CommandError("invalid_arguments", std::string(kCommand) + " " + pointer + ": " + what, hint);
}

stdfs::path project_path(const std::string& dir, const std::string& rel) {
    return stdfs::path(dir) / fs::path_from_utf8(rel);
}

double round4(double v) { return std::round(v * 1e4) / 1e4; }
double round6(double v) { return std::round(v * 1e6) / 1e6; }
// Totals are compared in thousandths: a difference smaller than that is no fall (and the last digit of a float is never branched on).
long thousandths(double v) { return std::lround(v * 1000.0); }

std::string usd_text(double v) { return format_usd(v); }

std::string fixed3(double v) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%.3f", v);
    return buf;
}

// The sum of the severities review.compare measured (a dimension it could not measure counts nothing: it is not a difference we know).
double total_of(const Json& differences) {
    double total = 0;
    if (differences.is_array())
        for (const Json& d : differences)
            if (flag(d, "measured", false)) total += std::clamp(num(d, "severity"), 0.0, 1.0);
    return round4(total);
}

// The rows of review.fix_step's before/after, biggest severity first.
Json sorted_rows(const Json& differences) {
    std::vector<Json> rows;
    if (differences.is_array()) rows.assign(differences.begin(), differences.end());
    std::stable_sort(rows.begin(), rows.end(),
                     [](const Json& a, const Json& b) { return num(a, "severity") > num(b, "severity"); });
    Json out = Json::array();
    for (Json& r : rows) out.push_back(std::move(r));
    return out;
}

// US dollars of `in`/`out` tokens of the model the role uses; empty when its price is not known.
std::optional<double> role_usd(const AiConfig& cfg, const char* role, double in, double out) {
    const RoleConfig rc = cfg.effective_role(role);
    const ProviderConfig* pc = cfg.provider(rc.provider);
    if (!pc) return std::nullopt;
    const Pricing p = pricing_for(*pc, rc.model);
    if (!p.known) return std::nullopt;
    return (in * p.input + out * p.output) / 1e6;
}

struct StepEstimate {
    std::optional<double> usd;  // one step; empty = a price is not known
    std::string unknown;        // which model has no price
    std::string assumed;        // "" or the notes of the models priced at an assumed price
};
StepEstimate estimate_step(const AiConfig& cfg, int artistTurns) {
    StepEstimate e;
    const auto critic = role_usd(cfg, kRoleArtCritic, kCriticIn, kCriticOut);
    const auto judge = role_usd(cfg, kRoleArtCritic, kJudgeIn, kJudgeOut);
    const auto artist = role_usd(cfg, kRoleArtist, artistTurns * kArtistTurnIn, artistTurns * kArtistTurnOut);
    if (!critic || !judge)
        e.unknown = "the artCritic model (" + cfg.effective_role(kRoleArtCritic).model + ")";
    else if (!artist)
        e.unknown = "the artist model (" + cfg.effective_role(kRoleArtist).model + ")";
    else
        e.usd = *critic + 2 * *judge + *artist;
    for (const char* role : {kRoleArtCritic, kRoleArtist}) {
        const RoleConfig rc = cfg.effective_role(role);
        const ProviderConfig* pc = cfg.provider(rc.provider);
        const Pricing p = pc ? pricing_for(*pc, rc.model) : Pricing{};
        const std::string note = p.assumed ? assumed_price_note(rc.model, p) : std::string();
        if (e.assumed.find(note) == std::string::npos) e.assumed += " " + note;
    }
    return e;
}

// A fresh folder .factoria/review/build-<nnnn>/ (the number after the highest there is); "" when it cannot be made.
std::string make_build_dir(const std::string& dir) {
    const stdfs::path root = stdfs::path(dir) / ".factoria" / "review";
    std::error_code ec;
    stdfs::create_directories(root, ec);
    long highest = 0;
    for (stdfs::directory_iterator it(root, ec), end; !ec && it != end; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        if (name.size() < 7 || name.size() > 15 || name.compare(0, 6, "build-") != 0) continue;
        if (!std::all_of(name.begin() + 6, name.end(), [](char c) { return c >= '0' && c <= '9'; })) continue;
        highest = std::max(highest, std::stol(name.substr(6)));
    }
    for (int attempt = 1; attempt <= 100; ++attempt) {  // another process may take the number at the same time
        char buf[32];                                   // "build-" + any long + NUL: GCC checks the widest case
        std::snprintf(buf, sizeof buf, "build-%04ld", highest + attempt);
        std::error_code createEc;
        if (stdfs::create_directory(root / buf, createEc)) return std::string(".factoria/review/") + buf;
    }
    return {};
}

// The contact sheet: the reference first, then the game as it stood at the start and after each step (labelled with the step's number;
// the built-in font draws digits only, so the reference has no label). Empty on success, else why there is none.
std::string write_sheet(const std::string& dir, const std::string& sheetRel, const std::string& referencePicture,
                        const std::vector<std::string>& pictures) {
    std::vector<Image> tiles;
    std::vector<std::string> labels;
    int tileHeight = 0;
    auto add = [&](const std::string& rel, const std::string& label) -> std::string {
        auto img = load_image(fs::path_to_utf8(project_path(dir, rel)));
        if (!img.ok()) return "cannot read " + rel + ": " + img.error().message;
        if (tileHeight == 0)
            tileHeight =
                std::max(1, static_cast<int>(std::lround(double(kTileWidth) * img->height / std::max(1, img->width))));
        tiles.push_back(resize_image(*img, kTileWidth, tileHeight));
        labels.push_back(label);
        return {};
    };
    if (const std::string why = add(referencePicture, ""); !why.empty()) return why;
    for (std::size_t i = 0; i < pictures.size(); ++i)
        if (const std::string why = add(pictures[i], std::to_string(i)); !why.empty()) return why;
    const Image sheet = contact_sheet(tiles, labels, kSheetColumns);
    if (sheet.width <= 0) return "the sheet is empty";
    auto saved = save_png(sheet, fs::path_to_utf8(project_path(dir, sheetRel)));
    return saved.ok() ? std::string() : saved.error().message;
}

}  // namespace

void register_review_build_to(CommandRegistry& registry, std::function<Result<AiConfig>()> load,
                              std::function<std::string()> projectDir, const AiCommandOptions& options) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "review";
    info.summary = "Build or change a scene towards a reference picture or video: a loop of review.fix_step, each step "
                   "kept only if "
                   "it wins a blind A/B, under a budget, until the differences stop falling.";
    info.description =
        "Spends model calls and changes the project (docs/ai-guide/AI_GUIDE_RECIPES_PRODUCTION.md, \"Compare with a "
        "reference\"). The reference is a target for look and layout: nothing of it is copied into the game. A "
        "checkpoint "
        "\"review.build_to start\" is made first, then up to maxSteps times review.fix_step runs (each step has its "
        "own "
        "checkpoint and a blind A/B that keeps or restores it). Above limits.askAboveUsd, or with a price that is not "
        "known, and without `approved`, it returns {needsApproval, message, plan, next} and does nothing: show the "
        "plan "
        "to the user and pass approved:true only when they say yes." FA_COMMAND_DETAILS
        "Each step: review.compare measures, the artCritic words ONE fix, the artist applies it. After a step that was "
        "not "
        "kept the next one fixes the next biggest difference instead of the same one. The run stops when maxSteps are "
        "done "
        "(stoppedBecause max_steps), the budget is spent (budget), the total of the measured severities did not fall "
        "for 2 kept steps in a row or 3 steps in a row were not kept (plateau), nothing measurable is left to fix "
        "(nothing_to_fix), a step failed (step_failed, its error in `error`) or the run was cancelled (cancelled): the "
        "project is then the state after the last kept step, except when the restore of the step failed "
        "(error code restore_failed): the project then holds the artist's edit, the state after the last kept step is "
        "the step's checkpoint named in `error` and startCheckpoint undoes the run. What a failed or cancelled step "
        "spent "
        "counts in totalCostUsd and in the budget. The estimate (maxSteps x a step: the critic's wording, "
        "two "
        "judge answers and the artist's turns) above limits.maxCostUsd is an error. In the editor the user answers a "
        "card "
        "instead of `approved`. A run makes at most 1 + 2 x maxSteps checkpoints and the project keeps the newest 30, "
        "so "
        "maxSteps is at most 14: the start checkpoint is never evicted by its own run. A gameplay video reference "
        "gives "
        "layout, camera, HUD and motion through its brief. "
        "Arguments: reference (a project picture or .mpg video, or an authority name; as review.compare), scene, at "
        "(ONE "
        "moment in engine seconds, default 0), maxSteps (1..14, default 6), maxCostUsd (the most the whole run may "
        "spend; "
        "each step gets what is left; a step's two judge answers are not counted inside that step's own cap, but they "
        "count in totalCostUsd and in what the next steps get; the artist's "
        "last "
        "call can pass it, so the run can cost a little more; 0 or none: the "
        "project's limit, else only maxSteps bounds the run; a model whose price is not known counts as 0, so then "
        "only "
        "maxSteps does), maxTurns (the artist's per step, default 12), approved. Result: {steps:[{i, dimension, "
        "outcome, "
        "kept, totalBefore, totalAfter (the project's total after the step: the same as totalBefore when it was not "
        "kept), attemptedTotal, costUsd, picture, instruction, fixDir, checkpoint}], stoppedBecause, startCheckpoint, "
        "totalCostUsd, estimate:{usd, basis}, reference, start:{picture, differences, total}, final:{picture, "
        "differences, "
        "total}, dir (.factoria/review/build-NNNN/ with sheet.png: the reference and the game at the start and after "
        "each "
        "step, tiles numbered 0 = start, 1.. = steps, and build.json), warnings, nextSteps, $image}. totalBefore/After "
        "is the "
        "sum of the severities (0..1 each) review.compare measured; a dimension it could not measure counts nothing. "
        "TO UNDO THE WHOLE RUN: checkpoint.restore {\"id\": startCheckpoint} (it restores every project file except "
        ".factoria/). Progress is reported once per step. One run at a time per process. Not tested against a real "
        "model: "
        "what the critic words and the judge picks depend on it. Example: "
        "{\"reference\":\"references/mood.png\",\"maxSteps\":4,\"maxCostUsd\":3}";
    info.inputSchema = Json::parse(R"({"type":"object","properties":{
        "reference":{"type":"string","description":"The picture (PNG, JPG, BMP, TGA) or .mpg video of the project the game should look like, or one of look, palette, ui, motion, camera: the first style reference that rules it. Same as review.compare."},
        "scene":{"type":"string","description":"Project path of the scene to build or change. Default: the project's mainScene."},
        "at":{"type":"number","minimum":0,"maximum":600,"description":"The moment compared at every step, in engine seconds after the scene loads (a video reference gives its frame at the same moment). Default 0."},
        "maxSteps":{"type":"integer","minimum":1,"maximum":14,"description":"Most review.fix_step rounds. Default 6. At most 14: a run makes at most 1 + 2 x maxSteps checkpoints and the project keeps the newest 30."},
        "maxCostUsd":{"type":"number","minimum":0,"description":"Most US dollars the critic and the artist may spend in the whole run; a step's two judge answers (vision calls) are not counted inside that step's own cap but count in totalCostUsd and in what the next steps get, and the artist's last call can pass it, so the run can cost a little more. Default: the project's limits.maxCostUsd, and without one only maxSteps bounds the run."},
        "maxTurns":{"type":"integer","minimum":1,"maximum":200,"description":"Most turns of the artist's run in each step. Default 12."},
        "approved":{"type":"boolean","default":false,"description":"The USER said yes to this run, after a needsApproval answer showed them the plan and the estimate. Never set it unless the user approved this run in this conversation. In the editor the user answers a card and this is ignored."}},
        "required":["reference"],"additionalProperties":false})");
    info.readOnly = false;  // the artist changes the project
    auto opts = std::make_shared<AiCommandOptions>(options);
    registry.add(std::move(info), [&registry, load, projectDir, opts](const Json& args) -> Json {
        // ---- arguments, before anything costs ----
        const std::string reference = str(args, "reference");
        if (reference.empty())
            bad_arg("/reference", "a reference is needed",
                    "Pass a project picture or video such as \"references/mood.png\", or an authority name (look, "
                    "palette, ui, motion, camera).");
        const double at = num(args, "at", 0);
        if (!(at >= 0 && at <= kMaxAtSeconds))
            bad_arg("/at", "the moment must be between 0 and 600 engine seconds", "Pass one moment such as \"at\": 2.");
        const double stepsArg = num(args, "maxSteps", kDefaultSteps);
        if (!(stepsArg >= 1 && stepsArg <= kMaxSteps))
            bad_arg("/maxSteps",
                    "maxSteps must be between 1 and " + std::to_string(kMaxSteps) + " (it is " +
                        (std::isfinite(stepsArg)
                             ? std::to_string(static_cast<long long>(std::clamp(stepsArg, -1e9, 1e9)))
                             : std::string("not a number")) +
                        "): a run makes at most 1 + 2 x maxSteps checkpoints and the project keeps the newest " +
                        std::to_string(kCheckpointLimit) + ", so a longer run would lose its own start checkpoint",
                    "Pass a number of steps up to " + std::to_string(kMaxSteps) +
                        ", or call the command again after this run to go on from where it stopped.");
        const int maxSteps = static_cast<int>(stepsArg);
        const int maxTurns =
            args.contains("maxTurns")
                ? static_cast<int>(std::clamp(num(args, "maxTurns", kDefaultTurns), 1.0, double(kMaxTurns)))
                : kDefaultTurns;
        const double budgetArg = num(args, "maxCostUsd");
        if (args.contains("maxCostUsd") && !(budgetArg >= 0))
            bad_arg("/maxCostUsd", "the cost limit must be a number of dollars, 0 or more", "Pass for example 3.");
        const bool approvedArg = flag(args, "approved", false);
        const std::string dir = projectDir();
        if (dir.empty())
            throw CommandError("no_project", std::string(kCommand) + " needs a project",
                               "Open a project (or pass --project).");
        for (const char* needed : {"review.fix_step", "review.compare", "ai.run"})
            if (!registry.has(needed))
                throw CommandError("unavailable",
                                   std::string(kCommand) + " loops review.fix_step, which needs " + needed +
                                       ", and this registry does not have it",
                                   "Use the editor, the factoria CLI or the MCP server: they register it.");
        auto cfg = load();
        if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
        if (!cfg->role_enabled(kRoleArtist))
            throw CommandError("role_off",
                               std::string(kCommand) +
                                   ": the artist role is turned off, so nobody could carry the fixes out",
                               "Turn it on (ai.settings.set /roles/artist/enabled, or Settings > AI > Roles in the "
                               "editor), or fix the "
                               "differences yourself with review.compare's `fix` hints.");

        // ---- the money: the project's limit, the estimate, the user's yes ----
        const double projectLimit = cfg->limits.maxCostUsd;  // 0 = none
        if (projectLimit > 0 && budgetArg > projectLimit + 1e-9)
            bad_arg("/maxCostUsd",
                    "the budget " + usd_text(budgetArg) + " is above the project's limits.maxCostUsd (" +
                        usd_text(projectLimit) + ")",
                    "Pass a budget of at most " + usd_text(projectLimit) +
                        ", or ask the user to raise limits.maxCostUsd in the AI settings.");
        const StepEstimate step = estimate_step(*cfg, maxTurns);
        std::optional<double> estimate;
        std::string basis;
        if (step.usd) {
            estimate = round6(*step.usd * maxSteps);
            basis = std::to_string(maxSteps) + " steps x about " + usd_text(*step.usd) +
                    " (the critic's wording, two judge answers and up to " + std::to_string(maxTurns) +
                    " artist turns at the models' prices), a rough ceiling";
            if (!step.assumed.empty()) basis += "." + step.assumed;
        } else {
            basis = "the price of " + step.unknown + " is not known (add its pricing to ai.json)";
        }
        if (budgetArg > 0 && (!estimate || *estimate > budgetArg)) {
            if (estimate)
                basis += "; the run stops at its budget of " + usd_text(budgetArg);
            else
                basis += "; the run stops at its budget of " + usd_text(budgetArg) + " as far as costs are known";
            estimate =
                budgetArg;  // what the run may spend at most (the judge answers of the last step may pass it a little)
        }
        // With a price that is not known the run can spend without any limit the budget could stop (what the steps cost counts as 0),
        // so the user is always asked: the budget is only named in the basis.
        const std::optional<double> askedUsd = step.usd ? estimate : std::nullopt;
        if (projectLimit > 0 && !(budgetArg > 0) && estimate && *estimate > projectLimit + 1e-9)
            bad_arg(
                "/maxSteps",
                "the estimate of " + std::to_string(maxSteps) + " steps is " + usd_text(*estimate) +
                    ", above the project's limits.maxCostUsd (" + usd_text(projectLimit) + ")",
                "Pass maxCostUsd (at most " + usd_text(projectLimit) +
                    ") to run under a budget that stops the run when it is spent, fewer maxSteps, or ask the user to "
                    "raise limits.maxCostUsd.");
        const double budget = budgetArg > 0 ? budgetArg : projectLimit;  // 0 = only maxSteps bounds the run
        Json warnings = Json::array();
        RunningGuard guard;
        if (!guard.acquired)
            throw CommandError(
                "busy", std::string(kCommand) + " is already running in this process",
                "Wait for it to finish (every step restores the project when it does not win, so two runs at once "
                "would undo each other).");
        {
            const RoleConfig artistRole = cfg->effective_role(kRoleArtist);
            const ProviderConfig* artistProvider = cfg->provider(artistRole.provider);
            SpendCall call;
            call.command = kCommand;
            call.what = "up to " + std::to_string(maxSteps) + " fix steps towards " + reference;
            call.usd = askedUsd;
            call.basis = basis;
            call.kind = "fix step";
            call.provider = artistProvider ? artistProvider->name : artistRole.provider;
            call.model = artistRole.model;
            call.count = maxSteps;
            call.extra = Json::object({{"reference", reference}, {"maxSteps", maxSteps}});
            if (budget > 0) call.extra["maxCostUsd"] = round4(budget);
            call.cancel = opts->cancel ? opts->cancel : command_cancel_flag();
            call.runKey = opts->assetRunKey;
            call.approver = opts->assetApprover;
            const SpendDecision decision = ask_to_spend(cfg->limits, call, approvedArg);
            if (!decision.go) return decision.needsApproval;
            for (const std::string& w : decision.warnings) warnings.push_back(w);
        }
        if (!step.usd && budget > 0)
            warnings.push_back("The price of " + step.unknown +
                               " is not known, so what the steps cost counts as 0 and maxCostUsd cannot stop the run; "
                               "maxSteps does.");

        const auto cancelled = [&] { return command_cancelled() || (opts->cancel && opts->cancel->load()); };
        if (cancelled())
            throw CommandError("cancelled", std::string(kCommand) + " was cancelled before it changed anything", "");

        // ---- the start checkpoint: what undoes the whole run ----
        auto startCheckpoint = checkpoint_create(dir, "review.build_to start");
        if (!startCheckpoint.ok())
            throw CommandError("failed",
                               std::string(kCommand) + ": cannot make the checkpoint that would undo the run: " +
                                   startCheckpoint.error().message,
                               startCheckpoint.error().hint + " Nothing was changed.");
        const std::string startId = startCheckpoint->info.id;

        Json out = Json::object({{"steps", Json::array()},
                                 {"stoppedBecause", "max_steps"},
                                 {"startCheckpoint", startId},
                                 {"totalCostUsd", 0.0},
                                 {"estimate", Json::object({{"usd", askedUsd ? Json(round4(*askedUsd)) : Json(nullptr)},
                                                            {"basis", basis}})},
                                 {"maxSteps", maxSteps},
                                 {"maxCostUsd", budget > 0 ? Json(round4(budget)) : Json(nullptr)},
                                 {"reference", Json::object({{"path", reference}})},
                                 {"start", nullptr},
                                 {"final", nullptr}});
        std::set<std::string> seenWarnings;
        auto add_warning = [&](const std::string& w) {
            if (w.empty() || !seenWarnings.insert(w).second) return;
            warnings.push_back(w);
        };
        for (const Json& w : warnings) seenWarnings.insert(w.is_string() ? w.get<std::string>() : std::string());

        // ---- the loop ----
        double totalCost = 0;
        Json currentRows = Json::array();  // the differences of the state the project is in
        double currentTotal = 0;
        std::string currentPicture;              // the project's picture now
        std::string referencePicture;            // the reference as review.compare saved it
        std::vector<std::string> sheetPictures;  // the start, then the picture after each step
        std::string stop;
        Json stopError;
        bool restoreFailed = false;    // the last step's restore failed: the project holds the artist's edit
        std::string failedCheckpoint;  // the checkpoint of that step: the state before its edit
        int keptNoFall = 0, notKept = 0;
        std::set<std::string> tried;  // dimensions tried since the last kept step
        bool haveStart = false;
        int keptCount = 0;

        for (int i = 1; i <= maxSteps; ++i) {
            if (cancelled()) {
                stop = "cancelled";
                break;
            }
            const double remaining = budget > 0 ? round6(budget - totalCost) : 0;
            if (budget > 0 && remaining <= 0) {
                stop = "budget";
                break;
            }
            // After a step that was not kept the next one takes the next difference, not the same one again.
            std::string dimension;
            if (notKept > 0) {
                for (const Json& d : currentRows) {
                    const std::string name = str(d, "dimension");
                    if (flag(d, "measured", false) && num(d, "severity") > 0 && !tried.count(name)) {
                        dimension = name;
                        break;
                    }
                }
                if (dimension.empty()) {
                    stop = "plateau";
                    add_warning("Every difference that could be measured was tried since the last kept step.");
                    break;
                }
            }
            Json stepArgs = Json::object({{"reference", reference}, {"maxTurns", maxTurns}});
            if (const std::string scene = str(args, "scene"); !scene.empty()) stepArgs["scene"] = scene;
            if (args.contains("at")) stepArgs["at"] = at;
            if (!dimension.empty()) stepArgs["dimension"] = dimension;
            if (budget > 0) stepArgs["maxCostUsd"] = remaining;
            report_command_progress("review.build_to: step " + std::to_string(i) + " of " + std::to_string(maxSteps) +
                                    (dimension.empty() ? std::string() : " (fixing " + dimension + ")"));
            const CommandResult r = registry.call("review.fix_step", stepArgs);
            if (!r.ok) {
                const std::string code = r.error.is_object() ? str(r.error, "code", "failed") : "failed";
                // What the step spent before it failed or was cancelled (review.fix_step says it in the error's data).
                const Json* errData = r.error.is_object() ? child(r.error, "data") : nullptr;
                const double failedCost = errData ? std::max(0.0, num(*errData, "costUsd")) : 0.0;
                failedCheckpoint = errData ? str(*errData, "checkpoint") : std::string();
                totalCost = round6(totalCost + failedCost);
                out["totalCostUsd"] = totalCost;
                if (code == "cancelled") {
                    stop = "cancelled";
                    break;
                }
                restoreFailed = code == "restore_failed";
                if (out["steps"].empty() && !haveStart) {
                    // Nothing was kept yet: report the cause as the error it is. Every other failure of a step leaves the project as
                    // it was; restore_failed leaves the artist's edit in it.
                    Json data = Json::object({{"costUsd", totalCost}, {"startCheckpoint", startId}});
                    if (!failedCheckpoint.empty()) data["checkpoint"] = failedCheckpoint;
                    throw CommandError(
                        code,
                        std::string(kCommand) + ": step 1 failed: " +
                            (r.error.is_object() ? str(r.error, "message") : std::string("review.fix_step failed")),
                        (r.error.is_object() ? str(r.error, "hint") : std::string()) +
                            (restoreFailed ? " The project may still hold the artist's edit: checkpoint " +
                                                 (failedCheckpoint.empty() ? startId : failedCheckpoint) +
                                                 " holds it as it was before the step, and checkpoint " + startId +
                                                 " as it was before the run (checkpoint.restore)."
                                           : " The project was not changed (checkpoint " + startId + " holds it)."),
                        data);
                }
                stop = "step_failed";
                stopError = r.error.is_object() ? r.error : Json::object({{"code", code}});
                if (restoreFailed)
                    add_warning("The step's restore failed: the project holds the artist's edit of step " +
                                std::to_string(i) + " and is NOT the state after the last kept step.");
                break;
            }
            const Json& res = r.result;
            const std::string outcome = str(res, "outcome");
            const Json* beforeJson = child(res, "before");
            const Json* afterJson = child(res, "after");
            if (beforeJson && beforeJson->is_object() && !haveStart) {
                haveStart = true;
                referencePicture = str(*beforeJson, "referencePicture");
                currentPicture = str(*beforeJson, "picture");
                currentRows =
                    sorted_rows(beforeJson->contains("differences") ? (*beforeJson)["differences"] : Json::array());
                currentTotal = total_of(currentRows);
                sheetPictures.push_back(currentPicture);
                out["start"] =
                    Json::object({{"picture", currentPicture}, {"differences", currentRows}, {"total", currentTotal}});
                if (const Json* ref = child(res, "reference"); ref && ref->is_object()) out["reference"] = *ref;
            }
            if (const Json* w = child(res, "warnings"); w && w->is_array())
                for (const Json& item : *w)
                    if (item.is_string()) add_warning(item.get<std::string>());
            if (outcome == "nothing_to_fix") {
                stop = "nothing_to_fix";
                break;
            }
            const double stepCost = round6(num(res, "costUsd"));
            totalCost = round6(totalCost + stepCost);
            out["totalCostUsd"] = totalCost;
            const bool kept = flag(res, "kept", false);
            const std::string usedDimension =
                res.contains("dimension") && res["dimension"].is_string() ? str(res, "dimension") : dimension;
            const double totalBefore = currentTotal;
            Json row = Json::object({{"i", i},
                                     {"dimension", usedDimension.empty() ? Json(nullptr) : Json(usedDimension)},
                                     {"outcome", outcome},
                                     {"kept", kept},
                                     {"totalBefore", totalBefore},
                                     {"totalAfter", totalBefore},
                                     {"costUsd", stepCost},
                                     {"picture", currentPicture}});
            if (res.contains("instruction") && res["instruction"].is_string()) row["instruction"] = res["instruction"];
            if (res.contains("dir") && res["dir"].is_string()) row["fixDir"] = res["dir"];
            if (res.contains("checkpoint") && res["checkpoint"].is_string()) row["checkpoint"] = res["checkpoint"];
            bool fell = false;
            if (afterJson && afterJson->is_object() && afterJson->contains("differences")) {
                const Json afterRows = sorted_rows((*afterJson)["differences"]);
                const double attempted = total_of(afterRows);
                row["attemptedTotal"] = attempted;
                if (kept) {
                    fell = thousandths(attempted) < thousandths(totalBefore);
                    currentRows = afterRows;
                    currentTotal = attempted;
                    currentPicture = str(*afterJson, "picture");
                    row["totalAfter"] = attempted;
                    row["picture"] = currentPicture;
                }
            }
            sheetPictures.push_back(currentPicture);
            out["steps"].push_back(row);
            if (kept) {
                ++keptCount;
                notKept = 0;
                tried.clear();
                keptNoFall = fell ? 0 : keptNoFall + 1;
            } else {
                ++notKept;
                keptNoFall = 0;
                if (!usedDimension.empty()) tried.insert(usedDimension);
            }
            // The artist ran out of money (its stopReason "budget"), as opposed to its turns (max_turns: a step that was not kept).
            const Json* artist = child(res, "artist");
            const bool artistOutOfMoney =
                outcome == "budget" && (!artist || !artist->is_object() || str(*artist, "stopReason") == "budget");
            if (artistOutOfMoney || (budget > 0 && totalCost + 1e-9 >= budget)) {
                stop = "budget";
                break;
            }
            if (keptNoFall >= kMaxKeptNoFall || notKept >= kMaxNotKept) {
                stop = "plateau";
                break;
            }
        }
        if (stop.empty()) stop = "max_steps";
        out["stoppedBecause"] = stop;
        if (!stopError.is_null()) out["error"] = stopError;
        out["totalCostUsd"] = totalCost;
        out["final"] =
            haveStart
                ? Json::object({{"picture", currentPicture}, {"differences", currentRows}, {"total", currentTotal}})
                : Json(nullptr);
        out["keptSteps"] = keptCount;

        // ---- keep the evidence ----
        const std::string buildDir = make_build_dir(dir);
        if (buildDir.empty()) {
            add_warning("The contact sheet could not be saved: .factoria/review/ is not writable.");
        } else {
            out["dir"] = buildDir;
            if (haveStart) {
                const std::string why = write_sheet(dir, buildDir + "/sheet.png", referencePicture, sheetPictures);
                if (why.empty()) {
                    out["sheet"] = buildDir + "/sheet.png";
                } else {
                    add_warning("The contact sheet of the steps could not be made: " + why);
                }
            }
        }
        out["warnings"] = warnings;

        // ---- what to tell the user ----
        Json next = Json::array();
        const std::string stepRestoreFailedText =
            "A step failed and its restore failed too (see `error`): the project holds the artist's edit of that step. "
            "The state after the last kept step is checkpoint " +
            (failedCheckpoint.empty() ? startId : failedCheckpoint) + " (checkpoint.restore).";
        const char* const kWhy[][2] = {
            {"max_steps", "The step budget (maxSteps) was used."},
            {"budget", "The cost budget was spent."},
            {"plateau", "The differences stopped falling."},
            {"nothing_to_fix", "No measured difference is left to fix."},
            {"step_failed", restoreFailed
                                ? stepRestoreFailedText.c_str()
                                : "A step failed (see `error`); the project is as the last kept step left it."},
            {"cancelled", "The run was cancelled; the project is as the last kept step left it."}};
        for (const auto& w : kWhy)
            if (stop == w[0])
                next.push_back(std::string(w[1]) + " " + std::to_string(keptCount) + " of " +
                               std::to_string(out["steps"].size()) + " steps were kept, " + usd_text(totalCost) +
                               " spent" +
                               (haveStart ? ", differences " + fixed3(currentTotal) + " (it was " +
                                                fixed3(num(out["start"], "total")) + ")"
                                          : std::string()) +
                               ".");
        next.push_back(std::string("Show the user ") +
                       (out.contains("sheet") ? str(out, "sheet") : std::string("the pictures of the steps")) +
                       " and the measured differences of `final`; the steps' own before/after pictures are in each "
                       "step's fixDir.");
        next.push_back("To undo the whole run: checkpoint.restore {\"id\":\"" + startId +
                       "\"}. A later review.build_to goes on from the state the project is in now.");
        out["nextSteps"] = next;
        if (out.contains("dir")) {
            auto written =
                fs::write_text(fs::path_to_utf8(project_path(dir, str(out, "dir") + "/build.json")), dump_pretty(out));
            if (!written.ok()) {
                add_warning("Could not write " + str(out, "dir") + "/build.json: " + written.error().message);
                out["warnings"] = warnings;
            }
        }
        const std::string imageRel =
            out.contains("sheet") ? str(out, "sheet") : (haveStart ? currentPicture : std::string());
        if (!imageRel.empty())
            out["$image"] =
                Json::object({{"path", fs::path_to_utf8(project_path(dir, imageRel))}, {"mimeType", "image/png"}});
        return out;
    });
    // The critic's and the artist's calls bill the user (process when a model is a CLI agent), and the artist writes the project.
    declare_command_capabilities(
        registry, {{kCommand, CapabilitySet{Capability::Read, Capability::WriteProject, Capability::Process,
                                            Capability::Network, Capability::Spend}}});
}

}  // namespace fa::ai
