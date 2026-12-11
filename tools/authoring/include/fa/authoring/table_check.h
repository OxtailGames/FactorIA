// The checks of the data tables of a project (docs/DATA_TABLES.md, "Checks"), shared by the commands data.* and by project.validate
// (tools/common/src/validate_table_docs.cpp) and the export: what parse_table finds in each file, what needs the other tables
// (a `row` cell whose row is missing, a table that does not exist: validate_table), the files an `asset` cell names (they must
// exist and be of the column's kind), and what only the whole project can see: two files with one stem or two tables with one name.
//
// Everything is read through fa::fs, so the project is the one fa::fs points at (the engine's project folder, or the folder a
// ProjectRootScope sets). Nothing is written.
#pragma once

#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/table.h"

namespace fa {

struct TableProjectIssue {
    std::string file;
    std::string pointer;  // JSON pointer inside the file ("" for the whole file)
    std::string row;      // the row id, "" when not in one row
    std::string column;   // the column name, "" when not in one column
    bool error = true;
    std::string
        code;  // parse_table's and validate_table's codes plus "bad-json", "unreadable", "stem-collision", "duplicate-name",
               // "asset-kind" (a warning when the file's kind is not known)
    std::string message;
    std::string hint;
};

struct TableProjectCheck {
    std::vector<std::string> files;  // the files that were checked, sorted
    std::vector<TableProjectIssue> issues;
    int errorCount() const;
    int warningCount() const;
};

// One table file read: the text, the JSON and, when it is a valid table, the document. `issues` has every problem of the file
// itself (not the ones that need other tables).
struct TableFile {
    std::string path;
    std::string text;
    Json json;
    std::shared_ptr<const TableDoc> doc;  // null when the file has errors
    std::vector<TableIssue> issues;
    bool readable = false;
};
TableFile read_table_file(const std::string& path);

// The stem of a table file name: "assets/data/items.table.json" -> "items".
std::string table_stem(const std::string& path);

// Every file of the project under assets/ that ends in .table.json (any case), sorted.
std::vector<std::string> list_table_files();

// The file of the table called `stem`. `error` and `hint` are set when there is none (with "did you mean") or when two files have
// that stem (both are named).
struct TableFileLookup {
    std::string path;
    std::string error;
    std::string hint;
};
TableFileLookup find_table_file(const std::string& stem);

// Checks the files in `only` (project paths), or every table of the project when `only` is empty. The other tables are always
// read, so `row` references are checked against all of them.
TableProjectCheck check_table_project(const std::vector<std::string>& only = {});

}  // namespace fa
