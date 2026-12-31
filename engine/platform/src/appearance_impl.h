// Private to fa_platform: what app.cpp's appearance watch asks of one platform.
#pragma once

namespace fa {

// Linux: reads Xft.dpi from the X server again and gives sokol_app the new scale factor. Only with the window open.
void appearance_refresh_x11_scale();

}  // namespace fa
