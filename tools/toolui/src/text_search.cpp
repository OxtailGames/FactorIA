// Find and replace (fa/toolui/text_search.h): a query is compiled into a small program that a set of threads runs over
// the text in one pass (every thread at the same place, the ones that were there first win).
#include "fa/toolui/text_search.h"

#include <algorithm>
#include <cstring>

#include "fa/core/text_edit.h"
#include "fa/core/utf8.h"

namespace fa::toolui {

namespace {

enum class Op : std::uint8_t {
    Char,
    Any,  // anything but a line end
    Class,
    LineStart,
    LineEnd,
    WordEdge,
    NotWordEdge,
    WholeStart,  // not inside a word, before the match
    WholeEnd,
    Split,  // x first, then y
    Jump,
    Save,
    Match,
};

struct Instruction {
    Op op = Op::Match;
    std::uint32_t x = 0, y = 0;  // the character, the class, where to go, the slot
};

struct CharClass {
    std::vector<std::pair<char32_t, char32_t>> ranges;
    bool negated = false;
};

constexpr std::size_t kSlots = 20;

// Lower case of the letters of the Latin, Greek and Cyrillic alphabets.
char32_t fold(char32_t c) {
    if (c < 0x80) return c >= U'A' && c <= U'Z' ? c + 32 : c;
    if (c >= 0xC0 && c <= 0xDE && c != 0xD7) return c + 32;
    if ((c >= 0x100 && c <= 0x137) || (c >= 0x14A && c <= 0x177)) return c | 1;
    if ((c >= 0x139 && c <= 0x148) || (c >= 0x179 && c <= 0x17E)) return c % 2 ? c + 1 : c;
    if (c == 0x178) return 0xFF;
    if (c >= 0x391 && c <= 0x3AB && c != 0x3A2) return c + 32;
    if (c == 0x386) return 0x3AC;
    if (c >= 0x388 && c <= 0x38A) return c + 37;
    if (c == 0x38C) return 0x3CC;
    if (c == 0x38E || c == 0x38F) return c + 63;
    if (c == 0x3C2) return 0x3C3;
    if (c >= 0x410 && c <= 0x42F) return c + 32;
    if (c >= 0x400 && c <= 0x40F) return c + 80;
    return c;
}

// What matching a character against a class costs: its ranges are looked through one by one, several times over when
// the case does not count.
std::uint64_t class_steps(const CharClass& set, bool caseless) { return set.ranges.size() / (caseless ? 4 : 16); }

bool in_ranges(const CharClass& set, char32_t c) {
    return std::any_of(set.ranges.begin(), set.ranges.end(),
                       [c](const auto& r) { return c >= r.first && c <= r.second; });
}

bool in_class(const CharClass& set, char32_t c, bool caseless) {
    bool in = in_ranges(set, c);
    if (!in && caseless) {
        in = in_ranges(set, fold(c));
        for (const std::uint32_t back : {32u, 1u, 80u, 37u, 63u})
            if (!in && c >= back && fold(c - back) == c) in = in_ranges(set, c - back);
    }
    return in != set.negated;
}

// One place of the text: a character, or a whole line end as "\n".
struct Unit {
    char32_t c = 0;
    std::size_t next = 0;
};

Unit unit_at(std::string_view text, std::size_t at) {
    const unsigned char b = static_cast<unsigned char>(text[at]);
    if (b == '\r') return {U'\n', at + (at + 1 < text.size() && text[at + 1] == '\n' ? 2 : 1)};
    if (b < 0x80) return {char32_t(b), at + 1};
    std::size_t next = at;
    const char32_t c = utf8_next(text, next);
    return {c, next};
}

bool word_before(std::string_view text, std::size_t at) {
    if (at == 0) return false;
    std::size_t from = at - 1;
    while (from > 0 && at - from < 4 && (static_cast<unsigned char>(text[from]) & 0xC0) == 0x80) --from;
    std::size_t next = from;
    const char32_t c = utf8_next(text, next);
    return next == at && text_edit::is_word_character(c);
}

bool word_after(std::string_view text, std::size_t at) {
    return at < text.size() && text_edit::is_word_character(unit_at(text, at).c);
}

}  // namespace

struct TextProgram {
    std::vector<Instruction> code;
    std::vector<CharClass> classes;
    bool caseless = false;
    bool regex = false;
    int first = -1, firstOther = -1;  // the byte every match starts with (its two cases), or -1
};

namespace {

// ---- Compiling ----------------------------------------------------------------------------------------------------

class Compiler {
public:
    Compiler(std::string_view pattern, TextProgram& program) : pattern_(pattern), program_(program) {}

