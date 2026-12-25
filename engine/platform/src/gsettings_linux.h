// GNOME's settings through the `gsettings` program (accessibility_linux.cpp), private to fa_platform.
#pragma once

#include <string>

namespace fa {

// `gsettings get schema key`, or "" when the program or the key does not exist.
std::string gsettings_get(const char* schema, const char* key);

}  // namespace fa
