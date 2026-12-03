#include "fa/core/private_file.h"

#include <atomic>
#include <chrono>
#include <filesystem>
#include <string>
#include <vector>
#ifdef _WIN32
#include <process.h>
#else
#include <unistd.h>
#endif

#include "fa/core/fs.h"
#include "private_file_os.h"

namespace fa::fs {

namespace stdfs = std::filesystem;

Result<void> write_private(std::string_view path, std::string_view bytes) {
    static std::atomic<unsigned> counter{0};
    stdfs::path target = path_from_utf8(path);
    if (target.empty()) return make_error("Cannot write a private file: the path is empty", "Give the file's path.");
    std::error_code ec;
    if (target.has_parent_path()) stdfs::create_directories(os_path(target.parent_path()), ec);
    if (ec) {
        return make_error("Cannot create the folder of '" + std::string(path) + "': " + ec.message(),
                          "Check the folder can be written to.");
    }
    if (stdfs::is_symlink(os_path(target), ec)) {
        const stdfs::path resolved = stdfs::canonical(os_path(target), ec);
        if (!ec) target = resolved;  // a link that points nowhere (yet) is replaced by the file, as a plain write would
    }
#ifdef _WIN32
    const long long pid = _getpid();
#else
    const long long pid = static_cast<long long>(::getpid());
#endif
    stdfs::path tmp = target;
    tmp += ".fa-tmp" + std::to_string(pid) + "_" + std::to_string(counter++);
    const stdfs::path osTarget = os_path(target), osTmp = os_path(tmp);
    if (std::string problem = detail::create_private_file(osTmp, bytes); !problem.empty()) {
        stdfs::remove(osTmp, ec);
        return make_error("Cannot write '" + std::string(path) + "': " + problem,
                          "Check the folder exists and is writable, and that the disk is not full.");
    }
    replace_file(osTmp, osTarget, ec);
    if (ec) {
        std::error_code ignored;
        stdfs::remove(osTmp, ignored);
        return make_error(
            "Cannot replace '" + std::string(path) + "': " + ec.message(),
            "Check the file is writable and not open in another program. The old file was left untouched.");
    }
    return {};
}

namespace {

// A temporary file younger than this may belong to a write in flight in another process or thread: it is left alone.
constexpr std::chrono::seconds kOrphanTempAge{60};

// Removes "<target>.fa-tmp*" files next to `target` that are at least kOrphanTempAge old (the temporary files of a write
// that crashed; one younger than that may be another writer's, still being published). Best effort.
void remove_stale_temps(const stdfs::path& target) {
    stdfs::path prefix = target.filename();
    prefix += ".fa-tmp";
    const auto& wanted = prefix.native();
    std::error_code ec;
    const stdfs::path folder = target.has_parent_path() ? target.parent_path() : stdfs::path(".");
    stdfs::directory_iterator it(os_path(folder), ec);
    if (ec) return;
    std::vector<stdfs::path> stale;
    const auto now = stdfs::file_time_type::clock::now();
    for (; it != stdfs::directory_iterator(); it.increment(ec)) {
        if (ec) break;
        const stdfs::path fileName = it->path().filename();  // keep the path alive: native() refers into it
        const auto& name = fileName.native();
        if (name.size() <= wanted.size() || name.compare(0, wanted.size(), wanted) != 0) continue;
        std::error_code timeEc;
        const auto written = it->last_write_time(timeEc);
        if (timeEc || now - written < kOrphanTempAge) continue;  // unknown age or young: not ours to delete
        stale.push_back(it->path());
    }
    for (const stdfs::path& file : stale) stdfs::remove(file, ec);
}

}  // namespace

Result<void> write_private_new(std::string_view path, std::string_view bytes) {
    const stdfs::path target = path_from_utf8(path);
    if (target.empty()) return make_error("Cannot write a private file: the path is empty", "Give the file's path.");
    std::error_code ec;
    if (target.has_parent_path()) stdfs::create_directories(os_path(target.parent_path()), ec);
    if (ec) {
        return make_error("Cannot create the folder of '" + std::string(path) + "': " + ec.message(),
                          "Check the folder can be written to.");
    }
    // A complete private temporary file first, then published under the target name only if nothing is there: a reader
    // (or a crash) never finds a short file at the target. A crash between the two leaves a temporary file holding the
    // bytes (a key): those of this target are removed first.
    remove_stale_temps(target);
    static std::atomic<unsigned> counter{0};
#ifdef _WIN32
    const long long pid = _getpid();
#else
    const long long pid = static_cast<long long>(::getpid());
#endif
    stdfs::path tmp = target;
    tmp += ".fa-tmp" + std::to_string(pid) + "_" + std::to_string(counter++);
    const stdfs::path osTarget = os_path(target), osTmp = os_path(tmp);
    std::string problem = detail::create_private_file(osTmp, bytes);
    if (problem.empty()) problem = detail::publish_new(osTmp, osTarget);
    if (!problem.empty()) {
        std::error_code ignored;
        stdfs::remove(osTmp, ignored);
        return make_error(
            "Cannot write '" + std::string(path) + "': " + problem,
            "Check the folder exists and is writable, that the disk is not full, and that no file is there already.");
    }
    return {};
}

Result<void> make_private(std::string_view path) {
    const stdfs::path file = os_path(path_from_utf8(path));
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec)) {
        return make_error("Cannot restrict '" + std::string(path) + "': it is not a file", "Check the path.");
    }
    if (std::string problem = detail::restrict_to_owner(file); !problem.empty()) {
        return make_error("Cannot restrict '" + std::string(path) + "' to its owner: " + problem,
                          "Check you own the file and can change its permissions.");
    }
    return {};
}

}  // namespace fa::fs