    void literal() {
        for (std::size_t at = 0; at < pattern_.size();) {
            const Unit u = unit_at(pattern_, at);
            emit(Op::Char, program_.caseless ? fold(u.c) : u.c);
            at = u.next;
        }
    }

    void expression() {
        alternation();
        if (error_.empty() && at_ < pattern_.size())
            fail("a \")\" with no \"(\" before it", "write \\) for the character");
    }

    const std::string& error() const { return error_; }
    const std::string& hint() const { return hint_; }

    void emit(Op op, std::uint32_t x = 0, std::uint32_t y = 0) {
        if (program_.code.size() >= TextPattern::kMaxProgram) {
            fail("the pattern is too long once its repeats are written out", "repeat less, or search for less");
            return;
        }
        program_.code.push_back({op, x, y});
    }

private:
    void fail(const char* what, const char* hint) {
        if (!error_.empty()) return;
        error_ = "character " + std::to_string(utf8_length(pattern_.substr(0, std::min(at_, pattern_.size()))) + 1) +
                 " of the pattern: " + what;
        hint_ = hint;
    }
    bool done() const { return !error_.empty() || at_ >= pattern_.size(); }
    bool peek(char c) const { return at_ < pattern_.size() && pattern_[at_] == c; }
    bool eat(char c) {
        if (!peek(c)) return false;
        ++at_;
        return true;
    }
    std::uint32_t here() const { return std::uint32_t(program_.code.size()); }

    // Puts an instruction before the block that starts at `at`; the jumps inside it move with it.
    void insert(std::uint32_t at, Instruction in) {
        if (program_.code.size() >= TextPattern::kMaxProgram) {
            fail("the pattern is too long once its repeats are written out", "repeat less, or search for less");
            return;
        }
        for (std::size_t i = at; i < program_.code.size(); ++i) {
            Instruction& other = program_.code[i];
            if (other.op == Op::Split || other.op == Op::Jump) {
                if (other.x >= at) ++other.x;
                if (other.op == Op::Split && other.y >= at) ++other.y;
            }
        }
        program_.code.insert(program_.code.begin() + std::ptrdiff_t(at), in);
    }

    void alternation() {
        if (++depth_ > 32) {
            fail("groups nested more than 32 deep", "nest less");
            return;
        }
        const std::uint32_t start = here();
        sequence();
        std::vector<std::uint32_t> ends;
        std::uint32_t from = start;
        while (error_.empty() && eat('|')) {
            insert(from, {Op::Split, from + 1, 0});
            if (!error_.empty()) return;
            ends.push_back(here());
            emit(Op::Jump);
            program_.code[from].y = here();
            from = here();
            sequence();
        }
        for (const std::uint32_t j : ends)
            if (j < program_.code.size()) program_.code[j].x = here();
        --depth_;
    }

    void sequence() {
        while (!done() && !peek('|') && !peek(')')) repeated();
    }

    void repeated() {
        const std::uint32_t start = here();
        const std::size_t atomAt = at_;
        const std::uint32_t groups = groups_;
        const bool repeatable = atom();
        if (!error_.empty() || done()) return;
        std::size_t least = 0, most = 0;
        constexpr std::size_t kNoEnd = std::size_t(-1);
        if (eat('*')) {
            most = kNoEnd;
        } else if (eat('+')) {
            least = 1;
            most = kNoEnd;
        } else if (eat('?')) {
            most = 1;
        } else if (peek('{') && counts(least, most)) {
            if (most != kNoEnd && most < least)
                return fail("the counts of {n,m} are the wrong way round", "write n <= m");
        } else {
            return;
        }
        if (!repeatable) return fail("there is nothing to repeat", "put \\ before the sign to search for it");
        const bool lazy = eat('?');
        const std::size_t after = at_;
        program_.code.resize(start);
        // The atom is written again for every time it must or may appear.
        const auto again = [&] {
            at_ = atomAt;
            groups_ = groups;
            atom();
            at_ = after;
        };
        for (std::size_t i = 0; i < least && error_.empty(); ++i) again();
        const auto optional = [&](bool loop) {
            const std::uint32_t split = here();
            emit(Op::Split);
            again();
            if (loop) emit(Op::Jump, split);
            if (!error_.empty()) return;
            Instruction& s = program_.code[split];
            s.x = lazy ? here() : split + 1;
            s.y = lazy ? split + 1 : here();
        };
        if (most == kNoEnd) {
            optional(true);
        } else {
            for (std::size_t i = least; i < most && error_.empty(); ++i) optional(false);
        }
        at_ = after;
    }

