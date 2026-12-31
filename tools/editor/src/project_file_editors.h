// A project's own file editors (tools/editors/<name>.js, docs/EXTENDING_EDITOR.md): what a file says of itself without
// running, and what an open tab holds. The tabs are run by ProjectWindows (project_file_editors.cpp) with the runtime
// of the project's windows; the document is the editor's (fa/tooling/file_document.h), never the script's.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "background_job.h"
#include "fa/core/json.h"
#include "fa/toolui/icons.h"
#include "fa/toolui/widgets/lists.h"
#include "file_kinds.h"
#include "fa/tooling/file_document.h"

namespace fa::editor {

inline constexpr std::string_view kEditorPanelPrefix = "edit.";  // the dock's panel of the editor <name>
inline constexpr std::size_t kMaxDocumentTabs = 32;              // files open in the project's editors at once
inline constexpr std::size_t kMaxFileEndings = 4;                // of one editor
inline constexpr std::size_t kMaxSchemaErrors = 100;             // said at once
inline constexpr std::size_t kMaxDifferences = 100;              // listed by "Compare"
inline constexpr std::size_t kMaxTypedTextBytes = std::size_t(256) << 10;  // a text file shown in a box of its own

struct EditorHead {
    std::string problem;  // why the file makes no editor, saying how to fix it; "": it does
    Json title;           // a string or {"en", "es"}
    std::vector<std::string> endings;
    std::string name;   // kind.name: what one of its files is called
    std::string badge;  // on a tile, 4 letters at most
    toolui::Icon icon = toolui::Icon::File;
    std::shared_ptr<const Json> start;  // `new`: what a new file holds; null: the editor makes none
    bool text = false;                  // format: "text"
    std::string schema;                 // from the project; "": none
};
EditorHead scan_editor_head(const std::string& source);

// Why the editor cannot take the ending: a kind of the editor's own or of the engine's files has it. "": it is free.
// `own` is the id of the editor's kind, whose endings it may take again.
std::string editor_ending_refused(std::string_view ending, const FileKinds& kinds, std::string_view own);

// ---- What an open tab holds -----------------------------------------------------------------------------------------

struct DocumentLoaded {
    ReadDocument read;
    bool gone = false, readOnly = false;
};
struct DocumentLooked {
    enum class What : std::uint8_t { Same, Changed, Gone };
    What what = What::Same;
    std::shared_ptr<ReadDocument> read;    // of Changed
    std::vector<std::string> differences;  // of Changed, when the tab had changes of its own
    bool readOnly = false;
    std::uint64_t generation = 0;  // FileTab::diskGeneration when it was asked
};
struct DocumentSaved {
    enum class What : std::uint8_t { Saved, Conflict, Gone, Failed };
    What what = What::Failed;
    std::string error, hint;               // of Failed
    std::string hash;                      // of what was written
    std::uint64_t state = 0;               // FileDocument::state() that was written
    std::shared_ptr<ReadDocument> theirs;  // of Conflict
    std::vector<std::string> differences;  // of Conflict
};
struct DocumentChecked {
    std::uint64_t seq = 0;
    Json errors = Json::array();         // [{"pointer", "message", "hint"}]
    std::string problem;                 // of the schema itself
    std::shared_ptr<const Json> schema;  // what was checked against
};
struct DocumentRebased {
    std::shared_ptr<const Json> base;
    std::size_t ops = 0;
    std::uint64_t generation = 0;
};

// One file open in an editor of the project.
struct FileTab {
    std::string editor;  // "editors/<name>"
    std::string name;    // <name>
    std::string file;    // from the project, with '/'
    FileDocument document;
    bool text = false;
    bool loaded = false, readOnly = false;
    std::string problem;   // why it cannot be edited
    std::string diskHash;  // of the file when it was last read or written
    enum class Outside : std::uint8_t { None, Changed, Gone };
    Outside outside = Outside::None;               // what happened to the file that the person has to answer
    std::shared_ptr<ReadDocument> theirs;          // of Changed
    std::vector<std::string> differences;          // "see both": where they differ, and what each holds
    bool compare = false;                          // the differences are listed
    std::uint64_t foreignSeq = 0;                  // of the last change the script did not make
    std::uint64_t diskGeneration = 1;              // another after every write: a look that crossed one is dropped
    std::string schemaPath;                        // "": none
    std::uint64_t checkedSeq = ~std::uint64_t(0);  // of the last check
    std::uint64_t checkedFiles = 0;                // and the files it saw
    Json errors = Json::array();
    std::string schemaProblem;
    std::shared_ptr<const Json> schema;
    BackgroundJob<DocumentLoaded> loading;
    BackgroundJob<DocumentLooked> looking;
    BackgroundJob<DocumentSaved> saving;
    BackgroundJob<DocumentChecked> checking;
    BackgroundJob<DocumentRebased> rebasing;
    double lookedAt = 0.0;
    std::uint64_t filesSeen = 0;
    bool inSight = false;  // the dock declared it in the last build
    // The view of fields.
    bool fields = false;  // chosen over the script's view
    toolui::Selection selection;
    toolui::OpenKeys open;
    std::unique_ptr<toolui::TreeModel> tree;
    std::string newKey;  // typed for a new member of an object
    std::string reveal;  // the row the tree scrolls to at the next build
};

}  // namespace fa::editor
