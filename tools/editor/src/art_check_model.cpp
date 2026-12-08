#include "art_check_model.h"

#include <algorithm>

#include "inspector_model.h"

namespace fa::editor {

std::vector<ArtCheckRow> art_check_rows(const Json& checkResult) {
    std::vector<ArtCheckRow> rows;
    if (!checkResult.is_object() || !checkResult.contains("assets") || !checkResult["assets"].is_array() ||
        checkResult["assets"].empty() || !checkResult["assets"][0].is_object() ||
        !checkResult["assets"][0].contains("rules") || !checkResult["assets"][0]["rules"].is_array())
        return rows;
    for (const Json& r : checkResult["assets"][0]["rules"]) {
        if (!r.is_object()) continue;
        ArtCheckRow row;
        row.rule = r.value("rule", std::string());
        row.verdict = r.value("verdict", std::string("ok"));
        row.message = r.value("message", std::string());
        row.hint = r.value("hint", std::string());
        if (r.contains("fix") && r["fix"].is_object()) {
            const Json& fix = r["fix"];
            const std::string command = fix.value("command", std::string());
            if (!command.empty() && fix.contains("args") && fix["args"].is_object()) {
                row.hasFix = true;
                row.fixCommand = command;
                row.fixArgs = fix["args"];
                row.fixLabel = fix.value("label", std::string());
                if (row.fixLabel.empty()) row.fixLabel = command;
            }
        }
        rows.push_back(std::move(row));
    }
    const auto rank = [](const std::string& v) { return v == "fail" ? 0 : v == "warn" ? 1 : 2; };
    std::stable_sort(rows.begin(), rows.end(),
                     [&](const ArtCheckRow& a, const ArtCheckRow& b) { return rank(a.verdict) < rank(b.verdict); });
    return rows;
}

bool art_check_run(ArtCheckUi& s, const ArtCheckCall& call) {
    s.rows.clear();
    s.ok = s.warn = s.fail = 0;
    s.verdict.clear();
    s.ran = false;
    if (s.path.empty()) {
        s.error = "No picture to check: open one from the Image panel or the Project panel.";
        return false;
    }
    const CommandResult r = call("assets.check_art", Json::object({{"path", s.path}}));
    if (!r.ok) {
        s.error = command_error_text(r.error);
        return false;
    }
    s.error.clear();
    s.rows = art_check_rows(r.result);
    for (const ArtCheckRow& row : s.rows) {
        if (row.verdict == "fail")
            ++s.fail;
        else if (row.verdict == "warn")
            ++s.warn;
        else
            ++s.ok;
    }
    s.verdict = s.fail ? "fail" : s.warn ? "warn" : "ok";
    s.ran = true;
    return true;
}

bool art_check_apply_fix(ArtCheckUi& s, std::size_t row, const ArtCheckCall& call) {
    if (row >= s.rows.size() || !s.rows[row].hasFix) {
        s.error = "That rule has no fix to run: its hint says what to change.";
        return false;
    }
    // No whitelist of commands is needed: a row only gets fixCommand and fixArgs from the engine's own rules
    // (assets_check_art.cpp), never from the picture or from anything the user typed.
    const ArtCheckRow fix = s.rows[row];  // a copy: the check below replaces the rows
    const CommandResult r = call(fix.fixCommand, fix.fixArgs);
    if (!r.ok) {
        s.error = fix.fixCommand + ": " + command_error_text(r.error);
        s.note.clear();
        return false;
    }
    const std::string out = r.result.is_object() && r.result.contains("out") && r.result["out"].is_string()
                                ? r.result["out"].get<std::string>()
                                : std::string();
    s.note = "Ran " + fix.fixCommand + ".";
    if (!out.empty() && out != s.path) {
        s.note += " It wrote " + out + " and left " + s.path + " as it was; this check is about " + out + ".";
        s.path = out;
    }
    return art_check_run(s, call);
}

}  // namespace fa::editor
