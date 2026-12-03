// `factoria`: the single developer binary. See docs/CLI.md.
#include <cstdlib>
#include <filesystem>
#include <iostream>
#include <string>
#include <vector>

#include "fa/authoring/authoring.h"
#include "fa/cli/cli.h"
#include "fa/core/dll_search.h"
#include "fa/platform/secret_store.h"
#include "fa/tooling/api_export.h"
#include "fa/tooling/project_trust.h"

#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#include <windows.h>

#include <cstdio>
#endif

// The AI agents factoria starts (Claude Code, Codex) run `factoria mcp` and `factoria` commands. Put this binary's
// directory first on PATH so they find this very binary even when it was started by path and is not installed.
static void put_self_on_path(const char* argv0) {
    std::filesystem::path dir = std::filesystem::path(argv0).parent_path();
    if (dir.empty()) return;  // started through PATH already
#ifdef _WIN32
    constexpr char sep = ';';
#else
    constexpr char sep = ':';
#endif
    const char* old = std::getenv("PATH");
    std::string path = std::filesystem::absolute(dir).string() + sep + (old ? old : "");
#ifdef _WIN32
    _putenv_s("PATH", path.c_str());
#else
    setenv("PATH", path.c_str(), 1);
#endif
}

// FA_SECRET_STORE_DIR points the secret store at a folder of files (fa/platform/secret_store.h, "Test seam"): the commands,
// the editor and MCP of a `factoria` that a test or a tool starts then never touch the user's keychain. The library never
// reads it; an exported player ignores it.
static void honour_secret_store_dir() {
#ifdef _WIN32
    if (const wchar_t* v = _wgetenv(L"FA_SECRET_STORE_DIR"); v && *v)
        fa::secret_store_use_directory(std::filesystem::path(v));
#else
    if (const char* v = std::getenv("FA_SECRET_STORE_DIR"); v && *v)
        fa::secret_store_use_directory(std::filesystem::path(v));
#endif
}

int main(int argc, char** argv) {
    // Windows: before anything can load a library (the editor, mcp and every command run in this process), no library is
    // searched in the current folder or on PATH (fa/core/dll_search.h). A refusal is said once and the run goes on.
    if (std::string why; !fa::restrict_dll_search(&why)) std::cerr << "warning: " << why << "\n";
    // The command line reads FACTORIA_TRUSTED_PROJECTS (CI); cli_main drops it again for mcp, dap and the editor. Tests
    // that call cli_main in their own process never set this, so they do not read the variable.
    fa::set_trusted_projects_env_honoured(true);
    fa::authoring::install();    // the commands of the developer tools, in every Engine this process creates
    fa::install_deprecations();  // before any Engine: the script prelude wraps the deprecated API when it starts
    if (argc > 0) put_self_on_path(argv[0]);
    honour_secret_store_dir();
    std::vector<std::string> args(argv + 1, argv + argc);
#ifdef _WIN32
    // LF line endings as on the other platforms: in text mode `factoria docs read x > f`, `--json` output and the
    // `session` / `mcp` JSON lines would end every line with \r\n.
    _setmode(_fileno(stdout), _O_BINARY);
    // Double-clicked in Explorer (no shell shares our console, output not captured): open the editor instead of printing
    // help into a window that closes at once, and let the console go.
    // The console still flashes for a moment: FactorIA-Editor.exe (tools/cli/launcher) avoids it.
    DWORD pids[2];
    if (args.empty() && GetConsoleProcessList(pids, 2) == 1 &&
        GetFileType(GetStdHandle(STD_OUTPUT_HANDLE)) == FILE_TYPE_CHAR) {
        FreeConsole();
        args = {"editor"};
    }
#endif
    return fa::cli::cli_main(args, std::cout, std::cerr, std::cin);
}
