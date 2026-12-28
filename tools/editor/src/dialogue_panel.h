// The Dialogue panel on the tools' own interface (tools/toolui): the toolbar, the text of one *.dialogue file with its
// colours and its problems beside their lines, the graph of its nodes, the nodes and issues in a side column, and "Play"
// with what the conversation says, its choices and variables, in the language and with the voice clips asked for. The
// buffer is DialogueModel's and the conversation DialoguePreview's; this class declares widgets and keeps what the view
// remembers. It knows nothing of the Editor: what it needs comes in DialoguePanelHost, so the panel is tested without a
// window.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "background_job.h"
#include "dialogue_graph.h"
#include "dialogue_model.h"
#include "dialogue_preview.h"
#include "fa/core/i18n.h"
#include "fa/core/math.h"
#include "fa/toolui/text_editor.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/node_graph.h"
#include "fa/toolui/widgets/text.h"

namespace fa {
struct LocalizationSettings;
}  // namespace fa

namespace fa::editor {

// The strings of the panel ("editor.dialogue.*"), merged into the English table.
Json dialogue_panel_strings();

// Which view of the document the panel shows.
enum class DialogueView { Text, Graph, Split };

struct DialoguePanelHost {
    DialogueModel* model = nullptr;  // closed: no file is open
    bool hasProject = false;
    const std::vector<std::string>* files = nullptr;     // the *.dialogue of the project, sorted
    std::uint64_t filesRevision = 0;                     // changes when `files` does
    const LocalizationSettings* localization = nullptr;  // of the project; null or not enabled: one language
    std::string error, note;                             // the last problem and the last thing that happened
    bool writeIds = true;
    // The question about unsaved edits that waits for an answer: another file was asked for, or the file again.
    enum class Question { None, Switch, Reload };
    Question question = Question::None;

    std::function<void(const std::string&)> open;  // shows a file in the panel (asks first when there are edits)
    std::function<bool(const std::string& name, const std::string& speakers)> create;
    std::function<void()> save, reload, fixIds, keepMine, takeDisk;
    std::function<void(bool)> setWriteIds;
    std::function<void(const std::string& answer)> answer;  // "save", "discard" or "cancel"
    // The places of the boxes, kept beside the project: the text of a file ("" when there is none) and writing it.
    std::function<std::string(const std::string& path)> readFile;
    std::function<bool(const std::string& path, const std::string& text)> writeFile;
    // The saved places could not be used.
    std::function<void(const std::string& path, const std::string& why)> badPlaces;
    std::function<bool(const std::string& path)> fileExists;  // of a voice clip
    std::function<void(const std::string& path)> playVoice;   // "" stops it
};

// The rows of the Nodes and Issues tabs, each with what the pointer resting on it says.
class DialogueRows : public toolui::VectorModel {
public:
    std::vector<std::string> tips;  // one per row
    std::string tip(std::size_t row) const override { return row < tips.size() ? tips[row] : std::string(); }
};

class DialoguePanel {
public:
    // Seconds of rest after the last edit before the text is parsed again: a burst of typing parses once.
    static constexpr double kParseDelay = 0.15;
    // A text longer than this is parsed on another thread.
    static constexpr std::size_t kParseInFrame = 16 * 1024;

    struct NewForm {
        std::string name = "elder", speakers = "elder, player";
    };

    DialoguePanel();
    ~DialoguePanel();
    DialoguePanel(const DialoguePanel&) = delete;
    DialoguePanel& operator=(const DialoguePanel&) = delete;

    void declare(toolui::Ui& ui, const DialoguePanelHost& host);
    // The cursor goes to a 1-based line and character column at the next build; `focus`: the keyboard goes to the text.
    void jump(int line, int column, bool focus = true);
    // Puts the keyboard on the text (or the graph) at the next build.
    void focus_content() { wantsFocus_ = true; }
    bool focused() const { return focused_; }  // the keyboard is in the panel: Ctrl+S saves the dialogue
    DialogueView view() const { return view_; }
    void set_view(DialogueView view) { view_ = view; }
    void show_tab(const std::string& tab) { tab_ = tab; }

