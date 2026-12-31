// The system's light or dark appearance, for tools (a game reads none of this). The system's "reduce motion" is
// system_accessibility().reduceMotion (fa/platform/accessibility.h). With AppDesc::watch_appearance the window says when the
// appearance or its own scale factor changes (AppEvent::Type::AppearanceChanged).
//
// What each platform reads: Windows the registry's AppsUseLightTheme; macOS the application's effective appearance; Linux
// GNOME's color-scheme through `gsettings` (other desktops say nothing). Android, iOS and the web say nothing.
#pragma once

#include <optional>
#include <string_view>

namespace fa {

// Whether the system is set to a dark appearance; nullopt when it does not say. Main thread. Cheap to ask again: Linux runs
// `gsettings` only when the desktop's settings file has changed since the last call.
std::optional<bool> app_system_dark_mode();

// What `gsettings get org.gnome.desktop.interface color-scheme` prints: "'prefer-dark'", "'prefer-light'", "'default'".
std::optional<bool> parse_color_scheme(std::string_view text);
// The Xft.dpi line of an X resource database (the root window's RESOURCE_MANAGER); nullopt when there is none or it is not a
// number from 48 to 960.
std::optional<float> parse_xft_dpi(std::string_view resources);

}  // namespace fa
