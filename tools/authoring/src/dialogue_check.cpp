// The project-wide checks of dialogue files: see fa/authoring/dialogue_check.h.
#include "fa/authoring/dialogue_check.h"

#include <algorithm>
#include <map>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/i18n.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/scene/dialogue.h"

namespace fa {

int DialogueProjectCheck::errorCount() const {
    return int(std::count_if(issues.begin(), issues.end(), [](const DialogueProjectIssue& i) { return i.error; }));
}
int DialogueProjectCheck::warningCount() const { return int(issues.size()) - errorCount(); }

namespace {

std::string stem_of(const std::string& path) {
    const std::size_t slash = path.find_last_of('/');
    std::string name = slash == std::string::npos ? path : path.substr(slash + 1);
    if (ends_with(to_lower(name), kDialogueSuffix)) name.resize(name.size() - std::string(kDialogueSuffix).size());
    return name;
}

// Adds issues of one kind up to the cap, then one that says how many more there were.
struct Capped {
    std::vector<DialogueProjectIssue>& out;
    std::string code;
    std::string file;  // for the summary
    int shown = 0, left = 0;
    void add(DialogueProjectIssue i) {
        if (shown < kDialogueProjectIssueCap) {
            ++shown;
            out.push_back(std::move(i));
        } else {
            ++left;
        }
    }
    ~Capped() {
        if (left == 0) return;
        DialogueProjectIssue s;
        s.file = file;
        s.error = false;
        s.code = code;
        s.message = std::to_string(left) + " more " + code + " issues are not listed.";
        s.hint = "Fix the ones above, then check again.";
        out.push_back(std::move(s));
    }
};

DialogueProjectIssue from_parser(const DialogueIssue& i, const std::string& file) {
    DialogueProjectIssue o;
    o.file = i.file.empty() ? file : i.file;
    o.line = i.line;
    o.column = i.column;
    o.error = i.severity == DialogueSeverity::Error;
    o.code = i.code;
    o.message = i.message;
    o.hint = i.hint;
    return o;
}

struct Parsed {
    std::string file;
    std::string stem;
    bool read = false;
    DialogueDoc doc;
    std::vector<DialogueTextRef> refs;
    std::set<std::string> ids;     // every id of the file, provisional ones too
    std::set<std::string> idKeys;  // the same ids as the file system compares them (dialogue_file_key), for voice files
};

}  // namespace

std::vector<std::string> list_dialogue_files() {
    std::vector<std::string> out;
    for (const std::string& f : fs::list("assets", true))
        if (ends_with(to_lower(f), kDialogueSuffix)) out.push_back(f);
    std::sort(out.begin(), out.end());
    return out;
}

DialogueProjectCheck check_dialogue_project(const std::vector<std::string>& only) {
    DialogueProjectCheck result;
    const std::vector<std::string> all = list_dialogue_files();
    const bool everything = only.empty();
    std::vector<std::string> files = everything ? all : only;
    std::sort(files.begin(), files.end());
    files.erase(std::unique(files.begin(), files.end()), files.end());
    result.files = files;

    // Parse and check each file.
    std::vector<Parsed> parsed;
    for (const std::string& file : files) {
        Parsed p;
        p.file = file;
        p.stem = stem_of(file);
        auto text = fs::read_text(file);
        if (!text.ok()) {
            DialogueProjectIssue i;
            i.file = file;
            i.code = "unreadable";
            i.message = "The dialogue cannot be read: " + text.error().message;
            i.hint = text.error().hint.empty() ? "Check the file's permissions." : text.error().hint;
            result.issues.push_back(std::move(i));
            continue;
        }
        DialogueParse parse = parse_dialogue(*text, file);
        for (const DialogueIssue& i : parse.issues) result.issues.push_back(from_parser(i, file));
        for (const DialogueIssue& i : check_dialogue(parse.doc)) result.issues.push_back(from_parser(i, file));
        p.doc = std::move(parse.doc);
        if (p.doc.stem.empty()) p.doc.stem = p.stem;
        p.refs = dialogue_texts(p.doc);
        for (const DialogueTextRef& r : p.refs) {
            p.ids.insert(r.id);
            p.idKeys.insert(dialogue_file_key(r.id));
        }
        p.read = true;
        parsed.push_back(std::move(p));
    }

    // Two files with one stem share their localization keys and voice paths; Windows and macOS see "Elder" and "elder" as one.
    {
        std::map<std::string, std::vector<std::string>> byStem;
        for (const std::string& f : all) byStem[to_lower(stem_of(f))].push_back(f);
        for (const std::string& file : files) {
            const auto& same = byStem[to_lower(stem_of(file))];
            if (same.size() < 2) continue;
            std::string others;
            for (const std::string& o : same)
                if (o != file) others += (others.empty() ? "" : ", ") + o;
            DialogueProjectIssue i;
            i.file = file;
            i.line = 1;
            i.column = 1;
            i.code = "stem-collision";
            i.message = "The dialogue shares its file name `" + stem_of(file) + "` with " + others +
                        ", so their line keys and voice files would be the same.";
            i.hint = "Rename one of the files so every dialogue has its own name (the comparison ignores case).";
            result.issues.push_back(std::move(i));
        }
    }

    std::set<std::string> allStems;
    for (const std::string& f : all) allStems.insert(stem_of(f));
    std::map<std::string, const Parsed*> byStem;
    for (const Parsed& p : parsed) byStem[p.stem] = &p;
    // The voice folders are found by the file system, which ignores case on Windows and macOS: compare with its rule.
    std::set<std::string> allStemKeys;
    for (const std::string& f : all) allStemKeys.insert(dialogue_file_key(stem_of(f)));
    std::map<std::string, const Parsed*> byStemKey;
    for (const Parsed& p : parsed) byStemKey[dialogue_file_key(p.stem)] = &p;

    // Localization: the keys dialogue.<stem>.<id> of the explicit ids against each table.
    // A project without dialogues has no keys to compare: its tables are not even read.
    LocalizationSettings settings;
    if (!all.empty() || !files.empty())
        if (auto pj = fs::read_text("factoria.json"); pj.ok()) {
            auto j = parse_json(*pj, "factoria.json");
            if (j.ok() && j->is_object() && j->contains("localization")) {
                LocalizationParse lp = parse_localization((*j)["localization"]);
                if (lp.ok()) settings = lp.settings;
            }
        }
    if (settings.enabled()) {
        for (const std::string& language : settings.languages) {
            const std::string tableFile = "locales/" + language + ".json";
            auto text = fs::read_text(tableFile);
            if (!text.ok()) continue;  // project.validate reports a missing or broken table
            auto json = parse_json(*text, tableFile);
            if (!json.ok()) continue;
            auto table = parse_string_table(*json, language, tableFile);
            if (!table.ok()) continue;
            const bool isDefault = language == settings.defaultLanguage;
            if (!isDefault) {
                Capped missing{result.issues, "missing-translation", tableFile};
                for (const Parsed& p : parsed)
                    for (const DialogueTextRef& r : p.refs) {
                        if (!r.explicitId || table->entries.count(r.key)) continue;
                        DialogueProjectIssue i;
                        i.file = p.file;
                        i.line = r.line;
                        i.column = r.column;
                        i.error = false;
                        i.code = "missing-translation";
                        i.message = "The " + r.kind + " with id `" + r.id + "` has no translation in " + tableFile +
                                    " (key " + r.key + "), so players of " + language + " see the original text.";
                        i.hint = "Add \"" + r.key + "\" to " + tableFile +
                                 ", or translate the dialogue with the translation tools.";
                        missing.add(std::move(i));
                    }
            }
            Capped unused{result.issues, "unused-translation", tableFile};
            std::set<std::string> unknownStems;
            for (const auto& [key, entry] : table->entries) {
                if (!starts_with(key, "dialogue.")) continue;
                const std::size_t dot = key.find('.', 9);
                if (dot == std::string::npos || dot + 1 >= key.size()) continue;
                const std::string stem = key.substr(9, dot - 9);
                const std::string id = key.substr(dot + 1);
                const auto it = byStem.find(stem);
                DialogueProjectIssue i;
                i.file = tableFile;
                i.error = false;
                i.code = "unused-translation";
                if (it != byStem.end()) {
                    if (it->second->ids.count(id)) continue;
                    i.message = "The key " + key + " has no line: " + it->second->file + " has no text with the id `" +
                                id + "`.";
                    i.hint = "Delete the key, or fix the id if the line was renamed by hand.";
                } else if (everything && !allStems.count(stem)) {
                    if (!unknownStems.insert(stem).second) continue;
                    i.message = "The keys of dialogue." + stem + " have no dialogue file called `" + stem + "`.";
                    i.hint = "Delete them, or restore the dialogue (a renamed file takes its keys with a rename of the "
                             "stem).";
                } else {
                    continue;
                }
                unused.add(std::move(i));
            }
        }
    }

    // Voice: assets/voice/<language>/<stem>/<id>.<ext> of a line that does not exist.
    {
        Capped orphan{result.issues, "orphan-voice", "assets/voice"};
        for (const std::string& f : fs::list("assets/voice", true)) {
            std::vector<std::string> parts = split(f, '/');
            if (parts.size() != 5) continue;
            const std::string lower = to_lower(parts[4]);
            std::string id;
            for (const char* ext : {".ogg", ".wav", ".mp3", ".qoa"})
                if (ends_with(lower, ext)) id = parts[4].substr(0, parts[4].size() - std::string(ext).size());
            if (id.empty()) continue;
            const auto it = byStemKey.find(dialogue_file_key(parts[3]));
            DialogueProjectIssue i;
            i.file = f;
            i.error = false;
            i.code = "orphan-voice";
            if (it != byStemKey.end()) {
                if (it->second->idKeys.count(dialogue_file_key(id))) continue;
                i.message = "The recording is for the id `" + id + "`, but " + it->second->file + " has no such line.";
                i.hint = "Rename the recording to the id of its line, or delete it.";
            } else if (everything && !allStemKeys.count(dialogue_file_key(parts[3]))) {
                i.message = "The recording is in the folder of the dialogue `" + parts[3] + "`, which does not exist.";
                i.hint = "Move the folder to the stem of its dialogue file, or delete it.";
            } else {
                continue;
            }
            orphan.add(std::move(i));
        }
    }
    return result;
}

}  // namespace fa
