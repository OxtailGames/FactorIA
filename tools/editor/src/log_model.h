// The rows of the Log panel: the lines of the long history (fa/core/log.h) that a question keeps, with equal ones joined.
// The lines are not copied: the rows name them by their seq and the history's blocks are held while they are read.
// A new line costs the same whatever is there; a new question is answered in slices (work()), newest lines first. No
// editor and no drawing: tools/editor/tests/log_model_tests.cpp covers it.
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <limits>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "fa/core/log.h"
#include "fa/toolui/widgets/lists.h"

namespace fa::editor {

// Equal lines (the same level, category and message) shown as one row with their count.
enum class LogJoin : std::uint8_t {
    Off,     // one row a line
    InARow,  // the ones that follow one another among the rows shown
    All,     // wherever they are: a row stands where its first line was
};

struct LogQuery {
    LogLevel level = LogLevel::Info;  // and above
    std::string category;             // "": every one
    std::string text;                 // "": every line; else in the message or the category, ASCII case aside
    LogJoin join = LogJoin::InARow;
    bool operator==(const LogQuery&) const = default;
};

struct LogRow {
    std::uint64_t anchor = 0;  // the seq that names the row (its key), from when it was made
    std::uint64_t first = 0;   // no line of the row is older than this
    std::uint64_t last = 0;    // its newest line: what the row shows
    std::uint32_t count = 1;
};

// Where a message points: the first "file.ext:line[:column]" or "file.json#/pointer" in it, and the entity it names.
struct LogLocation {
    std::string file;  // as the message writes it ("": none)
    int line = 0;      // from 1; 0: none
    int column = 0;    // from 1; 0: none
    std::string pointer;
    std::string entity;  // of "entity 'id'" ("": none)
};
LogLocation log_location(std::string_view message);
// The "Did you mean ...?" of a message ("": none).
std::string log_suggestion(std::string_view message);
// The line (from 1) where the value a JSON pointer names begins in `text` ("#/a/0" or "/a/0"); the deepest one there is
// when the whole pointer is not. 0: not JSON as far as it is read.
int json_pointer_line(std::string_view text, std::string_view pointer);

class LogRows : public toolui::ListModel {
public:
    // What read_log_history(seen(), spans) answered: lets go of what the history dropped and keeps the new lines, which
    // work() then filters. A clear empties everything.
    void take(const LogHistory& history, std::vector<LogSpan> spans);
    std::uint64_t seen() const { return last_; }    // the newest line taken
    std::uint64_t oldest() const;                   // the oldest line held (0: none)
    std::size_t kept() const;                       // lines held
    std::size_t errors() const { return errors_; }  // errors logged, as the history counted them

    void set_query(const LogQuery& query);  // another question: the rows are made again
    const LogQuery& query() const { return query_; }
    // Filters what waits, for `seconds` or `maxLines` lines at most. True: nothing waits.
    bool work(double seconds, std::size_t maxLines = std::numeric_limits<std::size_t>::max());
    bool settled() const;
    // Lets go of every line and row, so a panel that is not shown holds no memory; the next take() starts over.
    void release();

    const LogRow& row(std::size_t i) const { return rows_[i]; }
    const LogEntry* line(std::uint64_t seq) const;  // nullptr: not held
    const LogEntry& shown(std::size_t i) const { return *line(rows_[i].last); }
    std::uint64_t appended() const { return appended_; }  // lines that came after the question and passed it
    // Every category seen since the last clear.
    const std::set<std::string, std::less<>>& categories() const { return categories_; }
    // The rows of `keys` in their order, a line each as the terminal writes it ("(x3)" after a joined one), up to
    // `maxBytes`; `left` gets how many selected rows did not fit.
    std::string text_of(const toolui::KeySet& keys, std::size_t maxBytes, std::size_t* left = nullptr) const;

    std::size_t count() const override { return rows_.size(); }
    std::string key(std::size_t i) const override { return std::to_string(rows_[i].anchor); }
    std::optional<std::size_t> index_of(std::string_view key) const override;
    std::string text(std::size_t i) const override;  // the first line of the message
    std::string tip(std::size_t i) const override;   // when it was logged, then its message
    // What a row's tooltip says before the message: {date}, {frame} and {seconds} are written over.
    std::string tipFormat = "{date}, frame {frame}, {seconds} s since start";
    // "" for a line with no computer time.
    static std::string when(const LogEntry& line, const std::string& format);
    std::uint64_t revision() const override { return revision_; }
    bool can_rename(std::size_t) const override { return false; }

private:
    struct Segment {
        std::shared_ptr<const void> keep;
        const LogEntry* lines = nullptr;
        std::size_t count = 0;
        std::uint64_t first = 0;
    };

    void restart();  // drops the rows and starts filtering what is held again
    void drop_before(std::uint64_t first);
    bool passes(const LogEntry& line) const;
    void add_newer(std::uint64_t seq);
    void add_older(std::uint64_t seq);
    std::optional<std::size_t> row_of_anchor(std::uint64_t anchor) const;

    LogQuery query_;
    std::string needle_;  // query_.text in lower case
    std::deque<Segment> segments_;
    std::uint64_t last_ = 0;
    std::uint64_t clears_ = 0;
    std::size_t errors_ = 0;
    std::deque<LogRow> rows_;
    std::unordered_multimap<std::size_t, std::uint64_t> groups_;  // LogJoin::All: a hash of a line -> its row's anchor
    std::uint64_t next_ = 1;                                      // the oldest of the newer lines that wait
    std::uint64_t older_ = 0;  // the newest of the older lines that wait (below oldest(): none)
    std::uint64_t live_ = 0;   // newer ones than this came after the question
    std::uint64_t appended_ = 0;
    std::uint64_t revision_ = 1;
    std::set<std::string, std::less<>> categories_;
};

}  // namespace fa::editor
