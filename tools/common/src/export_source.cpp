// The embedded asset source of the files an export ships (docs/EXPORTING.md, "Asset source and licence check").
#include <algorithm>
#include <string_view>

#include "export_internal.h"
#include "fa/core/hash.h"
#include "fa/tooling/asset_source.h"

namespace fa::export_detail {

namespace {
// Over this size a file cannot carry a source the engine wrote (embed_source_for refuses it): it ships as it is, unread.
constexpr std::uintmax_t kMaxStripBytes = std::uintmax_t(1) << 30;
}  // namespace

Result<void> strip_asset_sources(ExportAssets& ea) {
    if (ea.project.settings.keepAssetSource) return {};
    std::vector<std::string> candidates;  // a copy: nothing below changes ea.files, but the order is the export's
    for (const std::string& f : ea.files)
        if (source_format_for(f) != SourceFormat::None) candidates.push_back(f);
    for (const std::string& path : candidates) {
        const auto staged = ea.project.staged.find(path);
        const stdfs::path from = staged != ea.project.staged.end() ? staged->second : ea.project.dir / fs::path_from_utf8(path);
        std::error_code ec;
        const std::uintmax_t size = stdfs::file_size(os_path(from), ec);
        if (ec || size > kMaxStripBytes) continue;
        auto text = read_file(from);
        if (!text) continue;  // the copy that follows reports a file that cannot be read
        std::vector<std::uint8_t> bytes(text->begin(), text->end());
        text.reset();
        auto stripped = strip_source_for(path, bytes);
        if (!stripped.ok()) {
            ea.report.warnings.push_back(path + " could not be checked for an embedded source, so it ships as it is: " +
                                         stripped.error().message);
            continue;
        }
        if (!*stripped) continue;
        const stdfs::path cached =
            ea.cacheDir / "no-source" / (sha256_hex(bytes.data(), bytes.size()) + fs::extension(path));
        std::error_code sizeEc;
        const std::uintmax_t have = stdfs::file_size(os_path(cached), sizeEc);  // named by its hash: the right size is the file
        if (sizeEc || have != bytes.size()) {
            std::string why;
            if (!write_file(cached, std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()), &why)) {
                ea.report.warnings.push_back(path + " carries an embedded source that could not be removed, so it ships with it: " +
                                             why);
                continue;
            }
        }
        ea.project.staged[path] = cached;
        ++ea.report.assetSourceStripped;
    }
    return {};
}

}  // namespace fa::export_detail
