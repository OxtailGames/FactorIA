// The Settings window (a panel of the dock): every setting of the editor, the project and this computer as pages, listed
// by group at the left (a drop-down when narrow), with a search field over them. Pages and settings are one table
// (settings_catalog.cpp): a page draws its rows from it and the search finds them in it, so a setting can be found from
// its name, what it does, its key in the files or the name of the window it was in, on a page never opened too.
#pragma once

#include <cstdint>
#include <functional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

enum class SettingsArea : std::uint8_t { Project, Computer, Editor, Ai };

struct SettingsPage {
    std::string_view id;
    SettingsArea group;
    toolui::TextKey title;
    toolui::TextKey before;  // the name of the window it was in, which the search knows it by
    const char* alias;       // of its entry in the list, for agents and scripts
};

struct SettingsRow {
    std::string_view id, page;
    toolui::TextKey name, doc;
    std::string_view json;  // its key in the file that keeps it, "" none
};

std::span<const SettingsPage> settings_pages();
std::span<const SettingsRow> settings_rows();
const SettingsPage* settings_page(std::string_view id);
const SettingsRow* settings_row(std::string_view id);
// The row whose value decides whether `row` is on its page, "" when it always is.
std::string_view settings_shown_by(std::string_view row);
// The rows that have every word of `query` in their name, doc, key, page or old window; those found by name first.
std::vector<const SettingsRow*> settings_search(const toolui::Strings& strings, std::string_view query);

class SettingsForm;

class SettingsWindow {
public:
    using Body = std::function<void(SettingsForm&)>;
    // What a page draws, and what stands under it whatever is scrolled (Save and Revert). A page with no body is not
    // listed.
    void set_page(std::string_view id, Body body, Body footer = {});
    void show(std::string_view page);
    // Its page, scrolled to it, with its row lit for a moment and the keyboard on its control.
    void go_to(std::string_view row);
    const std::string& page() const { return page_; }
    // With no project open its pages stay listed, greyed, and show why instead of their rows.
    void set_project(bool open) { project_ = open; }
    static bool needs_project(const SettingsPage& page) {
        return page.group == SettingsArea::Project || page.id == "memory";
    }
    // A row its page does not show now: the search does not find it.
    void set_hidden(std::string_view row, bool hidden);
    const std::string& lit() const { return lit_; }
    const std::string& query() const { return query_; }
    bool narrow() const { return narrow_; }
    // Another project: what was typed goes.
    void forget();

    void declare(toolui::Ui& ui);
    // What the password fields remember is dropped: the panel was closed.
    void drop_secrets(toolui::Ui& ui);
    // The page being declared does not have its rows yet (it reads them aside): a row asked for is waited for.
    void still_reading() { reading_ = true; }
    // After the frame is laid out: scrolls to a row asked for, and asks for a build when the width changed what is shown.
    void after_layout(toolui::Ui& ui);

    // The widgets of the last build by a stable name ("set:search", "platform:save"...).
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    // The node of a row of the last build, "" when it was not declared.
    std::string row_node(std::string_view row) const;
    void mark(std::string name, std::string id) { nodes_.emplace_back(std::move(name), std::move(id)); }

private:
    friend class SettingsForm;

    struct Page {
        std::string_view id;
        Body body, footer;
    };
    const Page* body_of(std::string_view id) const;
    void declare_nav(toolui::Ui& ui);
    void declare_results(toolui::Ui& ui);
    void declare_page(toolui::Ui& ui);

    std::vector<const SettingsRow*> found(const toolui::Strings& strings) const;

    std::vector<Page> pages_;
    std::vector<std::string_view> hidden_;
    std::string page_ = "general";
    std::string query_, lit_, reveal_, rootId_;
    double litUntil_ = 0.0;
    bool litNew_ = false, narrow_ = false, reading_ = false, project_ = true;
    int revealTries_ = 0;
    std::uint64_t searchReset_ = 0;
    toolui::VectorModel results_;
    std::uint64_t resultsGeneration_ = 0;  // of the strings their words were read from
    std::string resultsFor_;
    bool resultsMade_ = false;
    toolui::Selection resultSelection_;
    std::vector<std::pair<std::string, std::string>> nodes_;
    std::vector<std::pair<std::string_view, std::string>> rows_;
    std::vector<std::string> secrets_;  // password fields that were typed in: forgotten once the keyboard leaves
};

