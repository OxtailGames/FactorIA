// The Dialogue panel: what dialogue_panel.h declares. The text is a virtual text widget (it draws the lines on screen,
// whatever the length of the file) with the parser's problems beside their lines; the graph is a second view of the SAME
// buffer, made again only when it was parsed again; the preview runs a DialogueRunner on the buffer in a World of its
// own. A text above kParseInFrame is parsed on another thread.
#include "dialogue_panel.h"

#include <algorithm>
#include <cmath>
#include <map>
#include <set>

#include "fa/runtime/project.h"
#include "fa/scene/dialogue.h"
#include "fa/scene/expr.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/tabs.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
using toolui::Text;

namespace {

constexpr double kBoxBody = double(DialogueLayout::kBoxH) - toolui::kGraphHeader - toolui::kGraphRow - 8.0;
constexpr double kStubW = 150.0, kStubGap = 70.0, kStubStep = 56.0;  // the "missing" box of a jump to no node
constexpr float kSideWidth = 240.0f, kVariablesWidth = 280.0f;
constexpr std::size_t kMaxIssueRows = 10000, kMaxVariables = 500, kMaxChoices = 100;
constexpr int kLabelClip = 28;
constexpr const char* kStub = "?missing:";

class DialogueTokenizer final : public toolui::TextTokenizer {
public:
    int tokenize(std::string_view line, int state, std::vector<toolui::TextToken>& out) const override {
        for (const DialogueSpan& span : dialogue_highlight_line(line)) {
            const toolui::SyntaxRole role = role_of(span.kind);
            if (role != toolui::SyntaxRole::Plain)
                out.push_back({std::uint32_t(span.begin), std::uint32_t(span.end), role});
        }
        return state;
    }

private:
    static toolui::SyntaxRole role_of(DialogueSpanKind kind) {
        using toolui::SyntaxRole;
        switch (kind) {
            case DialogueSpanKind::Plain: return SyntaxRole::Plain;
            case DialogueSpanKind::Comment:
            case DialogueSpanKind::Tag: return SyntaxRole::Comment;
            case DialogueSpanKind::Directive:
            case DialogueSpanKind::NodeMark:
            case DialogueSpanKind::Keyword:
            case DialogueSpanKind::Jump:
            case DialogueSpanKind::ChoiceMark: return SyntaxRole::Keyword;
            case DialogueSpanKind::NodeName:
            case DialogueSpanKind::Variable: return SyntaxRole::Type;
            case DialogueSpanKind::Speaker:
            case DialogueSpanKind::Function: return SyntaxRole::Function;
            case DialogueSpanKind::Condition: return SyntaxRole::Punctuation;
            case DialogueSpanKind::String:
            case DialogueSpanKind::Escape: return SyntaxRole::String;
            case DialogueSpanKind::Number:
            case DialogueSpanKind::Placeholder: return SyntaxRole::Number;
        }
        return SyntaxRole::Plain;
    }
};

// What was said in the preview: the speaker, the option taken and what the game would have run stand out.
class TranscriptTokenizer final : public toolui::TextTokenizer {
public:
    int tokenize(std::string_view line, int state, std::vector<toolui::TextToken>& out) const override {
        const auto whole = [&](toolui::SyntaxRole role) { out.push_back({0, std::uint32_t(line.size()), role}); };
        if (line.starts_with("> ")) {
            whole(toolui::SyntaxRole::Keyword);
        } else if (line.starts_with("-- ")) {
            whole(toolui::SyntaxRole::Comment);
        } else if (line.starts_with("call ")) {
            whole(toolui::SyntaxRole::Function);
        } else if (const std::size_t colon = line.find(": "); colon != std::string_view::npos && colon < 40) {
            out.push_back({0, std::uint32_t(colon + 1), toolui::SyntaxRole::Type});
        }
        return state;
    }
};

toolui::Layout filling(toolui::Direction direction = toolui::Direction::Column) {
    toolui::Layout layout;
    layout.direction = direction;
    layout.grow = 1.0f;
    layout.minWidth = layout.minHeight = 0.0f;
    return layout;
}

toolui::Layout wrapping_row() {
    toolui::Layout layout;
    layout.direction = toolui::Direction::Row;
    layout.wrap = true;
    layout.align = toolui::Align::Center;
    layout.gap = toolui::Space::X6;
    layout.shrink = 0.0f;
    return layout;
}

void note(toolui::Ui& ui, std::string_view key, const Text& text, toolui::ColorRole ink = toolui::ColorRole::TextDim,
          bool wrap = false) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = text;
    desc.look.tabular = true;
    desc.look.wrap = wrap;
    desc.decor.ink = ink;
    desc.layout.shrink = wrap ? 0.0f : 1.0f;
    ui.leaf(key, desc);
}

toolui::ButtonProps button_props(const Text& name, const Text& tooltip = {}, bool enabled = true,
                                 const Text& reason = {}) {
    toolui::ButtonProps props;
    props.name = name;
    props.tooltip = tooltip;
    props.enabled = enabled;
    if (!enabled) props.reason = reason;
    return props;
}

toolui::Text count_text(const toolui::TextKey& key, std::size_t count) {
    return Text(key, Json::object({{"count", count}}));
}

std::string one_line(std::string text) {
    std::replace(text.begin(), text.end(), '\n', ' ');
    std::replace(text.begin(), text.end(), '\r', ' ');
    return text;
}

}  // namespace

DialoguePanel::DialoguePanel() : tokenizer_(std::make_shared<DialogueTokenizer>()) { forget_file(); }
DialoguePanel::~DialoguePanel() = default;

void DialoguePanel::jump(int line, int column, bool focus) {
    jumpLine_ = std::max(1, line);
    jumpColumn_ = std::max(1, column);
    jumpFocus_ = focus;
}

void DialoguePanel::forget_file() {
    editor_ = std::make_unique<toolui::TextEditor>();
    parsing_.cancel();
    marksOf_ = rowsOf_ = graphParse_ = -1;
    diagnostics_.clear();
    marks_.clear();
    hints_.clear();
    cursorLine_ = cursorColumn_ = selectedFirst_ = selectedLast_ = 1;
    nodeRows_.items.clear();
    nodeRows_.changed();
    issueRows_.items.clear();
    issueRows_.changed();
    nodeSelection_.clear();
    issueSelection_.clear();
    listedCursor_.clear();
    layout_.clear();
    graph_.nodes.clear();
    graph_.links.clear();
    graph_.looks.clear();
    graph_.changed();
    graphView_ = {};
    graphSelection_.clear();
    links_.clear();
    summaries_.clear();
    keyIndex_.clear();
    missingTargets_ = 0;
    viewSet_ = fitWanted_ = askReset_ = dragging_ = false;
    selectedNode_.clear();
    litRange_ = {};
    menuNode_.clear();
    menu_.clear();
    preview_.reset();
    previewOpen_ = false;
    playWanted_.reset();
    logOf_ = ~std::uint64_t{0};
    log_.reset();
    voice_.clear();
}

void DialoguePanel::follow(const DialoguePanelHost& host) {
    const DialogueModel& m = *host.model;
    const std::string path = m.is_open() ? m.path() : std::string();
    if (path != path_) {
        if (!voice_.empty() && host.playVoice) host.playVoice("");  // its line's clip stops with the file
        forget_file();
        path_ = path;
        replaced_ = m.replaced();
        editor_->set_text(m.text());
    } else if (m.replaced() != replaced_) {
        // The buffer was taken from the disk again: the cursor stays on its line and column.
        replaced_ = m.replaced();
        const std::size_t at = editor_->caret().head;
        const std::size_t line = editor_->buffer().line_of(at), column = editor_->column_of(at);
        editor_->set_text(m.text());
        editor_->go_to_line(line, column);
    }
}

