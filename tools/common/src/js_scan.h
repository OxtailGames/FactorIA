// Private helpers that read JavaScript source without a parser (no regex: a huge script cannot exhaust the stack of a
// recursive regex engine). Shared by `factoria export` and `factoria validate`.
#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <map>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/js_capability_scan.h"

namespace fa::tooling_detail {

// A script over 1 MiB is generated code: not scanned.
inline constexpr std::uintmax_t kMaxScanScriptBytes = 1u << 20;

bool js_ident_char(char c);

// Skips blanks and matches fixed words; strings and comments are not parsed, which is enough for the literal calls looked for.
struct JsScan {
    const std::string& s;
    std::size_t i = 0;
    void blanks();
    bool word(std::string_view w);
    // A quoted string ('...' or "..."), without escapes: the names looked for have none.
    bool quoted(std::string& out);
};

// `code`: the source with comments blanked. `bare`: also with the inside of strings and templates blanked. Same length as the
// source (newlines are kept), so an offset means the same in all three.
using Masked = fa::MaskedJs;

Masked mask_source(const std::string& t);

// Every string literal of `code` (mask_source's: comments blanked) that is plain text: no escape and no ${}. `on(start, len)`
// gets the text between the quotes; false stops. An unterminated literal ends the walk.
template <class F>
void for_each_plain_literal(const std::string& code, F&& on) {
    for (std::size_t i = 0; i < code.size(); ++i) {
        const char q = code[i];
        if (q != '"' && q != '\'' && q != '`') continue;
        std::size_t j = i + 1;
        bool plain = true;
        while (j < code.size() && code[j] != q) {
            if (code[j] == '\\') {
                plain = false;
                ++j;
            } else if (code[j] == '\n' && q != '`') {
                break;
            } else if (q == '`' && code[j] == '$' && j + 1 < code.size() && code[j + 1] == '{') {
                plain = false;
            }
            ++j;
        }
        if (j >= code.size() || code[j] != q) return;  // unterminated: stop
        const std::size_t start = i + 1;
        i = j;
        if (plain && !on(start, j - start)) return;
    }
}

// 1-based line and column of byte `offset` in `text` (a UTF-8 byte order mark at the start is not counted).
struct SourcePos {
    int line = 1;
    int column = 1;
};
SourcePos source_pos(const std::string& text, std::size_t offset);

// The name a tool module registers: the first `name: "<text>"` after `export default`, cleaned the way the script module
// cleans it. Empty when there is none: the engine does not register such a file either.
std::string tool_module_name(const std::string& text);

// A literal `fa.call("<command>"` in a script: the command name and where its opening quote is.
struct LiteralCall {
    std::string name;
    int line = 0;
    int column = 0;
};
// Every command a script calls by a string literal ('...' or "..."), each name once, at its first call, in source order.
// A call inside a comment or a string is not found; neither is one whose name is not a plain literal (`fa.call(name)`,
// a template string, a concatenation).
// With `all`, every call is returned (a name may repeat), not only the first of each.
std::vector<LiteralCall> literal_calls(const std::string& text, bool all = false);

// A literal `fa.call("project.<name>"` in a script.
struct ProjectCall {
    std::string name;  // <name>
    int line = 0;
    int column = 0;
};
// Each name once, at its first call, in source order.
std::vector<ProjectCall> literal_project_calls(const std::string& text);

// The commands the project's tool modules define (tools/, subfolders included): command name -> "tools/<file>".
std::map<std::string, std::string> tool_commands(const std::filesystem::path& projectDir);

// The warning for a game script that calls a command only a tool defines (tools/ is left out of an export).
std::string tool_only_call_message(const std::string& scriptFile, const ProjectCall& call, const std::string& toolFile);

}  // namespace fa::tooling_detail
