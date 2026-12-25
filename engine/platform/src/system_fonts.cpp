// The system fonts of each desktop platform (fa/platform/system_fonts.h). A table of well-known paths, nothing else.
#include "fa/platform/system_fonts.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif
#if defined(_WIN32)
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

namespace fa {

#if defined(_WIN32)

std::vector<SystemFont> system_font_candidates(SystemFontRole role) {
    wchar_t windows[MAX_PATH] = {};
    const UINT n = GetWindowsDirectoryW(windows, MAX_PATH);
    if (n == 0 || n >= MAX_PATH) return {};
    const std::filesystem::path dir = std::filesystem::path(windows) / L"Fonts";
    const auto font = [&](const char* family, const wchar_t* regular, const wchar_t* bold) {
        return SystemFont{family, {dir / regular, 0}, {dir / bold, 0}};
    };
    if (role == SystemFontRole::Monospace)
        return {font("Consolas", L"consola.ttf", L"consolab.ttf"), font("Courier New", L"cour.ttf", L"courbd.ttf")};
    // Segoe UI Variable is one variable file (its default instance is drawn); the bold is Segoe UI's semibold.
    return {font("Segoe UI Variable", L"SegUIVar.ttf", L"seguisb.ttf"),
            font("Segoe UI", L"segoeui.ttf", L"seguisb.ttf")};
}

#elif defined(__APPLE__) && TARGET_OS_OSX

std::vector<SystemFont> system_font_candidates(SystemFontRole role) {
    const std::filesystem::path dir = "/System/Library/Fonts";
    // SF Mono (SFNSMono.ttf) is a variable font whose default instance is Light, so code uses Menlo.
    if (role == SystemFontRole::Monospace)
        return {{"Menlo", {dir / "Menlo.ttc", 0}, {dir / "Menlo.ttc", 1}}, {"Monaco", {dir / "Monaco.ttf", 0}, {}}};
    return {{"System", {dir / "SFNS.ttf", 0}, {}},
            {"Helvetica Neue", {dir / "HelveticaNeue.ttc", 0}, {dir / "HelveticaNeue.ttc", 1}}};
}

#elif defined(__linux__) && !defined(__ANDROID__)

std::vector<SystemFont> system_font_candidates(SystemFontRole role) {
    // Debian and Ubuntu use truetype/<family>, Fedora and Arch their own folder names.
    struct Family {
        const char* name;
        const char* regular;
        const char* bold;
    };
    static constexpr Family kInterface[] = {
        {"Inter", "truetype/inter/Inter-Regular.ttf", "truetype/inter/Inter-Bold.ttf"},
        {"Inter", "inter/Inter-Regular.ttf", "inter/Inter-Bold.ttf"},
        {"Noto Sans", "truetype/noto/NotoSans-Regular.ttf", "truetype/noto/NotoSans-Bold.ttf"},
        {"Noto Sans", "noto/NotoSans-Regular.ttf", "noto/NotoSans-Bold.ttf"},
        {"Ubuntu", "truetype/ubuntu/Ubuntu-R.ttf", "truetype/ubuntu/Ubuntu-B.ttf"},
        {"Cantarell", "opentype/cantarell/Cantarell-Regular.otf", "opentype/cantarell/Cantarell-Bold.otf"},
        {"Liberation Sans", "truetype/liberation/LiberationSans-Regular.ttf",
         "truetype/liberation/LiberationSans-Bold.ttf"},
        {"DejaVu Sans", "truetype/dejavu/DejaVuSans.ttf", "truetype/dejavu/DejaVuSans-Bold.ttf"},
    };
    static constexpr Family kMono[] = {
        {"Noto Sans Mono", "truetype/noto/NotoSansMono-Regular.ttf", "truetype/noto/NotoSansMono-Bold.ttf"},
        {"Noto Sans Mono", "noto/NotoSansMono-Regular.ttf", "noto/NotoSansMono-Bold.ttf"},
        {"Ubuntu Mono", "truetype/ubuntu/UbuntuMono-R.ttf", "truetype/ubuntu/UbuntuMono-B.ttf"},
        {"DejaVu Sans Mono", "truetype/dejavu/DejaVuSansMono.ttf", "truetype/dejavu/DejaVuSansMono-Bold.ttf"},
        {"DejaVu Sans Mono", "TTF/DejaVuSansMono.ttf", "TTF/DejaVuSansMono-Bold.ttf"},
        {"Liberation Mono", "truetype/liberation/LiberationMono-Regular.ttf",
         "truetype/liberation/LiberationMono-Bold.ttf"},
    };
    const std::filesystem::path dirs[] = {"/usr/share/fonts", "/usr/local/share/fonts"};
    std::vector<SystemFont> out;
    const auto add = [&](const Family& f) {
        for (const std::filesystem::path& d : dirs) out.push_back({f.name, {d / f.regular, 0}, {d / f.bold, 0}});
    };
    if (role == SystemFontRole::Monospace)
        for (const Family& f : kMono) add(f);
    else
        for (const Family& f : kInterface) add(f);
    return out;
}

#else

std::vector<SystemFont> system_font_candidates(SystemFontRole) { return {}; }

#endif

}  // namespace fa