    bool number(std::size_t& out) {
        const std::size_t from = at_;
        out = 0;
        while (at_ < pattern_.size() && pattern_[at_] >= '0' && pattern_[at_] <= '9')
            out = std::min(out * 10 + std::size_t(pattern_[at_++] - '0'), TextPattern::kMaxRepeat + 1);
        return at_ > from;
    }

    // "{n}", "{n,}" or "{n,m}"; a "{" that is none of them is a character.
    bool counts(std::size_t& least, std::size_t& most) {
        const std::size_t from = at_++;
        if (number(least)) {
            most = least;
            if (eat(',') && !number(most)) most = std::size_t(-1);
            if (eat('}')) {
                if (least > TextPattern::kMaxRepeat || (most != std::size_t(-1) && most > TextPattern::kMaxRepeat))
                    fail("a repeat of more than 1000", "repeat less");
                return true;
            }
        }
        at_ = from;
        return false;
    }

    void escape_class(CharClass& set, char c) {
        switch (c) {
            case 'd': set.ranges.push_back({U'0', U'9'}); break;
            case 'w':
                set.ranges.insert(set.ranges.end(), {{U'a', U'z'}, {U'A', U'Z'}, {U'0', U'9'}, {U'_', U'_'}});
                set.ranges.push_back({0xC0, 0x2FF});
                set.ranges.push_back({0x370, 0x1FFF});
                set.ranges.push_back({0x3040, 0xD7FF});
                break;
            case 's':
                set.ranges.insert(set.ranges.end(), {{U' ', U' '}, {U'\t', U'\r'}, {0xA0, 0xA0}});
                set.ranges.push_back({0x2000, 0x200A});
                set.ranges.push_back({0x3000, 0x3000});
                break;
            default: break;
        }
    }

    // The character an escape stands for.
    bool escaped(char32_t& out) {
        if (at_ >= pattern_.size()) {
            fail("a \\ at the end", "write \\\\ for the character");
            return false;
        }
        const Unit u = unit_at(pattern_, at_);
        at_ = u.next;
        if (u.c == U'n') {
            out = U'\n';
        } else if (u.c == U't') {
            out = U'\t';
        } else if (u.c < 0x80 &&
                   ((u.c >= U'a' && u.c <= U'z') || (u.c >= U'A' && u.c <= U'Z') || (u.c >= U'0' && u.c <= U'9'))) {
            fail("an escape that is not known", "the known ones are \\d \\w \\s \\D \\W \\S \\b \\B \\n \\t");
            return false;
        } else {
            out = u.c;
        }
        return true;
    }

    void add_class(CharClass set) {
        // A repeated atom is written again: one copy of its class does for every time.
        std::vector<CharClass>& classes = program_.classes;
        const auto same = std::find_if(classes.begin(), classes.end(), [&](const CharClass& c) {
            return c.negated == set.negated && c.ranges == set.ranges;
        });
        const std::size_t at = std::size_t(same - classes.begin());
        if (same == classes.end()) classes.push_back(std::move(set));
        emit(Op::Class, std::uint32_t(at));
    }

    static bool class_letter(char c) { return c != 0 && std::strchr("dwsDWS", c) != nullptr; }

    void bracket() {
        CharClass set;
        set.negated = eat('^');
        bool first = true;
        while (error_.empty()) {
            if (at_ >= pattern_.size())
                return fail("a \"[\" with no \"]\"", "close it, or write \\[ for the character");
            if (!first && eat(']')) break;
            first = false;
            char32_t from = 0;
            if (eat('\\')) {
                if (at_ < pattern_.size() && class_letter(pattern_[at_])) {
                    const char c = pattern_[at_++];
                    if (c >= 'A' && c <= 'Z')
                        return fail("a negated class inside [ ]", "negate the whole class with ^");
                    escape_class(set, c);
                    continue;
                }
                if (!escaped(from)) return;
            } else {
                const Unit u = unit_at(pattern_, at_);
                from = u.c;
                at_ = u.next;
            }
            char32_t to = from;
            if (at_ + 1 < pattern_.size() && pattern_[at_] == '-' && pattern_[at_ + 1] != ']') {
                ++at_;
                if (eat('\\')) {
                    if (!escaped(to)) return;
                } else {
                    const Unit u = unit_at(pattern_, at_);
                    to = u.c;
                    at_ = u.next;
                }
                if (to < from) return fail("a range that runs backwards", "write the lower character first");
            }
            set.ranges.push_back({from, to});
        }
        add_class(std::move(set));
    }