    // What the autotest and the tests look at and set.
    const std::string& tab() const { return tab_; }
    int cursor_line() const { return cursorLine_; }  // 1-based, as the status line says it
    int cursor_column() const { return cursorColumn_; }
    toolui::TextEditor& editor() { return *editor_; }
    std::size_t graph_selected() const { return graphSelection_.keys.size(); }
    const std::string& text_id() const { return textId_; }  // the node the keyboard is in
    NewForm& new_form() { return newForm_; }
    bool new_open() const { return newOpen_; }
    DialoguePreview* preview() { return preview_.get(); }  // null before the first Play of this file
    bool preview_open() const { return previewOpen_; }
    const std::string& language() const { return language_; }
    const std::string& voice() const { return voice_; }  // the clip of the line the preview shows, "": none
    const DialogueLayout& layout() const { return layout_; }
    const toolui::VectorGraphModel& graph() const { return graph_; }
    const toolui::CanvasView& graph_view() const { return graphView_; }
    std::size_t graph_drawn() const { return graphDrawn_; }  // nodes the last build of the graph drew
    std::size_t text_lines_drawn() const { return linesDrawn_; }
    // The middle of the header of a node's box on screen, in the window's pixels.
    std::optional<Vec2> box_px(const toolui::Ui& ui, const std::string& node) const;
    // The controls of the last build by the autotest's names, and the lists whose options are named "<prefix><option>"
    // once open.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    const std::vector<std::pair<std::string, std::string>>& lists() const { return lists_; }
    const std::vector<toolui::menus::Item>& menu() const { return menu_; }  // of the last context press

private:
    void forget_file();                          // another file: everything that was about the old one
    void follow(const DialoguePanelHost& host);  // the editor and the parse keep up with the model
    void parse(toolui::Ui& ui, const DialoguePanelHost& host);
    void refresh_marks();
    void declare_toolbar(toolui::Ui& ui, const DialoguePanelHost& host);
    void declare_new(toolui::Ui& ui, const DialoguePanelHost& host, const std::string& anchor);
    void declare_question(toolui::Ui& ui, const DialoguePanelHost& host);
    void declare_banners(toolui::Ui& ui, const DialoguePanelHost& host);
    void declare_text(toolui::Ui& ui, const DialoguePanelHost& host);
    void declare_side(toolui::Ui& ui, const DialoguePanelHost& host);
    void declare_graph(toolui::Ui& ui, const DialoguePanelHost& host);
    void declare_preview(toolui::Ui& ui, const DialoguePanelHost& host);
    void declare_log(toolui::Ui& ui, const DialoguePanelHost& host);
    void declare_variables(toolui::Ui& ui);
    void declare_status(toolui::Ui& ui, const DialoguePanelHost& host);
    void sync_graph(toolui::Ui& ui, const DialoguePanelHost& host);
    void save_places(const DialoguePanelHost& host);
    void play(const DialoguePanelHost& host, const std::string& node);
    void speak(const DialoguePanelHost& host);  // the preview's services follow the chosen language
    std::string node_at_cursor() const;
    void node(const std::string& name, const std::string& id) { nodes_.emplace_back(name, id); }

    // The text.
    std::unique_ptr<toolui::TextEditor> editor_;
    std::shared_ptr<const toolui::TextTokenizer> tokenizer_;
    std::string path_;                       // the file the view is about
    std::uint64_t replaced_ = 0;             // DialogueModel::replaced() the editor has
    DialogueModel* model_ = nullptr;         // of the last build
    double editedAt_ = 0.0;                  // Ui::now() of the last edit
    BackgroundJob<DialogueParsed> parsing_;  // of a long text
    std::uint64_t parsingRevision_ = 0;
    int marksOf_ = -1;  // DialogueModel::parse_count() the marks were made from
    std::vector<toolui::TextDiagnostic> diagnostics_;
    std::vector<toolui::TextMark> marks_;
    std::vector<toolui::TextHint> hints_;
    int cursorLine_ = 1, cursorColumn_ = 1;
    int selectedFirst_ = 1, selectedLast_ = 1;  // the lines the selection covers: their boxes are lit
    int jumpLine_ = 0, jumpColumn_ = 1;
    bool jumpFocus_ = false, wantsFocus_ = false, focused_ = false;
    std::size_t linesDrawn_ = 0;
    std::string textId_, rootId_;

    // The toolbar, the side column.
    DialogueView view_ = DialogueView::Text;
    std::string tab_ = "nodes";
    bool newOpen_ = false;
    NewForm newForm_;
    std::vector<toolui::DropOption> fileOptions_;
    std::uint64_t filesRevision_ = ~std::uint64_t{0};
    DialogueRows nodeRows_, issueRows_;
    toolui::Selection nodeSelection_, issueSelection_;
    int rowsOf_ = -1;

    // The graph.
    DialogueLayout layout_;
    toolui::VectorGraphModel graph_;
    toolui::CanvasView graphView_;
    toolui::Selection graphSelection_;
    std::vector<DialogueLink> links_;
    std::vector<DialogueNodeSummary> summaries_;
    std::unordered_map<std::string, std::size_t> keyIndex_;  // into graph_.nodes
    int graphParse_ = -1;
    std::uint64_t graphPreview_ = ~std::uint64_t{0};
    std::uint64_t graphLanguage_ = 0;  // of the words on the boxes
    int missingTargets_ = 0;
    bool viewSet_ = false, fitWanted_ = false, askReset_ = false, dragging_ = false;
    std::size_t graphDrawn_ = 0;
    std::string graphId_, menuNode_;
    // The node of the cursor the box and the row were lit for.
    std::string selectedNode_, listedCursor_;
    std::pair<int, int> litRange_;  // a selection of several lines the graph's selection shows; zeros with none
    std::vector<toolui::menus::Item> menu_;

    // The preview.
    std::unique_ptr<DialoguePreview> preview_;
    bool previewOpen_ = false;
    std::optional<std::string> playWanted_;  // a Play that waits for the parse of a long text
    int previewErrors_ = 0;                  // of the text it started with
    std::uint64_t previewText_ = 0;          // DialogueModel::revision() of the text it started with
    std::uint64_t logOf_ = ~std::uint64_t{0};
    std::unique_ptr<toolui::TextEditor> log_;
    std::shared_ptr<const toolui::TextTokenizer> logTokenizer_;
    std::vector<toolui::TextDiagnostic> logErrors_;
    std::unique_ptr<I18n> i18n_;
    std::string language_, voice_;

    std::function<void()> later_;  // what a widget asked for; done once the widgets of the build are declared
    std::vector<std::pair<std::string, std::string>> nodes_, lists_;
};

}  // namespace fa::editor
