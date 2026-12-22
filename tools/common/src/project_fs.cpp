#include "fa/tooling/project_fs.h"

#include <algorithm>
#include <cctype>
#include <functional>
#include <mutex>
#include <optional>
#include <regex>
#include <sstream>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;
using tooling_detail::arg_bool;
using tooling_detail::arg_int;
using tooling_detail::arg_string;

namespace {

constexpr std::uintmax_t kMaxReadBytes = 1 << 20;    // 1 MiB per fs.read
constexpr std::uintmax_t kMaxWriteBytes = 8u << 20;  // 8 MiB per fs.write
constexpr std::uintmax_t kMaxSearchFileBytes = 2u << 20;

bool is_binary(const std::string& s) { return s.find('\0') != std::string::npos; }

// fs.write, fs.edit and fs.delete read the file, check its revision and change it under this one lock, so two threads of
// this process (two MCP calls, two chats) cannot both pass the check and then overwrite each other.
std::mutex& file_change_mutex() {
    static std::mutex m;
    return m;
}

// fs.list and fs.search skip the tools' folders (.factoria and the version-control folder), except the scratch folder
// `.factoria/tmp` (fa::fs::kScratchDir), whose files commands may create and delete, so they can be listed there.
bool in_hidden_dir(const std::string& rel) {
    if (fs::is_scratch_path(rel)) return false;
    return rel == ".factoria" || rel.rfind(".factoria/", 0) == 0 || rel == ".git" || rel.rfind(".git/", 0) == 0;
}

// Calls `rewrite` with the text of every string that follows "encryptionSecret": and puts what it returns in its place.
std::string rewrite_secret_values(std::string_view text,
                                  const std::function<std::string(const std::string&)>& rewrite) {
    static constexpr std::string_view kField = "\"encryptionSecret\"";
    std::string out;
    std::size_t from = 0;
    for (;;) {
        const std::size_t at = text.find(kField, from);
        if (at == std::string_view::npos) break;
        std::size_t i = at + kField.size();
        auto skip_space = [&] {
            while (i < text.size() && std::isspace(static_cast<unsigned char>(text[i]))) ++i;
        };
        skip_space();
        if (i >= text.size() || text[i] != ':') {
            out.append(text.substr(from, i - from));
            from = i;
            continue;
        }
        ++i;
        skip_space();
        if (i >= text.size() || text[i] != '"') {  // not a string (null, a number): nothing to hide
            out.append(text.substr(from, i - from));
            from = i;
            continue;
        }
        const std::size_t start = ++i;
        while (i < text.size() && text[i] != '"') i += text[i] == '\\' ? 2 : 1;
        out.append(text.substr(from, start - from));
        out += rewrite(std::string(
            text.substr(start, std::min(i, text.size()) - start)));  // cut text (a 4000-byte head): all of it
        from = std::min(i, text.size());
    }
    out.append(text.substr(std::min(from, text.size())));
    return out;
}

constexpr const char* kHiddenSecret = "(hidden)";

// A checkpoint keeps every file of the project, factoria.json included, under its hash. Compared without case, like
// is_project_file_path: on macOS and Windows ".Factoria/Checkpoints/Objects/..." opens the same file.
bool is_checkpoint_object(std::string_view rel) {
    if (rel.size() >= 2 && rel.substr(0, 2) == "./") rel.remove_prefix(2);
    return to_lower(std::string(rel)).rfind(".factoria/checkpoints/objects/", 0) == 0;
}

[[noreturn]] void fail(const char* code, const std::string& msg, const std::string& hint = {});

// The text fs.write or fs.edit is about to store in factoria.json. fs.read shows the secret as "(hidden)", so a file written back
// from what was read keeps the real one: when the value of "encryptionSecret" in `newText` is exactly "(hidden)" it is replaced by the
// value in `oldText`, and with none to keep the write is refused (a name or description that says "(hidden)" is just text).
std::string keep_hidden_secret(const std::string& newText, const std::string& oldText) {
    bool hidden = false;
    rewrite_secret_values(newText, [&](const std::string& v) {
        hidden = hidden || v == kHiddenSecret;
        return v;
    });
    if (!hidden) return newText;
    std::string secret;
    rewrite_secret_values(oldText, [&](const std::string& v) { return secret = v; });
    if (secret.empty())
        fail("invalid_argument",
             "factoria.json's storage.encryptionSecret is \"(hidden)\", which is what fs.read shows instead of the "
             "real secret, "
             "and the file has no secret to keep.",
             "Remove the field and run `project.create_storage_secret` for a real one.");
    return rewrite_secret_values(newText, [&](const std::string& v) { return v == kHiddenSecret ? secret : v; });
}

[[noreturn]] void fail(const char* code, const std::string& msg, const std::string& hint) {
    throw CommandError(code, msg, hint);
}

// The path as a person writes it: without the \\?\ (or \\?\UNC\) prefix that fs::os_path gives a long Windows path and that
// weakly_canonical and directory iterators may hand back. Paths this file returns and compares are always in this form; every
// std::filesystem call on them goes through os() (a project below a deep folder, or a long file name, works on Windows).
stdfs::path plain(const stdfs::path& p) {
#ifdef _WIN32
    const std::wstring& n = p.native();
    if (n.rfind(LR"(\\?\UNC\)", 0) == 0) return stdfs::path(L"\\\\" + n.substr(8));
    if (n.rfind(LR"(\\?\)", 0) == 0 && n.size() > 6 && n[5] == L':') return stdfs::path(n.substr(4));
#endif
    return p;
}

stdfs::path os(const stdfs::path& p) { return fs::os_path(p); }

stdfs::path root_of(const std::string& projectDir) {
    std::error_code ec;
    return plain(stdfs::weakly_canonical(os(stdfs::absolute(stdfs::path(projectDir), ec)), ec));
}

stdfs::path resolve_or_throw(const std::string& projectDir, const std::string& rel) {
    auto r = resolve_project_path(projectDir, rel);
    if (!r.ok()) fail("invalid_argument", r.error().message, r.error().hint);
    return r.value();
}

// The target of fs.write, fs.edit and fs.delete: inside the project for every caller (the command-line user too), and judged on
// the CANONICAL path against the tools' folders (`.git`, `.factoria/` except `.factoria/tmp`), so a link inside the project
// that leads into them is refused as well.
stdfs::path resolve_writable_or_throw(const std::string& projectDir, const std::string& rel) {
    auto r = fs::resolve_for_write_in(stdfs::path(projectDir), fs::WriteRoot::Project, rel, /*allowAnywhere=*/false,
                                      fs::ManagedFolders::Refuse);
    if (!r.ok()) fail("invalid_argument", r.error().message, r.error().hint);
    return r.value();
}

std::string rel_of(const stdfs::path& root, const stdfs::path& p) {
    std::error_code ec;
    // Both are canonical already (a result of resolve_project_path, or an entry below one): a lexical difference, no file system calls.
    std::string s = plain(p).lexically_relative(root).generic_string();
    return s.empty() ? "." : s;
}

std::string lines_slice(const std::string& text, long from, long to, bool numbered, long* totalOut) {
    std::istringstream in(text);
    std::string line, out;
    long n = 0;
    while (std::getline(in, line)) {
        ++n;
        if (n < from || n > to) continue;
        if (numbered) out += std::to_string(n) + "\t";
        out += line + "\n";
    }
    *totalOut = n;
    return out;
}

Json str_prop(const char* desc) { return Json::object({{"type", "string"}, {"description", desc}}); }
// A path property: `kind` is "read" or "write" (the "x-fa-path" annotation of docs/design/ARCHITECTURE_COMMANDS.md, "Commands").
Json path_prop(const char* kind, const char* desc) {
    return Json::object({{"type", "string"}, {"description", desc}, {"x-fa-path", kind}});
}
Json bool_prop(const char* desc, bool def) {
    return Json::object({{"type", "boolean"}, {"default", def}, {"description", desc}});
}
Json int_prop(const char* desc, long def) {
    return Json::object({{"type", "integer"}, {"default", def}, {"description", desc}});
}

}  // namespace

