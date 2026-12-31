// Windows: Settings > Personalisation > Colours writes HKCU ...\Themes\Personalize\AppsUseLightTheme (0 = dark).
#define WIN32_LEAN_AND_MEAN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>

#include "fa/platform/appearance.h"

#pragma comment(lib, "advapi32.lib")

namespace fa {

std::optional<bool> app_system_dark_mode() {
    DWORD light = 1, size = sizeof(light);
    if (RegGetValueW(HKEY_CURRENT_USER, L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",
                     L"AppsUseLightTheme", RRF_RT_REG_DWORD, nullptr, &light, &size) != ERROR_SUCCESS)
        return std::nullopt;
    return light == 0;
}

}  // namespace fa
