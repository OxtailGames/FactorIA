// A panel for every tool of the project (docs/PROJECT_WINDOWS.md, "A panel for every tool"): each command that
// tools/<name>.js registers is a panel of the dock, project.<name>, with a form made from its input schema
// (tool_form_model.h), a Run button, the result and the last runs. The tool runs on the main thread, as a command does:
// it is one step of Undo, with the rights of whoever pressed and of the text that runs. The tool files are read off the
// main thread, only to know when one appeared, changed or went away and what an allowance of it holds.
//
// Everything here runs on the main thread. One lives as long as the project's frame (Shell).
#pragma once

#include <atomic>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <vector>

#include "background_job.h"
#include "code_place.h"
#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "inspector_drawers.h"
#include "tool_form_model.h"

namespace fa::editor {

class Editor;

class ToolForms {
public:
    explicit ToolForms(Editor& editor);
    ~ToolForms() = default;
    ToolForms(const ToolForms&) = delete;
    ToolForms& operator=(const ToolForms&) = delete;

    void frame();   // before the dock is declared: the files, the panels, a run that waited for the screen to say so
    void events();  // after the build ended: the Run that was pressed
    // The person just trusted the project: its tools, as last read, run as their files say.
    void let_run_what_is_there();

    // Tests: whether nothing is being read, waiting to run or being written out; and the id of the node the last build
    // of a tool's panel declared for `what`: a field's JSON pointer, "run", "stop", "copy", "trust", "<pointer>:add"...
    bool idle() const;
    std::string node(std::string_view tool, std::string_view what) const;
    void look_again() { seen_ = kNever; }

private:
    static constexpr std::uint64_t kNever = ~std::uint64_t(0);

    // What a scan read of one file under tools/.
    struct File {
        std::string hash;  // as ScriptSystem::loaded_tools() says it
        std::string key;   // of the text and of everything it imports: what an allowance holds
        bool operator==(const File&) const = default;
    };
    struct Scanned {
        std::map<std::string, File> files;  // by path from the project
        std::set<std::string> windows;      // ids of tools/windows/<id>.js: a window wins over the form of its name
    };
    struct Outcome {
        bool ok = false;
        std::string code, message, hint;
        std::string at;       // the file an error names, from the project
        int line = 0;         // and the line
        std::string pointer;  // of the field an error names
        std::vector<std::string> progress;
        toolform::Shown shown;
    };
    struct Tool {
        std::string name, panel, file;
        std::string summary, description;
        std::string hash;    // of the text that is loaded
        std::string reason;  // why it is not loaded
        CapabilitySet asks;
        Json input;
        toolform::Field form;
        bool there = false;   // the script system knows it now
        bool loaded = false;  // and it can run
        bool describing = false;
        bool typing = false;  // a number is being typed, in the build that goes on
        std::string note;     // why the last press did nothing
        std::vector<toolform::FieldError> errors;
        std::vector<bool> claimed;  // which of them a field said, in the build that goes on
        std::optional<Outcome> last;
        CodePlace place;  // where the last error happened
        // Passwords: held only until the run that uses them, and by whom they were typed.
        std::map<std::string, std::string> secrets;
        std::set<std::string> secretsOfAgent;
        std::set<std::string> openLists;  // pointers whose drop-down is open
        std::map<std::string, std::string, std::less<>> nodes;
    };
    struct Request {
        std::string tool;
        bool byAgent = false;
        int frames = 0;  // request_: drawn since the press; pressed_: still to draw before it counts
    };
    // What a build did to a list, applied once the whole form was declared (what a field held is written first).
    struct RowChange {
        std::string list;
        std::size_t row = 0;
        enum class Op : std::uint8_t { Add, Remove, Up, Down } op = Op::Add;
        const toolform::Field* field = nullptr;
    };

    void scan();
    void take(Scanned found);
    void sync_panels();
    void add_missing_from_layout();
    void register_panel(Tool& t);
    void declare(const std::string& name);
    void declare_field(Tool& t, const toolform::Field& field, const std::string& pointer, bool item,
                       const std::string& title);
    void declare_list(Tool& t, const toolform::Field& field, const std::string& pointer, const std::string& title);
    void declare_variant(Tool& t, const toolform::Field& field, const std::string& pointer, bool item,
                         const std::string& title);
    void declare_errors(Tool& t, const std::string& pointer, bool leaf);
    void declare_result(Tool& t);
    void declare_runs(Tool& t);
    void apply(Tool& t, const RowChange& change);
    // A change of the form's value at `pointer`, nullopt: none is given. False (and a note): an agent may not touch
    // what the person typed.
    bool write(Tool& t, const std::string& pointer, std::optional<Json> value);
    bool may_change(Tool& t, const std::string& pointer);
    void press(Tool& t, bool byAgent);  // the Run button
    // What a run would be sent, checked as the call checks it; nullopt (and the errors in the form) when it would fail.
    std::optional<Json> arguments(Tool& t, bool byAgent);
    void run(Tool& t, bool byAgent);
    void apply_files(const Scanned& found);
    std::optional<File> read_now(const std::string& path) const;
    toolform::State& state(const std::string& name);
    bool verified() const;
    bool busy(const Tool& t) const { return request_ && request_->tool == t.name; }
    bool by_agent() const;  // this build acts for an agent (held to its set, or fed its press)

    Editor& editor_;
    BackgroundJob<Scanned> job_;
    bool scanning_ = false;
    bool scanned_ = false;
    std::uint64_t seen_ = kNever;  // the files' revision at the last scan
    std::uint64_t filesSeen_ = 0;  // of files_due()
    double lookedAt_ = 0.0;
    std::uint64_t toolsSeen_ = kNever;  // ScriptSystem::tools_revision() the panels were made of
    Scanned files_;
    std::map<std::string, Tool, std::less<>> tools_;
    std::optional<Request> pressed_;  // Run, pressed in the build that goes on
    std::optional<Request> request_;  // a person's Run, waiting for the screen to say so
    std::vector<RowChange> changes_;
    void record(Tool& t, const CommandResult& r, const Json& values, const std::vector<std::string>& secrets);
    BackgroundJob<toolform::Shown> format_;  // a result being written out
    std::string formatting_;                 // of which tool; "": none
    std::uint64_t steps_ = 0;
    EntityChoices entities_;
    std::vector<toolui::DropOption> fileOptions_;
    std::uint64_t fileOptionsOf_ = kNever;  // the list's revision
    std::set<std::string> paths_;           // of the list, for the links of a result
    std::uint64_t pathsOf_ = kNever;
};

}  // namespace fa::editor
