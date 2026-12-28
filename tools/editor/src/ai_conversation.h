// A chat of the AI Assistant as the blocks its view shows:
// paragraphs, code, lists, tables, pictures, tool calls, the changes of a run, what is asked and errors. Built from the
// chat's items (ai_chat.h) and kept up to date: a piece of a reply that arrives reads again only the end of the last
// item, and every block before it stays as it was. No interface: tools/editor/tests/ai_conversation_tests.cpp.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <limits>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <vector>

#include "ai_chat.h"
#include "fa/toolui/text_highlight.h"

namespace fa::editor {

enum class AiBlockKind : std::uint8_t {
    Speaker,  // who says what follows ("You", "Assistant (Role)")
    Paragraph,
    Heading,
    Code,
    List,
    Table,
    Picture,
    Tool,      // a tool call, folded
    Thinking,  // the model's reasoning, folded
    Change,    // what a run changed
    Revert,    // a revert of a run
    Permission,
    Candidates,
    Info,
    Error,
};

// How a part of a block's text looks, bytes [begin, end). `target`: what it may name (a file, an entity).
inline constexpr std::uint8_t kAiBold = 1, kAiItalic = 2, kAiCode = 4, kAiLink = 8;
struct AiSpan {
    std::uint32_t begin = 0, end = 0;
    std::uint8_t style = 0;
    std::string target;
};

// Where the reading of a text stood where a block starts, so that it can be taken up from there.
struct AiMarkState {
    bool fence = false;      // inside a fenced code block
    bool midLine = false;    // the block starts inside a line that was too long for one block
    bool continued = false;  // it goes on from the block before, which was full
    char mark = '`';         // of the fence
    std::uint8_t length = 3;
    AiBlockKind line = AiBlockKind::Paragraph;  // of the line it starts inside
    bool quote = false;                         // and whether that line is quoted
    std::uint8_t level = 0;                     // or a heading, of this level
    int token = 0;                              // of the code tokenizer at its first line
    std::string lang;
};

// What a tool call is at.
enum class AiToolState : std::uint8_t { Running, Ok, Failed };

struct AiBlock {
    AiBlockKind kind = AiBlockKind::Paragraph;
    std::uint32_t item = 0, sub = 0;    // who it is: the chat item and the block of it (stable while the item grows)
    std::string text;                   // what is shown, selected and copied
    std::string markdown;               // the source it was made of (Code: without the fences)
    std::vector<AiSpan> spans;          // in order, apart
    std::string info;                   // Code: the language. Tool: the tool's name. Speaker: the role
    std::string detail;                 // Tool: its result. Permission, Candidates: the estimate
    std::vector<std::string> pictures;  // project-relative
    int depth = 0;                      // of a subagent
    int level = 0;                      // of a heading
    bool continued = false;             // no gap above: it goes on from the block before
    bool quote = false;
    bool plain = false;  // not Markdown (what the person wrote, a note): shown and copied as it is
    bool open = false;   // Tool, Thinking, a change of many files: unfolded
    bool folds = false;  // Change, Revert: it lists more files than a folded one shows
    bool isError = false;
    bool user = false;  // Speaker: the person, not the assistant
    AiToolState tool = AiToolState::Running;
    // Change, Revert: what they say in their headline; `text` lists the files.
    int files = 0;
    bool sceneChanged = false, reverted = false, undone = false, isUndo = false;
    std::uint64_t revision = 0;  // another value: what it shows changed

    std::size_t srcBegin = 0;  // of the item's text, where the reading of this block starts
    AiMarkState state;
};

// Something a run waits for an answer to, shown after the last message.
struct AiAsk {
    std::uint64_t id = 0;
    AiBlockKind kind = AiBlockKind::Permission;  // Permission or Candidates
    std::string title, what, estimate, prompt;
};

// The spans of one line of code for the colours (a small tokenizer for the languages a project has). Returns the state
// the next line starts in; `out` may be null when only that is wanted.
int ai_code_tokens(std::string_view lang, std::string_view line, int state, std::vector<toolui::TextToken>* out);

// The words of the model that are read, copied and saved nowhere: the view gives them in the language in use.
struct AiLabels {
    std::string you = "You", assistant = "Assistant", arguments = "arguments", result = "result";
    bool operator==(const AiLabels&) const = default;
};

class AiConversation {
public:
    static constexpr std::size_t kChunkBytes = 2000;       // a paragraph, a list or a table longer is several blocks
    static constexpr std::size_t kCodeChunkBytes = 4000;   // and so is code
    static constexpr std::size_t kChunkLines = 40;         // of all of them
    static constexpr std::size_t kShownArgs = 2000;        // bytes of a tool's arguments shown
    static constexpr std::size_t kShownResult = 3000;      // and of its result, and of the reasoning
    static constexpr std::size_t kCopyBytes = 8u << 20;    // of one copy
    static constexpr std::size_t kShownFiles = 8;          // of a change that is folded, then how many more
    static constexpr std::size_t kSyncBytes = 128u << 10;  // a view reads this much of new messages at each build

