// trust: the person at a terminal decides whether a project may run its native plugins, tools and tests
// (fa/tooling/project_trust.h). No command-registry twin and no --yes flag, on purpose: an AI or a script must not be able to
// trust what it just wrote.
#include <filesystem>
#include <functional>
#include <iostream>

#include "common.h"
#include "fa/core/fs.h"
#include "fa/runtime/project.h"
#include "fa/tooling/project_trust.h"

#if defined(_WIN32)
#include <io.h>
#else
#include <unistd.h>
#endif

namespace fa::cli {

namespace fsys = std::filesystem;

namespace {

std::function<bool()>& terminal_probe() {
    static std::function<bool()> probe;
    return probe;
}

// A person types the answer: the real stdin, and a terminal (never a pipe, a file or /dev/null, which a script can feed).
bool stdin_is_terminal(const Context& ctx) {
    if (terminal_probe()) return terminal_probe()();
    if (&ctx.in != &std::cin) return false;
#if defined(_WIN32)
    return _isatty(_fileno(stdin)) != 0;
#else
    return isatty(fileno(stdin)) != 0;
#endif
}

std::string project_of(const Context& ctx) {
    std::string given = ctx.args.pos(0);
    if (given.empty()) {
        std::error_code ec;
        const std::string root = find_project_root(fsys::current_path(ec).string());
        if (root.empty())
            throw CliError("There is no FactorIA project here: no " + std::string(kProjectFileName) +
                               " in the current folder or any folder above it.",
                           "Pass the project folder: factoria trust <dir>, or run the command inside the project.");
        return root;
    }
    const std::string abs = absolute_path(given);
    std::error_code ec;
    if (!fsys::is_directory(abs, ec))
        throw CliError("'" + given + "' is not a folder (looked for " + abs + ").",
                       "Pass the project folder: the one that contains " + std::string(kProjectFileName) + ".");
    const std::string root = find_project_root(abs);
    if (root.empty())
        throw CliError("'" + abs + "' is not inside a FactorIA project: there is no " + std::string(kProjectFileName) +
                           " in it or in any folder above it.",
                       "Pass the folder that contains " + std::string(kProjectFileName) + ".");
    return root;
}

std::string caps_text(const TrustItem& it) {
    std::string out;
    for (const std::string& c : it.declaredCapabilities) out += (out.empty() ? "" : ", ") + c;
    if (it.capabilitiesSource == "default") out += " (not declared)";
    return out;
}

void print_status(std::ostream& out, const std::string& dir, const ProjectTrustStatus& st) {
    out << "Project " << dir << "\n";
    if (st.trusted) {
        if (st.source == "nothing to gate")
            out << "  Nothing in it needs trust: no native plugins, tools or tests.\n";
        else if (st.source == "environment")
            out << "  Trusted by FACTORIA_TRUSTED_PROJECTS (this machine's owner named the folder).\n";
        else
            out << "  Trusted (" << trust_mode_name(st.mode) << ") since " << st.when << "\n";
    } else {
        out << "  NOT trusted: its native plugins do not load and its tools and tests run with read and state only.\n";
    }
    for (const TrustItem& it : st.items) {
        out << "  - " << trust_kind_name(it.kind) << " " << it.name;
        if (it.kind == TrustItemKind::Plugin) out << "  " << it.path << (it.outsideProject ? "  [OUTSIDE THE PROJECT]" : "");
        if (it.kind == TrustItemKind::Tool || it.kind == TrustItemKind::Test)
            out << "  capabilities: " << caps_text(it) << (it.wide ? "  [WIDE]" : "");
        out << "  (" << trust_status_name(it.status) << ")\n";
    }
    for (const std::string& c : st.changes) out << "  * " << c << "\n";
    for (const std::string& p : st.problems) out << "  ! " << p << "\n";
}

}  // namespace

void set_trust_terminal_probe_for_test(std::function<bool()> probe) { terminal_probe() = std::move(probe); }

Command make_trust_command() {
    Command c;
    c.name = "trust";
    c.summary = "Decide whether a project may run its native plugins, tools and tests.";
    c.usage = "[<project>] [--folder] [--forget] [--status]";
    c.details =
        "A project that was downloaded, or a file an AI wrote after reading hidden instructions, would run native plugin\n"
        "code and wide-permission scripts with your rights. Until you trust a project its plugins do not load, and its\n"
        "tools and tests run with read and state only. This command prints what the project would run (each plugin's\n"
        "library and whether its path is outside the project, every tool and test with the capabilities it declares,\n"
        "what changed since you last accepted) and asks \"Trust this version? [y/N]\". The answer is remembered for this\n"
        "project folder and these exact files; a new or changed plugin, tool or test asks again. --folder trusts your own\n"
        "project whatever changes in it. Projects made with `factoria new` or the editor on this computer start trusted\n"
        "as a folder.\n"
        "Only a person at a terminal can answer: it refuses when stdin is not a terminal, and there is no --yes. On a CI\n"
        "machine, whose checkouts are fresh, the owner of the machine names the folders in the environment variable\n"
        "FACTORIA_TRUSTED_PROJECTS (a list separated by ';' on Windows and ':' elsewhere) in the workflow file.\n"
        "--status only prints; --forget removes the record.";
    c.maxPositional = 1;
    c.flags = {{"folder", "", "Trust the folder: whatever changes in it from now on (for your own project)."},
               {"forget", "", "Stop trusting this project (removes its record)."},
               {"status", "", "Only print the status; ask nothing."},
               {"json", "", "With --status: print the status as JSON (what `project.trust_status` returns)."}};
    c.examples = {"factoria trust", "factoria trust ../downloaded-game", "factoria trust --folder", "factoria trust --status --json",
                  "factoria trust --forget"};
    c.run = [](Context& ctx) {
        const std::string dir = project_of(ctx);
        const fsys::path path(dir);
        if (ctx.args.has("forget")) {
            auto r = forget_project_trust(path);
            if (!r) return report_failure(ctx, r.error().message, r.error().hint);
            ctx.out << "No longer trusting " << dir << "\n";
            return 0;
        }
        ProjectTrustStatus st = project_trust_status(path);
        if (ctx.args.has("status")) {
            if (ctx.args.has("json"))
                print_json(ctx.out, st.to_json());
            else
                print_status(ctx.out, dir, st);
            return 0;
        }
        const bool folder = ctx.args.has("folder");
        if (!stdin_is_terminal(ctx))
            return report_failure(ctx, "Trusting a project needs a person at a terminal: stdin is not one, so nothing was changed.",
                                  "Run `factoria trust` yourself in a terminal (a script or an AI cannot answer for you). On a CI machine, "
                                  "the owner sets FACTORIA_TRUSTED_PROJECTS in the workflow file. " + st.howToTrust);
        print_status(ctx.out, dir, st);
        if (st.items.empty() && !folder) {
            ctx.out << "\nNothing in this project needs trust.\n";
            return 0;
        }
        if (st.trusted && st.source == "record" && (st.mode == TrustMode::Folder || !folder) && st.changes.empty()) {
            ctx.out << "\nAlready trusted. `factoria trust --forget` takes it back.\n";
            return 0;
        }
        ctx.out << "\n" << (folder ? "Trust this folder, whatever changes in it? [y/N] " : "Trust this version? [y/N] ")
                << std::flush;
        std::string answer;
        std::getline(ctx.in, answer);
        if (answer != "y" && answer != "Y" && answer != "yes" && answer != "Yes") {
            ctx.out << "Not trusted. Nothing was changed.\n";
            return 1;
        }
        auto r = grant_project_trust(path, folder ? TrustMode::Folder : TrustMode::Version, folder ? nullptr : &st);
        if (!r) return report_failure(ctx, r.error().message, r.error().hint);
        ctx.out << "Trusted " << dir << " (" << (folder ? "folder" : "this version") << ").\n";
        return 0;
    };
    return c;
}

}  // namespace fa::cli
