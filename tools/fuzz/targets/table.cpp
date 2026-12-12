// The data table reader (docs/DATA_TABLES.md): parse_table on a JSON document, and table_from_csv on CSV text against the schema
// of a small table. Input: byte 0 picks the reader (even: the document, odd: CSV against the fixed schema), the rest is the text.
// Properties: a reader that says no gives a message; a document that parses prints and parses again to the same printed text; every
// cell of a parsed table reads (an error names the cell, never crashes); the checks that need other tables never throw.
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>

#include "fa/core/json.h"
#include "fa/scene/table.h"
#include "fuzz_support.h"

namespace {

const fa::TableDoc& schema() {
    static const std::shared_ptr<const fa::TableDoc> doc = [] {
        auto json = fa::parse_json(
            R"({"format": 1, "name": "t", "columns": [{"name": "id", "type": "id"}, {"name": "n", "type": "int", "min": 0, "max": 99, "default": 1},
            {"name": "w", "type": "number", "default": 0}, {"name": "b", "type": "bool"}, {"name": "e", "type": "enum", "values": ["a", "b"]},
            {"name": "c", "type": "color"}, {"name": "s", "type": "text", "localized": true}, {"name": "l", "type": "list", "of": {"type": "text"}},
            {"name": "x", "type": "computed", "result": "number", "expr": "n * 2"}], "rows": []})",
            "schema.json");
        return *fa::parse_table(*json, "fuzz.table.json");
    }();
    return *doc;
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size == 0) return 0;
    const std::string_view text = fa::fuzz::as_text(data + 1, size - 1);
    if (data[0] & 1) {
        auto rows = fa::table_from_csv(schema(), text, "fuzz.csv");
        if (!rows.ok() && rows.error().message.empty()) fa::fuzz::fail("table_from_csv failed without saying why");
        return 0;
    }
    auto json = fa::parse_json(std::string(text), "fuzz.json");
    if (!json.ok()) return 0;
    std::vector<fa::TableIssue> issues;
    auto doc = fa::parse_table(*json, "fuzz.table.json", &issues);
    if (!doc.ok()) {
        if (doc.error().message.empty() || issues.empty()) fa::fuzz::fail("parse_table failed without saying why");
        return 0;
    }
    const fa::TableDoc& d = **doc;
    const fa::TableSet none;
    (void)fa::validate_table(d, none, [](const std::string&) { return false; });
    for (const fa::TableRow& row : d.rows) (void)fa::table_row_json(d, row, none);
    (void)fa::table_to_csv(d, true);
    const std::string printed = fa::print_table(d);
    auto again = fa::parse_json(printed, "printed.json");
    if (!again.ok()) fa::fuzz::fail("a printed table is not JSON");
    auto reparsed = fa::parse_table(*again, "fuzz.table.json");
    if (!reparsed.ok()) fa::fuzz::fail("a table that parsed does not parse again from print_table");
    if (fa::print_table(**reparsed) != printed) fa::fuzz::fail("a table changed when printed and parsed again");
    return 0;
}