void DialoguePanel::parse(toolui::Ui& ui, const DialoguePanelHost& host) {
    DialogueModel& m = *host.model;
    if (parsing_.ready()) (void)m.adopt(parsing_.take(), parsingRevision_);
    if (!m.stale()) return;
    // A burst of typing parses once: only after a rest (a Play that waits does not rest).
    const double rest = editedAt_ + kParseDelay - ui.now();
    if (rest > 0.0 && !playWanted_) {
        ui.wake_in(rest);
        return;
    }
    if (m.text().size() <= kParseInFrame) {
        m.flush();
        return;
    }
    if (!parsing_.valid() || parsingRevision_ != m.revision()) {
        parsingRevision_ = m.revision();
        parsing_.start("dialogue parse", [text = m.text(), path = m.path()](const std::atomic<bool>&) {
            return parse_dialogue_text(text, path);
        });
    }
    ui.wake_in(0.02);
}

void DialoguePanel::refresh_marks() {
    const DialogueModel& m = *model_;
    marksOf_ = m.parse_count();
    diagnostics_.clear();
    marks_.clear();
    hints_.clear();
    const std::vector<DialogueIssue>& issues = m.issues();
    // The text draws the first ranges of the list only: the errors go first.
    for (const DialogueSeverity severity : {DialogueSeverity::Error, DialogueSeverity::Warning}) {
        for (const DialogueIssue& issue : issues) {
            if (issue.severity != severity || issue.line < 1) continue;
            const int begin = m.offset_of(issue.line, issue.column);
            const int end = m.offset_of(issue.line, issue.column + std::max(1, issue.length));
            toolui::TextDiagnostic d;
            d.begin = std::size_t(std::max(0, begin));
            d.end = std::size_t(std::max(begin + 1, end));
            d.message = issue.hint.empty() ? issue.message : issue.message + "\n" + issue.hint;
            d.warning = severity == DialogueSeverity::Warning;
            diagnostics_.push_back(std::move(d));
        }
    }
    // The issues are in the order of their lines: a dot in the margin of each line, and the first message beside it.
    for (std::size_t i = 0; i < issues.size();) {
        const int line = issues[i].line;
        bool error = false, hinted = false;
        std::string all;
        std::size_t n = 0;
        for (; i < issues.size() && issues[i].line == line; ++i, ++n) {
            const DialogueIssue& issue = issues[i];
            error = error || issue.severity == DialogueSeverity::Error;
            if (n < 8) all += (all.empty() ? "" : "\n") + issue.message;
            // A text without an id is no problem to read about on every line.
            if (!hinted && line >= 1 && issue.code != "missing-id") {
                hints_.push_back({std::size_t(line - 1), issue.message});
                hinted = true;
            }
        }
        if (line < 1) continue;
        marks_.push_back(
            {std::size_t(line - 1), error ? toolui::ColorRole::Danger : toolui::ColorRole::LineStrong, std::move(all)});
    }
}

std::string DialoguePanel::node_at_cursor() const {
    const DialogueNode* here = model_ ? model_->node_at_line(cursorLine_) : nullptr;
    return here ? here->name : std::string();
}

// ----------------------------------------------------------------------------------------------------------- panel --
void DialoguePanel::declare(toolui::Ui& ui, const DialoguePanelHost& host) {
    nodes_.clear();
    lists_.clear();
    later_ = nullptr;
    model_ = host.model;
    rootId_ = ui.child_id("dialogue");
    node("dlg:panel", rootId_);
    toolui::NodeDesc root;
    root.kind = "panel";
    root.role = toolui::Role::Group;
    root.name = "editor.panel.dialogue"_k;
    root.layout = filling();
    root.layout.gap = toolui::Space::X4;
    root.layout.padding(toolui::Space::X6);
    root.input.focus = true;
    root.input.shortcutScope = true;
    root.input.keepsKeyboard = true;
    ui.open("dialogue", root);
    const std::string& focus = ui.focus();
    focused_ = focus == rootId_ || focus.starts_with(rootId_ + "/");

    if (!host.hasProject || !model_) {
        note(ui, "noProject", "editor.dialogue.noProject"_k, toolui::ColorRole::TextDim, true);
        ui.close();
        return;
    }
    follow(host);
    const bool open = model_->is_open();
    if (open) {
        parse(ui, host);
        if (playWanted_ && !model_->stale()) {
            const std::string from = *playWanted_;
            playWanted_.reset();
            play(host, from);
        }
        if (marksOf_ != model_->parse_count()) refresh_marks();
        if (jumpLine_ > 0) {
            editor_->set_caret(std::size_t(std::max(0, model_->offset_of(jumpLine_, jumpColumn_))));
            if (jumpFocus_) {
                if (view_ == DialogueView::Graph) view_ = DialogueView::Text;
                wantsFocus_ = true;
            }
            jumpLine_ = 0;
        }
        model_->position_of(int(editor_->caret().head), &cursorLine_, &cursorColumn_);
    }

    declare_toolbar(ui, host);
    declare_banners(ui, host);
    if (!open) {
        note(ui, "help", "editor.dialogue.help"_k, toolui::ColorRole::TextDim, true);
    } else {
        const Rect size = ui.last_rect(rootId_);
        if (size.w <= 0.0f) ui.wake_in(0.0);
        const float scale = std::max(0.5f, ui.scale());
        const float width = size.w > 0.0f ? size.w / scale : 900.0f;
        const float height = size.h > 0.0f ? size.h / scale : 600.0f;
        ui.open("main", [] {
            toolui::NodeDesc d;
            d.layout = filling();
            d.layout.gap = toolui::Space::X4;
            return d;
        }());
        toolui::NodeDesc body;
        body.layout = filling(toolui::Direction::Row);
        body.layout.gap = toolui::Space::X6;
        ui.open("body", body);
        if (view_ == DialogueView::Split) {
            toolui::SplitterProps split;
            split.name = "editor.dialogue.split"_k;
            split.size = std::floor(width * 0.42f);
            split.min = 160.0f;
            split.minOther = 160.0f;
            split.layout = filling(toolui::Direction::Row);
            toolui::splitter(ui, "split", split, [&] { declare_text(ui, host); }, [&] { declare_graph(ui, host); });
        } else {
            ui.open("one", [] {
                toolui::NodeDesc d;
                d.layout = filling();
                return d;
            }());
            if (view_ == DialogueView::Graph)
                declare_graph(ui, host);
            else
                declare_text(ui, host);
            ui.close();
            if (width > 560.0f) declare_side(ui, host);
        }
        ui.close();  // body
        if (previewOpen_ && preview_) {
            ui.open("preview", [&] {
                toolui::NodeDesc d;
                d.kind = "panel";
                d.role = toolui::Role::Group;
                d.name = "editor.dialogue.preview"_k;
                d.layout.height = std::floor(std::clamp(height * 0.42f, 170.0f, 320.0f));
                d.layout.minHeight = 0.0f;
                d.layout.gap = toolui::Space::X4;
                return d;
            }());
            declare_preview(ui, host);
            ui.close();
        }
        ui.close();  // main
        declare_status(ui, host);
    }
    if (wantsFocus_ && open) {
        const std::string& target = view_ == DialogueView::Graph ? graphId_ : textId_;
        if (!target.empty()) {
            ui.set_focus(target);
            wantsFocus_ = false;
        }
        ui.wake_in(0.0);
    }
    declare_question(ui, host);  // last: it is over everything else
    ui.close();
    if (later_) {
        const std::function<void()> act = std::move(later_);
        later_ = nullptr;
        act();
        ui.wake_in(0.0);  // what it did shows in the next build
    }
}

