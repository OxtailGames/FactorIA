// Autotest section D3: the Dialogue panel (docs/EDITOR.md, "Dialogue panel"). Editor::at_section_D3(AtScript&) adds its steps to the
// script, called by at_build_tools_script in the order of the full run (autotest_sections.h).
#include <cmath>
#include <filesystem>
#include <memory>

#include "autotest_common.h"
#include "dialogue_panel.h"
#include "editor_internal.h"
#include "imgui_internal.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

void Editor::at_section_D3(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ------------------------------------------------------------------------------------------ D3. The Dialogue panel
    // A dialogue file with a byte-order mark and CRLF line ends, one text without an id: the panel opens it from the Project panel's
    // path, a click puts the cursor where it lands, typing a wrong node name shows an error mark after a few frames and undoing the
    // typing clears it, Save writes the ids (the bytes keep their mark and line ends; one undo step that undo and redo reverse), a
    // change of the file on disk is taken when the panel has no edits and asked about when it has.
    struct Ds {
        std::size_t undo = 0;
        std::string original;  // the bytes written first
        std::string saved;     // the bytes after Save
    };
    auto d = std::make_shared<Ds>();
    const std::string rel = "assets/dialogue/elder.dialogue";
    auto click_widget = [this, &step](const std::string& name, int button = 0) {
        step(2, [this, name] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, at_widget(name)); });
        step(2, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, at_widget(name), button); });
        step(4, [this, name, button] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, at_widget(name), button); });
    };
    auto wait_until = [this, &step](std::function<bool()> cond) {
        step(1, [this, cond] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
        });
    };
    auto key = [this, &step](int code) {
        step(2, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, code); });
        step(2, [this, code] { inject_key(SAPP_EVENTTYPE_KEY_UP, code); });
    };
    auto in_text = [this] { return shell_->ui().focus() == dialogue_.panel->text_id(); };
    auto count_of = [](const std::string& text, const std::string& what) {
        int n = 0;
        for (std::size_t at = text.find(what); at != std::string::npos; at = text.find(what, at + what.size())) ++n;
        return n;
    };

    const std::string sample = "\xEF\xBB\xBF"
                               "// The elder.\r\n"
                               "@start greeting\r\n"
                               "@speakers elder, player\r\n"
                               "@var gold = 10\r\n"
                               "\r\n"
                               "== greeting #mood:calm\r\n"
                               "elder: Hello {gold} coins. #id:a1f3c9\r\n"
                               "* [if $gold > 5] Buy a map #id:b2b2b2\r\n"
                               "    -> shop\r\n"
                               "* Goodbye #id:b3b3b3\r\n"
                               "    -> end\r\n"
                               "\r\n"
                               "== shop\r\n"
                               "elder: Nice.\r\n"
                               "-> greeting\r\n";

    step(2, [this, d, project_file, rel, sample] {
        stop();
        std::error_code ec;  // a sidecar a run before this one left would put the boxes elsewhere
        std::filesystem::remove_all(std::filesystem::path(project_file(".factoria/dialogue-layout")), ec);
        write_file(project_file(scenePath_), kFixtureScene);
        reload_scene_from_disk();
        write_file(project_file(rel), sample);
        d->original = sample;
        project_files_changed();
        dirty_ = false;
        d->undo = undo_depth();
        showDialogue_ = true;
        focus_window("Dialogue");
    });
    wait_until([this] { return at_visible("dlg:new"); });
    // The panel starts with the bottom ones, which on a small display are too low: maximize it, as a person would.
    step(2, [this] { shell_->layout().maximize("dialogue"); });
    wait_until([this] { return at_visible("dlg:new") && shell_->layout().maximized().has_value(); });
    step(2, [this, rel] {
        at_check(at_visible("dlg:open") && at_visible("dlg:save"),
                 "the Dialogue panel has its file list and Save button");
        at_check(!dialogue_.model.is_open(), "no dialogue is open yet");
        at_check(open_dialogue_document(rel), "open_dialogue_document opens " + rel);
    });
    wait_until([this] { return at_visible("dlg:text"); });
    step(3, [this, rel] {
        const DialogueModel& m = dialogue_.model;
        at_check(m.is_open() && m.path() == rel, "the panel shows " + rel);
        at_check(m.has_bom() && m.crlf() && !m.mixed_line_ends(), "...noting its byte-order mark and CRLF line ends");
        at_check(m.errors() == 0, "...which has no errors (it has " + std::to_string(m.errors()) + ")");
        at_check(m.missing_ids() == 1, "...and one text without an id (" + std::to_string(m.missing_ids()) + ")");
        at_check(m.doc().nodes.size() == 2, "...with two nodes in the outline");
        at_check(at_visible("dlg:node:greeting") && at_visible("dlg:node:shop"), "...listed in the Nodes tab");
        at_check(!m.dirty(), "...unmodified");
    });
    // ---- a click in the text gives it the keyboard; a row of the Nodes list takes the cursor to its node
    click_widget("dlg:text");
    wait_until(in_text);
    click_widget("dlg:node:shop");
    wait_until([this, in_text] { return in_text() && dialogue_.panel->cursor_line() == 13; });
    step(2, [this] { dialogue_jump(9, 8); });
    wait_until([this, in_text] { return in_text() && dialogue_.panel->cursor_line() == 9; });
    step(2, [this] {
        at_check(dialogue_.panel->cursor_column() == 8, "the cursor goes to line 9, column 8 (it is at column " +
                                                            std::to_string(dialogue_.panel->cursor_column()) + ")");
    });
    // ---- typing a letter in front of the name makes it unknown: an error mark appears once the typing stops, on that line
    step(2, [this] { inject_char('p'); });
    wait_until([this] { return dialogue_.model.errors() == 1; });
    step(3, [this, d, project_file, rel] {
        const DialogueModel& m = dialogue_.model;
        at_check(m.dirty(), "typing marks the buffer modified");
        at_check(m.errors() == 1 && m.issues().size() >= 1, "a wrong node name is an error");
        bool onLine = false;
        for (const DialogueIssue& i : m.issues())
            if (i.severity == DialogueSeverity::Error && i.line == 9 && i.column == 8) onLine = true;
        at_check(onLine, "...marked at line 9, column 8");
        at_check(dialogue_.panel->cursor_line() == 9 && dialogue_.panel->cursor_column() == 9,
                 "...with the cursor after the letter");
        at_check(read_file(project_file(rel)) == d->original, "...and the file on disk is untouched");
        at_check(undo_depth() == d->undo, "...and typing adds no step to the editor's undo stack");
        at_check(!dirty_, "...and the scene is unchanged");
    });
    // the Issues tab lists it, and a click goes there
    step(2, [this] { dialogue_jump(1, 1); });
    click_widget("dlg:tab:issues");
    wait_until([this] { return at_visible("dlg:issue:0"); });
    click_widget("dlg:issue:0");
    wait_until([this, in_text] { return in_text() && dialogue_.panel->cursor_line() == 9; });
    step(2, [this] {
        at_check(dialogue_.panel->cursor_column() == 8, "a click on an issue puts the cursor on it");
        dialogue_jump(9, 9);
    });
    click_widget("dlg:tab:nodes");
    step(2, [this] { dialogue_jump(9, 9); });
    wait_until([this, in_text] { return in_text() && dialogue_.panel->cursor_column() == 9; });
    // Backspace takes the letter back: the error goes and the buffer is the saved text again
    key(SAPP_KEYCODE_BACKSPACE);
    wait_until([this] { return dialogue_.model.errors() == 0 && !dialogue_.model.stale(); });
    step(3, [this] {
        at_check(!dialogue_.model.dirty(), "undoing the typing by hand makes the buffer match the file again");
    });
    // ---- Tab inserts four spaces (a tab character is an error in a .dialogue file)
    step(2, [this] { dialogue_jump(1, 1); });
    wait_until([this, in_text] { return in_text() && dialogue_.panel->cursor_line() == 1; });
    key(SAPP_KEYCODE_TAB);
    step(3, [this] {
        const std::string t = dialogue_.model.text();
        at_check(t.compare(0, 4, "    ") == 0 && t.find('\t') == std::string::npos, "Tab inserts four spaces");
    });
    key(SAPP_KEYCODE_BACKSPACE);
    key(SAPP_KEYCODE_BACKSPACE);
    key(SAPP_KEYCODE_BACKSPACE);
    key(SAPP_KEYCODE_BACKSPACE);
    wait_until([this] { return !dialogue_.model.dirty(); });
    // ---- Save writes the id of the text that has none, through dialogue.fix_ids: one undo step, bytes with their mark and CRLF
    click_widget("dlg:save");
    wait_until([this] { return dialogue_.model.missing_ids() == 0 && !dialogue_.model.dirty(); });
    step(3, [this, d, project_file, rel, count_of] {
        d->saved = read_file(project_file(rel));
        at_check(d->saved != d->original && d->saved.size() > d->original.size(), "Save wrote the file again");
        at_check(d->saved.compare(0, 3, "\xEF\xBB\xBF") == 0, "...with its byte-order mark");
        at_check(count_of(d->saved, "\r\n") == 15 && count_of(d->saved, "\n") == 15, "...and CRLF on every line");
        at_check(d->saved.find("elder: Nice. #id:") != std::string::npos, "...and an id on the text that had none");
        at_check(dialogue_.model.text().find("#id:") != std::string::npos && !dialogue_.model.dirty(),
                 "the buffer shows the id and is not modified");
        at_check(dialogue_.model.errors() == 0 && dialogue_.model.warnings() == 0, "...with no warnings left");
        at_check(undo_depth() == d->undo + 1, "...as one undo step");
        at_check(!dirty_, "...and the scene is unchanged");
        undo();
    });
    wait_until([this] { return dialogue_.model.missing_ids() == 1; });
    step(3, [this, d, project_file, rel] {
        at_check(read_file(project_file(rel)) == d->original, "undo puts the file back to its first bytes");
        at_check(!dialogue_.model.dirty(), "...and the clean buffer follows it");
        redo();
    });
    wait_until([this] { return dialogue_.model.missing_ids() == 0; });
    step(3, [this, d, project_file, rel] {
        at_check(read_file(project_file(rel)) == d->saved, "redo writes the id again, byte for byte");
    });
    // ---- the Graph view: a box per node, a click puts the text cursor on the node, a drag moves a box and the place goes to the sidecar
    struct Gs {
        Vec2 grab{};
        DialoguePoint before{};
        std::size_t undo = 0;
        std::string sidecar = ".factoria/dialogue-layout/assets__dialogue__elder.dialogue.json";
    };
    auto gs = std::make_shared<Gs>();
    auto var_of = [this](const std::string& name) -> const DialoguePreview::Var* {
        const DialoguePreview* pv = dialogue_.panel->preview();
        if (!pv) return nullptr;
        for (const DialoguePreview::Var& v : pv->variables())
            if (v.name == name) return &v;
        return nullptr;
    };
    step(2, [this, gs] { gs->undo = undo_depth(); });
    click_widget("dlg:view:graph");
    wait_until([this] {
        return dialogue_.panel->view() == DialogueView::Graph && at_visible("dlg:box:greeting") &&
               at_visible("dlg:box:shop");
    });
    step(3, [this, in_text] {
        const DialoguePanel& panel = *dialogue_.panel;
        at_check(panel.layout().node_count() == 2 && panel.graph_drawn() == 2, "the Graph view draws one box per node");
        at_check(panel.graph().nodes.size() == 2 && panel.graph().links.size() == 2,
                 "...and a link for the choice that goes to shop and the jump back to greeting");
        at_check(!panel.graph().nodes.empty() && panel.graph().nodes[0].badge.find("start") != std::string::npos,
                 "...with the start node marked");
        at_check(panel.layout().position(0).x == 0.0f && panel.layout().position(1).x == DialogueLayout::kColW,
                 "...laid out in layers from the start node");
        at_check(!in_text(), "...and the text, not drawn, has no keyboard");
    });
    click_widget("dlg:box:shop");
    step(3, [this] {
        const DialogueNode* shop = dialogue_.model.doc().find_node("shop");
        at_check(shop && dialogue_.panel->cursor_line() == shop->line,
                 "a click on a box puts the text cursor on its node (line " +
                     std::to_string(dialogue_.panel->cursor_line()) + ")");
        at_check(!dialogue_.panel->layout().pinned(1), "...and does not move it");
    });
    // a drag pins the box where it is dropped and writes the sidecar (not the text)
    step(2, [this, gs] {
        // Beside where the click above was: a second press on the same spot would be a double click (go to the text).
        gs->grab = at_widget("dlg:box:shop");
        gs->grab.x += 30.0f;
        gs->before = dialogue_.panel->layout().position(1);
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, gs->grab);
    });
    step(2, [this, gs] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, gs->grab); });
    step(2, [this, gs] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{gs->grab.x + 10.0f, gs->grab.y + 40.0f}); });
    step(2, [this, gs] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{gs->grab.x + 20.0f, gs->grab.y + 100.0f}); });
    step(3, [this, gs] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{gs->grab.x + 20.0f, gs->grab.y + 100.0f}); });
    wait_until([this, project_file, gs] {
        return dialogue_.panel->layout().pinned(1) &&
               std::filesystem::exists(std::filesystem::path(project_file(gs->sidecar)));
    });
    step(3, [this, gs, project_file, rel, d] {
        const DialoguePoint now = dialogue_.panel->layout().position(1);
        at_check(now.y > gs->before.y + 40.0f && now.x > gs->before.x, "dragging a box moves it");
        const std::string side = read_file(project_file(gs->sidecar));
        at_check(side.find("\"shop\"") != std::string::npos &&
                     side.find("factoria.dialogue.layout/1") != std::string::npos,
                 "...and the place is saved in " + gs->sidecar);
        at_check(read_file(project_file(rel)) == d->saved && !dialogue_.model.dirty(),
                 "...while the dialogue text is untouched");
    });
    // Split shows both: a click on a box puts the cursor in the text field
    click_widget("dlg:view:split");
    wait_until([this] {
        return dialogue_.panel->view() == DialogueView::Split && at_visible("dlg:text") &&
               at_visible("dlg:box:greeting");
    });
    click_widget("dlg:graph:fit");
    step(2, [] {});
    click_widget("dlg:box:greeting");
    wait_until([this, in_text] { return in_text() && dialogue_.panel->cursor_line() == 6; });
    step(3, [this] {
        at_check(dialogue_.panel->cursor_line() == dialogue_.model.doc().find_node("greeting")->line &&
                     dialogue_.panel->cursor_column() == 1,
                 "in Split a click on a box puts the cursor and the keyboard in the text");
    });
    // ---- Play from this node: the node under the cursor, the buffer as it is
    click_widget("dlg:play");
    wait_until([this] { return at_visible("dlg:pv:continue"); });
    step(3, [this, gs] {
        const DialoguePreview* pv = dialogue_.panel->preview();
        at_check(pv && pv->state() == DialoguePreview::State::Line && pv->node() == "greeting",
                 "Play starts the preview at the node under the cursor");
        at_check(pv && pv->current_line() && pv->current_line()->speaker == "elder" &&
                     pv->current_line()->text == "Hello 10 coins.",
                 "...and shows the first line with its speaker and the variables filled in");
        at_check(pv && pv->visited("greeting") && !pv->visited("shop"),
                 "...with the visited nodes recorded for the graph");
        at_check(undo_depth() == gs->undo && !dirty_, "...and the scene and its undo stack are untouched");
    });
    click_widget("dlg:pv:continue");
    wait_until([this] { return at_visible("dlg:pv:choice:0") && at_visible("dlg:pv:choice:1"); });
    step(3, [this] {
        const DialoguePreview* pv = dialogue_.panel->preview();
        at_check(pv && pv->choices().size() == 2 && pv->choices()[0].enabled && pv->choices()[0].text == "Buy a map",
                 "Continue shows the choices");
    });
    click_widget("dlg:pv:choice:0");
    wait_until([this] {
        const DialoguePreview* pv = dialogue_.panel->preview();
        return pv && pv->node() == "shop" && at_visible("dlg:pv:continue");
    });
    step(3, [this] {
        const DialoguePreview* pv = dialogue_.panel->preview();
        at_check(pv && pv->current_line() && pv->current_line()->text == "Nice.",
                 "choosing an option shows the next line");
        at_check(pv && pv->visited("shop") && pv->traversed("greeting", "shop"), "...and the path is recorded");
    });
    // a variable typed while it runs changes now; one typed while it does not run is the first value of the next start
    click_widget("dlg:pv:var:gold");
    step(2, [this] { inject_char('2'); });
    step(2, [this] { inject_char('5'); });
    key(SAPP_KEYCODE_ENTER);
    wait_until([var_of] {
        const DialoguePreview::Var* v = var_of("gold");
        return v && v->value == 25;
    });
    step(3, [this, var_of] {
        const DialoguePreview::Var* v = var_of("gold");
        at_check(v && v->changed, "a variable edited in the table changes in the running conversation and is marked");
    });
    click_widget("dlg:pv:stop");
    wait_until([this] {
        const DialoguePreview* pv = dialogue_.panel->preview();
        return pv && pv->state() == DialoguePreview::State::Ended;
    });
    click_widget("dlg:pv:var:gold");
    step(2, [this] { inject_char('7'); });
    key(SAPP_KEYCODE_ENTER);
    wait_until([var_of] {
        const DialoguePreview::Var* v = var_of("gold");
        return v && v->value == 7;
    });
    click_widget("dlg:pv:restart");
    wait_until([this] {
        const DialoguePreview* pv = dialogue_.panel->preview();
        return pv && pv->state() == DialoguePreview::State::Line;
    });
    step(3, [this] {
        const DialoguePreview* pv = dialogue_.panel->preview();
        at_check(pv && pv->node() == "greeting" && pv->current_line() && pv->current_line()->text == "Hello 7 coins.",
                 "Restart begins again from the same node with the first value that was typed");
        at_check(pv && pv->path().size() == 1, "...with a fresh path");
    });
    click_widget("dlg:pv:close");
    click_widget("dlg:view:text");
    wait_until([this] {
        return dialogue_.panel->view() == DialogueView::Text && !dialogue_.panel->preview_open() &&
               at_visible("dlg:node:shop");
    });
    // ---- the file changes on disk: a buffer without edits takes it
    step(2, [d, project_file, rel] {
        std::string other = d->saved;
        const std::size_t at = other.find("Goodbye");
        other.replace(at, 7, "Farewell");
        write_file(project_file(rel), other);
    });
    wait_until([this] { return dialogue_.model.text().find("Farewell") != std::string::npos; });
    step(3, [this] {
        at_check(!dialogue_.model.dirty() && !dialogue_.model.conflict(),
                 "a file changed on disk is reloaded when there are no edits");
    });
    // ...and asks when there are: type, change the file again
    step(2, [this] { dialogue_jump(1, 1); });
    wait_until(in_text);
    step(2, [this] { inject_char('x'); });
    step(2, [this, d, project_file, rel] {
        at_check(dialogue_.model.dirty(), "typing marks the buffer modified again");
        std::string other = d->saved;
        const std::size_t at = other.find("Goodbye");
        other.replace(at, 7, "Bye");
        write_file(project_file(rel), other);
    });
    wait_until([this] { return dialogue_.model.conflict(); });
    step(3, [this] {
        at_check(dialogue_.model.text().compare(0, 1, "x") == 0, "the edits are kept when the file changed under them");
        at_check(at_visible("dlg:conflict:reload") && at_visible("dlg:conflict:keep"),
                 "...and the panel offers to reload or keep");
    });
    click_widget("dlg:conflict:reload");
    wait_until([this] { return !dialogue_.model.conflict(); });
    step(3, [this] {
        at_check(dialogue_.model.text().find("Bye") != std::string::npos &&
                     dialogue_.model.text().compare(0, 1, "x") != 0,
                 "Reload from disk takes the file's text and drops the edits");
        at_check(!dialogue_.model.dirty(), "...and the buffer is clean");
    });
    // ---- Keep mine: the file changes under edits, the answer keeps them and the next Save writes them over the file
    step(2, [this] { dialogue_jump(1, 1); });
    wait_until(in_text);
    step(2, [this] { inject_char('x'); });
    step(2, [project_file, rel] {
        std::string other = read_file(project_file(rel));
        const std::size_t at = other.find("Bye");
        other.replace(at, 3, "Cya");
        write_file(project_file(rel), other);
    });
    wait_until([this] { return dialogue_.model.conflict(); });
    click_widget("dlg:conflict:keep");
    wait_until([this] { return !dialogue_.model.conflict(); });
    step(3, [this] {
        at_check(dialogue_.model.dirty() && dialogue_.model.text().compare(0, 1, "x") == 0,
                 "Keep mine keeps the edits");
        at_check(!at_visible("dlg:conflict:keep"), "...and the question goes away");
    });
    // ---- opening the file that is already open with edits does nothing: the edits are not read away
    step(3, [this, rel] {
        at_check(open_dialogue_document(rel), "opening the open file again answers true");
        at_check(dialogue_.model.dirty() && dialogue_.model.text().compare(0, 1, "x") == 0,
                 "...and keeps the edits of the buffer (no question, no reload)");
        at_check(has_unsaved_dialogue() && has_unsaved_work() && !has_unsaved_scene(),
                 "an edited dialogue counts as unsaved work (what the quit dialog asks about), the scene does not");
    });
    // ---- a project switch waits for an answer while the buffer has edits
    step(2, [this] { pendingOpen_ = projectDir_; });
    wait_until([this] { return at_visible("switch:cancel"); });
    step(3, [this] {
        at_check(!pendingOpen_.empty() && dialogue_.model.is_open() && dialogue_.model.dirty(),
                 "a project switch with dialogue edits waits for an answer and keeps the buffer");
        at_check(at_visible("switch:save") && at_visible("switch:discard"), "...offering Save, Discard and Cancel");
    });
    click_widget("switch:cancel");
    wait_until([this] { return pendingOpen_.empty(); });
    step(3, [this] {
        at_check(dialogue_.model.is_open() && dialogue_.model.dirty(), "Cancel drops the switch and keeps the edits");
    });
    // ---- Ctrl+S in the text saves the dialogue, not the scene (Cmd+S on a Mac)
    step(2, [this] { dialogue_jump(1, 1); });
    wait_until(in_text);
    step(2, [this, d] {
        d->undo = undo_depth();
#if defined(__APPLE__)
        atMods_ = SAPP_MODIFIER_SUPER;  // Cmd on a Mac
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_LEFT_SUPER);
#else
        atMods_ = SAPP_MODIFIER_CTRL;
        inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_LEFT_CONTROL);
