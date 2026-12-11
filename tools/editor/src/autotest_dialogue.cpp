// Autotest section D3: the Dialogue panel (docs/EDITOR.md, "Dialogue panel"). Editor::at_section_D3(AtScript&) adds its steps to the
// script, called by at_build_tools_script in the order of the full run (autotest_sections.h).
#include <cmath>
#include <filesystem>
#include <memory>

#include "autotest_common.h"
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
    auto count_of = [](const std::string& text, const std::string& what) {
        int n = 0;
        for (std::size_t at = text.find(what); at != std::string::npos; at = text.find(what, at + what.size())) ++n;
        return n;
    };

    const std::string sample =
        "\xEF\xBB\xBF"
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
    // The panel starts docked next to Console, which on a small display is too low: float it and give it the room a user would.
    step(2, [] {
        if (ImGuiWindow* w = panel_window("Dialogue")) ImGui::DockContextQueueUndockWindow(GImGui, w);
    });
    step(4, [] {
        ImGui::SetWindowPos("Dialogue", ImVec2(20, 40));
        ImGui::SetWindowSize("Dialogue", ImVec2(980, 560));
    });
    wait_until([this] { return at_visible("dlg:new") && panel_floating("Dialogue"); });
    step(2, [this, rel] {
        at_check(at_visible("dlg:open") && at_visible("dlg:save"), "the Dialogue panel has its file list and Save button");
        at_check(!dialogue_.model.is_open(), "no dialogue is open yet");
        at_check(open_dialogue_document(rel), "open_dialogue_document opens " + rel);
    });
    wait_until([this] { return at_visible("dlg:text") && dialogue_.lineHeight > 0 && dialogue_.originY > 0; });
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
    // ---- a click puts the cursor where it lands (this checks where the panel believes the text is)
    step(2, [this] {
        // line 9 is `    -> shop`: the click lands at the start of the node name, column 8
        const std::string_view line = dialogue_.model.line_view(8);
        const float x = dialogue_.originX + ImGui::CalcTextSize(line.data(), line.data() + 7).x + 1.0f;
        const float y = dialogue_.originY + dialogue_.lineHeight * 8.5f;
        inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, Vec2{std::round(x), std::round(y)});
    });
    step(2, [this] {
        const std::string_view line = dialogue_.model.line_view(8);
        const float x = dialogue_.originX + ImGui::CalcTextSize(line.data(), line.data() + 7).x + 1.0f;
        const float y = dialogue_.originY + dialogue_.lineHeight * 8.5f;
        inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, Vec2{std::round(x), std::round(y)});
    });
    step(3, [this] {
        const std::string_view line = dialogue_.model.line_view(8);
        const float x = dialogue_.originX + ImGui::CalcTextSize(line.data(), line.data() + 7).x + 1.0f;
        const float y = dialogue_.originY + dialogue_.lineHeight * 8.5f;
        inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, Vec2{std::round(x), std::round(y)});
    });
    wait_until([this] { return dialogue_.active; });
    step(3, [this] {
        at_check(dialogue_.cursorLine == 9 && dialogue_.cursorColumn == 8,
                 "a click on the node name of line 9 puts the cursor at 9:8 (it is " + std::to_string(dialogue_.cursorLine) +
                     ":" + std::to_string(dialogue_.cursorColumn) + ")");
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
        at_check(dialogue_.cursorLine == 9 && dialogue_.cursorColumn == 9, "...with the cursor after the letter");
        at_check(read_file(project_file(rel)) == d->original, "...and the file on disk is untouched");
        at_check(undo_depth() == d->undo, "...and typing adds no step to the editor's undo stack");
        at_check(!dirty_, "...and the scene is unchanged");
    });
    // Backspace takes the letter back: the error goes and the buffer is the saved text again
    key(SAPP_KEYCODE_BACKSPACE);
    wait_until([this] { return dialogue_.model.errors() == 0 && !dialogue_.model.stale(); });
    step(3, [this] {
        at_check(!dialogue_.model.dirty(), "undoing the typing by hand makes the buffer match the file again");
    });
    // ---- Tab inserts four spaces (a tab character is an error in a .dialogue file)
    step(2, [this] { dialogue_jump(1, 1); });
    wait_until([this] { return !dialogue_.jumpLine && dialogue_.active && dialogue_.cursorLine == 1; });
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
    // ---- the file changes on disk: a buffer without edits takes it
    step(2, [this, d, project_file, rel] {
        std::string other = d->saved;
        const std::size_t at = other.find("Goodbye");
        other.replace(at, 7, "Farewell");
        write_file(project_file(rel), other);
    });
    wait_until([this] { return dialogue_.model.text().find("Farewell") != std::string::npos; });
    step(3, [this] {
        at_check(!dialogue_.model.dirty() && !dialogue_.model.conflict(), "a file changed on disk is reloaded when there are no edits");
    });
    // ...and asks when there are: type, change the file again
    step(2, [this] { dialogue_jump(1, 1); });
    wait_until([this] { return !dialogue_.jumpLine && dialogue_.active; });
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
        at_check(at_visible("dlg:conflict:reload") && at_visible("dlg:conflict:keep"), "...and the panel offers to reload or keep");
    });
    click_widget("dlg:conflict:reload");
    wait_until([this] { return !dialogue_.model.conflict(); });
    step(3, [this] {
        at_check(dialogue_.model.text().find("Bye") != std::string::npos && dialogue_.model.text().compare(0, 1, "x") != 0,
                 "Reload from disk takes the file's text and drops the edits");
        at_check(!dialogue_.model.dirty(), "...and the buffer is clean");
    });
    // ---- the New popup makes a file and opens it
    step(2, [this] { dialogue_.newName = "guard"; });
    click_widget("dlg:new");
    wait_until([this] { return at_visible("dlg:new:create"); });
    click_widget("dlg:new:create");
    wait_until([this] { return dialogue_.model.is_open() && dialogue_.model.path() == "assets/dialogue/guard.dialogue"; });
    step(3, [this, project_file] {
        at_check(std::filesystem::exists(std::filesystem::path(project_file("assets/dialogue/guard.dialogue"))), "New wrote the file");
        at_check(dialogue_.model.errors() == 0 && dialogue_.model.doc().nodes.size() == 1, "...with one node and no errors");
    });
    // ---- clean up: the panel closes, its file and the two files are gone
    step(2, [this, project_file, rel] {
        showDialogue_ = false;
        dialogue_ = DialogueUi{};
        std::error_code ec;
        std::filesystem::remove(std::filesystem::path(project_file(rel)), ec);
        std::filesystem::remove(std::filesystem::path(project_file("assets/dialogue/guard.dialogue")), ec);
        project_files_changed();
        dirty_ = false;
    });
}

}  // namespace fa::editor
