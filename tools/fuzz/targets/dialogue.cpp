// The `*.dialogue` text (parse_dialogue, check_dialogue, print_dialogue, assign_dialogue_ids): any bytes are text of a conversation.
// Every problem is an issue with a line and a column, never a crash. A document that parses with no error must print to a text that
// parses again with no error and prints the same text (the canonical form is stable), and (when no written id repeats) its ids
// must be unique after assign_dialogue_ids.
#include <cstddef>
#include <cstdint>
#include <set>
#include <string>

#include "fa/scene/dialogue.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const std::string text(fa::fuzz::as_text(data, size));
    fa::DialogueParse parsed = fa::parse_dialogue(text, "assets/dialogue/fuzz.dialogue");
    for (const fa::DialogueIssue& i : parsed.issues)
        if (i.line < 1 || i.column < 1 || i.message.empty())
            fa::fuzz::fail("a dialogue issue without a position or a message");
    bool duplicateWritten = false;  // two written ids that are the same stay the same: the checker reports them
    for (const fa::DialogueIssue& i : fa::check_dialogue(parsed.doc))
        if (i.code == "duplicate-id") duplicateWritten = true;
    if (!parsed.ok()) return 0;
    const std::string printed = fa::print_dialogue(parsed.doc);
    fa::DialogueParse again = fa::parse_dialogue(printed, "assets/dialogue/fuzz.dialogue");
    if (!again.ok())
        fa::fuzz::fail(
            ("the printed dialogue does not parse again: " + fa::dialogue_issue_text(again.issues.front())).c_str());
    if (fa::print_dialogue(again.doc) != printed) fa::fuzz::fail("print_dialogue is not stable");
    if (duplicateWritten) return 0;
    fa::assign_dialogue_ids(again.doc);
    std::set<std::string> ids;
    for (const fa::DialogueTextRef& r : fa::dialogue_texts(again.doc))
        if (r.kind != "reason" && !ids.insert(r.id).second) fa::fuzz::fail("assign_dialogue_ids left a duplicate id");
    return 0;
}
