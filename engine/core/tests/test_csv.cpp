#include <doctest.h>

#include "fa/core/csv.h"

using namespace fa;

namespace {

std::vector<std::vector<std::string>> cells_of(const CsvParsed& p) {
    std::vector<std::vector<std::string>> out;
    for (const CsvRow& r : p.rows) out.push_back(r.cells);
    return out;
}

using Rows = std::vector<std::vector<std::string>>;

}  // namespace

TEST_CASE("csv: plain rows, the last line with and without a line end") {
    auto a = parse_csv("id,name\n1,Ada\n2,Bo\n");
    REQUIRE(a.ok());
    CHECK(cells_of(*a) == Rows{{"id", "name"}, {"1", "Ada"}, {"2", "Bo"}});
    auto b = parse_csv("id,name\n1,Ada");
    REQUIRE(b.ok());
    CHECK(cells_of(*b) == Rows{{"id", "name"}, {"1", "Ada"}});
    CHECK(parse_csv("")->rows.empty());
    CHECK(parse_csv("\n\n")->rows.empty());
}

TEST_CASE("csv: quotes hold the delimiter, doubled quotes and line breaks") {
    auto r = parse_csv("a,\"b,c\",\"say \"\"hi\"\"\"\n\"two\nlines\",x,\"\"\n");
    REQUIRE(r.ok());
    CHECK(cells_of(*r) == Rows{{"a", "b,c", "say \"hi\""}, {"two\nlines", "x", ""}});
    CHECK(r->rows[0].line == 1);
    CHECK(r->rows[1].line == 2);
}

TEST_CASE("csv: CRLF, LF and a lone CR end a row; a CRLF inside quotes stays in the cell") {
    auto r = parse_csv("a,b\r\nc,d\re,f\n\"x\r\ny\",z\r\n");
    REQUIRE(r.ok());
    CHECK(cells_of(*r) == Rows{{"a", "b"}, {"c", "d"}, {"e", "f"}, {"x\r\ny", "z"}});
    CHECK(r->rows[3].line == 4);
}

TEST_CASE("csv: a byte order mark is skipped and reported") {
    auto r = parse_csv("\xEF\xBB\xBFid;name\n1;Ada\n", CsvOptions{.delimiter = '\0'});
    REQUIRE(r.ok());
    CHECK(r->bom);
    CHECK(r->delimiter == ';');
    CHECK(cells_of(*r) == Rows{{"id", "name"}, {"1", "Ada"}});
    CHECK_FALSE(parse_csv("a\n")->bom);
}

TEST_CASE("csv: the delimiter is found in the first line outside quotes") {
    CHECK(detect_csv_delimiter("a,b,c\n") == ',');
    CHECK(detect_csv_delimiter("a;b;c,d\n") == ';');
    CHECK(detect_csv_delimiter("a\tb\tc\n") == '\t');
    CHECK(detect_csv_delimiter("\"a;b;c\",d\n") == ',');
    CHECK(detect_csv_delimiter("single\nx;y;z\n") == ',');  // only the first line counts
    CHECK(detect_csv_delimiter("") == ',');
    auto r = parse_csv("a\tb\n1\t2\n", CsvOptions{.delimiter = '\0'});
    REQUIRE(r.ok());
    CHECK(cells_of(*r) == Rows{{"a", "b"}, {"1", "2"}});
}

TEST_CASE("csv: blank rows are dropped unless asked to keep them; empty cells stay") {
    auto r = parse_csv("a,b\n\n,\n\"\"\nc,d\n");
    REQUIRE(r.ok());
    // A row of one quoted empty text ("") is a row, not a blank line: that is how format_csv writes it.
    CHECK(cells_of(*r) == Rows{{"a", "b"}, {"", ""}, {""}, {"c", "d"}});
    CsvOptions keep;
    keep.skipBlankRows = false;
    auto k = parse_csv("a\n\nb\n", keep);
    REQUIRE(k.ok());
    CHECK(cells_of(*k) == Rows{{"a"}, {""}, {"b"}});
    auto trailing = parse_csv("a,\n");
    REQUIRE(trailing.ok());
    CHECK(cells_of(*trailing) == Rows{{"a", ""}});
}

