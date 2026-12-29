#pragma once

// The editor's frame (docs/design/TOOLUI.md, "The editor's frame"): one toolkit window holding the menu bar, the
// toolbar, the dock and the status line. The Editor declares its rows (shell_editor.cpp); this keeps the registry of
// panels and the layout file.
//
// Another OS window for a panel (fa/toolui/tool_windows.h) attaches here: the dock offers no "own window" action while
// the host gives it none.

#include <array>
#include <cstddef>
#include <filesystem>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/render/glyph_atlas.h"
#include "fa/render/ui_painter.h"
#include "fa/core/json.h"
#include "fa/toolui/draw_list.h"
#include "fa/toolui/icons.h"
#include "fa/toolui/layout_store.h"
#include "fa/toolui/theme.h"
#include "fa/toolui/tree.h"
#include "frame_router.h"

namespace fa::editor {

struct ShellPanel {
    const char* id;       // of the registry and the layout file, the same in every language
    const char* window;   // the name of its window: what focus_window() and the autotest find it by
    const char* name;     // on its tab, English
    toolui::TextKey key;  // of that name
    toolui::Icon icon;
    toolui::DockPlace place;
    int width, height;  // what it asks for where it opens a new group, logical units
};

inline constexpr std::size_t kShellPanels = 25;
// In the order of the bits the ImGui editor kept (read_imgui_switches migrates them).
const std::array<ShellPanel, kShellPanels>& shell_panels();
// kShellPanels: none has that id (or that window).
std::size_t shell_panel_index(std::string_view id);
std::size_t shell_window_index(std::string_view window);
// The panels' names, or what each is for, by id: their part of the frame's strings.
Json frame_panel_strings(bool tips);

class Shell {
public:
    // The open panels and the switches go to `layoutFile`; without one there, what `imguiIni` says was open is taken
    // over (the ImGui file is only read). `onClose(i)` runs when the panel shell_panels()[i] is closed.
    Shell(const std::filesystem::path& layoutFile, const std::filesystem::path& imguiIni,
          std::function<void(std::size_t)> onClose);

    toolui::Ui& ui() { return ui_; }
    toolui::Strings& strings() { return strings_; }
    // The colours of the toolkit's part, from the next build on.
    void set_theme(toolui::Theme theme) { theme_ = std::move(theme); }
    const toolui::PanelRegistry& panels() const { return panels_; }
    toolui::LayoutStore& store() { return *store_; }
    toolui::DockLayout& layout() { return store_->layout(); }
    FrameRouter& router() { return router_; }
    const toolui::Theme& theme() const { return theme_; }

    // What the host's code switches and what the dock shows are one: a flag that changed opens or closes its panel, a
    // panel the dock closed (its X, its menu) clears its flag. `flags` in the order of shell_panels().
    void sync(std::span<bool* const> flags);

    // The toolkit's tree of a frame. Between begin() and end() the host declares its rows around declare_dock(). `top`:
    // what the ImGui menu bar takes at the top of the window, logical units.
    // `top` logical units are kept at the top for the window's menu bar, which `bar` declares into (a row).
    void begin(int width, int height, float scale, float top, const std::function<void(toolui::Ui&)>& bar = {});
    void declare_dock();
    // Declared in the body of the scene's panel, over it (its View button). Empty: the scene takes the whole body.
    void set_view_header(std::function<void()> header) { viewHeader_ = std::move(header); }
    // What the scene's node shows (the game's picture and what is drawn over it), in the dock and in Play's whole
    // window. The host fills it after the build, for the node's room.
    void set_scene_canvas(std::shared_ptr<const toolui::Canvas> canvas) { sceneCanvas_ = std::move(canvas); }
    // The scene's node of the last build; nullptr while the scene is not in front.
    const toolui::Node* scene_node() const;
    // A panel declared with the toolkit: `body` declares it, in its room in the dock, at the builds where it is in
    // front, and it has no ImGui window. `keepsKeyboard`: a press anywhere in it gives the keys to its canvas
    // (toolui::Interaction); for a body that has no root node of its own to say it.
    void set_panel_body(std::string_view id, std::function<void()> body, bool keepsKeyboard = false);
    // A panel that comes and goes while the editor runs (a window of the project): registered, or what its entry says
    // now, with the body the dock declares where it is in front. It keeps the keys a press gives it.
    void set_run_time_panel(toolui::PanelDef def, std::function<void()> body);
    // Out of the list of panels; only for one that is in no layout.
    void drop_run_time_panel(std::string_view id);
    // As set_run_time_panel(), for a panel with a tab per file: `body` declares the tab of one.
    void set_file_panel(toolui::PanelDef def, std::function<void(const std::string& file)> body);
    // Opens the tab of a file of such a panel and brings it to the front.
    void open_file_panel(std::string_view id, const std::string& file);
    // The file tab that had the keyboard last, which keeps it while a menu has it; nothing once another panel has it.
    const std::optional<toolui::PanelTab>& focused_file() const { return focusedFile_; }
    // The tab the dock did not close because it has unsaved work, once.
    std::optional<toolui::PanelTab> take_refused_close() { return std::exchange(refusedClose_, std::nullopt); }
    // Which tabs carry the mark of unsaved work.
    void set_unsaved_tabs(std::function<bool(const toolui::PanelTab&)> unsaved) { unsavedTab_ = std::move(unsaved); }
    // True once after the dock gave the keyboard to a panel with a body (its tab was picked): the panel says which of its
    // widgets takes it. False when one of them has it already (the press was on a field, or opened a list with a search).
    // Called while the panel is being declared.
    bool take_keys(std::string_view id);
    // Scrolls what is around a node until it can be seen, once this build ends (a form that was just opened).
    void reveal(std::string nodeId) { reveal_ = std::move(nodeId); }
    // Instead of the rows and the dock: the scene alone takes the whole window (Play). The layout is not touched, so
    // what was open comes back with the next declare_dock().
    void declare_stage();
    bool stage() const { return stage_; }
    // Instead of the rows and the dock: one panel with a body, alone under `header`, for when there is no project to
    // dock around (Settings from the start screen). The layout is not touched.
    void declare_alone(std::string_view id, const std::function<void()>& header);
    static constexpr const char* kStage = "editor/stage";  // the id of its node
    void end(std::span<bool* const> flags);
    // Play: the keyboard goes to the view, wherever it was, as soon as the view is in front.
    void keys_to_view() { keysToView_ = true; }

