// The app's key mapping, for the windows of tool_window.h: the same physical key is the same fa::Key in every window.
// Private to fa_platform.
#pragma once

#include "fa/platform/input.h"

namespace fa {

// A sapp_keycode (what fa_sapp_native_key() gives) as app.cpp maps it.
Key key_from_sapp(int keycode);

}  // namespace fa