void DialoguePanel::declare_toolbar(toolui::Ui& ui, const DialoguePanelHost& host) {
    const DialogueModel& m = *model_;
    const bool open = m.is_open();
    ui.row("bar", wrapping_row());

    if (host.files && filesRevision_ != host.filesRevision) {
        filesRevision_ = host.filesRevision;
        fileOptions_.clear();
        for (const std::string& f : *host.files) {
            toolui::DropOption o;
            o.key = f;
            o.name = literal_text(f);
            fileOptions_.push_back(std::move(o));
        }
    }
    toolui::DropDownProps file;
    file.name = "editor.dialogue.file"_k;
    file.tooltip = "editor.dialogue.fileTip"_k;
    file.options = fileOptions_;
    file.revision = filesRevision_ + 1;
    file.value = path_;
    file.enabled = !fileOptions_.empty();
    if (!file.enabled) file.reason = "editor.dialogue.noFiles"_k;
    file.layout.width = 240.0f;
    node("dlg:open", ui.child_id("open"));
    lists_.emplace_back("dlg:file:", ui.child_id("open.list"));
    const toolui::DropDownResult picked = toolui::drop_down(ui, "open", file);
    if (picked.changed && picked.value != path_ && !picked.value.empty())
        later_ = [show = host.open, value = picked.value] { show(value); };

    const std::string newId = ui.child_id("new");
    node("dlg:new", newId);
    if (toolui::button(ui, "new", button_props("editor.dialogue.new"_k, "editor.dialogue.newTip"_k)).clicked)
        newOpen_ = !newOpen_;
    if (newOpen_) declare_new(ui, host, newId);

    const Text none = "editor.dialogue.noDocument"_k;
    node("dlg:save", ui.child_id("save"));
    toolui::ButtonProps save = button_props("editor.dialogue.save"_k, "editor.dialogue.saveTip"_k, open, none);
    // The text takes the keyboard for itself, so the window's own Save shortcut never hears it there.
    save.shortcut = toolui::Shortcut{toolui::UiKey::S, true};
    if (toolui::button(ui, "save", save).clicked) later_ = host.save;
    node("dlg:reload", ui.child_id("reload"));
    const bool onDisk = open && !m.missing();
    if (toolui::button(ui, "reload",
                       button_props("editor.dialogue.reload"_k, "editor.dialogue.reloadTip"_k, onDisk,
                                    open ? Text("editor.dialogue.missing"_k) : none))
            .clicked)
        later_ = host.reload;
    node("dlg:fixids", ui.child_id("fixids"));
    const bool clean = open && m.errors() == 0;
    if (toolui::button(ui, "fixids",
                       button_props("editor.dialogue.fixIds"_k, "editor.dialogue.fixIdsTip"_k, clean,
                                    open ? Text("editor.dialogue.fixIdsErrors"_k) : none))
            .clicked)
        later_ = host.fixIds;
    toolui::CheckboxProps ids;
    ids.name = "editor.dialogue.writeIds"_k;
    ids.tooltip = "editor.dialogue.writeIdsTip"_k;
    ids.value = host.writeIds ? toolui::CheckState::On : toolui::CheckState::Off;
    node("dlg:writeids", ui.child_id("writeids"));
    const auto checked = toolui::checkbox(ui, "writeids", ids);
    if (checked.changed && host.setWriteIds) host.setWriteIds(checked.checked);

    toolui::ChoiceProps views;
    views.name = "editor.dialogue.view"_k;
    views.choices = {
        {"text", "editor.dialogue.viewText"_k, {}, true, {}, "editor.dialogue.viewTextTip"_k},
        {"graph", "editor.dialogue.viewGraph"_k, {}, true, {}, "editor.dialogue.viewGraphTip"_k},
        {"split", "editor.dialogue.viewSplit"_k, {}, true, {}, "editor.dialogue.viewSplitTip"_k},
    };
    views.value = view_ == DialogueView::Text ? "text" : view_ == DialogueView::Graph ? "graph" : "split";
    views.enabled = open;
    if (!open) views.reason = none;
    views.reportsEdits = false;
    const std::string viewId = ui.child_id("view");
    for (const toolui::Choice& c : views.choices) node("dlg:view:" + c.key, viewId + "/" + c.key);
    const auto view = toolui::segmented(ui, "view", views);
    if (view.changed)
        view_ = view.value == "graph"   ? DialogueView::Graph
                : view.value == "split" ? DialogueView::Split
                                        : DialogueView::Text;

    toolui::ButtonProps playIt = button_props("editor.dialogue.play"_k, "editor.dialogue.playTip"_k, open, none);
    playIt.style = toolui::ButtonStyle::Primary;
    playIt.icon = toolui::Icon::Play;
    node("dlg:play", ui.child_id("play"));
    if (toolui::button(ui, "play", playIt).clicked) later_ = [this, &host] { play(host, node_at_cursor()); };

    if (!host.error.empty())
        note(ui, "error", literal_text(host.error), toolui::ColorRole::Danger, true);
    else if (!host.note.empty())
        note(ui, "note", literal_text(host.note), toolui::ColorRole::TextDim, true);
    ui.close();
}

void DialoguePanel::declare_new(toolui::Ui& ui, const DialoguePanelHost& host, const std::string& anchor) {
    toolui::PopoverProps props;
    props.name = "editor.dialogue.new"_k;
    props.anchor = anchor;
    props.layout.width = 320.0f;
    const toolui::PopoverResult popover = toolui::popover_begin(ui, "newForm", props);
    bool submitted = false;
    toolui::FormRowProps nameRow;
    nameRow.name = "editor.dialogue.newName"_k;
    toolui::form_row(ui, "nameRow", nameRow, [&] {
        toolui::TextFieldProps field;
        field.name = "editor.dialogue.newName"_k;
        field.value = newForm_.name;
        field.placeholder = "editor.dialogue.newNamePlaceholder"_k;
        field.layout = filling();
        node("dlg:new:name", ui.child_id("name"));
        const toolui::TextFieldResult r = toolui::text_field(ui, "name", field);
        newForm_.name = r.value;
        submitted = submitted || r.submitted;
    });
    toolui::FormRowProps speakersRow;
    speakersRow.name = "editor.dialogue.newSpeakers"_k;
    speakersRow.tooltip = "editor.dialogue.newSpeakersTip"_k;
    toolui::form_row(ui, "speakersRow", speakersRow, [&] {
        toolui::TextFieldProps field;
        field.name = "editor.dialogue.newSpeakers"_k;
        field.value = newForm_.speakers;
        field.tooltip = "editor.dialogue.newSpeakersTip"_k;
        field.layout = filling();
        node("dlg:new:speakers", ui.child_id("speakers"));
        const toolui::TextFieldResult r = toolui::text_field(ui, "speakers", field);
        newForm_.speakers = r.value;
        submitted = submitted || r.submitted;
    });
    toolui::ButtonProps create =
        button_props("editor.dialogue.create"_k, Text("editor.dialogue.createTip"_k, Json{{"name", newForm_.name}}));
    create.style = toolui::ButtonStyle::Primary;
    node("dlg:new:create", ui.child_id("create"));
    if (toolui::button(ui, "create", create).clicked || submitted)
        later_ = [this, make = host.create, form = newForm_] {
            if (make(form.name, form.speakers)) newOpen_ = false;
        };
    toolui::popover_end(ui, popover);
    if (popover.closed) newOpen_ = false;
}

void DialoguePanel::declare_banners(toolui::Ui& ui, const DialoguePanelHost& host) {
    const DialogueModel& m = *model_;
    if (!m.is_open()) return;
    if (m.conflict()) {
        ui.row("conflict", wrapping_row());
        note(ui, "text", "editor.dialogue.conflict"_k, toolui::ColorRole::Danger, true);
        node("dlg:conflict:reload", ui.child_id("reload"));
        if (toolui::button(ui, "reload", button_props("editor.dialogue.takeDisk"_k, "editor.dialogue.takeDiskTip"_k))
                .clicked)
            later_ = host.takeDisk;
        node("dlg:conflict:keep", ui.child_id("keep"));
        if (toolui::button(ui, "keep", button_props("editor.dialogue.keepMine"_k, "editor.dialogue.keepMineTip"_k))
                .clicked)
            later_ = host.keepMine;
        ui.close();
    }
    if (m.missing()) note(ui, "missing", "editor.dialogue.missing"_k, toolui::ColorRole::Danger, true);
    if (m.mixed_line_ends()) note(ui, "mixed", "editor.dialogue.mixed"_k, toolui::ColorRole::TextDim, true);
}

