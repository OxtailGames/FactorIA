// Dress-up, the editor's side of the Inspector's section (dressup_section.h draws it): the view of the selected entity's
// CharacterAppearance, the changes and their undo steps, the pieces' pictures (their first frame, read on a thread) and
// the bake, which runs aside and is dropped when the character changed meanwhile. The rules and the arguments of the
// commands are in dressup_model.h. The preview is the viewport itself: the engine dresses the entity in the edit view.
#include <algorithm>
#include <cstdio>
#include <filesystem>
#include <fstream>

#include "editor_internal.h"
#include "fa/core/asset_manifest.h"
#include "tool_sections.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr double kViewRefreshSeconds =
    0.5;  // the kit file is looked at again in a build this long after, or on a change
constexpr std::uintmax_t kPictureFile = 32u * 1024u * 1024u;  // a larger file gives no picture

bool ends_with_kit(const std::string& path) {
    constexpr const char* kSuffix = ".kit.json";
    const std::size_t n = std::char_traits<char>::length(kSuffix);
    return path.size() > n && path.compare(path.size() - n, n, kSuffix) == 0;
}

// What a character wears, as one text: a bake is of this.
std::string character_key(const std::string& id, const CharacterAppearance& c) {
    return id + "\n" + c.kit + "\n" + c.items.dump() + "\n" + c.ramps.dump() + "\n" + std::to_string(c.seed);
}

// The grid of a frames kit's sheets (its base sheet's assets.json entry); one cell where there is none.
struct FrameGrid {
    int columns = 1, rows = 1, width = 0, height = 0, padding = 0;
};

Image first_frame(const Image& sheet, const FrameGrid& grid) {
    if (sheet.empty()) return sheet;
    const int columns = std::max(1, grid.columns), rows = std::max(1, grid.rows);
    const int padding = std::clamp(grid.padding, 0, 1024);
    const int w = grid.width > 0 ? grid.width : sheet.width / columns - 2 * padding;
    const int h = grid.height > 0 ? grid.height : sheet.height / rows - 2 * padding;
    const int cw = std::min(w, sheet.width - padding), ch = std::min(h, sheet.height - padding);
    if (cw <= 0 || ch <= 0 || (cw == sheet.width && ch == sheet.height)) return sheet;
    Image out;
    out.width = cw;
    out.height = ch;
    out.rgba.resize(static_cast<std::size_t>(cw) * static_cast<std::size_t>(ch) * 4);
    for (int y = 0; y < ch; ++y) {
        const std::size_t from = (static_cast<std::size_t>(y + padding) * static_cast<std::size_t>(sheet.width) +
                                  static_cast<std::size_t>(padding)) *
                                 4;
        std::copy_n(sheet.rgba.begin() + static_cast<std::ptrdiff_t>(from), static_cast<std::size_t>(cw) * 4,
                    out.rgba.begin() + static_cast<std::ptrdiff_t>(static_cast<std::size_t>(y) * cw * 4));
    }
    return out;
}

// The picture an item is shown with: its sheet, or in a rig kit the picture of its first bone.
std::string picture_of(const KitDoc& kit, const std::string& item) {
    const KitItem* found = kit.find_item(item);
    if (!found) return {};
    if (kit.mode == KitMode::Rig) return found->parts.empty() ? std::string() : found->parts.begin()->second;
    return found->sheet;
}

}  // namespace

DressupCaller Editor::dressup_caller() {
    return [this](const std::string& name, const Json& args) {
        return engine_ ? engine_->commands().call(name, args) : CommandResult{};
    };
}

