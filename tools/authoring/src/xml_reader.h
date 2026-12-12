// A small XML reader for the map importers (Tiled .tmx/.tsx/.tx): elements, attributes, text, the five entities and numeric
// character references, CDATA, comments, processing instructions and a skipped DOCTYPE (no entity is ever defined by the file,
// so nothing expands). It builds a tree of at most `maxNodes` elements nested at most `maxDepth` deep; every error names the
// file, the line and the column. It reads no other file and allocates in proportion to the text it was given.
#pragma once

#include <cstddef>
#include <memory>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/types.h"

namespace fa::maps {

struct XmlLimits {
    std::size_t maxBytes = std::size_t(512) << 20;  // text longer than this is refused before it is read
    int maxDepth = 64;                              // open elements inside each other
    std::size_t maxNodes = 4000000;                 // elements in the document
    std::size_t maxAttributes = 1024;               // attributes of one element
};

struct XmlNode {
    std::string name;
    std::vector<std::pair<std::string, std::string>> attrs;  // in document order, entities decoded
    std::vector<std::unique_ptr<XmlNode>> children;          // child elements in document order
    std::string text;                                        // the text directly inside, all pieces joined
    int line = 0;                                            // 1-based position of the start tag
    int column = 0;

    // The value of attribute `key`, or nullptr.
    const std::string* attr(std::string_view key) const {
        for (const auto& a : attrs)
            if (a.first == key) return &a.second;
        return nullptr;
    }
};

// Parses a whole document. `file` names it in errors. The root element is returned.
Result<std::unique_ptr<XmlNode>> parse_xml(std::string_view text, std::string_view file, const XmlLimits& limits = {});

}  // namespace fa::maps
