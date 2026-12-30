#include "log_model.h"

#include <algorithm>
#include <charconv>
#include <chrono>
#include <cctype>
#include <cstdio>
#include <functional>

namespace fa::editor {
namespace {

constexpr std::size_t kMaxJsonDepth = 256;
constexpr std::size_t kTipBytes = 600;

// Past this many lines dropped at once, the rows are made again instead of being brought up to date line by line.
constexpr std::uint64_t kDropByLine = 16384;

char lower_ascii(char c) { return c >= 'A' && c <= 'Z' ? char(c + 32) : c; }

bool holds_text(std::string_view hay, std::string_view lowerNeedle) {
    return std::search(hay.begin(), hay.end(), lowerNeedle.begin(), lowerNeedle.end(),
                       [](char a, char b) { return lower_ascii(a) == b; }) != hay.end();
}

bool same_line(const LogEntry& a, const LogEntry& b) {
    return a.level == b.level && a.category == b.category && a.message == b.message;
}

std::size_t line_hash(const LogEntry& e) {
    const std::hash<std::string_view> h;
    return h(e.message) * 31 + h(e.category) * 7 + std::size_t(e.level);
}

bool path_char(char c) {
    const auto u = static_cast<unsigned char>(c);
    return u >= 0x80 || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' ||
           c == '.' || c == '/' || c == '-' || c == '@' || c == '\\';
}

bool source_extension(std::string_view file) {
    const std::size_t dot = file.rfind('.');
    if (dot == std::string_view::npos || dot == 0) return false;
    std::string ext(file.substr(dot + 1));
    for (char& c : ext) c = lower_ascii(c);
    return ext == "js" || ext == "mjs" || ext == "ts" || ext == "json" || ext == "glsl" || ext == "svg" || ext == "txt";
}

// The digits at `at`, at most 9 of them (0: none).
int number_at(std::string_view text, std::size_t& at) {
    int value = 0;
    std::size_t digits = 0;
    while (at < text.size() && text[at] >= '0' && text[at] <= '9' && digits < 9) {
        value = value * 10 + (text[at] - '0');
        ++at;
        ++digits;
    }
    return value;
}

}  // namespace

LogLocation log_location(std::string_view message) {
    LogLocation out;
    // The first path followed by ":line" or "#/". Only the start of a long message is read.
    const std::string_view text = message.substr(0, 4096);
    for (std::size_t i = 1; i + 1 < text.size() && out.file.empty(); ++i) {
        const bool colon = text[i] == ':' && text[i + 1] >= '0' && text[i + 1] <= '9';
        const bool hash = text[i] == '#' && text[i + 1] == '/';
        if (!colon && !hash) continue;
        std::size_t start = i;
        while (start > 0 && path_char(text[start - 1])) --start;
        const std::string_view file = text.substr(start, i - start);
        if (!source_extension(file)) continue;
        out.file = std::string(file);
        if (colon) {
            std::size_t at = i + 1;
            out.line = number_at(text, at);
            if (at + 1 < text.size() && text[at] == ':') {
                ++at;
                out.column = number_at(text, at);
            }
        } else {
            std::size_t end = i + 1;
            while (end < text.size() && text[end] != ' ' && text[end] != '\n' && text[end] != ':') ++end;
            out.pointer = std::string(text.substr(i + 1, end - i - 1));
        }
    }
    for (const std::string_view word : {std::string_view("entity '"), std::string_view("Entity '")}) {
        const std::size_t at = text.find(word);
        if (at == std::string_view::npos) continue;
        const std::size_t from = at + word.size();
        const std::size_t end = text.find('\'', from);
        if (end == std::string_view::npos || end == from || end - from > 256) continue;
        out.entity = std::string(text.substr(from, end - from));
        break;
    }
    return out;
}

std::string log_suggestion(std::string_view message) {
    const std::string_view text = message.substr(0, 8192);
    const std::string_view needle = "did you mean";
    const auto it = std::search(text.begin(), text.end(), needle.begin(), needle.end(),
                                [](char a, char b) { return lower_ascii(a) == b; });
    if (it == text.end()) return {};
    const std::size_t from = std::size_t(it - text.begin());
    std::size_t end = from;
    while (end < text.size() && text[end] != '\n' && text[end] != '?') ++end;
    if (end < text.size() && text[end] == '?') ++end;
    std::string out(text.substr(from, end - from));
    out[0] = 'D';
    return out;
}

int json_pointer_line(std::string_view text, std::string_view pointer) {
    if (pointer.starts_with('#')) pointer.remove_prefix(1);
    std::vector<std::string> wanted;
    while (pointer.starts_with('/') && wanted.size() < kMaxJsonDepth) {
        pointer.remove_prefix(1);
        const std::size_t end = std::min(pointer.find('/'), pointer.size());
        std::string token;
        for (std::size_t i = 0; i < end; ++i) {
            const bool escape = pointer[i] == '~' && i + 1 < end && (pointer[i + 1] == '0' || pointer[i + 1] == '1');
            token += escape ? (pointer[++i] == '1' ? '/' : '~') : pointer[i];
        }
        wanted.push_back(std::move(token));
        pointer.remove_prefix(end);
    }
    struct Frame {
        bool array = false;
        bool onPath = false;  // the pointer goes through it
        bool value = false;   // what comes next is a value
        std::size_t index = 0;
        std::string key;
    };
    // Only a document: an object or a list, after any comments.
    std::size_t first = 0;
    while (first < text.size()) {
        if (std::isspace(static_cast<unsigned char>(text[first])))
            ++first;
        else if (text.substr(first).starts_with("//"))
            first = std::min(text.find('\n', first), text.size());
        else
            break;
    }
    if (first >= text.size() || (text[first] != '{' && text[first] != '[')) return 0;
    std::vector<Frame> stack;
    int line = 1, best = 0;
    std::size_t depth = 0;  // tokens of the pointer matched by `best`
    // A value begins here: true when the pointer goes through it.
    const auto begins = [&]() {
        if (stack.empty()) {
            if (best == 0) best = line;
            return true;
        }
        Frame& in = stack.back();
        in.value = false;
        const std::size_t level = stack.size();
        if (!in.onPath || level > wanted.size()) return false;
        if (wanted[level - 1] != (in.array ? std::to_string(in.index) : in.key)) return false;
        if (level > depth) depth = level, best = line;
        return true;
    };
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        if (c == '\n') {
            ++line;
        } else if (c == '/' && i + 1 < text.size() && text[i + 1] == '/') {  // a comment of a hand-written file
            while (i + 1 < text.size() && text[i + 1] != '\n') ++i;
        } else if (c == '"') {
            const bool value = stack.empty() || stack.back().value;
            if (value) begins();
            std::string read;
            for (++i; i < text.size() && text[i] != '"'; ++i) {
                if (text[i] == '\\' && i + 1 < text.size()) ++i;
                if (text[i] == '\n') ++line;
                read += text[i];
            }
            if (!value && !stack.back().array) stack.back().key = std::move(read);
        } else if (c == '{' || c == '[') {
            const bool on = begins();
            if (stack.size() >= kMaxJsonDepth) break;
            stack.push_back({c == '[', on, c == '[', 0, {}});
        } else if (c == '}' || c == ']') {
            if (stack.empty()) break;
            stack.pop_back();
        } else if (c == ':') {
            if (!stack.empty()) stack.back().value = true;
        } else if (c == ',') {
            if (!stack.empty() && stack.back().array) {
                ++stack.back().index;
                stack.back().value = true;
            }
        } else if (c != ' ' && c != '\t' && c != '\r') {  // a number, true, false, null
            if (stack.empty() || stack.back().value) begins();
        }
    }
    return best;
}

