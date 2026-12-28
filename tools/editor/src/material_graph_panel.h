// The Graph panel (docs/editor/EDITOR_PANELS_WORLD.md, "Graph panel"): the nodes of one material, the pictures on
// them, the material's own preview and its properties. It asks its host for everything else and knows no editor:
// tools/editor/tests/material_graph_panel_tests.cpp covers it. Every change of the graph goes through GraphModel.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/node_graph.h"
#include "fa/toolui/widgets/pickers.h"
#include "graph_model.h"
#include "image_picture.h"
#include "material_graph_thumbs.h"

namespace fa::editor {

class GraphPreview;

inline constexpr double kGraphMinZoom = 0.3, kGraphMaxZoom = 2.5;

struct MaterialGraphHost {
    GraphModel* model = nullptr;      // the editor's; the panel does nothing without one
    GraphPreview* preview = nullptr;  // none: no preview, and no compiler's errors on the nodes
    std::function<std::vector<std::string>()> documents;  // the *.material.json of the project, relative, sorted
    std::function<void(const std::string& message, int level)> notify;
    std::function<void(const GraphEditOutcome&)> edited;  // every edit ends here: the Undo step, or why it failed
    std::function<void()> filesChanged;                   // the panel wrote files of the project
    // Another number when files of the project changed: the open material is looked at again. None: at every update.
    std::function<std::uint64_t()> filesRevision;
    toolui::ColorAt dropper;  // the editor's eyedropper; none: the colours have no button for it
};

// What the panel keeps that is not a widget's own.
struct MaterialGraphViewState {
    toolui::CanvasView canvas;
    bool fitNext = true;
    bool pictures = true;  // on the nodes
    std::string newKind = "mesh";
    std::string openError, pendingOpen;  // the last open that failed, and of which file
};

// The question the panel is waiting for an answer to.
struct MaterialGraphQuestion {
    enum class Kind { None, ChangedOnDisk, Snippet, Discard };
    Kind kind = Kind::None;
    bool force = false;              // ChangedOnDisk: what Save was asked with
    bool overwriteExternal = false;  // Snippet: the file question was answered already
    std::string rel;                 // Discard: what would be opened
    bool start = false, create = false;
    std::string newKind;
};

class MaterialGraphPanel {
public:
    // `pictures` outlives the panel. threaded = false: the pictures are made inside update() (tests).
    explicit MaterialGraphPanel(PictureStore& pictures, bool threaded = true);
    ~MaterialGraphPanel();
    MaterialGraphPanel(const MaterialGraphPanel&) = delete;
    MaterialGraphPanel& operator=(const MaterialGraphPanel&) = delete;

    // One build of the panel, in front. `ui.invalidate()` and `wake_in` ask for what comes next.
    void declare(toolui::Ui& ui, const MaterialGraphHost& host);
    // Once a frame while it is in front, also with no build: the pictures that arrived, the file on disk.
    // True: what it shows changed, build again.
    bool update(toolui::Ui& ui, const MaterialGraphHost& host);
    // Not in front: a gesture half way is given up and no picture is made.
    void idle(const MaterialGraphHost& host);

    // Opens `rel` (a material with a graph; `startGraph`: one without, which gets an empty graph). The document open
    // stays when it is the one asked for. With unsaved changes of another it asks first, unless `discard`. False:
    // nothing was opened (it asks, or it could not: view().openError).
    bool open(const MaterialGraphHost& host, const std::string& rel, bool startGraph, bool discard);
    // A new material of `kind` with an empty graph under a free name, opened. Asks first as open() does.
    void create(const MaterialGraphHost& host, const std::string& kind, bool discard);
    // Writes the graph and its shader snippet. Asks before it replaces a change made outside or a snippet edited by
    // hand, unless told to.
    void save(const MaterialGraphHost& host, bool force, bool overwriteExternal = false);
    // Ctrl+S (the menu) with the keyboard in the panel.
    bool can_save(const MaterialGraphHost& host) const;
    void close(const MaterialGraphHost& host);
    void forget_project();
    // The document was changed from outside the panel (Undo): what was half done belonged to the one before.
    void document_changed();

    MaterialGraphViewState& view() { return view_; }
    const MaterialGraphQuestion& question() const { return question_; }
    void focus_canvas() { wantsCanvas_ = true; }
    bool focused(const toolui::Ui& ui) const;
    bool dragging() const { return moving_ || !editing_.empty(); }
    int canvas_builds() const { return canvasBuilds_; }  // how often the whole graph was read (the tests count them)
    const GraphThumbs& thumbs() const { return thumbs_; }

    // The nodes of the last build, by what an autotest calls them ("gr:save", "gr:canvas", "gr:in:noise.scale").
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    std::string node(const std::string& name) const;  // "": not declared
    // Where a socket of a node (or, with no port, the middle of its title) is on screen, logical units of the window.
    std::optional<Vec2> graph_to_window(const toolui::Ui& ui, const std::string& node, const std::string& port,
                                        bool output) const;
    Vec2 canvas_to_window(const toolui::Ui& ui, double x, double y) const;

private:
    struct Canvas;  // the graph as the node graph widget reads it
    struct Input;   // an input of a node that no link feeds
    enum class Popup { None, Palette, NodeMenu, GroupMenu, LinkMenu, Text };
    struct Menu {
        Popup kind = Popup::None;
        Rect at;                  // framebuffer pixels
        toolui::CanvasPoint point;  // canvas units
        std::string key;          // the node or group
        std::optional<toolui::GraphLink> link;
        std::optional<toolui::GraphPort> from;  // the socket a link was dropped from
        std::string text;                       // of a comment or a group's title
        std::string query;                      // of the palette, as it was last typed
        std::uint64_t serial = 0;               // another for every palette
        bool keyboard = false;
        bool first = true;
    };

