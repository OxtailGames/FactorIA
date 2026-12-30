#include "text_input_bridge.h"

#include <utility>

#include "fa/core/utf8.h"
#include "fa/platform/app.h"
#include "fa/platform/ime.h"
#include "fa/platform/input.h"

namespace fa::editor {

namespace {

// A key the input method took reaches nobody else: a frame has to hear of it.
struct Wake final : InputObserver {
    void observe_text(std::uint32_t) override { app_note_event("ime"); }
    void observe_composition() override { app_note_event("ime"); }
};
Wake g_wake;

std::string printable_utf8(const std::u32string& text) {
    std::string out;
    for (const char32_t c : text)
        if (c >= 32 && c != 127) utf8_append(out, c);
    return out;
}

}  // namespace

TextInputBridge::TextInputBridge() : sink_(std::make_unique<Input>()) {
    sink_->set_observer(&g_wake);
    ime_tool_attach(sink_.get());
}

TextInputBridge::~TextInputBridge() { ime_tool_attach(nullptr); }

void TextInputBridge::pump(toolui::Ui& ui, double now) {
    // First: a composition the toolkit ended must not be read again from the sink.
    follow(ui.text_input());
    if (!sink_->text_input().empty()) {
        const std::string text = printable_utf8(sink_->text_input());
        sink_->begin_frame();  // the text is read: the composition stays
        if (!text.empty()) {
            // Text that ends a composition is its commit; the emoji picker or dictation alone types.
            (void)ui.feed(preedit_.empty() ? toolui::InputEvent::typed(text, now)
                                           : toolui::InputEvent::commit(text, now));
            preedit_.clear();
            caret_ = selection_ = 0;
        }
    }
    std::string preedit;
    int caret = 0, selection = 0;
    if (sink_->composing()) {
        preedit = printable_utf8(sink_->composition_text());
        caret = sink_->composition_caret();
        selection = sink_->composition_selection_length();
    }
    if (preedit != preedit_ || caret != caret_ || selection != selection_) {
        preedit_ = preedit;
        caret_ = caret;
        selection_ = selection;
        (void)ui.feed(toolui::InputEvent::composition(std::move(preedit), caret, selection, now));
        // A composition the method itself gave up is not one to cancel: it may have begun another by the next call.
        if (preedit_.empty()) cancels_ = ui.text_input().cancels;
    }
    follow(ui.text_input());
}

void TextInputBridge::follow(const toolui::TextInputState& state) {
    if (state.cancels != cancels_) {
        cancels_ = state.cancels;
        ime_tool_cancel();
        if (sink_->composing()) sink_->on_composition_cancel();
        preedit_.clear();
        caret_ = selection_ = 0;
    }
    const bool wanted = state.wanted && !state.secret;
    ime_tool_set_enabled(wanted);
    if (wanted && state.caret.h > 0.0f) ime_tool_set_caret_rect(state.caret);  // empty until the field has drawn it
}

}  // namespace fa::editor
