#include "ai_transcript.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <utility>

#include "fa/core/strings.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/canvas.h"
#include "fa/toolui/drag.h"
#include "fa/toolui/widgets/basic.h"
#include "review_model.h"

namespace fa::editor {

using toolui::operator""_k;
using toolui::ColorRole;
using toolui::FontStep;
using toolui::NodeDesc;
using toolui::Space;
using toolui::Ui;
using toolui::UiKey;

namespace {

constexpr float kWheelLine = 24.0f;  // logical, of an arrow key
constexpr std::size_t kKept = 256;   // layouts kept beyond the ones seen

std::uint64_t id_of(std::uint32_t item, std::uint32_t sub) { return (std::uint64_t(item) << 32) | sub; }

bool word_byte(char c) {
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' ||
           static_cast<unsigned char>(c) >= 0x80;
}

std::string name_of(const AiBlock& b) {
    std::size_t end = std::min<std::size_t>(b.text.size(), 120);
    if (end < b.text.size())  // between two characters
        while (end > 0 && (static_cast<unsigned char>(b.text[end]) & 0xC0) == 0x80) --end;
    return b.text.substr(0, end);
}

bool mono(AiBlockKind k) {
    return k == AiBlockKind::Code || k == AiBlockKind::Table || k == AiBlockKind::Tool || k == AiBlockKind::Change ||
           k == AiBlockKind::Revert;
}
bool welled(AiBlockKind k) { return k == AiBlockKind::Code || k == AiBlockKind::Tool; }
bool folding(const AiBlock& b) { return b.kind == AiBlockKind::Tool || b.kind == AiBlockKind::Thinking || b.folds; }
bool warning(const AiBlock& b) {
    return (b.kind == AiBlockKind::Info && b.isError) || b.kind == AiBlockKind::ChangeAsk;
}
bool change_row(const AiBlock& b) {
    return b.kind == AiBlockKind::ChangeGroup || b.kind == AiBlockKind::ChangeEntry ||
           b.kind == AiBlockKind::ChangeNote;
}
// How many pictures a block of them shows: a message's, or the thumbnails of a review sheet (b.info: its id).
std::size_t shown_pictures(const AiBlock& b) { return b.info.empty() ? 10 : kReviewBlockMaxPictures; }

bool headed(const AiBlock& b) {
    if (change_row(b)) return false;
    return folding(b) || b.kind == AiBlockKind::ChangeAsk || (b.kind == AiBlockKind::Code && !b.continued) ||
           (warning(b) && !b.continued) || b.kind == AiBlockKind::Change || b.kind == AiBlockKind::Revert ||
           b.kind == AiBlockKind::Permission || b.kind == AiBlockKind::Candidates;
}

toolui::Text headline(const AiBlock& b) {
    switch (b.kind) {
        case AiBlockKind::Tool:
            return {b.tool == AiToolState::Running  ? "editor.ai.block.toolRunning"_k
                    : b.tool == AiToolState::Failed ? "editor.ai.block.toolError"_k
                                                    : "editor.ai.block.tool"_k,
                    Json{{"name", b.info}}};
        case AiBlockKind::Thinking: return "editor.ai.block.thinking"_k;
        case AiBlockKind::Code: return b.info.empty() ? "editor.ai.block.code"_k : toolui::literal_text(b.info);
        case AiBlockKind::Change:
            if (b.changes)  // `row`: the entries the person has not kept or taken back
                return {b.reverted ? "editor.ai.changes.reverted"_k
                        : !b.row   ? "editor.ai.changes.seen"_k
                                   : "editor.ai.changes.title"_k,
                        Json{{"count", b.changes->changes.size()}}};
            if (!b.files) return b.reverted ? "editor.ai.block.sceneReverted"_k : "editor.ai.block.scene"_k;
            return {b.reverted       ? "editor.ai.block.changeReverted"_k
                    : b.sceneChanged ? "editor.ai.block.changeScene"_k
                                     : "editor.ai.block.change"_k,
                    Json{{"count", b.files}}};
        case AiBlockKind::Revert: return b.undone ? "editor.ai.block.revertUndone"_k : "editor.ai.block.revert"_k;
        case AiBlockKind::Info: return "editor.ai.block.warning"_k;
        case AiBlockKind::ChangeAsk: return "editor.ai.changes.ask"_k;
        default: return toolui::literal_text(b.info);
    }
}

ColorRole ink_of(const AiBlock& b) {
    if (warning(b)) return ColorRole::Text;  // a warning is marked by its sign, not painted as an error
    if (b.kind == AiBlockKind::Error || b.isError) return ColorRole::Danger;
    if (b.kind == AiBlockKind::Speaker || b.kind == AiBlockKind::Info || b.kind == AiBlockKind::Thinking || b.quote)
        return ColorRole::TextDim;
    return ColorRole::Text;
}

}  // namespace

AiLabels ai_labels(const toolui::Strings& strings) {
    return {strings.resolve("editor.ai.block.you"_k), strings.resolve("editor.ai.block.assistant"_k),
            strings.resolve("editor.ai.block.arguments"_k), strings.resolve("editor.ai.block.result"_k)};
}

// ---- the heights -----------------------------------------------------------------------------------------------------

void AiTranscript::Heights::truncate(std::size_t n) {
    if (n >= height_.size()) return;
    height_.resize(n);
    tree_.resize(n);  // a node of the tree only holds blocks before its own
}

void AiTranscript::Heights::push(float height) {
    const std::size_t i = height_.size() + 1;  // 1-based
    double sum = height;
    for (std::size_t k = 1; k < (i & (~i + 1)); k <<= 1) sum += tree_[i - k - 1];
    height_.push_back(height);
    tree_.push_back(sum);
}

void AiTranscript::Heights::set(std::size_t i, float height) {
    const double by = double(height) - height_[i];
    if (by == 0.0) return;
    height_[i] = height;
    for (std::size_t k = i + 1; k <= tree_.size(); k += k & (~k + 1)) tree_[k - 1] += by;
}

double AiTranscript::Heights::before(std::size_t i) const {
    double sum = 0.0;
    for (std::size_t k = std::min(i, tree_.size()); k > 0; k &= k - 1) sum += tree_[k - 1];
    return sum;
}

std::size_t AiTranscript::Heights::find(double y) const {
    const std::size_t n = tree_.size();
    std::size_t at = 0, step = 1;
    while (step * 2 <= n) step *= 2;
    for (; step > 0; step /= 2) {
        if (at + step <= n && tree_[at + step - 1] <= y) {
            at += step;
            y -= tree_[at - 1];
        }
    }
    return n ? std::min(at, n - 1) : 0;
}

float AiTranscript::guess(const AiBlock& b) const {
    if (change_row(b)) return row_;
    float lines = 0.0f;
    if (!b.text.empty()) {
        std::size_t breaks = 0;
        for (const char c : b.text) breaks += c == '\n';
        lines = float(breaks + 1) + std::floor(float(b.text.size() - breaks) / perLine_);
    }
    if (headed(b)) lines += 1.4f;
    if (b.kind == AiBlockKind::Picture) return (b.info.empty() ? 1.0f : 2.0f) * (kThumb * scale_ + line_);
    return lines * line_ + line_ * 0.4f;
}

// The blocks that changed since the last build get a guessed height; the others keep theirs.
void AiTranscript::take_changes(Ui&, AiConversation& conversation) {
    std::size_t from = conversation.take_changed();
    if (conversation.moved() != moved_) {
        moved_ = conversation.moved();
        from = 0;
    }
    from = std::min(from, heights_.size());
    const std::size_t n = conversation.size();
    heights_.truncate(n);
    revisions_.resize(std::min(revisions_.size(), n));
    for (std::size_t i = from; i < n; ++i) {
        const AiBlock& b = conversation.block(i);
        if (i >= heights_.size()) {
            heights_.push(guess(b));
            revisions_.push_back(b.revision);
        } else if (revisions_[i] != b.revision) {
            heights_.set(i, guess(b));
            revisions_[i] = b.revision;
        }
    }
}

// ---- one block -------------------------------------------------------------------------------------------------------

const AiTranscript::Laid& AiTranscript::measure(Ui& ui, const AiConversation& conversation,
                                                const AiTranscriptHost& host, std::size_t i) {
    const AiBlock& b = conversation.block(i);
    Laid& out = laid_[id_of(b.item, b.sub)];
    out.used = build_;
    if (out.height && out.revision == b.revision && out.width == width_ && out.look == look_) {
        heights_.set(i, float(out.height));
        return out;
    }
    ++laidOut_;
    const toolui::Theme& theme = ui.theme();
    const float s = scale_;
    const auto px = [s](float logical) { return static_cast<int>(std::lround(logical * s)); };
    out = Laid{};
    out.used = build_;
    out.revision = b.revision;
    out.width = width_;
    out.look = look_;
    out.key = "b" + std::to_string(b.item) + "." + std::to_string(b.sub);
    out.name = name_of(b);
    if (change_row(b)) {  // one line of a fixed height: nothing to lay out
        out.body = px(theme.size(toolui::Size::Control));
        out.height = out.body;
        heights_.set(i, float(out.height));
        return out;
    }
    out.above = px(theme.space(b.kind == AiBlockKind::Speaker ? Space::X12 : b.continued ? Space::X2 : Space::X6));
    if (b.continued && (b.kind == AiBlockKind::Code || b.kind == AiBlockKind::Table || b.kind == AiBlockKind::List ||
                        b.kind == AiBlockKind::Paragraph))
        out.above = 0;
    out.head = headed(b) ? px(theme.size(toolui::Size::Control)) : 0;
    const int indent = px(float(b.depth) * theme.space(Space::X12)) + (b.quote ? px(theme.space(Space::X12)) : 0);
    const int bodyWidth = std::max(px(80.0f), width_ - indent);
    if (b.kind == AiBlockKind::Picture) {
        const int gap = px(theme.space(Space::X8)), side = px(kThumb);
        const int per = std::max(1, (bodyWidth + gap) / (side + gap));
        const bool sheet = !b.info.empty();  // numbered, and a button that opens the sheet under them
        const int rows =
            (static_cast<int>(std::min<std::size_t>(b.pictures.size(), shown_pictures(b))) + per - 1) / per;
        out.body = std::max(1, rows) * (side + (sheet ? px(theme.size(toolui::Size::Control)) : 0) + gap) - gap;
        if (sheet) out.body += gap + px(theme.size(toolui::Size::Control));
        out.height = out.above + out.body;
        heights_.set(i, float(out.height));
        return out;
    }
    if (host.buttons) {
        buttons_.clear();
        host.buttons(b, buttons_);
        if (!buttons_.empty()) {
            const auto taken = feet_.find(id_of(b.item, b.sub));
            out.foot =
                taken != feet_.end() ? taken->second : px(theme.size(toolui::Size::Control) + theme.space(Space::X4));
        }
    }
    const int pad = welled(b.kind) ? px(theme.space(Space::X8)) : 0;
    int textHeight = 0;
    if (!b.text.empty()) {
        render::UiTextStyle style;
        style.font = mono(b.kind) ? ui.mono_font() : ui.font();
        const FontStep step = b.kind != AiBlockKind::Heading ? (mono(b.kind) ? FontStep::Small : FontStep::Body)
                              : b.level <= 1                 ? FontStep::Title
                                                             : FontStep::Strong;
        style.size = theme.font(step) * s;
        style.bold = b.kind == AiBlockKind::Heading || b.kind == AiBlockKind::Speaker;
        render::UiTextBox box;
        box.width = float(std::max(1, bodyWidth - 2 * pad));
        box.wrap = true;
        out.text = ui.shape(b.text, style, box);
        textHeight = static_cast<int>(std::ceil(out.text->height()));
    }
    // What is under the text (backgrounds) and the text itself, with the second pass that thickens what is bold.
    out.textX = pad;
    out.textY = pad / 2;
    out.body = textHeight ? textHeight + 2 * out.textY : 0;
    out.height = out.above + out.head + out.body + out.foot;
    heights_.set(i, float(std::max(out.height, 1)));
    if (!out.text) return out;
    auto canvas = std::make_shared<toolui::Canvas>();
    canvas->width = float(bodyWidth);
    canvas->height = float(out.body);
    const Vec2 at{float(out.textX), float(out.textY)};
    const auto shifted = [at](Rect r) {
        r.x += at.x;
        r.y += at.y;
        return r;
    };
    if (welled(b.kind))
        canvas->under.push_back({{0.0f, 0.0f, canvas->width, canvas->height},
                                 theme.color(ColorRole::Sunken),
                                 theme.radius(toolui::Radius::Small) * s});
    if (b.quote)
        canvas->under.push_back({{-float(px(theme.space(Space::X8))), 0.0f, std::max(1.0f, 2.0f * s), canvas->height},
                                 theme.color(ColorRole::LineStrong)});
    toolui::CanvasText text{out.text, at, theme.color(ink_of(b)), {}, {}};
    if (b.kind == AiBlockKind::Code) {
        std::vector<toolui::TextToken> tokens;
        std::size_t line = 0;
        int state = b.state.token;
        while (line <= b.text.size()) {
            const std::size_t end = std::min(b.text.find('\n', line), b.text.size());
            tokens.clear();
            state = ai_code_tokens(b.info, std::string_view(b.text).substr(line, end - line), state, &tokens);
            for (const toolui::TextToken& t : tokens)
                if (t.role != toolui::SyntaxRole::Plain)
                    text.spans.push_back({std::size_t(line + t.begin), std::size_t(line + t.end),
                                          theme.syntax[std::size_t(t.role) - 1].to_rgba8()});
            line = end + 1;
        }
    }
    std::vector<toolui::CanvasText> thick;
    for (const AiSpan& span : b.spans) {
        const std::vector<Rect> rects = out.text->selection(span.begin, span.end);
        if (span.style & kAiCode)
            for (const Rect& r : rects)
                canvas->under.push_back(
                    {shifted(r), theme.color(ColorRole::Sunken), theme.radius(toolui::Radius::Small) * s});
        if (span.style & kAiBold)
            for (const Rect& r : rects)
                thick.push_back({out.text, {at.x + std::max(0.5f, 0.5f * s), at.y}, text.color, {}, shifted(r)});
        if (span.target.empty() || !host.isLink || !host.isLink(span.target)) continue;
        for (const Rect& r : rects) {
            const Rect box = shifted(r);
            canvas->under.push_back(
                {{box.x, box.y + box.h - std::max(1.0f, s), box.w, std::max(1.0f, s)}, theme.color(ColorRole::Focus)});
            out.links.push_back({box, span.target});
        }
    }
    canvas->texts.push_back(std::move(text));
    canvas->texts.insert(canvas->texts.end(), thick.begin(), thick.end());
    out.canvas = std::move(canvas);
    return out;
}

// ---- where it is read ------------------------------------------------------------------------------------------------

void AiTranscript::leave_end(const AiConversation& conversation) {
    if (!follow_) return;
    follow_ = false;
    mark_ = conversation.messages();
}

// The blocks seen, from where it is read: only they are laid out.
void AiTranscript::place(Ui& ui, const AiConversation& conversation, const AiTranscriptHost& host) {
    shown_.clear();
    const std::size_t n = conversation.size();
    if (!n || view_ <= 0) {
        follow_ = true;
        unseen_ = 0;
        return;
    }
    const auto height = [&](std::size_t i) { return std::max(1, measure(ui, conversation, host, i).height); };
    std::size_t first = 0;
    int delta = 0;
    bool end = follow_;
    if (!end) {
        if (jump_) {
            first = heights_.find(*jump_);
            delta = static_cast<int>(*jump_ - heights_.before(first));
        } else {
            const auto at = conversation.find(item_, sub_);
            first = std::min(at ? *at : index_, n - 1);
            delta = delta_;
        }
        delta += scroll_;
        while (delta < 0 && first > 0) delta += height(--first);
        delta = std::max(delta, 0);
        while (first + 1 < n && delta >= height(first)) delta -= height(first++);
        int sum = -delta;
        for (std::size_t j = first; j < n && sum <= view_; ++j) sum += height(j);
        end = sum <= view_;
    }
    if (end) {
        int sum = 0;
        first = n;
        while (first > 0 && sum < view_) sum += height(--first);
        delta = std::max(0, sum - view_);
        follow_ = true;
    }
    int top = -delta;
    for (std::size_t i = first; i < n && top < view_; ++i) {
        const Laid& laid = measure(ui, conversation, host, i);
        shown_.push_back({i, top, &laid});
        top += std::max(1, laid.height);
    }
    index_ = first;
    delta_ = delta;
    const AiBlock& b = conversation.block(first);
    item_ = b.item;
    sub_ = b.sub;
    if (follow_) mark_ = conversation.messages();
    unseen_ = conversation.messages() > mark_ ? conversation.messages() - mark_ : 0;
}

// ---- selection -------------------------------------------------------------------------------------------------------

AiTranscript::Pos AiTranscript::pos_of(const AiConversation& conversation, std::size_t i, std::size_t byte) const {
    const AiBlock& b = conversation.block(i);
    return {b.item, b.sub, std::min(byte, b.text.size()), true};
}

AiTranscript::Pos AiTranscript::pos_at(Ui&, const AiConversation& conversation, Vec2 logical) const {
    if (shown_.empty()) return {};
    const float x = logical.x * scale_, y = logical.y * scale_;
    const Shown* at = &shown_.front();
    for (const Shown& one : shown_)
        if (float(one.top) <= y) at = &one;
    if (at->index >= conversation.size()) return {};
    const Laid& laid = *at->laid;
    const float textTop = float(at->top + laid.above + laid.head + laid.textY);
    if (y < textTop || !laid.text) return pos_of(conversation, at->index, 0);
    if (y >= textTop + laid.text->height())
        return pos_of(conversation, at->index, conversation.block(at->index).text.size());
    const float left = float(pad_) + (laid.canvas ? float(laid.width) - laid.canvas->width : 0.0f);
    return pos_of(conversation, at->index, laid.text->byte_at(x - left - float(laid.textX), y - textTop).byte);
}

bool AiTranscript::range(const AiConversation& conversation, std::size_t& from, std::size_t& fromByte, std::size_t& to,
                         std::size_t& toByte) const {
    if (!anchor_.set || !head_.set || anchor_ == head_) return false;
    const auto a = conversation.find(anchor_.item, anchor_.sub), b = conversation.find(head_.item, head_.sub);
    if (!a || !b) return false;
    from = *a;
    fromByte = anchor_.byte;
    to = *b;
    toByte = head_.byte;
    if (to < from || (to == from && toByte < fromByte)) {
        std::swap(from, to);
        std::swap(fromByte, toByte);
    }
    return true;
}

void AiTranscript::select_all(const AiConversation& conversation) {
    if (!conversation.size()) return;
    anchor_ = pos_of(conversation, 0, 0);
    head_ = pos_of(conversation, conversation.size() - 1, std::string::npos);
}

std::string AiTranscript::selected_text(const AiConversation& conversation, bool markdown) const {
    std::size_t from, fromByte, to, toByte;
    if (!range(conversation, from, fromByte, to, toByte)) return {};
    return conversation.copy(from, fromByte, to, toByte, markdown);
}

// ---- what the reader does --------------------------------------------------------------------------------------------

void AiTranscript::input(Ui& ui, const AiConversation& conversation) {
    const toolui::Response r = ui.response(rootId_);
    const toolui::Response bar = ui.response(rootId_ + "/bar");
    const auto up = [&](int by) {
        if (by < 0) leave_end(conversation);
        scroll_ += by;
    };
    for (const toolui::Response* w : {&r, &bar})
        if (w->wheel.y != 0.0f && std::isfinite(w->wheel.y)) {
            const float logical = w->preciseWheel ? w->wheel.y : w->wheel.y * ui.input_settings().wheelStep;
            up(static_cast<int>(std::lround(std::clamp(logical, -100000.0f, 100000.0f) * scale_)));
        }
    // The bar.
    const double total = heights_.before(heights_.size()), most = total - view_;
    if ((bar.pressed || bar.clicked()) && most > 0.0) {
        const float room = float(view_) / scale_;
        const float length = std::max(3.0f * ui.theme().size(toolui::Size::Bar), float(room * view_ / total));
        const double offset = follow_ ? most : heights_.before(index_) + delta_;
        const float top = float(std::clamp(offset / most, 0.0, 1.0)) * (room - length);
        if (!barGrab_) {
            const float p = bar.pointer.y;
            barGrab_ = p >= top && p <= top + length ? p - top : length * 0.5f;
        }
        if (room > length) {
            const double to = std::clamp((bar.pointer.y - *barGrab_) / (room - length), 0.0f, 1.0f) * most;
            if (to >= most - 0.5) {
                follow_ = true;
            } else {
                leave_end(conversation);
                jump_ = to;
                scroll_ = 0;
            }
        }
    }
    if (!bar.pressed) barGrab_.reset();

    for (const toolui::FieldInput& in : r.input) {
        if (in.kind == toolui::FieldInput::Kind::Press) {
            // A press on the text takes the keyboard, so that what is selected can be copied from it.
            ui.set_focus(rootId_);
            const Pos p = pos_at(ui, conversation, in.at);
            if (!p.set) continue;
            const auto i = conversation.find(p.item, p.sub);
            if (!i) continue;
            const std::string& text = conversation.block(*i).text;
            if (in.presses >= 3) {
                anchor_ = pos_of(conversation, *i, 0);
                head_ = pos_of(conversation, *i, text.size());
                selecting_ = false;
                continue;
            }
            if (in.presses == 2) {
                std::size_t a = std::min(p.byte, text.size()), b = a;
                while (a > 0 && word_byte(text[a - 1])) --a;
                while (b < text.size() && word_byte(text[b])) ++b;
                anchor_ = pos_of(conversation, *i, a);
                head_ = pos_of(conversation, *i, b);
                selecting_ = false;
                continue;
            }
            head_ = p;
            if (!(in.modifiers & toolui::mods::kShift) || !anchor_.set) anchor_ = p;
            selecting_ = true;
            continue;
        }
        if (in.kind != toolui::FieldInput::Kind::Key) continue;
        const std::uint8_t command = ui.input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
        const int line = static_cast<int>(std::lround(kWheelLine * scale_));
        if (in.modifiers == command && in.key == UiKey::A) select_all(conversation);
        if (in.modifiers == command && in.key == UiKey::C) act_ = Act::Copy;
        if (in.modifiers != 0) continue;
        if (in.key == UiKey::Up) up(-line);
        if (in.key == UiKey::Down) up(line);
        if (in.key == UiKey::PageUp) up(-std::max(line, view_ - line));
        if (in.key == UiKey::PageDown) up(std::max(line, view_ - line));
        if (in.key == UiKey::Home) {
            leave_end(conversation);
            jump_ = 0.0;
        }
        if (in.key == UiKey::End) follow_ = true;
    }
    if (selecting_ && r.dragging) {
        const float y = r.pointer.y * scale_;
        const int most_ = static_cast<int>(std::lround(48.0f * scale_));
        int by = 0;
        if (y < 0.0f) by = -std::min(most_, static_cast<int>(-y) + 1);
        if (y > float(view_)) by = std::min(most_, static_cast<int>(y - float(view_)) + 1);
        if (by) {
            up(by);
            ui.wake_in(1.0 / 30.0);  // it goes on while the pointer stays out
        }
        const Pos p = pos_at(ui, conversation, r.pointer);
        if (p.set) head_ = p;
    }
    if (!r.pressed && !r.dragging) selecting_ = false;
    if (r.context) {
        const Rect at = ui.last_rect(rootId_);
        menuKeyboard_ = false;
        menuAt_ = {at.x + r.pointer.x * scale_, at.y + r.pointer.y * scale_, 1.0f, 1.0f};
        const Pos p = pos_at(ui, conversation, r.pointer);
        constexpr std::size_t kNoBlock = ~std::size_t(0);
        const std::size_t hit = p.set ? conversation.find(p.item, p.sub).value_or(kNoBlock) : kNoBlock;
        menu_.clear();
        const auto item = [this](const char* key, Act act) {
            toolui::menus::Item out = toolui::menus::action(std::string(), [this, act] { act_ = act; });
            out.key = out.atName = key;
            return out;
        };
        const auto label = [&ui](toolui::menus::Item out, const toolui::Text& text) {
            out.label = ui.strings().resolve(text);
            return out;
        };
        toolui::menus::Item copy = label(item("copy", Act::Copy), "editor.ai.menu.copy"_k);
        copy.atName = "textmenu:Copy";  // the names the text menus have everywhere (agent_ui_person.cpp)
        toolui::menus::Item markdown = label(item("copyMarkdown", Act::CopyMarkdown), "editor.ai.menu.markdown"_k);
        copy.enabled = markdown.enabled = has_selection();
        if (!copy.enabled) copy.reason = markdown.reason = ui.strings().resolve("editor.ai.menu.nothing"_k);
        menu_.push_back(std::move(copy));
        menu_.push_back(std::move(markdown));
        menu_.push_back(label(item("selectAll", Act::SelectAll), "editor.ai.menu.all"_k));
        menu_.back().atName = "textmenu:Select all";
        if (hit != kNoBlock && conversation.block(hit).kind == AiBlockKind::Code) {
            actBlock_ = hit;
            menu_.push_back(label(item("copyCode", Act::CopyCode), "editor.ai.menu.code"_k));
        }
    }
}

// ---- declaring -------------------------------------------------------------------------------------------------------

void AiTranscript::declare_block(Ui& ui, const AiConversation& conversation, const AiTranscriptHost& host,
                                 const Shown& at) {
    const AiBlock& b = conversation.block(at.index);
    const Laid& laid = *at.laid;
    const float s = scale_;
    const toolui::Theme& theme = ui.theme();
    const auto logical = [s](int px) { return float(px) / s; };
    NodeDesc box;
    box.kind = "aiBlock";
    box.layout.width = logical(width_);
    box.layout.height = box.layout.minHeight = logical(laid.height);
    box.layout.shrink = 0.0f;
    box.layout.align = toolui::Align::End;  // what is indented leaves its room on the left
    ui.open(laid.key, box);
    NodeDesc above;
    above.layout.height = above.layout.minHeight = logical(laid.above);
    ui.leaf("above", above);
    const float bodyWidth =
        laid.canvas ? laid.canvas->width / s : logical(width_) - float(b.depth) * theme.space(Space::X12);
    if (headed(b)) {
        toolui::Layout row;
        row.direction = toolui::Direction::Row;
        row.width = bodyWidth;
        row.height = row.minHeight = logical(laid.head);
        row.gap = Space::X8;
        row.align = toolui::Align::Center;
        ui.row("head", row);
        if (folding(b)) {
            toolui::ButtonProps fold;
            fold.name = headline(b);
            fold.icon = b.open ? toolui::Icon::ChevronDown : toolui::Icon::ChevronRight;
            if (toolui::button(ui, "fold", fold).clicked && host.fold) {
                leave_end(conversation);
                host.fold(at.index, !b.open);
                ui.invalidate();
            }
        } else {
            if (warning(b)) {
                NodeDesc sign;
                sign.kind = "aiSign";
                sign.role = toolui::Role::Text;
                sign.name = "editor.ai.block.warning"_k;
                sign.decor.icon = toolui::Icon::Warning;
                sign.layout.width = sign.layout.height = theme.font(FontStep::Body) + 3.0f;
                ui.leaf("sign", sign);
            }
            toolui::TextLook look;
            look.bold = b.kind != AiBlockKind::Code;
            look.font = b.kind == AiBlockKind::Code ? FontStep::Small : FontStep::Body;
            toolui::Layout grow;
            grow.grow = 1.0f;
            grow.minWidth = 0.0f;
            ui.text("title", headline(b), look, grow);
            if (b.kind == AiBlockKind::Code) {
                toolui::ButtonProps copy;
                copy.name = "editor.ai.block.copy"_k;
                copy.icon = toolui::Icon::Copy;
                copy.tooltip = "editor.ai.block.copyTip"_k;
                if (toolui::button(ui, "copy", copy).clicked) ui.clipboard().set(conversation.code_of(at.index));
            }
            if (!b.detail.empty()) {
                toolui::TextLook small;
                small.font = FontStep::Small;
                ui.text("estimate", {"editor.ai.block.estimate"_k, Json{{"value", b.detail}}}, small);
            }
        }
        ui.close();
    }
    if (b.kind == AiBlockKind::Picture) {
        toolui::Layout row;
        row.direction = toolui::Direction::Row;
        row.width = bodyWidth;
        row.height = row.minHeight = logical(laid.body);
        row.gap = Space::X8;
        row.wrap = true;
        const bool sheet = !b.info.empty();
        if (sheet) {
            // 1-9 press the numbers while the keyboard is in the block.
            NodeDesc scope;
            scope.layout = row;
            scope.layout.direction = toolui::Direction::Column;
            scope.layout.wrap = false;
            scope.input.shortcutScope = true;
            ui.open("sheet", scope);
            row.height = row.minHeight = toolui::kAuto;
        }
        ui.row("pictures", row);
        for (std::size_t p = 0; p < b.pictures.size() && p < shown_pictures(b); ++p) {
            const std::string& path = b.pictures[p];
            const int number = int(p) + 1;
            const std::optional<toolui::Thumbnail> t = host.picture ? host.picture(path) : std::nullopt;
            NodeDesc picture;
            picture.kind = "aiPicture";
            picture.role = toolui::Role::Button;
            picture.name = t ? toolui::literal_text(path) : toolui::Text("editor.ai.picture.unreadable"_k);
            picture.tooltip = toolui::literal_text(path);
            // A number of a sheet can be chosen whether its thumbnail reads or not.
            picture.enabled = sheet || t.has_value();
            if (!picture.enabled) picture.reason = {"editor.ai.picture.cannot"_k, Json{{"path", path}}};
            if (sheet) {
                picture.name = {"editor.ai.sheets.number"_k, Json{{"n", number}}};
                picture.tooltip = {"editor.ai.sheets.numberTip"_k, Json{{"n", number}}};
                if (number <= 9)
                    picture.input.shortcut = toolui::Shortcut{toolui::UiKey(int(toolui::UiKey::Num0) + number)};
            }
            picture.input.click = picture.input.focus = picture.input.hover = true;
            picture.decor.skin = toolui::Skin::Button;
            if (t) {
                picture.decor.picture = t->view;
                picture.decor.pictureSize = t->size;
                picture.decor.uv0 = t->uv0;
                picture.decor.uv1 = t->uv1;
                picture.decor.nearest = t->nearest;
            } else {
                picture.decor.icon = toolui::Icon::Warning;
            }
            picture.layout.width = picture.layout.height = kThumb;
            const std::string key = "p" + std::to_string(p);
            if (sheet) {
                toolui::Layout cell;
                cell.width = kThumb;
                cell.shrink = 0.0f;
                ui.column(key, cell);
            }
            const std::string id = ui.child_id(key);
            if (sheet) tracked_.emplace_back("ai:sheet:" + b.info + ":" + std::to_string(number), id);
            ui.leaf(key, picture);
            const bool clicked = ui.response(id).clicked();
            if (sheet) {
                NodeDesc under;
                under.role = toolui::Role::Text;
                under.name = under.text = toolui::literal_text("#" + std::to_string(number));
                under.decor.ink = ColorRole::TextDim;
                under.layout.height = theme.size(toolui::Size::Control);
                ui.leaf("n", under);
                ui.close();  // the cell
            }
            if (clicked && sheet) {
                if (host.sheet) host.sheet(b.info, number);
            } else if (clicked) {
                large_ = path;
                ui.invalidate();
            }
        }
        ui.close();
        if (sheet) {
            toolui::ButtonProps open;
            open.name = "editor.ai.sheets.openSheet"_k;
            open.tooltip = "editor.ai.sheets.openSheetTip"_k;
            open.layout.alignSelf = toolui::Align::Start;
            tracked_.emplace_back("ai:sheet:" + b.info, ui.child_id("open"));
            if (toolui::button(ui, "open", open).clicked && host.sheet) host.sheet(b.info, 0);
            ui.close();  // the block
        }
    } else if (laid.canvas) {
        std::shared_ptr<const toolui::Canvas> canvas = laid.canvas;
        std::size_t from, fromByte, to, toByte;
        if (range(conversation, from, fromByte, to, toByte) && at.index >= from && at.index <= to) {
            const std::size_t a = at.index == from ? fromByte : 0;
            const std::size_t z = at.index == to ? toByte : b.text.size();
            if (z > a) {
                const bool focused = ui.focus().starts_with(rootId_);
                auto chosen = std::make_shared<toolui::Canvas>();
                chosen->width = canvas->width;
                chosen->height = canvas->height;
                auto below = std::make_shared<toolui::Canvas>(*canvas);
                below->texts.clear();
                chosen->below = std::move(below);
                for (Rect r : laid.text->selection(a, z)) {
                    r.x += float(laid.textX);
                    r.y += float(laid.textY);
                    chosen->under.push_back({r, theme.color(focused ? ColorRole::Selected : ColorRole::Pressed)});
                }
                chosen->texts = canvas->texts;
                if (focused && !chosen->texts.empty())
                    chosen->texts.front().spans.push_back({a, z, theme.color(ColorRole::OnSelected).to_rgba8()});
                canvas = std::move(chosen);
            }
        }
        NodeDesc text;
        text.kind = "aiText";
        text.role = toolui::Role::Text;
        text.name = toolui::literal_text(laid.name);
        text.canvas = canvas;
        text.layout.width = canvas->width / s;
        text.layout.height = text.layout.minHeight = canvas->height / s;
        // The last of the assistant's paragraphs in sight is what an autotest right-clicks.
        if (b.kind == AiBlockKind::Paragraph && !b.plain) tracked_.emplace_back("ai:message", ui.child_id("text"));
        ui.open("text", text);
        for (std::size_t l = 0; l < laid.links.size(); ++l) {
            const Link& link = laid.links[l];
            NodeDesc node;
            node.kind = "aiLink";
            node.role = toolui::Role::Link;
            node.name = toolui::literal_text(link.target);
            node.tooltip = {"editor.ai.menu.open"_k, Json{{"name", link.target}}};
            node.input.click = node.input.focus = node.input.hover = true;
            node.layout.width = link.rect.w / s;
            node.layout.height = link.rect.h / s;
            node.placed = toolui::Placed{Vec2{link.rect.x, link.rect.y}, 1.0f};
            const std::string key = "l" + std::to_string(l);
            const std::string id = ui.child_id(key);
            ui.leaf(key, node);
            if (ui.response(id).clicked() && host.openLink) host.openLink(link.target);
        }
        ui.close();
    }
    if (laid.foot && host.buttons) {
        buttons_.clear();
        host.buttons(b, buttons_);
        toolui::Layout row;
        row.direction = toolui::Direction::Row;
        row.width = bodyWidth;
        row.gap = Space::X8;
        row.paddingY = Space::X2;
        row.align = toolui::Align::Center;
        row.wrap = true;
        row.shrink = 0.0f;
        const std::string foot = ui.child_id("foot");
        ui.row("foot", row);
        for (const AiBlockButton& one : buttons_) {
            toolui::ButtonProps props;
            props.name = one.name;
            props.tooltip = one.tooltip;
            props.enabled = one.enabled;
            props.reason = one.reason;
            if (one.primary) props.style = toolui::ButtonStyle::Primary;
            const std::string id = ui.child_id(one.key);
            if (!one.track.empty()) tracked_.emplace_back(one.track, id);
            if (toolui::button(ui, one.key, props).clicked && host.press) host.press(b, one.key);
        }
        ui.close();
        // Narrow or with large text the buttons take more lines: the block takes what they took.
        const Rect took = ui.last_rect(foot);
        const int height = static_cast<int>(std::ceil(took.h));
        if (took.h > 0.0f && std::abs(height - laid.foot) > 1) {
            feet_[id_of(b.item, b.sub)] = height;
            const auto again = laid_.find(id_of(b.item, b.sub));
            if (again != laid_.end()) again->second.height = 0;
            ui.invalidate();
        }
    }
    ui.close();
}

// ---- the rows of a run's changes -------------------------------------------------------------------------------------

namespace {

constexpr std::size_t kTip = 1500;  // bytes of one value in a row's tooltip

std::optional<Color> colour_of(const std::string& text) {
    if ((text.size() != 7 && text.size() != 9) || text[0] != '#') return std::nullopt;
    std::uint32_t v = 0;
    for (std::size_t i = 1; i < text.size(); ++i) {
        const char c = text[i];
        const int d = c >= '0' && c <= '9' ? c - '0' : c >= 'a' && c <= 'f' ? c - 'a' + 10 : -1;
        if (d < 0) return std::nullopt;
        v = v * 16 + static_cast<std::uint32_t>(d);
    }
    if (text.size() == 7) v = (v << 8) | 0xFFu;
    const auto byte = [v](int shift) { return static_cast<float>((v >> shift) & 0xFFu) / 255.0f; };
    return Color(byte(24), byte(16), byte(8), byte(0));
}

std::string whole_value(const Json& v, const std::string& read) {
    std::string out = v.is_string()                             ? v.get<std::string>()
                      : v.is_structured() && read.size() >= 200 ? v.dump(-1, ' ', false, Json::error_handler_t::replace)
                                                                : read;
    if (out.size() <= kTip) return out;
    std::size_t end = kTip;
    while (end > 0 && (static_cast<unsigned char>(out[end]) & 0xC0) == 0x80) --end;
    return out.substr(0, end) + "...";
}

void swatch(Ui& ui, std::string_view key, Color colour, float scale) {
    const toolui::Theme& theme = ui.theme();
    const float side = theme.size(toolui::Size::Box);
    auto canvas = std::make_shared<toolui::Canvas>();
    canvas->width = canvas->height = std::round(side * scale);
    toolui::CanvasOp box;
    box.kind = toolui::CanvasOp::Kind::Box;
    box.color = colour;
    box.radius = theme.radius(toolui::Radius::Small) * scale;
    box.p[0] = {0.0f, 0.0f};
    box.p[1] = {canvas->width, canvas->height};
    canvas->ops.push_back(box);
    toolui::CanvasOp line = box;
    line.kind = toolui::CanvasOp::Kind::Border;
    line.color = theme.color(ColorRole::LineStrong);
    line.width = std::max(1.0f, std::round(scale));
    canvas->ops.push_back(line);
    NodeDesc node;
    node.kind = "aiSwatch";
    node.canvas = std::move(canvas);
    node.layout.width = node.layout.height = node.canvas->width / scale;
    node.layout.shrink = 0.0f;
    ui.leaf(key, node);
}

}  // namespace

// A group (an entity, the scene's settings, a file), one of its entries, or the note of what is left out. The buttons
// are there while the pointer or the keyboard is on the row.
void AiTranscript::declare_row(Ui& ui, const AiConversation& conversation, const AiTranscriptHost& host,
                               const Shown& at) {
    const AiBlock& b = conversation.block(at.index);
    const Laid& laid = *at.laid;
    const toolui::Theme& theme = ui.theme();
    const float height = float(laid.height) / scale_;
    toolui::TextLook dim;
    dim.font = FontStep::Small;
    const auto words = [&](std::string_view key, const toolui::Text& text, const toolui::TextLook& look, float grow) {
        toolui::Layout layout;
        layout.grow = grow;
        layout.shrink = 1.0f;
        layout.minWidth = 0.0f;
        ui.text(key, text, look, layout);
    };

    NodeDesc row;
    row.kind = "aiChange";
    row.layout.direction = toolui::Direction::Row;
    row.layout.width = float(width_) / scale_;
    row.layout.height = row.layout.minHeight = height;
    row.layout.shrink = 0.0f;
    row.layout.align = toolui::Align::Center;
    row.layout.gap = Space::X6;
    row.layout.paddingX = Space::X8;
    const std::string id = ui.child_id(laid.key);
    if (b.kind == AiBlockKind::ChangeNote || !b.changes) {
        ui.open(laid.key, row);
        words("note",
              {b.info == "noScene"        ? "editor.ai.changes.noScene"_k
               : b.info == "noCheckpoint" ? "editor.ai.changes.noCheckpoint"_k
                                          : "editor.ai.changes.omitted"_k,
               Json{{"count", b.files}}},
              dim, 1.0f);
        ui.close();
        return;
    }
    const ChangeModel& m = *b.changes;
    const ChangeMarks none;
    const ChangeMarks& marks = b.marks ? *b.marks : none;
    const bool group = b.kind == AiBlockKind::ChangeGroup;
    if (group ? b.row >= m.groups.size() : b.row >= m.changes.size()) return;

    // The marks of what the row stands for.
    std::size_t first = b.row, count = 1;
    if (group) {
        first = m.groups[b.row].first;
        count = std::min<std::size_t>(m.groups[b.row].count, m.changes.size() - std::min(m.changes.size(), first));
    }
    std::size_t kept = 0, undone = 0;
    for (std::size_t i = first; i < first + count; ++i) {
        kept += marks.of(i) == ChangeMark::Kept;
        undone += marks.of(i) == ChangeMark::Undone;
    }

    const auto within = [&id](const std::string& node) {
        return node.starts_with(id) && (node.size() == id.size() || node[id.size()] == '/');
    };
    const bool hot = within(ui.focus()) || within(ui.hot());

    row.role = toolui::Role::Row;
    row.name = toolui::literal_text(laid.name);
    row.input.click = row.input.focus = row.input.hover = true;
    row.decor.skin = toolui::Skin::Row;
    if (!group) {
        const Change& c = m.changes[b.row];
        if (c.kind == ChangeKind::Field)
            row.tooltip =
                toolui::literal_text(c.component + "." + c.field + "\n" + whole_value(c.before, c.beforeText) +
                                     "\n-> " + whole_value(c.after, c.afterText));
    }
    ui.open(laid.key, row);
    if (ui.response(id).clicked()) {
        ui.set_focus(id);  // the view takes it for a press on its text: a row keeps it, for Enter and Tab
        if (host.change) host.change(b, "open");
    }

    if (group) {
        const ChangeGroup& g = m.groups[b.row];
        if (b.folds) {
            toolui::ButtonProps fold;
            fold.name = g.title.empty() ? toolui::Text("editor.ai.changes.settings"_k) : toolui::literal_text(g.title);
            fold.icon = b.open ? toolui::Icon::ChevronDown : toolui::Icon::ChevronRight;
            fold.bare = true;
            if (toolui::button(ui, "fold", fold).clicked && host.fold) {
                leave_end(conversation);
                host.fold(at.index, !b.open);
                ui.invalidate();
            }
        }
        toolui::TextLook strong;
        strong.bold = true;
        words("title", g.settings ? toolui::Text("editor.ai.changes.settings"_k) : toolui::literal_text(b.text), strong,
              1.0f);
        if (!g.isFile) words("count", {"editor.ai.changes.entries"_k, Json{{"count", count}}}, dim, 0.0f);
    } else {
        const Change& c = m.changes[b.row];
        NodeDesc indent;
        indent.layout.width = theme.space(Space::X16);
        indent.layout.shrink = 0.0f;
        ui.leaf("indent", indent);
        const std::string what = c.field.empty() ? c.component : c.component + "." + c.field;
        const auto kind = [&](const toolui::Text& text) { words("kind", text, toolui::TextLook{}, 1.0f); };
        switch (c.kind) {
            case ChangeKind::Field: {
                words("what", toolui::literal_text(what), dim, 0.0f);
                const std::optional<Color> was = c.colour ? colour_of(c.beforeText) : std::nullopt;
                const std::optional<Color> is = c.colour ? colour_of(c.afterText) : std::nullopt;
                if (was) swatch(ui, "wasColour", *was, scale_);
                words("was", toolui::literal_text(c.tooLarge ? std::string("...") : c.beforeText), dim, 0.0f);
                NodeDesc arrow;
                arrow.decor.icon = toolui::Icon::ChevronRight;
                arrow.decor.ink = ColorRole::TextDim;
                arrow.layout.width = arrow.layout.height = theme.size(toolui::Size::Box);
                arrow.layout.shrink = 0.0f;
                ui.leaf("to", arrow);
                if (is) swatch(ui, "isColour", *is, scale_);
                words("is", toolui::literal_text(c.tooLarge ? std::string("...") : c.afterText), toolui::TextLook{},
                      1.0f);
                break;
            }
            case ChangeKind::ComponentAdded:
                kind({"editor.ai.changes.componentAdded"_k, Json{{"name", c.component}}});
                break;
            case ChangeKind::ComponentRemoved:
                kind({"editor.ai.changes.componentRemoved"_k, Json{{"name", c.component}}});
                break;
            case ChangeKind::EntityAdded:
                kind(c.children ? toolui::Text("editor.ai.changes.entityAdded"_k, Json{{"count", c.children}})
                                : toolui::Text("editor.ai.changes.entityAddedAlone"_k));
                break;
            case ChangeKind::EntityRemoved:
                kind(c.children ? toolui::Text("editor.ai.changes.entityRemoved"_k, Json{{"count", c.children}})
                                : toolui::Text("editor.ai.changes.entityRemovedAlone"_k));
                break;
            case ChangeKind::EntityMoved:
                if (c.beforeText != c.afterText)
                    kind({"editor.ai.changes.reparented"_k, Json{{"from", c.beforeText}, {"to", c.afterText}}});
                else
                    kind("editor.ai.changes.reordered"_k);
                break;
            case ChangeKind::File: words("what", toolui::literal_text(laid.name), dim, 1.0f); break;
        }
        if (!b.reverted && marks.of(b.row) != ChangeMark::Undone && host.stale && host.stale(b)) {
            NodeDesc sign;
            sign.kind = "aiSign";
            sign.role = toolui::Role::Text;
            sign.name = "editor.ai.changes.stale"_k;
            sign.tooltip = "editor.ai.changes.stale"_k;
            sign.decor.icon = toolui::Icon::Warning;
            sign.decor.tip = true;
            sign.input.hover = true;
            sign.layout.width = sign.layout.height = theme.size(toolui::Size::Box);
            sign.layout.shrink = 0.0f;
            ui.leaf("stale", sign);
        }
    }

    if (!b.reverted) {
        if (undone == count)
            words("mark", "editor.ai.changes.undone"_k, dim, 0.0f);
        else if (kept + undone == count)
            words("mark", "editor.ai.changes.kept"_k, dim, 0.0f);
        const auto act = [&](const char* key, const toolui::Text& name, const toolui::Text& tip, toolui::Icon icon) {
            toolui::ButtonProps props;
            props.name = name;
            props.tooltip = tip;
            props.icon = icon;
            props.bare = true;
            const std::string button = ui.child_id(key);
            tracked_.emplace_back(std::string("ai:change:") + key, button);
            if (toolui::button(ui, key, props).clicked && host.change) host.change(b, key);
        };
        if (hot) {
            if (kept + undone < count)
                act("keep", "editor.ai.changes.keep"_k, "editor.ai.changes.keepTip"_k, toolui::Icon::Check);
            if (undone < count)
                act("undo", "editor.ai.changes.undo"_k, "editor.ai.changes.undoTip"_k, toolui::Icon::Undo);
            if (undone > 0) act("redo", "editor.ai.changes.redo"_k, "editor.ai.changes.redoTip"_k, toolui::Icon::Redo);
        }
    }
    ui.close();
}

void AiTranscript::declare_menu(Ui& ui, const AiConversation& conversation, const AiTranscriptHost&) {
    if (!menu_.empty()) {
        toolui::PopupMenuProps popup;
        popup.name = "editor.ai.menu.name"_k;
        popup.items = menu_;
        popup.where.rect = menuAt_;
        popup.keyboard = menuKeyboard_;
        if (toolui::popup_menu(ui, "menu", popup).closed) {
            menu_.clear();
            ui.invalidate();
        }
    }
    if (act_ == Act::None) return;
    if (act_ == Act::SelectAll) {
        select_all(conversation);
        ui.invalidate();
    } else if (act_ == Act::CopyCode) {
        ui.clipboard().set(conversation.code_of(actBlock_));
    } else if (has_selection()) {
        ui.clipboard().set(selected_text(conversation, act_ == Act::CopyMarkdown));
    }
    act_ = Act::None;
}

void AiTranscript::declare_large(Ui& ui, const AiTranscriptHost& host) {
    if (large_.empty()) return;
    // The whole picture when the host has it read; the small one stands in until then.
    std::optional<toolui::Thumbnail> t = host.full ? host.full(large_) : std::nullopt;
    if (!t && host.picture) t = host.picture(large_);
    const Rect window{0.0f, 0.0f, float(ui.frame_size().width), float(ui.frame_size().height)};  // the whole window
    const std::string id = ui.child_id("large");
    if (!t || ui.response(id).dismissed || ui.response(id + "/close").clicked()) {
        large_.clear();
        ui.invalidate();
        return;
    }
    NodeDesc dialog;
    dialog.kind = "aiLarge";
    dialog.role = toolui::Role::Group;
    dialog.name = toolui::literal_text(large_);
    toolui::Overlay where;
    where.rect = window;
    where.side = toolui::Side::Center;
    dialog.overlay = where;
    dialog.decor.skin = toolui::Skin::Dialog;
    dialog.input.modal = true;
    dialog.input.dismiss = toolui::Dismiss::Outside;
    dialog.layout.gap = Space::X8;
    dialog.layout.paddingX = dialog.layout.paddingY = Space::X12;
    dialog.layout.align = toolui::Align::Center;
    ui.open("large", dialog);
    // As large as fits, and no larger than it is.
    const float room = 0.9f / scale_;
    const float beside = 2.0f * ui.theme().size(toolui::Size::Control);  // the button and the margins
    const float fit = std::min({1.0f / scale_, window.w * room / std::max(1.0f, t->size.x),
                                std::max(48.0f, window.h * room - beside) / std::max(1.0f, t->size.y)});
    NodeDesc picture;
    picture.kind = "aiPicture";
    picture.role = toolui::Role::Text;
    picture.name = toolui::literal_text(large_);
    picture.decor.picture = t->view;
    picture.decor.pictureSize = t->size;
    picture.decor.uv0 = t->uv0;
    picture.decor.uv1 = t->uv1;
    picture.decor.nearest = t->nearest;
    picture.layout.width = std::max(48.0f, t->size.x * fit);
    picture.layout.height = std::max(48.0f, t->size.y * fit);
    ui.leaf("picture", picture);
    toolui::ButtonProps close;
    close.name = "editor.ai.picture.close"_k;
    toolui::button(ui, "close", close);
    ui.close();
}

void AiTranscript::reset() {
    heights_ = Heights();
    revisions_.clear();
    laid_.clear();
    feet_.clear();
    shown_.clear();
    tracked_.clear();
    follow_ = true;
    item_ = sub_ = 0;
    index_ = 0;
    delta_ = 0;
    mark_ = unseen_ = 0;
    jump_.reset();
    barGrab_.reset();
    anchor_ = head_ = Pos{};
    selecting_ = false;
    menu_.clear();
    large_.clear();
}

void AiTranscript::declare(Ui& ui, std::string_view key, AiConversation& conversation, const AiTranscriptHost& host) {
    ++build_;
    tracked_.clear();
    rootId_ = ui.child_id(key);
    const float s = ui.scale();
    const toolui::Theme& theme = ui.theme();
    const std::uint64_t look = (std::uint64_t(theme.color(ColorRole::Text).to_rgba8()) << 32) ^
                               theme.color(ColorRole::Sunken).to_rgba8() ^
                               static_cast<std::uint64_t>(std::lround(s * 1000.0f)) << 16 ^
                               static_cast<std::uint64_t>(std::lround(theme.font(FontStep::Body) * 100.0f));
    look_ = look;
    scale_ = s;
    line_ = theme.font(FontStep::Body) * s * 1.35f;
    row_ = std::round(theme.size(toolui::Size::Control) * s);
    const float bar = theme.size(toolui::Size::Bar);
    const Rect was = ui.last_rect(rootId_);
    const int pad = static_cast<int>(std::lround(theme.space(Space::X12) * s));
    const int full = was.w > 0.0f ? static_cast<int>(was.w) : static_cast<int>(std::lround(360.0f * s));
    width_ =
        std::max(static_cast<int>(std::lround(120.0f * s)), full - static_cast<int>(std::lround(bar * s)) - 2 * pad);
    pad_ = pad;
    view_ = was.h > 0.0f ? static_cast<int>(was.h) : static_cast<int>(std::lround(480.0f * s));
    perLine_ = std::max(8.0f, float(width_) / (theme.font(FontStep::Body) * s * 0.5f));

    take_changes(ui, conversation);
    scroll_ = 0;
    jump_.reset();
    input(ui, conversation);
    place(ui, conversation, host);

    NodeDesc root;
    root.kind = "aiTranscript";
    root.role = toolui::Role::Group;
    root.name = "editor.ai.transcript.name"_k;
    root.layout.direction = toolui::Direction::Row;
    root.layout.grow = 1.0f;
    root.layout.minWidth = root.layout.minHeight = 0.0f;
    root.input.click = root.input.drag = root.input.presses = root.input.focus = root.input.arrows = true;
    root.input.context = root.input.wheel = true;
    root.input.wheelAxes = toolui::ScrollAxis::Y;
    const double total = heights_.before(heights_.size()), most = total - view_;
    const double offset = follow_ ? std::max(0.0, most) : heights_.before(index_) + delta_;
    root.input.wheelAtStart = most <= 0.5 || (!follow_ && offset <= 0.5);
    root.input.wheelAtEnd = follow_;
    ui.open(key, root);

    NodeDesc body;
    body.kind = "aiBody";
    body.layout.scroll = toolui::ScrollAxis::Y;
    body.layout.ownScroll = true;
    body.layout.grow = 1.0f;
    body.layout.minWidth = body.layout.minHeight = 0.0f;
    body.layout.paddingX = Space::X12;
    body.input.passThrough = false;
    ui.open("body", body);
    if (!conversation.size()) {
        const std::pair<const char*, toolui::TextKey> hints[] = {{"empty", "editor.ai.transcript.empty"_k},
                                                                 {"picture", "editor.ai.transcript.emptyPicture"_k}};
        for (const auto& [at, words] : hints) {
            toolui::TextLook wrap;
            wrap.wrap = true;
            NodeDesc hint;
            hint.kind = "text";
            hint.role = toolui::Role::Text;
            hint.text = words;
            hint.look = wrap;
            hint.decor.ink = ColorRole::TextDim;
            hint.layout.paddingY = Space::X8;
            ui.leaf(at, hint);
        }
    }
    for (const Shown& one : shown_) {
        if (change_row(conversation.block(one.index)))
            declare_row(ui, conversation, host, one);
        else
            declare_block(ui, conversation, host, one);
    }
    ui.close();
    // In logical units: the first block starts above the view by what is left of it.
    ui.set_scroll(rootId_ + "/body", {0.0f, shown_.empty() ? 0.0f : float(-shown_.front().top) / s});

    NodeDesc track;
    track.kind = "scrollBar";
    track.input.click = track.input.drag = track.input.wheel = true;
    track.input.wheelAxes = toolui::ScrollAxis::Y;
    track.layout.width = bar;
    track.layout.shrink = 0.0f;
    track.layout.scroll = toolui::ScrollAxis::Y;
    track.layout.ownScroll = true;
    ui.open("bar", track);
    if (most > 0.5) {
        const float height = float(view_) / s;
        const float least = std::min(height, 3.0f * bar);
        const float length = std::min(height, std::max(least, float(height * view_ / total)));
        const float top = float(std::clamp(offset / most, 0.0, 1.0)) * (height - length);
        NodeDesc room;
        room.layout.height = room.layout.minHeight = 0.0f;
        room.layout.grow = top;
        ui.leaf("above", room);
        NodeDesc thumb;
        thumb.kind = "thumb";
        thumb.decor.skin = toolui::Skin::Thumb;
        thumb.layout.height = thumb.layout.minHeight = least;
        thumb.layout.grow = length - least;
        ui.leaf("thumb", thumb);
        room.layout.grow = std::max(0.0f, height - length - top);
        ui.leaf("below", room);
    }
    ui.close();

    if (!follow_) {
        NodeDesc over;
        toolui::Overlay where;
        where.side = toolui::Side::Below;
        where.inside = true;
        over.overlay = where;
        over.input.hollow = true;
        over.layout.direction = toolui::Direction::Row;
        over.layout.justify = toolui::Justify::Center;
        over.layout.paddingX = over.layout.paddingY = Space::X8;
        ui.open("end", over);
        toolui::ButtonProps go;
        go.name = unseen_ ? toolui::Text("editor.ai.transcript.endNew"_k, Json{{"count", unseen_}})
                          : toolui::Text("editor.ai.transcript.end"_k);
        go.style = toolui::ButtonStyle::Primary;
        go.tooltip = "editor.ai.transcript.endTip"_k;
        tracked_.emplace_back("ai:jump", ui.child_id("go"));
        if (toolui::button(ui, "go", go).clicked) {
            follow_ = true;
            ui.invalidate();
        }
        ui.close();
    }
    declare_menu(ui, conversation, host);
    declare_large(ui, host);
    ui.close();
    const toolui::DropHover hover = ui.drop_target(rootId_);
    if (host.attach && hover.data && hover.data->kind == toolui::kFilesKind) {
        ui.drop_verdict(toolui::drop_accept());
        if (hover.dropped)
            for (const Json& path : hover.data->data)
                if (path.is_string()) host.attach(path.get<std::string>());
    }
    // Laid out for the size it had: a build with another one asks for another.
    ui.expect_size(rootId_, {was.w, was.h});

    // What was not seen for a while is laid out again when it is.
    if (laid_.size() > shown_.size() + kKept) {
        const std::uint64_t now = build_;
        for (auto it = laid_.begin(); it != laid_.end();) it = it->second.used != now ? laid_.erase(it) : std::next(it);
    }
}

}  // namespace fa::editor
