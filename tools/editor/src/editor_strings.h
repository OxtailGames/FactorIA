// The editor's own texts: strings/<language>/<area>.json, embedded in the editor. A language is a folder there (its
// "$name" says what it is called) and, for the toolkit's own words, tools/toolui/strings/<language>.json; no code
// (docs/design/TOOLUI.md, "Texts").
#pragma once

#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/text.h"

namespace fa::editor {

// Adds the editor's tables to `strings`: English and the language in use at once, the others when they are chosen.
void add_editor_strings(toolui::Strings& strings);

// The languages a person is offered, and the system's can bring: those whose tables are whole. The others are there to be
// worked on: "language" in editor_interface.json, written by hand, shows one, and the tests read them.
bool language_offered(std::string_view language);
// The language to start in on a system that prefers `wanted`, in that order.
std::string system_language(const toolui::Strings& strings, const std::vector<std::string>& wanted);

// An explanation whose English is in the code (the doc string of a field, a component or a command): what table
// "reference" of the language in use says for reference.<kind>.<name>, else the English.
toolui::Text described(const toolui::Strings& strings, std::string_view kind, std::string_view name,
                       std::string_view english);

// The English of a text where there is no window to ask (a model that answers with an Error). Reads the tables once, at
// the first call.
std::string english_of(const toolui::Text& text);

// An engine error on one line: its message and, when there is one, its hint. The words are the engine's, shown as they are.
inline toolui::Text with_hint(const std::string& message, const std::string& hint) {
    using toolui::operator""_k;
    if (hint.empty()) return toolui::literal_text(message);
    return toolui::Text("editor.common.withHint"_k, Json{{"message", message}, {"hint", hint}});
}

// Two whole sentences, one after the other; an empty one is left out.
inline toolui::Text two_sentences(const toolui::Text& first, const toolui::Text& second) {
    using toolui::operator""_k;
    if (second.empty()) return first;
    if (first.empty()) return second;
    return toolui::Text("editor.common.twoSentences"_k, Json{{"first", first}, {"second", second}});
}

}  // namespace fa::editor
