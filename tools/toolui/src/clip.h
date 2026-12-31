// Texts cut down for a message (private to the toolkit).
#pragma once

#include <cstddef>
#include <string>
#include <utility>

#include "fa/core/strings.h"

namespace fa::toolui {

// Valid UTF-8 of at most `bytes` bytes, cut between characters.
inline std::string clipped(std::string text, std::size_t bytes) {
    text = valid_utf8(std::move(text));
    if (text.size() <= bytes) return text;
    std::size_t cut = bytes;
    while (cut > 0 && (static_cast<unsigned char>(text[cut]) & 0xC0) == 0x80) --cut;
    text.resize(cut);
    return text;
}

}  // namespace fa::toolui
