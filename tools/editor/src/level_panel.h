// The Blockout panel (Panels > Blockout) on the editor's own toolkit: a level document (*.level.json,
// docs/modeling/MODELING_LEVELS.md) as a list of brushes, a list of groups, the material slots, the character guides, the check and
// the edits that act on the selection (hollow, mirror, array, clip). The panel never writes the file: every edit is a level.*
// command (LevelHost::run), so an AI can make the same edit, and each edit is one step of the editor's Undo. The viewport tool
// (level_tool.cpp) shares LevelUi with it: what is selected, the mode and the snap.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "level_ui.h"

namespace fa::editor {

// What the panel asks of the editor (or of a test).
struct LevelHost {
    LevelUi* state = nullptr;         // the open document and what is picked in it, shared with the viewport tool
    bool editable = false;            // the game is not running
    std::string selectedDocument;     // of the LevelGeometry selected in the scene, "" none
    bool inScene = false;             // a LevelGeometry entity shows the open document
    std::function<LevelBody()> body;  // the character the guides draw, asked for while their section is open
    bool checkRunning = false, checkStale = false;
    std::function<void(const std::string& path)> open;
    std::function<void()> reload;
    std::function<void(const std::string& path)> create;
    std::function<void()> addToScene;
    // One level.* command with its undo step; false when it was refused (the user has been told).
    std::function<bool(const std::string& command, const Json& args)> run;
    // The same for an edit made from the whole of `basis`: refused when the file no longer holds it.
    std::function<bool(const std::string& command, const Json& args, const LevelDoc& basis)> runFrom;
    // Waits for a write of the document that is still on its way: `state->doc` is then the document as it is.
    std::function<void()> finishWrites;
    std::function<void()> check;
    std::function<void(int finding)> focusFinding;
    std::function<void(const std::string& message)> warn;
};

class LevelPanel {
public:
    void declare(toolui::Ui& ui, const LevelHost& host);
    // Another project: what was shown goes.
    void forget();

    // The widgets of the last build by a stable name ("lev:brushes", "lev:check", ...).
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    // The last build declared the character guides: their numbers are wanted.
    bool guides_shown() const { return guidesShown_; }

private:
    class Brushes final : public toolui::TableModel {
    public:
        std::size_t count() const override { return doc ? doc->brushes.size() : 0; }
        std::string key(std::size_t row) const override { return doc->brushes[row].id; }
        std::optional<std::size_t> index_of(std::string_view key) const override;
        std::string text(std::size_t row) const override;
        std::string cell(std::size_t row, std::string_view column) const override;
        std::uint64_t revision() const override { return version; }

        std::shared_ptr<const LevelDoc> doc;
        std::uint64_t version = 0;
        mutable std::unordered_map<std::string, std::size_t> index;
        mutable bool indexed = false;
    };

    void mark(const char* name, std::string id);
    void take_keys(toolui::Ui& ui, std::string list);
    void run(const LevelHost& host, std::string command, Json args, std::function<void()> done = {});
    void run_from(const LevelHost& host, std::function<LevelDoc(const LevelDoc&)> edit);
    bool button(toolui::Ui& ui, const char* key, const char* node, const toolui::Text& name, const toolui::Text& tip,
                bool enabled, const toolui::Text& reason, bool gives = false);  // gives: cut, not past the panel's edge
    void set_slot(const LevelHost& host, const std::string& slot, const char* field, Json value);
    void sync_lists(const LevelDoc& doc, std::uint64_t version);
    void declare_open(toolui::Ui& ui, const LevelHost& host);
    void declare_tool(toolui::Ui& ui, const LevelHost& host);
    void declare_guides(toolui::Ui& ui, const LevelHost& host, const LevelDoc& doc);
    void declare_check(toolui::Ui& ui, const LevelHost& host);
    void declare_brushes(toolui::Ui& ui, const LevelHost& host, const LevelDoc& doc);
    void declare_groups(toolui::Ui& ui, const LevelHost& host, const LevelDoc& doc);
    void declare_materials(toolui::Ui& ui, const LevelHost& host, const LevelDoc& doc);
    void declare_edits(toolui::Ui& ui, const LevelHost& host);

    std::vector<std::pair<std::string, std::string>> nodes_;
    std::vector<std::function<void()>> later_;  // commands, run when the panel is declared: they reload the document
    bool guidesShown_ = false;
    std::string shownPath_;
    std::string lastList_;  // the list that was clicked last: it gets the keyboard back after a button

    Brushes brushes_;
    toolui::Selection brushSelection_;
    toolui::TableState brushState_;
    std::vector<std::string> shownSelected_;  // LevelUi::selected as the table has it

    toolui::VectorModel groups_, slots_, findings_;
    std::uint64_t listsVersion_ = ~std::uint64_t{0};
    toolui::Selection groupSelection_, slotSelection_, findingSelection_;
    std::string formSlot_;   // the slot the material form shows: it stays while one of its fields has the keyboard
    std::string nameGroup_;  // the same for the group's name field
    int shownFocus_ = -1;    // LevelUi::checkFocus as the findings list has it
    const void* findingsJob_ = nullptr;  // the check whose findings `findings_` holds
    int pickedFinding_ = -1;             // the finding whose message is shown
};

}  // namespace fa::editor
