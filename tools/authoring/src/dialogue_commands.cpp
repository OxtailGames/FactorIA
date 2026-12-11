// The commands that check and fix dialogue files (*.dialogue, docs/DIALOGUE.md): dialogue.check, dialogue.fix_ids and
// dialogue.restore (the undo and redo of the writing commands).
//
// dialogue.fix_ids edits the text of the file in place: it appends ` #id:<id>` to the lines of the texts that have no id and
// touches nothing else (comments between statements, blank lines, line ends and spacing stay byte for byte). The result is parsed
// again before anything is written: when it does not hold the same document plus the ids, nothing is written.
#include <algorithm>

#include "authoring_internal.h"
#include "fa/authoring/dialogue_check.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/dialogue.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

std::string files_hint() {
    return "Dialogue files end in .dialogue and live under assets/, e.g. assets/dialogue/elder.dialogue.";
}

// The path argument as a project path of a .dialogue file. `writing`: the caller must be allowed to write it.
std::string need_path(const Json& a, const char* command, bool writing) {
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        throw CommandError("invalid_argument", "Missing 'path'.",
                           "Pass the dialogue file, e.g. \"assets/dialogue/elder.dialogue\". " + files_hint());
    std::string path = a["path"].get<std::string>();
    if (writing) {
        path = resolve_caller_project_path(path, command);
    } else if (!fs::is_absolute(path)) {
        auto norm = fs::normalize_checked(path);
        if (!norm.ok() || norm->empty())
            throw CommandError("invalid_argument", "'" + path + "' is outside the project.",
                               "Use a project-relative path such as assets/dialogue/elder.dialogue.");
        path = *norm;
    }
    if (!ends_with(to_lower(path), kDialogueSuffix))
        throw CommandError("invalid_argument", "'" + path + "' is not a dialogue file name.", files_hint());
    return path;
}

Json issue_json(const DialogueProjectIssue& i) {
    Json j = Json::object({{"file", i.file}, {"line", i.line}, {"column", i.column}, {"code", i.code},
                           {"message", i.message}, {"hint", i.hint}});
    return j;
}

Json undo_of(const std::string& path, const Json& before) {
    return Json::object({{"command", "dialogue.restore"}, {"args", Json::object({{"path", path}, {"text", before}})}});
}

}  // namespace

