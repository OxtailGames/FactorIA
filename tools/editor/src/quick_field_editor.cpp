// What the field at the bottom (quick_field.h) finds in this editor, and what picking it does.
#include <ctime>
#include <filesystem>

#include "ai_runs.h"
#include "editor_internal.h"
#include "project_scene.h"
#include "project_windows.h"
#include "fa/core/fs.h"
#include "fa/runtime/project.h"
#include "level_sections.h"
#include "project_windows.h"
#include "tool_sections.h"

namespace fa::editor {

namespace menus = toolui::menus;
using toolui::operator""_k;

std::vector<menus::Item> Editor::quick_actions() {
    const toolui::Strings& words = shell_->strings();
    const auto say = [&words](const toolui::Text& text) { return words.resolve(text); };
    std::vector<menus::Item> out = build_main_menu(false).items;
    if (!engine_) return out;  // the start screen: there is no view and no toolbar
    out.push_back(menus::submenu(say("editor.view.button"_k), view_items()));

    // The toolbar's, which no menu has.
    std::vector<menus::Item> bar;
    const bool editing = play_ == PlayState::Edit;
    const bool aiEditing = editing && ai_running();
    const std::string notRunning = say("editor.ask.notRunning"_k);
    const auto add = [&bar, &say, &words](const toolui::Text& label, const char* shortcut, std::function<void()> run,
                                  bool enabled, const std::string& reason) {
        menus::Item item = menus::action(say(label), std::move(run), enabled);
        item.searchAlso = words.resolve_english(label);
        item.shortcut = shortcut;
        item.reason = enabled ? std::string() : reason;
        bar.push_back(std::move(item));
    };
    add(
        "editor.play"_k, "F5", [this] { play(); }, editing && !aiEditing,
        !editing    ? say("editor.ask.running"_k)
        : aiEditing ? words.resolve(ai_editing_note())
                    : std::string());
    add("editor.pause"_k, "F6", [this] { pause(); }, play_ == PlayState::Playing, notRunning);
    add("editor.stop"_k, "F5", [this] { stop(); }, !editing, notRunning);
    const std::pair<GizmoMode, toolui::TextKey> modes[] = {{GizmoMode::Select, "editor.select"_k},
                                                           {GizmoMode::Move, "editor.move"_k},
                                                           {GizmoMode::Rotate, "editor.turn"_k},
                                                           {GizmoMode::Scale, "editor.size"_k}};
    const char* const keys[] = {"Q", "W", "E", "R"};
    for (std::size_t i = 0; i < std::size(modes); ++i)
        add(modes[i].second, keys[i],
            [this, mode = modes[i].first] {
                gizmo_end_drag(true);
                gizmoMode_ = mode;
            },
            true, {});
    add("editor.resetLayout"_k, "", [this] { resetLayout_ = true; }, true, {});
    add(
        "editor.newWindow"_k, "",
        [this] {
            if (projectWindows_) projectWindows_->ask_new();
        },
        projectWindows_ != nullptr, say("editor.noProject"_k));
    out.push_back(menus::submenu(say("editor.ask.toolbar"_k), std::move(bar)));
    if (projectWindows_) {  // the project's own (tools/actions)
        std::vector<menus::Item> own = projectWindows_->action_items("search", projectWindows_->selection_target());
        for (const ProjectScene::Tool& tool : projectWindows_->scene().tools()) {  // its brushes (tools/scene)
            menus::Item brush;
            brush.key = tool.id;
            brush.label = tool.title;
            brush.checked = tool.armed;
            brush.enabled = editing;
            if (!editing) brush.reason = say("editor.ask.running"_k);
            brush.atName = "search:brush:" + tool.id;
            brush.action = [this, id = tool.id] {
                if (projectWindows_) projectWindows_->scene().arm(id);
            };
            own.push_back(std::move(brush));
        }
        if (!own.empty())
            out.push_back(menus::submenu(say("editor.shell.quick.projectMenu"_k),
                                         std::move(own)));
    }
    return out;
}

std::vector<QuickFixed> Editor::quick_fixed() {
    const toolui::Strings& words = shell_->strings();
    std::vector<QuickFixed> out;
    for (const toolui::PanelDef& def : shell_->panels().all()) {
        if (def.perFile || (!engine_ && def.id != "settings")) continue;
        QuickFixed item;
        item.kind = QuickKind::Panel;
        item.key = def.id;
        item.name = words.resolve(def.name);
        item.also = words.resolve_english(def.name);
        item.detail = words.resolve(def.detail);
        out.push_back(std::move(item));
    }
    const std::span<const ToolSectionEntry> sections =
        engine_ ? std::span<const ToolSectionEntry>(tool_section_entries()) : std::span<const ToolSectionEntry>();
    for (const ToolSectionEntry& tool : sections) {
        QuickFixed item;
        item.kind = QuickKind::Panel;
        item.key = tool.id;
        item.name = words.resolve(tool.name);
        item.also = words.resolve_english(tool.name);
        item.detail = words.resolve(tool.about);
        out.push_back(std::move(item));
    }
    const std::span<const LevelSectionEntry> levels =
        engine_ ? std::span<const LevelSectionEntry>(level_section_entries()) : std::span<const LevelSectionEntry>();
    for (const LevelSectionEntry& level : levels) {
        QuickFixed item;
        item.kind = QuickKind::Panel;
        item.key = level.id;
        item.name = words.resolve(level.name);
        item.also = words.resolve_english(level.name);
        item.detail = words.resolve(level.about);
        out.push_back(std::move(item));
    }
    std::set<std::string> seen;  // an entry that is in two places is listed once
    const std::vector<menus::Item> tree = quick_actions();
    for (const menus::ActionRef& action : menus::actions(tree)) {
        const menus::Item& entry = *action.item;
        if (!entry.atName.empty() && !seen.insert(entry.atName).second) continue;
        QuickFixed item;
        item.kind = QuickKind::Action;
        item.key = action.key;
        // Under a submenu the label alone does not say what it is ("Lit"): its menu goes before it.
        const std::size_t cut = action.path.rfind(" > ");
        item.name = cut == std::string::npos ? entry.label : action.path.substr(cut + 3) + ": " + entry.label;
        item.detail = entry.tooltip_text();
        item.also = entry.searchAlso;
        const std::string& written = entry.shortcut_for(menu::kApple);
        if (!written.empty()) item.shortcut = menu::shortcut_label(written, menu::kApple);
        item.enabled = action.enabled;
        item.reason = action.reason;
        out.push_back(std::move(item));
    }
    return out;
}

QuickFieldHost Editor::quick_host() {
    QuickFieldHost host;
    host.fixed = [this] { return quick_fixed(); };
    host.objectsKey = [this]() -> std::uint64_t {
        if (!engine_) return 0;
        std::uint64_t key = world().scene_generation();
        for (const std::uint64_t part : {world().revision(), std::uint64_t(world().entity_count())})
            key = key * 0x100000001b3ull ^ part;
        return key;
    };
    host.objects = [this] {
        const std::vector<Entity> all = engine_ ? world().entities() : std::vector<Entity>();
        std::vector<std::uint64_t> ids;
        ids.reserve(all.size());
        for (const Entity e : all) ids.push_back(e.bits());
        return ids;
    };
    host.nameOf = [this](std::uint64_t id) {
        const Entity e = Entity::from_bits(id);
        if (!world().alive(e)) return std::string();
        const EntityInfo& info = world().info(e);
        return info.name.empty() ? info.id : info.name;
    };
    if (!projectDir_.empty()) host.root = fs::path_from_utf8(projectDir_);
    host.again = [this] { wake_in(0.0, "ask"); };
    host.wakeThread = [] { app_wake("files"); };
    host.shortcut = menu::shortcut_label("Ctrl+K", menu::kApple);
    return host;
}

void Editor::quick_pick(const QuickPick& pick) {
    toolui::Strings& words = shell_->strings();
    switch (pick.kind) {
        case QuickPick::Kind::None: return;
        case QuickPick::Kind::Panel: open_panel(pick.value); break;
        case QuickPick::Kind::Action: {
            // Looked up again: what it says and whether it can be done is as it is now.
            const std::vector<menus::Item> tree = quick_actions();
            for (const menus::ActionRef& action : menus::actions(tree)) {
                if (action.key != pick.value) continue;
                if (!action.enabled)
                    notify(toolui::literal_text(action.item->label + ": " +
                               (action.reason.empty() ? words.resolve("editor.ask.off"_k) : action.reason)),
                           1);
                else if (action.item->action)
                    action.item->action();
                wake_in(0.0, "panels");
                return;
            }
            notify(toolui::literal_text(words.resolve("editor.ask.goneAction"_k)), 1);
            break;
        }
        case QuickPick::Kind::Object: {
            const Entity e = Entity::from_bits(pick.object);
            if (!engine_ || !world().alive(e)) {
                notify(toolui::literal_text(words.resolve("editor.ask.goneObject"_k)), 1);
                break;
            }
            select(e);
            open_panel("hierarchy");
            break;
        }
        case QuickPick::Kind::File: {
            std::error_code ec;
            if (!std::filesystem::is_regular_file(fs::path_from_utf8(projectDir_) / fs::path_from_utf8(pick.value),
                                                  ec)) {
                notify(toolui::literal_text(words.resolve("editor.ask.goneFile"_k)), 1);
                break;
            }
            if (!open_project_file(pick.value, asset_type_of(pick.value))) {
                // Nothing opens it: it is shown where it lies.
                projBrowser_.query = {};
                projBrowser_.query.folder = folder_of(pick.value);
                projBrowser_.selected = pick.value;
                open_panel("project");
            }
            break;
        }
        case QuickPick::Kind::Ask: {
            const AiRun* run = ai_run_of(chat_.current().id);
            // A tab whose run is going takes no message.
            if (run && run->active()) chat_.add(static_cast<i64>(std::time(nullptr)));
            close_review();
            std::string& input = chat_.current().input;
            if (!input.empty()) input += '\n';  // what was waiting to be sent stays
            input += pick.value;
            aiFocusInput_ = true;
            open_panel("ai");
            shell_->ui().set_focus("");  // the keys are the message's: Enter there sends it
            break;
        }
    }
    wake_in(0.0, "panels");
}

}  // namespace fa::editor
