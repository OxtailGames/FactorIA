// The Image panel's "Inpaint selection..." and "Generate layer...": the same work as the commands image.inpaint and image.generate_layer
// (tools/ai/src/image_provider_commands.cpp), split so the editor never waits for the provider:
//   1. plan_image_edit   (the job's thread) reads the document, the selection and the configuration, resolves the provider;
//   2. run_image_edit    (the same thread) makes the call;
//   3. store_image_edit + ImageModel::add_provider_layer (main thread) write the picture and add the layer as ONE undo step.
// The picture is never added to another document than the one it was asked for. The price shown in the popup is worked out on a
// thread of its own when the popup opens (image_provider_estimate), the same planning without the call.

#include <algorithm>
#include <format>

#include "editor_internal.h"
#include "fa/ai/assets.h"
#include "fa/platform/app.h"
#include "image_ui.h"

namespace fa::editor {

namespace {

constexpr const char* kOfflineRoute = "Offline and free: assets.generate_texture, assets.rasterize_svg, or a svg / "
                                      "gradient / procedural layer (image.layer.add, docs IMAGES).";

}  // namespace

// Why the two actions are off, from the configuration: asked twice a second at most.
void Editor::image_provider_refresh() {
    ImageUi& u = image_;
    // ai.json is outside the project: a change there shows in the next frame, which the focus coming back draws.
    if (u.providerAt >= 0.0 && !files_due(u.providerAt, u.providerSeen, 0.5)) return;
    if (u.providerAt < 0.0) {
        u.providerAt = time_;
        u.providerSeen = files_revision();
    }
    // The project's AI settings may route images to another provider.
    ai::AiConfig cfg;
    if (auto resolved = ai_project_config()) {
        cfg = std::move(*resolved);
    } else {  // an invalid project file: the runs report it; the panel shows the editor's own routes meanwhile
        std::lock_guard<std::mutex> lock(aiMu_);
        cfg = aiConfig_.providers.empty() ? ai::default_config() : aiConfig_;
    }
    u.noGenerate.clear();
    u.noInpaint.clear();
    auto target = ai::resolve_asset_target(cfg, ai::MediaKind::Image);
    if (!target) {
        u.noGenerate = "No image provider is configured. Add one in AI Settings (ai.json, docs/AI_PROVIDERS.md, "
                       "\"Asset providers\"). ";
        u.noGenerate += kOfflineRoute;
        u.noInpaint = u.noGenerate;
        return;
    }
    if (!ai::asset_can_inpaint(*target->provider))
        u.noInpaint = "The image provider '" + target->provider->name +
                      "' cannot repaint part of a picture. Use the openai provider, or an asset-command whose argv has "
                      "{input} and {mask} "
                      "(docs/AI_PROVIDERS.md). " +
                      kOfflineRoute;
}

namespace {

// The price of a call as one sentence for the popup. The money is only ever an estimate from the provider's price list.
std::string estimate_sentence(const ai::AssetEstimate& e, const std::string& provider) {
    if (e.free) return "Free: " + e.basis;
    if (!e.usd)
        return "The price is not known" + (e.basis.empty() ? std::string() : " (" + e.basis + ")") +
               ". Set it in AI Settings or ai.json (assetPricing).";
    return "About " + ai::format_usd(*e.usd) + " with " + provider + " (" + e.basis +
           "), an estimate from the provider's price list" +
           (e.checked.empty() ? std::string() : " checked " + e.checked) + ", not an invoice.";
}

}  // namespace

// What "Make it" would cost, shown in the popup before the user clicks. Worked out on a thread when the popup opens (not every
// frame, not on the UI thread: planning reads the document, the style references and the price list); image_provider_estimate_poll
// takes the answer. Threading: this runs on the UI thread and only starts the thread (and joins an earlier one, which is a plan that
// has been running for a moment); the thread reads nothing of the editor (the configuration is copied in first) and writes only its
// ImageProviderEstimate, `done` last. The states the popup shows: pending (u.estimate set, not done: "Working out the price..."),
// ready (providerEstimate has the sentence) and failed (providerEstimateError says why the request would fail).
void Editor::image_provider_estimate(ImageModel& m) {
    ImageUi& u = image_;
    u.providerEstimate.clear();
    u.providerEstimateError.clear();
    u.estimate.reset();  // joins an earlier one
    Json args = Json::object({{"prompt", "estimate"}});
    if (m.has_selection()) args["selection"] = ImageModel::kSelectionName;
    if (m.animated() || m.frame_count() > 1) args["frame"] = m.frame();
    args["path"] = m.path();
    ai::ImageEditEnv env;
    env.projectDir = projectDir_;
    Result<ai::AiConfig> cfg = ai_project_config(true);  // read here: the thread must not call back into the editor
    env.load = [cfg]() -> Result<ai::AiConfig> { return cfg; };
    auto est = std::make_unique<ImageProviderEstimate>();
    est->doc = m.path();
    const bool inpaint = u.providerInpaint;
    ImageProviderEstimate* raw = est.get();
    est->thread = std::thread([raw, env, args, inpaint] {
        const AppWakeOnExit wake("image estimate");
        try {
            const ai::ImageEditPlan plan = ai::plan_image_edit(env, inpaint, args);
            raw->text = estimate_sentence(plan.cost, plan.provider.name);
            if (!plan.cost.free) raw->text += " Limits: AI Settings > Spending limits.";
        } catch (const CommandError& e) {
            raw->error = std::string(e.what()) + (e.hint.empty() ? std::string() : "\n" + e.hint);
        } catch (const std::exception& e) {
            raw->error = std::string("The estimate failed: ") + e.what();
        } catch (...) {
            raw->error = "The estimate failed.";
        }
        raw->done = true;
    });
    u.estimate = std::move(est);
}

// Takes the estimate once the thread has finished (every frame the popup is drawn; cheap).
void Editor::image_provider_estimate_poll(ImageModel& m) {
    ImageUi& u = image_;
    if (!u.estimate || !u.estimate->done.load()) return;
    if (u.estimate->thread.joinable()) u.estimate->thread.join();
    if (m.is_open() && m.path() == u.estimate->doc) {  // a result of another document is not this one's price
        u.providerEstimate = u.estimate->text;
        u.providerEstimateError = u.estimate->error;
    }
    u.estimate.reset();
}

// Starts the request. Nothing slow runs on the UI thread: the job's thread plans (the document, the style references and the price
// list are read there), takes the cost check and makes the call; what is wrong with the request comes back like any failure of the job
// (image_provider_poll shows it under the panel). Only the configuration is read here, because the thread must not call the editor.
void Editor::image_provider_start(ImageModel& m) {
    ImageUi& u = image_;
    u.providerError.clear();
    const bool inpaint = u.providerInpaint;
    Json args = Json::object({{"prompt", u.providerPrompt}});
    if (m.has_selection()) args["selection"] = ImageModel::kSelectionName;
    if (m.animated() || m.frame_count() > 1) args["frame"] = m.frame();
    args["path"] = m.path();
    ai::ImageEditEnv env;
    env.projectDir = projectDir_;
    Result<ai::AiConfig> cfg = ai_project_config(true);
    env.load = [cfg]() -> Result<ai::AiConfig> { return cfg; };
    auto job = std::make_unique<ImageProviderJob>();
    job->inpaint = inpaint;
    job->doc = m.path();
    job->shared = std::make_shared<ImageProviderShared>();
    job->startedAt = time_;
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
    u.job = std::move(job);
    u.providerAsk = false;
}

// The answer of the worker: stored and added when the document it was asked for is still the open one.
void Editor::image_provider_poll(ImageModel& m) {
    ImageUi& u = image_;
    ImageProviderJob* job = u.job.get();
    if (!job || !job->shared->done.load() || play_ != PlayState::Edit) return;
    if (job->thread.joinable()) job->thread.join();
    std::unique_ptr<ImageProviderJob> own = std::move(u.job);
    const std::string what = own->inpaint ? "Inpaint" : "Generated layer";
    if (!own->shared->result->ok()) {
        const Error& e = own->shared->result->error();  // (a request that could not be planned fails here too)
        u.providerError = what + " failed: " + e.message + (e.hint.empty() ? std::string() : "\n" + e.hint);
        notify(what + " failed: " + e.message, 2);
        return;
    }
    if (!m.is_open() || m.path() != own->doc) {
        notify(what + " for " + own->doc + " arrived, but " + (m.is_open() ? m.path() : std::string("no image")) +
                   " is open now: nothing was added. Open " + own->doc + " and ask again.",
               1);
        return;
    }
    ai::ImageEditEnv env;
    env.projectDir = projectDir_;
    try {
        const ai::ImageEditPlan& plan = *own->shared->plan;
        ai::ImageEditStored stored = ai::store_image_edit(env, plan, **own->shared->result);
        const ImageEditOutcome out =
            m.add_provider_layer(what + " (" + plan.layerName + ")", std::move(stored.addArgs));
        image_edited(out);
        if (out.ok) {
            std::string msg = "Added the provider layer '" + plan.layerName + "'.";
            for (const std::string& w : stored.warnings) msg += " " + w;
            for (const std::string& w : own->shared->warnings) msg += " " + w;
            if (own->shared->spentUsd > 0) msg += " About " + ai::format_usd(own->shared->spentUsd) + " (an estimate).";
            m.set_status(msg);
            project_files_changed();
        }
    } catch (const CommandError& e) {
        u.providerError = std::string(e.what()) + (e.hint.empty() ? std::string() : "\n" + e.hint);
        notify(std::string(e.what()), 2);
    }
}

// The two buttons, the prompt popup and the progress line. Called under the layer list's Add row.
void Editor::draw_image_provider(ImageModel& m) {
    ImageUi& u = image_;
    image_provider_refresh();
    image_provider_poll(m);
    const bool editable = play_ == PlayState::Edit;
    const bool busy = u.job != nullptr;
    auto action = [&](const char* label, const char* id, bool inpaint, const std::string& problem, bool needSelection) {
        std::string why = problem;
        if (why.empty() && needSelection && !m.has_selection())
            why = "Select the part to repaint first (the Rect, Ellipse, Polygon or Wand tool): the picture is made for "
                  "the selection and masked by it.";
        if (why.empty() && busy) why = "A picture is being made; wait for it or cancel it.";
        ImGui::BeginDisabled(!editable || !why.empty());
        if (ImGui::SmallButton(label)) {
            u.providerInpaint = inpaint;
            u.providerAsk = true;
            u.providerError.clear();
            image_provider_estimate(m);
        }
        at_track(id);
        ImGui::EndDisabled();
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled))
            ImGui::SetTooltip("%s", why.empty()
                                        ? (inpaint ? "Repaint the selection with the image provider (image.inpaint). "
                                                     "The result is a new provider layer masked by the selection."
                                                   : "Add a picture made by the image provider as a new layer "
                                                     "(image.generate_layer), masked by the selection if there is one.")
                                        : why.c_str());
    };
    action("Inpaint selection...", "img:provider:inpaint", true, u.noInpaint, true);
    ImGui::SameLine();
    action("Generate layer...", "img:provider:generate", false, u.noGenerate, false);

    if (u.providerAsk) {
        ImGui::OpenPopup("##imgprovider");
        u.providerAsk = false;
    }
    ImGui::SetNextWindowSize(ImVec2(420, 0), ImGuiCond_Appearing);
    if (ImGui::BeginPopupModal("##imgprovider", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        ImGui::TextUnformatted(u.providerInpaint ? "Inpaint the selection (image.inpaint)"
                                                 : "Generate a layer (image.generate_layer)");
        ImGui::TextWrapped("%s", u.providerInpaint ? "The picture and the selection go to the provider; what comes "
                                                     "back is a new provider layer masked by the selection."
                                                   : "The provider makes a picture; it becomes a new provider layer "
                                                     "(masked by the selection, if there is one).");
        image_provider_estimate_poll(m);
        if (u.estimate) {
            ImGui::TextDisabled("Working out the price...");
        } else if (!u.providerEstimate.empty()) {
            ImGui::TextWrapped("%s", u.providerEstimate.c_str());
            at_track("img:provider:estimate");
        } else if (!u.providerEstimateError.empty()) {
            ImGui::TextColored(ImVec4(1.0f, 0.55f, 0.45f, 1), "No estimate: %s", u.providerEstimateError.c_str());
            at_track("img:provider:estimate");
        }
        if (ImGui::IsWindowAppearing()) ImGui::SetKeyboardFocusHere();
        ImGui::InputTextMultiline("##prompt", &u.providerPrompt, ImVec2(400, 70));
        at_track("img:provider:prompt");
        if (!u.providerError.empty()) ImGui::TextColored(ImVec4(1.0f, 0.55f, 0.45f, 1), "%s", u.providerError.c_str());
        const bool ready = !u.providerPrompt.empty() && !busy;
        ImGui::BeginDisabled(!ready);
        if (ImGui::Button("Make it")) {
            image_provider_start(m);
            if (u.providerError.empty()) ImGui::CloseCurrentPopup();
        }
        at_track("img:provider:go");
        ImGui::SetItemTooltip(
            "Make the picture. When the estimate above is not free, this click is your approval of that cost.");
        ImGui::EndDisabled();
        ImGui::SameLine();
        if (ImGui::Button("Close")) ImGui::CloseCurrentPopup();
        ImGui::EndPopup();
    }
    if (u.job) {
        const std::string layer =
            u.job->shared->planned.load() ? " for '" + u.job->shared->plan->layerName + "'" : std::string();
        ImGui::TextDisabled("%s", std::format("{}{} ({} s)...", u.job->inpaint ? "Inpainting" : "Generating", layer,
                                              int(time_ - u.job->startedAt))
                                      .c_str());
        wake_in(1.0, "image edit");  // the seconds it has taken
        ImGui::SameLine();
        if (ImGui::SmallButton("Cancel")) u.job->shared->cancel = true;
        at_track("img:provider:cancel");
    } else if (!u.providerError.empty() && !ImGui::IsPopupOpen("##imgprovider")) {
        ImGui::TextColored(ImVec4(1.0f, 0.55f, 0.45f, 1), "%s", u.providerError.c_str());
        ImGui::SameLine();
        if (ImGui::SmallButton("Dismiss")) u.providerError.clear();
    }
}

}  // namespace fa::editor
