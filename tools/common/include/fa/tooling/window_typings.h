// The TypeScript declarations of a project's windows (tools/windows/<id>.js, docs/PROJECT_WINDOWS.md): the module
// "factoria:window" with Window, Ctx, Event and every kind of node with its properties. They are written from the table
// the toolkit checks a tree against (toolui::KindTable), never by hand, and go at the end of a project's
// types/factoria.d.ts (export_typescript of a project).
#pragma once

#include <string>

#include "fa/toolui/data.h"

namespace fa {

std::string window_typings(const toolui::KindTable& kinds = toolui::KindTable::standard());

}  // namespace fa
