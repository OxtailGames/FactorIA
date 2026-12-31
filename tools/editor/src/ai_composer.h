// The field the AI Assistant is written to, on the editor's own toolkit: the message with its pictures, sending and
// stopping it, earlier messages with Up and Down, and the limits of the plan. It starts no run: the host does what
// it asks.
#pragma once

#include <cstddef>
#include <functional>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "ai_chat.h"
#include "fa/toolui/text_editor.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

// One window of the plan, its words made by the host.
struct AiPlanRow {
    std::string label;  // "5 hours  40% used"
    float used = 0.0f;  // 0 to 1
    std::string reset;  // "resets in 2 h"
    std::string tip;
};

// The chat the field writes to, as it is now. Nothing here is copied or kept past the build.
struct AiComposerState {
    std::string_view chat;                    // its id: another chat forgets which earlier message was being recalled
    std::string* draft = nullptr;             // the unsent text; the field writes it
    std::span<const ChatItem> items;          // the chat so far: Up recalls what the user said
    std::span<const ChatAttachment> pending;  // the unsent pictures
    std::span<const AiPlanRow> plan;
    std::string_view provider;  // who answers, or why nobody does; "" shows nothing
    bool running = false;       // this chat
    bool gameRuns = false;      // the game is playing
    bool noProvider = false;
    int otherRunning = 0;  // other chats at work
    int atCap = 0;         // as many run as the editor runs at once: how many; 0 while another may start
};

struct AiComposerHost {
    std::function<void(const std::string&)> send;
    std::function<void()> stop;
    std::function<void()> pickPicture;               // the system's file dialog
    std::function<void()> pastePicture;              // the clipboard holds no text: take its picture, if it has one
    std::function<void(const std::string&)> attach;  // a file dropped on the field
    std::function<void()> attachSession;             // the last play session
    std::function<void(std::size_t)> removePending;
    std::function<std::optional<toolui::Thumbnail>(const std::string&)> picture;
};

class AiComposer {
public:
    static constexpr float kThumb = 56.0f;

    void declare(toolui::Ui& ui, std::string_view key, const AiComposerState& state, const AiComposerHost& host);
    // The next build puts the keyboard in the field, after its last character.
    void focus() { focus_ = true; }
    // The height the user dragged the field to, in logical units; 0: it grows with its text.
    float height() const { return height_; }
    void set_height(float height) { height_ = height; }
    const std::vector<toolui::menus::Item>& menu() const { return menu_; }  // the context menu that is open

private:
    enum class Act { None, Cut, Copy, Paste, SelectAll };

    void grip(toolui::Ui& ui);
    void recall(int direction, const AiComposerState& state);

    toolui::TextEditor editor_;
    std::string shadow_;  // the draft as the editor has it
    std::string chat_;
    std::string recalled_;      // the earlier message in the field; "" while none is
    std::size_t recallAt_ = 0;  // where it is in the chat's items
    bool focus_ = false;
    float height_ = 0.0f, dragFrom_ = 0.0f, shownHeight_ = 0.0f;
    std::vector<toolui::menus::Item> menu_;
    Rect menuAt_;
    Act act_ = Act::None;
};

}  // namespace fa::editor