#endif
    });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_S); });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_S); });
    step(2, [this] {
#if defined(__APPLE__)
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_SUPER);
#else
        inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_CONTROL);
#endif
        atMods_ = 0;
    });
    wait_until([this] { return !dialogue_.model.dirty(); });
    step(3, [this, d, project_file, rel] {
        const std::string now = read_file(project_file(rel));
        at_check(now.compare(0, 4,
                             "\xEF\xBB\xBF"
                             "x") == 0 &&
                     now.find("Bye") != std::string::npos && now.find("Cya") == std::string::npos,
                 "Ctrl+S in the text wrote the buffer over the changed file, with its byte-order mark");
        at_check(undo_depth() == d->undo + 1 && !dirty_, "...as one undo step, and the scene was not saved");
    });
    // ---- the file is deleted on disk: the panel says so, and Save writes it again
    step(2, [project_file, rel] {
        std::error_code ec;
        std::filesystem::remove(std::filesystem::path(project_file(rel)), ec);
    });
    wait_until([this] { return dialogue_.model.missing(); });
    step(3, [this] {
        at_check(dialogue_.model.is_open() && !dialogue_.model.dirty(),
                 "a file deleted on disk is noted and the buffer stays open");
    });
    click_widget("dlg:save");
    wait_until([this] { return !dialogue_.model.missing(); });
    step(3, [this, project_file, rel] {
        const std::string now = read_file(project_file(rel));
        at_check(now.compare(0, 4,
                             "\xEF\xBB\xBF"
                             "x") == 0 &&
                     !dialogue_.model.dirty(),
                 "Save writes a deleted file again from the buffer");
    });
    // ---- a file that mixes LF and CRLF is written with one kind on Save, without any edit
    step(2, [project_file, rel] {
        std::string other = read_file(project_file(rel));
        const std::size_t at = other.find("@start greeting\r\n");
        other.replace(at, 17, "@start greeting\n");
        write_file(project_file(rel), other);
    });
    wait_until([this] { return dialogue_.model.mixed_line_ends(); });
    step(3,
         [this] { at_check(!dialogue_.model.dirty(), "a file with mixed line ends is noted (and is not modified)"); });
    click_widget("dlg:save");
    wait_until([this] { return !dialogue_.model.mixed_line_ends(); });
    step(3, [this, project_file, rel, count_of] {
        const std::string now = read_file(project_file(rel));
        at_check(count_of(now, "\r\n") == count_of(now, "\n") && count_of(now, "\n") > 10,
                 "Save writes the unedited mixed file with CRLF on every line");
    });
    // ---- the New popup makes a file and opens it
    step(2, [this] { dialogue_.panel->new_form().name = "guard"; });
    click_widget("dlg:new");
    wait_until([this] { return at_visible("dlg:new:create"); });
    click_widget("dlg:new:create");
    wait_until(
        [this] { return dialogue_.model.is_open() && dialogue_.model.path() == "assets/dialogue/guard.dialogue"; });
    step(3, [this, project_file] {
        at_check(std::filesystem::exists(std::filesystem::path(project_file("assets/dialogue/guard.dialogue"))),
                 "New wrote the file");
        at_check(dialogue_.model.errors() == 0 && dialogue_.model.doc().nodes.size() == 1,
                 "...with one node and no errors");
    });
    // ---- a runner error shows in the preview with its line and a jump to the text
    step(2, [this] { dialogue_jump(1, 1); });
    wait_until(in_text);
    step(2, [this] {
        dialogue_.model.set_text("@start a\n@var n = 0\n\n== a\nif 1 / $n > 1\n    npc: never.\nnpc: after.\n-> end\n");
    });
    click_widget("dlg:play");
    wait_until([this] { return at_visible("dlg:pv:goto"); });
    step(3, [this] {
        const DialoguePreview* pv = dialogue_.panel->preview();
        at_check(pv && pv->state() == DialoguePreview::State::Ended && pv->error_line() == 5 &&
                     pv->error().find("division by zero") != std::string::npos,
                 "a condition that fails ends the preview with the runner's message and its line");
    });
    click_widget("dlg:pv:goto");
    wait_until([this, in_text] { return in_text() && dialogue_.panel->cursor_line() == 5; });
    step(3, [this] {
        at_check(dialogue_.panel->cursor_line() == 5 && dialogue_.panel->cursor_column() == 4,
                 "...and the jump puts the cursor on the condition (" + std::to_string(dialogue_.panel->cursor_line()) +
                     ":" + std::to_string(dialogue_.panel->cursor_column()) + ")");
    });
    // ---- clean up: the panel closes, its file and the two files are gone
    step(2, [this, project_file, rel] {
        shell_->layout().restore();  // maximized above: the sections after this one need the viewport in sight
        // Keys were used above, so Dear ImGui shows its keyboard cursor; while it does, a window that appears takes the
        // hover from under a still mouse, and the next section's first grab would not count as over the viewport.
        ImGui::SetNavCursorVisible(false);
        showDialogue_ = false;
        dialogue_ = DialogueUi{};
        std::error_code ec;
        std::filesystem::remove(std::filesystem::path(project_file(rel)), ec);
        std::filesystem::remove(std::filesystem::path(project_file("assets/dialogue/guard.dialogue")), ec);
        std::filesystem::remove_all(std::filesystem::path(project_file(".factoria/dialogue-layout")), ec);
        project_files_changed();
        dirty_ = false;
    });
}

}  // namespace fa::editor
