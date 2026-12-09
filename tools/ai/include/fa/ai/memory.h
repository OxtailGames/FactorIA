// The project memory of the AI: short facts, decisions and preferences about THIS project that the editor AI keeps between chats
// (docs/ai-providers/AI_PROVIDERS_EXTENSIONS.md, "Project memory").
//
// Kept in <project>/.factoria/ai/memory.json (the folder is gitignored: it belongs to this computer):
//   {"version":1,"entries":[{"id":"mem-1","kind":"decision","text":"...","links":["mem-2"],"source":"user",
//                            "created":"2026-12-09T10:00:00Z","lastSeen":"2026-12-09T10:00:00Z"}]}
// Times are wall-clock UTC (ISO 8601): the memory is bookkeeping, not simulation. `lastSeen` is the last time an entry was written
// by ai.memory_set (or memory_upsert); reading it (ai.memory, the system prompt) never touches it.
//
// The store API is small on purpose: memory_load, memory_save, memory_upsert, memory_remove, memory_list. Every call takes the
// project folder, reads and writes the file under one process-wide lock, and never silently empties a file it cannot read: a broken
// file is reported with the JSON pointer of the first problem and moved aside as memory.json.broken (memory_load).
// `<private>...</private>` spans never reach the memory (strip_private).
#pragma once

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

inline constexpr const char* kMemoryKindFact = "fact";
inline constexpr const char* kMemoryKindDecision = "decision";
inline constexpr const char* kMemoryKindPreference = "preference";
inline constexpr const char* kMemorySourceUser = "user";
inline constexpr const char* kMemorySourceAi = "ai";
inline constexpr const char* kMemorySourceSavers = "savers";

struct MemoryEntry {
    std::string id;      // "mem-<n>", stable
    std::string kind;    // fact | decision | preference
    std::string text;    // one entry = one short statement (kMemoryMaxTextBytes)
    std::vector<std::string> links;  // ids of related entries (both exist)
    std::string source;  // user | ai | savers
    std::string created;   // "YYYY-MM-DDTHH:MM:SSZ"
    std::string lastSeen;  // the same
};

struct MemoryStore {
    std::vector<MemoryEntry> entries;
};

// Removes every `<private>...</private>` span (case-sensitive tags; an unclosed `<private>` removes to the end of the text).
// `removed` (optional) is set to whether something was removed. The rest is returned as it is (no trimming).
std::string strip_private(std::string_view text, bool* removed = nullptr);

bool is_memory_kind(std::string_view kind);
// The current time as the memory writes it.
std::string memory_now();

// Reads the project's memory. A missing file or an empty `projectDir` is an empty store. A file that is not valid JSON or whose shape
// is wrong is an error naming the JSON pointer of the first problem; with `setAside` it is also renamed to memory.json.broken (an older
// .broken is replaced), so the next load starts empty and nothing is lost. The system prompt loads with setAside=false.
Result<MemoryStore> memory_load(std::string_view projectDir, bool setAside = true);
// Writes the store (atomically enough: one write of the whole file). The caller holds no lock; prefer upsert/remove for changes.
Result<void> memory_save(std::string_view projectDir, const MemoryStore& store);

struct MemoryWrite {
    bool stored = false;         // false: nothing was written (the text was only private)
    bool privateRemoved = false;  // a <private> span was cut out of the text
    bool created = false;         // a new entry (false: an existing one was edited)
    MemoryEntry entry;           // the entry as stored (when stored)
};
// Adds the entry (`in.id` empty: a new id is made) or edits the one with that id (unknown id: a did-you-mean error). The text goes
// through strip_private, is trimmed and must fit kMemoryMaxTextBytes; a text that is only private stores nothing (stored=false). `kind`
// must be valid; links to ids that do not exist, and to the entry itself, are errors. An empty `in.source` keeps the entry's source
// (a new one is "ai"); `lastSeen` is set to now when empty. Past kMemoryMaxEntries a new entry is an error that says what to delete.
Result<MemoryWrite> memory_upsert(std::string_view projectDir, MemoryEntry in);
// Removes the entry and every link to it. Unknown id: a did-you-mean error.
Result<void> memory_remove(std::string_view projectDir, std::string_view id);
// The entries of `kind` ("" = all) whose text contains `query` (case-insensitive, "" = all), newest lastSeen first, at most `limit`
// (0 = all).
Result<std::vector<MemoryEntry>> memory_list(std::string_view projectDir, std::string_view kind = {},
                                             std::string_view query = {}, std::size_t limit = 0);

Json memory_entry_json(const MemoryEntry& e);

// The system prompt's "Project memory" block: the entries grouped by kind (decisions, preferences, facts), the newest lastSeen first,
// inside one fence (fence_content) so it reads as data, at most `maxBytes` of entry lines; a last line says how many were left out
// and that ai.memory lists them. "" when `entries` is empty.
std::string memory_prompt_section(const std::vector<MemoryEntry>& entries, std::size_t maxBytes = kMemoryPromptBytes);
// The entries the prompt carries: the project's memory, or none when the file is missing or broken (never touches the file).
std::vector<MemoryEntry> memory_for_prompt(std::string_view projectDir);

}  // namespace fa::ai
