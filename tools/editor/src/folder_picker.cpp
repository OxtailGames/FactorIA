// The system's file and folder dialogs: IFileOpenDialog on Windows, AppleScript's `choose folder` / `choose file` on macOS,
// zenity or kdialog on Linux. The external programs run without a shell (fa::ai::run_process), so paths need no quoting.
// Also reads a picture from the system clipboard (the AI Assistant's Ctrl+V), maximize_window (sokol_app has no
// "start maximized" option), and open_in_file_manager (the Export window's Show in Finder / Explorer).
#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iterator>

#include "editor_internal.h"

#ifdef _WIN32
#include <windows.h>
#include <shellapi.h>
#include <shobjidl.h>

#include "sokol_app.h"
#else
#include "fa/ai/process.h"
#endif

namespace fa::editor {

namespace {

// What a dialog asks for: a folder, or one existing file of the given kinds ("Images", {"png", "jpg"}).
struct PickSpec {
    std::string title, start;
    bool folder = true;
    std::string filterName;
    std::vector<std::string> extensions;  // without the dot, lower case
};

#if defined(_WIN32) || !defined(__APPLE__)  // only the Windows and the Linux pickers build a glob list
// "*.png;*.PNG;*.jpg;*.JPG" with the separator the platform's dialog wants (also the upper-case spelling: Linux globs care).
std::string glob_list(const std::vector<std::string>& extensions, const char* separator) {
    std::string out;
    for (const std::string& e : extensions) {
        std::string up = e;
        std::transform(up.begin(), up.end(), up.begin(),
                       [](unsigned char c) { return static_cast<char>(std::toupper(c)); });
        for (const std::string& x : {e, up}) {
            if (!out.empty()) out += separator;
            out += "*." + x;
            if (up == e) break;
        }
    }
    return out;
}
#endif

#ifdef _WIN32

std::string pick_path(const PickSpec& spec) {
    const HRESULT init = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    std::string result;
    IFileOpenDialog* dlg = nullptr;
    if (SUCCEEDED(CoCreateInstance(CLSID_FileOpenDialog, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&dlg)))) {
        DWORD opts = 0;
        dlg->GetOptions(&opts);
        dlg->SetOptions(opts | FOS_FORCEFILESYSTEM | FOS_PATHMUSTEXIST |
                        (spec.folder ? FOS_PICKFOLDERS : FOS_FILEMUSTEXIST));
        dlg->SetTitle(utf8_path(spec.title).wstring().c_str());
        const std::wstring filterName = utf8_path(spec.filterName).wstring();
        const std::wstring filterGlob = utf8_path(glob_list(spec.extensions, ";")).wstring();
        if (!spec.folder && !spec.extensions.empty()) {
            const COMDLG_FILTERSPEC filter{filterName.c_str(), filterGlob.c_str()};
            dlg->SetFileTypes(1, &filter);
        }
        std::error_code ec;
        IShellItem* folder = nullptr;
        if (!spec.start.empty() && SUCCEEDED(SHCreateItemFromParsingName(
                                       std::filesystem::absolute(utf8_path(spec.start), ec).wstring().c_str(), nullptr,
                                       IID_PPV_ARGS(&folder)))) {
            dlg->SetFolder(folder);
            folder->Release();
        }
        IShellItem* item = nullptr;
        if (SUCCEEDED(dlg->Show(static_cast<HWND>(const_cast<void*>(sapp_win32_get_hwnd())))) &&
            SUCCEEDED(dlg->GetResult(&item))) {
            PWSTR path = nullptr;
            if (SUCCEEDED(item->GetDisplayName(SIGDN_FILESYSPATH, &path))) {
                result = utf8_string(std::filesystem::path(path));
                CoTaskMemFree(path);
            }
            item->Release();
        }
        dlg->Release();
    }
    if (SUCCEEDED(init)) CoUninitialize();
    return result;
}

#else

std::string pick_path(const PickSpec& spec) {
    std::string dir = spec.start.empty() ? std::filesystem::current_path().string() : spec.start;
    ai::ProcessOptions po;
#ifdef __APPLE__
    std::string types;  // {"png", "jpg"}
    for (const std::string& e : spec.extensions) types += std::string(types.empty() ? "" : ", ") + "\"" + e + "\"";
    const std::string choose = spec.folder     ? "choose folder with prompt (item 1 of argv)"
                               : types.empty() ? "choose file with prompt (item 1 of argv)"  // any file
                                               : "choose file with prompt (item 1 of argv) of type {" + types + "}";
    po.argv = {"osascript",
               "-e",
               "on run argv",
               "-e",
               "POSIX path of (" + choose + " default location (POSIX file (item 2 of argv)))",
               "-e",
               "end run",
               spec.title,
               dir};
#else
    const std::string kdeFilter = glob_list(spec.extensions, " ") + "|" + spec.filterName;
    if (!ai::which("zenity").empty()) {
        po.argv = {"zenity", "--file-selection", "--title=" + spec.title, "--filename=" + dir + "/"};
        if (spec.folder)
            po.argv.push_back("--directory");
        else if (!spec.extensions.empty())
            po.argv.push_back("--file-filter=" + spec.filterName + " | " + glob_list(spec.extensions, " "));
    } else if (!ai::which("kdialog").empty()) {
        po.argv = spec.folder
                      ? std::vector<std::string>{"kdialog", "--title", spec.title, "--getexistingdirectory", dir}
                      : std::vector<std::string>{"kdialog", "--title", spec.title, "--getopenfilename", dir, kdeFilter};
    } else {
        return {};
    }
#endif
    auto r = ai::run_process(po);
    if (!r || r->exitCode != 0) return {};
    std::string out = r->stdoutText;
    while (!out.empty() && (out.back() == '\n' || out.back() == '\r')) out.pop_back();
    if (out.size() > 1 && out.back() == '/') out.pop_back();  // osascript ends folders with '/'
    return out;
}

#endif

bool has_png_magic(const std::vector<std::uint8_t>& b) {
    static const std::uint8_t magic[8] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    return b.size() > 8 && std::equal(magic, magic + 8, b.begin());
}

}  // namespace