std::uint64_t LogRows::oldest() const { return segments_.empty() ? 0 : segments_.front().first; }

std::size_t LogRows::kept() const { return segments_.empty() ? 0 : std::size_t(last_ - segments_.front().first + 1); }

const LogEntry* LogRows::line(std::uint64_t seq) const {
    if (segments_.empty() || seq < segments_.front().first || seq > last_) return nullptr;
    auto it = std::upper_bound(segments_.begin(), segments_.end(), seq,
                               [](std::uint64_t value, const Segment& s) { return value < s.first; });
    --it;
    return it->lines + (seq - it->first);
}

void LogRows::release() {
    segments_.clear();
    rows_.clear();
    groups_.clear();
    older_ = 0;
    last_ = 0;  // seen() asks the history for all of it again
    next_ = 1;
    ++revision_;
}

void LogRows::restart() {
    rows_.clear();
    groups_.clear();
    appended_ = 0;
    live_ = last_;
    if (query_.join == LogJoin::All) {
        next_ = segments_.empty() ? last_ + 1 : segments_.front().first;
        older_ = 0;
    } else {
        next_ = last_ + 1;
        older_ = segments_.empty() ? 0 : last_;
    }
    ++revision_;
}

void LogRows::set_query(const LogQuery& query) {
    if (query == query_) return;
    query_ = query;
    needle_ = query.text;
    for (char& c : needle_) c = lower_ascii(c);
    restart();
}

