#pragma once
// What the frame's toolbar, status line and play bar say, and what of the frame goes to the layout file, kept from one
// build to the next: a text is made again only when what it says changed, so an unchanged frame asks the heap for
// nothing (shell_editor.cpp).
#include <cstddef>
#include <string>
#include <string_view>

#include "fa/toolui/text.h"

namespace fa::editor {

using toolui::operator""_k;

// The switches of the editor's that the layout file keeps, as plain values to compare.
struct ShellPrefs {
    bool drawOnDemand = false, playFullWindow = false, keepRewind = false;
    double aiInputHeight = 0, rewindSeconds = 0, rewindMB = 0;
    int viewportView = 0;
    bool buttonNames = true, reduceMotion = false;  // of the interface settings (interface_settings.h)
    bool operator==(const ShellPrefs&) const = default;
};

class BarText {
public:
    // "<project>  /  <name of the scene>", with " *" when something of it is not saved.
    const toolui::Text& title(std::string_view project, std::string_view scenePath, bool unsaved);
    // The scene shown. While the game runs another one than the edited one, both.
    const toolui::Text& scene(std::string_view shown, std::string_view edited, bool unsaved);
    const toolui::Text& fps(float fps);
    const toolui::Text& entities(std::size_t count);
    const toolui::Text& errors(int count);  // "1 script error", "0 script errors"
    const toolui::Text& view(int width, int height, float scale);
    const toolui::Text& playing() const { return playing_; }
    const toolui::Text& paused() const { return paused_; }
    const toolui::Text& report_hint() const { return reportHint_; }
    // Why Play is off while an AI run edits. `make` gives the text; it is called when `signature` (of what the text
    // says) changes.
    template <class Make>
    const toolui::Text& note(std::size_t signature, Make&& make) {
        if (note_.empty() || signature != noteSignature_) {
            note_ = make();
            noteSignature_ = signature;
        }
        return note_;
    }

private:
    struct Made {
        std::string a, b;  // what `text` was made from
        bool flag = false;
        toolui::Text text;
        bool is(std::string_view x, std::string_view y, bool f) const {
            return !text.empty() && a == x && b == y && flag == f;
        }
    };
    static const toolui::Text& said(toolui::Text& slot, std::string_view now);

    Made title_, scene_;
    toolui::Text fps_, entities_, errors_, view_, note_;
    toolui::Text playing_ = "editor.bar.playing"_k, paused_ = "editor.bar.paused"_k,
                 reportHint_ = "editor.bar.reportHint"_k;
    int errorCount_ = -1;
    std::size_t entityCount_ = static_cast<std::size_t>(-1);
    std::size_t noteSignature_ = 0;
};

}  // namespace fa::editor
