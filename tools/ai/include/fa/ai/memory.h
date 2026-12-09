// The project memory of the AI: short facts, decisions and preferences about THIS project that the editor AI keeps between chats
// (docs/ai-providers/AI_PROVIDERS_EXTENSIONS.md, "Project memory").
//
// Kept in <project>/.factoria/ai/memory.json (the folder is gitignored: it belongs to this computer):
//   {"version":1,"lastId":2,"runs":0,
//    "entries":[{"id":"mem-1","kind":"decision","text":"...","links":["mem-2"],"source":"user",
//                "created":"2026-12-09T10:00:00Z","lastSeen":"2026-12-09T10:00:00Z"}],
//    "deleted":[{"entry":{...},"deletedAt":"2026-12-09T10:05:00Z","reason":"deleted"}]}
// `lastId` is the highest id number ever handed out (an id is never used twice, even after it was deleted); `runs` counts the finished
// AI runs since the last consolidation (memory_consolidate.h); `deleted` keeps the last kMemoryMaxDeleted deleted entries so that
// a deletion can be undone (memory_restore).
// Times are wall-clock UTC (ISO 8601): the memory is bookkeeping, not simulation. `lastSeen` is the last time an entry was written
// by ai.memory_set (or memory_upsert); reading it (ai.memory, the system prompt) never touches it.
//
// The store API is small on purpose: memory_load, memory_save, memory_upsert, memory_remove, memory_restore, memory_list. Every call
// takes the project folder, reads and writes the file under one process-wide lock, and never silently empties a file it cannot read:
// a broken file is reported with the JSON pointer of the first problem. Only the calls that WRITE move it aside (memory.json.broken,
// then .broken.1, .broken.2 ...: an older one is never replaced); the calls that only read (memory_list, the system prompt) leave it.
// `<private>...</private>` spans never reach the memory (strip_private).
#pragma once

#include <functional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::ai {

inline constexpr const char* kMemoryFile = ".factoria/ai/memory.json";
inline constexpr std::size_t kMemoryMaxTextBytes = 1000;  // one entry's text
inline constexpr std::size_t kMemoryMaxEntries = 500;     // entries in a project
inline constexpr std::size_t kMemoryPromptBytes = 6144;   // what the system prompt carries of the memory
inline constexpr std::size_t kMemoryMaxDeleted = 200;     // deleted entries kept so that a deletion can be undone
inline constexpr int kMemoryBackupsKept = 5;  // memory.json.bak (the newest) and .bak.1 ... .bak.4 of the consolidation

inline constexpr const char* kMemoryKindFact = "fact";
inline constexpr const char* kMemoryKindDecision = "decision";
inline constexpr const char* kMemoryKindPreference = "preference";
inline constexpr const char* kMemorySourceUser = "user";
inline constexpr const char* kMemorySourceAi = "ai";
inline constexpr const char* kMemorySourceSavers = "savers";

struct MemoryEntry {
    std::string id;                  // "mem-<n>", stable
    std::string kind;                // fact | decision | preference
    std::string text;                // one entry = one short statement (kMemoryMaxTextBytes)
    std::vector<std::string> links;  // ids of related entries (both exist)
    std::string source;              // user | ai | savers
    std::string created;             // "YYYY-MM-DDTHH:MM:SSZ"
    std::string lastSeen;            // the same
};

struct MemoryDeleted {
    MemoryEntry entry;
    std::string deletedAt;  // "YYYY-MM-DDTHH:MM:SSZ"
    std::string reason;     // "deleted" (ai.memory_delete) or why the consolidation dropped or merged it
    // Put here by the consolidation (a stale fact, an entry merged into another, a text it rewrote), not by a person's delete. When
    // the list is full these go first: a deletion somebody made on purpose is the last thing to be forgotten.
    bool automatic = false;
};

struct MemoryStore {
    std::vector<MemoryEntry> entries;
    std::vector<MemoryDeleted> deleted;  // the newest last; at most kMemoryMaxDeleted
    unsigned long long lastId = 0;       // the highest id number ever handed out
    int runsSinceConsolidation = 0;      // finished AI runs since the last consolidation
};

// Removes every `<private>...</private>` span. The tags are case-insensitive and may hold spaces (`<PRIVATE>`, `<private >`,
// `</ private>`); an unclosed `<private>` removes to the end of the text. `removed` (optional) is set to whether something was
// removed. The rest is returned as it is (no trimming).
std::string strip_private(std::string_view text, bool* removed = nullptr);

bool is_memory_kind(std::string_view kind);
// The current time as the memory writes it.
std::string memory_now();

// Reads the project's memory. A missing file or an empty `projectDir` is an empty store. A file that is not valid JSON or whose shape
// is wrong is an error naming the JSON pointer of the first problem; with `setAside` it is also renamed to memory.json.broken (when
// that name is taken: .broken.1, .broken.2 ...), so the next load starts empty and nothing is lost. Reads (ai.memory, the system
// prompt) load with setAside=false and leave the file where it is.
Result<MemoryStore> memory_load(std::string_view projectDir, bool setAside = true);
// Writes the store (atomically enough: one write of the whole file). The caller holds no lock; prefer upsert/remove for changes.
Result<void> memory_save(std::string_view projectDir, const MemoryStore& store);