// What a page is declared with: its rows of the catalog, and the controls they hold.
class SettingsForm {
public:
    SettingsForm(toolui::Ui& u, SettingsWindow& w) : ui(u), window(w) {}
    toolui::Ui& ui;
    SettingsWindow& window;

    // A setting of the catalog: its name at the left, what `control` declares at the right.
    template <class Control>
    toolui::FormRowResult row(std::string_view id, Control&& control, bool enabled = true,
                              const toolui::Text& reason = {}) {
        const toolui::FormRowProps props = row_begin(id, enabled, reason);
        std::forward<Control>(control)();
        return row_end(props);
    }

    // A setting that takes the page's whole width: its name as a heading with what `control` declares under it.
    template <class Control>
    void block(std::string_view id, Control&& control) {
        block_begin(id);
        std::forward<Control>(control)();
        ui.close();
    }

    // The usual controls, a row each. `mark` is the name agents and scripts know the control by.
    bool text(std::string_view id, std::string mark, std::string& value, const toolui::Text& placeholder = {},
              const toolui::Text& error = {}, bool enabled = true, const toolui::Text& reason = {});
    bool choice(std::string_view id, std::string mark, std::span<const toolui::DropOption> options, std::string& value,
                bool enabled = true, const toolui::Text& reason = {});
    // A drop-down among other controls (the child `key` of what is open), its options marked "<mark>:<key>". True when
    // another one was picked; `value` follows.
    bool drop(std::string_view key, const std::string& mark, const toolui::DropDownProps& props, std::string& value);
    bool toggle(std::string_view id, std::string mark, bool& value, bool enabled = true,
                const toolui::Text& reason = {});
    // `onRelease`: true only for a finished edit (not at each step of a drag, which Escape takes back).
    bool number(std::string_view id, std::string mark, double& value, toolui::NumberFieldProps props,
                bool onRelease = false);
    bool slider(std::string_view id, std::string mark, double& value, toolui::SliderProps props);
    void shown(std::string_view id, const toolui::Text& value);  // read only
    // A password of a row (or of the child `key` of what is open): the field never shows what is kept, `value` takes
    // what is typed in it, and the widget forgets it when the keyboard leaves. True when `value` changed.
    bool secret(std::string_view key, std::string mark, toolui::TextFieldProps props, std::string& value);

    // Between rows: a title, a sentence, what is wrong.
    void heading(std::string_view key, const toolui::Text& title);
    void note(std::string_view key, const toolui::Text& text, bool bad = false);
    void warning(std::string_view key, const toolui::Text& text) { note_of(key, text, toolui::ColorRole::Text); }
    // A button, marked; true when it was pressed.
    bool button(std::string_view key, std::string mark, toolui::ButtonProps props);
    // What the next row says on hover instead of its doc of the catalog.
    void tip(toolui::Text text) { tip_ = std::move(text); }
    // Of the child `key` of what is open now.
    void mark(std::string name, std::string_view key) { window.mark(std::move(name), ui.child_id(key)); }

private:
    bool begun_ = false;  // something stands above what comes next on the page
    toolui::Text tip_;
    toolui::FormRowProps row_begin(std::string_view id, bool enabled, const toolui::Text& reason);
    toolui::FormRowResult row_end(const toolui::FormRowProps& props);
    void open_row(std::string_view id, toolui::NodeDesc desc);  // the node a search goes to, lit when it did
    void block_begin(std::string_view id);
    void note_of(std::string_view key, const toolui::Text& text, toolui::ColorRole ink);
};

}  // namespace fa::editor