TEST_CASE("csv: a quote that never closes is an error at its opening quote, with line and column") {
    CsvIssue issue;
    auto r = parse_csv("id,name\n1,\"Ada\n2,Bo\n", {}, &issue);
    REQUIRE_FALSE(r.ok());
    CHECK(issue.line == 2);
    CHECK(issue.column == 3);
    CHECK(issue.message.find("never ends") != std::string::npos);
    CHECK(r.error().message.find("line 2, column 3") != std::string::npos);
    // The column counts characters, not bytes.
    CHECK_FALSE(parse_csv("\xC3\xA9\xC3\xA9,\"x", {}, &issue).ok());
    CHECK(issue.column == 4);
}

TEST_CASE("csv: lenient by default, strict on request") {
    auto lenient = parse_csv("a\"b,\"c\"d\n");
    REQUIRE(lenient.ok());
    CHECK(cells_of(*lenient) == Rows{{"a\"b", "cd"}});
    CsvOptions strict;
    strict.strict = true;
    CsvIssue issue;
    CHECK_FALSE(parse_csv("ok\nab\"c\n", strict, &issue).ok());
    CHECK(issue.line == 2);
    CHECK(issue.column == 3);
    CHECK_FALSE(parse_csv("\"c\"d\n", strict, &issue).ok());
    CHECK(issue.column == 4);
    CHECK(parse_csv("\"a\"\"b\",\"c\"\n", strict).ok());
}

TEST_CASE("csv: cells are quoted only when they need it") {
    CHECK(csv_field("plain") == "plain");
    CHECK(csv_field("a,b") == "\"a,b\"");
    CHECK(csv_field("a;b", ';') == "\"a;b\"");
    CHECK(csv_field("a,b", ';') == "a,b");
    CHECK(csv_field("say \"hi\"") == "\"say \"\"hi\"\"\"");
    CHECK(csv_field("two\nlines") == "\"two\nlines\"");
    CHECK(csv_field("") == "");
    const std::vector<std::string> cells{"a", "b,c", ""};
    CHECK(csv_row(cells) == "a,\"b,c\",\r\n");
    CHECK(csv_row(cells, ',', "\n") == "a,\"b,c\",\n");
}

TEST_CASE("csv: format_csv starts with a byte order mark and round-trips through parse_csv") {
    const Rows rows{{"key", "text"}, {"a", "plain"}, {"b", "two\nlines, \"quoted\""}, {"c", ""}, {"d", " padded "}};
    const std::string text = format_csv(rows);
    CHECK(text.substr(0, 3) == "\xEF\xBB\xBF");
    CHECK(text.find("\r\n") != std::string::npos);
    auto back = parse_csv(text);
    REQUIRE(back.ok());
    CHECK(back->bom);
    CHECK(cells_of(*back) == rows);
    CsvOptions bare;
    bare.bom = false;
    bare.lineEnd = "\n";
    bare.delimiter = ';';
    CHECK(format_csv(Rows{{"a", "b;c"}}, bare) == "a;\"b;c\"\n");
}

TEST_CASE("csv: a row of one empty cell is written as \"\" and reads back as that row, not as a blank line") {
    const Rows rows{{"key"}, {""}, {"x"}};
    const std::string text = format_csv(rows);
    CHECK(text.find("\"\"\r\n") != std::string::npos);
    auto back = parse_csv(text);
    REQUIRE(back.ok());
    CHECK(cells_of(*back) == rows);
    // An unquoted empty line is still blank.
    auto blank = parse_csv("a\r\n\r\nb\r\n");
    REQUIRE(blank.ok());
    CHECK(blank->rows.size() == 2);
}

TEST_CASE("csv: a very long line is read in linear time, with the right column in an error") {
    const std::string cell(4 * 1024 * 1024, 'x');
    auto ok = parse_csv(cell + "," + cell + "\n");
    REQUIRE(ok.ok());
    REQUIRE(ok->rows.size() == 1);
    CHECK(ok->rows[0].cells.size() == 2);
    CsvIssue issue;
    CsvOptions strict;
    strict.strict = true;
    auto bad = parse_csv(cell + "a\"b", strict, &issue);
    REQUIRE_FALSE(bad.ok());
    CHECK(issue.line == 1);
    CHECK(issue.column == int(cell.size()) + 2);
    auto open = parse_csv(cell + ",\"never closed", {}, &issue);
    REQUIRE_FALSE(open.ok());
    CHECK(issue.column == int(cell.size()) + 2);
}
