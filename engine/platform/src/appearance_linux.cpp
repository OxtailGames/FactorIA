// Linux: GNOME's color-scheme. `gsettings` is a program to run, so it is asked again only when dconf's file, where GNOME
// keeps the user's settings, has another time.
#include <sys/stat.h>

#include <cstdlib>
#include <string>

#include "appearance_impl.h"
#include "fa/platform/appearance.h"
#include "gsettings_linux.h"
#include "sokol_app.h"
#include "sokol_window.h"

// Last: Xlib's macros (None, Status, Bool) would break the headers above.
#include <X11/Xatom.h>
#include <X11/Xlib.h>

namespace fa {

namespace {
long long settings_stamp() {
    std::string path;
    if (const char* config = std::getenv("XDG_CONFIG_HOME"); config && *config) {
        path = config;
    } else if (const char* home = std::getenv("HOME"); home && *home) {
        path = std::string(home) + "/.config";
    } else {
        return 0;
    }
    struct stat info {};
    if (stat((path + "/dconf/user").c_str(), &info) != 0) return 0;
    return static_cast<long long>(info.st_mtim.tv_sec) * 1000000000LL + static_cast<long long>(info.st_mtim.tv_nsec);
}
}  // namespace

void appearance_refresh_x11_scale() {
    auto* display = static_cast<Display*>(const_cast<void*>(sapp_x11_get_display()));
    if (!display) return;
    Atom type = 0;
    int format = 0;
    unsigned long count = 0, left = 0;
    unsigned char* data = nullptr;
    // The root window's property: the copy Xlib keeps (XResourceManagerString) is the one of when the display was opened.
    if (XGetWindowProperty(display, DefaultRootWindow(display), XA_RESOURCE_MANAGER, 0, 1 << 16, False, XA_STRING, &type,
                           &format, &count, &left, &data) != 0)
        return;
    if (data && format == 8) {
        if (const auto dpi = parse_xft_dpi(std::string_view(reinterpret_cast<const char*>(data), count)))
            fa_sapp_x11_set_dpi(*dpi);
    }
    if (data) XFree(data);
}

std::optional<bool> app_system_dark_mode() {
    static bool asked = false;
    static long long stamp = 0;
    static std::optional<bool> dark;
    const long long now = settings_stamp();
    if (!asked || now != stamp) {
        asked = true;
        stamp = now;
        dark = parse_color_scheme(gsettings_get("org.gnome.desktop.interface", "color-scheme"));
    }
    return dark;
}

}  // namespace fa
