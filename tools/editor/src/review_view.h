// The review sheets in the assistant's panel (docs/EDITOR.md "Review sheets"): the list of sheets, one sheet with its
// numbered thumbnails, Compare, History and the question before a pick. Declared in the tools' own toolkit from plain
// data: the Editor (review_panel.cpp) reads the sheets, holds the pictures and runs the pick.
#pragma once

#include <cstdint>
#include "fa/toolui/text.h"
#include <filesystem>
#include <functional>
#include <map>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/tree.h"
#include "review_model.h"

namespace fa::editor {

// What the view shows, and what the person chose in it.
struct ReviewState {
    bool show = false;   // the panel shows the sheets instead of the conversation
    bool focus = false;  // the keyboard goes to the sheet's thumbnails at the next build
    bool listLoading = false, listLoaded = false;
    std::vector<ReviewListRow> rows;
    std::vector<ReviewHistoryRow> history;
    // review_superseded(rows): an older candidates sheet -> the newest of its slot
    std::map<std::string, std::string> superseded;
    std::string listError;
    std::string sheetId;  // the sheet shown ("" = the first in the list)
    bool sheetLoading = false;
    std::optional<ReviewSheetView> sheet;
    std::string sheetError;
    int selected = 0;
    int tab = 0;     // 0 Sheet, 1 Compare, 2 History
    float zoom = 0;  // 0 = fit the panel, else the scale of sheet.png
    int compareA = 1, compareB = 2;
    bool compareSource = true;  // the candidates' own pictures (image items), else the thumbnails
    toolui::Text pickMessage;   // what the last pick did (or why it failed)
    bool pickBad = false;
    bool pickBusy = false;                // a pick waits or runs: no file of a candidate is opened meanwhile
    std::vector<toolui::Text> pickLines;  // its moved files and warnings
};

// A picture as far as it has arrived: no view and no error while it is read.
struct ReviewPicture {
    std::uint32_t view = 0;
    float width = 0, height = 0;  // pixels of the texture
    toolui::Text error;
};

struct ReviewViewHost {
    // The picture kept under `key` ("sheet", "thumb:<n>", "src:<n>"). `read` false: only one already there, no new
    // read of the file (a pick is about to move it).
    std::function<ReviewPicture(const std::string& key, const std::filesystem::path& file, int maxSide,
                                bool projectFile, bool read)>
        picture;
    std::function<toolui::Text(int n)> refusal;  // why number n of the sheet shown cannot be picked, "" when it can
    std::function<void(const std::string& sheet)> show;
    std::function<void(int n)> pick;  // asks before it picks
    std::function<void()> refresh, back;
};

// What an autotest and an agent call the nodes ("review:..."), with their ids.
using ReviewNodes = std::vector<std::pair<std::string, std::string>>;

void declare_review(toolui::Ui& ui, ReviewState& state, const std::filesystem::path& project,
                    const ReviewViewHost& host, ReviewNodes& nodes);

// The question before a pick. `keepFiles` and `note` are the person's answers and stay with the caller.
enum class ReviewPickChoice { None, Pick, Cancel };
ReviewPickChoice declare_review_pick(toolui::Ui& ui, const ReviewSheetView& sheet, int n, const ReviewPickPlan& plan,
                                     bool& keepFiles, std::string& note, ReviewNodes& nodes);

}  // namespace fa::editor