// The view of `c` (the selected entity's component): made again when the entity or the component changed, or a file did,
// so a kit file edited on disk shows its new slots.
void Editor::dressup_refresh(const std::string& id, const CharacterAppearance& c) {
    DressupUi& d = dressup_;
    const std::string key = character_key(id, c);
    const bool look = files_due(d.viewAt, d.viewSeen, kViewRefreshSeconds);
    if (d.viewValid && key == d.viewKey && !look) return;
    Result<std::shared_ptr<const KitDoc>> kit = Error{"", ""};
    if (!c.kit.empty()) kit = load_kit(c.kit);
    d.view = dressup_view(c, kit);
    d.kit = kit.ok() ? kit.value() : nullptr;
    d.viewKey = key;
    d.viewValid = true;
    ++d.serial;
}

bool Editor::dressup_set_fields(const std::string& id, const std::string& what, const Json& fields, bool held) {
    DressupUi& d = dressup_;
    d.message.clear();
    d.messageBad = false;
    if (!engine_ || play_ != PlayState::Edit || id.empty()) return false;
    const std::string step = "dressup:" + id + ":" + what + ":";
    std::string key = step + std::to_string(uiFrame_);
    if (held && lastEditKey_.starts_with(step)) {  // a key that repeats goes on with the step its press made
        key = lastEditKey_;
        lastEditTime_ = time_;
    }
    std::string error;
    const CommandResult r =
        edit_command(key, "scene.set_component",
                     Json::object({{"id", id}, {"component", "CharacterAppearance"}, {"fields", fields}}), &error);
    d.viewValid = false;  // look at the component again
    if (!r.ok) {
        d.message = (error.empty() ? command_error_text(r.error) : error);
        d.messageBad = true;
    }
    return r.ok;
}

// ---- the pictures ------------------------------------------------------------------------------------------------------

std::optional<toolui::Thumbnail> Editor::dressup_picture(const std::string& item) {
    if (!toolSections_ || !dressup_.kit) return std::nullopt;
    DressupWork& work = toolSections_->dressup;
    const KitDoc& kit = *dressup_.kit;
    FrameGrid grid;
    if (kit.mode == KitMode::Frames) {
        if (const std::shared_ptr<const assets::Sheet> sheet = assets::sheet(kit.sheet))
            grid = {sheet->columns, sheet->rows, sheet->frameWidth, sheet->frameHeight, sheet->padding};
    }
    const std::string of = projectDir_ + "\n" + std::to_string(grid.columns) + "x" + std::to_string(grid.rows) + " " +
                           std::to_string(grid.width) + "x" + std::to_string(grid.height) + " " +
                           std::to_string(grid.padding);
    if (of != work.picturesOf) {
        work.picturesOf = of;
        work.pictures.clear();
        FileThumbnails::Textures textures;
        textures.make = [](const Image& image, std::uint32_t& texture, std::uint32_t& view) {
            return ui::make_texture(image.width, image.height, image.rgba.data(), texture, view);
        };
        textures.drop = [this](std::uint32_t texture, std::uint32_t view) {
            retiredTextures_.push_back({uiFrame_, texture, view});  // this frame may still draw it
        };
        const std::filesystem::path root = fs::path_from_utf8(projectDir_);
        work.pictures.set_functions(
            std::move(textures), [root, grid, limits = import_limits()](const std::string& path) {
                std::error_code ec;
                const std::filesystem::path file = root / fs::path_from_utf8(path);
                const auto size = std::filesystem::file_size(file, ec);
                if (ec || size == 0 || size > kPictureFile) return Image{};
                std::ifstream in(file, std::ios::binary);
                std::vector<std::uint8_t> bytes(static_cast<std::size_t>(size));
                if (!in.read(reinterpret_cast<char*>(bytes.data()), std::streamsize(bytes.size()))) return Image{};
                Result<Image> image = decode_image(bytes.data(), bytes.size(), limits, path);
                return image ? first_frame(*image, grid) : Image{};
            });
    }
    const std::string path = picture_of(kit, item);
    if (path.empty()) return std::nullopt;
    const ThumbnailPicture* picture = work.pictures.get(path, files_revision(), FileThumbnails::kTileSide);
    if (!picture) return std::nullopt;
    toolui::Thumbnail out;
    out.view = picture->view;
    out.size = {static_cast<float>(picture->width), static_cast<float>(picture->height)};
    out.nearest = picture->width <= 96 && picture->height <= 96;  // small art is pixel art
    return out;
}

