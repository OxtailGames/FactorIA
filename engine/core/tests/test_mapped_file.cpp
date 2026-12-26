// fa::MappedFile (fa/core/mapped_file.h): one read-only mapping per file, or none.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/mapped_file.h"

namespace stdfs = std::filesystem;

TEST_CASE("mapped file: a whole file read only, shared by everyone who holds its path") {
    const stdfs::path dir = fa::fs::make_temp_dir("mapped").value();
    const stdfs::path file = dir / stdfs::path(u8"fuente-ñ.bin");
    const std::string text(100000, 'x');
    {
        std::ofstream(file, std::ios::binary) << text;
    }

    auto first = fa::MappedFile::open(file, text.size());
    if (first) {  // else this platform maps nothing and the caller reads
        REQUIRE(first->size() == text.size());
        CHECK(std::equal(text.begin(), text.end(), first->data()));
        CHECK(fa::MappedFile::open(file, text.size()) == first);  // the same mapping, not another
        CHECK(first.use_count() == 1);                            // and nothing else keeps it alive
    } else {
        CHECK(sizeof(void*) < 8);
    }
    first.reset();  // unmapped: the file can go (Windows keeps a mapped file)
    CHECK((fa::MappedFile::open(file, text.size()) != nullptr) == (sizeof(void*) >= 8));

    CHECK(fa::MappedFile::open(file, text.size() - 1) == nullptr);  // larger than the caller takes
    CHECK(fa::MappedFile::open(dir / "missing", 100) == nullptr);
    CHECK(fa::MappedFile::open(dir, 100) == nullptr);
    {
        std::ofstream(dir / "empty", std::ios::binary);
    }
    CHECK(fa::MappedFile::open(dir / "empty", 100) == nullptr);

    std::error_code ec;
    stdfs::remove_all(dir, ec);
    CHECK_FALSE(stdfs::exists(file, ec));
}