    void track(const std::string& name, std::string nodeId) { nodes_.emplace_back(name, std::move(nodeId)); }
    void toolbar(toolui::Ui& ui, const MaterialGraphHost& host);
    void actions(toolui::Ui& ui, const MaterialGraphHost& host);
    void banners(toolui::Ui& ui, const MaterialGraphHost& host);
    void look_at_files(const MaterialGraphHost& host);  // the list of materials, again when files changed
    void status(toolui::Ui& ui, const MaterialGraphHost& host);
    void questions(toolui::Ui& ui, const MaterialGraphHost& host);
    // material_graph_canvas.cpp
    void canvas(toolui::Ui& ui, const MaterialGraphHost& host);
    void sync(GraphModel& model);
    void node_body(toolui::Ui& ui, const MaterialGraphHost& host, std::string_view key);
    void node_field(toolui::Ui& ui, const MaterialGraphHost& host, std::string_view key, std::string_view socket);
    // The field of the value of an input ("color", number or vector), and what it does to the graph.
    void value_widget(toolui::Ui& ui, const MaterialGraphHost& host, const std::string& node, const Input& input,
                      const std::string& track, float width);
    void value_edit(const MaterialGraphHost& host, const std::string& node, const std::string& port,
                    const toolui::WidgetResult& result, const Json& value);
    void canvas_result(toolui::Ui& ui, const MaterialGraphHost& host, const toolui::GraphViewResult& result);
    void popups(toolui::Ui& ui, const MaterialGraphHost& host);
    void palette(toolui::Ui& ui, const MaterialGraphHost& host);
    void open_palette(toolui::Ui& ui, Rect at, toolui::CanvasPoint point, std::optional<toolui::GraphPort> from);
    void add_from_palette(toolui::Ui& ui, const MaterialGraphHost& host, const std::string& type);
    void open_text(Rect at, const std::string& key, const std::string& text);  // a comment or a group's title
    void text_popup(toolui::Ui& ui, const MaterialGraphHost& host);
    toolui::Text hover_text(const toolui::Ui& ui, const toolui::GraphHover& hover) const;
    void align(const MaterialGraphHost& host, const std::string& how);
    void group_selection(const MaterialGraphHost& host);
    void copy_selection(toolui::Ui& ui, const MaterialGraphHost& host, bool cut);
    void paste(toolui::Ui& ui, const MaterialGraphHost& host, std::optional<toolui::CanvasPoint> at);
    void duplicate_selection(const MaterialGraphHost& host);
    void delete_selection(const MaterialGraphHost& host);
    toolui::CanvasPoint view_centre() const;
    void report(const MaterialGraphHost& host, const GraphEditOutcome& outcome);
    void finish_edit(const MaterialGraphHost& host, bool keep);  // ends a value gesture
    void give_up(const MaterialGraphHost& host);                 // a move or a value half way
    void reset_document_state();

    PictureStore& store_;
    GraphThumbs thumbs_;
    MaterialGraphViewState view_;
    MaterialGraphQuestion question_;
    Menu menu_;
    std::vector<std::pair<std::string, std::string>> nodes_;
    std::string root_, canvasId_, searchId_;
    bool wantsCanvas_ = false;
    const MaterialGraphHost* host_ = nullptr;  // only while declare() runs
    GraphModel* model_ = nullptr;              // the host's, of the last declare()

    std::unique_ptr<Canvas> canvas_;
    toolui::Selection selection_;     // node keys and "group:<id>"
    std::set<std::string> seenSelected_;  // the model's selection as the panel knows it
    std::optional<toolui::GraphLink> selectedLink_;
    std::vector<std::string> wanted_;     // the nodes whose pictures the last build drew
    Vec2 canvasSize_;                     // logical units, of the last build
    // a drag of nodes or groups
    bool moving_ = false;
    std::map<std::string, Vec2> movedNodes_;
    std::map<std::string, std::array<double, 4>> movedGroups_;
    // a value being dragged or typed: "node.port", one gesture of the model
    std::string editing_;
    bool editingSeen_ = false;
    std::string refused_;  // why the last link was not made
    std::uint64_t serial_ = 1;  // another for every document: what a widget holds for one is not put into the next
    std::string shownPath_;  // the document the state above belongs to
    std::vector<std::string> documents_;
    std::uint64_t filesSeen_ = 0;
    bool filesLooked_ = false;
    double polledAt_ = -1;
    std::uint64_t seenRevision_ = 0;  // of the model, as the last build showed it
    int seenCompiles_ = -1;           // of the preview
    int canvasBuilds_ = 0;
    bool picturesBusy_ = false;
};

}  // namespace fa::editor
