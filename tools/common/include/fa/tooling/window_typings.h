// The TypeScript declarations of a project's windows (tools/windows/<id>.js, docs/PROJECT_WINDOWS.md), Inspector
// controls and actions (docs/EXTENDING_EDITOR.md): the module "factoria:window". The kinds of node and their properties
// are written from the table the toolkit checks a tree against (toolui::KindTable), never by hand; the exports and `ctx`
// of the three kinds of file are written here. It goes at the end of a project's types/factoria.d.ts
// (export_typescript of a project).
#pragma once

#include <string>

#include "fa/toolui/data.h"

namespace fa {

// The one node only an Inspector control's tree has: {kind: "field", id}. The editor gives it its drawing.
toolui::KindSpec inspector_field_kind();

std::string window_typings(const toolui::KindTable& kinds = toolui::KindTable::standard());

}  // namespace fa
