// The reader of Markdown (docs/design/TOOLUI_WIDGETS.md): a scroll area that shows a MarkdownDoc made of toolkit
// nodes. Only the blocks in sight are laid out and declared, so a long page costs what a short one does. The text is
// not trusted: the widget opens, fetches and runs nothing. A pressed link is only reported, its tooltip says where it
// goes, pictures are never loaded, and Copy puts a block of code on the clipboard as it is.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>

#include "fa/toolui/markdown.h"
#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

// Where a document is read, kept by the host (to go back to it, to jump to a heading or to a match). The widget writes
// it at every build; with `jump` it goes there instead, once.
struct MarkdownPlace {
    std::uint32_t block = 0;
    float offset = 0.0f;  // logical units from the top of the block; negative: that much above it
    bool jump = true;
};

struct MarkdownProps {
    std::shared_ptr<const MarkdownDoc> doc;
    MarkdownPlace* place = nullptr;
    std::span<const MarkdownMatch> matches;  // marked, in the order of MarkdownDoc::find
    std::size_t current = std::size_t(-1);   // of them, the one that stands out
    Text name;                               // of the page
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

struct MarkdownResult : WidgetResult {
    std::optional<std::string> link;  // the target of the link that was pressed: the host decides what it does
    bool copied = false;              // a block of code went to the clipboard
};

MarkdownResult markdown(Ui& ui, std::string_view key, const MarkdownProps& props);

}  // namespace fa::toolui
