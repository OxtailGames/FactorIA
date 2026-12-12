// project.validate for data tables (`*.table.json`, docs/DATA_TABLES.md, "Checks"): every problem of a file with its JSON pointer, row,
// column and the fix; a `row` cell whose row is not in its table; an `asset` cell (a texture, a prefab...) whose file is missing or of
// another kind; two files with one name; with the languages of the project, the translations a localized cell lacks (warnings). The same code as the command data.check (fa/authoring/table_check.h).
#include "assets_internal.h"
#include "fa/authoring/table_check.h"
#include "util.h"

namespace fa::assets_detail {

void check_table_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                           std::vector<ValidationIssue>& warnings, const LocalizationSettings* localization) {
    tooling_detail::ProjectRootScope scope(projectDir);
    TableLocalization languages;
    if (localization && localization->enabled()) {
        languages.defaultLanguage = localization->defaultLanguage;
        languages.languages = localization->languages;
    }
    const TableProjectCheck check = check_table_project({}, languages.languages.empty() ? nullptr : &languages);
    for (const TableProjectIssue& i : check.issues) {
        std::string message = i.message;
        (i.error ? errors : warnings)
            .push_back(
                {i.file, i.pointer, message,
                 i.hint.empty() ? "Fix the table (docs/DATA_TABLES.md); data.check lists every problem." : i.hint});
    }
}

}  // namespace fa::assets_detail
