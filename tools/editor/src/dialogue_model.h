// The Dialogue panel's logic with no window (dialogue_panel.cpp draws it): the text of one `*.dialogue` file as the editor holds it,
// parsed again when it was edited, its problems as marks on lines and columns, the nodes with their line ranges (an outline, jump
// to), the colour spans of every line, whether it differs from the file, and what to do when the file changes on disk meanwhile.
//
// The buffer is plain UTF-8 with LF line ends and without a byte-order mark, whatever the file had: the mark and the kind of line end
// are kept apart and put back by raw_for_save(), so a file that started with a mark and used CRLF is written the same way (the
// commands of tools/authoring do the same: dialogue.restore writes the bytes it is given). Line numbers are those of the file.
//
// Nothing here reads a clock or a file: the panel passes the bytes it read and counts frames (tick()), so every rule is a test with no
// window. The parsed document is kept (parse()) for the views that come after the text: the flow graph and "play from this node".
#pragma once

#include <cstdint>
#include <string>
#include <utility>
#include <string_view>
#include <vector>

#include "fa/scene/dialogue.h"

namespace fa::editor {

// ----------------------------------------------------------------------------------------------------------- highlighting --
enum class DialogueSpanKind : std::uint8_t {
    Plain,       // spoken text, the rest
    Comment,     // `// ...`
    Directive,   // `@start`, `@speakers`, `@var`
    NodeMark,    // `==`
    NodeName,    // the name in `== name`, `-> name`, `@start name`
    Speaker,     // `elder:` and the `:` of a narration line, the names of `@speakers`
    Tag,         // `#mood:calm`, `#id:a1f3c9`
    ChoiceMark,  // `*`
    Condition,   // the brackets of `[if ...]`, `[enable ...]`, `[once]`
    Keyword,     // if elif else set call end, and the words and or not true false once enable of an expression
    Jump,        // `->`
    Variable,    // `$gold`, the name in `@var gold`
    Function,    // `visits(`, `give_item(`
    String,      // "text" or 'text' inside an expression
    Number,
    Placeholder,  // `{gold}`
    Escape,       // `\n`, `\#`, `{{`
};

// A run of bytes of one line (offsets inside the line, without the line end) of one kind.
struct DialogueSpan {
    int begin = 0;
    int end = 0;
    DialogueSpanKind kind = DialogueSpanKind::Plain;
};

// The spans of ONE line: contiguous (the gaps are Plain), in order, from the first byte to the last; empty for a blank line. It looks
// at that line only, so it works while the file does not parse. A line that is not a statement still gets its best guess.
std::vector<DialogueSpan> dialogue_highlight_line(std::string_view line);

// The byte offset in `line` of the 1-based character column of an issue (characters, not bytes; past the end = line.size()).
int dialogue_column_to_byte(std::string_view line, int column);

// ---------------------------------------------------------------------------------------------------------------- the model --
// What disk_changed() did with the bytes the file has now.
enum class DialogueDisk {
    Same,  // the file is what the panel loaded or saved (or the user chose to keep their edits over this very content)
    Reloaded,  // the file changed and the panel had no edits: the buffer is the new text
    Conflict,  // the file changed and the panel has edits: nothing was touched, conflict() is true until the user chooses
};

// What a parse of a text gives: the parser's answer and its issues together with the checker's, sorted by line and
// column (the list dialogue.check gives).
struct DialogueParsed {
    DialogueParse parse;
    std::vector<DialogueIssue> issues;
};
// Parses and checks `text`. It reads nothing else, so it can run on another thread than the model's.
DialogueParsed parse_dialogue_text(const std::string& text, const std::string& path);

class DialogueModel {
public:
    // Frames of quiet after an edit before the text is parsed again (tick() counts them): a burst of typing parses once.
    static constexpr int kReparseIdleTicks = 8;

    // ---- the file
    // Starts on the file `path` (a project path) whose bytes are `raw`: a UTF-8 mark and CRLF line ends are noted and taken out of the
    // buffer. Parses at once (but see parse_at_once_up_to). Edits and notes of the previous file are gone.
    void open(std::string path, std::string_view raw);
    // A load of a longer text than this leaves the model stale, with no problems and no nodes: whoever shows it parses
    // it aside and hands the parse to adopt(). flush() still parses at once.
    void parse_at_once_up_to(std::size_t bytes) { parseAtOnce_ = bytes; }
    void close();
    bool is_open() const { return open_; }
    const std::string& path() const { return path_; }
    // The name without folders and without ".dialogue" (the stem of its localization keys).
    std::string stem() const;

    // ---- the buffer. text_ref() is what the ImGui text field edits in place; call edited() right after a frame in which it changed.
    const std::string& text() const { return text_; }
    std::string& text_ref() { return text_; }
    void edited();  // the buffer changed: a new revision, the quiet counter restarts, dirty is looked at again
    void set_text(std::string text);  // replaces the buffer (not a file load): edited() included, parsed at once
    // The text as the panel's editor has it: like edited(), with the new text (no parse here).
    void edit_text(std::string text) {
        text_ = std::move(text);
        edited();
    }
    std::uint64_t revision() const { return revision_; }  // never goes back, close() included
    // Another value each time the buffer was replaced by something that is not typing: a load, set_text, take_disk.
    std::uint64_t replaced() const { return replaced_; }
    bool dirty() const { return dirty_; }

