// The dock of the tools' own interface as a value (docs/design/TOOLUI_DOCK.md): what panels exist (PanelRegistry), the
// tree of splits and groups of tabs around a centre that never closes (DockLayout), what can be done to it, and where
// each group stands in a window of a given size (solve_dock). No drawing: widgets/dock.h draws it, layout_store.h keeps
// it in a file.
#pragma once

#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/toolui/icons.h"
#include "fa/toolui/text.h"

namespace fa::toolui {

// Limits, so that no file and no caller makes a tree that costs more than the screen.
inline constexpr std::size_t kMaxDockPanels = 256;    // panels open at once
inline constexpr std::size_t kMaxDockGroups = 64;     // groups of tabs
inline constexpr int kMaxDockDepth = 16;              // splits inside each other
inline constexpr std::size_t kMaxDockWindows = 8;     // windows of the operating system
inline constexpr std::size_t kMaxPanelIdBytes = 128;  // a panel's id
inline constexpr std::size_t kMaxPanelFileBytes = 1024;

// What the panel is for, as the list of panels shows them.
enum class PanelGroup : std::uint8_t { Always, File, Publish, Help, Own, Selection, Level };
const char* panel_group_name(PanelGroup group);  // "always", "file", "publish", "help", "own", "selection", "level"

// Where a panel goes when it is opened and is nowhere.
enum class DockPlace : std::uint8_t { Left, Right, RightLower, Bottom, Centre, BesideCentre };
const char* dock_place_name(DockPlace place);  // "left", "right", "rightLower", "bottom", "centre", "besideCentre"
std::optional<DockPlace> dock_place_from_name(std::string_view name);

struct PanelDef {
    std::string id;  // stable and the same in every language: "hierarchy"
    Text name;       // "panel.hierarchy"_k
    Text detail{};   // what it is for, one sentence: the tooltip of its entry in a list of panels, searched too
    Icon icon = Icon::File;
    PanelGroup group = PanelGroup::Always;
    DockPlace place = DockPlace::Right;
    bool openByDefault = false;
    bool permanent = false;  // never closes and is not moved: the scene. Its place is Centre.
    bool perFile = false;    // one for each file; else one in all
    bool keepsState = true;  // what its widgets remember survives while it is behind another tab or closed
    bool scrolls = true;     // its body scrolls down; false: it fills the space and scrolls by itself (the scene)
    int minWidth = 200, minHeight = 120;  // logical units
    int width = 300, height = 240;        // the size it asks for where it opens a new group
    // Both may be empty. `canClose` answers false while there is work that would be lost (the file is `file`, "" for a
    // panel that is not per file): the panel stays, and the host asks. `onClose` runs after the panel is gone.
    std::function<bool(const std::string& file)> canClose;
    std::function<void(const std::string& file)> onClose;
};

// A number no other layout or registry of this run has had. It is another after every change, and a copy or an assigned
// object gets its own, so what was worked out from one is good exactly while the number is the same.
class DockSerial {
public:
    DockSerial() : value_(next()) {}
    DockSerial(const DockSerial&) : value_(next()) {}
    DockSerial& operator=(const DockSerial&) {
        value_ = next();
        return *this;
    }
    void bump() { value_ = next(); }
    std::uint64_t value() const { return value_; }

private:
    static std::uint64_t next();
    std::uint64_t value_;
};

class PanelRegistry {
public:
    // Refuses an empty or too long id, one with a control character or with '/', '%' or '@', one that is not UTF-8, and
    // an id that is already there.
    Result<void> add(PanelDef def);
    // add(), or what the panel of that id says now in place of what it said (a title that changed): its place in the list
    // and in every layout stays.
    Result<void> set(PanelDef def);
    // Takes it out of the list. A layout that has it keeps its tab, hidden, as that of any panel nobody registered.
    void remove(std::string_view id);
    const PanelDef* find(std::string_view id) const;  // valid until the next add or set
    const std::vector<PanelDef>& all() const { return defs_; }
    std::uint64_t serial() const { return serial_.value(); }

private:
    std::vector<PanelDef> defs_;
    DockSerial serial_;
};

// A panel that is open: a tab of a group.
struct PanelTab {
    std::string panel;        // PanelDef::id; one the registry does not have is kept and not shown
    std::string file;         // the file of a panel that is one per file, else ""
    Json extra;               // what a layout file said of it besides, written back as it was
    std::uint64_t stamp = 0;  // when it was last brought to the front, this session

