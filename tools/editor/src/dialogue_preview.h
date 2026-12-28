// "Play from this node" of the Dialogue panel with no window (dialogue_panel.cpp shows it): a DialogueRunner (dialogue_runner.h)
// that plays a document held in memory on a World of its own. It is the runner's pure API, stepped by calls: it touches neither the
// editor's scene nor a play session, reads no file (the document it plays is the parse of the panel's BUFFER, edits included) and sends
// its events to this object instead of to a game. It keeps what a player would have seen (the lines said, the choices taken, the `call`
// statements the game would have run), the variables, the nodes visited and the last error of the runner.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/dialogue.h"
#include "fa/scene/dialogue_runner.h"
#include "fa/scene/world.h"

namespace fa::editor {

class DialoguePreview {
public:
    // Entries of the transcript are capped by count (the oldest go first): a loop that never ends shows its last lines.
    static constexpr int kMaxTranscript = 400;

    enum class State { Idle, Line, Choices, Ended };

    struct Entry {
        enum class Kind { Line, Chosen, Call, Ended, Error } kind = Kind::Line;
        std::string speaker;  // Line
        std::string text;     // Line: the text; Chosen: the option; Call: "name(args)"; Ended / Error: the reason
        std::string tags;     // Line: "#mood:calm #x"
        std::string node;
        std::string id;
        std::string voice;  // Line: the voice clip of the line, a project path; empty: none
        int line = 0;       // Error: the line of the document the runner names (0 = none)
    };

    struct Choice {
        int index = 0;  // what choose() takes
        std::string text;
        bool enabled = true;
        std::string reason;  // why a disabled one is
        std::string tags;
    };

    // A variable as the table shows it.
    struct Var {
        std::string name;
        ExprValue::Kind kind = ExprValue::Kind::Number;
        Json value;            // now (while playing) or at the start (before)
        bool changed = false;  // this step changed it
    };

    DialoguePreview();
    DialoguePreview(const DialoguePreview&) = delete;  // the host's callbacks point at this object
    DialoguePreview& operator=(const DialoguePreview&) = delete;

    // How a text is told in the language asked for and where its voice clip is (DialogueHost::localize and ::voice).
    // Without them a line is its text as written and has no clip.
    void set_services(
        std::function<std::string(const std::string& key, const std::string& text, const Json& args)> localize,
        std::function<std::string(const std::string& stem, const std::string& id, const std::string& tag)> voice) {
        host_.localize = std::move(localize);
        host_.voice = std::move(voice);
        if (running()) refresh();  // what is shown now is told again
    }

    // The document to play next (a copy: the buffer may change while a conversation runs, which keeps the version it started with).
    // The first values of the variables are those of its `@var`s; a value the user set stays when the name and kind are the same.
    void load(const DialogueDoc& doc, const std::string& file);
    bool loaded() const { return doc_ != nullptr; }
    const DialogueDoc* doc() const { return doc_.get(); }

    // Begins at `node` ("" = the document's start node) with the first values of the variables. False with error() set when the node
    // does not exist or the runner fails at once; a failing conversation ends and shows the error.
    bool start(const std::string& node);
    bool restart() { return start(startedAt_); }
    bool advance();          // Continue: from a line to the next
    bool choose(int index);  // an option of choices() by its index; a disabled one is refused with its reason
    void stop();
    // Sets a variable: the first value of the next start when no conversation runs, else the value now. The value must be of the
    // variable's kind.
    bool set_variable(const std::string& name, const Json& value);

    State state() const { return state_; }
    bool running() const { return state_ == State::Line || state_ == State::Choices; }
    bool started() const { return started_; }
    const std::string& node() const { return node_; }  // the node the conversation is in
    const std::string& started_at() const { return startedAt_; }
    const std::vector<Entry>& transcript() const { return transcript_; }
    std::uint64_t pushed() const {
        return pushed_;
    }  // entries ever added (the transcript drops the oldest: its size does not tell)
    // The line shown now (state Line), the options shown now (state Choices).
    const Entry* current_line() const { return state_ == State::Line ? &lastLine_ : nullptr; }
    const std::vector<Choice>& choices() const { return choices_; }
    const std::vector<Var>& variables() const { return vars_; }
    const std::string& error() const { return error_; }
    int error_line() const { return errorLine_; }  // of the document, 0 when the message names none

    // The nodes the conversation went through, in order (a node entered twice appears twice), and how many times each was entered.
    const std::vector<std::string>& path() const { return path_; }
    bool visited(const std::string& node) const { return visits_.count(node) != 0; }
    // True when the conversation went from `from` straight to `to` (a jump or a choice).
    bool traversed(const std::string& from, const std::string& to) const { return edges_.count({from, to}) != 0; }

private:
    void absorb();                                 // takes the events of the last call
    void refresh();                                // state, options and variables from the runner
    bool finish_call(const Result<void>& result);  // the common end of start / advance / choose
    void rebuild_variables();                      // the table shows the first values of the next start
    void push(Entry e);

    std::unique_ptr<World> world_;
    Entity entity_;
    DialogueHost host_;
    std::shared_ptr<const DialogueDoc> doc_;     // the latest parse of the buffer: what the next start plays
    std::shared_ptr<const DialogueDoc> runDoc_;  // the one the conversation that runs (or ran last) started with
    std::string file_;
    std::vector<std::pair<std::string, Json>> events_;
    State state_ = State::Idle;
    bool started_ = false;
    std::string node_, startedAt_, error_;
    int errorLine_ = 0;
    std::vector<Entry> transcript_;
    std::uint64_t pushed_ = 0;
    Entry lastLine_;
    std::vector<Choice> choices_;
    std::vector<Var> vars_;
    Json startVars_ = Json::object();
    Json before_ = Json::object();  // the variables before the last call (what `changed` compares with)
    std::vector<std::string> path_;
    std::set<std::string> visits_;
    std::set<std::pair<std::string, std::string>> edges_;
};

}  // namespace fa::editor