std::string mask_project_secrets(std::string_view text) {
    // An empty value is not a secret (the engine reads it as none): left as it is, so an edit of that file still works.
    return rewrite_secret_values(text, [](const std::string& v) { return v.empty() ? v : std::string(kHiddenSecret); });
}

// The file revision: the first 16 hex characters of the sha256 of the bytes as stored (CRLF and all).
std::string file_revision(std::string_view bytes) { return sha256_hex(bytes).substr(0, 16); }

[[noreturn]] void fail_stale(const std::string& rel, const std::string& message, const std::string* current,
                             bool masked) {
    std::string hint =
        "Read the file again with fs.read, re-apply your change to what it holds now and retry with the new "
        "revision.";
    if (current && is_binary(*current)) {
        hint += " Current file: binary file, " + std::to_string(current->size()) + " bytes, revision " +
                file_revision(*current) + ".";
    } else if (current) {
        std::string head = masked ? mask_project_secrets(*current) : *current;
        if (head.size() > 2048) head = head.substr(0, 2048) + "...";
        hint += " Current content (first 2 KB): " + head;
    } else {
        hint += " The file does not exist now.";
    }
    (void)rel;
    fail("stale_revision", message, hint);
}

// Checks `expectedRevision` against the bytes on disk (`current`, nullptr when the file is missing). Absent: nothing
// is checked. A string: the file must exist with that revision. null (only where `allowNull`): the file must not exist.
void check_expected_revision(const Json& args, const std::string& rel, const std::string* current, bool allowNull,
                             bool masked) {
    auto it = args.find("expectedRevision");
    if (it == args.end()) return;
    if (it->is_null()) {
        if (!allowNull)
            fail("invalid_argument", "expectedRevision must be a string here, not null.",
                 "null (the file must not exist yet) is only for fs.write; pass the 'revision' that fs.read returned.");
        if (current)
            fail_stale(rel,
                       "'" + rel + "' already exists (revision " + file_revision(*current) +
                           "), but expectedRevision null asked to create it.",
                       current, masked);
        return;
    }
    if (!it->is_string())
        fail("invalid_argument", "expectedRevision must be a string.",
             "Pass the 'revision' that fs.read or the last fs.write returned (16 hex characters).");
    const std::string want = it->get<std::string>();
    if (!current)
        fail_stale(rel, "'" + rel + "' does not exist, but expectedRevision " + want + " was given.", nullptr, masked);
    const std::string have = file_revision(*current);
    if (want != have)
        fail_stale(rel, "'" + rel + "' is at revision " + have + ", not " + want + ": it changed since you read it.",
                   current, masked);
}

