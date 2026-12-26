// Find and replace in a text (docs/design/TOOLUI_TEXT.md): plain or regular expression, with or without case, whole
// words. A pattern is matched by a machine that never goes back over the text, so its cost is the text times the
// pattern, and a search stops at a count of steps.
#pragma once

#include <array>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/toolui/text_editor.h"

namespace fa::toolui {

struct TextFindQuery {
    std::string pattern;
    bool caseSensitive = false;
    bool wholeWord = false;
    bool regex = false;
};

struct TextMatch {
    std::size_t begin = 0, end = 0;
    std::array<std::pair<std::size_t, std::size_t>, 9> groups{};  // $1 to $9 of a regular expression
};

// What a search may still do. `out` says it ran out: what it found until then is not the whole answer.
struct TextSearchBudget {
    // Steps of the machine: far more than a search through 10 MB for an ordinary pattern takes.
    static constexpr std::uint64_t kSteps = 400'000'000;
    static constexpr std::chrono::seconds kTime{10};  // only a safety net

    std::uint64_t steps = kSteps;
    bool out = false;
    std::chrono::steady_clock::time_point deadline = std::chrono::steady_clock::now() + kTime;
};

struct TextProgram;

// A compiled query. The syntax of a regular expression: literals, ".", "[a-z]" "[^...]", \d \w \s \D \W \S \b \B,
// "^" "$" (at the start and end of every line), groups "(...)" and "(?:...)", "|", "*" "+" "?" "{n}" "{n,}" "{n,m}" and
// their lazy forms. "\n" stands for a line end of any kind. A pattern with no flag ignores case.
class TextPattern {
public:
    static constexpr std::size_t kMaxPatternBytes = 1024;
    static constexpr std::size_t kMaxProgram = 4096;  // instructions, after "{n,m}" is written out
    static constexpr std::size_t kMaxRepeat = 1000;

    static Result<TextPattern> compile(const TextFindQuery& query);

    // The first match that starts at or after `from`; none when there is none or the budget ran out.
    std::optional<TextMatch> find(std::string_view text, std::size_t from, TextSearchBudget& budget) const;
    // What `replacement` writes for a match: $0 to $9 are the match and its groups, $$ a "$", "\n" and "\t" a line end
    // and a tab. A query that is not a regular expression writes it as it stands.
    std::string expand(std::string_view text, const TextMatch& match, std::string_view replacement) const;

private:
    std::shared_ptr<const TextProgram> program_;
};

// Every match, in order and apart, up to `limit`.
std::vector<TextMatch> find_all(const TextPattern& pattern, std::string_view text, std::size_t limit,
                                TextSearchBudget& budget);

// ---- On an editor -----------------------------------------------------------------------------------------------------

// Selects the next match after the caret's selection (before it when `backwards`), around the ends of the text. False
// when there is none.
bool find_next(TextEditor& editor, const TextPattern& pattern, bool backwards, TextSearchBudget& budget);
// Replaces the selection when it is a match, then selects the next one. False when there was nothing to replace.
bool replace_current(TextEditor& editor, const TextPattern& pattern, std::string_view replacement,
                     TextSearchBudget& budget);
// Replaces every match in one undo step; how many. Nothing changes when the budget runs out (budget.out) or past
// kMaxReplacements matches.
constexpr std::size_t kMaxReplacements = 100'000;
std::size_t replace_all(TextEditor& editor, const TextPattern& pattern, std::string_view replacement,
                        TextSearchBudget& budget);

}  // namespace fa::toolui