    bool is(std::string_view p, std::string_view f) const { return panel == p && file == f; }
};

struct DockNode {
    enum class Kind : std::uint8_t { Group, Row, Column };
    Kind kind = Kind::Group;
    float size = 0.0f;  // the length it asks for along its parent's direction, logical units; 0: the default
    std::vector<DockNode> children;      // a split's, two or more
    std::vector<PanelTab> tabs;          // a group's
    int active = 0;                      // the tab of a group that is in front
    bool centre = false;                 // the group that never closes
    DockPlace place = DockPlace::Right;  // what kind of place a group was made for
    std::uint32_t id = 0;                // of this session, not saved
};

// One window of the operating system with its own tree. The first is the main one and holds the centre; the others are
// kept for the hosts that open them.
struct DockWindow {
    std::string monitor;                      // the name of the screen it was on
    int x = 0, y = 0, width = 0, height = 0;  // the window on the desktop, desktop units (ToolWindow's)
    float scale = 1.0f;                       // desktop units per logical unit there
    DockNode root;
    std::uint32_t id = 0;  // of this session, not saved; the main one's is 0
};

enum class DockZone : std::uint8_t { Into, Left, Right, Top, Bottom };

// Where a tab is moved to: a group (by id), or with group 0 the edge of the whole dock of a window.
struct DockTarget {
    std::uint32_t group = 0;
    DockZone zone = DockZone::Into;
    int index = -1;            // Into: before which tab; -1: at the end
    std::uint32_t window = 0;  // whose edge, with group 0
};

enum class DockClose : std::uint8_t { Closed, NotOpen, Refused, Permanent };

class DockLayout {
public:
    DockLayout();  // an empty centre
    // The layout a project starts with: the panels that are open by default, each in its place. `switches` says of some
    // of them (by id) that they are open or not instead.
    static DockLayout standard(const PanelRegistry& panels,
                               const std::vector<std::pair<std::string, bool>>* switches = nullptr);

    const std::vector<DockWindow>& windows() const { return windows_; }
    const DockNode& root() const { return windows_.front().root; }
    const DockWindow* window(std::uint32_t id) const;  // null when there is none
    // The window a panel is in; the main one's id when it is not open.
    std::uint32_t window_of(std::string_view panel, std::string_view file = {}) const;
    // Takes windows that came from a file: repairs them (one centre, limits, no panel twice, no empty group, ids) and
    // puts in the permanent panels that are missing. Nothing that is a good panel is lost.
    void adopt(std::vector<DockWindow> windows, const PanelRegistry& panels);
    // A host that opens no other windows: the panels of the others become tabs of the main one.
    void fold_windows(const PanelRegistry& panels);

    bool contains(std::string_view panel, std::string_view file = {}) const;
    // The group a panel is in; null when it is not open. Valid until the layout changes.
    const DockNode* group_of(std::string_view panel, std::string_view file = {}) const;
    const DockNode* node(std::uint32_t id) const;
    std::vector<const PanelTab*> tabs() const;  // every open panel, in the order of the tree

    // Opens a panel in its place, or brings it to the front where it is. False: the registry does not have it, or there
    // is no room for another (kMaxDockPanels).
    bool open(const PanelRegistry& panels, std::string_view panel, std::string_view file = {});
    // Refused: canClose said there is unsaved work (`force` closes all the same, after the person said so).
    DockClose close(const PanelRegistry& panels, std::string_view panel, std::string_view file = {},
                    bool force = false);
    bool activate(std::string_view panel, std::string_view file = {});
    // False when the move says nothing (the only tab of a group to its own side), or cannot be made (the permanent
    // panel, a group that is not there, too many groups or too deep).
    bool move(const PanelRegistry& panels, std::string_view panel, std::string_view file, const DockTarget& to);
    // ---- Other windows: a window other than the main one goes when its last panel leaves it ----------------------------
    // Puts an open panel in a window of its own, where `placement` says (its monitor, rectangle and scale). A panel that
    // is alone in another window keeps that window, which is placed there. Returns the id of the window; 0 when it
    // cannot be (not open, the permanent panel, kMaxDockWindows).
    std::uint32_t float_panel(const PanelRegistry& panels, std::string_view panel, std::string_view file,
                              const DockWindow& placement);
    // Brings a panel of another window back to the main one, in its place.
    bool join(const PanelRegistry& panels, std::string_view panel, std::string_view file = {});
    // Where a window stands now. False when nothing is different.
    bool place_window(std::uint32_t id, const DockWindow& placement);
    // The person closed a window: its panels close. Returns the ones that refuse (unsaved work), which stay in it.
    std::vector<PanelTab> close_window(const PanelRegistry& panels, std::uint32_t id);
    // The panels whose canClose says there is work that would be lost, in every window.
    std::vector<PanelTab> unsaved(const PanelRegistry& panels) const;
    // Sets the length that nodes ask for along their parent's direction (logical units, by node id).
    bool set_sizes(const std::vector<std::pair<std::uint32_t, float>>& sizes);
    // Another layout in place of this one (reset, a named layout): panels that go are closed with their side effects,
    // and one that cannot be closed stays, in its place.
    void replace(const PanelRegistry& panels, DockLayout next);
    void reset(const PanelRegistry& panels) { replace(panels, standard(panels)); }