// ---- the bake ----------------------------------------------------------------------------------------------------------

bool Editor::dressup_bake_start(const std::string& id, std::string* error) {
    DressupUi& d = dressup_;
    d.message.clear();
    d.messageBad = false;
    auto fail = [&](const std::string& m) {
        d.message = m;
        d.messageBad = true;
        if (error) *error = m;
        return false;
    };
    if (!engine_ || !toolSections_) return fail("No project is open.");
    DressupWork& work = toolSections_->dressup;
    if (work.job.running()) return fail("A bake is still running: wait for it.");
    if (play_ != PlayState::Edit) return fail("Stop the game first: Bake writes a project file.");
    const Entity e = world().find_by_id(id);
    const CharacterAppearance* c =
        e.is_null() ? nullptr : static_cast<const World&>(world()).get<CharacterAppearance>(e);
    if (!c) return fail("Select an entity with a CharacterAppearance.");
    const CharacterAppearance cur = *c;
    dressup_refresh(id, cur);
    if (!d.view.ok || !d.kit) return fail("The kit does not load: " + d.view.error + " " + d.view.hint);
    const DressupBakeAs as = d.bakeAs == 1 ? DressupBakeAs::Prefab : DressupBakeAs::Sheet;
    const Result<Json> args = dressup_bake_args(*d.kit, cur, cur.kit, as, d.bakeOut, d.bakeOverwrite);
    if (!args.ok()) return fail(args.error().message + " " + args.error().hint);
    work.bakeId = id;
    work.bakeOf = scenePath_ + "\n" + character_key(id, cur);
    work.replaces = d.bakeOverwrite;
    work.cancelled = work.takingBack = false;
    // The project's hooks run around the engine's commands only: with them the bake stays on this thread.
    if (engine_->commands().intercepts("kit.compose")) {
        dressup_bake_done(
            FileCommandDone{"kit.compose", args.value(), engine_->commands().call("kit.compose", args.value()), {}});
        return !d.messageBad;
    }
    work.job.start(projectDir_, "kit.compose", args.value());
    wake_in(0.05, "dressup");
    return true;
}

// A finished kit.compose whose character is still the one that was asked for: its undo step and what it says.
void Editor::dressup_bake_done(const FileCommandDone& done) {
    DressupUi& d = dressup_;
    const DressupBake b = dressup_bake([&](const std::string&, const Json&) { return done.result; }, done.args);
    const bool replaced = toolSections_ && toolSections_->dressup.replaces;
    if (b.ok) {
        after_command(done.name, done.args, b.raw);
        if (b.undo.is_object() && b.undo.contains("command") && b.undo.contains("args")) {
            undo_.push_back(Json::object({{"$kit", b.undo}}));
            redo_.clear();
            lastEditKey_.clear();
            lastEditKind_ = UndoEntry::Kind::Special;
        }
        project_files_changed();
        ++d.bakes;
    }
    d.message = !b.ok ? b.error
                      : b.note + (replaced ? " Undo puts the previous file back, or deletes the new one."
                                           : " Undo deletes the file again.");
    d.messageBad = !b.ok;
    notify(toolui::literal_text(d.message), b.ok ? 0 : 2);
}