void register_dialogue_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;

    I.commands.add(
        {"dialogue.check", "Read dialogue files and list every problem, with file, line, column, code, message and fix.",
         "Checks one `.dialogue` file (`path`) or, without `path`, every `.dialogue` under assets/. Per file: everything "
         "parse_dialogue and check_dialogue find (bad indents, a `->` to a node that is not there, an undeclared variable, "
         "an unknown speaker, a duplicate id, an unreachable node, a dead end, a text without an id...: docs/DIALOGUE.md, "
         "\"Checks\"). For the project: two files with the same name (ignoring case) are an error (`stem-collision`); and, "
         "as warnings, a line id that a language of `localization.languages` lacks in its table "
         "(`missing-translation`), a key `dialogue.<stem>.<id>` of a table whose line does not exist "
         "(`unused-translation`) and a recording `assets/voice/<language>/<stem>/<id>.ogg` of a line that does not exist "
         "(`orphan-voice`); only ids written in the file count, never the provisional ones. With a `path` the "
         "translation and voice checks cover that file only. Per kind and table at most 100 are listed, then one issue "
         "says how many were left out. Result: {ok, files: [paths read], errors: [{file, line, column, code, message, "
         "hint}], warnings: [...]}; `ok` is true when there are no errors. Read-only. Example: dialogue.check "
         "{\"path\":\"assets/dialogue/elder.dialogue\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "path":{"type":"string","x-fa-path":"read","description":"Project path of one dialogue, e.g. \"assets/dialogue/elder.dialogue\". Without it every .dialogue under assets/ is checked."}}})"),
         true, "assets"},
        [](const Json& a) {
            std::vector<std::string> only;
            if (a.contains("path") && !a["path"].is_null()) {
                const std::string path = need_path(a, "dialogue.check", false);
                if (!fs::exists(path))
                    throw CommandError("not_found",
                                       "Dialogue file '" + path + "' does not exist. " +
                                           did_you_mean(path, list_dialogue_files()),
                                       files_hint());
                only.push_back(path);
            }
            const DialogueProjectCheck r = check_dialogue_project(only);
            Json errors = Json::array(), warnings = Json::array();
            for (const DialogueProjectIssue& i : r.issues) (i.error ? errors : warnings).push_back(issue_json(i));
            Json files = Json::array();
            for (const std::string& f : r.files) files.push_back(f);
            return Json::object(
                {{"ok", errors.empty()}, {"files", files}, {"errors", errors}, {"warnings", warnings}});
        });

    I.commands.add(
        {"dialogue.fix_ids", "Write the line ids that a dialogue file does not have yet (`#id:...`).",
         "Gives every spoken line and choice text without a written id its stable id (docs/DIALOGUE.md, \"Line ids\": a hash "
         "of the file name, node, speaker and text) by appending ` #id:<id>` to its line. Nothing else in the file changes: "
         "comments, blank lines, order and line ends stay as they are, and ids already written never change, even when "
         "their text was edited. Run it again and nothing happens. A file with errors is refused (dialogue.check lists "
         "them) and nothing is written. Result: {path, assigned, ids: [{line, id, text}], undo}; `undo` is "
         "{command, args} for dialogue.restore that puts the file back (null when nothing was assigned). Example: "
         "dialogue.fix_ids {\"path\":\"assets/dialogue/elder.dialogue\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The dialogue file (.dialogue), inside the project (absolute paths need writeAnywhere)."}}})"),
         false, "assets"},
        [](const Json& a) {
            const std::string path = need_path(a, "dialogue.fix_ids", true);
            if (!fs::exists(path))
                throw CommandError("not_found",
                                   "Dialogue file '" + path + "' does not exist. " +
                                       did_you_mean(path, list_dialogue_files()),
                                   files_hint());
            auto text = fs::read_text(path);
            if (!text.ok()) throw CommandError("failed", path + ": " + text.error().message, text.error().hint);
            DialogueParse parse = parse_dialogue(*text, path);
            std::vector<DialogueIssue> problems = parse.issues;
            for (DialogueIssue& i : check_dialogue(parse.doc)) problems.push_back(std::move(i));
            Json errors = Json::array();
            for (const DialogueIssue& i : problems)
                if (i.severity == DialogueSeverity::Error)
                    errors.push_back(issue_json(DialogueProjectIssue{i.file, i.line, i.column, true, i.code, i.message, i.hint}));
            if (!errors.empty())
                throw CommandError("invalid_argument", path + " has errors, so its ids are not assigned.",
                                   "Fix them first (dialogue.check lists every problem), then run dialogue.fix_ids again.",
                                   Json::object({{"errors", errors}}));
            DialogueDoc doc = std::move(parse.doc);
            const std::vector<DialogueTextRef> before = dialogue_texts(doc);
            const int assigned = assign_dialogue_ids(doc);
            const std::vector<DialogueTextRef> after = dialogue_texts(doc);
            if (assigned == 0 || before.size() != after.size())
                return Json::object({{"path", path}, {"assigned", 0}, {"ids", Json::array()}, {"undo", nullptr}});

            // Split the file into lines, keeping each line end, and append the ids.
            std::vector<std::string> lines;
            {
                std::size_t at = 0;
                while (at < text->size()) {
                    std::size_t nl = text->find('\n', at);
                    const std::size_t end = nl == std::string::npos ? text->size() : nl + 1;
                    lines.push_back(text->substr(at, end - at));
                    at = end;
                }
            }
            Json ids = Json::array();
            for (std::size_t i = 0; i < before.size(); ++i) {
                if (before[i].explicitId || before[i].kind == "reason") continue;
                const int ln = before[i].line;
                if (ln < 1 || std::size_t(ln) > lines.size())
                    throw CommandError("failed", path + ": a text is on line " + std::to_string(ln) + ", which is not in the file.",
                                       "Report this: the parser and the file disagree.");
                std::string& l = lines[std::size_t(ln - 1)];
                std::string ending;
                while (!l.empty() && (l.back() == '\n' || l.back() == '\r')) {
                    ending.insert(ending.begin(), l.back());
                    l.pop_back();
                }
                while (!l.empty() && (l.back() == ' ' || l.back() == '\t')) l.pop_back();
                l += " #id:" + after[i].id + ending;
                ids.push_back(Json::object({{"line", ln}, {"id", after[i].id}, {"text", before[i].text}}));
            }
            std::string patched;
            for (const std::string& l : lines) patched += l;

            // The patched text must be the same document with the ids (never write a guess).
            DialogueParse again = parse_dialogue(patched, path);
            const std::vector<DialogueTextRef> check = dialogue_texts(again.doc);
            bool same = again.ok() && check.size() == after.size();
            for (std::size_t i = 0; same && i < check.size(); ++i)
                same = check[i].id == after[i].id && check[i].text == after[i].text && check[i].explicitId == after[i].explicitId;
            if (!same)
                throw CommandError("failed", path + ": the file with the ids does not read back the same, so nothing was written.",
                                   "Report this: a line has a form dialogue.fix_ids cannot patch.");
            if (auto w = fs::write_text(path, patched); !w.ok())
                throw CommandError("failed", path + ": " + w.error().message,
                                   w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
            clear_dialogue_cache();
            return Json::object({{"path", path}, {"assigned", assigned}, {"ids", ids}, {"undo", undo_of(path, *text)}});
        });

    I.commands.add(
        {"dialogue.restore", "Put a dialogue file back to a whole text, or delete it: the undo and redo of the dialogue.* edits.",
         "Every command that writes a dialogue returns `undo` = {command: \"dialogue.restore\", args: {path, text}}; calling "
         "it writes `text` (the whole previous file, at most 2 MiB; it is not checked, the file may have had errors) or, when "
         "`text` is null, deletes the file (the undo of creating one). Its own result carries the `undo` that goes forward "
         "again (redo). Example: dialogue.restore {\"path\":\"assets/dialogue/elder.dialogue\",\"text\":null}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path","text"],"properties":{
               "path":{"type":"string","x-fa-path":"write","description":"The dialogue file (.dialogue), inside the project (absolute paths need writeAnywhere)."},
               "text":{"type":["string","null"],"description":"The whole text to write, or null to delete the file."}}})"),
         false, "assets"},
        [](const Json& a) {
            const std::string path = need_path(a, "dialogue.restore", true);
            if (!a.contains("text"))
                throw CommandError("invalid_argument", "Missing `text`.",
                                   "Pass the text to write, or null to delete the file.");
            Json before = nullptr;
            if (fs::exists(path))
                if (auto t = fs::read_text(path); t.ok()) before = *t;
            if (a["text"].is_null()) {
                if (!fs::exists(path))
                    throw CommandError("not_found", "'" + path + "' does not exist, so there is nothing to delete.",
                                       "Nothing to undo here.");
                std::error_code ec;
                fs::remove_file(fs::resolve(path), ec);
                if (ec)
                    throw CommandError("failed", path + ": " + ec.message(), "Check that the file is not open elsewhere.");
                clear_dialogue_cache();
                return Json::object({{"path", path}, {"deleted", true}, {"undo", undo_of(path, before)}});
            }
            if (!a["text"].is_string())
                throw CommandError("invalid_argument", "`text` must be a string or null.", "Pass the whole file text.");
            const std::string& text = a["text"].get_ref<const std::string&>();
            if (text.size() > std::size_t(kDialogueMaxFileBytes))
                throw CommandError("invalid_argument", "`text` is over the 2 MiB limit of a dialogue file.",
                                   "Split the conversation into several files.");
            if (auto w = fs::write_text(path, text); !w.ok())
                throw CommandError("failed", path + ": " + w.error().message,
                                   w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
            clear_dialogue_cache();
            return Json::object({{"path", path}, {"deleted", false}, {"undo", undo_of(path, before)}});
        });

    declare_command_capabilities(I.commands, {
                                                 {"dialogue.check", capability_sets::reads()},
                                                 {"dialogue.fix_ids", capability_sets::writes_project()},
                                                 {"dialogue.restore", capability_sets::writes_project()},
                                             });
}

}  // namespace fa