    // Called while the room of the view is declared in the dock (the node `area` is open): what takes drops there.
    void set_scene_build(std::function<void(toolui::Ui&, const std::string& area)> build) {
        sceneBuild_ = std::move(build);
    }
    // Brings a panel to the front, by the name of its window; false: no panel has that window.
    bool show_window(std::string_view window);
    // A panel lower than `minHeight` (logical pixels), looked at as soon as it is on screen, takes the whole dock until
    // it is restored. The editor of one asset asks by itself when it opens in less than kAssetRoom.
    void enlarge(std::string_view id, float minHeight);
    // Its rectangle is on screen (it is open and in front).
    bool shown(std::string_view id) const;
    // Where a panel in front was put, logical units; nothing when it is not on screen.
    std::optional<Rect> panel_rect(std::string_view id) const;
    // The editor's autotest: the body of a panel takes this size instead of the dock's (never more than the dock's),
    // to check what it draws when it is small. {0, 0}, or closing the panel, gives the dock's back.
    void test_size(std::string_view id, Vec2 size);

    // The toolkit's picture with ImGui's between its content and its menus, uploaded to `painter`.
    const render::UiFrame& compose(std::span<const render::UiDrawList> imgui, render::UiPainter& painter,
                                   std::string* error);
    // The graphics device is gone: every picture is made again.
    void device_lost();

private:
    struct Placed {
        bool front = false;
        Vec2 pos, size;  // logical units
    };
    toolui::Strings strings_;
    toolui::Theme theme_;
    toolui::PanelRegistry panels_;
    toolui::Ui ui_;
    std::unique_ptr<toolui::LayoutStore> store_;
    FrameRouter router_;
    toolui::IconAtlas icons_;
    render::UiGlyphAtlas glyphs_;
    toolui::DrawList list_;
    std::vector<render::UiGlyphQuad> scratch_;
    toolui::DrawSize frame_;
    std::array<Placed, kShellPanels> placed_{};
    std::array<Vec2, kShellPanels> sized_{};  // test_size()
    std::array<Vec2, kShellPanels> wants_{};  // the room a panel asked for, until it was looked at
    std::array<bool, kShellPanels> synced_{};
    bool stage_ = false;                // the last build was declare_stage()'s
    std::size_t alone_ = kShellPanels;  // the panel of declare_alone() in the last build
    std::string aloneArea_;             // and the node of its room
    std::string dockFocus_;             // the panel the dock said has the keyboard, in the last build
    bool keysToView_ = false;
    std::function<void(toolui::Ui&, const std::string&)> sceneBuild_;
    std::array<std::string, kShellPanels> bodyIds_;  // of each panel's body in the dock, made once
    std::array<std::string, kShellPanels> areaIds_;  // and of the room in it
    std::function<void()> viewHeader_;
    std::array<std::function<void()>, kShellPanels> toolkitBodies_;  // set_panel_body()
    std::shared_ptr<const toolui::Canvas> sceneCanvas_;
    std::array<bool, kShellPanels> bodyKeepsKeys_{};
    std::map<std::string, std::function<void()>, std::less<>> runTimeBodies_;  // set_run_time_panel()
    std::map<std::string, std::function<void(const std::string&)>, std::less<>> fileBodies_;  // set_file_panel()
    std::optional<toolui::PanelTab> focusedFile_, refusedClose_;
    std::function<bool(const toolui::PanelTab&)> unsavedTab_;
    std::string reveal_;                                                       // reveal()
    std::size_t keysFor_ = kShellPanels;                                       // take_keys()
};

}  // namespace fa::editor
