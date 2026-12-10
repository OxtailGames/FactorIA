// The view modes of the software model view as commands show them (M88): the legend under a picture and assets.compare_models. The names,
// legend words, texture sizes and the two-model loading are public (fa/tooling/model_before_after.h). Private to tools/common.
#pragma once

#include <map>
#include <string>
#include <utility>

#include "assets_internal.h"
#include "fa/scene/mesh_store.h"
#include "fa/tooling/model_before_after.h"
#include "fa/tooling/model_view.h"
#include "picture_canvas.h"

namespace fa::assets_detail {

// The legend swatches of an analysis mode with their labels, from (x, y) to the right, 12 pixels high; returns their width (0 for the
// modes with no scale). The colours are the GPU view's (model_view_heat_color, model_view_density_color).
int draw_model_view_legend(picture::Canvas& canvas, ModelViewMode mode, int x, int y);

void register_compare_models_command(CommandRegistry& registry,
                                     const std::string& projectDir);  // assets.compare_models

}  // namespace fa::assets_detail
