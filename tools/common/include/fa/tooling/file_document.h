// The document of a project's file editor (tools/editors/<name>.js, docs/EXTENDING_EDITOR.md): the file as data, its
// changes with what takes them back, and how it is written again. The editor holds it, not the script: a script that
// fails or is loaded again loses nothing. Nothing here touches the editor or the toolkit.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"

namespace fa {

inline constexpr std::size_t kMaxDocumentBytes = std::size_t(16) << 20;
inline constexpr int kMaxDocumentDepth = 128;
inline constexpr std::size_t kMaxDocumentOps = 10000;  // of one edit
inline constexpr std::size_t kMaxDocumentSteps = 200;  // of Undo
// Of memory the steps of Undo hold: the oldest go first, the newest stays whatever it holds.
inline constexpr std::size_t kMaxDocumentUndoBytes = std::size_t(64) << 20;

// How the file was written, so it is written the same way again.
struct DocumentFormat {
    bool bom = false, crlf = false;
    bool newline = true;        // ends with one
    bool inlineArrays = false;  // short lists of numbers on one line, as the engine writes scenes
    int indent = 2;             // -1: all on one line
    bool tabs = false;
};

// A file as it was read. `text` files are one string; the others are parsed JSON.
struct ReadDocument {
    std::shared_ptr<const Json> base;  // what was read
    Json doc;                          // a second copy, the one that is changed
    DocumentFormat format;
    std::string hash;     // of the bytes on disk
    std::string problem;  // why it cannot be edited, saying how to fix it; "": it can
};
ReadDocument read_document(std::string bytes, bool text);
std::string write_document(const Json& doc, const DocumentFormat& format, bool text);

using DocumentOps = std::vector<std::shared_ptr<const Json>>;

// One operation of JSON Patch: {"op": "add" | "replace" | "remove", "path": "/a/0", "value": ...}. `undo` gets the one
// that takes it back. Returns why it was refused, saying how to fix it ("": done); a refused one changes nothing.
std::string apply_document_op(Json& doc, const Json& op, Json& undo);
// `base` with every one of `ops`: what another thread works on.
Json apply_document_ops(const Json& base, const DocumentOps& ops);

// The script's side of a document: ctx.doc, ctx.edit and ctx.replace of a file editor, a function of (ctx, call) that
// returns {load(doc, ops), apply(ops)} for the runtime to keep ctx.doc with.
const char* document_prelude();

class FileDocument {
public:
    void reset(ReadDocument read);
    const Json& doc() const { return doc_; }
    const DocumentFormat& format() const { return format_; }

    // All or nothing. Edits of one `step` (one event, one drag) or with the same `gesture` until seal() are one step of
    // Undo. `applied` gets what was done, for whoever follows the document. Returns why it was refused.
    // `fromScript`: the values went through JavaScript, which has one kind of number: where one of a "replace" is what
    // the script was given, the document's stays (1.0 is not written as 1, nor a large id rounded).
    std::string edit(const Json& ops, std::uint64_t step, const std::string& gesture, DocumentOps* applied = nullptr,
                     bool fromScript = false);
    void seal();  // the gesture is over: the next edit is a step of its own
    bool undo(DocumentOps* applied = nullptr);
    bool redo(DocumentOps* applied = nullptr);
    bool can_undo() const { return !undo_.empty(); }
    bool can_redo() const { return !redo_.empty(); }
    std::size_t undo_bytes() const { return undoBytes_; }  // what the steps of Undo and Redo hold

    std::uint64_t state() const { return undo_.empty() ? bottom_ : undo_.back().id; }  // of what it holds
    std::uint64_t seq() const { return seq_; }                                         // another one after every change
    bool dirty() const { return state() != saved_; }
    void saved(std::uint64_t state) { saved_ = state; }
    void take_format(const DocumentFormat& format) { format_ = format; }  // the file's, after its version was taken

    // What other threads read: base() with every one of since() is doc().
    const std::shared_ptr<const Json>& base() const { return base_; }
    const DocumentOps& since() const { return since_; }
    std::uint64_t generation() const { return generation_; }  // of base()
    // `base` is what base() was with the first `ops` of since().
    void rebase(std::shared_ptr<const Json> base, std::size_t ops);

private:
    struct Step {
        DocumentOps forward, backward;  // backward is applied last to first
        std::string gesture;
        std::uint64_t step = 0, id = 0;
        bool sealed = false;
        std::size_t bytes = 0;  // of forward and backward
    };
    void apply(const DocumentOps& ops, bool reverse, DocumentOps* applied);
    void drop_redo();
    void trim();  // the oldest steps, while they are too many or hold too much

    Json doc_;
    std::shared_ptr<const Json> base_;
    DocumentOps since_;
    DocumentFormat format_;
    std::vector<Step> undo_, redo_;
    std::size_t undoBytes_ = 0;  // of the two
    std::uint64_t bottom_ = 0, saved_ = 0, seq_ = 0, ids_ = 0, generation_ = 0;
};

}  // namespace fa