    // One thing that can be repeated; false for an assertion, which cannot.
    bool atom() {
        // "{0}" writes nothing, so repeats inside repeats are bounded by what is read, not only by what is written.
        if (++read_ > 4 * TextPattern::kMaxProgram) {
            fail("the pattern is too long once its repeats are written out", "repeat less, or search for less");
            at_ = pattern_.size();
            return false;
        }
        const Unit u = unit_at(pattern_, at_);
        at_ = u.next;
        switch (u.c) {
            case U'.': emit(Op::Any); return true;
            case U'^': emit(Op::LineStart); return false;
            case U'$': emit(Op::LineEnd); return false;
            case U'[': bracket(); return true;
            case U'*':
            case U'+':
            case U'?':
                at_ -= 1;
                fail("there is nothing to repeat", "put \\ before the sign to search for it");
                return false;
            case U'(': {
                bool kept = true;
                if (eat('?')) {
                    if (!eat(':')) {
                        fail("a \"(?\" that is not \"(?:\"", "look-arounds and named groups are not known");
                        return false;
                    }
                    kept = false;
                }
                const std::uint32_t group = kept && groups_ < 9 ? ++groups_ : 0;
                if (group) emit(Op::Save, group * 2);
                alternation();
                if (error_.empty() && !eat(')'))
                    fail("a \"(\" with no \")\"", "close it, or write \\( for the character");
                if (group) emit(Op::Save, group * 2 + 1);
                return true;
            }
            case U'\\': {
                if (at_ < pattern_.size() && (pattern_[at_] == 'b' || pattern_[at_] == 'B')) {
                    emit(pattern_[at_++] == 'b' ? Op::WordEdge : Op::NotWordEdge);
                    return false;
                }
                if (at_ < pattern_.size() && class_letter(pattern_[at_])) {
                    const char c = pattern_[at_++];
                    CharClass set;
                    set.negated = c >= 'A' && c <= 'Z';
                    escape_class(set, char(c | 32));
                    add_class(std::move(set));
                    return true;
                }
                char32_t c = 0;
                if (!escaped(c)) return false;
                emit(Op::Char, program_.caseless ? fold(c) : c);
                return true;
            }
            default: emit(Op::Char, program_.caseless ? fold(u.c) : u.c); return true;
        }
    }

    std::string_view pattern_;
    TextProgram& program_;
    std::size_t at_ = 0;
    std::uint32_t groups_ = 0;
    std::size_t read_ = 0;
    int depth_ = 0;
    std::string error_, hint_;
};

// ---- Running --------------------------------------------------------------------------------------------------------

void spend(std::uint64_t& steps, std::uint64_t cost) { steps -= std::min(steps, cost); }

struct Thread {
    std::uint32_t pc = 0;
    std::array<std::size_t, kSlots> slots{};
};

struct Threads {
    std::vector<Thread> list;
    std::vector<std::uint64_t> seen;  // the place each instruction was last added at, plus one
};

// Where a run is: the threads waiting at `at`, and the match that leads so far.
struct Run {
    Threads now, then;
    std::optional<TextMatch> found;
    std::size_t at = 0;

    void start(const TextProgram& program, std::size_t from) {
        for (Threads* threads : {&now, &then}) {
            threads->list.clear();
            threads->seen.assign(program.code.size(), 0);
        }
        found.reset();
        at = from;
    }
};

// Runs a program over a window of the text: the bytes from `base` on, with the line before and after what is read.
class Machine {
public:
    Machine(const TextProgram& program, std::string_view window, std::size_t base, std::size_t total,
            std::uint64_t& steps)
        : program_(program), text_(window), base_(base), total_(total), steps_(steps) {}