    // ---- parsing
    // Once per UI frame: parses again when the buffer changed and kReparseIdleTicks frames passed without an edit.
    void tick();
    // Parses now if the last parse is not of the current text.
    void flush();
    // Takes a parse made elsewhere of the text as it was at `revision`. False and nothing changes when the buffer is
    // another one by now.
    bool adopt(DialogueParsed parsed, std::uint64_t revision);
    bool stale() const { return parsedRevision_ != revision_; }
    std::uint64_t parsed_revision() const { return parsedRevision_; }
    int parse_count() const { return parseCount_; }  // how many times the text was parsed (a test of the debounce)
    const DialogueParse& parse() const { return parse_; }
    const DialogueDoc& doc() const { return parse_.doc; }
    // The parser's issues and the checker's, one list sorted by line and column (the same as dialogue.check gives).
    const std::vector<DialogueIssue>& issues() const { return issues_; }
    int errors() const { return errors_; }
    int warnings() const { return warnings_; }
    int missing_ids() const { return missingIds_; }  // texts that have no written `#id:` (dialogue.fix_ids writes them)
    // Indexes into issues() of the issues whose line is `line` (1-based); empty when none.
    const std::vector<int>& issues_on_line(int line) const;
    // Errors and warnings whose line is in [first, last].
    void issue_counts(int first, int last, int* errors, int* warnings) const;
    // Errors and warnings inside node `index` of doc().nodes, counted once per parse (the Nodes list reads it every frame).
    void node_counts(std::size_t index, int* errors, int* warnings) const;
    // The node whose lines (header to endLine) contain `line` (1-based) or nullptr (a line before the first node).
    const DialogueNode* node_at_line(int line) const;

    // ---- lines
    int line_count() const { return int(lineStart_.size()); }
    std::string_view line_view(int index) const;  // 0-based, without the line end
    // The spans of line `index` (0-based), kept until the next edit.
    const std::vector<DialogueSpan>& spans(int index);
    // The byte offset in the buffer of a 1-based line and column (characters); clamped into the buffer.
    int offset_of(int line, int column) const;
    // The 1-based line and character column of a byte offset.
    void position_of(int offset, int* line, int* column) const;

    // ---- the file on disk
    // The bytes a save writes: the mark and the line ends the file had, around the buffer.
    std::string raw_for_save() const;
    // The panel wrote raw_for_save() (or the bytes the user chose to keep): the buffer is what the file holds now.
    void mark_saved(std::string_view rawWritten);
    // The bytes the file has on disk now (the panel looks every half second). See DialogueDisk.
    DialogueDisk disk_changed(std::string_view rawNow);
    // The file is gone. The buffer is kept; a save writes it again.
    void disk_gone();
    bool missing() const { return missing_; }
    bool conflict() const { return conflict_; }
    // The user chose: take the file's text, losing the edits (needs the bytes of the file), or keep the edits (the next change of the
    // file asks again; a save writes over it).
    void take_disk(std::string_view rawNow);
    void keep_mine();
    // The file had both LF and CRLF line ends: a save writes them all as the first kind (the panel says so).
    bool mixed_line_ends() const { return mixedEol_; }
    bool has_bom() const { return bom_; }
    bool crlf() const { return crlf_; }

private:
    void
    load(std::string_view raw);  // splits the mark and the line ends off raw, makes it the buffer and the saved copy
    void relayout();
    void reparse();
    void forget_parse();

    std::size_t parseAtOnce_ = static_cast<std::size_t>(-1);
    bool open_ = false;
    std::string path_;
    std::string text_;
    std::string savedText_;  // the buffer as the file has it (without mark, LF)
    std::string savedRaw_;   // the bytes of the file as loaded or last written
    std::string keptRaw_;    // the disk bytes the user chose to keep their edits against
    bool bom_ = false, crlf_ = false, mixedEol_ = false;
    bool dirty_ = false, conflict_ = false, missing_ = false;
    std::uint64_t revision_ = 1, parsedRevision_ = 0, replaced_ = 0;
    int idle_ = 0, parseCount_ = 0;
    DialogueParse parse_;
    std::vector<DialogueIssue> issues_;
    std::vector<std::pair<int, int>> nodeCounts_;  // [node] = {errors, warnings}, parallel to doc().nodes
    std::vector<std::vector<int>> issuesByLine_;   // [line] for 1-based lines, [0] unused
    int errors_ = 0, warnings_ = 0, missingIds_ = 0;
    std::vector<int> lineStart_;
    std::vector<std::vector<DialogueSpan>> spanCache_;
    std::vector<char> spanValid_;
    std::vector<int> noIssues_;
};

}  // namespace fa::editor
