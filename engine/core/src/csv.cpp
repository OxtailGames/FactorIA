#include "fa/core/csv.h"

#include <algorithm>

namespace fa {

namespace {

constexpr std::string_view kBom = "\xEF\xBB\xBF";

// Characters between `from` and `to` of `text` (a UTF-8 continuation byte is not a character of its own).
int count_chars(std::string_view text, std::size_t from, std::size_t to) {
    int n = 0;
    for (std::size_t i = from; i < to && i < text.size(); ++i)
        n += (static_cast<unsigned char>(text[i]) & 0xC0) != 0x80;
    return n;
}

}  // namespace

std::string csv_issue_text(const CsvIssue& issue) {
    std::string out =
        "line " + std::to_string(issue.line) + ", column " + std::to_string(issue.column) + ": " + issue.message;
    if (!issue.hint.empty()) out += " " + issue.hint;
    return out;
}

char detect_csv_delimiter(std::string_view text) {
    if (text.substr(0, kBom.size()) == kBom) text.remove_prefix(kBom.size());
    std::size_t counts[3] = {0, 0, 0};
    constexpr char kDelimiters[3] = {',', ';', '\t'};
    bool inQuotes = false;
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        if (c == '"') {
            inQuotes = !inQuotes;
        } else if (!inQuotes) {
            if (c == '\n' || c == '\r') break;
            for (int d = 0; d < 3; ++d) counts[d] += c == kDelimiters[d];
        }
    }
    const int best = int(std::max_element(counts, counts + 3) - counts);
    return counts[best] > 0 ? kDelimiters[best] : ',';
}

Result<CsvParsed> parse_csv(std::string_view text, const CsvOptions& options, CsvIssue* issueOut) {
    CsvParsed out;
    if (text.substr(0, kBom.size()) == kBom) {
        text.remove_prefix(kBom.size());
        out.bom = true;
    }
    out.delimiter = options.delimiter != '\0' ? options.delimiter : detect_csv_delimiter(text);
    const char delimiter = out.delimiter;

    int line = 1;
    std::size_t lineStart = 0;  // byte offset where the current line starts (for columns)
    CsvRow row;
    row.line = 1;
    std::string field;
    bool quoted = false;               // the cell being read started with a quote
    bool inQuotes = false;             // inside the quotes right now
    int openLine = 0, openColumn = 0;  // where the quote that is open began

    const auto fail = [&](int atLine, int atColumn, std::string message, std::string hint) -> Result<CsvParsed> {
        CsvIssue issue{atLine, atColumn, std::move(message), std::move(hint)};
        if (issueOut) *issueOut = issue;
        return make_error(csv_issue_text(issue));
    };
    const auto end_field = [&] {
        row.cells.push_back(std::move(field));
        field.clear();
        quoted = false;
    };
    const auto end_row = [&] {
        const bool wasQuoted = quoted;  // a row of one cell written "" is an empty text, not a blank line
        end_field();
        const bool blank = !wasQuoted && row.cells.size() == 1 && row.cells[0].empty();
        if (!(blank && options.skipBlankRows)) out.rows.push_back(std::move(row));
        row = CsvRow{};
    };
    const auto new_line = [&](std::size_t nextStart) {
        ++line;
        lineStart = nextStart;
    };

    for (std::size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        // The column is only needed to open a quote or to report an error: counting it per character would be quadratic on a long line.
        const auto column = [&] { return count_chars(text, lineStart, i) + 1; };
        if (inQuotes) {
            if (c == '"') {
                if (i + 1 < text.size() && text[i + 1] == '"') {
                    field += '"';
                    ++i;
                } else {
                    inQuotes = false;
                }
            } else {
                if (c == '\n') {
                    new_line(i + 1);
                } else if (c == '\r' && !(i + 1 < text.size() && text[i + 1] == '\n')) {
                    new_line(i + 1);
                }
                field += c;
            }
        } else if (c == '"' && field.empty() && !quoted) {
            inQuotes = quoted = true;
            openLine = line;
            openColumn = column();
        } else if (c == delimiter) {
            end_field();
        } else if (c == '\r' || c == '\n') {
            if (c == '\r' && i + 1 < text.size() && text[i + 1] == '\n') ++i;
            end_row();
            new_line(i + 1);
            row.line = line;
        } else {
            if (options.strict && c == '"')
                return fail(line, column(), "a quote inside a cell that does not start with one",
                            "A cell with a quote in it goes in double quotes, and the quote is written twice (\"\").");
            if (options.strict && quoted)
                return fail(
                    line, column(), "text after the closing quote of a cell",
                    "After the closing quote comes a delimiter or the end of the row. A quote inside the cell is "
                    "written twice (\"\").");
            field += c;
        }
    }
    if (inQuotes)
        return fail(openLine, openColumn, "a quoted cell never ends",
                    "A text with a line break or the delimiter goes in double quotes, and a quote inside it is written "
                    "twice (\"\"). Check the closing quote of this cell.");
    if (!field.empty() || !row.cells.empty() || quoted) end_row();
    return out;
}

std::string csv_field(std::string_view cell, char delimiter) {
    if (cell.find_first_of(std::string("\"\r\n") + delimiter) == std::string_view::npos) return std::string(cell);
    std::string out = "\"";
    for (const char c : cell) {
        if (c == '"') out += '"';
        out += c;
    }
    return out + "\"";
}

std::string csv_row(std::span<const std::string> cells, char delimiter, std::string_view lineEnd) {
    std::string out;
    // A row of one empty cell would be an empty line, which a reader skips as blank: write the empty text in quotes.
    if (cells.size() == 1 && cells[0].empty()) return std::string("\"\"") + std::string(lineEnd);
    for (std::size_t i = 0; i < cells.size(); ++i) {
        if (i) out += delimiter;
        out += csv_field(cells[i], delimiter);
    }
    out += lineEnd;
    return out;
}

std::string format_csv(std::span<const std::vector<std::string>> rows, const CsvOptions& options) {
    const char delimiter = options.delimiter != '\0' ? options.delimiter : ',';
    std::string out;
    if (options.bom) out += kBom;
    for (const std::vector<std::string>& r : rows) out += csv_row(r, delimiter, options.lineEnd);
    return out;
}

}  // namespace fa