    // Reads the places before `stop` (and the end of the text, when `stop` is it). True when the run is over: run.found
    // has the match, if there is one. False when it wants more of the text, or ran out of steps.
    bool feed(Run& run, std::size_t stop) {
        while (steps_ > 0) {
            if (run.at >= stop && !(run.at == total_ && stop == total_)) return false;
            if (!run.found) {
                if (run.now.list.empty() && program_.first >= 0 && !jump(run, stop)) return stop == total_;
                // A search that starts here has the least say of all.
                Thread start;
                start.slots.fill(std::string_view::npos);
                add(run.now, start, run.at);
            }
            if (run.now.list.empty() && run.found) return true;
            const bool end = run.at >= total_;
            const Unit u = end ? Unit{0, run.at + 1} : unit(run.at);
            const char32_t c = program_.caseless ? fold(u.c) : u.c;
            run.then.list.clear();
            for (const Thread& t : run.now.list) {
                const Instruction& in = program_.code[t.pc];
                if (in.op == Op::Match) {
                    take(run, t);
                    break;  // the threads after this one have less say
                }
                bool reads = false;
                if (!end) {
                    if (in.op == Op::Char)
                        reads = c == in.x;
                    else if (in.op == Op::Any)
                        reads = u.c != U'\n';
                    else if (in.op == Op::Class) {
                        const CharClass& set = program_.classes[in.x];
                        spend(steps_, class_steps(set, program_.caseless));
                        reads = in_class(set, u.c, program_.caseless);
                    }
                }
                if (!reads) continue;
                Thread next = t;
                ++next.pc;
                add(run.then, next, u.next);
            }
            std::swap(run.now, run.then);
            if (end) return true;
            run.at = u.next;
        }
        return false;
    }

private:
    char byte(std::size_t at) const { return text_[at - base_]; }
    Unit unit(std::size_t at) const {
        Unit u = unit_at(text_, at - base_);
        u.next += base_;
        return u;
    }

    // On to the next place a match can start; false when there is none before `stop`.
    bool jump(Run& run, std::size_t stop) {
        const char one = char(program_.first), other = char(program_.firstOther);
        const std::size_t from = run.at;
        while (run.at < stop && byte(run.at) != one && byte(run.at) != other) ++run.at;
        spend(steps_, std::uint64_t(run.at - from) / 64);
        return run.at < stop;
    }

    void take(Run& run, const Thread& t) const {
        TextMatch m;
        m.begin = t.slots[0];
        m.end = t.slots[1];
        for (std::size_t g = 0; g < m.groups.size(); ++g) {
            const std::size_t a = t.slots[2 * g + 2], b = t.slots[2 * g + 3];
            if (a != std::string_view::npos && b != std::string_view::npos && a <= b) m.groups[g] = {a, b};
        }
        run.found = m;
    }

    // Follows the instructions that read nothing from `start`, adding the threads that wait for a character.
    void add(Threads& into, const Thread& start, std::size_t at) {
        stack_.clear();
        stack_.push_back(start);
        while (!stack_.empty()) {
            Thread t = stack_.back();
            stack_.pop_back();
            if (into.seen[t.pc] == at + 1) continue;
            into.seen[t.pc] = at + 1;
            if (steps_ > 0) --steps_;
            const Instruction& in = program_.code[t.pc];
            const auto next = [&](std::uint32_t pc) {
                t.pc = pc;
                stack_.push_back(t);
            };
            const auto wordBefore = [&] { return word_before(text_, at - base_); };
            const auto wordAfter = [&] { return at < total_ && word_after(text_, at - base_); };
            switch (in.op) {
                case Op::Jump: next(in.x); break;
                case Op::Split: {
                    Thread other = t;
                    other.pc = in.y;
                    stack_.push_back(other);  // tried after x
                    next(in.x);
                    break;
                }
                case Op::Save:
                    t.slots[in.x] = at;
                    next(t.pc + 1);
                    break;
                case Op::LineStart:
                    if (at == 0 || byte(at - 1) == '\n' || (byte(at - 1) == '\r' && (at >= total_ || byte(at) != '\n')))
                        next(t.pc + 1);
                    break;
                case Op::LineEnd:
                    if (at >= total_ || byte(at) == '\r' || (byte(at) == '\n' && (at == 0 || byte(at - 1) != '\r')))
                        next(t.pc + 1);
                    break;
                case Op::WordEdge:
                case Op::NotWordEdge:
                    if ((wordBefore() != wordAfter()) == (in.op == Op::WordEdge)) next(t.pc + 1);
                    break;
                case Op::WholeStart:
                case Op::WholeEnd:
                    if (!wordBefore() || !wordAfter()) next(t.pc + 1);
                    break;
                default: into.list.push_back(t); break;
            }
        }
    }