void DialoguePanel::declare_question(toolui::Ui& ui, const DialoguePanelHost& host) {
    const bool reset = askReset_;
    const bool switching = host.question == DialoguePanelHost::Question::Switch;
    if (!reset && host.question == DialoguePanelHost::Question::None) return;
    toolui::DialogProps props;
    if (reset) {
        props.title = "editor.dialogue.autoLayoutTitle"_k;
        props.message = "editor.dialogue.autoLayoutBody"_k;
        props.buttons = {{"cancel", "editor.dialogue.cancel"_k, false, true},
                         {"reset", "editor.dialogue.reset"_k, false, false, true}};
    } else {
        props.title = "editor.dialogue.askTitle"_k;
        props.message =
            Text(switching ? "editor.dialogue.askSwitch"_k : "editor.dialogue.askReload"_k, Json{{"path", path_}});
        if (switching)
            props.buttons = {{"cancel", "editor.dialogue.cancel"_k, false, true},
                             {"discard", "editor.dialogue.discard"_k, false, false, true},
                             {"save", "editor.dialogue.save"_k, true}};
        else
            props.buttons = {{"cancel", "editor.dialogue.cancel"_k, false, true},
                             {"reload", "editor.dialogue.reload"_k, false, false, true}};
    }
    toolui::DialogResult result = toolui::dialog_begin(ui, reset ? "resetAsk" : "ask", props);
    toolui::dialog_end(ui, props, result);
    if (result.node != toolui::kNoNode) {  // the buttons, by the names of the autotest
        const auto nodes = ui.nodes();
        // Each name in full: the rules of what only the person may press are checked against them.
        const auto name = [reset](std::string_view key) -> const char* {
            if (reset) return key == "reset" ? "dlg:graph:reset" : "dlg:graph:cancel";
            if (key == "discard") return "dlg:ask:discard";
            if (key == "reload") return "dlg:ask:reload";
            return key == "save" ? "dlg:ask:save" : "dlg:ask:cancel";
        };
        for (std::size_t i = std::size_t(result.node); i < nodes.size(); ++i)
            for (const toolui::DialogButton& b : props.buttons)
                if (nodes[i].id.ends_with("/buttons/" + b.key)) node(name(b.key), std::string(nodes[i].id));
    }
    if (result.chosen.empty()) return;
    if (reset) {
        askReset_ = false;
        if (result.chosen == "reset") {
            later_ = [this, &host] {
                layout_.clear();
                graphParse_ = -2;  // laid out again, and the places it had are forgotten
                fitWanted_ = true;
                if (host.writeFile)
                    (void)host.writeFile(dialogue_layout_path(path_),
                                         dialogue_layout_to_json(path_, {}).dump(2) + "\n");
            };
        }
        ui.wake_in(0.0);
        return;
    }
    const std::string answer = result.chosen == "reload" ? std::string("discard") : result.chosen;
    later_ = [reply = host.answer, answer] { reply(answer); };
}

// ------------------------------------------------------------------------------------------------------------ text --
void DialoguePanel::declare_text(toolui::Ui& ui, const DialoguePanelHost&) {
    toolui::TextEditorProps props;
    props.name = "editor.dialogue.text"_k;
    props.placeholder = "editor.dialogue.placeholder"_k;
    props.tokenizer = tokenizer_;
    props.diagnostics = diagnostics_;
    props.marks = marks_;
    props.hints = hints_;
    props.layout = filling();
    textId_ = ui.child_id("text") + "/view";
    node("dlg:text", textId_);
    const toolui::TextEditorResult r = toolui::text_editor(ui, "text", *editor_, props);
    linesDrawn_ = r.linesDrawn;
    if (r.changed) {
        model_->edit_text(editor_->text());
        editedAt_ = ui.now();
        ui.wake_in(kParseDelay);
    }
    const toolui::TextCaret caret = editor_->caret();
    model_->position_of(int(caret.head), &cursorLine_, &cursorColumn_);
    int column = 1;
    model_->position_of(int(caret.begin()), &selectedFirst_, &column);
    model_->position_of(int(caret.end()), &selectedLast_, &column);
}

// ------------------------------------------------------------------------------------------------------------ side --
void DialoguePanel::declare_side(toolui::Ui& ui, const DialoguePanelHost&) {
    const DialogueModel& m = *model_;
    const std::vector<DialogueNode>& nodes = m.doc().nodes;
    const std::vector<DialogueIssue>& issues = m.issues();
    if (rowsOf_ != m.parse_count()) {
        rowsOf_ = m.parse_count();
        const toolui::Strings& strings = ui.strings();
        nodeRows_.items.clear();
        nodeRows_.tips.clear();
        nodeRows_.items.reserve(nodes.size());
        for (std::size_t i = 0; i < nodes.size(); ++i) {
            int errors = 0, warnings = 0;
            m.node_counts(i, &errors, &warnings);
            std::optional<toolui::Icon> icon;
            if (errors > 0)
                icon = toolui::Icon::Error;
            else if (warnings > 0)
                icon = toolui::Icon::Warning;
            nodeRows_.items.push_back({"n" + std::to_string(i), nodes[i].name, icon});
            std::string tip = strings.resolve(
                Text("editor.dialogue.nodeLines"_k,
                     Json{{"first", nodes[i].line}, {"last", std::max(nodes[i].line, nodes[i].endLine)}}));
            if (errors > 0) tip += ", " + strings.resolve(count_text("editor.dialogue.errors"_k, std::size_t(errors)));
            if (warnings > 0)
                tip += ", " + strings.resolve(count_text("editor.dialogue.warnings"_k, std::size_t(warnings)));
            nodeRows_.tips.push_back(std::move(tip));
        }
        nodeRows_.changed();
        issueRows_.items.clear();
        issueRows_.tips.clear();
        for (std::size_t k = 0; k < issues.size() && k < kMaxIssueRows; ++k) {
            const DialogueIssue& issue = issues[k];
            issueRows_.items.push_back(
                {"i" + std::to_string(k),
                 std::to_string(issue.line) + ":" + std::to_string(issue.column) + "  " + issue.message,
                 issue.severity == DialogueSeverity::Error ? toolui::Icon::Error : toolui::Icon::Warning});
            issueRows_.tips.push_back(issue.hint.empty() ? issue.message : issue.message + "\n" + issue.hint);
        }
        issueRows_.changed();
        listedCursor_.clear();
    }
    toolui::NodeDesc side;
    side.kind = "panel";
    side.role = toolui::Role::Group;
    side.name = "editor.dialogue.side"_k;
    side.layout.width = kSideWidth;
    side.layout.minWidth = 0.0f;
    side.layout.minHeight = 0.0f;
    side.layout.gap = toolui::Space::X4;
    ui.open("side", side);
    const toolui::TabItem items[2] = {
        {"nodes", "editor.dialogue.nodes"_k},
        {"issues", count_text("editor.dialogue.issues"_k, issues.size())},
    };
    toolui::TabsProps tabs;
    tabs.name = "editor.dialogue.side"_k;
    tabs.tabs = items;
    tabs.value = tab_;
    const std::string tabsId = ui.child_id("tabs");
    node("dlg:tab:nodes", tabsId + "/strip/tab:nodes");
    node("dlg:tab:issues", tabsId + "/strip/tab:issues");
    tab_ = toolui::tabs(ui, "tabs", tabs).value;

    const bool isNodes = tab_ != "issues";
    // The node of the cursor is the lit row, whenever the cursor goes to another one.
    const DialogueNode* here = m.node_at_line(cursorLine_);
    const std::string current = here ? "n" + std::to_string(here - nodes.data()) : std::string();
    if (current != listedCursor_) {
        listedCursor_ = current;
        if (current.empty())
            nodeSelection_.clear();
        else
            nodeSelection_.select(current);
    }
    toolui::ListProps list;
    list.name = isNodes ? "editor.dialogue.nodes"_k : "editor.dialogue.side"_k;
    list.model = isNodes ? &nodeRows_ : &issueRows_;
    list.selection = isNodes ? &nodeSelection_ : &issueSelection_;
    list.multiple = false;
    list.placeholder = isNodes ? "editor.dialogue.noNodes"_k : "editor.dialogue.noIssues"_k;
    list.layout = filling();
    const char* key = isNodes ? "nodeList" : "issueList";
    const std::string listId = ui.child_id(key);
    node(isNodes ? "dlg:nodes" : "dlg:issues", listId);
    const toolui::ListResult r = toolui::list(ui, key, list);
    for (std::size_t i = r.first; i < r.first + r.declared && i < list.model->count(); ++i) {
        const std::string row = list.model->key(i);
        if (isNodes && i < nodes.size())
            node("dlg:node:" + nodes[i].name, toolui::view_row_id(listId, row));
        else if (!isNodes)
            node("dlg:issue:" + std::to_string(i), toolui::view_row_id(listId, row));
    }
    // A click or Enter goes to type at the line; the arrows show it and keep the keyboard on the list.
    const std::string chosen = r.activated              ? *r.activated
                               : r.clicked || r.changed ? list.selection->cursor
                                                        : std::string();
    if (chosen.size() > 1) {
        const bool type = r.clicked || r.activated.has_value();
        const auto index = list.model->index_of(chosen);
        if (index && isNodes && *index < nodes.size())
            jump(nodes[*index].line, 1, type);
        else if (index && !isNodes && *index < issues.size())
            jump(issues[*index].line, issues[*index].column, type);
        ui.wake_in(0.0);
    }
    ui.close();
}

