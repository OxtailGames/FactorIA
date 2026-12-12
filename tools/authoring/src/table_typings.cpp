// The typed rows of the project's data tables for types/factoria.d.ts: see table_typings in fa/authoring/table_check.h.
#include <algorithm>
#include <map>

#include "fa/authoring/table_check.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

bool is_identifier(const std::string& s) {
    if (s.empty() || (s[0] >= '0' && s[0] <= '9')) return false;
    for (char c : s)
        if (!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_')) return false;
    return true;
}

std::string key_text(const std::string& name) { return is_identifier(name) ? name : Json(name).dump(); }

// A comment body that cannot end the comment early or continue on a line of its own.
std::string comment_text(const std::string& text) {
    std::string out;
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char c = text[i];
        if (c == '\r') continue;
        if (c == '\n') {
            out += ' ';
        } else if (c == '*' && i + 1 < text.size() && text[i + 1] == '/') {
            out += "* ";
        } else {
            out += c;
        }
    }
    return std::string(trim(out));
}

void jsdoc(const std::string& doc, const std::string& indent, std::string& out) {
    const std::string text = comment_text(doc);
    if (!text.empty()) out += indent + "/** " + text + " */\n";
}

std::string scalar_type(const TableValueSpec& spec) {
    switch (spec.type) {
        case TableColumnType::Int:
        case TableColumnType::Number: return "number";
        case TableColumnType::Bool: return "boolean";
        case TableColumnType::Enum: {
            if (spec.values.empty()) return "string";
            std::string out;
            for (const std::string& v : spec.values) out += (out.empty() ? "" : " | ") + Json(v).dump();
            return out;
        }
        default: return "string";  // id, text, color, asset path, row id
    }
}

std::string column_type(const TableColumn& c) {
    switch (c.spec.type) {
        case TableColumnType::List: {
            const std::string element = scalar_type(c.item);
            return element.find(' ') == std::string::npos ? element + "[]" : "(" + element + ")[]";
        }
        case TableColumnType::Computed:
            return c.resultType == TableColumnType::Bool   ? "boolean"
                   : c.resultType == TableColumnType::Text ? "string"
                                                           : "number";
        default: return scalar_type(c.spec);
    }
}

}  // namespace

std::string table_typings_text(const std::vector<TableFile>& files) {
    if (files.empty()) return "";
    std::vector<const TableFile*> order;
    for (const TableFile& f : files) order.push_back(&f);
    std::sort(order.begin(), order.end(), [](const TableFile* a, const TableFile* b) { return a->path < b->path; });
    std::map<std::string, const TableFile*> byName;  // sorted by name: the output does not depend on the file order
    std::vector<std::string> skipped;
    for (const TableFile* f : order) {
        if (!f->doc) {
            skipped.push_back("// skipped: " + comment_text(f->path) +
                              " does not parse (`factoria validate` or `data.check` lists the problems).");
            continue;
        }
        auto [it, fresh] = byName.emplace(f->doc->name, f);
        if (!fresh)
            skipped.push_back("// skipped: " + comment_text(f->path) + " has the table name '" +
                              comment_text(f->doc->name) + "' that " + comment_text(it->second->path) +
                              " already has.");
    }
    std::string out = "\n// The data tables of this project (assets/**/*.table.json): `data.table(\"name\")` returns "
                      "rows of these types.\n"
                      "// Regenerate with `factoria api --dts --project .` (or `factoria validate --fix-types`) after "
                      "a table's columns "
                      "change.\n";
    if (!byName.empty()) {
        out += "declare module \"factoria\" {\n  export interface DataTableRows {\n";
        for (const auto& [name, file] : byName) {
            const TableDoc& doc = *file->doc;
            jsdoc(doc.doc, "    ", out);
            out += "    " + key_text(name) + ": {\n";
            for (const TableColumn& c : doc.columns) {
                jsdoc(c.doc, "      ", out);
                out += "      " + key_text(c.name) + ": " + column_type(c) + ";\n";
            }
            out += "    };\n";
        }
        out += "  }\n}\n";
    }
    for (const std::string& s : skipped) out += s + "\n";
    return out;
}

std::string table_typings() {
    std::vector<TableFile> files;
    for (const std::string& path : list_table_files()) files.push_back(read_table_file(path));
    return table_typings_text(files);
}

}  // namespace fa
