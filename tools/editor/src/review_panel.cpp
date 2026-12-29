// Review sheets (AI > Review...; docs/EDITOR.md "Review sheets"): the sheets review.sheet made (.factoria/review/), shown inside the
// assistant's panel (review_view.cpp) and picked with the keyboard or the mouse. The reader thread (review_loader.h) lists the sheets,
// reads manifests and decodes pictures; the UI thread uploads at most one picture a frame and frees the textures it stopped drawing. A pick is the command itself (review.pick, or assets.pick for a sheet
// of asset candidates) through the engine's registry, exactly what the AI or the Console would call. The Level generator's "Sheet of
// N seeds" runs review.sheet in a child process (child_command_job.h) and opens its sheet here; picking one brings the seed back.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <format>

#include "editor_internal.h"
#include "fa/tooling/review.h"
#include "shell.h"
#include "ui_backend.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

namespace {

constexpr double kSeedsTimeoutSeconds = 1800;  // a safety net: N levels at the default work cap take seconds
constexpr double kPickTimeoutSeconds =
    300;  // a safety net: a pick moves a few files (about a second of retries each on Windows)

// A string member of untrusted JSON (a command result, a manifest): "" when it is missing or not a string (Json::value would throw).
std::string json_text(const Json& j, const char* key) {
    if (!j.is_object()) return {};
    const auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// A project-relative path from a manifest, or "" when it would leave its folder (a hand-edited manifest is not trusted).
std::string safe_rel(const std::string& rel) {
    if (rel.empty() || fs::is_absolute(rel)) return {};
    return fs::normalize(rel);
}

}  // namespace

// ----------------------------------------------------------------------------------------------------------------- state --
void Editor::open_review(const std::string& sheet, bool focus) {
    review_.show = true;
    if (focus) review_.focus = true;
    review_.listDirty = true;
    aiReviewsShown_ = false;  // one view at a time in the panel
    if (!sheet.empty()) {
        review_show_sheet(sheet);
        review_.tab = 0;
    }
    open_panel("ai");
    if (shell_) shell_->ui().invalidate();
    wake_in(0.0, "sheets");
}

void Editor::open_review_at(const std::string& sheet, int n) {
    open_review(sheet);
    if (n <= 0) return;
    review_.askN = n;
    if (review_.sheet && review_.sheetId == sheet) review_ask_waiting();
}

// The number chosen in the conversation, once its sheet is read: selected, and asked for unless the sheet takes no pick.
void Editor::review_ask_waiting() {
    const int n = std::exchange(review_.askN, 0);
    if (!review_.sheet || !review_.sheet->item(n)) return;
    review_.selected = n;
    if (review_.sheet->is_picked() || !review_superseded_by(review_.superseded, *review_.sheet).empty()) return;
    if (!reviewPickJob_.running() && !review_.pickPending) review_request_pick(n);
}

void Editor::review_show_sheet(const std::string& id) {
    if (id == review_.sheetId && (review_.sheet || review_.sheetLoading)) return;
    review_release_textures();  // the pictures of the sheet shown before are not kept
    review_.sheetId = id;
    review_.sheet.reset();
    review_.sheetError.clear();
    review_.selected = 0;
    review_.askN = 0;
    review_.zoom = 0;
    review_.compareA = 1;
    review_.compareB = 2;
    review_.pickMessage.clear();
    review_.pickLines.clear();
    review_.pickBad = false;
    ++review_.sheetGen;
    reviewLoader_.drop_pictures();
    review_.uploads.clear();
    if (id.empty() || projectDir_.empty()) return;
    review_.sheetLoading = true;
    reviewLoader_.request_sheet(projectDir_, id, review_.sheetGen);
}

void Editor::review_release_textures() {
    for (auto& [key, slot] : review_.textures) {
        (void)key;
        if (slot.tex.image || slot.tex.view) reviewGraveyard_.push_back({slot.tex.image, slot.tex.view, uiFrame_});
    }
    review_.textures.clear();
}

void Editor::review_end_pick_for_shutdown(bool editorStays) {
    if (reviewPickJob_.wait_for(kReviewPickShutdownSeconds)) return;
    const std::string sheet = review_.pickSheet ? review_.pickSheet->id : std::string("(unknown)");
    const std::string command = review_.pickPlan.command.empty() ? reviewPickJob_.command() : review_.pickPlan.command;
    std::string args = review_.pickPlan.args.dump();
    if (args.size() > 400) args = args.substr(0, 400) + "...";
    reviewPickJob_.cancel();
    reviewPickJob_.wait();
    FA_WARN("editor",
            "The pick {} {} did not finish within {:.0f} s and its process was killed; it may be half applied (files "
            "moved, the sheet not answered): "
            "review.info {} tells where it stands. Arguments: {}",
            command, sheet, kReviewPickShutdownSeconds, sheet, args);
    if (editorStays)
        notify("The pick of " + sheet + " did not finish and was stopped; it may be half applied. Run review.info " +
                   sheet + " to see where it stands.",
               2);
}

void Editor::reset_review_state() {
    reviewSeedsJob_
        .cancel();  // the child is killed: a sheet it did not finish is never listed (review.sheet writes its manifest last)
    reviewSeedsJob_.wait();
    (void)reviewSeedsJob_.take_result();
    // A pick is given time to finish (about a second normally; killing it midway could leave its files moved and the sheet not yet
    // answered). One that hangs (a file held open elsewhere for good) has its child killed after kReviewPickShutdownSeconds, so closing or
    // switching projects never waits minutes; review.info then still shows the sheet unanswered. Its result is dropped with the rest of
    // this project's window state.
    review_end_pick_for_shutdown(true);
    (void)reviewPickJob_.take_result();
    {
        std::lock_guard<std::mutex> lock(
            reviewInboxMu_);  // sheets an AI of the old project made are not offered in the new one
        reviewInbox_.clear();
    }
    reviewLoader_.stop();  // joins the reader; what it had read is dropped
    review_release_textures();
    for (const ReviewDeadTexture& d : reviewGraveyard_) ui::destroy_texture(d.image, d.view);
    reviewGraveyard_.clear();
    const std::uint64_t gen = review_.gen + 1, sheetGen = review_.sheetGen + 1;
    const int seeds = review_.seedsCount;
    review_ = ReviewUi{};
    review_.gen = gen;
    review_.sheetGen = sheetGen;
    review_.seedsCount = seeds;
}

const ReviewTextureSlot& Editor::review_texture(const std::string& key, const stdfs::path& file, int maxSide,
                                                bool projectFile) {
    auto [it, added] = review_.textures.try_emplace(key);
    ReviewTextureSlot& slot = it->second;
    slot.usedBuild = review_.build;
    if (added) reviewLoader_.request_picture(projectDir_, key, file, maxSide, projectFile, review_.sheetGen);
    return slot;
}

void Editor::review_announce_sheet(const std::string& sheet, const std::string& label, const std::string& slot,
                                   const std::string& who, const std::string& chat) {
    review_.listDirty = true;
    if (sheet.empty()) return;
    // The chat whose run made it shows it too, once its thumbnails' names are read (poll_review).
    if (!chat.empty() && !projectDir_.empty()) {
        ++review_.blockRequests;
        reviewLoader_.request_block(projectDir_, sheet, chat, review_.gen);
    }
    // A toast: the person may be typing elsewhere. The button opens the sheet in the assistant's panel.
    const std::string text = !slot.empty() ? who + " made candidates for " + slot + " on the review sheet " + sheet +
                                                 ": look at them and pick the one that becomes " + slot + "."
                                           : who + " made the review sheet " + sheet +
                                                 (label.empty() ? std::string() : " (\"" + label + "\")") +
                                                 ": look at it and pick a number.";
    notify_action(text, "Open in Review", [this, sheet] { open_review(sheet); }, "review:open-announced");
}

// ------------------------------------------------------------------------------------------------------------ every frame --
void Editor::poll_review() {
    bool changed = false;
    // The sheets came into the panel: read the folder again.
    if (review_.show && !review_.wasShown) review_.listDirty = true;
    review_.wasShown = review_.show;
    // The listing reads up to 200 small manifests: on the reader thread, when the view opens or something changed.
    if (review_.show && review_.listDirty && engine_ && !projectDir_.empty()) {
        review_.listDirty = false;
        review_.listLoading = true;
        changed = true;
        reviewLoader_.request_list(projectDir_, review_.gen);
    }
    // The Level generator's sheet of seeds.
    if (std::optional<ChildCommandOutcome> done = reviewSeedsJob_.take_result()) {
        if (done->cancelled) {
            levelGenUi_.message = "The sheet of seeds was cancelled; no sheet was made.";
            levelGenUi_.messageBad = false;
        } else if (!done->ok) {
            levelGenUi_.message = "Could not make the sheet of seeds: " + done->error +
                                  (done->hint.empty() ? std::string() : " " + done->hint);
            levelGenUi_.messageBad = true;
        } else {
            const auto s = done->value.find("sheet");
            const std::string id = s != done->value.end() && s->is_string() ? s->get<std::string>() : std::string();
            levelGenUi_.message =
                "Made " + id +
                ": pick the level you like in the assistant's sheets (1-9 or the arrows, then Enter); the "
                "Level generator section then shows that seed.";
            levelGenUi_.messageBad = false;
            if (!id.empty()) open_review(id);
        }
        changed = true;
    }
    // Sheets the AI made with its own commands on its thread (assets.generate_image with a count).
    std::vector<ReviewAnnounce> announced;
    {
        std::lock_guard<std::mutex> lock(reviewInboxMu_);
        announced.swap(reviewInbox_);
    }
    for (const ReviewAnnounce& a : announced)
        if (a.project == projectDir_)
            review_announce_sheet(a.sheet, a.label, a.slot, "The AI",
                                  a.chat);  // (another project's sheet is not offered here)
    // A pick that finished in its child process.
    if (std::optional<ChildCommandOutcome> done = reviewPickJob_.take_result()) {
        review_finish_pick(*done);
        changed = true;
    }
    // A command changed the sheet shown (the AI picked it, review.cleanup ran): read its manifest again.
    if (review_.sheetDirty && review_.show && !review_.sheetId.empty() && !review_.sheetLoading &&
        !projectDir_.empty()) {
        review_.sheetDirty = false;
        review_.sheetLoading = true;
        changed = true;
        reviewLoader_.request_sheet(projectDir_, review_.sheetId, review_.sheetGen);
    }
    // A pick that waited for the reader to close a candidate's file: the sheet, number and arguments confirmed then (review_.pickSheet,
    // pickPlan), whatever the window shows now.
    if (review_.pickPending && !reviewLoader_.reading_project_file()) {
        review_start_pick();
        changed = true;
    }
    // What the reader finished.
    for (ReviewLoaded& r : reviewLoader_.take()) {
        changed = true;
        switch (r.kind) {
            case ReviewLoaded::Kind::List:
                if (r.gen != review_.gen) break;
                review_.listLoading = false;
                review_.listLoaded = true;
                review_.listError = r.error;
                review_.rows = std::move(r.rows);
                review_.history = std::move(r.history);
                review_.superseded = review_superseded(review_.rows);  // once per listing, not per row per frame
                if (review_.sheetId.empty() && !review_.rows.empty() && review_.show)
                    review_show_sheet(review_.rows.front().id);
                break;
            case ReviewLoaded::Kind::Block: {
                if (r.gen != review_.gen) break;
                --review_.blockRequests;
                AiChat* chat = chat_.find(r.key);
                if (!chat || !r.error.empty()) break;  // the toast stands
                const ReviewSheetView made = review_sheet_view(r.manifest);
                if (std::any_of(chat->items.begin(), chat->items.end(),
                                [&](const ChatItem& c) { return c.sheet == r.sheet; }))
                    break;
                ChatItem item;
                item.kind = ChatItem::Kind::Info;
                item.sheet = r.sheet;
                item.images = review_block_pictures(made);
                item.text = "Review sheet " + r.sheet +
                            (made.label.empty() ? std::string() : " (\"" + made.label + "\")") +
                            ": choose a number to pick it.";
                chat->items.push_back(std::move(item));
                chat->scrollDown = true;
                break;
            }
            case ReviewLoaded::Kind::Sheet: {
                if (r.gen != review_.sheetGen || r.sheet != review_.sheetId) break;
                review_.sheetLoading = false;
                if (!r.error.empty()) {
                    review_.sheetError = r.error;
                    review_.sheet.reset();
                    break;
                }
                review_.sheetError.clear();
                review_.sheet = review_sheet_view(r.manifest);
                const int count = int(review_.sheet->items.size());
                if (review_.selected < 1 || review_.selected > count)
                    review_.selected = review_.sheet->is_picked() ? review_.sheet->picked_n() : (count > 0 ? 1 : 0);
                review_.compareA = std::clamp(review_.compareA, 1, std::max(1, count));
                review_.compareB = std::clamp(review_.compareB, 1, std::max(1, count));
                review_ask_waiting();
                break;
            }
            case ReviewLoaded::Kind::Picture:
                if (r.gen != review_.sheetGen) break;
                review_.uploads.push_back(std::move(r));
                break;
        }
    }
    // One upload a frame: a big sheet never stalls a frame with several textures at once.
    if (!review_.uploads.empty()) {
        changed = true;
        ReviewLoaded up = std::move(review_.uploads.front());
        review_.uploads.pop_front();
        auto it = review_.textures.find(up.key);
        if (it != review_.textures.end() && !it->second.tex.view) {
            ReviewTextureSlot& slot = it->second;
            if (!up.error.empty() || up.picture.empty()) {
                slot.error = up.error.empty() ? std::string("the picture is empty") : up.error;
                slot.tex.failed = true;
            } else if (ui::make_texture(up.picture.width, up.picture.height, up.picture.rgba.data(), slot.tex.image,
                                        slot.tex.view)) {
                slot.tex.w = up.picture.width;
                slot.tex.h = up.picture.height;
            } else {
                slot.error = "the picture could not be uploaded to the GPU";
                slot.tex.failed = true;
            }
        }
    }
    // The view is closed or behind another panel: its pictures are freed...
    const bool seen = review_.show && shell_ && shell_->shown("ai") && !shell_->stage();
    if (!seen && !review_.textures.empty()) {
        review_release_textures();
        changed = true;
    }
    // ...a few frames later, once no frame in flight draws them (the panel is built again before that).
    for (std::size_t i = 0; i < reviewGraveyard_.size();) {
        if (reviewGraveyard_[i].frame + 4 < uiFrame_) {
            ui::destroy_texture(reviewGraveyard_[i].image, reviewGraveyard_[i].view);
            reviewGraveyard_.erase(reviewGraveyard_.begin() + std::ptrdiff_t(i));
        } else {
            ++i;
        }
    }
    if (changed && shell_) {
        shell_->ui().invalidate();
        wake_in(0.0, "sheets");
    }
    // Frames for what is still on its way.
    bool waiting = !reviewGraveyard_.empty();
    if (seen) {
        waiting =
            waiting || review_.listLoading || review_.sheetLoading || !review_.uploads.empty() || review_.pickPending;
        for (const auto& [key, slot] : review_.textures) waiting = waiting || (!slot.tex.view && slot.error.empty());
    }
    waiting = waiting || review_.blockRequests > 0;  // the conversation waits for a sheet's thumbnails
    if (waiting) wake_in(0.02, "sheets");
    // The keyboard goes to the thumbnails once there is a picture to put them on.
    if (seen && review_.focus && review_.sheet) {
        const auto it = review_.textures.find("sheet");
        if (it != review_.textures.end() && it->second.tex.view) {
            shell_->ui().invalidate();
            wake_in(0.0, "sheets");
        }
    }
}

// ------------------------------------------------------------------------------------------------------------------ pick --
ReviewPickPlan Editor::review_plan_for(const ReviewSheetView& sheet, int n, bool drop, const std::string& note) const {
    ReviewPickPlan plan = review_pick_plan(sheet, n, drop, note);
    if (!plan.error.empty()) return plan;
    if (reviewPickJob_.running() || review_.pickPending)
        plan.error = "A pick is running: wait for it to finish.";
    else if (const std::string newest = review_superseded_by(review_.superseded, sheet); !newest.empty())
        plan.error = "Superseded by " + newest + ", a newer sheet of candidates for " + sheet.slot +
                     ": only the newest one can be picked, so this one is read-only. Open " + newest + " to choose.";
    return plan;
}

void Editor::review_request_pick(int n) {
    if (!review_.sheet) return;
    const ReviewPickPlan plan = review_plan_for(*review_.sheet, n, true, std::string());
    if (!plan.error.empty()) {
        review_.pickMessage = plan.error;
        review_.pickBad = true;
        review_.pickLines.clear();
    } else {
        review_.confirmN = n;
        review_.keepFiles = false;
        review_.note.clear();
        review_.confirmOpen = true;
    }
    if (shell_) shell_->ui().invalidate();
}

void Editor::review_do_pick() {
    if (!engine_ || !review_.sheet || reviewPickJob_.running() || review_.pickPending) return;
    const ReviewSheetView sheet =
        *review_.sheet;  // a copy: the view can show another sheet while the pick waits or runs
    const ReviewPickPlan plan = review_plan_for(sheet, review_.confirmN, !review_.keepFiles, review_.note);
    review_.pickLines.clear();
    if (!plan.error.empty()) {
        review_.pickMessage = plan.error;
        review_.pickBad = true;
        return;
    }
    // A sheet of asset candidates is answered by assets.pick (it puts the picked file into the slot). Never review.pick instead: that
    // command refuses such a sheet, and would not fill the slot. Both run in the child factoria, which has every command (assets.pick is
    // an AI module command: the editor's own registry does not hold it); a factoria without it answers unknown_command.
    // What was confirmed is kept: a pick that has to wait for the reader answers this sheet and number even if the view moves on.
    review_.pickSheet = sheet;
    review_.pickPlan = plan;
    review_.pickN = review_.confirmN;
    // Windows cannot move a file another thread holds open: the reader forgets the candidates' own pictures it has not opened yet
    // (their slots go too, so they are asked again after the pick instead of saying "Loading..." for good) and the Compare view
    // shows thumbnails while the pick waits or runs.
    for (const std::string& key : reviewLoader_.drop_project_files()) {
        auto it = review_.textures.find(key);
        if (it != review_.textures.end() && !it->second.tex.view && it->second.error.empty())
            review_.textures.erase(it);
    }
    if (reviewLoader_.reading_project_file()) {
        review_.pickPending = true;  // poll_review starts it once the reader closed the file
        review_.pickMessage = std::format("Picking #{} of {}... (waiting for the editor to let go of the files)",
                                          review_.pickN, sheet.id);
        review_.pickBad = false;
        return;
    }
    review_start_pick();
}

void Editor::review_start_pick() {
    review_.pickPending = false;
    if (!review_.pickSheet || reviewPickJob_.running()) return;
    // In a child factoria, never on the UI thread: a pick reads manifests, moves files (retrying a busy one for about a second on
    // Windows) and writes the manifest (assets.pick also assets.json). It is the command itself, exactly what the AI would call.
    reviewPickJob_.start(stdfs::path(projectDir_), review_.pickPlan.command, review_.pickPlan.args,
                         kPickTimeoutSeconds);
    review_.pickMessage = std::format("Picking #{} of {}...", review_.pickN, review_.pickSheet->id);
    review_.pickBad = false;
}

void Editor::review_finish_pick(const ChildCommandOutcome& done) {
    if (!review_.pickSheet) return;  // the project changed while it ran
    const ReviewSheetView sheet = std::move(*review_.pickSheet);
    review_.pickSheet.reset();
    const ReviewPickPlan plan = std::move(review_.pickPlan);
    const int n = review_.pickN;
    review_.pickLines.clear();
    // The editor reacts as to any command (the Project panel reads the folder again, the window its sheets).
    CommandResult r;
    r.ok = done.ok;
    if (done.ok)
        r.result = done.value;
    else
        r.error = Json{{"code", done.code}, {"message", done.error}, {"hint", done.hint}};
    after_command(plan.command, plan.args, r);
    review_.listDirty = true;
    review_.sheetDirty = true;
    if (!done.ok) {
        if (done.code == "busy")
            review_.pickMessage = "Nothing was picked: a file of this sheet is open in another program, or another "
                                  "program is changing the "
                                  "review sheets right now. Close it and try again." +
                                  (done.error.empty() ? std::string() : " (" + done.error + ")");
        else if (done.code == "unknown_command")
            review_.pickMessage =
                "Nothing was picked: picking from this sheet needs the command " + plan.command +
                ", which the factoria tool next to "
                "the editor does not have. Update FactorIA, or ask the AI that made the sheet to finish the choice.";
        else if (done.code == "superseded")
            review_.pickMessage = "Nothing was picked: a newer sheet of candidates for " + sheet.slot +
                                  " replaced this one. " + done.error +
                                  (done.hint.empty() ? std::string() : " " + done.hint);
        else
            review_.pickMessage =
                "The pick failed: " + done.error + (done.hint.empty() ? std::string() : " " + done.hint);
        review_.pickBad = true;
        notify(review_.pickMessage, 2);
        return;
    }
    const Json& res = done.value;
    int moved = 0;
    if (const auto d = res.find("dropped"); d != res.end() && d->is_array())
        for (const Json& f : *d) {
            if (!f.is_object()) continue;
            const std::string from = json_text(f, "from"), to = json_text(f, "to");
            review_.pickLines.push_back("moved " + from + " -> " + to);
            ++moved;
        }
    if (const auto w = res.find("warnings"); w != res.end() && w->is_array())
        for (const Json& line : *w)
            if (line.is_string()) review_.pickLines.push_back(line.get<std::string>());
    const ReviewItemView* item = sheet.item(n);
    review_.pickMessage = std::format("Picked #{} \"{}\" of {}.", n, item ? item->label : std::string(), sheet.id);
    if (plan.command == "assets.pick") {
        review_.pickMessage += " It is now the asset of " + sheet.slot + ".";
        // The slot's file changed in the child: the scene shows the new picture now, not at the next poll of the files (whose time
        // can match the old file's on a coarse clock). assets.json is re-read by fa::assets::manifest() when it changes on disk.
        std::string slot = json_text(res, "slot");
        if (slot.empty()) slot = sheet.slot;
        if (const std::string rel = safe_rel(slot); !rel.empty() && engine_ && engine_->renderer()) {
            engine_->renderer()->reload_asset(rel);
            scenePicture_.touch();
        }
    }
    if (moved > 0)
        review_.pickMessage +=
            std::format(" {} file(s) moved to {}/{}/ (moving one back undoes it).", moved, sheet.dropDir, sheet.id);
    review_.pickBad = false;
    notify(review_.pickMessage);
    // A sheet of level seeds: the Level generator shows the picked level (its sample, size, options and seed).
    if (sheet.kind == "levelSeeds") {
        LevelGenOptions o = levelGenUi_.options;
        if (review_level_options_from_pick(res, sheet.meta, o)) {
            const bool sampleChanged =
                o.sampleFile != levelGenUi_.options.sampleFile || o.sampleEntity != levelGenUi_.options.sampleEntity;
            const LevelGenCaller call = level_gen_caller();
            if (sampleChanged)
                levelGenUi_.session.clear(call);
            else if (levelGenUi_.session.running())
                levelGenUi_.session.cancel(call);
            levelGenUi_.options = o;
            levelGenUi_.sampleStale = true;
            open_level_section("levelGen");
            levelGenUi_.session.start(levelGenUi_.options, call);
            levelGenUi_.message = std::format("Seed {} from {} (#{}).", static_cast<long long>(o.seed), sheet.id, n);
            levelGenUi_.messageBad = false;
            const auto scene = sheet.meta.find("sampleScene");
            if (o.sampleFile.empty() && scene != sheet.meta.end() && scene->is_string() &&
                fs::normalize(scene->get<std::string>()) != fs::normalize(scenePath_)) {
                levelGenUi_.message += " Its sample '" + o.sampleEntity + "' is in " + scene->get<std::string>() +
                                       ": open that scene to generate it here.";
                levelGenUi_.messageBad = true;
            }
        }
    }
}

void Editor::start_level_seeds_sheet() {
    if (!engine_ || reviewSeedsJob_.running()) return;
    std::string scene;
    if (levelGenUi_.options.sampleFile.empty()) {
        if (has_unsaved_scene()) {
            levelGenUi_.message = "Save the scene first: the sheet of seeds is made from the project as saved on disk, "
                                  "and the sample entity is in this scene.";
            levelGenUi_.messageBad = true;
            return;
        }
        scene = scenePath_;
    }
    Result<Json> args = review_level_seeds_args(levelGenUi_.options, review_.seedsCount, scene);
    if (!args.ok()) {
        levelGenUi_.message =
            args.error().message + (args.error().hint.empty() ? std::string() : " " + args.error().hint);
        levelGenUi_.messageBad = true;
        return;
    }
    // In a child process: N levels take seconds, and review.sheet sets the process-wide project root while it works.
    reviewSeedsJob_.start(stdfs::path(projectDir_), "review.sheet", *args, kSeedsTimeoutSeconds);
    levelGenUi_.message =
        std::format("Making a sheet of {} seeds from seed {}... it opens in the assistant panel when it is done.",
                    review_.seedsCount, static_cast<long long>(levelGenUi_.options.seed));
    levelGenUi_.messageBad = false;
}

// ------------------------------------------------------------------------------------------------------------------ view --
void Editor::close_review() {
    if (!review_.show) return;
    review_.show = false;
    if (shell_) shell_->ui().invalidate();
}

void Editor::declare_review_view(toolui::Ui& ui) {
    ++review_.build;
    ReviewViewHost host;
    host.picture = [this](const std::string& key, const stdfs::path& file, int maxSide, bool projectFile, bool read) {
        const ReviewTextureSlot* slot = nullptr;
        if (read) {
            slot = &review_texture(key, file, maxSide, projectFile);
        } else if (auto it = review_.textures.find(key); it != review_.textures.end()) {
            it->second.usedBuild = review_.build;
            slot = &it->second;
        }
        ReviewPicture p;
        if (!slot) return p;
        p.view = slot->tex.view;
        p.width = float(slot->tex.w);
        p.height = float(slot->tex.h);
        p.error = slot->error;
        return p;
    };
    host.refusal = [this](int n) {
        return review_.sheet ? review_plan_for(*review_.sheet, n, true, std::string()).error : std::string();
    };
    host.show = [this](const std::string& id) {
        review_show_sheet(id);
        shell_->ui().invalidate();
    };
    host.pick = [this](int n) { review_request_pick(n); };
    host.refresh = [this] {
        review_.listDirty = true;
        wake_in(0.0, "sheets");
    };
    host.back = [this] { close_review(); };
    review_.pickBusy = reviewPickJob_.running() || review_.pickPending;
    reviewNodes_.clear();
    declare_review(ui, review_, stdfs::path(projectDir_), host, reviewNodes_);
    // The candidates' own pictures are big (up to 16 MB each): freed as soon as a build does not show them.
    for (auto it = review_.textures.begin(); it != review_.textures.end();) {
        if (it->first.starts_with("src:") && it->second.usedBuild != review_.build) {
            if (it->second.tex.image || it->second.tex.view)
                reviewGraveyard_.push_back({it->second.tex.image, it->second.tex.view, uiFrame_});
            it = review_.textures.erase(it);
        } else {
            ++it;
        }
    }
}

void Editor::declare_review_pick_dialog() {
    reviewPickNodes_.clear();
    if (!review_.confirmOpen || !shell_) return;
    if (!review_.sheet) {
        review_.confirmOpen = false;
        return;
    }
    const ReviewSheetView& s = *review_.sheet;
    const ReviewPickPlan plan = review_plan_for(s, review_.confirmN, !review_.keepFiles, review_.note);
    const bool keep = review_.keepFiles;
    const ReviewPickChoice choice =
        declare_review_pick(shell_->ui(), s, review_.confirmN, plan, review_.keepFiles, review_.note, reviewPickNodes_);
    if (keep != review_.keepFiles) shell_->ui().invalidate();  // another list of files
    if (choice == ReviewPickChoice::None) return;
    review_.confirmOpen = false;
    reviewChoice_ = choice;
    shell_->ui().invalidate();
}

// After the shell's build: what an autotest presses, and the pick the person confirmed.
void Editor::answer_review() {
    if (at_recording() && shell_) {
        for (const auto* nodes : {&reviewNodes_, &reviewPickNodes_})
            for (const auto& [name, node] : *nodes)
                if (shell_->ui().find(node)) at_track_node(name, node);
    }
    if (std::exchange(reviewChoice_, ReviewPickChoice::None) == ReviewPickChoice::Pick) {
        review_do_pick();
        if (shell_) shell_->ui().invalidate();
        wake_in(0.0, "sheets");
    }
}

}  // namespace fa::editor