// ----------------------------------------------------------------------------------------------------------- graph --
void DialoguePanel::save_places(const DialoguePanelHost& host) {
    if (!host.writeFile) return;
    const std::string side = dialogue_layout_path(path_);
    const std::map<std::string, DialoguePoint> pins = layout_.pins();
    // Nothing to remember and nothing to forget: no file is made.
    if (pins.empty() && host.readFile && host.readFile(side).empty()) return;
    (void)host.writeFile(side, dialogue_layout_to_json(path_, pins).dump(2) + "\n");
}

void DialoguePanel::sync_graph(toolui::Ui& ui, const DialoguePanelHost& host) {
    const DialogueModel& m = *model_;
    const bool playing = previewOpen_ && preview_;
    const std::uint64_t previewKey = playing ? preview_->pushed() * 2 + (preview_->running() ? 1u : 0u) + 1u : 0u;
    if (graphParse_ == m.parse_count() && graphPreview_ == previewKey && graphLanguage_ == ui.strings().generation())
        return;
    const DialogueDoc& doc = m.doc();
    const std::size_t n = doc.nodes.size();
    if (graphParse_ != m.parse_count()) {
        if (graphParse_ == -1 && host.readFile) {  // a file the graph has not seen: its places come from beside it
            const std::string side = dialogue_layout_path(path_);
            const std::string text = host.readFile(side);
            if (!text.empty()) {
                const Json json = parse_json_lenient(text);
                std::string why;
                if (json.is_discarded())
                    why = "it is not valid JSON. Delete it: the boxes are laid out again.";
                else if (auto pins = dialogue_layout_from_json(json); pins.ok())
                    layout_.set_pins(*pins);
                else
                    why = pins.error().message;
                if (!why.empty() && host.badPlaces) host.badPlaces(side, why);
            }
        }
        links_ = dialogue_links(doc);
        layout_.update(doc, links_);
        summaries_.clear();
        summaries_.reserve(n);
        for (const DialogueNode& node : doc.nodes) summaries_.push_back(dialogue_node_summary(node));
        if (layout_.take_pins_changed()) save_places(host);  // a renamed node took its place along
    }
    graphParse_ = m.parse_count();
    graphPreview_ = previewKey;
    graphLanguage_ = ui.strings().generation();

    graph_.nodes.clear();
    graph_.links.clear();
    graph_.looks.clear();
    keyIndex_.clear();
    missingTargets_ = 0;
    const std::size_t count = std::min({n, std::size_t(layout_.node_count()), toolui::kMaxGraphNodes});
    const std::string start = doc.start_node();
    bool started = false;
    const toolui::Strings& strings = ui.strings();
    const std::string here = playing && preview_->running() ? preview_->node() : std::string();
    for (std::size_t i = 0; i < count; ++i) {
        const DialogueNode& source = doc.nodes[i];
        toolui::GraphNode g;
        g.key = layout_.key(int(i));
        g.title = source.name;
        const DialoguePoint at = layout_.position(int(i));
        g.at = {double(at.x), double(at.y)};
        g.width = double(DialogueLayout::kBoxW);
        g.body = kBoxBody;
        g.inputs = {
            {"in", strings.resolve(count_text("editor.dialogue.lines"_k, std::size_t(summaries_[i].lines))), "", true}};
        std::string leaves =
            strings.resolve(count_text("editor.dialogue.choices"_k, std::size_t(summaries_[i].choices)));
        if (summaries_[i].ends) leaves += ", " + strings.resolve("editor.dialogue.ends"_k);
        g.outputs = {{"out", std::move(leaves), "", false}};
        int errors = 0, warnings = 0;
        m.node_counts(i, &errors, &warnings);
        const bool isStart = !started && source.name == start;
        started = started || isStart;
        if (!here.empty() && source.name == here) {
            g.badge = strings.resolve("editor.dialogue.here"_k);
            g.outline = toolui::ColorRole::Ok;
        } else if (errors > 0) {
            g.badge = strings.resolve(count_text("editor.dialogue.errors"_k, std::size_t(errors)));
        } else if (warnings > 0) {
            g.badge = strings.resolve(count_text("editor.dialogue.warnings"_k, std::size_t(warnings)));
        } else if (isStart) {
            g.badge = strings.resolve("editor.dialogue.start"_k);
        }
        if (isStart && g.badge != strings.resolve("editor.dialogue.start"_k))
            g.badge = strings.resolve("editor.dialogue.start"_k) + ", " + g.badge;
        if (layout_.pinned(int(i))) g.badge += g.badge.empty() ? "\xE2\x80\xA2" : " \xE2\x80\xA2";
        if (!g.outline) {
            if (errors > 0)
                g.outline = toolui::ColorRole::Danger;
            else if (playing && preview_->visited(source.name))
                g.outline = toolui::ColorRole::LineStrong;
        }
        keyIndex_.emplace(g.key, graph_.nodes.size());
        graph_.nodes.push_back(std::move(g));
    }
    // One wire from a node to another, whatever the jumps and choices between them: their words go on it.
    std::map<std::pair<std::string, std::string>, std::size_t> wires;
    std::vector<int> ordinal(count, 0);
    for (const DialogueLink& l : links_) {
        if (l.from < 0 || std::size_t(l.from) >= count) continue;
        const std::size_t from = std::size_t(l.from);
        std::string to;
        if (l.dangling) {
            ++missingTargets_;
            to = kStub + l.target;
            if (!keyIndex_.contains(to) && graph_.nodes.size() < toolui::kMaxGraphNodes) {
                toolui::GraphNode stub;
                stub.key = to;
                stub.title =
                    strings.resolve(Text("editor.dialogue.missingNode"_k, Json{{"name", dialogue_clip(l.target, 14)}}));
                const DialoguePoint at = layout_.position(l.from);
                stub.at = {double(at.x) + double(DialogueLayout::kBoxW) + kStubGap,
                           double(at.y) + 6.0 + double(ordinal[from]++) * kStubStep};
                stub.width = kStubW;
                stub.inputs = {{"in", "", "", true}};
                stub.movable = false;
                stub.outline = toolui::ColorRole::Danger;
                keyIndex_.emplace(to, graph_.nodes.size());
                graph_.nodes.push_back(std::move(stub));
            }
        } else if (l.to >= 0 && std::size_t(l.to) < count) {
            to = layout_.key(l.to);
        }
        if (to.empty() || !keyIndex_.contains(to)) continue;
        const std::string fromKey = layout_.key(l.from);
        const auto found = wires.find({fromKey, to});
        if (found != wires.end()) {
            std::string& label = graph_.looks[found->second].label;
            if (!l.label.empty() && label.size() < 4u * kLabelClip)
                label = dialogue_clip(label.empty() ? l.label : label + " / " + l.label, kLabelClip);
            continue;
        }
        if (graph_.links.size() >= toolui::kMaxGraphLinks) break;
        wires.emplace(std::make_pair(fromKey, to), graph_.links.size());
        graph_.links.push_back({fromKey, "out", to, "in"});
        toolui::GraphLinkLook look;
        look.label = dialogue_clip(l.label, kLabelClip);
        if (l.dangling)
            look.color = toolui::ColorRole::Danger;
        else if (playing && preview_->traversed(doc.nodes[from].name, doc.nodes[std::size_t(l.to)].name))
            look.color = toolui::ColorRole::Ok;
        graph_.looks.push_back(std::move(look));
    }
    graph_.changed();
}

