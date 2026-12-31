// The AI Assistant's conversation on screen: a list of blocks of unlike height that declares only what is seen, stays
// where it was read while the reply grows, and lets text be selected across blocks and copied. No editor knowledge:
// what a link opens, where a picture comes from and what unfolds are the host's.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

#include "ai_conversation.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

// A button under a block: a change's "Revert", a revert's "Undo revert", the answers to what is asked. None of them
// is ever the default of anything, and none has a shortcut.
struct AiBlockButton {
    std::string key;    // of the button, stable: what `press` is told
    std::string track;  // what an autotest and an agent call it ("ai:revert"); "": nothing
    toolui::Text name;
    toolui::Text tooltip{};
    bool enabled = true;
    toolui::Text reason{};
    bool primary = false;
};

struct AiTranscriptHost {
    // Whether what a reply names (a path, "res://...", a link's target) is something openLink can open. Asked once for
    // each name in a block that is laid out.
    std::function<bool(const std::string& target)> isLink;
    std::function<void(const std::string& target)> openLink;
    // The picture at a path; none while it is not read, or cannot be.
    std::function<std::optional<toolui::Thumbnail>(const std::string& path)> picture;
    // The same for the picture seen large; without one, `picture` is shown large.
    std::function<std::optional<toolui::Thumbnail>(const std::string& path)> full;
    // A number of a review sheet's block was chosen (n: 1-based), or the sheet is to be opened (n: 0).
    std::function<void(const std::string& sheet, int n)> sheet;
    // A tool call or a reasoning is to be unfolded or folded (AiConversation::set_open, which needs the items).
    std::function<void(std::size_t block, bool open)> fold;
    // The buttons under a block, asked again at each build: which ones there are must follow from what the block says.
    std::function<void(const AiBlock& block, std::vector<AiBlockButton>& out)> buttons;
    std::function<void(const AiBlock& block, const std::string& key)> press;
    // Of a row of a run's changes: "keep", "undo" or "redo" its entries, or "open" what it names (an entity, a file).
    std::function<void(const AiBlock& block, std::string_view act)> change;
    // The world no longer holds what the run left in an entry (asked of the rows in sight only).
    std::function<bool(const AiBlock& block)> stale;
    // A file dropped on the conversation.
    std::function<void(const std::string& path)> attach;
};

// The words the model's blocks take from the language in use (AiConversation::set_labels).
AiLabels ai_labels(const toolui::Strings& strings);

class AiTranscript {
public:
    static constexpr float kThumb = 56.0f;  // logical, the side of a picture in the conversation

    // Fills what it is given. One view shows one conversation: it keeps where it was read and what is selected.
    void declare(toolui::Ui& ui, std::string_view key, AiConversation& conversation, const AiTranscriptHost& host);

    void to_end() { follow_ = true; }
    bool following() const { return follow_; }
    std::size_t unseen() const { return unseen_; }  // messages since the reader left the end
    void select_all(const AiConversation& conversation);
    // The buttons of the last build that have a name for an autotest: (name, node).
    const std::vector<std::pair<std::string, std::string>>& tracked() const { return tracked_; }
    const std::vector<toolui::menus::Item>& menu() const { return menu_; }  // the context menu that is open
    // Another conversation: what was read, selected and laid out is let go.
    void reset();
    bool has_selection() const { return anchor_.set && !(anchor_ == head_); }
    std::string selected_text(const AiConversation& conversation, bool markdown) const;

