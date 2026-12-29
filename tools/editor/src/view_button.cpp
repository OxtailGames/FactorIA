// The row over the scene (in the body of its panel): which camera is on and the View button with what the scene shows.
// The button's list is also what the field at the bottom finds as actions (quick_field.cpp).
#include <utility>

#include "editor_internal.h"
#include "project_scene.h"
#include "fa/scene/follow_camera.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/menus.h"
#include "frame_strings.h"

namespace fa::editor {

using toolui::operator""_k;

namespace menus = toolui::menus;

bool Editor::view_scene_is_flat() {
    if (!engine_) return true;
    const std::array<std::uint64_t, 3> key{world().scene_generation(), world().revision(),
                                           std::uint64_t(world().entity_count())};
    if (flatKey_ != key) {
        flatKey_ = key;
        flat_ = scene_is_2d();
    }
    return flat_;
}

// Made again only when something it says changed: the row is declared on every build, its list is rarely open.
const std::vector<menus::Item>& Editor::view_items() {
    const ViewportCameraUi& v = viewCam_;
    const bool editing = engine_ && play_ == PlayState::Edit;
    const bool flat = !editing || view_scene_is_flat();
    const bool selected = editing && !selection_peek().ids().empty();
    const int preset = v.free ? int(v.camera.preset()) : -1;
    std::uint64_t key = 1;
    for (const bool b : {editing, flat, selected, v.hud, v.trackpad, showColliders_, showJoints_, showProbes_, showNav_,
                         showOverlay_, animateFx_, drawOnDemand_})
        key = key * 2u + (b ? 1u : 0u);
    key = key * 8u + std::uint64_t(preset + 1);
    key = key * 256u + std::uint64_t(viewportView_);
    ProjectScene* drawings = projectWindows_ ? &projectWindows_->scene() : nullptr;
    if (drawings) key ^= drawings->menu_key() * 0x100000001b3ull;
    if (key == viewItemsKey_ && !viewItems_.empty()) return viewItems_;
    viewItemsKey_ = key;
    viewItems_.clear();

    toolui::Strings own;  // without a frame (the unit tests): the same words
    if (!shell_) (void)own.add("en", frame_strings(), "tools/editor/src/frame_strings.cpp");
    toolui::Strings& words = shell_ ? shell_->strings() : own;
    const auto say = [&words](toolui::TextKey text) { return std::string(words.resolve(text)); };
    const auto item = [this](const char* id, std::string label, std::function<void()> run, std::string at) {
        menus::Item i;
        i.key = id;
        i.label = std::move(label);
        i.action = std::move(run);
        i.atName = std::move(at);
        viewItems_.push_back(std::move(i));
        return &viewItems_.back();
    };
    const auto toggle = [&item](const char* id, std::string label, bool& flag, std::string at) {
        menus::Item* i = item(id, std::move(label), [&flag] { flag = !flag; }, std::move(at));
        i->checked = flag;
        return i;
    };
    const auto line = [this] {
        menus::Item i;
        i.kind = menus::Item::Kind::Separator;
        viewItems_.push_back(std::move(i));
    };

    if (editing) {
        if (!flat) {
            constexpr CameraPreset kPresets[] = {CameraPreset::Perspective, CameraPreset::Front, CameraPreset::Side,
                                                 CameraPreset::Top};
            const toolui::TextKey names[] = {"editor.view.perspective"_k, "editor.view.front"_k, "editor.view.side"_k,
                                             "editor.view.top"_k};
            const char* const ids[] = {"perspective", "front", "side", "top"};
            for (int k = 0; k < 4; ++k) {
                const CameraPreset p = kPresets[k];
                item(
                    ids[k], say(names[k]), [this, p] { view_camera_preset(p); },
                    std::string("viewport:camera-") + preset_name(p))
                    ->checked = preset == int(p);
            }
            line();
        }
        menus::Item* frame = item(
            "frameSelection", say("editor.view.frameSelection"_k), [this] { view_camera_frame(true); },
            "viewport:camera-frame-selection");
        frame->shortcut = "F";
        frame->enabled = selected;
        if (!selected) frame->reason = say("editor.view.nothingSelected"_k);
        item(
            "frameScene", say("editor.view.frameScene"_k), [this] { view_camera_frame(false); },
            "viewport:camera-frame-scene");
        line();
        item("hud", say("editor.view.hud"_k), [this] { viewCam_.hud = !viewCam_.hud; }, "viewport:camera-hud");
        viewItems_.back().checked = v.hud;
        viewItems_.back().tooltip = say("editor.view.hudTip"_k);
        item(
            "trackpad", say("editor.view.trackpad"_k), [this] { view_camera_set_trackpad(!viewCam_.trackpad); },
            "viewport:camera-trackpad");
        viewItems_.back().checked = v.trackpad;
        viewItems_.back().tooltip = say("editor.view.trackpadTip"_k);
        line();
    }
    toggle("colliders", say("editor.view.colliders"_k), showColliders_, "menu:colliders");
    toggle("joints", say("editor.view.joints"_k), showJoints_, "menu:joints");
    toggle("probes", say("editor.view.probes"_k), showProbes_, "menu:probes")->tooltip = say("editor.view.probesTip"_k);
    toggle("navmesh", say("editor.view.navmesh"_k), showNav_, "menu:navmesh")->tooltip =
        say("editor.view.navmeshTip"_k);
    toggle("overlay", say("editor.view.overlay"_k), showOverlay_, "menu:overlay");
    toggle("effects", say("editor.view.effects"_k), animateFx_, "menu:animate-fx")->tooltip =
        say("editor.view.effectsTip"_k);
    toggle("onDemand", say("editor.settings.row.interface.onDemand"_k), drawOnDemand_, "menu:draw-on-demand")->tooltip =
        say("editor.settings.doc.interface.onDemand"_k);
    {
        // One radio item per view of the renderer's own list (the names render.debug_view takes), Lit first.
        menus::Item views;
        views.kind = menus::Item::Kind::Menu;
        views.key = "viewportView";
        views.label = say("editor.view.viewportView"_k);
        views.atName = "menu:viewport-view";
        views.tooltip = viewport_view_menu_tip();
        for (const DebugViewInfo& info : debug_view_infos()) {
            const DebugView view = info.view;
            menus::Item i;
            i.key = info.name;
            i.label = info.label;
            i.checked = viewportView_ == view;
            i.atName = std::string("menu:viewport-view:") + info.name;
            i.action = [this, view] { viewportView_ = view; };
            views.children.push_back(std::move(i));
        }
        viewItems_.push_back(std::move(views));
    }
    // The project's own (tools/scene): each one on and off, for this person.
    if (drawings && drawings->any()) {
        menus::Item projectMenu;
        projectMenu.kind = menus::Item::Kind::Menu;
        projectMenu.key = "projectDrawings";
        projectMenu.label = say("editor.view.projectDrawings"_k);
        projectMenu.atName = "menu:project-drawings";
        const bool all = drawings->all_shown();
        menus::Item every;
        every.key = "all";
        every.label = say("editor.view.projectDrawingsAll"_k);
        every.checked = all;
        every.atName = "menu:project-drawings:all";
        every.action = [this, all] {
            if (projectWindows_) projectWindows_->scene().show_all(!all);
        };
        projectMenu.children.push_back(std::move(every));
        menus::Item rule;
        rule.kind = menus::Item::Kind::Separator;
        projectMenu.children.push_back(std::move(rule));
        for (const ProjectScene::Entry& entry : drawings->entries()) {
            menus::Item i;
            i.key = entry.id;
            // Two of one title are told apart by their files.
            i.label = entry.twin ? entry.title + " (" + entry.name + ".js)" : entry.title;
            i.checked = entry.on;
            i.enabled = all && entry.usedInstead.empty();
            if (!all)
                i.reason = say("editor.view.projectDrawingsOff"_k);
            else if (!entry.usedInstead.empty())
                i.reason = std::string(words.resolve(toolui::Text::localized(
                    Json{{"en", entry.usedInstead + ".js has this title and is drawn instead."},
                         {"es", entry.usedInstead + ".js tiene este título y se dibuja en su lugar."}})));
            i.atName = "menu:project-drawings:" + entry.id;
            i.action = [this, id = entry.id, on = entry.on] {
                if (projectWindows_) projectWindows_->scene().show(id, !on);
            };
            projectMenu.children.push_back(std::move(i));
            if (!entry.usedInstead.empty()) {
                menus::Item use;
                use.key = "use:" + entry.id;
                use.label = std::string(words.resolve(toolui::Text::localized(
                    Json{{"en", "Use " + entry.name + ".js"}, {"es", "Usar " + entry.name + ".js"}})));
                use.atName = "menu:project-drawings:use:" + entry.id;
                use.action = [this, id = entry.id] {
                    if (projectWindows_) projectWindows_->scene().use(id);
                };
                projectMenu.children.push_back(std::move(use));
            }
            if (!entry.asks) continue;
            menus::Item allow;
            allow.key = "allow:" + entry.id;
            allow.label = say("editor.view.projectDrawingsAllow"_k) + ": " + entry.title;
            allow.atName = "menu:project-drawings:allow:" + entry.id;
            allow.action = [this, id = entry.id] {
                if (projectWindows_) projectWindows_->scene().allow(id);
            };
            projectMenu.children.push_back(std::move(allow));
        }
        viewItems_.push_back(std::move(projectMenu));
    }
    return viewItems_;
}

namespace {
// More brushes of the project than this are one menu button: a row of them would take the picture's place.
constexpr std::size_t kBrushButtons = 4;
}  // namespace

void Editor::declare_view_header() {
    toolui::Ui& ui = shell_->ui();
    const bool editing = engine_ && play_ == PlayState::Edit;
    const bool free = editing && viewCam_.free;

    toolui::NodeDesc row;
    row.kind = "toolbar";
    row.layout.direction = toolui::Direction::Row;
    row.layout.wrap = true;  // a narrow panel takes a second line, nothing is covered
    row.layout.shrink = 0.0f;
    row.layout.gap = toolui::Space::X4;
    row.layout.paddingX = toolui::Space::X4;
    row.layout.paddingY = toolui::Space::X2;
    row.layout.align = toolui::Align::Center;
    ui.open("viewHeader", row);

    toolui::ButtonProps camera;
    camera.name = free ? "editor.view.freeCamera"_k : "editor.view.gameCamera"_k;
    camera.icon = toolui::Icon::Camera;
    camera.style = toolui::ButtonStyle::Toggle;
    camera.on = free;
    camera.compactable = true;
    camera.tooltip = free ? "editor.view.freeTip"_k : "editor.view.gameTip"_k;
    camera.enabled = editing;
    if (!editing) camera.reason = "editor.view.inPlay"_k;
    viewIds_[0] = ui.child_id("camera");
    if (toolui::button(ui, "camera", camera).clicked) view_camera_set_free(!viewCam_.free);

    viewIds_[1].clear();
    if (free) {
        toolui::ButtonProps place;
        place.name = "editor.view.putCamera"_k;
        const Entity game = game_camera();
        place.tooltip =
            !game.is_null() && world().has<FollowCamera>(game) ? "editor.view.putTipFollow"_k : "editor.view.putTip"_k;
        viewIds_[1] = ui.child_id("place");
        if (toolui::button(ui, "place", place).clicked) view_camera_place_game();
    }

    toolui::MenuButtonProps view;
    view.name = "editor.view.button"_k;
    view.icon = toolui::Icon::Eye;
    view.tooltip = "editor.view.tip"_k;
    (void)view_items();                  // made again only when what it says changed
    view.items = std::move(viewItems_);  // lent for this call: the list is not copied on every build
    viewIds_[2] = ui.child_id("view");
    toolui::menu_button(ui, "view", view);
    viewItems_ = std::move(view.items);

    // The brushes of the project (tools/scene): tools of the scene like the editor's own, one armed at a time.
    if (projectWindows_ && editing) {
        const std::vector<ProjectScene::Tool>& tools = projectWindows_->scene().tools();
        const auto stem = [](const ProjectScene::Tool& tool) { return tool.id.substr(tool.id.find('/') + 1); };
        if (tools.size() > kBrushButtons) {
            toolui::MenuButtonProps brushes;
            brushes.name = "editor.view.projectBrushes"_k;
            for (const ProjectScene::Tool& tool : tools) {
                menus::Item i;
                i.key = stem(tool);
                i.label = tool.title;
                i.checked = tool.armed;
                i.action = [this, id = tool.id] {
                    if (projectWindows_) projectWindows_->scene().arm(id);
                };
                if (tool.armed) brushes.name = toolui::Text::literal(tool.title);
                brushes.items.push_back(std::move(i));
            }
            toolui::menu_button(ui, "brushes", brushes);
        } else {
            for (const ProjectScene::Tool& tool : tools) {
                toolui::ButtonProps brush;
                brush.name = toolui::Text::literal(tool.title);
                brush.style = toolui::ButtonStyle::Toggle;
                brush.on = tool.armed;
                if (toolui::button(ui, "brush-" + stem(tool), brush).clicked) {
                    const std::string id = tool.id;
                    projectWindows_->scene().arm(id);
                    break;  // what is armed changed the list
                }
            }
        }
    }
    ui.close();
    declare_scene_popups();
}

// The autotest's handles of the row and, while it is open, of the View button's list.
void Editor::track_view_header() {
    if (!at_recording() || !shell_ || shell_->stage()) return;
    const char* const names[] = {"viewport:camera", "viewport:camera-place", "viewport:camera-menu"};
    for (std::size_t i = 0; i < 3; ++i)
        if (!viewIds_[i].empty()) at_track_node(names[i], viewIds_[i]);
    at_track_menu(viewItems_);
    if (playHere_.open) at_track_menu(sceneMenuItems_);
}

void Editor::at_track_menu(const std::vector<menus::Item>& items) {
    for (const menus::Item& item : items) {
        if (!item.atName.empty())
            for (const toolui::Node* node : shell_->ui().find(toolui::Role::MenuItem, item.label))
                at_track_node(item.atName, std::string(node->id));
        at_track_menu(item.children);
    }
}

}  // namespace fa::editor
