// CSV text (RFC 4180) with our own reader and writer: quoted fields, embedded line breaks and quotes, CRLF, LF and lone CR line
// ends, a UTF-8 byte order mark, the delimiters Excel and LibreOffice use (",", ";" and a tab), and errors that name the line and
// the column. No dependencies: the translators' sheets (fa_tooling), the data tables (`data.import_csv` / `data.export_csv`,
// fa_authoring) and any tool read and write CSV through these four functions, so a quoting rule is fixed in one place.
//
//   parse_csv(text, options)     text -> rows of cells (each row remembers the line it started on)
//   detect_csv_delimiter(text)   the delimiter the first line uses most outside quotes
//   csv_field(cell, delimiter)   one cell, in quotes when it needs them
//   csv_row(cells, delimiter)    one row with its line end
//   format_csv(rows, options)    rows -> text (a byte order mark and CRLF by default, what spreadsheets expect)
//
// Everything is deterministic and locale-free: a cell is the bytes between the delimiters, never converted.
#pragma once

#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa {

struct CsvOptions {
    // The delimiter. '\0' = find it in the first line (detect_csv_delimiter); a file with no delimiter in its first line is ",".
    char delimiter = ',';
    // A row with no characters at all (or one empty cell) is not a row: it is dropped. False keeps it as a row of one empty cell.
    bool skipBlankRows = true;
    // False (the default): lenient like spreadsheets, a quote inside an unquoted cell and text after a closing quote are kept as
    // they are. True: both are errors, so a file a program wrote badly is found, not guessed at.
    bool strict = false;
    // The line end format_csv writes, and whether it starts with a UTF-8 byte order mark (Excel needs it to read UTF-8).
    std::string_view lineEnd = "\r\n";
    bool bom = true;
};

// One problem: where (1-based line and column, the column counted in characters), what is wrong and how to fix it.
struct CsvIssue {
    int line = 0;
    int column = 0;
    std::string message;
    std::string hint;
};

// "line L, column C: <message> <hint>"
std::string csv_issue_text(const CsvIssue& issue);

struct CsvRow {
    std::vector<std::string> cells;
    int line = 0;  // the line of the file the row starts on (a quoted cell can hold line breaks, so rows may span lines)
};

struct CsvParsed {
    std::vector<CsvRow> rows;
    char delimiter = ',';  // the one used (detected when CsvOptions.delimiter was '\0')
    bool bom = false;      // the text started with a byte order mark
};

// Reads `text`. A quoted cell that never ends is always an error (the issue points at its opening quote); the two lenient cases
// above are errors in strict mode. `issue`, when given, receives the structured problem of a failure (line, column, text).
Result<CsvParsed> parse_csv(std::string_view text, const CsvOptions& options = {}, CsvIssue* issue = nullptr);

// ',' ';' or '\t': the one used most outside quotes in the first line of `text`, ',' when the line has none. A BOM is skipped.
char detect_csv_delimiter(std::string_view text);

// `cell` as a CSV cell: in double quotes (a quote written twice) when it holds the delimiter, a quote or a line break.
std::string csv_field(std::string_view cell, char delimiter = ',');
// The cells of one row joined by `delimiter`, then `lineEnd`.
std::string csv_row(std::span<const std::string> cells, char delimiter = ',', std::string_view lineEnd = "\r\n");
// Every row, in order; starts with a byte order mark when `options.bom`.
std::string format_csv(std::span<const std::vector<std::string>> rows, const CsvOptions& options = {});

}  // namespace fa
