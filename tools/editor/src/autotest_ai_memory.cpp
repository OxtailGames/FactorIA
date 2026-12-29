// Autotest section M7: the Memory page (docs/editor/EDITOR_ASSISTANT.md, "Memory page"). Editor::at_section_M7(AtScript&) adds its
// steps to the script, called by at_build_tools_script in the order of the full run (autotest_sections.h).
#include <filesystem>
#include <memory>

#include "autotest_common.h"
#include "editor_internal.h"
#include "settings_dock.h"
#include "fa/ai/memory.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

void Editor::at_section_M7(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    // ------------------------------------------------------------------------------------------ M7. The Memory window
    // Four entries are written to the project's memory file (two of them the same sentence, for Tidy). AI > Memory... opens the window:
    // an entry is added with the form (the <private> part is never stored), edited in place (it becomes the user's), taken back with Undo,
    // deleted after the question and brought back from Recently removed, a link chip jumps into a group that was collapsed, the search
    // narrows the list, and Tidy shows what it would do and writes nothing until Apply. Every wait is a condition, never a frame count.
    struct Ms {
        std::string before;  // the memory file as it was
    };
    auto ms = std::make_shared<Ms>();
    auto wait_until = [this, &step](std::function<bool()> cond, const std::string& what) {
        step(1, [this, cond, what] {
            atWaitCount_ = 0;
            atWaitUntil_ = cond;
            atWaitWhat_ = what;
        });
    };
    auto type = [this, &step](const std::string& text) {
        step(3, [this, text] {
            for (char c : text) inject_char(unsigned(static_cast<unsigned char>(c)));
        });
    };
    auto memory_file = [project_file]() { return read_file(project_file(".factoria/ai/memory.json")); };
    auto entry = [this](const std::string& id) -> const ai::MemoryEntry* {
        return aiMemory_ ? aiMemory_->find(id) : nullptr;
    };
    auto removed_has = [this](const std::string& id) {
        if (!aiMemory_) return false;
        for (const ai::MemoryDeleted& d : aiMemory_->removed())
            if (d.entry.id == id) return true;
        return false;
    };
    auto tidy_done = [this] { return aiMemory_ && !aiMemory_->tidy_running() && aiMemory_->tidy_report().has_value(); };

    // ---- the memory file, four entries
    step(2, [this, project_file] {
        stop();
        reset_ai_memory_state();
        std::error_code ec;
        for (const char* name : {"memory.json", "memory.json.bak", "memory.json.bak.1", "memory.json.broken"})
            std::filesystem::remove(std::filesystem::path(project_file(std::string(".factoria/ai/") + name)), ec);
        auto put = [this](const char* kind, const char* text, const char* source, std::vector<std::string> links = {}) {
            ai::MemoryEntry e;
            e.kind = kind;
            e.text = text;
            e.source = source;
            e.links = std::move(links);
            auto r = ai::memory_upsert(projectDir_, std::move(e));
            at_check(r.ok(), "the test memory entry is written: " + (r.ok() ? std::string() : r.error().to_string()));
        };
        put("fact", "The player is a small cat", "ai");                 // mem-1
        put("decision", "Levels use a 16 px grid", "user", {"mem-1"});  // mem-2
        put("fact", "Ten levels, no more", "ai");                       // mem-3
        put("fact", "ten levels, no more", "ai");                       // mem-4: the same sentence, for Tidy
    });
    click("menu:ai");
    click("menu:ai-memory");
    wait_until([this] { return at_visible("mem:row:mem-4") && at_visible("mem:row:mem-2"); },
               "the Memory window to list the entries");
    step(2, [this, entry] {
        at_check(at_visible("mem:search"), "AI > Memory... opens the Memory page of Settings");
        at_check(aiMemory_ && aiMemory_->entries().size() == 4, "it lists the four entries of the file");
        at_check(at_visible("mem:group:fact") && at_visible("mem:group:decision") &&
                     !at_visible("mem:group:preference"),
                 "they are grouped by kind (no preference, no group)");
        at_check(entry("mem-2") && entry("mem-2")->source == "user" && entry("mem-1")->source == "ai",
                 "the rows know who wrote them");
        at_check(!at_enabled("mem:add"), "Add is off while the text is empty");
        at_check(at_visible("mem:tidy"), "Tidy is offered (ai.memory_consolidate exists in this build)");
    });

    // ---- add: the <private> part is never stored
    click("mem:add:text");
    type("Pixel font<private>sk-secret-123</private> for menus");
    wait_until(
        [this] { return settings_dock().memory.addText.find("menus") != std::string::npos && at_enabled("mem:add"); },
        "the add form to take the text");
    step(2, [this] { at_check(at_visible("mem:add:text"), "the add box is drawn"); });
    click("mem:add");
    wait_until([entry] { return entry("mem-5") != nullptr; }, "the new entry to appear");
    step(3, [this, entry, memory_file] {
        const ai::MemoryEntry* e = entry("mem-5");
        at_check(e && e->text == "Pixel font for menus" && e->kind == "fact" && e->source == "user",
                 "the entry is stored without the <private> text, as a fact, signed user (it is: " +
                     (e ? e->text + " / " + e->source : std::string("missing")) + ")");
        at_check(memory_file().find("sk-secret-123") == std::string::npos,
                 "...and the private text is nowhere in the file");
        at_check(settings_dock().memory.addText.empty(), "...and the add box is empty again");
        at_check(aiMemory_->can_undo(), "...and the window can take it back");
    });

    // ---- edit in place: the entry becomes the user's
    wait_until([this] { return at_visible("mem:edit:mem-1"); }, "the Edit button of mem-1");
    click("mem:edit:mem-1");
    wait_until([this] { return at_visible("mem:edit:text:mem-1"); }, "the edit box of mem-1");
    step(3, [this] {
        at_check(settings_dock().memory.editId == "mem-1" &&
                     settings_dock().memory.editText == "The player is a small cat",
                 "Edit opens the entry's text in place");
    });
    type(
        " black");  // the box has the keyboard focus: an active field keeps its own copy of the text, so the test types
    wait_until([this] { return settings_dock().memory.editText.find("black") != std::string::npos; },
               "the typed word in the edit box");
    wait_until([this] { return at_visible("mem:edit:save:mem-1"); }, "Save");
    click("mem:edit:save:mem-1");
    wait_until([entry] { return entry("mem-1") && entry("mem-1")->text.find("black") != std::string::npos; },
               "the edit to reach the file");
    step(3, [this, entry, memory_file] {
        at_check(entry("mem-1")->source == "user", "an edited entry is the user's (source user)");
        at_check(settings_dock().memory.editId.empty(), "...and the editor closes");
        at_check(memory_file().find("black") != std::string::npos, "...and the file has the new text");
    });

    // ---- undo: the edit, then the add
    wait_until([this] { return at_enabled("mem:undo"); }, "Undo");
    click("mem:undo");
    wait_until([entry] { return entry("mem-1") && entry("mem-1")->text == "The player is a small cat"; },
               "Undo to put the old text back");
    step(3,
         [this, entry] { at_check(entry("mem-1")->source == "ai", "Undo puts the old text and the old source back"); });
    click("mem:undo");
    wait_until([entry] { return entry("mem-5") == nullptr; }, "the second Undo to remove the added entry");
    step(3, [this, removed_has] { at_check(removed_has("mem-5"), "an undone add is under Recently removed"); });

    // ---- Recently removed: Restore
    wait_until([this] { return at_visible("mem:removed"); }, "the Recently removed header");
    click("mem:removed");
    wait_until([this] { return at_visible("mem:restore:mem-5"); }, "the Restore button of mem-5");
    click("mem:restore:mem-5");
    wait_until([entry] { return entry("mem-5") != nullptr; }, "Restore to bring mem-5 back");
    step(3, [this, entry] {
        at_check(entry("mem-5") && entry("mem-5")->text == "Pixel font for menus",
                 "Restore brings the entry back with its text");
    });

    // ---- a link chip jumps into a group that is collapsed
    wait_until([this] { return at_visible("mem:group:fact"); }, "the Facts header");
    click("mem:group:fact");
    wait_until([this] { return !at_visible("mem:row:mem-1"); }, "the Facts group to collapse");
    click("mem:text:mem-2");  // its links stand under the list
    wait_until([this] { return at_visible("mem:link:mem-2:mem-1"); }, "the links of mem-2 under the list");
    click("mem:link:mem-2:mem-1");
    wait_until([this] { return at_visible("mem:row:mem-1"); }, "the link to open the group of mem-1");
    step(3, [this] {
        at_check(settings_dock().memory.selection.cursor == "e:mem-1", "the entry the link names is picked");
    });

    // ---- the search
    click("mem:search");
    type("grid");
    wait_until(
        [this] {
            return settings_dock().memory.search == "grid" && !at_visible("mem:row:mem-1") &&
                   at_visible("mem:row:mem-2");
        },
        "the search to narrow the list to the grid decision");
    for (int i = 0; i < 4; ++i) {  // the search box is active: it is emptied with the keys, as a person would
        step(2, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_BACKSPACE); });
        step(2, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_BACKSPACE); });
    }
    wait_until([this] { return at_visible("mem:row:mem-1") && at_visible("mem:row:mem-3"); },
               "the full list after the search is cleared");

    // ---- another program writes the file: the page asks for its own frames, as no watcher sees that folder
    // Waited for: a frame that starts on the wake's own time has dropped it and not yet asked again.
    wait_until([this] { return wakes_.asked("memory") == in_view(); },
               "the Memory page in sight to ask to be woken to look at its file");
    step(1, [this] {
        ai::MemoryEntry e;
        e.kind = "preference";
        e.text = "Written by another program";
        e.source = "ai";
        at_check(ai::memory_upsert(projectDir_, std::move(e)).ok(), "an entry is written from outside");
    });
    wait_until([this] { return at_visible("mem:group:preference"); }, "the entry written from outside to appear");

    // ---- delete asks first
    wait_until([this] { return at_visible("mem:delete:mem-2"); }, "Delete of mem-2");
    click("mem:delete:mem-2");
    wait_until([this] { return at_visible("mem:delete:confirm:mem-2"); }, "the question");
    step(3, [this, entry] { at_check(entry("mem-2") != nullptr, "Delete only asks: the entry is still there"); });
    click("mem:delete:cancel:mem-2");
    wait_until([this] { return !at_visible("mem:delete:confirm:mem-2"); }, "the question to go");
    step(3, [this, entry] { at_check(entry("mem-2") != nullptr, "Keep it leaves the entry"); });
    wait_until([this] { return at_visible("mem:delete:mem-2"); }, "Delete of mem-2 again");
    click("mem:delete:mem-2");
    wait_until([this] { return at_visible("mem:delete:confirm:mem-2"); }, "the question again");
    click("mem:delete:confirm:mem-2");
    wait_until([entry] { return entry("mem-2") == nullptr; }, "the entry to go");
    step(3, [this, removed_has] { at_check(removed_has("mem-2"), "a deleted entry is kept under Recently removed"); });

    // ---- Tidy: the preview writes nothing, Apply merges the two copies of one sentence
    wait_until([this] { return at_enabled("mem:tidy"); }, "Tidy");
    step(2, [ms, memory_file] { ms->before = memory_file(); });
    click("mem:tidy");
    wait_until(tidy_done, "the Tidy preview");
    step(3, [this, ms, memory_file] {
        const MemoryTidyReport& rep = *aiMemory_->tidy_report();
        at_check(rep.ok && rep.dryRun, "Tidy first shows a preview (" + english(rep.error) + ")");
        // A Tidy that failed has no result: the check above says why.
        const Json result = rep.result.is_object() ? rep.result : Json::object();
        at_check(result.value("changed", false) && !result.value("merged", Json::array()).empty(),
                 "...that merges the two copies of the sentence");
        at_check(memory_file() == ms->before, "...and writes nothing");
        at_check(at_visible("mem:tidy:summary") && at_visible("mem:tidy:apply"), "...with an Apply button");
    });
    click("mem:tidy:apply");
    wait_until(
        [this] {
            return aiMemory_ && !aiMemory_->tidy_running() && aiMemory_->tidy_report() &&
                   !aiMemory_->tidy_report()->dryRun;
        },
        "Apply to finish");
    step(3, [this, entry, removed_has, project_file] {
        at_check(aiMemory_->tidy_report()->ok, "Apply ran: " + english(aiMemory_->tidy_report()->error));
        at_check(entry("mem-3") != nullptr && entry("mem-4") == nullptr, "the older copy stays, the newer is gone");
        at_check(removed_has("mem-4"), "...and what the merge replaced is under Recently removed");
        at_check(std::filesystem::exists(std::filesystem::path(project_file(".factoria/ai/memory.json.bak"))),
                 "...and the old file is kept as memory.json.bak");
    });
    wait_until([this] { return at_visible("mem:tidy:dismiss"); }, "Dismiss");
    click("mem:tidy:dismiss");
    wait_until([this] { return !at_visible("mem:tidy:summary"); }, "the Tidy result to go");

    // ---- clean up: the window closes and the files go
    step(3, [this, project_file] {
        reset_ai_memory_state();
        std::error_code ec;
        for (const char* name : {"memory.json", "memory.json.bak", "memory.json.bak.1"})
            std::filesystem::remove(std::filesystem::path(project_file(std::string(".factoria/ai/") + name)), ec);
    });
}

}  // namespace fa::editor