    const TextProgram& program_;
    std::string_view text_;
    std::size_t base_, total_;
    std::uint64_t& steps_;
    std::vector<Thread> stack_;
};

constexpr std::size_t kWindowBytes = 16 * 1024;
// Read on each side of a window: a character before a place and after it, which may be of four bytes or "\r\n".
constexpr std::size_t kMargin = 16;

// The match an empty match must be followed from: one place further on.
std::size_t past(const TextBuffer& buffer, const TextMatch& m) {
    if (m.end > m.begin) return m.end;
    if (m.end >= buffer.size()) return buffer.size() + 1;
    const std::size_t line = buffer.line_of(m.end);
    const std::size_t start = buffer.line_start(line);
    const std::string_view text = buffer.line(line);
    if (m.end - start >= text.size()) return m.end + buffer.line_end(line).size() - (m.end - start - text.size());
    return start + text_edit::next_grapheme(text, m.end - start);
}

}  // namespace

Result<TextPattern> TextPattern::compile(const TextFindQuery& query) {
    if (query.pattern.empty()) return Error{"there is nothing to search for", "write what to find"};
    if (query.pattern.size() > kMaxPatternBytes)
        return Error{"the pattern has more than " + std::to_string(kMaxPatternBytes) + " bytes", "search for less"};
    auto program = std::make_shared<TextProgram>();
    program->caseless = !query.caseSensitive;
    program->regex = query.regex;
    Compiler compiler(query.pattern, *program);
    if (query.wholeWord) compiler.emit(Op::WholeStart);
    compiler.emit(Op::Save, 0);
    if (query.regex)
        compiler.expression();
    else
        compiler.literal();
    compiler.emit(Op::Save, 1);
    if (query.wholeWord) compiler.emit(Op::WholeEnd);
    compiler.emit(Op::Match);
    if (!compiler.error().empty()) return Error{compiler.error(), compiler.hint()};
    // A first character of one byte lets the search jump to where it is.
    for (const Instruction& in : program->code) {
        if (in.op == Op::Save || in.op == Op::WholeStart) continue;
        if (in.op == Op::Char && in.x < 0x80 && in.x != U'\n') {
            program->first = program->firstOther = int(in.x);
            if (program->caseless && in.x >= U'a' && in.x <= U'z') program->firstOther = int(in.x) - 32;
        }
        break;
    }
    TextPattern out;
    out.program_ = std::move(program);
    return out;
}

std::optional<TextMatch> TextPattern::find(std::string_view text, std::size_t from, TextSearchBudget& budget) const {
    if (!program_ || from > text.size() || budget.out) return std::nullopt;
    Run run;
    run.start(*program_, from);
    Machine machine(*program_, text, 0, text.size(), budget.steps);
    if (!machine.feed(run, text.size())) budget.out = true;
    if (budget.out) return std::nullopt;
    return run.found;
}

// ---- A scan of a buffer in slices ------------------------------------------------------------------------------------

struct TextScan::State {
    std::shared_ptr<const TextProgram> program;
    Run run;
    std::size_t from = 0;
    std::uint64_t revision = 0;
    bool started = false;
    // A copy of the text from windowBase on, kept from match to match: the places [windowAt, windowStop) are read in it.
    std::string window;
    std::size_t windowBase = 0, windowAt = 0, windowStop = 0;
    std::uint64_t windowRevision = 0;
};

TextScan::TextScan(const TextPattern& pattern, std::size_t from) : state_(std::make_unique<State>()) {
    state_->program = pattern.program_;
    state_->from = from;
}

TextScan::~TextScan() = default;
TextScan::TextScan(TextScan&&) noexcept = default;
TextScan& TextScan::operator=(TextScan&&) noexcept = default;

void TextScan::restart(std::size_t from) {
    state_->from = from;
    state_->started = false;
    state_->run.found.reset();
}

bool TextScan::step(const TextBuffer& buffer, std::uint64_t& steps) {
    State& s = *state_;
    const std::size_t total = buffer.size();
    if (!s.program || s.from > total) return true;
    // A text that changed under the scan is scanned again.
    if (!s.started || s.revision != buffer.revision()) {
        s.run.start(*s.program, s.from);
        s.revision = buffer.revision();
        s.started = true;
        // Clearing what a run keeps costs as much as the program is long.
        spend(steps, 1 + s.program->code.size() / 64);
    }
    // Every turn reads a place or copies a window, and a copy costs steps: the loop ends.
    while (steps > 0) {
        if (s.windowRevision != s.revision || s.run.at < s.windowAt ||
            (s.run.at >= s.windowStop && s.windowStop < total)) {
            s.windowAt = s.run.at;
            s.windowBase = s.run.at - std::min(s.run.at, kMargin);
            s.windowStop = s.run.at + std::min(total - s.run.at, kWindowBytes);
            s.window = buffer.slice(s.windowBase, s.windowStop + std::min(total - s.windowStop, kMargin));
            s.windowRevision = s.revision;
            spend(steps, 1 + s.window.size() / 64);
            if (steps == 0) break;  // the window is there for the next call
        }
        Machine machine(*s.program, s.window, s.windowBase, total, steps);
        if (machine.feed(s.run, s.windowStop)) return true;
    }
    return false;
}

const std::optional<TextMatch>& TextScan::match() const { return state_->run.found; }

// ---- Find and replace on an editor ----------------------------------------------------------------------------------

void TextFinder::find(const TextPattern& pattern, const TextEditor& editor, bool backwards, std::uint64_t steps) {
    pattern_ = pattern;
    const TextCaret& caret = editor.caret();
    mode_ = backwards ? Mode::Previous : Mode::Next;
    anchor_ = backwards ? caret.begin() : caret.end();
    emptyAt_ = caret.empty() ? caret.head : std::string::npos;
    scan_.emplace(*pattern_, backwards ? 0 : anchor_);
    wrapped_ = false;
    last_.reset();
    before_.reset();
    start(steps);
}

void TextFinder::replace_all(const TextPattern& pattern, std::string replacement, std::uint64_t steps) {
    pattern_ = pattern;
    replacement_ = std::move(replacement);
    mode_ = Mode::ReplaceAll;
    matches_.clear();
    scan_.emplace(*pattern_, 0);
    start(steps);
}

void TextFinder::start(std::uint64_t steps) {
    state_ = TextFind::Busy;
    left_ = budget_ = steps;
    pass_ = wasted_ = 0;
    replaced_ = 0;
    revision_ = 0;
}

void TextFinder::cancel() {
    scan_.reset();
    matches_.clear();
    state_ = TextFind::Idle;
}

TextFind TextFinder::finish(TextFind state) {
    scan_.reset();
    matches_.clear();
    return state_ = state;
}

TextFind TextFinder::step(TextEditor& editor, std::uint64_t slice) {
    if (state_ != TextFind::Busy || !scan_) return state_;
    const TextBuffer& buffer = editor.buffer();
    // The places found so far are no good once the text changes.
    if (revision_ != 0 && revision_ != buffer.revision()) {
        matches_.clear();
        last_.reset();
        before_.reset();
        wasted_ += pass_;
        pass_ = 0;
        scan_->restart(mode_ == Mode::Next && !wrapped_ ? std::min(anchor_, buffer.size()) : 0);
    }
    revision_ = buffer.revision();
    std::uint64_t steps = std::min(slice, left_);
    const std::uint64_t given = steps;
    while (steps > 0) {
        if (!scan_->step(buffer, steps)) break;
        const std::optional<TextMatch> m = scan_->match();
        if (mode_ == Mode::Next) {
            // An empty match where the caret already is would never move on.
            if (m && m->begin == m->end && m->begin == emptyAt_ && !wrapped_ && m->begin < buffer.size()) {
                scan_->restart(past(buffer, *m));
                continue;
            }
            if (m) {
                editor.select(m->begin, m->end);
                return finish(TextFind::Found);
            }
            if (wrapped_) return finish(TextFind::NotFound);
            wrapped_ = true;
            scan_->restart(0);
            continue;
        }
        // Past the caret with a match behind it, "previous" has its answer.
        if (m && !(mode_ == Mode::Previous && m->begin >= anchor_ && before_)) {
            if (mode_ == Mode::Previous) {
                if (m->begin < anchor_) before_ = m;
                last_ = m;
            } else {
                if (matches_.size() >= kMaxReplacements) return finish(TextFind::TooMany);
                matches_.push_back(*m);
            }
            const std::size_t next = past(buffer, *m);
            if (next <= buffer.size()) {
                scan_->restart(next);
                continue;
            }
        }
        // The text has been read to its end.
        if (mode_ == Mode::Previous) {
            const std::optional<TextMatch> found = before_ ? before_ : last_;
            if (!found) return finish(TextFind::NotFound);
            editor.select(found->begin, found->end);
            return finish(TextFind::Found);
        }
        if (matches_.empty()) return finish(TextFind::NotFound);
        std::vector<TextEdit> edits;
        edits.reserve(matches_.size());
        std::size_t total = 0;
        // What the pattern matched is only read when the replacement may ask for it.
        const bool reads = replacement_.find('$') != std::string::npos;
        for (const TextMatch& found : matches_) {
            // The groups are places of the whole text: read the piece the match covers and count from its start.
            TextMatch local = found;
            local.begin -= found.begin;
            local.end -= found.begin;
            for (auto& [a, b] : local.groups)
                if (b > a) a -= found.begin, b -= found.begin;
            const std::string piece = reads ? buffer.slice(found.begin, found.end) : std::string();
            edits.push_back({found.begin, found.end, pattern_->expand(piece, local, replacement_)});
            total += edits.back().text.size();
            if (total > TextBuffer::kMaxBytes) return finish(TextFind::TooMany);
        }
        const std::size_t count = edits.size();
        if (!editor.replace(std::move(edits))) return finish(TextFind::NotFound);
        replaced_ = count;
        return finish(TextFind::Replaced);
    }
    spend(left_, given - steps);
    pass_ += given - steps;
    // Most of the steps lost to changes: it is not the pattern that is to blame.
    if (left_ == 0) return finish(wasted_ > budget_ / 2 ? TextFind::Changed : TextFind::OutOfSteps);
    return state_;
}

std::string TextPattern::expand(std::string_view text, const TextMatch& match, std::string_view replacement) const {
    if (!program_ || !program_->regex) return std::string(replacement);
    std::string out;
    for (std::size_t i = 0; i < replacement.size(); ++i) {
        const char c = replacement[i];
        const char next = i + 1 < replacement.size() ? replacement[i + 1] : '\0';
        if (c == '$' && next >= '0' && next <= '9') {
            const auto [a, b] =
                next == '0' ? std::make_pair(match.begin, match.end) : match.groups[std::size_t(next - '1')];
            if (a <= b && b <= text.size()) out += text.substr(a, b - a);
            ++i;
        } else if (c == '$' && next == '$') {
            out += '$';
            ++i;
        } else if (c == '\\' && (next == 'n' || next == 't' || next == '\\')) {
            out += next == 'n' ? '\n' : next == 't' ? '\t' : '\\';
            ++i;
        } else {
            out += c;
        }
    }
    return out;
}

std::vector<TextMatch> find_all(const TextPattern& pattern, std::string_view text, std::size_t limit,
                                TextSearchBudget& budget) {
    std::vector<TextMatch> out;
    std::size_t from = 0;
    while (out.size() < limit) {
        const std::optional<TextMatch> m = pattern.find(text, from, budget);
        if (!m) break;
        out.push_back(*m);
        from = m->end;
        // An empty match: the next one starts past it.
        if (m->end == m->begin) {
            if (from >= text.size()) break;
            from = unit_at(text, from).next;
        }
    }
    return out;
}

namespace {

TextFind run_to_the_end(TextFinder& finder, TextEditor& editor, TextSearchBudget& budget) {
    TextFind state = TextFind::Busy;
    while (state == TextFind::Busy && budget.steps > 0) {
        const std::uint64_t slice = std::min<std::uint64_t>(budget.steps, TextFinder::kSliceSteps);
        budget.steps -= slice;
        state = finder.step(editor, slice);
    }
    if (state == TextFind::Busy || state == TextFind::OutOfSteps) budget.out = true;
    return state;
}

}  // namespace

bool find_next(TextEditor& editor, const TextPattern& pattern, bool backwards, TextSearchBudget& budget) {
    TextFinder finder;
    finder.find(pattern, editor, backwards);
    return run_to_the_end(finder, editor, budget) == TextFind::Found;
}

bool replace_current(TextEditor& editor, const TextPattern& pattern, std::string_view replacement,
                     TextSearchBudget& budget) {
    const bool done = replace_selection(editor, pattern, replacement, budget);
    find_next(editor, pattern, false, budget);
    return done;
}

bool replace_selection(TextEditor& editor, const TextPattern& pattern, std::string_view replacement,
                       TextSearchBudget& budget) {
    const TextCaret caret = editor.caret();
    const TextBuffer& buffer = editor.buffer();
    // The lines around the selection say whether it is a match ("^", "\b" and the like look past it).
    const std::size_t first = buffer.line_of(caret.begin()), last = buffer.line_of(caret.end());
    const std::size_t base = buffer.line_start(first > 0 ? first - 1 : 0);
    const std::size_t after = std::min(last + 1, buffer.line_count() - 1);
    const std::string window = buffer.slice(base, buffer.line_stop(after));
    const std::optional<TextMatch> m = pattern.find(window, caret.begin() - base, budget);
    if (!m || m->begin != caret.begin() - base || m->end != caret.end() - base) return false;
    if (!editor.replace({{caret.begin(), caret.end(), pattern.expand(window, *m, replacement)}})) return false;
    editor.set_caret(editor.caret().end());  // past what was written
    return true;
}

std::size_t replace_all(TextEditor& editor, const TextPattern& pattern, std::string_view replacement,
                        TextSearchBudget& budget) {
    TextFinder finder;
    finder.replace_all(pattern, std::string(replacement));
    return run_to_the_end(finder, editor, budget) == TextFind::Replaced ? finder.replaced() : 0;
}

}  // namespace fa::toolui