void LogRows::take(const LogHistory& history, std::vector<LogSpan> spans) {
    errors_ = history.errors;
    bool again = false;
    if (history.clears != clears_) {
        clears_ = history.clears;
        categories_.clear();
        segments_.clear();
        again = true;
    }
    if (!segments_.empty() && (history.first == 0 || history.first > segments_.front().first)) {
        if (history.first == 0 || history.first > last_ || history.first - segments_.front().first > kDropByLine) {
            segments_.clear();
            again = true;
        } else {
            drop_before(history.first);
        }
    }
    const bool empty = segments_.empty();
    for (LogSpan& span : spans) {
        if (span.count == 0) continue;
        std::uint64_t first = span.lines[0].seq;
        if (!segments_.empty()) {
            if (first + span.count - 1 <= last_) continue;
            if (first <= last_) {
                const std::size_t skip = std::size_t(last_ - first + 1);
                span.lines += skip;
                span.count -= skip;
                first = last_ + 1;
            } else if (first != last_ + 1) {  // lines went by that were never taken
                segments_.clear();
                again = true;
            }
        }
        if (!segments_.empty() && segments_.back().keep == span.keep &&
            segments_.back().lines + segments_.back().count == span.lines) {
            segments_.back().count += span.count;
        } else {
            segments_.push_back({std::move(span.keep), span.lines, span.count, first});
        }
        last_ = first + span.count - 1;
    }
    if (again || (empty && !segments_.empty())) restart();
}

std::optional<std::size_t> LogRows::row_of_anchor(std::uint64_t anchor) const {
    const auto it = std::lower_bound(rows_.begin(), rows_.end(), anchor,
                                     [](const LogRow& r, std::uint64_t value) { return r.anchor < value; });
    if (it == rows_.end() || it->anchor != anchor) return std::nullopt;
    return std::size_t(it - rows_.begin());
}

void LogRows::drop_before(std::uint64_t first) {
    const std::uint64_t oldest = segments_.front().first;
    if (query_.join == LogJoin::All) {
        bool emptied = false;
        for (std::uint64_t seq = oldest; seq < std::min(first, next_); ++seq) {
            const LogEntry& e = *line(seq);
            if (!passes(e)) continue;
            const auto [from, to] = groups_.equal_range(line_hash(e));
            for (auto g = from; g != to; ++g) {
                const std::optional<std::size_t> i = row_of_anchor(g->second);
                if (!i || rows_[*i].count == 0 || !same_line(*line(rows_[*i].last), e)) continue;
                if (--rows_[*i].count == 0) {
                    groups_.erase(g);
                    emptied = true;
                }
                break;
            }
        }
        if (emptied) {
            std::erase_if(rows_, [](const LogRow& r) { return r.count == 0; });
            ++revision_;
        }
    } else {
        // The rows are made of the lines after older_: the dropped ones among them come off the oldest rows.
        for (std::uint64_t seq = std::max(oldest, older_ + 1); seq < std::min(first, next_); ++seq) {
            if (rows_.empty() || !passes(*line(seq))) continue;
            if (--rows_.front().count == 0) {
                rows_.pop_front();
                ++revision_;
            }
        }
        if (!rows_.empty()) rows_.front().first = std::max(rows_.front().first, first);
        if (older_ < first) older_ = 0;
    }
    next_ = std::max(next_, first);
    while (!segments_.empty() && segments_.front().first + segments_.front().count <= first) segments_.pop_front();
    // A segment that starts before `first` (not one of the history's blocks) keeps its newer lines.
    if (!segments_.empty() && segments_.front().first < first) {
        Segment& s = segments_.front();
        const std::size_t skip = std::size_t(first - s.first);
        s.lines += skip;
        s.count -= skip;
        s.first = first;
    }
}

bool LogRows::passes(const LogEntry& e) const {
    if (e.level < query_.level) return false;
    if (!query_.category.empty() && e.category != query_.category) return false;
    return needle_.empty() || holds_text(e.message, needle_) || holds_text(e.category, needle_);
}