bool is_project_file_path(std::string_view rel) {
    // Any file called factoria.json, not only the one at the root: a project inside the project (an example, a copy) holds
    // a real secret just the same.
    const std::size_t slash = rel.find_last_of("/\\");
    if (slash != std::string_view::npos) rel.remove_prefix(slash + 1);
    return to_lower(std::string(rel)) == "factoria.json";
}

Result<stdfs::path> resolve_project_path(const std::string& projectDir, std::string_view relPath) {
    // The confinement rules live in fa::fs (core/fs.h, resolve_for_write): a project-relative path, no absolute form, no ".."
    // above the project, no symlink out. `projectDir` is this registration's folder, which need not be fs::project_root().
    // The managed folders stay open here (ManagedFolders::Allow): the callers are the tools' own files (selections, previews,
    // review files under `.factoria/`) and every read. A command that writes what its caller names uses resolve_write_path or
    // project_write_file (which refuse them, judged on the canonical path); fs.write, fs.edit and fs.delete do the same. A
    // write or a delete at a path a command derived from project data uses resolve_tool_output_path.
    return fs::resolve_for_write_in(stdfs::path(projectDir), fs::WriteRoot::Project, relPath, /*allowAnywhere=*/false,
                                    fs::ManagedFolders::Allow);
}

Result<stdfs::path> resolve_tool_output_path(const std::string& projectDir, std::string_view relPath) {
    return fs::resolve_for_write_in(stdfs::path(projectDir), fs::WriteRoot::Project, relPath, /*allowAnywhere=*/false,
                                    fs::ManagedFolders::AllowExceptAiConfig);
}

Result<stdfs::path> resolve_write_path(const std::string& projectDir, std::string_view path, fs::WriteRoot root,
                                       fs::ManagedFolders managed) {
    const bool anywhere = caller_capabilities().has(Capability::WriteAnywhere);
    stdfs::path rootDir(projectDir);
    // The tooling commands know their own project folder (projectDir), which need not be fs::project_root(): the default export
    // folder follows it, a folder set with set_export_dir does not.
    if (root == fs::WriteRoot::Export)
        rootDir = fs::export_dir_is_set() ? fs::export_dir() : rootDir / "build" / "export";
    else if (root == fs::WriteRoot::Save)
        rootDir = fs::user_dir();
    return fs::resolve_for_write_in(rootDir, root, path, anywhere, managed);
}

