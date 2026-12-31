// Find and replace in a text (docs/design/TOOLUI_TEXT.md): plain or regular expression, with or without case, whole
// words. A pattern is matched by a machine that never goes back over the text, so its cost is the text times the
// pattern, and a search stops at a count of steps.
#pragma once

#include <array>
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

// What a search may still do, counted in steps of the machine so it is the same on every computer. `out` says it ran
// out: what it found until then is not the whole answer.
struct TextSearchBudget {
    static constexpr std::uint64_t kSteps = 400'000'000;  // far past a search through 10 MB for an ordinary pattern

    std::uint64_t steps = kSteps;
    bool out = false;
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
    friend class TextScan;
    std::shared_ptr<const TextProgram> program_;
};

// Every match, in order and apart, up to `limit`.
std::vector<TextMatch> find_all(const TextPattern& pattern, std::string_view text, std::size_t limit,
                                TextSearchBudget& budget);

// ---- In slices -------------------------------------------------------------------------------------------------------

// The first match of a buffer from a place on, looked for a bit at a time so that no frame waits for a big file.
class TextScan {
public:
    TextScan(const TextPattern& pattern, std::size_t from);
    ~TextScan();
    TextScan(TextScan&&) noexcept;
    TextScan& operator=(TextScan&&) noexcept;

    // Looks again, from `from`: what it has copied of the text is kept.
    void restart(std::size_t from);
    // Reads on, taking what it does off `steps`, the bytes it has to copy of the text among it. True when there is
    // nothing more to do: match() has the answer. A buffer that changed since the last call is read again from the
    // start.
    bool step(const TextBuffer& buffer, std::uint64_t& steps);
    const std::optional<TextMatch>& match() const;

private:
    struct State;
    std::unique_ptr<State> state_;
};

constexpr std::size_t kMaxReplacements = 100'000;

enum class TextFind : std::uint8_t {
    Idle,
    Busy,        // call step() again
    Found,       // the match is selected
    NotFound,    // nothing to select or replace
    Replaced,    // every match was, in one undo step
    OutOfSteps,  // the pattern costs too much; nothing was changed
    TooMany,     // more than kMaxReplacements; nothing was changed
    Changed,     // the text changed so often that the steps went into starting again; nothing was changed
};

// "Find next", "find previous" and "replace all" on an editor, a slice at a time. The editor changes only at the end.
class TextFinder {
public:
    static constexpr std::uint64_t kSliceSteps = 10'000;  // about half a millisecond in a Release build

    // Both may take `steps` in all, over as many slices as that is.
    void find(const TextPattern& pattern, const TextEditor& editor, bool backwards,
              std::uint64_t steps = TextSearchBudget::kSteps);  // from the caret, round the ends
    void replace_all(const TextPattern& pattern, std::string replacement,
                     std::uint64_t steps = TextSearchBudget::kSteps);
    void cancel();
    TextFind step(TextEditor& editor, std::uint64_t slice = kSliceSteps);
    TextFind state() const { return state_; }
    std::size_t replaced() const { return replaced_; }

private:
    enum class Mode : std::uint8_t { Next, Previous, ReplaceAll };
    void start(std::uint64_t steps);
    TextFind finish(TextFind state);

    std::optional<TextPattern> pattern_;
    std::optional<TextScan> scan_;
    std::string replacement_;
    std::vector<TextMatch> matches_;
    std::optional<TextMatch> before_, last_;
    std::size_t anchor_ = 0, emptyAt_ = 0, replaced_ = 0;
    std::uint64_t left_ = 0, revision_ = 0;
    std::uint64_t budget_ = 0, pass_ = 0, wasted_ = 0;  // of the steps: all, since the last change, thrown away
    Mode mode_ = Mode::Next;
    TextFind state_ = TextFind::Idle;
    bool wrapped_ = false;
};

// ---- On an editor, at once (for short texts and tests) ---------------------------------------------------------------

// Selects the next match after the caret's selection (before it when `backwards`), around the ends of the text. False
// when there is none.
bool find_next(TextEditor& editor, const TextPattern& pattern, bool backwards, TextSearchBudget& budget);
// Replaces the selection when it is a match; false when it is not.
bool replace_selection(TextEditor& editor, const TextPattern& pattern, std::string_view replacement,
                       TextSearchBudget& budget);
// replace_selection, then find_next.
bool replace_current(TextEditor& editor, const TextPattern& pattern, std::string_view replacement,
                     TextSearchBudget& budget);
// Replaces every match in one undo step; how many. Nothing changes when the budget runs out (budget.out) or past
// kMaxReplacements matches.
std::size_t replace_all(TextEditor& editor, const TextPattern& pattern, std::string_view replacement,
                        TextSearchBudget& budget);

}  // namespace fa::toolui
