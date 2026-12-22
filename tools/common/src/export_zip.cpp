#include "export_zip.h"

#include <algorithm>
#include <cstdlib>

#include "fa/core/compress.h"

// miniz, as vendored by the Basis Universal encoder this library already links: deflate compression and CRC-32 for the zip.
#define MINIZ_HEADER_FILE_ONLY
#define MINIZ_NO_ZLIB_COMPATIBLE_NAMES
#include <encoder/basisu_miniz.h>

namespace fa::export_detail {

namespace {

void put16(std::string& o, std::uint32_t v) {
    o += static_cast<char>(v & 0xFF);
    o += static_cast<char>((v >> 8) & 0xFF);
}

void put32(std::string& o, std::uint32_t v) {
    put16(o, v & 0xFFFF);
    put16(o, v >> 16);
}

void put64(std::string& o, std::uint64_t v) {
    put32(o, static_cast<std::uint32_t>(v & 0xFFFFFFFFull));
    put32(o, static_cast<std::uint32_t>(v >> 32));
}

constexpr std::uint32_t kDosDate =
    (0 << 9) | (1 << 5) | 1;  // 1980-01-01: the same bytes for the same game, whenever it is zipped
constexpr std::uint32_t kUtf8Names = 0x0800;
constexpr std::uint64_t kClassicLimit = 0xFFFFFFFFull;  // sizes and offsets of a zip without ZIP64

}  // namespace

std::uint32_t zip_crc32(std::string_view data) {
    return static_cast<std::uint32_t>(buminiz::mz_crc32(
        buminiz::mz_crc32(0, nullptr, 0), reinterpret_cast<const unsigned char*>(data.data()), data.size()));
}

ZipWriter::ZipWriter(const stdfs::path& file, ZipStyle style, std::uint32_t align)
    : file_(file), style_(style), align_(align) {
    std::error_code ec;
    stdfs::remove(os_path(file_), ec);
    out_.open(os_path(file_), std::ios::binary | std::ios::trunc);
    failed_ = !out_;
}

ZipWriter::~ZipWriter() {
    if (!finished_) {
        out_.close();
        std::error_code ec;
        stdfs::remove(os_path(file_), ec);
    }
}

Result<void> ZipWriter::add(const std::string& name, std::string_view data, bool deflate) {
    if (failed_) return err("export: cannot write " + generic(file_));
    if (entries_.size() >= 0xFFFF || name.size() > 0xFFFF)
        return err("export: the zip would have more than 65535 entries, more than a zip made here can hold",
                   "Ship fewer files: pack them (export --release writes one game.pak).");
    // The extra field is at least 4 bytes (its id and size) and at most 65535.
    std::uint64_t pad = 0;
    if (align_ > 0 && align_ < 0x8000) {
        pad = (align_ - (written_ + 30 + name.size()) % align_) % align_;
        while (pad > 0 && pad < 4) pad += align_;
    }
    if (data.size() >= kClassicLimit || written_ + data.size() + 30 + name.size() + pad >= kClassicLimit)
        return err("export: " + name + " would take the zip over 4 GB, more than a zip made here can hold",
                   "Make the game smaller (docs/ASSETS.md, \"Import settings\").");
    const std::uint32_t flags = style_ == ZipStyle::opc ? 0 : kUtf8Names;
    ZipEntry e;
    e.name = name;
    e.size = static_cast<std::uint32_t>(data.size());
    e.crc = zip_crc32(data);
    std::string_view body = data;
    std::string deflated;
    if (deflate && !data.empty()) {
        std::size_t n = 0;
        void* heap =
            buminiz::tdefl_compress_mem_to_heap(data.data(), data.size(), &n, 1024);  // raw deflate, 1024 probes
        if (heap) {
            if (n < data.size()) deflated.assign(static_cast<const char*>(heap), n);
            std::free(heap);
        }
    }
    if (!deflated.empty()) {
        e.method = 8;
        body = deflated;
    }
    e.compressedSize = static_cast<std::uint32_t>(body.size());
    e.offset = static_cast<std::uint32_t>(written_);
    e.headerSize = static_cast<std::uint32_t>(30 + name.size() + pad);
    std::string header;
    put32(header, 0x04034b50);
    put16(header, 20);
    put16(header, flags);
    put16(header, e.method);
    put16(header, 0);
    put16(header, kDosDate);
    put32(header, e.crc);
    put32(header, e.compressedSize);
    put32(header, e.size);
    put16(header, static_cast<std::uint32_t>(name.size()));
    put16(header, static_cast<std::uint32_t>(pad));
    header += name;
    if (pad > 0) {
        put16(header, 0x1986);  // an extra field id nothing reads
        put16(header, static_cast<std::uint32_t>(pad - 4));
        header.append(static_cast<std::size_t>(pad - 4), '\0');
    }
    out_.write(header.data(), static_cast<std::streamsize>(header.size()));
    out_.write(body.data(), static_cast<std::streamsize>(body.size()));
    if (!out_) {
        failed_ = true;
        return err("export: cannot write " + generic(file_) + " (disk full?)");
    }
    written_ += header.size() + body.size();

    put32(central_, 0x02014b50);
    put16(central_, style_ == ZipStyle::opc ? 45 : 20);  // made by
    put16(central_, 20);                                 // needed to extract
    put16(central_, flags);
    put16(central_, e.method);
    put16(central_, 0);
    put16(central_, kDosDate);
    put32(central_, e.crc);
    put32(central_, e.compressedSize);
    put32(central_, e.size);
    put16(central_, static_cast<std::uint32_t>(name.size()));
    put16(central_, 0);  // extra
    put16(central_, 0);  // comment
    put16(central_, 0);  // disk
    put16(central_, 0);  // internal attributes
    put32(central_, 0);  // external attributes
    put32(central_, e.offset);
    central_ += name;
    entries_.push_back(std::move(e));
    return {};
}

Result<void> ZipWriter::finish() {
    if (failed_) return err("export: cannot write " + generic(file_));
    if (written_ + central_.size() + 22 + 76 >= kClassicLimit)
        return err("export: the zip would be over 4 GB, more than a zip made here can hold",
                   "Make the game smaller (docs/ASSETS.md, \"Import settings\").");
    std::string tail = central_;
    const bool zip64 = style_ == ZipStyle::opc;
    if (zip64) {
        const std::uint64_t record = written_ + central_.size();
        put32(tail, 0x06064b50);  // ZIP64 end of central directory record
        put64(tail, 56 - 12);     // its size after this field
        put16(tail, 45);
        put16(tail, 45);
        put32(tail, 0);
        put32(tail, 0);
        put64(tail, entries_.size());
        put64(tail, entries_.size());
        put64(tail, central_.size());
        put64(tail, written_);
        put32(tail, 0x07064b50);  // ZIP64 end of central directory locator
        put32(tail, 0);
        put64(tail, record);
        put32(tail, 1);
    }
    put32(tail, 0x06054b50);
    put16(tail, 0);
    put16(tail, 0);
    put16(tail, zip64 ? 0xFFFF : static_cast<std::uint32_t>(entries_.size()));
    put16(tail, zip64 ? 0xFFFF : static_cast<std::uint32_t>(entries_.size()));
    put32(tail, zip64 ? 0xFFFFFFFF : static_cast<std::uint32_t>(central_.size()));
    put32(tail, zip64 ? 0xFFFFFFFF : static_cast<std::uint32_t>(written_));
    put16(tail, 0);
    out_.write(tail.data(), static_cast<std::streamsize>(tail.size()));
    out_.close();
    if (!out_) {
        failed_ = true;
        return err("export: cannot write " + generic(file_) + " (disk full?)");
    }
    finished_ = true;
    return {};
}

namespace {

std::uint32_t get16(const std::string& s, std::size_t at) {
    return static_cast<std::uint8_t>(s[at]) | (static_cast<std::uint32_t>(static_cast<std::uint8_t>(s[at + 1])) << 8);
}

std::uint32_t get32(const std::string& s, std::size_t at) { return get16(s, at) | (get16(s, at + 2) << 16); }

std::uint64_t get64(const std::string& s, std::size_t at) {
    return get32(s, at) | (static_cast<std::uint64_t>(get32(s, at + 4)) << 32);
}

struct CentralEntry {
    std::string name;
    std::uint32_t method = 0, crc = 0, compressedSize = 0, size = 0, offset = 0;
    std::uint32_t flags = 0, madeBy = 0, externalAttributes = 0;
};

// The central directory of `file` (read from its end).
Result<std::vector<CentralEntry>> read_central_directory(const stdfs::path& file) {
    std::ifstream in(os_path(file), std::ios::binary);
    if (!in) return err("cannot open the zip " + generic(file));
    in.seekg(0, std::ios::end);
    const std::uint64_t total = static_cast<std::uint64_t>(in.tellg());
    const std::uint64_t tailSize = std::min<std::uint64_t>(total, 22 + 0xFFFF);
    std::string tail(tailSize, '\0');
    in.seekg(static_cast<std::streamoff>(total - tailSize));
    in.read(tail.data(), static_cast<std::streamsize>(tailSize));
    std::size_t eocd = std::string::npos;
    for (std::size_t i = tail.size() >= 22 ? tail.size() - 22 + 1 : 0; i-- > 0;)
        if (get32(tail, i) == 0x06054b50) {
            eocd = i;
            break;
        }
    if (eocd == std::string::npos) return err(generic(file) + " is not a zip (no end of central directory record)");
    std::uint64_t count = get16(tail, eocd + 10), size = get32(tail, eocd + 12), offset = get32(tail, eocd + 16);
    if (count == 0xFFFF || size == 0xFFFFFFFF || offset == 0xFFFFFFFF) {
        // ZIP64: the locator just before the end record points at the ZIP64 end record, which holds the real numbers.
        if (eocd < 20 || get32(tail, eocd - 20) != 0x07064b50)
            return err(generic(file) + ": the ZIP64 end of central directory locator is missing");
        const std::uint64_t record = get64(tail, eocd - 20 + 8);
        std::string z(56, '\0');
        in.seekg(static_cast<std::streamoff>(record));
        in.read(z.data(), 56);
        if (!in || get32(z, 0) != 0x06064b50)
            return err(generic(file) + ": the ZIP64 end of central directory record is damaged");
        count = get64(z, 32);
        size = get64(z, 40);
        offset = get64(z, 48);
    }
    if (size > total || offset > total - size)
        return err(generic(file) + ": the central directory lies outside the file");
    std::string central(static_cast<std::size_t>(size), '\0');
    in.seekg(static_cast<std::streamoff>(offset));
    in.read(central.data(), static_cast<std::streamsize>(size));
    std::vector<CentralEntry> out;
    std::size_t at = 0;
    for (std::uint64_t i = 0; i < count; ++i) {
        if (at + 46 > central.size() || get32(central, at) != 0x02014b50)
            return err(generic(file) + ": the central directory is damaged");
        CentralEntry e;
        e.madeBy = get16(central, at + 4);
        e.flags = get16(central, at + 8);
        e.method = get16(central, at + 10);
        e.crc = get32(central, at + 16);
        e.compressedSize = get32(central, at + 20);
        e.size = get32(central, at + 24);
        const std::size_t n = get16(central, at + 28), extra = get16(central, at + 30),
                          comment = get16(central, at + 32);
        e.externalAttributes = get32(central, at + 38);
        e.offset = get32(central, at + 42);
        if (at + 46 + n > central.size()) return err(generic(file) + ": the central directory is damaged");
        e.name = central.substr(at + 46, n);
        out.push_back(std::move(e));
        at += 46 + n + extra + comment;
    }
    return out;
}

}  // namespace

Result<std::vector<std::string>> zip_entry_names(const stdfs::path& file) {
    auto entries = read_central_directory(file);
    if (!entries.ok()) return entries.error();
    std::vector<std::string> names;
    for (const CentralEntry& e : *entries) names.push_back(e.name);
    return names;
}

namespace {

// The bytes of one entry of the open zip `in` (`file` names it in errors); `maxSize` != 0 refuses a bigger entry before it is read
// or inflated.
Result<std::string> read_entry(std::ifstream& in, const stdfs::path& file, const CentralEntry& e,
                               std::uint64_t maxSize) {
    const std::string& name = e.name;
    if (maxSize != 0 && e.size > maxSize)
        return err(generic(file) + ": the entry " + name + " is " + std::to_string(e.size) + " bytes, more than the " +
                   std::to_string(maxSize) + " this reads");
    std::string header(30, '\0');
    in.clear();
    in.seekg(e.offset);
    in.read(header.data(), 30);
    if (!in || get32(header, 0) != 0x04034b50)
        return err(generic(file) + ": the entry " + name + " has a damaged header");
    const std::uint64_t dataStart = e.offset + 30 + get16(header, 26) + get16(header, 28);
    in.seekg(0, std::ios::end);
    const std::uint64_t fileSize = in.good() ? static_cast<std::uint64_t>(in.tellg()) : 0;
    // The size comes from the zip itself: it must fit in the file before a buffer of that size is made (a damaged or forged zip
    // that asks for 4 GB gets an Error, never std::bad_alloc).
    if (dataStart > fileSize || e.compressedSize > fileSize - dataStart)
        return err(generic(file) + ": the entry " + name + " is cut short");
    if (maxSize != 0 && e.method == 0 && e.compressedSize > maxSize)
        return err(generic(file) + ": the entry " + name + " is " + std::to_string(e.compressedSize) +
                   " bytes, more than the " + std::to_string(maxSize) + " this reads");
    in.clear();
    in.seekg(static_cast<std::streamoff>(dataStart));
    std::string packed(static_cast<std::size_t>(e.compressedSize), '\0');
    in.read(packed.data(), static_cast<std::streamsize>(e.compressedSize));
    if (!in) return err(generic(file) + ": the entry " + name + " is cut short");
    std::string data;
    if (e.method == 0) {
        data = std::move(packed);
    } else if (e.method == 8) {
        // Never more than the size the directory declares. The engine's inflater, not miniz's: tinfl reads and writes
        // past its buffers on a damaged stream (a reserved length symbol where the output is full).
        auto inflated = deflate_decompress(packed, e.size);
        if (!inflated)
            return err(generic(file) + ": the entry " + name +
                       " does not inflate to its declared size: " + inflated.error().message);
        data = std::move(*inflated);
    } else {
        return err(generic(file) + ": the entry " + name + " uses compression method " + std::to_string(e.method) +
                   ", which is not read here");
    }
    if (data.size() != e.size || zip_crc32(data) != e.crc)
        return err(generic(file) + ": the entry " + name + " does not match its CRC-32");
    return data;
}

ZipEntryInfo info_of(const CentralEntry& e) {
    ZipEntryInfo i;
    i.name = e.name;
    i.size = e.size;
    i.compressedSize = e.compressedSize;
    i.directory = !e.name.empty() && e.name.back() == '/';
    i.encrypted = (e.flags & 1) != 0;
    const bool fromUnix =
        (e.madeBy >> 8) == 3;  // "made by" host 3: the high half of the external attributes is the st_mode
    const std::uint32_t mode = e.externalAttributes >> 16;
    i.symlink = fromUnix && (mode & 0170000) == 0120000;
    i.special = fromUnix && mode != 0 && (mode & 0170000) != 0100000 && (mode & 0170000) != 0040000 && !i.symlink;
    return i;
}

}  // namespace

Result<std::string> zip_read_entry(const stdfs::path& file, const std::string& name, std::uint64_t maxSize) {
    auto entries = read_central_directory(file);
    if (!entries.ok()) return entries.error();
    for (const CentralEntry& e : *entries) {
        if (e.name != name) continue;
        std::ifstream in(os_path(file), std::ios::binary);
        return read_entry(in, file, e, maxSize);
    }
    return err(generic(file) + " has no entry " + name);
}

Result<std::vector<ZipEntryInfo>> zip_entries(const stdfs::path& file) {
    auto entries = read_central_directory(file);
    if (!entries.ok()) return entries.error();
    std::vector<ZipEntryInfo> out;
    out.reserve(entries->size());
    for (const CentralEntry& e : *entries) out.push_back(info_of(e));
    return out;
}

Result<void> zip_each_entry(const stdfs::path& file, std::uint64_t maxEntrySize,
                            const std::function<Result<void>(const ZipEntryInfo&, std::string&&)>& visit) {
    auto entries = read_central_directory(file);
    if (!entries.ok()) return entries.error();
    std::ifstream in(os_path(file), std::ios::binary);
    if (!in) return err("cannot open the zip " + generic(file));
    for (const CentralEntry& e : *entries) {
        const ZipEntryInfo info = info_of(e);
        std::string data;
        if (!info.directory) {
            auto r = read_entry(in, file, e, maxEntrySize);
            if (!r.ok()) return r.error();
            data = std::move(*r);
        }
        if (auto v = visit(info, std::move(data)); !v.ok()) return v.error();
    }
    return {};
}

}  // namespace fa::export_detail
