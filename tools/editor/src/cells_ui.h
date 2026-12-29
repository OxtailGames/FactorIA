// State of the Cells section of the Inspector (cells_panel.cpp) and the rows of its table.
#pragma once

#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "cell_edit.h"
#include "fa/core/json.h"
#include "fa/toolui/widgets/lists.h"

namespace fa::editor {

// The rows of the table, over the list the section keeps (the loaded cells and the nearest ones of the index).
class CellsModel final : public toolui::TableModel {
public:
    const std::vector<CellRow>* rows = nullptr;
    const toolui::Strings* strings = nullptr;
    std::uint64_t changes = 0;  // moves when the rows were read again

    static std::string key_of(const CellRow& r) { return std::to_string(r.i) + "_" + std::to_string(r.j); }
    std::string state_text(const CellRow& r) const;

    std::size_t count() const override { return rows ? rows->size() : 0; }
    std::string key(std::size_t row) const override { return key_of((*rows)[row]); }
    std::optional<std::size_t> index_of(std::string_view key) const override;
    std::string text(std::size_t row) const override;
    std::string tip(std::size_t row) const override { return state_text((*rows)[row]); }
    std::string cell(std::size_t row, std::string_view column) const override;
    bool can_rename(std::size_t) const override { return false; }
    std::uint64_t revision() const override { return changes; }
};

struct CellsUi {
    int radiusCells = 1;  // "Load around": how many cells out from the camera's cell
    bool overlay = true;  // draw the grid in the viewport while the section is in sight
    bool follow = false;  // load around the free camera each time it stops

    std::int32_t askI = 0, askJ = 0;  // the dirty cell the "unload?" question is about
    bool ask = false;
    std::string status;         // the last result line of the section
    std::vector<CellRow> rows;  // the list, rebuilt when the view cell or the state changes
    std::int64_t rowsKey = INT64_MIN;
    std::int32_t focusI = 0, focusJ = 0;
    bool hasFocus = false;

    bool sectionOpen = false;             // the section itself (folded until asked for)
    std::optional<std::string> shownFor;  // the entity the section was last built for; "": the level's row
    bool inSight = false;                 // the section is on screen: the grid is drawn
    std::size_t shown = 0;                // of what the section says: another value builds it again
    float listWidth = 0.0f;               // of the table at the last build: the state column takes what is left
    std::string listId;
    toolui::Selection picked;
    toolui::TableState table;  // the state column's width follows the section's
    CellsModel model;
};

// The strings of the section.
const Json& cells_strings();

}  // namespace fa::editor