void register_fs_commands(CommandRegistry& registry, const std::string& projectDir) {
    // ---------------------------------------------------------------- list
    {
        CommandInfo info;
        info.name = "fs.list";
        info.category = "fs";
        info.summary = "List files and folders in the project.";
        info.description = "Project-relative. Hides the tools' folders (.factoria, version control) except the scratch "
                           "folder .factoria/tmp. Example: {\"path\":\"scenes\",\"recursive\":true}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"properties", Json::object({{"path", path_prop("read", "Folder to list (default: project root).")},
                                          {"recursive", bool_prop("Descend into subfolders.", false)},
                                          {"glob", str_prop("Only paths matching this glob, e.g. \"**/*.js\".")},
                                          {"limit", int_prop("Maximum entries returned.", 500)}})}});
        registry.add(info, [projectDir](const Json& args) {
            stdfs::path root = root_of(projectDir);
            stdfs::path dir = resolve_or_throw(projectDir, arg_string(args, "path", false, "."));
            std::error_code ec;
            if (!stdfs::is_directory(os(dir), ec))
                fail("not_found", "'" + rel_of(root, dir) + "' is not a directory.",
                     "Use fs.list on the parent folder to see what exists.");
            bool recursive = arg_bool(args, "recursive", false);
            std::string glob = arg_string(args, "glob", false);
            size_t limit = size_t(std::max<long>(1, arg_int(args, "limit", 500)));
            std::vector<std::pair<std::string, Json>> items;
            auto consider = [&](const stdfs::directory_entry& e) {
                std::string rel = rel_of(root, e.path());
                if (in_hidden_dir(rel)) return false;
                if (!glob.empty() && !glob_match(glob, rel)) return true;
                bool isDir = e.is_directory(ec);
                Json j = Json::object({{"path", rel}, {"type", isDir ? "dir" : "file"}});
                if (!isDir) j["size"] = e.file_size(ec);
                items.emplace_back(rel, std::move(j));
                return true;
            };
            if (recursive) {
                for (stdfs::recursive_directory_iterator it(os(dir), ec), end; !ec && it != end; it.increment(ec)) {
                    if (!consider(*it)) it.disable_recursion_pending();
                }
            } else {
                for (stdfs::directory_iterator it(os(dir), ec), end; !ec && it != end; it.increment(ec)) consider(*it);
            }
            std::sort(items.begin(), items.end(), [](auto& a, auto& b) { return a.first < b.first; });
            Json arr = Json::array();
            for (auto& [k, v] : items) {
                if (arr.size() >= limit) break;
                arr.push_back(std::move(v));
            }
            return Json::object({{"entries", arr}, {"count", arr.size()}, {"truncated", items.size() > limit}});
        });
    }
    // ---------------------------------------------------------------- read
    {
        CommandInfo info;
        info.name = "fs.read";
        info.category = "fs";
        info.summary = "Read a text file (optionally a line range).";
        info.description =
            "Example: {\"path\":\"scripts/player.js\",\"startLine\":1,\"endLine\":80}. "
            "Binary files are refused. Set numbered=true to get line numbers for fs.edit planning. In "
            "any file called factoria.json (the project's, or one of a project inside it) the value of "
            "storage.encryptionSecret (the key that seals the game's saves) is "
            "shown as \"(hidden)\", here and in fs.search; fs.write of a file that says \"(hidden)\" keeps the "
            "real secret. The result's `revision` (16 hex characters: the sha256 of the file's bytes as stored, line "
            "endings included, of the whole file even for a line range) is what fs.write, fs.edit and fs.delete take "
            "as "
            "expectedRevision, so a change made by another chat since you read the file is not overwritten. A text "
            "file "
            "up to 1 MiB gets its `revision` here; a larger or binary one cannot be read by fs.read, so its revision "
            "comes only from the result of the fs.write or fs.edit that last changed it.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"properties",
              Json::object({{"path", path_prop("read", "Project-relative file path.")},
                            {"startLine", int_prop("First line (1-based).", 1)},
                            {"endLine", int_prop("Last line, inclusive (default: end of file).", 0)},
                            {"numbered", bool_prop("Prefix every line with its number and a tab.", false)}})},
             {"required", Json::array({"path"})}});
        registry.add(info, [projectDir](const Json& args) {
            stdfs::path root = root_of(projectDir);
            std::string rel = arg_string(args, "path", true);
            stdfs::path p = resolve_or_throw(projectDir, rel);
            std::error_code ec;
            if (!stdfs::exists(os(p), ec))
                fail("not_found", "File '" + rel + "' does not exist.", "Use fs.list to see available files.");
            if (stdfs::is_directory(os(p), ec))
                fail("invalid_argument", "'" + rel + "' is a directory.", "Use fs.list to list it.");
            if (stdfs::file_size(os(p), ec) > kMaxReadBytes)
                fail("too_large", "File is larger than 1 MiB.",
                     "Read a slice with startLine/endLine or use fs.search.");
            auto text = tooling_detail::read_file(p);
            if (!text) fail("failed", "Cannot read '" + rel + "'.");
            if (is_binary(*text))
                fail("binary_file", "'" + rel + "' is a binary file.", "Only text files can be read.");
            long start = std::max<long>(1, arg_int(args, "startLine", 1));
            long end = arg_int(args, "endLine", 0);
            if (end <= 0) end = LONG_MAX;
            long total = 0;
            const std::string relPath = rel_of(root, p);
            const bool isProject = is_project_file_path(relPath) || is_checkpoint_object(relPath);
            std::string content = lines_slice(isProject ? mask_project_secrets(*text) : *text, start, end,
                                              arg_bool(args, "numbered", false), &total);
            return Json::object({{"path", rel_of(root, p)},
                                 {"content", content},
                                 {"startLine", start},
                                 {"totalLines", total},
                                 {"bytes", text->size()},
                                 {"revision", file_revision(*text)}});
        });
    }
    // --------------------------------------------------------------- write
    {
        CommandInfo info;
        info.name = "fs.write";
        info.category = "fs";
        info.readOnly = false;
        info.summary =
            "Create or overwrite a file (text, or binary via base64; parent folders are created; the write is atomic).";
        info.description =
            "Example: {\"path\":\"scripts/enemy.js\",\"content\":\"export default class ...\"}. "
            "For binary files such as PNG sprites pass encoding=\"base64\" and the base64 of the bytes as content "
            "(e.g. {\"path\":\"sprites/hero.png\",\"encoding\":\"base64\",\"content\":\"iVBORw0KGgo...\"}). "
            "For small changes to an existing file prefer fs.edit. .json files are checked for syntax "
            "and a warning is returned if invalid; run project.validate afterwards. The file is replaced atomically (a "
            "temporary file is renamed over it), so hot reload never reads a half-written file. Writing into "
            ".factoria/ is refused except "
            ".factoria/tmp/, the scratch folder for throw-away files (the same rule as scene.save). So is writing an "
            "AI tool's configuration (.claude/, .codex/, .cursor/, .gemini/, .vscode/, .mcp.json): it decides what "
            "those tools may run, so the user edits it (managed_path_denied). Every write "
            "returns the "
            "file's new `revision`. With expectedRevision (a revision from fs.read, or null for \"the file must not "
            "exist yet\") a file that changed since is not overwritten: stale_revision. The check and the write use "
            "the "
            "same bytes read once, under one lock that fs.edit and fs.delete share, so two calls of this process "
            "cannot both pass the check; another process (a git checkout, an editor) can still change the "
            "file "
            "between the check and the rename.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"properties",
              Json::object(
                  {{"path", path_prop("write", "Project-relative file path.")},
                   {"content", str_prop("Full new file content (base64 text when encoding=base64).")},
                   {"encoding", Json::object({{"type", "string"},
                                              {"enum", Json::array({"utf8", "base64"})},
                                              {"default", "utf8"},
                                              {"description", "\"utf8\" writes content as text; \"base64\" decodes it "
                                                              "and writes the bytes (images, audio)."}})},
                   {"overwrite", bool_prop("Allow replacing an existing file.", true)},
                   {"expectedRevision",
                    Json::object(
                        {{"type", Json::array({"string", "null"})},
                         {"description",
                          "The `revision` fs.read (or the last write) returned. A string: the write only happens "
                          "if the file still has that revision, else the call fails with stale_revision and the "
                          "hint holds the file's current first 2 KB. null: create-only, fails with stale_revision "
                          "if the file already exists (two chats cannot both create it). Absent: no check."}})}})},
             {"required", Json::array({"path", "content"})}});
        registry.add(info, [projectDir](const Json& args) {
            stdfs::path root = root_of(projectDir);
            std::string rel = arg_string(args, "path", true);
            std::string content = arg_string(args, "content", true);
            std::string encoding = arg_string(args, "encoding", false, "utf8");
            if (encoding != "utf8" && encoding != "base64")
                fail("invalid_argument", "Unknown encoding '" + encoding + "'.",
                     "Use \"utf8\" (default) or \"base64\".");
            if (encoding == "base64") {
                // base64_decode skips unknown characters, so validate first and point at the bad one.
                size_t pad = 0;
                for (size_t i = 0; i < content.size(); ++i) {
                    char c = content[i];
                    bool ok =
                        std::isalnum(static_cast<unsigned char>(c)) || c == '+' || c == '/' || c == '-' || c == '_';
                    if (c == '=') {
                        ++pad;
                        continue;
                    }
                    if (std::isspace(static_cast<unsigned char>(c))) continue;
                    if (!ok || pad)
                        fail("invalid_argument",
                             std::string("Invalid base64 at character ") + std::to_string(i) + " ('" + c + "').",
                             pad ? "'=' padding may only appear at the very end."
                                 : "Use only A-Z a-z 0-9 + / (and optional trailing '='); no data: prefix, quotes or "
                                   "other text.");
                }
                auto bytes = base64_decode(content);
                content.assign(reinterpret_cast<const char*>(bytes.data()), bytes.size());
            }
            stdfs::path p = resolve_writable_or_throw(projectDir, rel);
            std::string r = rel_of(root, p);
            if (r == ".")
                fail("invalid_argument", "Writing to '" + rel + "' is not allowed.",
                     "Give a file path inside the project.");
            if (content.size() > kMaxWriteBytes) fail("too_large", "Content larger than 8 MiB.");
            std::error_code ec;
            bool existed = stdfs::exists(os(p), ec);
            if (stdfs::is_directory(os(p), ec)) fail("invalid_argument", "'" + rel + "' is a directory.");
            std::lock_guard<std::mutex> changing(file_change_mutex());
            // One read of what is on disk serves the revision check and the hidden secret.
            std::optional<std::string> old;
            if (existed) old = tooling_detail::read_file(p);
            if (existed && !old && args.contains("expectedRevision"))  // locked or unreadable: not a missing file
                fail("failed", "Cannot read '" + rel + "' to check its revision.",
                     "Close the program that has it open (a locked file on Windows) or check its permissions, then "
                     "retry.");
            // factoria.json holds the storage secret that fs.read hides: replacing a file that exists but cannot be read would
            // drop the real secret (there is nothing to put it back from), so it is an error like fs.edit's, not a fresh write.
            if (existed && !old && is_project_file_path(r))
                fail("failed", "Cannot read '" + rel + "' to keep its hidden storage secret before replacing it.",
                     "Close the program that has it open (a locked file on Windows) or check its permissions, then "
                     "retry.");
            check_expected_revision(args, r, old ? &*old : nullptr, /*allowNull=*/true, is_project_file_path(r));
            if (is_project_file_path(r) && content.find(kHiddenSecret) != std::string::npos)
                content = keep_hidden_secret(content, old ? *old : std::string());
            if (existed && !arg_bool(args, "overwrite", true))
                fail("exists", "'" + rel + "' already exists.", "Pass overwrite=true or choose another path.");
            std::string err;
            if (!tooling_detail::write_file(p, content, &err)) fail("failed", err);
            Json out = Json::object(
                {{"path", r}, {"bytes", content.size()}, {"created", !existed}, {"revision", file_revision(content)}});
            if (ends_with(r, ".json")) {
                auto parsed = parse_json(content, r);
                if (!parsed.ok()) out["warning"] = "File written but is not valid JSON: " + parsed.error().to_string();
            }
            return out;
        });
    }
    // ---------------------------------------------------------------- edit
    {
        CommandInfo info;
        info.name = "fs.edit";
        info.category = "fs";
        info.readOnly = false;
        info.summary = "Replace exact text in a file (must match exactly once unless replaceAll).";
        info.description =
            "Example: {\"path\":\"scripts/player.js\",\"find\":\"speed = 300\",\"replace\":\"speed = 360\"}. "
            "Fails if 'find' is not found or matches several places; include more surrounding text to make it unique. "
            "Same write rule as fs.write (inside .factoria/ only .factoria/tmp/ may be edited). In a factoria.json the "
            "text "
            "is matched as fs.read shows it, with storage.encryptionSecret as \"(hidden)\": an edit that leaves "
            "\"(hidden)\" as the secret keeps the real one. With expectedRevision (the `revision` of fs.read or of the "
            "last "
            "write) the edit only happens if the file still has it, else stale_revision with the file's current first "
            "2 KB; the result carries the new `revision`.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"properties", Json::object({{"path", path_prop("write", "Project-relative file path.")},
                                          {"find", str_prop("Exact text to find (whitespace-sensitive).")},
                                          {"replace", str_prop("Replacement text (may be empty to delete).")},
                                          {"replaceAll", bool_prop("Replace every occurrence.", false)},
                                          {"expectedRevision",
                                           str_prop("The `revision` fs.read or the last write returned; the edit fails "
                                                    "with stale_revision if the file has changed since. Absent: no "
                                                    "check.")}})},
             {"required", Json::array({"path", "find", "replace"})}});
        registry.add(info, [projectDir](const Json& args) {
            stdfs::path root = root_of(projectDir);
            std::string rel = arg_string(args, "path", true);
            std::string find = arg_string(args, "find", true), repl = arg_string(args, "replace", true);
            if (find.empty())
                fail("invalid_argument", "'find' must not be empty.", "Use fs.write to create or replace whole files.");
            stdfs::path p = resolve_writable_or_throw(projectDir, rel);
            std::string r = rel_of(root, p);
            std::lock_guard<std::mutex> changing(file_change_mutex());
            auto text = tooling_detail::read_file(p);
            if (!text) {
                std::error_code existsEc;
                if (stdfs::exists(os(p), existsEc))
                    fail("failed", "Cannot read '" + rel + "'.",
                         "Close the program that has it open (a locked file on Windows) or check its permissions, then "
                         "retry.");
                fail("not_found", "File '" + rel + "' does not exist.", "Use fs.list, or fs.write to create it.");
            }
            if (is_binary(*text)) fail("binary_file", "'" + rel + "' is a binary file.");
            check_expected_revision(args, r, &*text, /*allowNull=*/false, is_project_file_path(r));
            // In factoria.json the match runs on what fs.read shows, with the secret as "(hidden)": a `find` that tried a
            // prefix of the real secret would otherwise tell by "matched" or "not found" whether it was right.
            const bool isProject = is_project_file_path(r);
            const std::string realText = isProject ? *text : std::string();  // the secret is put back from it
            if (isProject) *text = mask_project_secrets(*text);
            std::vector<size_t> positions;
            for (size_t pos = text->find(find); pos != std::string::npos; pos = text->find(find, pos + find.size()))
                positions.push_back(pos);
            if (positions.empty())
                fail("no_match", "Text to replace was not found in '" + rel + "'.",
                     "Read the file with fs.read and copy the text exactly (indentation, quotes, line breaks).");
            bool all = arg_bool(args, "replaceAll", false);
            if (positions.size() > 1 && !all) {
                std::string lines;
                for (size_t pos : positions) {
                    auto ln = 1 + std::count(text->begin(), text->begin() + std::ptrdiff_t(pos), '\n');
                    lines += (lines.empty() ? "" : ", ") + std::to_string(ln);
                }
                fail("ambiguous",
                     "Text matches " + std::to_string(positions.size()) + " places in '" + rel + "' (lines " + lines +
                         ").",
                     "Include more surrounding context in 'find' so it matches once, or pass replaceAll=true.");
            }
            std::string out;
            size_t last = 0;
            for (size_t pos : positions) {
                out.append(*text, last, pos - last);
                out += repl;
                last = pos + find.size();
                if (!all) break;
            }
            out.append(*text, last, std::string::npos);
            if (isProject && out.find(kHiddenSecret) != std::string::npos) out = keep_hidden_secret(out, realText);
            std::string err;
            if (!tooling_detail::write_file(p, out, &err)) fail("failed", err);
            Json res = Json::object(
                {{"path", r}, {"replacements", all ? positions.size() : size_t(1)}, {"revision", file_revision(out)}});
            if (ends_with(r, ".json")) {
                auto parsed = parse_json(out, r);
                if (!parsed.ok()) res["warning"] = "File is no longer valid JSON: " + parsed.error().to_string();
            }
            return res;
        });
    }
    // -------------------------------------------------------------- search
    {
        CommandInfo info;
        info.name = "fs.search";
        info.category = "fs";
        info.summary = "Search text in project files (substring or regex).";
        info.description =
            "Skips binary files and .factoria/.git. Example: {\"query\":\"RigidBody2D\",\"glob\":\"**/*.json\"} "
            "or {\"query\":\"onUpdate\\\\(\",\"regex\":true}.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"properties", Json::object({{"query", str_prop("Text or regular expression (ECMAScript).")},
                                          {"regex", bool_prop("Treat query as a regular expression.", false)},
                                          {"caseSensitive", bool_prop("Case-sensitive match.", false)},
                                          {"path", path_prop("read", "Folder to search (default: project root).")},
                                          {"glob", str_prop("Only files matching this glob, e.g. \"**/*.js\".")},
                                          {"limit", int_prop("Maximum matches returned.", 100)}})},
             {"required", Json::array({"query"})}});
        registry.add(info, [projectDir](const Json& args) {
            stdfs::path root = root_of(projectDir);
            std::string query = arg_string(args, "query", true);
            if (query.empty()) fail("invalid_argument", "'query' must not be empty.");
            bool cs = arg_bool(args, "caseSensitive", false);
            std::regex re;
            bool useRe = arg_bool(args, "regex", false);
            if (useRe) {
                try {
                    re = std::regex(query, cs ? std::regex::ECMAScript : (std::regex::ECMAScript | std::regex::icase));
                } catch (const std::regex_error& e) {
                    fail("invalid_argument", std::string("Invalid regular expression: ") + e.what(),
                         "Escape special characters with \\\\ or set regex=false for a plain substring search.");
                }
            }
            std::string needle = cs ? query : to_lower(query);
            stdfs::path dir = resolve_or_throw(projectDir, arg_string(args, "path", false, "."));
            std::string glob = arg_string(args, "glob", false);
            size_t limit = size_t(std::max<long>(1, arg_int(args, "limit", 100)));
            Json matches = Json::array();
            size_t filesScanned = 0;
            bool truncated = false;
            std::error_code ec;
            std::vector<std::string> paths;
            if (stdfs::is_regular_file(os(dir), ec)) {
                paths.push_back(rel_of(root, dir));
            } else {
                for (stdfs::recursive_directory_iterator it(os(dir), ec), end; !ec && it != end; it.increment(ec)) {
                    std::string rel = rel_of(root, it->path());
                    if (in_hidden_dir(rel)) {
                        it.disable_recursion_pending();
                        continue;
                    }
                    if (!it->is_regular_file(ec)) continue;
                    if (!glob.empty() && !glob_match(glob, rel)) continue;
                    paths.push_back(rel);
                }
            }
            std::sort(paths.begin(), paths.end());
            for (const auto& rel : paths) {
                stdfs::path p = root / rel;
                if (stdfs::file_size(os(p), ec) > kMaxSearchFileBytes) continue;
                auto text = tooling_detail::read_file(p);
                if (!text || is_binary(*text)) continue;
                ++filesScanned;
                if (is_project_file_path(rel) || is_checkpoint_object(rel)) *text = mask_project_secrets(*text);
                std::istringstream in(*text);
                std::string line;
                long n = 0;
                while (std::getline(in, line)) {
                    ++n;
                    bool hit = useRe ? std::regex_search(line, re)
                                     : (cs ? line : to_lower(line)).find(needle) != std::string::npos;
                    if (!hit) continue;
                    if (matches.size() >= limit) {
                        truncated = true;
                        break;
                    }
                    if (line.size() > 300) line = line.substr(0, 300) + "...";
                    matches.push_back(Json::object({{"path", rel}, {"line", n}, {"text", line}}));
                }
                if (truncated) break;
            }
            return Json::object({{"matches", matches},
                                 {"count", matches.size()},
                                 {"filesScanned", filesScanned},
                                 {"truncated", truncated}});
        });
    }
    // -------------------------------------------------------------- delete
    {
        CommandInfo info;
        info.name = "fs.delete";
        info.category = "fs";
        info.readOnly = false;
        info.summary = "Delete a file or folder from the project.";
        info.description =
            "Folders need recursive=true. factoria.json and ENGINE_FEEDBACK.json cannot be deleted. Not undoable "
            "unless the project is under version control. Inside .factoria/ (screenshots, saves, AI transcripts) "
            "only the scratch folder .factoria/tmp/ can be deleted, the same folder fs.write and scene.save may "
            "write to. An AI tool's configuration (.claude/, .mcp.json and the others fs.write names) cannot be "
            "deleted either. With expectedRevision (the `revision` of fs.read) a file that changed since is not "
            "deleted: "
            "stale_revision; it applies to a file, not to a folder. Example: {\"path\":\"scripts/old.js\"} or "
            "{\"path\":\".factoria/tmp\",\"recursive\":true}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"properties",
              Json::object({{"path", path_prop("write", "Project-relative path.")},
                            {"recursive", bool_prop("Delete a folder and everything in it.", false)},
                            {"expectedRevision", str_prop("The `revision` fs.read returned; the delete fails with "
                                                          "stale_revision if the file has changed since. Files only. "
                                                          "Absent: no check.")}})},
             {"required", Json::array({"path"})}});
        registry.add(info, [projectDir](const Json& args) {
            stdfs::path root = root_of(projectDir);
            std::string rel = arg_string(args, "path", true);
            stdfs::path p = resolve_writable_or_throw(projectDir, rel);
            std::string r = rel_of(root, p);
            if (r == "." || r == "factoria.json" || r == "ENGINE_FEEDBACK.json")
                fail("invalid_argument", "Deleting '" + rel + "' is not allowed.",
                     "The project root, factoria.json and ENGINE_FEEDBACK.json are protected.");
            std::error_code ec;
            if (!stdfs::exists(stdfs::symlink_status(os(p), ec))) fail("not_found", "'" + rel + "' does not exist.");
            if (stdfs::is_directory(os(p), ec) && !stdfs::is_symlink(os(p), ec)) {
                if (args.contains("expectedRevision"))
                    fail("invalid_argument", "expectedRevision applies to files, and '" + rel + "' is a folder.",
                         "Leave expectedRevision out to delete a folder.");
                if (!arg_bool(args, "recursive", false))
                    fail("invalid_argument", "'" + rel + "' is a folder.",
                         "Pass recursive=true to delete it with its contents.");
                auto n = fs::remove_tree(p, ec);
                if (ec) fail("failed", "Delete failed: " + ec.message());
                return Json::object({{"path", r}, {"deleted", n}});
            }
            std::lock_guard<std::mutex> changing(file_change_mutex());
            if (args.contains("expectedRevision")) {
                auto cur = tooling_detail::read_file(p);
                if (!cur)  // it exists (checked above) but cannot be read: not a missing file
                    fail("failed", "Cannot read '" + rel + "' to check its revision.",
                         "Close the program that has it open (a locked file on Windows) or check its permissions, then "
                         "retry.");
                check_expected_revision(args, r, cur ? &*cur : nullptr, /*allowNull=*/false, is_project_file_path(r));
            }
            fs::remove_file(os(p), ec);
            if (ec) fail("failed", "Delete failed: " + ec.message());
            return Json::object({{"path", r}, {"deleted", 1}});
        });
    }
    declare_command_capabilities(registry, {{"fs.list", capability_sets::reads()},
                                            {"fs.read", capability_sets::reads()},
                                            {"fs.search", capability_sets::reads()},
                                            {"fs.write", capability_sets::writes_project()},
                                            {"fs.edit", capability_sets::writes_project()},
                                            {"fs.delete", capability_sets::writes_project()}});
}

}  // namespace fa