void DialoguePanel::declare_graph(toolui::Ui& ui, const DialoguePanelHost& host) {
    sync_graph(ui, host);
    const std::size_t count = summaries_.size();
    toolui::NodeDesc box;
    box.layout = filling();
    box.layout.gap = toolui::Space::X4;
    ui.open("graphBox", box);

    ui.row("graphBar", wrapping_row());
    node("dlg:graph:fit", ui.child_id("fit"));
    if (toolui::button(ui, "fit", button_props("editor.dialogue.fit"_k, "editor.dialogue.fitTip"_k)).clicked) {
        fitWanted_ = true;
        ui.wake_in(0.0);
    }
    node("dlg:graph:autolayout", ui.child_id("autolayout"));
    if (toolui::button(ui, "autolayout",
                       button_props("editor.dialogue.autoLayout"_k, "editor.dialogue.autoLayoutTip"_k,
                                    layout_.has_pins(), "editor.dialogue.autoLayoutOff"_k))
            .clicked) {
        askReset_ = true;
        ui.wake_in(0.0);
    }
    note(ui, "count", count_text("editor.dialogue.nodesZoom"_k, count));
    note(ui, "zoom", literal_text(std::to_string(int(std::lround(graphView_.zoomX * 100.0))) + " %"));
    if (missingTargets_ > 0)
        note(ui, "missing", count_text("editor.dialogue.missingTargets"_k, std::size_t(missingTargets_)),
             toolui::ColorRole::Danger);
    ui.close();

    graphId_ = ui.child_id("graph");
    node("dlg:graph", graphId_);
    // The first view of a file, and "Fit": once the area has a size.
    if ((!viewSet_ || fitWanted_) && !graph_.nodes.empty()) {
        const Rect area = ui.last_rect(graphId_);
        if (area.w <= 0.0f || area.h <= 0.0f) {
            ui.wake_in(0.0);
        } else {
            float x0 = 0.0f, y0 = 0.0f, x1 = 0.0f, y1 = 0.0f;
            layout_.bounds(&x0, &y0, &x1, &y1);
            const toolui::CanvasRect all{double(x0), double(y0), double(x1 - x0), double(y1 - y0)};
            toolui::canvas_fit(graphView_, all, Vec2{area.w, area.h}, ui.scale(), false, toolui::CanvasAxes::Locked,
                               toolui::CanvasLimits{});
            if (!fitWanted_ && graphView_.zoomX < 0.5) {  // too many boxes to read: begin at the start node
                const std::string start = model_->doc().start_node();
                for (const toolui::GraphNode& n : graph_.nodes)
                    if (n.title == start) {
                        graphView_.zoomX = graphView_.zoomY = 0.8;
                        graphView_.x = n.at.x - 40.0;
                        graphView_.y = n.at.y - 40.0;
                        break;
                    }
            }
            viewSet_ = true;
            fitWanted_ = false;
        }
    }
    // The box of the cursor is the selected one, whenever the cursor goes to another node; a selection of several lines
    // of the text selects the box of every node it covers.
    const std::string here = node_at_cursor();
    const std::pair<int, int> range =
        selectedFirst_ == selectedLast_ ? std::pair<int, int>{} : std::pair{selectedFirst_, selectedLast_};
    if (!dragging_ && (here != selectedNode_ || range != litRange_)) {
        selectedNode_ = here;
        litRange_ = range;
        graphSelection_.clear();
        const std::vector<DialogueNode>& all = model_->doc().nodes;
        for (std::size_t i = 0; range.first > 0 && i < all.size() && i < count && i < std::size_t(layout_.node_count());
             ++i)
            if (all[i].line <= range.second && std::max(all[i].line, all[i].endLine) >= range.first)
                graphSelection_.keys.insert(layout_.key(int(i)));
        if (!here.empty()) {
            graphSelection_.keys.insert(here);
            graphSelection_.cursor = here;
        }
    }

    toolui::GraphViewProps props;
    props.name = "editor.dialogue.graph"_k;
    props.model = &graph_;
    props.view = &graphView_;
    props.selection = &graphSelection_;
    props.placeholder = "editor.dialogue.graphEmpty"_k;
    props.tooltip = "editor.dialogue.boxTip"_k;
    props.layout = filling();
    props.body = [this](toolui::Ui& inner, std::string_view key) {
        const auto found = keyIndex_.find(std::string(key));
        if (found == keyIndex_.end() || found->second >= summaries_.size()) return;
        int i = 0;
        for (const std::string& line : summaries_[found->second].preview) {
            toolui::LabelProps label;
            label.text = literal_text(line);
            label.dim = true;
            label.font = toolui::FontStep::Small;
            toolui::label(inner, "line" + std::to_string(i++), label);
        }
    };
    const toolui::GraphViewResult r = toolui::node_graph(ui, "graph", props);
    graphDrawn_ = r.visible;

    if (r.move) {
        dragging_ = !r.move->ended;
        for (const auto& [key, at] : r.move->nodes) {
            const auto found = keyIndex_.find(key);
            if (found == keyIndex_.end()) continue;
            graph_.nodes[found->second].at = at;
            graph_.moved_node(found->second);
            if (r.move->ended && !r.move->cancelled && found->second < count) {
                layout_.move(int(found->second), DialoguePoint{float(at.x), float(at.y)});
                const DialoguePoint placed = layout_.position(int(found->second));
                graph_.nodes[found->second].at = {double(placed.x), double(placed.y)};
                graph_.moved_node(found->second);
            }
        }
        if (r.move->ended && layout_.take_pins_changed()) later_ = [this, &host] { save_places(host); };
    }
    const auto go = [&](const std::string& key, bool focus) {
        const auto found = keyIndex_.find(key);
        if (found == keyIndex_.end() || found->second >= model_->doc().nodes.size()) return;
        jump(model_->doc().nodes[found->second].line, 1, focus);
        ui.wake_in(0.0);
    };
    // Beside the text a click goes to type there; the arrows keep the keyboard on the graph.
    if (r.activated)
        go(*r.activated, true);
    else if (r.picked && view_ == DialogueView::Split)
        go(*r.picked, true);
    else if (r.changed && !graphSelection_.cursor.empty() && !dragging_) {
        go(graphSelection_.cursor, false);
        selectedNode_ = graphSelection_.cursor;  // the cursor follows the box: several selected boxes stay so
    }

    if (r.context) {
        menuNode_ =
            keyIndex_.contains(r.context->key) && keyIndex_[r.context->key] < count ? r.context->key : std::string();
    }
    const toolui::Strings& strings = ui.strings();
    menu_.clear();
    const auto item = [&](const Text& label, const char* key, const char* name, std::function<void()> act,
                          bool enabled = true) {
        toolui::menus::Item i = toolui::menus::action(strings.resolve(label), std::move(act), enabled);
        i.key = key;
        i.atName = name;
        menu_.push_back(std::move(i));
    };
    if (!menuNode_.empty() && keyIndex_.contains(menuNode_)) {
        const std::size_t index = keyIndex_[menuNode_];
        const std::string name = graph_.nodes[index].title;
        item("editor.dialogue.menuPlay"_k, "play", "dlg:menu:play",
             [this, &host, name] { later_ = [this, &host, name] { play(host, name); }; });
        item("editor.dialogue.menuGoto"_k, "goto", "dlg:menu:goto", [this, index] {
            if (index < model_->doc().nodes.size()) jump(model_->doc().nodes[index].line, 1, true);
        });
        item(
            "editor.dialogue.menuUnpin"_k, "unpin", "dlg:menu:unpin",
            [this, &host, index] {
                later_ = [this, &host, index] {
                    layout_.unpin(int(index));
                    layout_.update(model_->doc(), links_);
                    save_places(host);
                    graphParse_ = -2;  // the boxes are placed again (the saved places are not read again)
                };
            },
            index < count && layout_.pinned(int(index)));
    } else {
        item("editor.dialogue.fit"_k, "fit", "dlg:menu:fit", [this] { fitWanted_ = true; });
        item("editor.dialogue.autoLayout"_k, "auto", "dlg:menu:auto", [this] { askReset_ = true; }, layout_.has_pins());
    }
    toolui::ContextMenuProps menu;
    menu.target = graphId_;
    menu.name = "editor.dialogue.menu"_k;
    menu.items = menu_;
    const toolui::MenuResult chosen = toolui::context_menu(ui, "menu", menu);
    if (!chosen.chosen.empty()) ui.wake_in(0.0);
    ui.close();  // graphBox
}