    // For tests: texts laid out so far, and the blocks declared by the last build.
    std::uint64_t laid_out() const { return laidOut_; }
    std::size_t first_shown() const { return shown_.empty() ? 0 : shown_.front().index; }
    std::size_t shown() const { return shown_.size(); }

private:
    struct Pos {
        std::uint32_t item = 0, sub = 0;
        std::size_t byte = 0;
        bool set = false;
        bool operator==(const Pos&) const = default;
    };
    struct Link {
        Rect rect;  // pixels of the block's text canvas
        std::string target;
    };
    struct Laid {
        std::uint64_t revision = 0, look = 0, used = 0;
        int width = 0;
        int height = 0;            // the whole block, pixels, the room above it included
        int above = 0, head = 0;   // that room, and the line over the text
        int body = 0;              // the text's box
        int foot = 0;              // the row of buttons under it
        int textX = 0, textY = 0;  // where the text is in it
        std::shared_ptr<const render::UiTextLayout> text;
        std::shared_ptr<const toolui::Canvas> canvas;
        std::vector<Link> links;
        std::string key, name;
    };
    struct Shown {
        std::size_t index = 0;
        int top = 0;  // pixels from the top of the view
        const Laid* laid = nullptr;
    };
    // The height of every block, measured or guessed, to go from a place to a block and back.
    class Heights {
    public:
        std::size_t size() const { return height_.size(); }
        void truncate(std::size_t n);
        void push(float height);
        void set(std::size_t i, float height);
        float at(std::size_t i) const { return height_[i]; }
        double before(std::size_t i) const;  // the sum of the first `i`
        std::size_t find(double y) const;    // the block `y` is in (the last one past the end)

    private:
        std::vector<float> height_;
        std::vector<double> tree_;  // Fenwick
    };
    enum class Act : std::uint8_t { None, Copy, CopyMarkdown, SelectAll, CopyCode, Open };

    void take_changes(toolui::Ui& ui, AiConversation& conversation);
    float guess(const AiBlock& block) const;
    const Laid& measure(toolui::Ui& ui, const AiConversation& conversation, const AiTranscriptHost& host,
                        std::size_t i);
    void place(toolui::Ui& ui, const AiConversation& conversation, const AiTranscriptHost& host);
    void input(toolui::Ui& ui, const AiConversation& conversation);
    void declare_row(toolui::Ui& ui, const AiConversation& conversation, const AiTranscriptHost& host, const Shown& at);
    void declare_block(toolui::Ui& ui, const AiConversation& conversation, const AiTranscriptHost& host,
                       const Shown& at);
    void declare_menu(toolui::Ui& ui, const AiConversation& conversation, const AiTranscriptHost& host);
    void declare_large(toolui::Ui& ui, const AiTranscriptHost& host);
    void leave_end(const AiConversation& conversation);
    Pos pos_at(toolui::Ui& ui, const AiConversation& conversation, Vec2 logical) const;
    Pos pos_of(const AiConversation& conversation, std::size_t i, std::size_t byte) const;
    // The selection in reading order, as block indexes; false: none.
    bool range(const AiConversation& conversation, std::size_t& from, std::size_t& fromByte, std::size_t& to,
               std::size_t& toByte) const;

    std::string rootId_;
    Heights heights_;
    std::vector<std::uint64_t> revisions_;  // of the block each height is of
    std::unordered_map<std::uint64_t, Laid> laid_;
    std::vector<Shown> shown_;
    std::vector<AiBlockButton> buttons_;  // of the block being asked
    std::vector<std::pair<std::string, std::string>> tracked_;
    std::unordered_map<std::uint64_t, int> feet_;  // rows of buttons that took another height than expected
    std::uint64_t moved_ = 0, build_ = 0, laidOut_ = 0, look_ = 0;
    float scale_ = 1.0f, line_ = 18.0f, perLine_ = 60.0f, row_ = 24.0f;
    int width_ = 0, view_ = 0;  // of the blocks and of the view, pixels
    int pad_ = 0;               // at the left of the blocks

    // Where it is read: at the end, or `delta_` pixels into the block of (item_, sub_).
    bool follow_ = true;
    std::uint32_t item_ = 0, sub_ = 0;
    std::size_t index_ = 0;
    int delta_ = 0;
    int scroll_ = 0;              // pixels this build's input moves it by
    std::optional<double> jump_;  // the bar asks for this place
    std::size_t mark_ = 0, unseen_ = 0;
    std::optional<float> barGrab_;

    Pos anchor_, head_;
    bool selecting_ = false;
    Act act_ = Act::None;
    std::vector<toolui::menus::Item> menu_;
    Rect menuAt_;
    bool menuKeyboard_ = false;
    std::string actTarget_;
    std::size_t actBlock_ = 0;
    std::string large_;  // the path of the picture seen large
};

}  // namespace fa::editor