    // Other words make the blocks that hold them again at the next sync().
    void set_labels(const AiLabels& labels);
    // Reads what the chat's items hold now. What did not change is not read again. Messages it did not have yet are
    // read until `budget` bytes of them went by (one at least): false when some are left for the next call.
    bool sync(const std::vector<ChatItem>& items, std::size_t budget = std::numeric_limits<std::size_t>::max());
    // What is waited for, after the last message; the same ids keep their blocks.
    void set_asks(const std::vector<AiAsk>& asks);
    void clear();

    std::size_t size() const { return blocks_.size(); }
    const AiBlock& block(std::size_t i) const { return blocks_[i]; }
    std::optional<std::size_t> find(std::uint32_t item, std::uint32_t sub) const;
    void set_open(std::size_t i, bool open, const std::vector<ChatItem>& items);
    std::size_t messages() const { return items_.size(); }
    // Grows with every change of any block.
    // The first block that changed, came or went since the last call; size() when none did. For the one view of it.
    std::size_t take_changed() {
        const std::size_t from = std::min(changedFrom_, blocks_.size());
        changedFrom_ = blocks_.size();
        return from;
    }
    std::uint64_t revision() const { return revision_; }
    // Grows when blocks that stay changed their place (a view indexes them by it): not for blocks added or removed at
    // the end.
    std::uint64_t moved() const { return moved_; }
    std::uint64_t parsed() const { return parsed_; }  // bytes of text read so far (what an update costs)

    // The text of blocks [from, to], cut at byte `fromByte` of the first and `toByte` of the last; as Markdown with its
    // markup for the blocks taken whole.
    std::string copy(std::size_t from, std::size_t fromByte, std::size_t to, std::size_t toByte, bool markdown) const;
    // The whole code of the code block that `i` is a part of.
    std::string code_of(std::size_t i) const;

private:
    struct Stamp {
        ChatItem::Kind kind = ChatItem::Kind::Info;
        std::size_t text = 0, reverted = 0, images = 0;
        bool done = false, error = false, undone = false;
        bool operator==(const Stamp&) const = default;
    };
    struct Item {
        std::size_t first = 0, count = 0;  // of blocks_
        Stamp stamp;
    };

    static Stamp stamp_of(const ChatItem& item);
    void build(const ChatItem& item, std::uint32_t index, std::vector<AiBlock>& out) const;
    void read_text(const ChatItem& item, std::uint32_t index, std::size_t from, const AiMarkState& state,
                   std::uint32_t sub, std::vector<AiBlock>& out) const;
    void grow(const ChatItem& item, std::uint32_t index);
    // Puts `made` where the blocks [first, first + count) are; those that say the same stay as they are.
    void put(std::size_t first, std::size_t count, std::vector<AiBlock>& made);
    void append_asks();
    void drop_asks();

    std::vector<AiBlock> blocks_;
    std::vector<Item> items_;
    std::vector<AiAsk> asks_;
    AiLabels labels_;
    bool relabel_ = false;
    std::size_t askBlocks_ = 0;          // at the end of blocks_
    std::set<std::uint32_t> openItems_;  // the tool calls and reasonings unfolded
    std::uint64_t revision_ = 0, moved_ = 0;
    std::size_t changedFrom_ = 0;  // see take_changed()
    mutable std::uint64_t parsed_ = 0;
};

// ---- the chats of the tabs ----------------------------------------------------------------------------------------------

struct AiChatRow {
    std::string id, title;  // title "": a chat nothing was said in
    bool active = false, running = false, asking = false;
};
std::vector<AiChatRow> ai_chat_rows(const AiChats& chats, const std::function<bool(const std::string&)>& running,
                                    const std::function<bool(const std::string&)>& asking);

}  // namespace fa::editor