// Every frame: takes what the thread finished. A bake of a character that changed (or that was cancelled) writes its
// files all the same, so what it wrote is taken back, on the thread too.
void Editor::dressup_bake_poll() {
    if (!toolSections_) return;
    DressupWork& work = toolSections_->dressup;
    if (!work.job.running()) return;
    DressupUi& d = dressup_;
    if (play_ != PlayState::Edit) return;  // looked at once the game stops: in Play the world is the game's
    if (agent_acting()) {  // what follows is the person's: not held to an agent whose press is in this frame
        wake_in(0.05, "dressup");
        return;
    }
    bool stale = false;
    if (!work.takingBack && !work.cancelled) {
        const Entity e = world().find_by_id(work.bakeId);
        const CharacterAppearance* c =
            e.is_null() ? nullptr : static_cast<const World&>(world()).get<CharacterAppearance>(e);
        stale = !c || scenePath_ + "\n" + character_key(work.bakeId, *c) != work.bakeOf;
        if (stale) work.cancelled = true;
    }
    const std::optional<FileCommandDone> done = work.job.take();
    if (!done) {
        wake_in(0.05, "dressup");
        return;
    }
    if (shell_) shell_->ui().invalidate();
    if (work.takingBack) {
        work.takingBack = work.cancelled = false;
        project_files_changed();
        d.message = done->result.ok ? "The bake was dropped: what it wrote was taken back."
                                    : "Could not take the bake back: " + command_error_text(done->result.error);
        d.messageBad = !done->result.ok;
        notify(toolui::literal_text(d.message), done->result.ok ? 1 : 2);
        return;
    }
    if (!work.cancelled) {
        dressup_bake_done(*done);
        return;
    }
    const Json& r = done->result.result;
    if (done->result.ok && r.is_object() && r.contains("undo") && r["undo"].is_object() &&
        r["undo"].contains("command") && r["undo"]["command"].is_string() && r["undo"].contains("args")) {
        work.takingBack = true;
        work.job.start(projectDir_, r["undo"]["command"].get<std::string>(), r["undo"]["args"]);
        wake_in(0.05, "dressup");
        return;
    }
    work.cancelled = false;
    d.message = done->result.ok ? "The bake was dropped." : command_error_text(done->result.error);
    d.messageBad = !done->result.ok;
    notify(toolui::literal_text(d.message), done->result.ok ? 1 : 2);
}

// Before the project is let go, and at exit: waits for a bake still running, while the world and the folder it was asked in
// are there. A cancelled or stale one takes back what it wrote, at once and here; any other leaves its file.
void Editor::dressup_bake_settle() {
    if (!toolSections_) return;
    DressupWork& work = toolSections_->dressup;
    if (!work.job.running()) return;
    bool drop = work.cancelled;
    // In Play the world is the game's: what made the bake stale in Edit is in `cancelled` already (dressup_bake_poll).
    if (!drop && !work.takingBack && play_ == PlayState::Edit && engine_) {
        const Entity e = world().find_by_id(work.bakeId);
        const CharacterAppearance* c =
            e.is_null() ? nullptr : static_cast<const World&>(world()).get<CharacterAppearance>(e);
        drop = !c || scenePath_ + "\n" + character_key(work.bakeId, *c) != work.bakeOf;
    }
    const bool takingBack = work.takingBack;
    work.takingBack = work.cancelled = false;
    std::optional<FileCommandDone> done = work.job.finish();
    if (!done) return;
    const Json& r = done->result.result;
    if (takingBack || !done->result.ok) {
        if (!done->result.ok)
            FA_WARN("editor", "closing: the bake of '{}' {}: {}", work.bakeId,
                    takingBack ? "could not be taken back" : "failed", command_error_text(done->result.error));
        else
            FA_INFO("editor", "closing: the dropped bake of '{}' is taken back", work.bakeId);
        return;
    }
    const std::string out = done->args.value("out", std::string());
    if (!drop) {
        FA_INFO("editor", "closing: the bake of '{}' finished, {} stays", work.bakeId, out);
        return;
    }
    if (!r.is_object() || !r.contains("undo") || !r["undo"].is_object() || !r["undo"].contains("command") ||
        !r["undo"]["command"].is_string() || !r["undo"].contains("args"))
        return;
    const FileCommandDone back =
        run_file_command(projectDir_, r["undo"]["command"].get<std::string>(), r["undo"]["args"]);
    if (back.result.ok)
        FA_INFO("editor", "closing: the dropped bake of '{}' is taken back ({})", work.bakeId, out);
    else
        FA_WARN("editor", "closing: the dropped bake of '{}' could not be taken back ({}): {}", work.bakeId, out,
                command_error_text(back.result.error));
}