std::string pick_folder(const std::string& title, const std::string& start) {
    PickSpec spec;
    spec.title = title;
    spec.start = start;
    return pick_path(spec);
}

std::string pick_file(const std::string& title, const std::string& start, const std::string& filterName,
                      const std::vector<std::string>& extensions) {
    PickSpec spec;
    spec.title = title;
    spec.start = start;
    spec.folder = false;
    spec.filterName = filterName;
    spec.extensions = extensions;
    return pick_path(spec);
}

#ifdef _WIN32
void maximize_window() { ShowWindow(static_cast<HWND>(const_cast<void*>(sapp_win32_get_hwnd())), SW_MAXIMIZE); }
#else
void maximize_window() {}  // ponytail: Windows only, where a 1440x860 window at 125% DPI is taller than a 1080p screen
#endif

#ifdef _WIN32
const char* file_manager_name() { return "Explorer"; }
std::string open_in_file_manager(const std::string& dir) {
    const std::wstring path = utf8_path(dir).make_preferred().wstring();
    const auto r =
        reinterpret_cast<INT_PTR>(ShellExecuteW(nullptr, L"open", path.c_str(), nullptr, nullptr, SW_SHOWNORMAL));
    return r > 32 ? std::string() : "Explorer could not open " + dir + " (error " + std::to_string(r) + ")";
}
std::string open_picture(const std::string& path) {
    std::error_code ec;
    if (!std::filesystem::exists(utf8_path(path), ec)) return "the file " + path + " does not exist";
    return open_in_file_manager(path);  // ShellExecute's "open" takes a file as it takes a folder
}
std::string open_in_text_editor(const std::string& path) {
    std::error_code ec;
    if (!std::filesystem::exists(utf8_path(path), ec)) return "the file " + path + " does not exist";
    const std::wstring file = utf8_path(path).make_preferred().wstring();
    // Never "open": Windows RUNS a .js file that is opened.
    auto r = reinterpret_cast<INT_PTR>(ShellExecuteW(nullptr, L"edit", file.c_str(), nullptr, nullptr, SW_SHOWNORMAL));
    if (r <= 32) {
        const std::wstring quoted = L"\"" + file + L"\"";
        r = reinterpret_cast<INT_PTR>(
            ShellExecuteW(nullptr, L"open", L"notepad.exe", quoted.c_str(), nullptr, SW_SHOWNORMAL));
    }
    return r > 32 ? std::string() : "No text editor could open " + path + " (error " + std::to_string(r) + ")";
}
std::string reveal_in_file_manager(const std::string& path) {
    std::error_code ec;
    if (!std::filesystem::exists(utf8_path(path), ec)) return "the file " + path + " does not exist";
    const std::wstring args = L"/select,\"" + utf8_path(path).make_preferred().wstring() + L"\"";
    const auto r = reinterpret_cast<INT_PTR>(
        ShellExecuteW(nullptr, L"open", L"explorer.exe", args.c_str(), nullptr, SW_SHOWNORMAL));
    return r > 32 ? std::string() : "Explorer could not show " + path + " (error " + std::to_string(r) + ")";
}
#else
const char* file_manager_name() {
#ifdef __APPLE__
    return "Finder";
#else
    return "file manager";
#endif
}
namespace {

// What a double click would do with a file or a folder; `asText` (macOS): in the text editor.
std::string open_with_system(const std::string& path, bool asText = false) {
#ifdef __APPLE__
    std::vector<std::string> command{"open"};
    if (asText) command.emplace_back("-t");
#else
    (void)asText;  // a script is a text file to xdg-open
    if (ai::which("xdg-open").empty()) return "xdg-open is not installed: open " + path + " yourself";
    std::vector<std::string> command{"xdg-open"};
#endif
    command.push_back(path);
    // Detached: xdg-open can wait for the file manager it starts.
    std::thread([argv = std::move(command)] {
        ai::ProcessOptions po;
        po.argv = argv;
        po.timeoutSeconds = 30;
        auto r = ai::run_process(po);
        if (!r || r->exitCode != 0)
            FA_WARN("editor", "{} {} failed: {}", argv[0], argv.back(), r ? r->stderrText : r.error().to_string());
    }).detach();
    return {};
}

}  // namespace

