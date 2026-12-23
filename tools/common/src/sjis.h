// The text of MikuMikuDance files as UTF-8: .pmd and .vmd hold Windows code page 932 (Shift-JIS), .pmx holds UTF-16LE or
// UTF-8. Every decoder replaces what is not text with U+FFFD and counts it in `replaced`; none fails. Tooling only.
#pragma once

#include <cstddef>
#include <string>
#include <string_view>

namespace fa::mmd {

// Code page 932, up to the first NUL byte.
std::string decode_cp932(std::string_view bytes, std::size_t& replaced);
// UTF-16 little endian (the whole view; an odd last byte and a lone surrogate are replaced).
std::string decode_utf16le(std::string_view bytes, std::size_t& replaced);
// The same bytes with every sequence that is not UTF-8 replaced.
std::string clean_utf8(std::string_view bytes, std::size_t& replaced);
// How many bytes the text takes in code page 932 (ASCII and half width katakana 1, anything else 2): what a fixed
// field of a .vmd holds of a longer name.
std::size_t cp932_length(std::string_view utf8);

}  // namespace fa::mmd
