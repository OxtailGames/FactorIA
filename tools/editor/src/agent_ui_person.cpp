// What an agent never presses (docs/editor/EDITOR_AGENT_INTERFACE.md, "What only a person presses"): the buttons that answer a
// question about a permission, about money, about installing or sending something, or about deleting or discarding
// work. Names are the ones the panels record; a button the toolkit paints as dangerous is one as well, whatever its
// name (agent_ui.cpp).
#include <string>
#include <string_view>
#include <vector>

#include "fa/editor/agent_ui.h"

namespace fa::editor {

namespace {

struct Person {
    std::string_view pattern;  // a trailing '*' stands for any rest
    const char* reason;
};

constexpr const char* kTrust = "it decides what this project may do on this computer";
constexpr const char* kSpend = "it lets an AI or a provider spend money";
constexpr const char* kAiRules = "the AI settings decide what the AIs may do and spend";
constexpr const char* kSend = "it decides what leaves this computer";
constexpr const char* kInstall = "it installs or replaces a program";
constexpr const char* kKey = "it creates a signing key";
constexpr const char* kDelete = "it confirms deleting something";
constexpr const char* kDiscard = "it confirms throwing away unsaved work";
constexpr const char* kReplace = "it confirms replacing files";

constexpr Person kPeople[] = {
    {"trust:record", kTrust},
    {"trust:version", kTrust},
    {"trust:folder", kTrust},
    {"trust:forget", kTrust},
    {"ai:approve:yes", kSpend},
    {"ai:approve:all", kSpend},
    {"ai:review:start", kSpend},
    {"ai:review:send", kSpend},
    {"img:provider:go", kSpend},
    {"aiset:*", kAiRules},
    {"ai:roles:*", kAiRules},
    {"share:consent:always", kSend},
    {"share:consent:ask", kSend},
    {"share:consent:never", kSend},
    {"share:settings:signin", kSend},
    {"share:settings:signout", kSend},
    {"share:settings:sendnow", kSend},
    {"share:settings:resetid", kSend},
    {"send:ok", kSend},
    {"setup:install:*", kInstall},
    {"setup:license-check", kInstall},
    {"setup:license-accept", kInstall},
    {"update:install", kInstall},
    {"update:restart", kInstall},
    {"platform:keystore-create-confirm", kKey},
    {"project:delete-confirm", kDelete},
    {"proj:delete-confirm", kDelete},
    {"feedback:delete:ok", kDelete},
    {"mem:delete:confirm:*", kDelete},
    {"mem:tidy:apply", kDelete},
    {"wm:confirm:yes", kDelete},
    {"mod:paint:remove_yes", kDelete},
    {"tbl:removecol:confirm", kDelete},
    {"timebar:forget:*", kDelete},
    {"timebar:menu-forget:*", kDelete},
    {"vehicle:discard:yes", kDiscard},
    {"cells:ask_discard", kDiscard},
    {"dlg:ask:discard", kDiscard},
    {"dlg:ask:reload", kDiscard},
    {"dlg:graph:reset", kDiscard},
    {"switch:discard", kDiscard},
    {"platform:close-discard", kDiscard},
    {"gr:discard", kDiscard},
    {"gr:conflict:reload", kDiscard},
    {"gr:conflict:overwrite", kReplace},
    {"gr:force", kReplace},
    {"levelgen:replace", kReplace},
    {"insp:prefab:apply-yes", kReplace},
    {"review:confirm", kReplace},
    {"ai:revert:confirm", kReplace},
    {"ai:revert:confirm-all", kReplace},
};

}  // namespace

const char* agent_needs_person(std::string_view name) {
    // The way out of a question is never the person's alone.
    const bool wayOut = name.ends_with(":cancel") || name.ends_with("-cancel") || name.ends_with(":close");
    for (const Person& p : kPeople) {
        const bool any = p.pattern.ends_with('*');
        const std::string_view stem = any ? p.pattern.substr(0, p.pattern.size() - 1) : p.pattern;
        if ((any ? name.starts_with(stem) : name == stem) && !(any && wayOut)) return p.reason;
    }
    return nullptr;
}

std::vector<std::string> agent_needs_person_patterns() {
    std::vector<std::string> out;
    for (const Person& p : kPeople) out.emplace_back(p.pattern);
    return out;
}

}  // namespace fa::editor
