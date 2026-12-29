#include "ai_memory_model.h"
#include "editor_strings.h"

#include <algorithm>
#include <cctype>
#include <chrono>
#include <cstdio>
#include <fstream>
#include <functional>

#include "fa/core/fs.h"
#include "fa/platform/app.h"
#include "fa/toolui/text.h"

namespace fa::editor {

using toolui::operator""_k;
namespace {

std::string lower(std::string_view s) {
    std::string out(s);
    for (char& c : out) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return out;
}

std::string json_text(const Json& j, const char* key) {
    if (!j.is_object() || !j.contains(key) || !j[key].is_string()) return {};
    return j[key].get<std::string>();
}

// The command's message and hint on one line: the engine's words, shown as they are.
toolui::Text error_text(const CommandResult& r) {
    const std::string message = r.error.is_object() ? json_text(r.error, "message") : std::string();
    const std::string hint = r.error.is_object() ? json_text(r.error, "hint") : std::string();
    return two_sentences(message.empty() ? toolui::Text("editor.ai_memory_model.say.theCommandFailed"_k)
                                         : toolui::literal_text(message),
                         toolui::literal_text(hint));
}

long long days_from_civil(long long y, unsigned m, unsigned d) {
    y -= m <= 2;
    const long long era = (y >= 0 ? y : y - 399) / 400;
    const unsigned yoe = static_cast<unsigned>(y - era * 400);
    const unsigned doy = (153 * (m + (m > 2 ? -3 : 9)) + 2) / 5 + d - 1;
    const unsigned doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    return era * 146097 + static_cast<long long>(doe) - 719468;
}

}  // namespace

const std::vector<std::string>& memory_kinds_in_order() {
    static const std::vector<std::string> kinds = {ai::kMemoryKindFact, ai::kMemoryKindDecision,
                                                   ai::kMemoryKindPreference};
    return kinds;
}

toolui::Text memory_kind_title(std::string_view kind) {
    if (kind == ai::kMemoryKindFact) return toolui::Text("editor.ai_memory_model.say.facts"_k);
    if (kind == ai::kMemoryKindDecision) return toolui::Text("editor.ai_memory_model.say.decisions"_k);
    if (kind == ai::kMemoryKindPreference) return toolui::Text("editor.ai_memory_model.say.preferences"_k);
    return toolui::literal_text(std::string(kind));
}

std::string memory_source_label(std::string_view source) { return std::string(source); }

std::vector<MemoryGroup> memory_groups(const std::vector<ai::MemoryEntry>& entries, std::string_view query) {
    const std::string q = lower(query);
    std::vector<MemoryGroup> out;
    for (const std::string& kind : memory_kinds_in_order()) {
        MemoryGroup g;
        g.kind = kind;
        g.title = memory_kind_title(kind);
        for (const ai::MemoryEntry& e : entries) {
            if (e.kind != kind) continue;
            if (!q.empty() && lower(e.text).find(q) == std::string::npos && lower(e.id).find(q) == std::string::npos)
                continue;
            g.entries.push_back(e);
        }
        if (!g.entries.empty()) out.push_back(std::move(g));
    }
    return out;
}

long long memory_epoch_seconds(std::string_view iso) {
    // "YYYY-MM-DDTHH:MM:SSZ"
    if (iso.size() != 20 || iso[4] != '-' || iso[7] != '-' || iso[10] != 'T' || iso[13] != ':' || iso[16] != ':' ||
        iso[19] != 'Z')
        return -1;
    auto num = [&](std::size_t at, std::size_t n) -> int {
        int v = 0;
        for (std::size_t i = 0; i < n; ++i) {
            const char c = iso[at + i];
            if (c < '0' || c > '9') return -1;
            v = v * 10 + (c - '0');
        }
        return v;
    };
    const int y = num(0, 4), mo = num(5, 2), d = num(8, 2), h = num(11, 2), mi = num(14, 2), s = num(17, 2);
    if (y < 0 || mo < 1 || mo > 12 || d < 1 || d > 31 || h < 0 || h > 23 || mi < 0 || mi > 59 || s < 0 || s > 60)
        return -1;
    return days_from_civil(y, static_cast<unsigned>(mo), static_cast<unsigned>(d)) * 86400 + h * 3600 + mi * 60 + s;
}

toolui::Text memory_age_label(std::string_view iso, long long nowEpoch) {
    const long long t = memory_epoch_seconds(iso);
    if (t < 0) return toolui::literal_text(std::string(iso));
    const long long age = nowEpoch - t;
    if (age < 60)
        return toolui::Text(
            "editor.ai_memory_model.say.justNow"_k);  // also a time a little in the future (clocks differ)
    if (age < 3600) return toolui::Text("editor.ai_memory_model.say.minAgo"_k, Json{{"age", age / 60}});
    if (age < 86400) return toolui::Text("editor.ai_memory_model.say.hAgo"_k, Json{{"age", age / 3600}});
    if (age < 30LL * 86400) {
        return toolui::Text("editor.ai_memory_model.say.daysAgo"_k, Json{{"count", age / 86400}});
    }
    return toolui::literal_text(std::string(iso.substr(0, 10)));
}

bool memory_has_private(std::string_view text) {
    bool removed = false;
    (void)ai::strip_private(text, &removed);
    return removed;
}

toolui::Text memory_text_problem(std::string_view text) {
    std::string kept = ai::strip_private(text);
    const auto first = kept.find_first_not_of(" \t\r\n");
    if (first == std::string::npos) return toolui::Text("editor.ai_memory_model.say.nothingToStoreTheTextIs"_k);
    const auto last = kept.find_last_not_of(" \t\r\n");
    const std::size_t bytes = last - first + 1;
    if (bytes > ai::kMemoryMaxTextBytes)
        return toolui::Text("editor.ai_memory_model.say.tooLongBytesAtMostOne"_k,
                            Json{{"bytes", bytes}, {"kMemoryMaxTextBytes", ai::kMemoryMaxTextBytes}});
    return {};
}

std::vector<toolui::Text> memory_tidy_lines(const Json& result) {
    std::vector<toolui::Text> lines;
    auto list = [&](const char* key) -> const Json* {
        return result.is_object() && result.contains(key) && result[key].is_array() ? &result[key] : nullptr;
    };
    if (const Json* merged = list("merged"))
        for (const Json& m : *merged) {
            std::string removed;
            if (m.is_object() && m.contains("removed") && m["removed"].is_array())
                for (const Json& r : m["removed"])
                    if (r.is_string()) removed += (removed.empty() ? "" : ", ") + r.get<std::string>();
            lines.push_back(toolui::Text(
                "editor.ai_memory_model.say.mergeInto"_k,
                Json{{"removed", removed}, {"kept", json_text(m, "kept")}, {"reason", json_text(m, "reason")}}));
        }
    if (const Json* dropped = list("dropped"))
        for (const Json& d : *dropped)
            lines.push_back(toolui::Text(
                "editor.ai_memory_model.say.dropLine"_k,
                Json{{"id", json_text(d, "id")}, {"kind", json_text(d, "kind")}, {"reason", json_text(d, "reason")}}));
    if (const Json* linked = list("linked"))
        for (const Json& l : *linked)
            lines.push_back(toolui::Text(
                "editor.ai_memory_model.say.linkLine"_k,
                Json{{"a", json_text(l, "a")}, {"b", json_text(l, "b")}, {"reason", json_text(l, "reason")}}));
    if (const Json* ignored = list("ignored"))
        for (const Json& i : *ignored)
            lines.push_back(toolui::Text("editor.ai_memory_model.say.ignoredLine"_k,
                                         Json{{"what", json_text(i, "what")}, {"why", json_text(i, "why")}}));
    if (const Json* notes = list("notes"))
        for (const Json& n : *notes)
            if (n.is_string())
                lines.push_back(
                    toolui::Text("editor.ai_memory_model.say.noteLine"_k, Json{{"note", n.get<std::string>()}}));
    return lines;
}

AiMemoryModel::AiMemoryModel(std::string projectDir, ai::AiCommandOptions options)
    : projectDir_(std::move(projectDir)) {
    options.cancel = &cancel_;
    options.projectDir = [dir = projectDir_] { return dir; };
    ai::register_ai_commands(registry_, options);
}

AiMemoryModel::~AiMemoryModel() {
    cancel_ = true;
    if (tidyThread_.joinable()) tidyThread_.join();
}

CommandResult AiMemoryModel::call(const std::string& name, const Json& args) { return registry_.call(name, args); }

bool AiMemoryModel::fail(const CommandResult& r, const toolui::Text& what) {
    error_ = toolui::Text("editor.ai_memory_model.say.whatWhy"_k, Json{{"what", what}, {"why", error_text(r)}});
    notice_ = {};
    // A change to a broken file moves it aside and reports it; the window reads again to show the new, empty memory.
    if (unreadable()) refresh();
    return false;
}

MemoryStamp AiMemoryModel::stamp_of_file(const std::string& projectDir, bool withHash) {
    MemoryStamp st;
    std::error_code ec;
    const std::filesystem::path p = fs::path_from_utf8(projectDir) / ai::kMemoryFile;
    st.exists = std::filesystem::exists(p, ec);
    if (st.exists) {
        st.size = std::filesystem::file_size(p, ec);
        st.time = std::filesystem::last_write_time(p, ec);
        if (withHash) {
            std::ifstream in(p, std::ios::binary);
            st.hash = std::hash<std::string>{}(std::string(std::istreambuf_iterator<char>(in), {}));
        }
    }
    return st;
}

// Size and time first (cheap, every frame of the window). A file written in the last two seconds may have been rewritten
// again at the same size within one step of the file clock (~15 ms on Windows, a run count going 1 -> 2), so its bytes are
// compared too while it is that recent.
bool AiMemoryModel::changed_on_disk() const {
    const MemoryStamp now = stamp_of_file(projectDir_, false);
    if (!(now == stamp_)) return true;
    if (!now.exists) return false;
    const auto age = std::filesystem::file_time_type::clock::now() - now.time;
    if (age > std::chrono::seconds(2)) return false;
    return stamp_of_file(projectDir_, true).hash != stamp_.hash;
}

void AiMemoryModel::drop_preview() {
    if (report_ && report_->dryRun) report_.reset();
    previewStale_ = false;
}

void AiMemoryModel::record_after(MemoryUndoStep& step) const {
    if (const ai::MemoryEntry* e = find(step.id)) {
        step.after = *e;
        step.hasAfter = true;
    }
}

AiMemoryModel::Read AiMemoryModel::read_memory(const std::string& projectDir) {
    Read read;
    read.stamp = stamp_of_file(projectDir, true);
    const auto failed = [](const Error& e) {
        return toolui::Text("editor.ai_memory_model.say.cannotReadTheProjectMemory"_k,
                            Json{{"why", e.message}, {"hint", (e.hint.empty() ? std::string() : " " + e.hint)}});
    };
    auto entries = ai::memory_list(projectDir);
    if (!entries) {
        read.error = failed(entries.error());
        return read;
    }
    read.entries = std::move(*entries);
    if (auto removed = ai::memory_deleted(projectDir)) read.removed = std::move(*removed);
    return read;
}

void AiMemoryModel::take(Read read) {
    ++revision_;
    stamp_ = read.stamp;
    entries_ = std::move(read.entries);
    removed_ = std::move(read.removed);
    readError_ = std::move(read.error);
    if (!readError_.empty()) return;
    // A preview is out of date when the entries changed, not when the file did: every finished chat run counts itself in the file
    // (runsSinceConsolidation) without touching an entry.
    if (report_ && report_->ok && report_->dryRun && report_->entriesHash != entries_hash()) previewStale_ = true;
    // The undo steps name entries that may be gone after an outside change: a step that cannot work says why when it is used.
}

void AiMemoryModel::refresh() {
    read_.cancel();  // an answer still on its way is older than this one
    take(read_memory(projectDir_));
}

void AiMemoryModel::refresh_aside() {
    if (read_.valid()) return;
    read_.start("ai memory", [dir = projectDir_](const std::atomic<bool>&) { return read_memory(dir); });
}

bool AiMemoryModel::poll_read() {
    if (!read_.ready()) return false;
    take(read_.take());
    return true;
}

void AiMemoryModel::wait_read() {
    while (read_.running()) std::this_thread::sleep_for(std::chrono::milliseconds(1));
    (void)poll_read();
}

std::size_t AiMemoryModel::entries_hash() const {
    std::string text;
    for (const ai::MemoryEntry& e : entries_) {
        text += e.id + '\x1f' + e.kind + '\x1f' + e.text + '\x1f' + e.source + '\x1f';
        for (const std::string& l : e.links) text += l + ',';
        text += '\x1e';
    }
    return std::hash<std::string>{}(text);
}

const ai::MemoryEntry* AiMemoryModel::find(std::string_view id) const {
    for (const ai::MemoryEntry& e : entries_)
        if (e.id == id) return &e;
    return nullptr;
}

std::size_t AiMemoryModel::linked_from(std::string_view id) const {
    std::size_t n = 0;
    for (const ai::MemoryEntry& e : entries_)
        if (std::find(e.links.begin(), e.links.end(), id) != e.links.end()) ++n;
    return n;
}

bool AiMemoryModel::add(std::string_view kind, std::string_view text) {
    if (tidyRunning_) {
        error_ = toolui::Text("editor.ai_memory_model.say.tidyIsRunningWaitForIt"_k);
        return false;
    }
    if (const toolui::Text problem = memory_text_problem(text); !problem.empty()) {
        error_ = problem;
        return false;
    }
    CommandResult r = call(
        "ai.memory_set",
        Json::object({{"kind", std::string(kind)}, {"text", std::string(text)}, {"source", ai::kMemorySourceUser}}));
    if (!r.ok) return fail(r, toolui::Text("editor.ai_memory_model.say.cannotAddTheEntry"_k));
    const std::string id = json_text(r.result, "id");
    error_ = {};
    notice_ = r.result.value("privateRemoved", false)
                  ? toolui::Text("editor.ai_memory_model.say.addedWithoutThePrivateText"_k, Json{{"id", id}})
                  : toolui::Text("editor.ai_memory_model.say.added"_k, Json{{"id", id}});
    drop_preview();
    refresh();
    if (!id.empty()) {
        MemoryUndoStep s;
        s.op = MemoryUndoStep::Op::Add;
        s.id = id;
        s.label = toolui::Text("editor.ai_memory_model.say.adding"_k, Json{{"id", id}});
        record_after(s);
        undo_.push_back(std::move(s));
    }
    return true;
}

bool AiMemoryModel::edit(std::string_view id, std::string_view kind, std::string_view text) {
    if (tidyRunning_) {
        error_ = toolui::Text("editor.ai_memory_model.say.tidyIsRunningWaitForIt"_k);
        return false;
    }
    const ai::MemoryEntry* old = find(id);
    if (!old) {
        error_ = toolui::Text("editor.ai_memory_model.say.thereIsNoEntryAnyMore"_k, Json{{"id", std::string(id)}});
        return false;
    }
    if (const toolui::Text problem = memory_text_problem(text); !problem.empty()) {
        error_ = problem;
        return false;
    }
    const ai::MemoryEntry before = *old;
    // The person wrote this text now: the entry becomes theirs (the consolidation never rewrites a user's text).
    CommandResult r = call("ai.memory_set", Json::object({{"id", std::string(id)},
                                                          {"kind", std::string(kind)},
                                                          {"text", std::string(text)},
                                                          {"source", ai::kMemorySourceUser}}));
    if (!r.ok) return fail(r, toolui::Text("editor.ai_memory_model.say.cannotSave"_k, Json{{"id", std::string(id)}}));
    error_ = {};
    notice_ =
        r.result.value("privateRemoved", false)
            ? toolui::Text("editor.ai_memory_model.say.savedWithoutThePrivateText"_k, Json{{"id", std::string(id)}})
            : toolui::Text("editor.ai_memory_model.say.saved"_k, Json{{"id", std::string(id)}});
    MemoryUndoStep s;
    s.op = MemoryUndoStep::Op::Edit;
    s.id = before.id;
    s.before = before;
    s.label = toolui::Text("editor.ai_memory_model.say.editOf"_k, Json{{"id", before.id}});
    drop_preview();
    refresh();
    record_after(s);
    undo_.push_back(std::move(s));
    return true;
}

bool AiMemoryModel::remove(std::string_view id) {
    if (tidyRunning_) {
        error_ = toolui::Text("editor.ai_memory_model.say.tidyIsRunningWaitForIt"_k);
        return false;
    }
    const ai::MemoryEntry* old = find(id);
    const ai::MemoryEntry before = old ? *old : ai::MemoryEntry{};
    CommandResult r = call("ai.memory_delete", Json::object({{"id", std::string(id)}}));
    if (!r.ok) return fail(r, toolui::Text("editor.ai_memory_model.say.cannotDelete"_k, Json{{"id", std::string(id)}}));
    error_ = {};
    notice_ =
        toolui::Text("editor.ai_memory_model.say.deletedItIsUnderRecentlyRemoved"_k, Json{{"id", std::string(id)}});
    if (old) {
        MemoryUndoStep s;
        s.op = MemoryUndoStep::Op::Delete;
        s.id = before.id;
        s.before = before;
        s.label = toolui::Text("editor.ai_memory_model.say.deleteOf"_k, Json{{"id", before.id}});
        undo_.push_back(std::move(s));
    }
    drop_preview();
    refresh();
    return true;
}

bool AiMemoryModel::restore(std::string_view id) {
    if (tidyRunning_) {
        error_ = toolui::Text("editor.ai_memory_model.say.tidyIsRunningWaitForIt"_k);
        return false;
    }
    CommandResult r = call("ai.memory_set", Json::object({{"restore", std::string(id)}}));
    if (!r.ok)
        return fail(r, toolui::Text("editor.ai_memory_model.say.cannotRestore"_k, Json{{"id", std::string(id)}}));
    error_ = {};
    notice_ =
        toolui::Text("editor.ai_memory_model.say.restoredItsLinksToOtherEntries"_k, Json{{"id", std::string(id)}});
    drop_preview();
    refresh();
    return true;
}

const toolui::Text& AiMemoryModel::undo_label() const {
    static const toolui::Text none;
    return undo_.empty() ? none : undo_.back().label;
}

bool AiMemoryModel::undo() {
    if (undo_.empty()) return false;
    if (tidyRunning_) {
        error_ = toolui::Text("editor.ai_memory_model.say.tidyIsRunningWaitForIt"_k);
        return false;
    }
    const MemoryUndoStep s = undo_.back();
    // Read the file first: the step is only taken back when the entry is as the step left it. Otherwise the assistant (or another
    // program) changed it since and the old text would overwrite that.
    refresh();
    if (unreadable()) return false;
    if (s.op != MemoryUndoStep::Op::Delete) {
        const ai::MemoryEntry* now = find(s.id);
        std::optional<toolui::TextKey> why;  // the sentence to say
        if (!now)
            why = "editor.ai_memory_model.say.cannotUndoIsGone"_k;
        else if (s.hasAfter && (now->text != s.after.text || now->kind != s.after.kind ||
                                now->lastSeen != s.after.lastSeen || now->links != s.after.links))
            why = "editor.ai_memory_model.say.cannotUndoWasChanged"_k;
        if (why) {
            undo_.pop_back();  // it can never apply again
            error_ = toolui::Text(*why, Json{{"label", s.label}, {"id", s.id}});
            notice_ = {};
            return false;
        }
    } else if (find(s.id)) {
        undo_.pop_back();
        error_ = toolui::Text("editor.ai_memory_model.say.cannotUndoTheIsAlreadyBack"_k,
                              Json{{"label", s.label}, {"id", s.id}});
        notice_ = {};
        return false;
    }
    bool ok = false;
    switch (s.op) {
        case MemoryUndoStep::Op::Edit: {
            // The source goes back too (a `savers` entry can only go back as `ai`: the command signs as user or ai).
            const std::string source =
                s.before.source == ai::kMemorySourceUser ? ai::kMemorySourceUser : ai::kMemorySourceAi;
            CommandResult r = call(
                "ai.memory_set",
                Json::object({{"id", s.id}, {"kind", s.before.kind}, {"text", s.before.text}, {"source", source}}));
            ok = r.ok;
            if (!ok) fail(r, toolui::Text("editor.ai_memory_model.say.cannotUndoThe"_k, Json{{"label", s.label}}));
            break;
        }
        case MemoryUndoStep::Op::Add: {
            CommandResult r = call("ai.memory_delete", Json::object({{"id", s.id}}));
            ok = r.ok;
            if (!ok) fail(r, toolui::Text("editor.ai_memory_model.say.cannotUndoThe"_k, Json{{"label", s.label}}));
            break;
        }
        case MemoryUndoStep::Op::Delete: {
            CommandResult r = call("ai.memory_set", Json::object({{"restore", s.id}}));
            ok = r.ok;
            if (!ok) fail(r, toolui::Text("editor.ai_memory_model.say.cannotUndoThe"_k, Json{{"label", s.label}}));
            break;
        }
    }
    undo_.pop_back();  // a step that cannot be taken is dropped, not retried for ever
    if (ok) {
        error_ = {};
        notice_ = toolui::Text("editor.ai_memory_model.say.undidThe"_k, Json{{"label", s.label}});
        if (s.op == MemoryUndoStep::Op::Delete)
            notice_ = two_sentences(notice_, toolui::Text("editor.ai_memory_model.say.itsLinksDidNotComeBack"_k));
        drop_preview();
    }
    refresh();
    // The step now on top expects the entry as it was left after that step. Our own undo changed it (the same entry's text
    // went back, the links to a deleted entry were stripped), so the step is re-recorded, but only when the entry is what the step
    // recorded apart from that. Anything else is somebody else's change: the step keeps its record and its Undo refuses.
    if (ok && !undo_.empty()) {
        MemoryUndoStep& below = undo_.back();
        const ai::MemoryEntry* now = find(below.id);
        if (now && below.hasAfter) {
            const bool sameId = below.id == s.id;
            const auto without = [&](std::vector<std::string> links) {
                std::erase(links, s.id);
                return links;
            };
            if (now->text == below.after.text && now->kind == below.after.kind &&
                (sameId || now->lastSeen == below.after.lastSeen) && without(now->links) == without(below.after.links))
                record_after(below);
        }
    }
    return ok;
}

bool AiMemoryModel::tidy_available() const { return registry_.has("ai.memory_consolidate"); }

bool AiMemoryModel::start_tidy(bool dryRun, bool useModel) {
    if (!tidy_available() || tidyRunning_) return false;
    if (tidyThread_.joinable()) tidyThread_.join();
    tidyRunning_ = true;
    error_ = {};
    notice_ = {};
    report_.reset();
    previewStale_ = false;
    if (changed_on_disk()) refresh();  // the entries the pass starts from are the ones the preview is compared with
    const std::size_t hashAtStart = entries_hash();
    tidyThread_ = std::thread([this, dryRun, useModel, hashAtStart] {
        const AppWakeOnExit wake("ai memory");
        MemoryTidyReport rep;
        rep.entriesHash = hashAtStart;
        rep.dryRun = dryRun;
        rep.useModel = useModel;
        rep.project = projectDir_;
        CommandResult r =
            registry_.call("ai.memory_consolidate", Json::object({{"dryRun", dryRun}, {"model", useModel}}));
        rep.ok = r.ok;
        if (r.ok)
            rep.result = std::move(r.result);
        else
            rep.error = error_text(r);
        {
            std::lock_guard<std::mutex> lock(tidyMu_);
            tidyDone_ = std::move(rep);
        }
        tidyRunning_ = false;
    });
    return true;
}

bool AiMemoryModel::poll_tidy() {
    std::optional<MemoryTidyReport> done;
    {
        std::lock_guard<std::mutex> lock(tidyMu_);
        done = std::move(tidyDone_);
        tidyDone_.reset();
    }
    if (!done) return false;
    if (tidyThread_.joinable() && !tidyRunning_) tidyThread_.join();
    report_ = std::move(done);
    ++reportSerial_;
    previewStale_ = false;
    if (changed_on_disk()) refresh();  // changed while it ran: refresh() marks the preview when an entry differs
    if (!report_->ok)
        error_ = toolui::Text("editor.ai_memory_model.say.tidyFailed"_k, Json{{"error", report_->error}});
    else if (!report_->dryRun) {
        notice_ = toolui::Text("editor.ai_memory_model.say.tidiedTheOldFileIsMemory"_k,
                               Json{{"result", json_text(report_->result, "summary")}});
        undo_.clear();  // an undo step may name an entry the pass merged away
        refresh();
    }
    return true;
}

void AiMemoryModel::wait_tidy() {
    if (tidyThread_.joinable()) tidyThread_.join();
}

}  // namespace fa::editor
