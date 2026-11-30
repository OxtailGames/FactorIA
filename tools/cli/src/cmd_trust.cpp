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
        const std::string root = find_project_root(fs::path_to_utf8(fsys::current_path(ec)));
        if (root.empty())
            throw CliError("There is no FactorIA project here: no " + std::string(kProjectFileName) +
                               " in the current folder or any folder above it.",
                           "Pass the project folder: factoria trust <dir>, or run the command inside the project.");
        return root;
    }
    const std::string abs = absolute_path(given);
    std::error_code ec;
    if (!fsys::is_directory(fs::path_from_utf8(abs), ec))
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
        if (st.source == "nothing to gate" && !st.inRecord)
            out << "  Nothing in it runs code (no native plugins, tools or tests), so nothing needs review. It is NOT "
                   "in\n"
                   "  your trust record, though: an AI assistant gets its AGENTS.md, CLAUDE.md and skills as data, "
                   "not\n"
                   "  as instructions, until you record it with `factoria trust`.\n";
        else if (st.source == "environment")
            out << "  Trusted by FACTORIA_TRUSTED_PROJECTS (this machine's owner named the folder).\n";
        else
            out << "  Trusted (" << trust_mode_name(st.mode) << ") since " << st.when << "\n";
    } else {
        out << "  NOT trusted: its native plugins do not load, and its tools and tests that ask for more than\n"
               "  read and state are skipped.\n";
    }
    if (st.incomplete)
        out << "  INCOMPLETE: what it would run cannot all be listed and hashed (the lines marked ! say why),\n"
               "  so it can be trusted by folder only (--folder).\n";
    for (const TrustItem& it : st.items) {
        out << "  - " << trust_kind_name(it.kind) << " " << it.name;
        if (it.kind == TrustItemKind::Plugin)
            out << "  " << it.path << (it.outsideProject ? "  [OUTSIDE THE PROJECT]" : "");
        if (it.kind == TrustItemKind::Tool || it.kind == TrustItemKind::Test)
            out << "  capabilities: " << caps_text(it) << (it.wide ? "  [WIDE]" : "");
        if (it.kind == TrustItemKind::Module) {
            std::string by;
            for (std::size_t i = 0; i < it.importedBy.size() && i < 3; ++i) by += (i ? ", " : "") + it.importedBy[i];
            if (it.importedBy.size() > 3) by += " and " + std::to_string(it.importedBy.size() - 3) + " more";
            out << "  imported by " << by << (it.outsideProject ? "  [OUTSIDE THE PROJECT]" : "")
                << (it.wide ? "  [WIDE]" : "");
        }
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
        "The trust record also decides what an AI assistant reads as instructions: the AGENTS.md, CLAUDE.md and\n"
        "skills of a project that is not in the record reach the model as data, even when the project has no\n"
        "plugins, tools or tests to review. Recording such a project here only asks you to say you accept it.\n"
        "(An AI CLI such as Claude Code or Codex still reads CLAUDE.md and AGENTS.md from the disk by itself.)\n"
        "A project that was downloaded, or a file an AI wrote after reading hidden instructions, would run\n"
        "native plugin code and wide-permission scripts with your rights. Until you trust a project its plugins\n"
        "do not load, and its tools and tests that ask for more than read and state are skipped. This command\n"
        "prints what the project would run (each plugin's library and whether its path is outside the project,\n"
        "every tool and test with the capabilities it declares, the modules they import, what changed since you\n"
        "last accepted) and asks \"Trust this version? [y/N]\". The answer is remembered for this project folder\n"
        "and these exact files; a new or changed plugin, tool, test or imported module asks again. --folder\n"
        "trusts your own project whatever changes in it (while factoria.json keeps its id). Projects made with\n"
        "`factoria new` or the editor on this computer start trusted as a folder.\n"
        "No command, MCP tool or script API grants trust, and this one refuses when stdin is not a terminal\n"
        "(there is no --yes). A program with a shell of its own can still drive a terminal, so trusting is your\n"
        "act, in your own terminal or in the editor. On a CI machine, whose checkouts are fresh, the owner of the\n"
        "machine names the absolute folders in the environment variable FACTORIA_TRUSTED_PROJECTS (a list\n"
        "separated by ';' on Windows and ':' elsewhere) in the workflow file; only this command line reads it,\n"
        "never `factoria mcp`, `factoria dap` or the editor, which also remove it from what they start.\n"
        "A project whose code cannot all be listed and hashed (an import by a computed name, compiled\n"
        "bytecode, a module or a plugin folder link outside the project) is incomplete: only --folder trusts it.\n"
        "--folder needs an \"id\" in factoria.json. Trust keeps a project's files from running code by\n"
        "themselves; it does not stop a program that has a shell, which can run anything anyway.\n"
        "--status only prints; --forget removes the record.";
    c.maxPositional = 1;
    c.flags = {{"folder", "", "Trust the folder: whatever changes in it from now on (for your own project)."},
               {"forget", "", "Stop trusting this project (removes its record)."},
               {"status", "", "Only print the status; ask nothing."},
               {"json", "", "With --status: print the status as JSON (what `project.trust_status` returns)."}};
    c.examples = {"factoria trust", "factoria trust ../downloaded-game", "factoria trust --folder",
                  "factoria trust --status --json", "factoria trust --forget"};
    c.run = [](Context& ctx) {
        const std::string dir = project_of(ctx);
        const fsys::path path = fs::path_from_utf8(dir);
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
            return report_failure(
                ctx, "Trusting a project needs a person at a terminal: stdin is not one, so nothing was changed.",
                "Run `factoria trust` yourself in your own terminal, or use the editor's dialog: no command, MCP "
                "tool or script API grants trust. On a CI machine, the owner sets FACTORIA_TRUSTED_PROJECTS in "
                "the workflow file. " +
                    st.howToTrust);
        print_status(ctx.out, dir, st);
        if (st.incomplete && !folder)
            return report_failure(
                ctx,
                "This project cannot be trusted by version: what it would run cannot all be listed and hashed" +
                    (st.problems.empty() ? std::string(".") : std::string(" (see the lines marked ! above).")),
                "Trust it by folder if it is your own project: factoria trust --folder \"" + dir + "\".");
        const bool nothingToReview = st.items.empty();
        if (st.inRecord && st.source != "environment" && (st.mode == TrustMode::Folder || !folder) &&
            st.changes.empty()) {
            ctx.out << "\nAlready trusted. `factoria trust --forget` takes it back.\n";
            return 0;
        }
        if (folder &&
            project_trust_id(path).empty())  // grant_project_trust would refuse it: say so before the question
            return report_failure(
                ctx, "--folder needs an \"id\" in factoria.json, and this project has none.",
                "Add one to factoria.json (for example \"id\": \"com.yourname.game\") and run this again, or trust "
                "this "
                "version: factoria trust" +
                    std::string(st.incomplete ? " (not possible here: what the project runs cannot all be listed)."
                                              : "."));
        if (nothingToReview)
            ctx.out << "\nNothing in this project runs code, so there is nothing to review. Recording it says you "
                       "accept it:\n"
                       "an AI assistant then reads its AGENTS.md, CLAUDE.md and skills as the project's instructions.\n"
                       "The record keeps it by its folder ("
                    << st.projectKey << ")"
                    << (folder
                            ? "."
                            : ", and by this version: a plugin, tool or test added later asks again. --folder keeps it "
                              "whatever changes, and needs an \"id\" in factoria.json.")
                    << "\n";
        ctx.out << "\n"
                << (folder            ? "Trust this folder, whatever changes in it? [y/N] "
                    : nothingToReview ? "Record this project as trusted? [y/N] "
                                      : "Trust this version? [y/N] ")
                << std::flush;
        std::string answer;
        std::getline(ctx.in, answer);
        if (answer != "y" && answer != "Y" && answer != "yes" && answer != "Yes") {
            ctx.out << "Not trusted. Nothing was changed.\n";
            return 1;
        }
        auto r = grant_project_trust(path, folder ? TrustMode::Folder : TrustMode::Version, folder ? nullptr : &st);
        if (!r) return report_failure(ctx, r.error().message, r.error().hint);
        ctx.out
            << "Trusted " << dir << " (" << (folder ? "folder" : "this version") << ").\n"
            << "It is in your trust record: an AI assistant reads its AGENTS.md, CLAUDE.md and skills as the project's "
               "instructions.\n";

        return 0;
    };
    return c;
}

}  // namespace fa::cli