std::string open_in_file_manager(const std::string& dir) {
    std::error_code ec;
    if (!std::filesystem::is_directory(dir, ec)) return "the folder " + dir + " does not exist (yet)";
    return open_with_system(dir);
}
std::string open_picture(const std::string& path) {
    std::error_code ec;
    if (!std::filesystem::exists(path, ec)) return "the file " + path + " does not exist";
    return open_with_system(path);
}
std::string open_in_text_editor(const std::string& path) {
    std::error_code ec;
    if (!std::filesystem::exists(path, ec)) return "the file " + path + " does not exist";
    return open_with_system(path, true);
}
std::string reveal_in_file_manager(const std::string& path) {
    std::error_code ec;
    if (!std::filesystem::exists(path, ec)) return "the file " + path + " does not exist";
#ifdef __APPLE__
    // Finder selects the file in its folder (open -R); detached like open_in_file_manager.
    std::thread([argv = std::vector<std::string>{"open", "-R", path}] {
        ProcessOptions po;
        po.argv = argv;
        po.timeoutSeconds = 30;
        auto r = run_process(po);
        if (!r || r->exitCode != 0)
            FA_WARN("editor", "open -R {} failed: {}", argv[2], r ? r->stderrText : r.error().to_string());
    }).detach();
    return {};
#else
    return open_in_file_manager(
        std::filesystem::path(path).parent_path().string());  // no standard "select this file" on Linux
#endif
}
#endif

// A web address in the default browser (the GitHub sign-in page, the Play on Phone page). Only https:// addresses and this computer's own
// http://127.0.0.1:<port>/ server; returns "" or what went wrong.
static bool openable_url(const std::string& url) {
    return url.starts_with("https://") || url.starts_with("http://127.0.0.1:");
}
#ifdef _WIN32
std::string open_url(const std::string& url) {
    if (!openable_url(url))
        return "only https:// addresses and this computer's own http://127.0.0.1 server are opened, not " + url;
    const std::wstring wide(url.begin(), url.end());  // an address is ASCII
    const auto r =
        reinterpret_cast<INT_PTR>(ShellExecuteW(nullptr, L"open", wide.c_str(), nullptr, nullptr, SW_SHOWNORMAL));
    return r > 32 ? std::string() : "the browser could not open " + url + " (error " + std::to_string(r) + ")";
}
#else
std::string open_url(const std::string& url) {
    if (!openable_url(url))
        return "only https:// addresses and this computer's own http://127.0.0.1 server are opened, not " + url;
#ifdef __APPLE__
    const char* opener = "open";
#else
    const char* opener = "xdg-open";
    if (ai::which(opener).empty()) return "xdg-open is not installed: open " + url + " yourself";
#endif
    std::thread([argv = std::vector<std::string>{opener, url}] {
        ai::ProcessOptions po;
        po.argv = argv;
        po.timeoutSeconds = 30;
        auto r = ai::run_process(po);
        if (!r || r->exitCode != 0)
            FA_WARN("editor", "{} {} failed: {}", argv[0], argv[1], r ? r->stderrText : r.error().to_string());
    }).detach();
    return {};
}
#endif

