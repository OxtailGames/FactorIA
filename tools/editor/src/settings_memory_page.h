#pragma once

#include <cstdint>
#include <memory>
#include <set>
#include <string>
#include <vector>

#include "ai_memory_model.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/text.h"
#include "settings_window.h"

namespace fa::editor {

// The rows of the Memory page's list: a header per kind, its entries, then what was removed. Only the rows in sight
// are declared, whatever the memory holds.
class MemoryRows : public toolui::ListModel {
public:
    enum class Kind : std::uint8_t { Group, Entry, RemovedHeader, RemovedNote, Removed };
    struct Row {
        Kind kind = Kind::Entry;
        std::string key;     // "g:fact", "e:mem-1", "removed", "note", "r:mem-5"
        std::size_t at = 0;  // in entries(), removed(), or the size of the group
    };

    std::vector<Row> rows;
    float line = 0.0f;  // the height of a control of the theme
    std::uint64_t changes = 0;

    std::size_t count() const override { return rows.size(); }
    std::string key(std::size_t row) const override { return rows[row].key; }
    std::optional<std::size_t> index_of(std::string_view key) const override;
    std::string text(std::size_t row) const override { return rows[row].key; }
    bool mixed_heights() const override { return true; }
    float height(std::size_t row) const override;
    std::uint64_t revision() const override { return changes; }
};

// Every change a Tidy would make, one per row; a row too long for the page says it in full under the pointer.
class TidyLines : public toolui::VectorModel {
public:
    std::string tip(std::size_t row) const override { return items[row].text; }
};

struct MemoryPageState {
    std::string search, addText, editId, editText, editBase, confirmDelete;
    std::string editShown;  // the entry's text as the open editor last showed it: only that is written over
    std::string addKind = "fact", editKind = "fact";
    std::set<std::string> folded;  // the kinds whose entries are not listed
    bool removedOpen = false;
    bool tidyModel = false;
    toolui::Selection selection;
    std::uint64_t addReset = 0, editReset = 0;
    bool editFocus = false;     // an edit just started: its box takes the keyboard
    double checkedAt = -100.0;  // when the file was last looked at
    MemoryRows rows;
    std::string rowsFor;  // what `rows` was made from
    TidyLines tidyLines;
    std::uint64_t tidyLinesReport = 0, tidyLinesLanguage = 0;  // what tidyLines was made from
};

// The page. `model` is null without a project. `nowEpoch` is the time of day, which the ages are told from.
void declare_memory_page(SettingsForm& form, AiMemoryModel* model, MemoryPageState& state, long long nowEpoch);

}  // namespace fa::editor
