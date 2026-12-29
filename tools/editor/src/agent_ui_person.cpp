// Which controls of the editor an agent may use through editor.ui.*, and which are the person's (docs/editor/
// EDITOR_AGENT_INTERFACE.md, "What only a person presses"). The table lists what is SAFE as much as what is not: a
// control nobody classified is the person's. So a new widget is added here before an agent can press it, and
// agent_ui_tests.cpp fails for a registered name that no rule covers.
#include <algorithm>
#include <array>

#include "fa/editor/agent_ui.h"

namespace fa::editor {

namespace {

// `pattern`: a whole name; or with one '*' (any rest in that place); or ending in "**" when what follows is a name out of
// the project (a file, an entity, a component), which no word of it can make dangerous.
struct Rule {
    std::string_view pattern;
    const char* person;                  // why it is the person's alone; null: an agent's too
    Capability need = Capability::Read;  // beyond what editor.ui.press itself takes
};

constexpr const char* kTrust =
    "trusting a project is the person's: project.trust_status tells an agent where it stands";
constexpr const char* kAiSetup =
    "what an AI may do, and with what, is set up by the person (the files of ai.json and factoria.json an agent may "
    "write are its own commands' business)";
constexpr const char* kApprove = "the person approves what an AI does";
constexpr const char* kMessage = "a message to an AI is sent by the person";
constexpr const char* kRevert = "taking a run back is the person's: checkpoint.diff shows what it changed";
constexpr const char* kKeep =
    "keeping or undoing what a run changed is the person's: checkpoint.diff shows what it changed";
constexpr const char* kSpend = "it sends a paid request to a provider: an agent calls the command that does it";
constexpr const char* kSharing = "sending reports out is the person's decision: feedback.list reads them";
constexpr const char* kInstall = "installing and updating programs is the person's decision";
constexpr const char* kKeys = "signing keys are the person's alone";
constexpr const char* kToolFolders =
    "an export runs programs of the JDK and SDK folders, which this computer's settings keep: the person's alone";
constexpr const char* kDialog = "it opens a system dialog, which stops the editor until somebody answers it: set the "
                                "field, or use the command that "
                                "takes the path";
constexpr const char* kProgram = "it runs a program or opens another application on this machine";
constexpr const char* kCommandLine = "the command line runs any command as the person: call the command itself";
constexpr const char* kDelete = "it deletes for good";
constexpr const char* kDiscard =
    "it throws work away or reloads over what is not saved: save it, or ask the person which to keep";
constexpr const char* kReplace =
    "it replaces or overwrites files: use the command that writes them, which checks the folder locks";
constexpr const char* kExport = "publishing and exporting are the person's: project.export does it with its capability";
constexpr const char* kOtherProject = "which project is open is the person's choice";
constexpr const char* kMemory = "the AI's memory is changed with ai.memory, ai.memory_set and ai.memory_delete";

constexpr Capability kAnywhere = Capability::WriteAnywhere;  // a setting of the user, or a folder outside the project

constexpr Rule kRules[] = {
    // The toolkit's frame (node ids). Buttons and menu items of the toolkit that no rule covers are the person's.
    {"editor/toolbar/**", nullptr},
    {"editor/playbar/**", nullptr},
    {"editor/status/**", nullptr},
    {"editor/interface**", nullptr, kAnywhere},
    {"editor/panelsList/**", nullptr},
    {"editor/panelsList/reset", "it replaces the person's arrangement of the panels"},
    {"editor/dock/panel/graph/**", nullptr},
    {"editor/dock/panel/graph/area/graph/changed/reload", kDiscard},
    {"editor/dock/panel/graph/area/graph/changed-on-disk/buttons/overwrite", kReplace},
    {"editor/dock/panel/graph/area/graph/changed-on-disk/buttons/reload", kDiscard},
    {"editor/dock/panel/graph/area/graph/discard/buttons/discard", kDiscard},
    {"editor/dock/panel/graph/area/graph/snippet/buttons/overwrite", kReplace},
    // The windows a project makes: what a press runs is held to the window's capabilities and the caller's at once.
    {"editor/dock/panel/*/area/allow/yes",
     "allowing what a window of the project asks for is the person's: a window runs with more than an agent gets only "
     "once a person has seen the file that asks for it"},
    {"editor/dock/panel/window.**", nullptr},
    // A project's actions (tools/actions) run with the rights of who pressed.
    {"action:**", nullptr},
    // The forms of the project's tools: a press runs the tool with what the caller may do, and no more.
    {"editor/dock/panel/*/area/trust/open", kTrust},
    {"editor/dock/panel/project.**", nullptr},
    // A project's file editors (tools/editors): the view's presses are held to the file's capabilities and the caller's,
    // and Save to the caller's writeProject. What writes over the file or drops what is not saved is named.
    {"editor/dock/panel/edit.**", nullptr},
    {"editor/file-close/**", nullptr},  // "Don't save" is marked as destroying
    {"editor/dock/panel/*/area/doc/allow/yes", "allowing what a file of the project asks for is the person's"},
    {"editor/dock/panel/*/area/doc/conflict/mine", kReplace},
    {"editor/dock/panel/*/area/doc/conflict/theirs", kDiscard},
    {"editor/dock/panel/*/area/doc/lost/back", "it writes back a file that was deleted outside: ask the person"},
    {"editor/dock/panel/viewport/viewHeader/**", nullptr},
    {"editor/dock/panel/viewport/viewHeader/view.menu/list/onDemand", nullptr, kAnywhere},
    // The Hierarchy changes the open scene only, undo included: its rows, its menu and the dialog it opens.
    {"editor/dock/panel/hierarchy/**", nullptr},
    // The assistant's chats, and what a review is asked with. The way out of that question is anybody's.
    {"editor/dock/panel/ai/area/ai/chats/tabs/**", kAiSetup},
    {"editor/dock/panel/ai/area/ai/aireview/**", kAiSetup},
    {"editor/dock/panel/ai/area/ai/aireview/buttons/cancel", nullptr},
    {"editor/attach/**", nullptr},
    // The Animation panel edits clips through anim.* commands; its forms may replace files.
    {"editor/dock/panel/animation/**", nullptr},
    {"editor/dock/panel/animation/area/graph/reload", kDiscard},
    {"editor/dock/panel/animation/area/clips/generate/body/overwrite", kReplace},
    {"editor/dock/panel/animation/area/clips/generate/body/generate-replace", kReplace},
    {"editor/dock/panel/animation/area/clips/autorig/body/overwrite", kReplace},
    {"editor/dock/panel/animation/area/clips/autorig/body/create-replace", kReplace},
    {"editor/dock/panel/animation/area/clips3d/main/inspector/generate/body/genreplace", kReplace},
    {"editor/dock/panel/animation/area/clips3d/main/inspector/generate/body/generate-replace", kReplace},
    {"editor/dock/panel/animation/area/clips3d/main/inspector/retarget/body/retarget-replace", kReplace},
    // The Table and Particles panels: their controls are anybody's; the answers that write over files are not.
    {"editor/dock/panel/particle/**", nullptr},
    {"editor/dock/panel/table/**", nullptr},
    {"editor/dock/panel/table/area/table/error-actions/force", kReplace},
    {"editor/dock/panel/table/area/table/removecol/buttons/remove", kDelete},
    {"editor/dock/panel/table/area/table/csv-pop/csv-actions/import-replace", kReplace},
    {"editor/dock/panel/table/area/table/csv-pop/csv-actions/export",
     "it writes over the file named: use the table's export command"},
    // The Log lists and filters for anybody. Its command line is the person's: what is typed there runs as theirs.
    {"editor/dock/panel/console/**", nullptr},
    {"editor/dock/panel/console/area/bottom/command", kCommandLine},
    {"log:**", nullptr},
    {"log:command", kCommandLine},
    {"log:offer:*", kCommandLine},
    {"log:show", kProgram},
    {"console:tab:*", nullptr},
    {"audio:**", nullptr},
    {"validation:**", nullptr},
    {"validation:show", kProgram},

    // The menus' items, one by one: a new one is nobody's until it is here.
    {"menu:ai", nullptr},
    {"menu:ai-memory", nullptr},
    {"menu:ai-roles", nullptr},
    {"menu:ai-settings", nullptr},
    {"menu:animate-fx", nullptr},
    {"menu:colliders", nullptr},
    {"menu:copy", nullptr},
    {"menu:cut", nullptr},
    {"menu:duplicate", nullptr},
    {"menu:edit", nullptr},
    {"menu:documentation", nullptr},
    {"menu:engine-feedback", nullptr},
    {"menu:export", nullptr},
    {"menu:feedback-settings", nullptr},
    {"menu:file", nullptr},
    {"menu:graphics", nullptr},
    {"menu:interface-settings", nullptr},
    {"menu:joints", nullptr},
    {"menu:navmesh", nullptr},
    {"menu:overlay", nullptr},
    {"menu:paste", nullptr},
    {"menu:platform-settings", nullptr},
    {"menu:play", nullptr},
    {"menu:play-from-here", nullptr},
    {"menu:play-full", nullptr, kAnywhere},  // a preference in the user's folder, like the next ones
    {"menu:play-phone", nullptr},
    {"menu:play-sessions", nullptr},
    {"menu:play-step", nullptr},
    {"menu:play-step-back", nullptr},
    {"menu:probes", nullptr},
    // A project's scene files (tools/scene): which are drawn is a preference in the user's folder.
    {"menu:project-drawings", nullptr},
    {"menu:project-drawings:*", nullptr, kAnywhere},
    {"menu:project-drawings:use:**", nullptr, Capability::WriteProject},  // writes factoria.json, nothing else
    {"menu:project-drawings:allow:*",
     "allowing what a scene file of the project asks for is the person's: it runs with more than an agent gets only "
     "once a person has seen the file that asks for it"},
    {"menu:project-trust", nullptr},
    {"menu:revert-ai", nullptr},
    {"menu:review", nullptr},
    {"menu:save", nullptr},
    {"menu:screenshot", nullptr},
    {"menu:setup", nullptr},
    {"menu:undo", nullptr},
    {"menu:validate", nullptr},
    {"menu:version", nullptr},
    {"menu:viewport-view", nullptr},
    {"menu:viewport-view:*", nullptr, kAnywhere},
    {"menu:draw-on-demand", nullptr, kAnywhere},
    {"menu:play-keep-past", nullptr, kAnywhere},
    {"menu:update-check-at-start", nullptr, kAnywhere},
    {"menu:check-updates", kInstall},
    {"menu:play-auto", "it starts a separate process: use play.auto"},
    {"viewport:**", nullptr},
    {"viewport:camera-trackpad", nullptr, kAnywhere},  // writes the user's input settings

    // The AI panel and its windows: the person's, but for reading and writing (not sending) in the message box.
    {"ai:*", kAiSetup},
    {"ai:approve*", kApprove},
    {"ai:approve:cancel", kApprove},  // saying no for the person is deciding too
    {"ai:revert*", kRevert},
    {"ai:undo-revert", kRevert},
    {"ai:change:*", kKeep},
    {"ai:lock:release:**", "only the person releases another chat's folder"},
    {"ai:detached", nullptr},
    {"ai:input", nullptr},
    {"ai:input:grip", nullptr},
    {"ai:jump", nullptr},
    {"ai:message", "a reply may hold a link, which only the person opens"},
    {"ai:status", nullptr},
    {"ai:stuck", nullptr},
    {"aiset:*", kAiSetup},
    {"aiset:close", nullptr},
    {"aiset:tab:*", nullptr},
    {"aiset:ext:browse", kDialog},
    {"trust:*", kTrust},
    {"tools:close-*", kAiSetup},  // saves or drops what names a program that is run
    {"tools:close-keep", nullptr},
    {"mem:*", kMemory},
    {"mem:delete:confirm:**", kMemory},
    {"mem:group:**", nullptr},
    {"mem:row:**", nullptr},
    {"mem:list", nullptr},
    {"mem:refresh", nullptr},
    {"mem:search", nullptr},

    // Money, the network, the machine.
    {"img:provider:*", kSpend},
    {"share:*", kSharing},
    {"share:consent:**", kSharing},
    {"share:settings:**", kSharing},
    {"send:*", kSharing},
    {"send:ok", kSharing},
    {"setup:*", kInstall},
    {"setup:log", nullptr},
    {"setup:open-general", nullptr},
    {"update:*", kInstall},
    {"update:disknotnow", nullptr},
    {"update:notnow", nullptr},
    {"dev:*", kProgram},
    {"dev:phone:*", nullptr},
    {"dev:phone:open", kProgram},
    {"dev:phone:start", kProgram},
    {"toast:screenshot-reveal", kProgram},
    {"toasts:more", nullptr},  // the line of folded messages: it opens the log
    // "Turn on" of a project's extension, in its window or its file's tab (ProjectWindows::why_not_turn_on).
    {"turnOn:**", nullptr, kAnywhere},
    {"rep:*", nullptr},
    {"rep:run", "it starts a separate process: use play.auto"},
    {"rep:delete", kDelete},
    {"rep:ask:delete", kDelete},
    {"rep:review:send", kMessage},
    {"recipe:notice", nullptr},
    {"recipe:notnow", nullptr},
    {"recipe:regenerate", kSpend},
    {"autoplay:report", nullptr},

    // Export, platforms and projects.
    {"exp:*", kExport},
    {"exp:android-format", nullptr},
    {"exp:play-phone", nullptr},
    {"exp:problem:**", nullptr},
    {"exp:release", nullptr},
    {"exp:save-scene", nullptr},
    {"exp:settings", nullptr},
    {"exp:settings:**", nullptr},
    {"exp:setup:**", kInstall},
    {"exp:web-single-file", nullptr},
    {"exp:windows-format", nullptr},
    {"platform:*", nullptr},
    {"platform:choose:**", kDialog},
    {"platform:clear:jdk", kToolFolders},
    {"platform:clear:sdk", kToolFolders},
    {"platform:close-discard", kDiscard},
    {"platform:disk-reload", kDiscard},
    {"platform:field:android.jdk", kToolFolders},
    {"platform:field:android.keystore", kKeys},
    {"platform:field:android.sdk", kToolFolders},
    {"platform:keystore-*", kKeys},
    {"platform:remember", kKeys},
    {"platform:revert", kDiscard},
    {"platform:toolchain-refresh", kProgram},
    {"project:*", kOtherProject},
    {"project:delete", kDelete},
    {"project:delete-confirm", kDelete},
    {"project:tab-*", nullptr},
    {"examples:create", kOtherProject},  // downloads an example and opens it as a new project
    {"examples:*", nullptr, kAnywhere},

    // The browser of the project's files.
    {"proj:*", nullptr},
    {"proj:act:overwrite", kReplace},
    {"proj:act:replace", kReplace},
    {"proj:ctx:delete", nullptr},  // asks first
    {"proj:ctx:regenerate", kSpend},
    {"proj:ctx:reveal", kProgram},
    {"proj:delete-confirm", kDelete},
    {"proj:file:**", nullptr},
    {"proj:folder:**", nullptr},
    {"proj:regenerate", kSpend},

    // The panels that edit: an agent's. What deletes there can be undone; what overwrites or discards is named.
    {"a3:*", nullptr},
    {"a3:delete", nullptr},
    {"a3:event:remove", nullptr},
    {"a3:genreplace", kReplace},
    {"a3:marker:remove", nullptr},
    {"add:*", nullptr},
    {"ag:*", nullptr},
    {"ag:blend:remove*", nullptr},
    {"ag:layer:remove:*", nullptr},
    {"ag:many:delete", nullptr},
    {"ag:param:remove:*", nullptr},
    {"ag:reload", kDiscard},
    {"ag:state:delete", nullptr},
    {"ag:trans:delete", nullptr},
    {"anim:*", nullptr},
    {"anim:event:delete", nullptr},
    {"anim:gen:overwrite", kReplace},
    {"anim:menu:delete", nullptr},
    {"art:*", nullptr},
    {"art:fix:**", "it rewrites the art: art.lint says what is wrong, the asset's own commands fix it"},
    {"ask:field", nullptr},
    {"bone:*", nullptr},
    {"bone:rig:overwrite", kReplace},
    {"canvas:*", nullptr},
    {"cells:*", nullptr},
    {"cells:ask_discard", kDiscard},
    {"cmp:*", nullptr},
    {"dlg:*", nullptr},
    {"dlg:ask:discard", kDiscard},
    {"dlg:ask:reload", kDiscard},
    {"dlg:conflict:keep", kReplace},
    {"dlg:conflict:reload", kDiscard},
    {"dlg:file:**", nullptr},
    {"dlg:graph:reset", kDiscard},
    {"dlg:reload", kDiscard},
    {"dress:*", nullptr},
    {"dress:overwrite", kReplace},
    {"dress:bake-replace", kReplace},
    {"fb:*", nullptr},
    {"fb:delete", nullptr},  // asks first
    {"fb:delete:ok", kDelete},
    {"fb:retrospective", kSpend},
    {"fb:row:**", nullptr},
    {"fb:send", kSharing},
    {"fb:share:**", kSharing},
    {"fol:*", nullptr},
    {"fol:mode:remove", nullptr},  // the brush that erases instances: a mode, nothing is deleted by pressing it
    {"gfx:*", nullptr},
    {"gfx:revert", kDiscard},
    {"gizmo:*", nullptr},
    {"gr:*", nullptr},
    {"gr:conflict:overwrite", kReplace},
    {"gr:conflict:reload", kDiscard},
    {"gr:discard", kDiscard},
    {"gr:file:**", nullptr},
    {"gr:force", kReplace},
    {"gr:menu:delete", nullptr},  // a node, a param, a texture: one Undo brings it back
    {"gr:param:delete:*", nullptr},
    {"gr:reload", kDiscard},
    {"gr:side:delete", nullptr},
    {"gr:texture:delete:*", nullptr},
    {"help:*", nullptr},
    {"help:web:open", kProgram},
    {"img:*", nullptr},
    {"img:*:remove", nullptr},
    {"img:frame:delete", nullptr},
    {"img:layer:remove", nullptr},
    {"img:palette:remove", nullptr},
    {"img:reload", kDiscard},
    {"insp:ctx:apply", kReplace},  // writes the prefab's file at once, which insp:prefab:apply asks about first
    {"insp:hdrctx:apply", kReplace},
    {"insp:hdrctx:project", nullptr, kAnywhere},  // turns on what was turned off (ProjectWindows::why_not_turn_on)
    {"insp:**", nullptr},
    {"insp:prefab:apply-yes", kReplace},
    {"joint:*", nullptr},
    {"jointdraw:*", nullptr},
    {"lev:*", nullptr},
    {"lev:delete", nullptr},
    {"lev:reload", nullptr},
    {"lev:removeSlot", nullptr},
    {"levelgen:*", nullptr},
    {"levelgen:replace", kReplace},
    {"levelgen:replace-cancel", nullptr},
    {"lm:*", nullptr},
    {"md:*", nullptr},
    {"mod:*", nullptr},
    {"mod:knob:remove:*", nullptr},
    {"mod:outline:remove_hole", nullptr},
    {"mod:overwrite", kReplace},
    {"mod:paint:remove", nullptr},
    {"mod:paint:remove_yes", kDelete},
    {"mod:paint:stamp-over", kReplace},
    {"mod:reload", kDiscard},
    {"mod:remove", nullptr},
    {"mod:variants:overwrite", kReplace},
    {"mus:*", nullptr},
    {"mus:bus_remove:*", nullptr},
    {"mus:layer_remove:*", nullptr},
    {"mus:overwrite", kReplace},
    {"mus:reload", kDiscard},
    {"mus:remove_drum_pattern", nullptr},
    {"mus:remove_lane", nullptr},
    {"mus:remove_pattern", nullptr},
    {"mus:sec_remove:*", nullptr},
    {"mus:send:*", nullptr},  // a bus's send level
    {"mus:track_remove:*", nullptr},
    {"perf:*", nullptr},
    {"play:*", nullptr},
    {"postfx:*", nullptr},
    {"postfx:custom:remove:*", nullptr},
    {"pt:*", nullptr},
    {"pt:*:remove", nullptr},
    {"pt:part_remove", nullptr},
    {"pt:reload", nullptr},  // the panel keeps what was there to undo
    {"review:*", nullptr},
    {"review:confirm", kReplace},
    {"review:confirm-moves", kReplace},
    {"sb:*", nullptr},
    {"sb:delete", nullptr},
    {"scenepaint:*", nullptr},
    // The Settings window: going from page to page and searching is anybody's; what a page changes has its own prefix
    // (platform:, gfx:, trust:, setup:), and the person's own preferences are written outside the project.
    {"set:*", nullptr},
    {"set:page:**", nullptr},
    {"set:user:*", nullptr, kAnywhere},
    {"editor/dock/panel/settings/area/settings/split/main/results/**", nullptr},  // a row found: it only goes there
    {"settings:names", nullptr, kAnywhere},
    {"sheet:*", nullptr},
    {"snd:*", nullptr},
    {"snd:*:remove", nullptr},
    {"snd:family", kReplace},
    {"snd:overwrite", kReplace},
    {"snd:reload", kDiscard},
    {"spl:*", nullptr},
    {"spl:delete", nullptr},
    {"sset:*", nullptr},
    // Settings > Editor extensions. Turning one off or on writes the person's settings; choosing between two writes
    // factoria.json, which the press itself checks.
    {"xfiles:**", nullptr},
    {"xfiles:open:**", kProgram},
    {"xfiles:off:**", nullptr, kAnywhere},
    {"xfiles:on:**", nullptr, kAnywhere},
    {"action-use:*", nullptr},
    {"switch:*", nullptr},
    {"switch:discard", kDiscard},
    {"switch:save-setup", kAiSetup},
    {"tbl:*", nullptr},
    {"tbl:force**", kReplace},  // writes over what changed on disk, as gr:force does
    {"tbl:csv:export", "it writes over the file named: use the table's export command"},
    {"tbl:remove", nullptr},
    {"tbl:removecol:confirm", kDelete},
    {"ter:*", nullptr},
    {"textmenu:*", nullptr},
    {"textmenu:Paste", "the clipboard is the person's"},
    {"tm:*", nullptr},
    {"timebar:*", nullptr},
    {"timebar:keep-past", nullptr, kAnywhere},  // the preference menu:play-keep-past writes
    {"timebar:forget**", kDelete},
    {"timebar:menu-forget**", kDelete},
    {"tl:*", nullptr},
    {"tl:ctx:remove", nullptr},
    {"tl:delete", nullptr},
    {"tod:*", nullptr},
    {"toolbar:*", nullptr},
    {"tree:**", nullptr},
    {"vec:*", nullptr},
    {"vec:node:delete", nullptr},
    {"vec:reload", kDiscard},
    {"vec:new:replace", kReplace},
    {"veh:*", nullptr},
    {"veh:discard**", kDiscard},
    {"vox:*", nullptr},
    {"vox:reload", nullptr},
    {"vox:remove-frame", nullptr},
    {"vox:remove-layer", nullptr},
    {"wall:*", nullptr},
    {"welcome:*", nullptr},  // the ways back from what is alone over the start screen
    {"wm:*", nullptr},
    {"wm:confirm:yes", kReplace},
    {"wm:create:replace", kReplace},
    {"wm:new:replace", nullptr},  // only the box: with it ticked the button is wm:create:replace
};

constexpr const char* kUnclassified =
    "nobody has classified this control for agents (tools/editor/src/agent_ui_person.cpp lists what they may use)";

// A safe rule with a '*' does not reach a name that says one of these there: such a control is named in full.
constexpr std::array<std::string_view, 24> kDanger = {
    "delete",   "remove",  "overwrite", "replace",  "confirm", "publish", "upload",     "discard",
    "consent",  "approve", "trust",     "password", "install", "forget",  "revert",     "send",
    "keystore", "secret",  "token",     "purchase", "buy",     "signin",  "regenerate", "reload"};

bool says_danger(std::string_view part) {
    std::size_t from = 0;
    while (from <= part.size()) {
        const std::size_t end = std::min(part.find_first_of(":-_.", from), part.size());
        const std::string_view word = part.substr(from, end - from);
        if (word == "sign" ||
            std::any_of(kDanger.begin(), kDanger.end(), [&](std::string_view d) { return word.starts_with(d); }))
            return true;
        from = end + 1;
    }
    return false;
}

bool way_out(std::string_view name) {
    return name.ends_with(":cancel") || name.ends_with("-cancel") || name.ends_with(":close");
}

}  // namespace

std::vector<std::string_view> agent_person_patterns() {
    std::vector<std::string_view> out;
    for (const Rule& rule : kRules)
        if (rule.person) out.push_back(rule.pattern);
    return out;
}

AgentAccess agent_access(std::string_view name) {
    const Rule* best = nullptr;
    std::size_t literal = 0;
    std::string_view rest;  // what a single '*' stands for
    bool wildcard = false, data = false;
    for (const Rule& rule : kRules) {
        const std::size_t star = rule.pattern.find('*');
        if (star == std::string_view::npos) {
            if (name != rule.pattern) continue;
            return {true, rule.person, rule.need};
        }
        const bool anything = rule.pattern.substr(star) == "**";
        const std::string_view head = rule.pattern.substr(0, star);
        const std::string_view tail = anything ? std::string_view() : rule.pattern.substr(star + 1);
        if (name.size() < head.size() + tail.size() || !name.starts_with(head) || !name.ends_with(tail)) continue;
        if (best && head.size() + tail.size() <= literal) continue;
        best = &rule;
        literal = head.size() + tail.size();
        rest = name.substr(head.size(), name.size() - head.size() - tail.size());
        wildcard = true;
        data = anything;
    }
    if (!best) return {false, kUnclassified, Capability::Read};
    if (wildcard && !data) {
        if (way_out(name)) return {true, nullptr, Capability::Read};  // closing a question is anybody's
        if (!best->person && says_danger(rest)) return {false, kUnclassified, Capability::Read};
    }
    return {true, best->person, best->need};
}

AgentAccess agent_node_access(std::string_view id, std::string_view alias, bool pressable, bool danger) {
    if (danger) return {true, "it destroys something", Capability::Read};
    // A row of the bottom field's list: what it does is in its key.
    constexpr std::string_view kResults = "/ask.results/";
    if (const std::size_t at = id.find(kResults); at != std::string_view::npos) {
        const std::string_view key = id.substr(at + kResults.size());
        if (key.starts_with("p:") || key.starts_with("o:") || key.starts_with("f:")) return {true, nullptr};
        if (key == "ask") return {true, kMessage};
        return {true, "this row runs a command of the menus: press the menu's own item (\"menu:...\")"};
    }
    const AgentAccess own = agent_access(id);
    const AgentAccess older = alias.empty() ? AgentAccess{false, nullptr} : agent_access(alias);
    // The way out of a question is anybody's, but where a rule says that the answer is the person's.
    const bool kept = (own.classified && own.person) || (older.classified && older.person);
    if (!kept && (id.ends_with("/cancel") || id.ends_with("/close"))) return {true, nullptr};
    if (own.classified || older.classified) {
        AgentAccess out{true, nullptr, Capability::Read};
        if (older.classified) out.person = older.person, out.need = older.need;
        if (own.classified && !out.person) out.person = own.person;
        if (own.classified && out.need == Capability::Read) out.need = own.need;
        return out;
    }
    return {false, pressable ? kUnclassified : nullptr, Capability::Read};
}

}  // namespace fa::editor
