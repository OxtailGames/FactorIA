// The field at the bottom of the editor (Cmd/Ctrl+K, or a click): one ranked list of the panels, the actions, the objects
// of the open scene and the files of the project, and last what hands the text to the AI Assistant (docs/EDITOR.md,
// "The field at the bottom"). It only says what was picked: the editor does it. No window and no world in here.
#pragma once

#include <cstdint>
#include <filesystem>
#include <functional>
#include <memory>
#include <string>
#include <vector>

#include "fa/toolui/tree.h"
#include "quick_search.h"

namespace fa::editor {

struct QuickFieldHost {
    std::function<std::vector<QuickFixed>()> fixed;       // the panels and the actions, read when a text is begun
    std::function<std::uint64_t()> objectsKey;            // another number for another state of the scene
    std::function<std::vector<std::uint64_t>()> objects;  // what is in it now
    QuickSearch::NameOf nameOf;
    std::filesystem::path root;        // of the project, empty: no files
    std::function<void()> again;       // another frame is wanted: the search goes on. This thread.
    std::function<void()> wakeThread;  // the same from any thread: files changed
    std::string shortcut;              // of the field as it is written, "Ctrl+K"
};

struct QuickPick {
    enum class Kind : std::uint8_t { None, Panel, Action, Object, File, Ask };
    Kind kind = Kind::None;
    std::string value;  // the panel's id, the action's key, the file's path or what to ask
    std::uint64_t object = 0;
};

class QuickField {
public:
    QuickField();
    ~QuickField();
    QuickField(const QuickField&) = delete;
    QuickField& operator=(const QuickField&) = delete;

    // The next declare gives the field the keyboard.
    void focus() { wantFocus_ = true; }
    bool focused(const toolui::Ui& ui) const { return !id_.empty() && ui.focus() == id_; }
    // Empties the field and gives the keyboard back to who had it.
    void escape(toolui::Ui& ui);

    QuickPick declare(toolui::Ui& ui, const QuickFieldHost& host, const toolui::Layout& layout);

    // Nothing is read, watched or kept while the field was never used.
    bool used() const { return data_ != nullptr; }
    const QuickSearch* search() const;
    // Waits for the walk of the project's files (tests).
    void finish_walk();

private:
    struct Data;
    void leave(toolui::Ui& ui);
    void use(const QuickFieldHost& host);
    bool advance(const QuickFieldHost& host, toolui::Ui& ui);
    void rebuild(const std::string& query);

    std::unique_ptr<Data> data_;
    std::string id_, previous_;
    std::uint64_t reset_ = 0;
    bool wantFocus_ = false;
    bool left_ = false;  // leave() asked for the keyboard to go elsewhere in the frame before
};

}  // namespace fa::editor