struct MemoryWrite {
    bool stored = false;          // false: nothing was written (the text was only private)
    bool privateRemoved = false;  // a <private> span was cut out of the text
    bool created = false;         // a new entry (false: an existing one was edited)
    MemoryEntry entry;            // the entry as stored (when stored)
};
// Adds the entry (`in.id` empty: a new id is made) or edits the one with that id (unknown id: a did-you-mean error). The text goes
// through strip_private, is trimmed and must fit kMemoryMaxTextBytes; a text that is only private stores nothing (stored=false). `kind`
// must be valid; links to ids that do not exist, and to the entry itself, are errors. An empty `in.source` keeps the entry's source
// (a new one is "ai"); `lastSeen` is set to now when empty. Past kMemoryMaxEntries a new entry is an error that says what to delete.
// `setLinks` false: an edit keeps the entry's links and `in.links` is ignored (a new entry then has none); true: `in.links` replaces
// them (empty = clear). ai.memory_set passes false when the call has no `links`.
Result<MemoryWrite> memory_upsert(std::string_view projectDir, MemoryEntry in, bool setLinks = true);
// Removes the entry and every link to it; the entry goes to the store's `deleted` list (the last kMemoryMaxDeleted). Unknown id: a
// did-you-mean error. The id is never handed out again.
Result<void> memory_remove(std::string_view projectDir, std::string_view id);
// Brings a deleted entry back with its id, text, kind and source (its links come back only where the other entry still exists; the
// links other entries had to it do not). Unknown id: an error that lists the ids that can be restored.
Result<MemoryWrite> memory_restore(std::string_view projectDir, std::string_view id);
// The deleted entries, the newest deletion first. Read-only.
Result<std::vector<MemoryDeleted>> memory_deleted(std::string_view projectDir);
// The entries of `kind` ("" = all) whose text contains `query` (case-insensitive, "" = all), newest lastSeen first, at most `limit`
// (0 = all). Reads once and never moves a broken file aside. `total` (optional) gets the number of entries of the whole memory.
Result<std::vector<MemoryEntry>> memory_list(std::string_view projectDir, std::string_view kind = {},
                                             std::string_view query = {}, std::size_t limit = 0,
                                             std::size_t* total = nullptr);

// Puts `e` on the store's `deleted` list (the last kMemoryMaxDeleted, the newest last) with the reason, and keeps its id from being
// handed out again. The caller removes it from `entries` and from the other entries' links (the consolidation does).
void memory_push_deleted(MemoryStore& store, const MemoryEntry& e, const std::string& reason, bool automatic = false);
// A new id for an entry of `store` (one past the highest ever handed out), for a copy that goes straight to `deleted`.
std::string memory_new_id(MemoryStore& store);

// One change of the store under the process-wide lock: loads it (a broken file is set aside, like every writing call), calls `edit`,
// and when it returns true (an error: nothing is written and the error is returned) writes the store. `backup`: the old file is first
// copied to memory.json.bak; the five newest backups are kept (memory.json.bak, .bak.1 ... .bak.4, the newest first), so one pass never
// replaces the only copy. Used by the consolidation.
Result<void> memory_update(std::string_view projectDir, const std::function<Result<bool>(MemoryStore&)>& edit,
                           bool backup = false);
// Counts one finished AI run. True once `every` runs have finished since the last true (the counter starts again); `every` <= 0, no
// project or no memory file (nothing to consolidate: the file is not made) is false and counts nothing. When the count cannot be saved
// (the file is locked by another program for over a second, the disk refuses the write) the result is false, nothing is counted and
// `problem` (when not null) gets the reason; a missing or broken file leaves it empty.
bool memory_note_run(std::string_view projectDir, int every, std::string* problem = nullptr);

Json memory_entry_json(const MemoryEntry& e);

// The system prompt's "Project memory" block: the entries grouped by kind (decisions, preferences, facts), the newest lastSeen first,
// inside one fence (fence_content) so it reads as data, at most `maxBytes` of entry lines; a last line says how many were left out
// and that ai.memory lists them. Each line carries the entry's source, "(user)", "(ai)" or
// "(savers)", so an AI's note is not read as the user's word. "" when `entries` is empty, except that a non-empty `problem` gives the one line "the project memory file is broken".
std::string memory_prompt_section(const std::vector<MemoryEntry>& entries, std::size_t maxBytes = kMemoryPromptBytes,
                                  std::string_view problem = {});
// The entries the prompt carries: the project's memory, or none when the file is missing or broken (never touches the file). When
// the file is broken `problem` (optional) gets a short text for memory_prompt_section.
std::vector<MemoryEntry> memory_for_prompt(std::string_view projectDir, std::string* problem = nullptr);

}  // namespace fa::ai