// ---------------------------------------------------------------------------------------------------------------------
// The clipboard's picture, as PNG bytes (empty when it holds no picture).

#ifdef _WIN32

std::vector<std::uint8_t> system_clipboard_image_png() {
    std::vector<std::uint8_t> png;
    if (!OpenClipboard(nullptr)) return png;
    auto grab = [](UINT format) {
        std::vector<std::uint8_t> bytes;
        if (HANDLE h = GetClipboardData(format)) {
            const SIZE_T size = GlobalSize(h);
            if (const void* p = GlobalLock(h)) {
                bytes.assign(static_cast<const std::uint8_t*>(p), static_cast<const std::uint8_t*>(p) + size);
                GlobalUnlock(h);
            }
        }
        return bytes;
    };
    // Browsers and most screenshot tools offer a registered "PNG" format: no conversion needed.
    if (const UINT pngFormat = RegisterClipboardFormatA("PNG"); pngFormat && IsClipboardFormatAvailable(pngFormat)) {
        std::vector<std::uint8_t> bytes = grab(pngFormat);
        if (has_png_magic(bytes)) png = std::move(bytes);
    }
    // Everything else puts a device-independent bitmap there (the V5 one first: it carries the alpha channel).
    for (const UINT format : {static_cast<UINT>(CF_DIBV5), static_cast<UINT>(CF_DIB)}) {
        if (!png.empty() || !IsClipboardFormatAvailable(format)) continue;
        const std::vector<std::uint8_t> dib = grab(format);
        const Image img = image_from_dib(dib.data(), dib.size());
        if (!img.empty()) png = encode_png(img);
    }
    CloseClipboard();
    return png;
}

bool system_clipboard_has_text() { return IsClipboardFormatAvailable(CF_UNICODETEXT); }

#elif defined(__APPLE__)

bool system_clipboard_has_text() { return true; }  // sokol_app empties its text for a pasteboard without a string

std::vector<std::uint8_t> system_clipboard_image_png() {
    std::error_code ec;
    const std::filesystem::path tmp =
        std::filesystem::temp_directory_path(ec) / ("factoria_clipboard_" + std::to_string(std::rand()) + ".png");
    ai::ProcessOptions po;
    po.argv = {"osascript",
               "-e",
               "on run argv",
               "-e",
               "set theData to the clipboard as \xC2\xAB"
               "class PNGf\xC2\xBB",
               "-e",
               "set fp to open for access (POSIX file (item 1 of argv)) with write permission",
               "-e",
               "set eof fp to 0",
               "-e",
               "write theData to fp",
               "-e",
               "close access fp",
               "-e",
               "end run",
               tmp.string()};
    std::vector<std::uint8_t> png;
    auto r = ai::run_process(po);  // fails when the clipboard holds no picture
    if (r && r->exitCode == 0) {
        std::ifstream in(tmp, std::ios::binary);
        png.assign(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
    }
    std::filesystem::remove(tmp, ec);
    return has_png_magic(png) ? png : std::vector<std::uint8_t>{};
}

#else

std::vector<std::uint8_t> system_clipboard_image_png() {
    ai::ProcessOptions po;
    po.maxCapture = 64u << 20;
    const char* wayland = std::getenv("WAYLAND_DISPLAY");
    if (wayland && *wayland && !ai::which("wl-paste").empty())
        po.argv = {"wl-paste", "--type", "image/png"};
    else if (!ai::which("xclip").empty())
        po.argv = {"xclip", "-selection", "clipboard", "-t", "image/png", "-o"};
    else
        return {};
    auto r = ai::run_process(po);
    if (!r || r->exitCode != 0) return {};
    std::vector<std::uint8_t> png(r->stdoutText.begin(), r->stdoutText.end());
    return has_png_magic(png) ? png : std::vector<std::uint8_t>{};
}

// ponytail: X11 also hands back the last pasted text for a picture; ask the selection owner for TARGETS if it bites.
bool system_clipboard_has_text() { return true; }

#endif

}  // namespace fa::editor
