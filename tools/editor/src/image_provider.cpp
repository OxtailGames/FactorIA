// What the Image panel asks of an image provider: the same work as the commands image.inpaint and image.generate_layer
// (tools/ai/src/image_provider_commands.cpp), split so the editor never waits for the provider:
//   1. plan_image_edit   (the job's thread) reads the document, the selection and the configuration, resolves the provider;
//   2. run_image_edit    (the same thread) makes the call;
//   3. store_image_edit + ImageModel::add_provider_layer (main thread) write the picture and add the layer as ONE undo step.
// The picture is never added to another document than the one it was asked for. The price shown before is worked out on a
// thread of its own when the request is opened, the same planning without the call.
#include "image_provider.h"

#include <chrono>
#include <optional>
#include <vector>

#include "fa/ai/assets.h"
#include "fa/ai/image_provider.h"
#include "fa/platform/app.h"

namespace fa::editor {

using toolui::operator""_k;

// The thread touches only `shared`.
struct ImageProvider::Job {
    struct Shared {
        std::atomic<bool> cancel{false}, done{false}, planned{false};
        std::optional<ai::ImageEditPlan> plan;          // set before `planned` (and so before `done`)
        std::optional<Result<ai::AssetResult>> result;  // set before `done`
        std::vector<std::string> warnings;              // of the cost check; set before `done`
        double spentUsd = 0;  // the estimate that was counted for the call (0 for a free one or a failure)
    };
    bool inpaint = false;
    std::string doc;  // the document the picture is for: the answer is dropped if another one is open by then
    std::shared_ptr<Shared> shared = std::make_shared<Shared>();
    std::thread thread;
    double startedAt = 0;
    ~Job() {
        shared->cancel = true;
        if (thread.joinable()) thread.join();
    }
};

struct ImageProvider::Estimate {
    std::atomic<bool> done{false};
    std::string doc;          // the document it is for
    std::string text, error;  // set before `done`: the sentence to show, or why there is no estimate
    std::thread thread;
    ~Estimate() {
        if (thread.joinable()) thread.join();
    }
};

ImageProvider::ImageProvider(ImageProviderHooks hooks) : hooks_(std::move(hooks)) {}
ImageProvider::~ImageProvider() = default;

namespace {

constexpr const char* kOfflineRoute = "Offline and free: assets.generate_texture, assets.rasterize_svg, or a svg / "
                                      "gradient / procedural layer (image.layer.add, docs IMAGES).";

// The price of a call as one sentence for the popup. The money is only ever an estimate from the provider's price list.
std::string estimate_sentence(const ai::AssetEstimate& e, const std::string& provider) {
    if (e.free) return "Free: " + e.basis;
    if (!e.usd)
        return "The price is not known" + (e.basis.empty() ? std::string() : " (" + e.basis + ")") +
               ". Set it in Settings > AI > Assets or ai.json (assetPricing).";
    return "About " + ai::format_usd(*e.usd) + " with " + provider + " (" + e.basis +
           "), an estimate from the provider's price list" +
           (e.checked.empty() ? std::string() : " checked " + e.checked) + ", not an invoice.";
}

Json request(const ImageModel& m, const std::string& prompt) {
    Json args = Json::object({{"prompt", prompt}});
    if (m.has_selection()) args["selection"] = ImageModel::kSelectionName;
    if (m.animated() || m.frame_count() > 1) args["frame"] = m.frame();
    args["path"] = m.path();
    return args;
}

}  // namespace

void ImageProvider::refresh() {
    if (!hooks_.due()) return;
    ai::AiConfig cfg;
    if (auto resolved = hooks_.projectConfig(false))
        cfg = std::move(*resolved);
    else  // an invalid project file: the runs report it; the panel shows the editor's own routes meanwhile
        cfg = hooks_.editorConfig();
    noGenerate_.clear();
    noInpaint_.clear();
    auto target = ai::resolve_asset_target(cfg, ai::MediaKind::Image);
    if (!target) {
        noGenerate_ =
            "No image provider is configured. Add one in Settings > AI > Assets (ai.json, docs/AI_PROVIDERS.md, "
            "\"Asset providers\"). ";
        noGenerate_ += kOfflineRoute;
        noInpaint_ = noGenerate_;
        return;
    }
    if (!ai::asset_can_inpaint(*target->provider))
        noInpaint_ = "The image provider '" + target->provider->name +
                     "' cannot repaint part of a picture. Use the openai provider, or an asset-command whose argv has "
                     "{input} and {mask} "
                     "(docs/AI_PROVIDERS.md). " +
                     kOfflineRoute;
}

// Planning reads the document, the style references and the price list: not work for the UI thread. The configuration is
// read here, because the thread must not call back into the editor.
void ImageProvider::ask(ImageModel& m, bool inpaint) {
    inpaint_ = inpaint;
    error_.clear();
    estimateText_.clear();
    estimateError_.clear();
    estimate_.reset();  // joins an earlier one
    const Json args = request(m, "estimate");
    ai::ImageEditEnv env;
    env.projectDir = hooks_.projectDir();
    Result<ai::AiConfig> cfg = hooks_.projectConfig(true);
    env.load = [cfg]() -> Result<ai::AiConfig> { return cfg; };
    auto est = std::make_unique<Estimate>();
    est->doc = m.path();
    Estimate* raw = est.get();
    est->thread = std::thread([raw, env, args, inpaint] {
        const AppWakeOnExit wake("image estimate");
        try {
            const ai::ImageEditPlan plan = ai::plan_image_edit(env, inpaint, args);
            raw->text = estimate_sentence(plan.cost, plan.provider.name);
            if (!plan.cost.free) raw->text += " Limits: Settings > AI > Assets, Spending limits.";
        } catch (const CommandError& e) {
            raw->error = std::string(e.what()) + (e.hint.empty() ? std::string() : "\n" + e.hint);
        } catch (const std::exception& e) {
            raw->error = std::string("The estimate failed: ") + e.what();
        } catch (...) {
            raw->error = "The estimate failed.";
        }
        raw->done = true;
    });
    estimate_ = std::move(est);
}

// Nothing slow runs on the UI thread: the job's thread plans (the document, the style references and the price
// list are read there), takes the cost check and makes the call; what is wrong with the request comes back like any failure of the job
// (poll() keeps it in error()). Only the configuration is read here, because the thread must not call the editor.
void ImageProvider::start(ImageModel& m) {
    if (job_ || prompt.empty()) return;
    error_.clear();
    const bool inpaint = inpaint_;
    const Json args = request(m, prompt);
    ai::ImageEditEnv env;
    env.projectDir = hooks_.projectDir();
    Result<ai::AiConfig> cfg = hooks_.projectConfig(true);
    env.load = [cfg]() -> Result<ai::AiConfig> { return cfg; };
    auto job = std::make_unique<Job>();
    job->inpaint = inpaint;
    job->doc = m.path();
    job->startedAt = hooks_.now();
    // "Make it" in a popup that showed the estimate is the user's yes (no second question); the limits still hold. The cost check takes
    // the cross-process lock of the day total, so it runs on this thread and not on the UI thread.
    job->thread = std::thread([shared = job->shared, env, inpaint, args] {
        const AppWakeOnExit wake("image edit");
        try {
            const ai::AssetRunScope run(
                kImagePanelRun);  // the panel's own run (spending total), not the process's shared one
            shared->plan.emplace(ai::plan_image_edit(env, inpaint, args));
            shared->planned = true;
            const ai::ImageEditPlan& plan = *shared->plan;
            // userApproved: this click is the person's yes, whatever approver the registries of the AI runs have installed
            ai::AssetCostGuard guard = ai::begin_image_edit_cost(plan, env, false, &shared->cancel, true);
            if (!guard.go()) {
                shared->result.emplace(
                    make_error("The call needs your approval and was not made.", "Click Make it again."));
            } else {
                auto made = ai::run_image_edit(plan, ai::ProviderRuntime{}, &shared->cancel);
                if (made) guard.commit();
                shared->warnings = guard.warnings();
                shared->spentUsd = made && plan.cost.usd ? *plan.cost.usd : 0.0;
                shared->result.emplace(std::move(made));
            }
        } catch (const CommandError& e) {
            shared->result.emplace(make_error(e.what(), e.hint));
        } catch (const std::exception& e) {
            shared->result.emplace(
                make_error(std::string("The request failed: ") + e.what(),
                           "Try again; if it keeps failing, check the provider with ai.providers (action doctor)."));
        } catch (...) {
            shared->result.emplace(
                make_error("The request failed for a reason that was not reported.",
                           "Try again; if it keeps failing, check the provider with ai.providers (action doctor)."));
        }
        shared->done = true;
    });
    job_ = std::move(job);
}

std::string ImageProvider::job_layer() const {
    return job_ && job_->shared->planned.load() ? job_->shared->plan->layerName : std::string();
}

int ImageProvider::seconds() const { return job_ ? static_cast<int>(hooks_.now() - job_->startedAt) : 0; }

bool ImageProvider::job_inpaint() const { return job_ && job_->inpaint; }

void ImageProvider::cancel() {
    if (job_) job_->shared->cancel = true;
}

bool ImageProvider::poll(ImageModel& m, bool editable) {
    bool changed = false;
    if (estimate_ && estimate_->done.load()) {
        if (estimate_->thread.joinable()) estimate_->thread.join();
        if (m.is_open() && m.path() == estimate_->doc) {  // a result of another document is not this one's price
            estimateText_ = estimate_->text;
            estimateError_ = estimate_->error;
        }
        estimate_.reset();
        changed = true;
    }
    if (!job_ || !job_->shared->done.load() || !editable) return changed;
    if (job_->thread.joinable()) job_->thread.join();
    const std::unique_ptr<Job> own = std::move(job_);
    const std::string what = own->inpaint ? "Inpaint" : "Generated layer";
    if (!own->shared->result->ok()) {
        const Error& e = own->shared->result->error();  // (a request that could not be planned fails here too)
        error_ = what + " failed: " + e.message + (e.hint.empty() ? std::string() : "\n" + e.hint);
        hooks_.notify(toolui::Text("editor.image_provider.say.failed"_k, Json{{"what", what}, {"e", e.message}}), 2);
        return true;
    }
    if (!m.is_open() || m.path() != own->doc) {
        const Json args{{"what", what}, {"doc", own->doc}, {"open", m.is_open() ? m.path() : std::string()}};
        hooks_.notify(toolui::Text(m.is_open() ? toolui::TextKey("editor.image.say.arrivedOther"_k)
                                               : toolui::TextKey("editor.image.say.arrivedNone"_k),
                                   args),
                      1);
        return true;
    }
    ai::ImageEditEnv env;
    env.projectDir = hooks_.projectDir();
    try {
        const ai::ImageEditPlan& plan = *own->shared->plan;
        ai::ImageEditStored stored = ai::store_image_edit(env, plan, **own->shared->result);
        const ImageEditOutcome out =
            m.add_provider_layer(what + " (" + plan.layerName + ")", std::move(stored.addArgs));
        hooks_.edited(out);
        if (out.ok) {
            std::string msg = "Added the provider layer '" + plan.layerName + "'.";
            for (const std::string& w : stored.warnings) msg += " " + w;
            for (const std::string& w : own->shared->warnings) msg += " " + w;
            if (own->shared->spentUsd > 0) msg += " About " + ai::format_usd(own->shared->spentUsd) + " (an estimate).";
            m.set_status(msg);
            hooks_.filesChanged();
        }
    } catch (const CommandError& e) {
        error_ = std::string(e.what()) + (e.hint.empty() ? std::string() : "\n" + e.hint);
        hooks_.notify(toolui::literal_text(std::string(e.what())), 2);
    }
    return true;
}

}  // namespace fa::editor
