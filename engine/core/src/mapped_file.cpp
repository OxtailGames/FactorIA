// fa::MappedFile (fa/core/mapped_file.h), on the file layer of the pack reader (pack_file.h).
#include "fa/core/mapped_file.h"

#include <map>
#include <mutex>
#include <system_error>

#include "pack_file.h"

namespace fa {

std::shared_ptr<const MappedFile> MappedFile::open(const std::filesystem::path& file, std::uint64_t maxBytes) {
    static std::mutex lock;
    static std::map<std::filesystem::path, std::weak_ptr<const MappedFile>> shared;
    const std::lock_guard<std::mutex> guard(lock);
    std::weak_ptr<const MappedFile>& slot = shared[file];
    if (auto held = slot.lock()) return held;
    std::error_code ec;
    if (!std::filesystem::is_regular_file(file, ec)) return nullptr;
    const std::uint64_t size = std::filesystem::file_size(file, ec);
    if (ec || size == 0 || size > maxBytes) return nullptr;
    const std::intptr_t native = detail::pack_open(file);
    if (native < 0) return nullptr;
    const std::uint8_t* data = nullptr;
    std::intptr_t mapping = 0;
    const bool mapped = detail::pack_map(native, 0, size, data, mapping);
    detail::pack_close(native);  // the mapping holds the file by itself
    if (!mapped) return nullptr;
    std::shared_ptr<const MappedFile> made(new MappedFile(data, static_cast<std::size_t>(size), mapping));
    slot = made;
    return made;
}

MappedFile::~MappedFile() { detail::pack_unmap(data_, size_, mapping_); }

}  // namespace fa
