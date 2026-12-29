// The editor's own texts: strings/<language>/<area>.json, embedded in the editor. A language is a folder there (its
// "$name" says what it is called) and, for the toolkit's own words, tools/toolui/strings/<language>.json; no code
// (docs/design/TOOLUI.md, "Texts").
#pragma once

#include "fa/toolui/text.h"

namespace fa::editor {

// Adds the editor's tables to `strings`: English and the language in use at once, the others when they are chosen.
void add_editor_strings(toolui::Strings& strings);

}  // namespace fa::editor