std::optional<Vec2> DialoguePanel::box_px(const toolui::Ui& ui, const std::string& node) const {
    const auto found = keyIndex_.find(node);
    const Rect area = ui.last_rect(graphId_);
    if (found == keyIndex_.end() || area.w <= 0.0f) return std::nullopt;
    const toolui::GraphNode& g = graph_.nodes[found->second];
    const toolui::CanvasTransform t = toolui::canvas_transform(graphView_, Vec2{area.w, area.h}, ui.scale(), false);
    const Vec2 p = t.to_px(toolui::CanvasPoint{g.at.x + g.width * 0.5, g.at.y + toolui::kGraphHeader * 0.5});
    return Vec2{area.x + p.x, area.y + p.y};
}

// --------------------------------------------------------------------------------------------------------- preview --
void DialoguePanel::play(const DialoguePanelHost& host, const std::string& from) {
    DialogueModel& m = *model_;
    if (!m.is_open()) return;
    if (m.stale() && m.text().size() > kParseInFrame) {  // it starts when the parse arrives
        playWanted_ = from;
        return;
    }
    m.flush();  // the buffer as it is now: not the file and not an older parse
    if (!preview_) preview_ = std::make_unique<DialoguePreview>();
    i18n_.reset();  // the tables are read again: they may have changed since the last time
    speak(host);
    preview_->load(m.doc(), path_);
    previewText_ = m.revision();
    previewErrors_ = m.errors();
    previewOpen_ = true;
    logOf_ = ~std::uint64_t{0};
    preview_->start(from);
}

void DialoguePanel::speak(const DialoguePanelHost& host) {
    const LocalizationSettings* settings = host.localization;
    if (settings && settings->enabled()) {
        if (!i18n_) {
            i18n_ = std::make_unique<I18n>();
            i18n_->configure(settings->defaultLanguage, settings->languages);
            (void)i18n_->load_tables();
        }
        if (std::find(settings->languages.begin(), settings->languages.end(), language_) == settings->languages.end())
            language_ = settings->defaultLanguage;
        (void)i18n_->set_language(language_);
    } else {
        i18n_.reset();
        language_.clear();
    }
    if (!preview_) return;
    const std::string fallback = i18n_ ? settings->defaultLanguage : std::string();
    preview_->set_services(
        [this](const std::string& key, const std::string& text, const Json& args) {
            if (i18n_)
                if (std::optional<std::string> t = i18n_->translate(key, args)) return *t;
            return format_message(text, args, nullptr, i18n_ ? std::string_view(language_) : std::string_view());
        },
        [this, fallback, exists = host.fileExists](const std::string& stem, const std::string& id,
                                                   const std::string& tag) -> std::string {
            if (!exists) return {};
            if (!tag.empty()) return exists(tag) ? tag : std::string();
            for (const std::string& language : {language_, fallback}) {
                if (language.empty()) continue;
                for (const char* extension : {".ogg", ".wav", ".mp3", ".qoa"}) {
                    const std::string path = dialogue_voice_base(language, stem, id) + extension;
                    if (exists(path)) return path;
                }
            }
            return {};
        });
}

void DialoguePanel::declare_preview(toolui::Ui& ui, const DialoguePanelHost& host) {
    DialoguePreview& pv = *preview_;
    DialogueModel& m = *model_;
    const std::string from = pv.started_at().empty() ? std::string("-") : pv.started_at();
    const std::string at = pv.node().empty() ? std::string("-") : pv.node();
    ui.row("header", wrapping_row());
    note(ui, "title", "editor.dialogue.preview"_k, toolui::ColorRole::Text);
    if (pv.state() == DialoguePreview::State::Idle)
        note(ui, "where", "editor.dialogue.previewIdle"_k);
    else if (pv.state() == DialoguePreview::State::Ended)
        note(ui, "where", Text("editor.dialogue.previewEnded"_k, Json{{"from", from}}));
    else
        note(ui, "where", Text("editor.dialogue.previewFrom"_k, Json{{"from", from}, {"at", at}}));
    node("dlg:pv:restart", ui.child_id("restart"));
    if (toolui::button(ui, "restart", button_props("editor.dialogue.restart"_k, "editor.dialogue.restartTip"_k))
            .clicked)
        later_ = [this, &host, start = pv.started_at()] { play(host, start); };
    node("dlg:pv:stop", ui.child_id("stop"));
    if (toolui::button(ui, "stop",
                       button_props("editor.dialogue.stop"_k, {}, pv.running(), "editor.dialogue.previewIdle"_k))
            .clicked)
        later_ = [this, &host] {
            preview_->stop();
            voice_.clear();
            if (host.playVoice) host.playVoice("");
        };
    node("dlg:pv:close", ui.child_id("close"));
    if (toolui::button(ui, "close", button_props("editor.dialogue.close"_k)).clicked)
        later_ = [this, &host] {
            preview_->stop();
            previewOpen_ = false;
            voice_.clear();
            if (host.playVoice) host.playVoice("");
        };
    if (host.localization && host.localization->enabled()) {
        std::vector<toolui::DropOption> languages;
        for (const std::string& l : host.localization->languages) {
            toolui::DropOption o;
            o.key = l;
            o.name = literal_text(l);
            languages.push_back(std::move(o));
        }
        toolui::DropDownProps language;
        language.name = "editor.dialogue.language"_k;
        language.tooltip = "editor.dialogue.languageTip"_k;
        language.options = languages;
        language.value = language_;
        language.layout.width = 110.0f;
        node("dlg:pv:language", ui.child_id("language"));
        lists_.emplace_back("dlg:pv:language:", ui.child_id("language.list"));
        const toolui::DropDownResult picked = toolui::drop_down(ui, "language", language);
        if (picked.changed && picked.value != language_)
            later_ = [this, &host, value = picked.value] {
                language_ = value;
                speak(host);
            };
    }
    const DialoguePreview::Entry* line = pv.current_line();
    const std::string clip = line ? line->voice : std::string();
    if (clip != voice_) {
        if (!voice_.empty() && host.playVoice) host.playVoice("");
        voice_ = clip;
    }
    if (!voice_.empty()) {
        toolui::ButtonProps speakIt =
            button_props("editor.dialogue.voice"_k, Text("editor.dialogue.voiceTip"_k, Json{{"path", voice_}}));
        speakIt.icon = toolui::Icon::Sound;
        node("dlg:pv:voice", ui.child_id("voice"));
        if (toolui::button(ui, "voice", speakIt).clicked && host.playVoice) host.playVoice(voice_);
    }
    if (m.revision() != previewText_)
        note(ui, "stale", "editor.dialogue.previewStale"_k, toolui::ColorRole::TextDim, true);
    if (previewErrors_ > 0)
        note(ui, "errors", count_text("editor.dialogue.previewErrors"_k, std::size_t(previewErrors_)),
             toolui::ColorRole::Danger, true);
    ui.close();

    ui.open("below", [] {
        toolui::NodeDesc d;
        d.layout = filling(toolui::Direction::Row);
        d.layout.gap = toolui::Space::X6;
        return d;
    }());
    ui.open("said", [] {
        toolui::NodeDesc d;
        d.layout = filling();
        d.layout.gap = toolui::Space::X4;
        return d;
    }());
    declare_log(ui, host);
    ui.close();
    declare_variables(ui);
    ui.close();
}

