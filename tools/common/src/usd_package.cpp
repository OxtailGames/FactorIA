// The .usdz package and the files a source names (usd_stage.h). A .usdz is a zip whose entries are stored (not
// compressed, not encrypted), so a layer or a texture is a range of the package's bytes. The first entry is the default
// layer.
//
// Paths a layer names are resolved against the layer's folder and never leave the folder of the source (or the package):
// remote addresses, absolute paths and paths that climb out are refused.
#include <algorithm>
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "usd_stage.h"

namespace fa::usd {

namespace {

constexpr std::size_t kMaxLayerFiles = 1024;

std::uint32_t le(std::span<const std::uint8_t> bytes, std::size_t at, std::size_t n) {
    std::uint32_t out = 0;
    for (std::size_t i = 0; i < n; ++i) out |= std::uint32_t(bytes[at + i]) << (8 * i);
    return out;
}

bool usd_name(std::string_view name) {
    const std::size_t dot = name.find_last_of('.');
    if (dot == std::string_view::npos) return false;
    std::string ext(name.substr(dot));
    for (char& c : ext) c = c >= 'A' && c <= 'Z' ? char(c - 'A' + 'a') : c;
    return ext == ".usd" || ext == ".usda" || ext == ".usdc";
}

std::string folder_of(std::string_view path) {
    const std::size_t slash = path.find_last_of('/');
    return slash == std::string_view::npos ? std::string() : std::string(path.substr(0, slash));
}

// `asset` seen from `folder`, without "." and "..". Nullopt when it climbs above the root.
std::optional<std::string> join_inside(std::string_view folder, std::string_view asset) {
    std::vector<std::string_view> parts;
    auto walk = [&parts](std::string_view text) {
        std::size_t start = 0;
        while (start <= text.size()) {
            std::size_t end = text.find('/', start);
            if (end == std::string_view::npos) end = text.size();
            const std::string_view part = text.substr(start, end - start);
            start = end + 1;
            if (part.empty() || part == ".") continue;
            if (part == "..") {
                if (parts.empty()) return false;
                parts.pop_back();
                continue;
            }
            parts.push_back(part);
        }
        return true;
    };
    if (!walk(folder) || !walk(asset)) return std::nullopt;
    std::string out;
    for (const std::string_view part : parts) {
        if (!out.empty()) out += '/';
        out += part;
    }
    return out;
}

}  // namespace

Result<std::shared_ptr<const Package>> read_package(BytesPtr bytes, std::string_view file) {
    const std::span<const std::uint8_t> data(*bytes);
    auto bad = [&](const std::string& what) {
        return Error{
            std::string(file) + ": not a .usdz package: " + what + ".",
            "A .usdz is a zip of stored (uncompressed) files whose first one is a USD layer: export it again."};
    };
    // The end of central directory record sits before a comment of at most 64 KiB.
    if (data.size() < 22) return bad("it is shorter than a zip");
    std::size_t end = data.size() - 22;
    const std::size_t lowest = data.size() > 22 + 65535 ? data.size() - 22 - 65535 : 0;
    while (le(data, end, 4) != 0x06054b50u) {
        if (end == lowest) return bad("it has no zip directory (cut short?)");
        --end;
    }
    const std::uint32_t count = le(data, end + 10, 2), size = le(data, end + 12, 4), start = le(data, end + 16, 4);
    if (count == 0xFFFF || size == 0xFFFFFFFFu || start == 0xFFFFFFFFu) return bad("it uses zip64 sizes");
    if (start > data.size() || size > data.size() - start) return bad("its directory lies outside the file");
    auto out = std::make_shared<Package>();
    out->bytes = bytes;
    std::size_t at = start;
    for (std::uint32_t i = 0; i < count; ++i) {
        if (at + 46 > std::size_t(start) + size || le(data, at, 4) != 0x02014b50u)
            return bad("its directory is damaged");
        const std::uint32_t flags = le(data, at + 8, 2), method = le(data, at + 10, 2);
        const std::uint32_t packed = le(data, at + 20, 4), plain = le(data, at + 24, 4);
        const std::size_t nameLength = le(data, at + 28, 2), extra = le(data, at + 30, 2),
                          comment = le(data, at + 32, 2), local = le(data, at + 42, 4);
        if (at + 46 + nameLength > data.size()) return bad("its directory is damaged");
        if (nameLength > kMaxPathBytes)
            return bad("an entry name is longer than " + std::to_string(kMaxPathBytes) + " bytes");
        Package::Entry e;
        e.name.assign(reinterpret_cast<const char*>(data.data()) + at + 46, nameLength);
        at += 46 + nameLength + extra + comment;
        if (!is_valid_utf8(e.name)) return bad("an entry name is not valid UTF-8");  // it goes into messages and JSON
        if (e.name.ends_with('/')) continue;                                         // a folder
        if (flags & 1) return bad("the entry '" + e.name + "' is encrypted");
        if (method != 0 || packed != plain) return bad("the entry '" + e.name + "' is compressed");
        if (local > data.size() || data.size() - local < 30 || le(data, local, 4) != 0x04034b50u)
            return bad("the entry '" + e.name + "' is damaged");
        const std::size_t offset = local + 30 + le(data, local + 26, 2) + le(data, local + 28, 2);
        if (offset > data.size() || plain > data.size() - offset)
            return bad("the entry '" + e.name + "' lies outside the file");
        e.offset = offset;
        e.size = plain;
        out->byName.emplace(e.name, out->entries.size());
        out->entries.push_back(std::move(e));
    }
    if (out->entries.empty() || !usd_name(out->entries.front().name)) return bad("its first file is not a USD layer");
    return std::shared_ptr<const Package>(std::move(out));
}

Result<std::optional<Found>> Files::find(const Anchor& from, std::string_view asset) const {
    if (asset.size() > kMaxPathBytes)
        return Error{std::format("an asset path is longer than {} bytes and is not read.", kMaxPathBytes),
                     "Export the scene again with shorter paths."};
    std::string path(asset);
    std::replace(path.begin(), path.end(), '\\', '/');
    auto refuse = [&](const char* why) {
        return Error{std::format("the asset path '{}' {}: only files inside the folder of the source (or inside its "
                                 ".usdz) are read.",
                                 asset, why),
                     "Copy the file next to the source and name it with a relative path, or export a .usdz that holds "
                     "everything."};
    };
    if (path.empty()) return std::optional<Found>();
    if (path.find("://") != std::string::npos || path.starts_with("//")) return refuse("is a remote address");
    if (path.front() == '/' || (path.size() > 1 && path[1] == ':')) return refuse("is absolute");
    if (path.find(':') != std::string::npos) return refuse("names a scheme or a drive");
    if (path.ends_with(']') && path.find('[') != std::string::npos)
        return refuse("names a file inside a package from outside it, which is not read");
    const std::optional<std::string> joined = join_inside(from.folder, path);
    if (!joined || joined->empty()) return refuse("leads out of the folder");
    if (from.package) {
        if (!from.package->byName.contains(*joined)) return std::optional<Found>();
        return std::optional<Found>(Found{from.package, *joined});
    }
    if (root_.empty()) return std::optional<Found>();
    const std::filesystem::path full = root_ / fs::path_from_utf8(*joined);
    std::error_code ec;
    if (!std::filesystem::is_regular_file(full, ec)) return std::optional<Found>();
    // A link inside the folder may point anywhere.
    const std::filesystem::path real = std::filesystem::weakly_canonical(full, ec);
    if (ec) return std::optional<Found>();
    const std::filesystem::path base = std::filesystem::weakly_canonical(root_, ec);
    if (ec) return std::optional<Found>();
    const std::filesystem::path below = real.lexically_relative(base);
    if (below.empty() || *below.begin() == "..") return refuse("is a link that leads out of the folder");
    return std::optional<Found>(Found{nullptr, *joined});
}

Result<BytesPtr> Files::read(const Found& file) {
    const auto key = std::pair(file.package.get(), file.path);
    if (const auto it = bytes_.find(key); it != bytes_.end()) return it->second;
    BytesPtr out;
    if (file.package) {
        const Package::Entry& e = file.package->entries[file.package->byName.find(file.path)->second];
        if (auto r = budget_.take(e.size, file.path); !r.ok()) return r.error();
        const auto data = file.package->data(e);
        out = std::make_shared<const std::vector<std::uint8_t>>(data.begin(), data.end());
    } else {
        const std::filesystem::path full = root_ / fs::path_from_utf8(file.path);
        if (auto fits = assets_detail::check_file_size(full, budget_.limits); !fits.ok()) return fits.error();
        auto read = assets_detail::read_bytes(full);
        if (!read.ok()) return read.error();
        if (auto r = budget_.take(read->size(), file.path); !r.ok()) return r.error();
        out = std::make_shared<const std::vector<std::uint8_t>>(std::move(*read));
    }
    bytes_.emplace(key, out);
    return out;
}

Result<Loaded> Files::layer(const Found& file) {
    const auto key = std::pair(file.package.get(), file.path);
    if (const auto it = layers_.find(key); it != layers_.end()) return it->second;
    if (layers_.size() >= kMaxLayerFiles)
        return Error{std::format("{}: the source is made of more than {} layers.", file.path, kMaxLayerFiles),
                     "Flatten the scene before exporting it."};
    Anchor anchor{file.package, folder_of(file.path)};
    Result<Loaded> loaded = Error{};
    if (file.package) {
        // Layers of a package are parsed from its bytes, without a copy.
        const Package::Entry& e = file.package->entries[file.package->byName.find(file.path)->second];
        const auto data = file.package->data(e);
        std::unique_ptr<Layer> layer;
        if (is_usdc(data)) {
            auto r = read_usdc(data, file.path, budget_);
            if (!r.ok()) return r.error();
            layer = std::move(*r);
        } else if (is_usda(data)) {
            auto r = read_usda(std::string_view(reinterpret_cast<const char*>(data.data()), data.size()), file.path,
                               budget_);
            if (!r.ok()) return r.error();
            layer = std::move(*r);
        } else {
            return Error{file.path + ": not a USD layer inside the package.",
                         "A .usdz names .usda, .usdc and .usd layers; export it again."};
        }
        loaded = Loaded{std::move(layer), std::move(anchor), file.path};
    } else {
        auto bytes = read(file);
        if (!bytes.ok()) return bytes.error();
        loaded = open(*bytes, anchor, file.path, "file:" + file.path);
        bytes_.erase(key);  // the layer holds what it needs
    }
    if (!loaded.ok()) return loaded.error();
    layers_.emplace(key, *loaded);
    return *loaded;
}

Result<Loaded> Files::open(BytesPtr bytes, const Anchor& anchor, const std::string& name, const std::string& key) {
    if (const auto it = loaded_.find(key); it != loaded_.end()) return it->second;
    const std::span<const std::uint8_t> data(*bytes);
    Loaded out;
    if (is_zip(data)) {
        auto package = read_package(bytes, name);
        if (!package.ok()) return package.error();
        auto inner = layer(Found{*package, (*package)->entries.front().name});
        if (!inner.ok()) return inner.error();
        out = *inner;
    } else if (is_usdc(data)) {
        auto r = read_usdc(data, name, budget_);
        if (!r.ok()) return r.error();
        out = Loaded{std::move(*r), anchor, name};
    } else if (is_usda(data)) {
        auto r = read_usda(std::string_view(reinterpret_cast<const char*>(data.data()), data.size()), name, budget_);
        if (!r.ok()) return r.error();
        out = Loaded{std::move(*r), anchor, name};
    } else {
        return Error{name + ": not a USD file (neither '#usda 1.0' text, a PXR-USDC binary nor a .usdz package).",
                     "Export it as .usda, .usdc or .usdz."};
    }
    loaded_.emplace(key, out);
    return out;
}

}  // namespace fa::usd