    // One panel alone over its window and back: each window has its own. Not saved.
    bool maximize(std::string_view panel, std::string_view file = {});
    void restore(std::uint32_t window = 0);
    std::optional<PanelTab> maximized(std::uint32_t window = 0) const;

    // Told by the dock of each window as it shows a panel that remembers things. True when the last one to show it was
    // another window: what this one remembers of it is then old. Not saved.
    bool shown_in(std::string_view panel, std::string_view file, std::uint32_t window);

    // Another number after every change that a file would keep, so a store sees that there is something to write.
    std::uint64_t revision() const { return revision_; }
    // Another number after anything that changes what is shown, what is not saved included (DockSerial).
    std::uint64_t serial() const { return serial_.value(); }

private:
    void changed() {
        ++revision_;
        serial_.bump();
    }
    DockNode* mutable_group_of(std::string_view panel, std::string_view file);
    DockNode* mutable_node(std::uint32_t id);
    DockNode& centre_group();
    void place(const PanelRegistry& panels, PanelTab tab, DockPlace where);
    void tidy();  // empty groups go, a split of one becomes it, splits of one direction are one

    void number_windows();
    void not_maximized(std::string_view panel, std::string_view file);  // it is leaving its place

    std::vector<DockWindow> windows_;
    std::uint32_t nextWindow_ = 1;
    std::vector<PanelTab> maximized_;  // at most one of each window
    struct Shown {
        std::string panel, file;
        std::uint32_t window = 0;
    };
    std::vector<Shown> shownIn_;  // shown_in()
    std::uint32_t nextId_ = 1;
    std::uint64_t stamp_ = 0;
    std::uint64_t revision_ = 1;
    DockSerial serial_;
};

// The same windows, trees, tabs and sizes (ids, stamps and what is maximised do not count).
bool operator==(const DockLayout& a, const DockLayout& b);

// ---- Where everything stands -----------------------------------------------------------------------------------------
struct DockRect {
    int x = 0, y = 0, width = 0, height = 0;  // pixels of the device
};

// A split or a group as it is shown. The children of a split and the handles between them cover its rectangle, and no
// two overlap.
struct DockShown {
    DockNode::Kind kind = DockNode::Kind::Group;
    std::uint32_t id = 0;    // of the node in the layout it came from
    std::uint32_t slot = 0;  // the node whose size is its length in its parent: `id`, or a split it is the rest of
    DockRect rect;
    std::vector<DockShown> children;    // a split's
    std::vector<const PanelTab*> tabs;  // a group's; they point into the layout
    int active = 0;
    bool centre = false;
    // A split's, by child: the smallest length it takes, and the one that has what the others leave (-1: none).
    std::vector<int> mins;
    int flex = -1;
    int comfort = 0;         // of the child `flex`: what a splitter leaves it at least
    std::vector<int> prefs;  // the length each child asks for
    bool squeezed = false;   // some child stands shorter than it asks for
};

struct DockMetrics {
    int width = 0, height = 0;  // of the dock, pixels
    float scale = 1.0f;
    int handle = 8;  // thickness of a splitter, pixels
    int strip = 24;  // height of a row of tabs, pixels
};

// Where the groups of a window stand (0: the main one). Panels the registry does not have are not there. Where the minimum sizes do not
// fit, side groups become tabs of another (the layout does not change, so a larger window shows them apart again).
DockShown solve_dock(const DockLayout& layout, const PanelRegistry& panels, const DockMetrics& metrics,
                     std::uint32_t window = 0);

// The new lengths (pixels) of the two children around the handle after child `before`, when it is moved `delta` pixels
// from where `shown` has it: both stay at their minimum at least, and the part with the centre at its comfortable
// length (one that is shorter already is not made shorter).
std::pair<int, int> move_handle(const DockShown& shown, std::size_t before, int delta);
// What to give DockLayout::set_sizes for that, logical units: the two, and in a window with no room for what the panels
// ask, every other one at the length it has.
std::vector<std::pair<std::uint32_t, float>> handle_sizes(const DockShown& shown, std::size_t before,
                                                          std::pair<int, int> lengths, float scale);

}  // namespace fa::toolui
