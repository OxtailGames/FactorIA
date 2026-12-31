// A whole file mapped read-only, one mapping per path however many hold it. For large files that are read and never
// written (the system fonts): its pages come in as they are touched, and are the system's to drop and bring back.
#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <memory>

namespace fa {

class MappedFile {
public:
    // The mapping of `file`: the one another holder of the same path has, else a new one. Null when there is none to
    // be had (no such file, empty, over `maxBytes`, a platform or process that maps nothing: web, 32 bits, or the
    // system refused): read the file instead. Any thread.
    // The file must not be cut short while it is mapped (reading past its end faults), and on Windows it cannot be
    // replaced or deleted meanwhile: map only files nobody writes.
    static std::shared_ptr<const MappedFile> open(const std::filesystem::path& file, std::uint64_t maxBytes);

    ~MappedFile();
    MappedFile(const MappedFile&) = delete;
    MappedFile& operator=(const MappedFile&) = delete;

    const std::uint8_t* data() const { return data_; }
    std::size_t size() const { return size_; }

private:
    MappedFile(const std::uint8_t* data, std::size_t size, std::intptr_t mapping)
        : data_(data), size_(size), mapping_(mapping) {}

    const std::uint8_t* data_;
    std::size_t size_;
    std::intptr_t mapping_;  // the Windows mapping object (0 elsewhere)
};

}  // namespace fa