void DialoguePanel::declare_log(toolui::Ui& ui, const DialoguePanelHost&) {
    DialoguePreview& pv = *preview_;
    DialogueModel& m = *model_;
    if (!log_) {
        log_ = std::make_unique<toolui::TextEditor>();
        log_->options.readOnly = true;
        logOf_ = ~std::uint64_t{0};
    }
    if (!logTokenizer_) logTokenizer_ = std::make_shared<TranscriptTokenizer>();
    int errorLine = 0;  // of the document, of the last error that names one
    std::string errorText;
    for (const DialoguePreview::Entry& e : pv.transcript())
        if (e.kind == DialoguePreview::Entry::Kind::Error && e.line > 0) {
            errorLine = e.line;
            errorText = e.text;
        }
    if (logOf_ != pv.pushed()) {
        logOf_ = pv.pushed();
        std::string text;
        logErrors_.clear();
        for (const DialoguePreview::Entry& e : pv.transcript()) {
            if (!text.empty()) text += '\n';
            const std::size_t begin = text.size();
            switch (e.kind) {
                case DialoguePreview::Entry::Kind::Line:
                    if (!e.speaker.empty()) text += one_line(e.speaker) + ": ";
                    text += one_line(e.text);
                    if (!e.tags.empty()) text += "  " + one_line(e.tags);
                    break;
                case DialoguePreview::Entry::Kind::Chosen: text += "> " + one_line(e.text); break;
                case DialoguePreview::Entry::Kind::Call: text += "call " + one_line(e.text); break;
                case DialoguePreview::Entry::Kind::Ended: text += "-- " + one_line(e.text) + " --"; break;
                case DialoguePreview::Entry::Kind::Error:
                    text += one_line(e.text);
                    logErrors_.push_back({begin, text.size(), e.text, false});
                    break;
            }
        }
        if (text.empty()) text = pv.error();
        log_->set_text(text);
        log_->set_caret(log_->buffer().size());  // the view follows the last thing said
    }
    toolui::TextEditorProps props;
    props.name = "editor.dialogue.transcript"_k;
    props.readOnly = true;
    props.wrap = true;
    props.lineNumbers = false;
    props.currentLine = false;
    props.monospace = false;
    props.find = false;
    props.tokenizer = logTokenizer_;
    props.diagnostics = logErrors_;
    props.layout = filling();
    node("dlg:pv:log", ui.child_id("log") + "/view");
    toolui::text_editor(ui, "log", *log_, props);

    ui.row("answers", wrapping_row());
    if (errorLine > 0) {
        node("dlg:pv:goto", ui.child_id("goto"));
        if (toolui::button(ui, "goto", button_props(Text("editor.dialogue.goToLine"_k, Json{{"line", errorLine}})))
                .clicked) {
            const int at = std::min(errorLine, std::max(1, m.line_count()));
            jump(at, dialogue_error_column(errorText, m.line_view(at - 1)), true);
            ui.wake_in(0.0);
        }
    }
    if (pv.state() == DialoguePreview::State::Line) {
        node("dlg:pv:continue", ui.child_id("continue"));
        if (toolui::button(ui, "continue", button_props("editor.dialogue.continue"_k)).clicked)
            later_ = [this] { preview_->advance(); };
    } else if (pv.state() == DialoguePreview::State::Choices) {
        std::size_t shown = 0;
        for (const DialoguePreview::Choice& c : pv.choices()) {
            if (shown++ >= kMaxChoices) break;
            std::string label = one_line(c.text);
            if (!c.tags.empty()) label += "  " + c.tags;
            toolui::ButtonProps one;
            one.name = literal_text(label);
            one.enabled = c.enabled;
            if (!c.enabled) one.reason = c.reason.empty() ? Text("editor.dialogue.choice"_k) : literal_text(c.reason);
            const std::string key = "choice" + std::to_string(c.index);
            node("dlg:pv:choice:" + std::to_string(c.index), ui.child_id(key));
            if (toolui::button(ui, key, one).clicked) later_ = [this, index = c.index] { preview_->choose(index); };
        }
    }
    ui.close();
}

void DialoguePanel::declare_variables(toolui::Ui& ui) {
    DialoguePreview& pv = *preview_;
    toolui::ScrollAreaProps area;
    area.name = "editor.dialogue.variables"_k;
    area.layout.width = kVariablesWidth;
    area.layout.minWidth = 0.0f;
    area.layout.minHeight = 0.0f;
    area.layout.gap = toolui::Space::X4;
    toolui::scroll_area_begin(ui, "variables", area);
    const std::vector<DialoguePreview::Var>& vars = pv.variables();
    if (vars.empty()) {
        note(ui, "none", "editor.dialogue.noVariables"_k, toolui::ColorRole::TextDim, true);
    } else {
        note(ui, "which",
             pv.running() ? Text("editor.dialogue.variablesLive"_k) : Text("editor.dialogue.variablesFirst"_k));
        std::size_t shown = 0;
        for (const DialoguePreview::Var& v : vars) {
            if (shown++ >= kMaxVariables) break;
            toolui::FormRowProps row;
            row.name = literal_text(v.name);
            row.changed = v.changed && pv.running();
            row.tooltip = literal_text(expr_kind_name(v.kind));
            const std::string rowKey = "var_" + v.name;
            toolui::form_row(ui, rowKey, row, [&] {
                node("dlg:pv:var:" + v.name, ui.child_id("value"));
                const auto set = [this, name = v.name](const Json& value) {
                    later_ = [this, name, value] { preview_->set_variable(name, value); };
                };
                if (v.kind == ExprValue::Kind::Number) {
                    toolui::NumberFieldProps number;
                    number.name = literal_text(v.name);
                    number.value = v.value.is_number() ? v.value.get<double>() : 0.0;
                    number.layout = filling();
                    const toolui::NumberFieldResult r = toolui::number_field(ui, "value", number);
                    if (r.committed) set(Json(r.value));
                } else if (v.kind == ExprValue::Kind::Bool) {
                    toolui::CheckboxProps check;
                    check.name = literal_text(v.name);
                    check.hideName = true;
                    check.value =
                        v.value.is_boolean() && v.value.get<bool>() ? toolui::CheckState::On : toolui::CheckState::Off;
                    const auto r = toolui::checkbox(ui, "value", check);
                    if (r.changed) set(Json(r.checked));
                } else {
                    toolui::TextFieldProps field;
                    field.name = literal_text(v.name);
                    field.value = v.value.is_string() ? v.value.get<std::string>() : std::string();
                    field.layout = filling();
                    const toolui::TextFieldResult r = toolui::text_field(ui, "value", field);
                    if (r.committed) set(Json(r.value));
                }
            });
        }
    }
    toolui::scroll_area_end(ui);
}

// ---------------------------------------------------------------------------------------------------------- status --
void DialoguePanel::declare_status(toolui::Ui& ui, const DialoguePanelHost&) {
    const DialogueModel& m = *model_;
    ui.row("status", wrapping_row());
    note(ui, "position", Text("editor.dialogue.position"_k, Json{{"line", cursorLine_}, {"column", cursorColumn_}}));
    if (m.errors() > 0)
        note(ui, "errors", count_text("editor.dialogue.errors"_k, std::size_t(m.errors())), toolui::ColorRole::Danger);
    else
        note(ui, "errors", "editor.dialogue.noErrors"_k);
    if (m.warnings() > 0) note(ui, "warnings", count_text("editor.dialogue.warnings"_k, std::size_t(m.warnings())));
    if (m.stale()) note(ui, "checking", "editor.dialogue.checking"_k);
    note(ui, "dirty", m.dirty() ? Text("editor.dialogue.modified"_k) : Text("editor.dialogue.saved"_k));
    if (m.has_bom()) note(ui, "bom", toolui::Text("editor.dialogue.say.bom"_k));
    if (m.crlf()) note(ui, "crlf", toolui::Text("editor.dialogue.say.crlf"_k));
    ui.close();
}

}  // namespace fa::editor