bool Editor::dressup_baking() const { return toolSections_ && toolSections_->dressup.job.running(); }

// An undo or redo step of a Bake: `$kit` holds {command, args}, the call that takes the written file back (kit.restore)
// or writes it again.
void Editor::kit_apply_undo(const Json& entry, bool forward) {
    const Json& step = entry["$kit"];
    const std::string command = step.value("command", std::string());
    const Json args = step.contains("args") ? step["args"] : Json::object();
    const CommandResult r = engine_->commands().call(command, args);
    if (!r.ok) {
        notify(toolui::Text(
                   "editor.dressup_edit.say.couldNotTheBake"_k,
                   Json{{"forward", std::string(forward ? "redo" : "undo")}, {"error", command_error_text(r.error)}}),
               2);
        return;
    }
    after_command(command, args, r);
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].is_object())
        (forward ? undo_ : redo_).push_back(Json::object({{"$kit", r.result["undo"]}}));
    project_files_changed();
}

// ---- the section -------------------------------------------------------------------------------------------------------

void Editor::declare_dressup_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing) {
    World& w = world();
    const Entity e = w.find_by_id(id);
    if (e.is_null() || !toolSections_) return;
    const CharacterAppearance* worn = static_cast<const World&>(w).get<CharacterAppearance>(e);
    DressupUi& d = dressup_;
    DressupWork& work = toolSections_->dressup;
    // Another entity: what the last action said was about the one before.
    if (d.entity != id) {
        d.message.clear();
        d.messageBad = false;
        d.entity = id;
    }
    DressupHost h;
    h.state = &d;
    h.playing = playing;
    h.id = id;
    h.worn = worn;
    if (worn) {
        dressup_refresh(id, *worn);
    } else {
        if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;
        if (work.kitsOf != projBrowser_.revision + 1) {
            work.kitsOf = projBrowser_.revision + 1;
            work.kits.clear();
            for (const BrowserFile& f : projBrowser_.listing.files)
                if (ends_with_kit(f.path)) work.kits.push_back(f.path);
            std::sort(work.kits.begin(), work.kits.end());
        }
        h.kits = &work.kits;
    }
    h.baking = work.job.running();
    h.cancelling = work.cancelled || work.takingBack;
    h.write = [this, id](const std::string& what, const Json& fields, bool held) {
        return dressup_set_fields(id, what, fields, held);
    };
    h.dress = [this, id](const std::string& kit) {
        if (dressup_set_fields(id, "add", Json::object({{"kit", kit}}), false))
            dressup_.message = "'" + id + "' now has a CharacterAppearance with " + kit + ". Ctrl+Z takes it back.";
    };
    h.picture = [this](const std::string& item) { return dressup_picture(item); };
    h.bake = [this, id] { (void)dressup_bake_start(id); };
    h.cancelBake = [&work] { work.cancelled = true; };
    h.named = [&host](std::string_view name, std::string_view node) { host.named(std::string(name), node, true); };
    work.section.declare(ui, h);
    work.pictures.end_build();
    if (work.pictures.pump()) ui.invalidate();
}

// Every frame: the bake, and the pictures while the section waits for them.
void Editor::update_dressup() {
    dressup_bake_poll();
    if (!toolSections_ || !shell_ || !shell_->shown("inspector")) return;
    FileThumbnails& pictures = toolSections_->dressup.pictures;
    if (pictures.pump()) {
        shell_->ui().invalidate();
        wake_in(0.0, "inspector");
    }
    if (pictures.busy()) wake_in(0.02, "inspector");
}

}  // namespace fa::editor