void LogRows::add_newer(std::uint64_t seq) {
    const LogEntry& e = *line(seq);
    if (categories_.find(e.category) == categories_.end()) categories_.insert(e.category);
    if (!passes(e)) return;
    if (seq > live_) ++appended_;
    if (query_.join == LogJoin::InARow && !rows_.empty() && same_line(*line(rows_.back().last), e)) {
        rows_.back().last = seq;
        ++rows_.back().count;
        return;
    }
    if (query_.join == LogJoin::All) {
        const std::size_t hash = line_hash(e);
        const auto [from, to] = groups_.equal_range(hash);
        for (auto g = from; g != to; ++g) {
            const std::optional<std::size_t> i = row_of_anchor(g->second);
            if (!i || !same_line(*line(rows_[*i].last), e)) continue;
            rows_[*i].last = seq;
            ++rows_[*i].count;
            return;
        }
        groups_.emplace(hash, seq);
    }
    rows_.push_back({seq, seq, seq, 1});
    ++revision_;
}

void LogRows::add_older(std::uint64_t seq) {
    const LogEntry& e = *line(seq);
    if (categories_.find(e.category) == categories_.end()) categories_.insert(e.category);
    if (!passes(e)) return;
    if (query_.join == LogJoin::InARow && !rows_.empty() && same_line(*line(rows_.front().last), e)) {
        rows_.front().first = seq;
        ++rows_.front().count;
        return;
    }
    rows_.push_front({seq, seq, seq, 1});
    ++revision_;
}

bool LogRows::settled() const {
    return segments_.empty() || (next_ > last_ && (older_ == 0 || older_ < segments_.front().first));
}

bool LogRows::work(double seconds, std::size_t maxLines) {
    if (settled()) return true;
    const auto start = std::chrono::steady_clock::now();
    for (std::size_t done = 1; !settled(); ++done) {
        if (next_ <= last_)
            add_newer(next_++);
        else
            add_older(older_--);
        if (done >= maxLines) break;
        if (done % 128 == 0 &&
            std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count() >= seconds)
            break;
    }
    return settled();
}

std::optional<std::size_t> LogRows::index_of(std::string_view key) const {
    std::uint64_t anchor = 0;
    const auto [end, ec] = std::from_chars(key.data(), key.data() + key.size(), anchor);
    if (ec != std::errc() || end != key.data() + key.size()) return std::nullopt;
    return row_of_anchor(anchor);
}

std::string LogRows::text(std::size_t i) const {
    const std::string& message = shown(i).message;
    return message.substr(0, message.find('\n'));
}

std::string LogRows::when(const LogEntry& line, const std::string& format) {
    const std::string wall = log_wall_iso(line.wallMs);
    if (wall.empty()) return {};
    char seconds[32];
    std::snprintf(seconds, sizeof(seconds), "%.2f", line.time);
    std::string out = format;
    const auto put = [&out](std::string_view name, const std::string& value) {
        if (const std::size_t at = out.find(name); at != std::string::npos) out.replace(at, name.size(), value);
    };
    put("{date}", wall.substr(0, 10));
    put("{frame}", std::to_string(line.frame));
    put("{seconds}", seconds);
    return out;
}

std::string LogRows::tip(std::size_t i) const {
    const LogEntry& entry = shown(i);
    std::string out = when(entry, tipFormat);
    if (!out.empty()) out += '\n';
    std::size_t end = std::min(entry.message.size(), kTipBytes);
    while (end > 0 && end < entry.message.size() && (static_cast<unsigned char>(entry.message[end]) & 0xC0) == 0x80)
        --end;
    out.append(entry.message, 0, end);
    if (end < entry.message.size()) out += "...";
    return out;
}

std::string LogRows::text_of(const toolui::KeySet& keys, std::size_t maxBytes, std::size_t* left) const {
    std::string out;
    std::size_t missing = 0;
    for (std::size_t i = 0; i < rows_.size(); ++i) {
        if (!keys.contains(key(i))) continue;
        std::string line = format_log_line(shown(i));
        if (rows_[i].count > 1) line += " (x" + std::to_string(rows_[i].count) + ")";
        if (missing > 0 || out.size() + line.size() + 1 > maxBytes) {
            ++missing;
            continue;
        }
        out += line;
        out += '\n';
    }
    if (left) *left = missing;
    return out;
}

}  // namespace fa::editor
