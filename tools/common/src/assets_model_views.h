// The view modes of the software model view as commands show them (M88): the texture sizes UvDensity needs, the legend under a picture,
// and assets.compare_models. Private to tools/common.
#pragma once

#include <map>
#include <string>
#include <utility>

#include "assets_internal.h"
#include "fa/scene/mesh_store.h"
#include "fa/tooling/model_view.h"
#include "picture_canvas.h"

namespace fa::assets_detail {

// The size in pixels of every base colour texture the submeshes of `mesh` name (read from the picture files' headers; a missing or
// unreadable file is left out, so the view paints that submesh grey). At most 64 distinct textures are read.
std::map<std::string, std::pair<int, int>> model_texture_sizes(const std::string& projectDir, const MeshData& mesh);

// "normals", "uvDensity", "overdraw" or "shaded".
const char* model_view_mode_name(ModelViewMode mode);
// What the colours of an analysis mode mean, in the words of render.debug_view's legend ("" for shaded and normals).
std::string model_view_legend_text(ModelViewMode mode);
// The legend swatches of an analysis mode with their labels, from (x, y) to the right, 12 pixels high; returns their width (0 for the
// modes with no scale). The colours are the GPU view's (model_view_heat_color, model_view_density_color).
int draw_model_view_legend(picture::Canvas& canvas, ModelViewMode mode, int x, int y);

void register_compare_models_command(CommandRegistry& registry,
                                     const std::string& projectDir);  // assets.compare_models

}  // namespace fa::assets_detail
