// The embedded asset source of the files an export ships (docs/EXPORTING.md, "Asset source and licence check").
#include <algorithm>
#include <chrono>
#include <set>
#include <string_view>

#include "export_internal.h"
#include "fa/core/hash.h"
#include "fa/tooling/asset_source.h"

namespace fa::export_detail {

namespace {
// Over this size a file cannot be read to take its source out (embed_source_for refuses it too): it ships as it is, with a warning
// when it may carry one.
constexpr std::uintmax_t kMaxStripBytes = std::uintmax_t(1) << 30;

// Removes what an earlier export left in the folder of stripped copies and this one did not use. Only a copy untouched for an
// hour goes: another export of the same project (the editor and the CLI at once) may have staged one that it has not copied
// yet, and the rest stay for the next export. Best effort: a file that cannot be removed (open elsewhere on Windows) is left too.
void drop_unused_copies(const stdfs::path& folder, const std::set<stdfs::path>& used) {
    std::error_code ec;
    if (!stdfs::is_directory(os_path(folder), ec)) return;
    const auto oldest = stdfs::file_time_type::clock::now() - std::chrono::hours(1);
    std::vector<stdfs::path> stale;
    bool keptAny = false;
    for (stdfs::directory_iterator it(os_path(folder), ec), end; !ec && it != end; it.increment(ec)) {
        if (used.contains(it->path().filename())) continue;
        std::error_code tec;
        const auto when = stdfs::last_write_time(it->path(), tec);
        if (!tec && when < oldest)
            stale.push_back(it->path());
        else
            keptAny = true;
    }
    for (const stdfs::path& p : stale) stdfs::remove(p, ec);
    if (used.empty() && !keptAny) stdfs::remove(os_path(folder), ec);
}
}  // namespace

Result<void> strip_graph_editor_data(ExportAssets& ea) {
    const std::vector<std::string> candidates = ea.files;  // replace() does not add to it for a file it has
    for (const std::string& path : candidates) {
        if (!ends_with(to_lower(path), ".animgraph.json")) continue;
        const auto staged = ea.project.staged.find(path);
        const stdfs::path from =
            staged != ea.project.staged.end() ? staged->second : ea.project.dir / fs::path_from_utf8(path);
        const auto text = read_file(from);
        if (!text) continue;  // the copy that follows reports a file that cannot be read
        auto json = parse_json(starts_with(*text, "\xEF\xBB\xBF") ? text->substr(3) : *text, path);
        if (!json.ok() || !json->is_object() || !json->contains("editor")) continue;
        json->erase("editor");
        const std::string out = dump_json(*json);
        const stdfs::path cached = ea.cacheDir / "no-editor" / (sha256_hex(out) + ".json");
        std::string why;
        if (!write_file(cached, out, &why)) return err("export: " + why);
        ea.replace(path, path, cached);
    }
    return {};
}

Result<void> strip_asset_sources(ExportAssets& ea) {
    const stdfs::path folder = ea.cacheDir / "no-source";
    std::set<stdfs::path> used;  // names in `folder` this export ships from
    if (!ea.project.settings.keepAssetSource) {
        std::vector<std::string> candidates;  // a copy: nothing below changes ea.files, but the order is the export's
        for (const std::string& f : ea.files)
            if (source_format_for(f) != SourceFormat::None) candidates.push_back(f);
        for (const std::string& path : candidates) {
            const auto staged = ea.project.staged.find(path);
            const stdfs::path from =
                staged != ea.project.staged.end() ? staged->second : ea.project.dir / fs::path_from_utf8(path);
            // Look at the structure of the file first: most files carry no source, and they are not read at all.
            auto may = file_may_carry_source(os_path(from));
            if (!may.ok() || !*may) continue;  // (a file that cannot be opened is reported by the copy that follows)
            std::error_code ec;
            const std::uintmax_t size = stdfs::file_size(os_path(from), ec);
            if (ec) continue;
            if (size > kMaxStripBytes) {
                ea.report.warnings.push_back(path + " may carry an embedded source but is over 1 GiB, which is too "
                                                    "large to take it out, so it ships as it is");
                continue;
            }
            auto text = read_file(from);
            if (!text) continue;  // the copy that follows reports a file that cannot be read
            std::vector<std::uint8_t> bytes(text->begin(), text->end());
            text.reset();
            auto stripped = strip_source_for(path, bytes);
            if (!stripped.ok()) {
                ea.report.warnings.push_back(
                    path +
                    " could not be checked for an embedded source, so it ships as it is: " + stripped.error().message);
                continue;
            }
            if (!*stripped) continue;
            const std::string name = sha256_hex(bytes.data(), bytes.size()) + fs::extension(path);
            const stdfs::path cached = folder / name;
            std::error_code sizeEc;
            const std::uintmax_t have =
                stdfs::file_size(os_path(cached), sizeEc);  // named by its hash: the right size is the file
            if (sizeEc || have != bytes.size()) {
                std::string why;
                if (!write_file(cached, std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()),
                                &why)) {
                    ea.report.warnings.push_back(
                        path + " carries an embedded source that could not be removed, so it ships with it: " + why);
                    continue;
                }
            }
            used.insert(stdfs::path(name));
            ea.project.staged[path] = cached;
            ++ea.report.assetSourceStripped;
        }
    }
    drop_unused_copies(folder, used);
    return {};
}

}  // namespace fa::export_detail
