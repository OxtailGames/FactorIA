#include "fa/scene/sprite_stack.h"

#include <algorithm>
#include <cmath>

namespace fa {

SpriteStackLayout sprite_stack_layout(const SpriteStack& s, int texW, int texH) {
    SpriteStackLayout l;
    l.slices = std::clamp(s.slices, 1, 256);
    l.columns = s.columns > 0 ? std::min(s.columns, 256) : l.slices;
    l.rows = (l.slices + l.columns - 1) / l.columns;
    if (!s.texture.empty() && texW > 0 && texH > 0) {
        l.cellW = float(texW) / float(l.columns);
        l.cellH = float(texH) / float(l.rows);
    }
    l.size = {s.size.x > 0.0f ? s.size.x : l.cellW, s.size.y > 0.0f ? s.size.y : l.cellH};
    const float sp = std::isfinite(s.spacing) ? s.spacing : 0.0f;
    l.spacing = sp != 0.0f ? sp : l.size.y / std::max(l.cellH, 1e-3f);
    return l;
}

}  // namespace fa
