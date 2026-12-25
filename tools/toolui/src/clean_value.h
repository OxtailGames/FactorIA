// A value from outside as the toolkit keeps it (private to the toolkit).
#pragma once

#include <cmath>
#include <string>

#include "fa/core/json.h"
#include "fa/core/strings.h"

namespace fa::toolui {

// A value that can always be written as JSON: valid UTF-8, finite numbers, at most four levels.
inline Json clean_value(const Json& value, int depth = 0) {
    if (value.is_string()) return valid_utf8(value.get<std::string>());
    if (value.is_number_float()) return std::isfinite(value.get<double>()) ? value : Json(nullptr);
    if (value.is_binary()) return nullptr;
    if (!value.is_structured()) return value;
    if (depth >= 4) return nullptr;
    Json out = value.is_array() ? Json::array() : Json::object();
    for (const auto& item : value.items()) {
        if (value.is_array())
            out.push_back(clean_value(item.value(), depth + 1));
        else
            out[valid_utf8(item.key())] = clean_value(item.value(), depth + 1);
    }
    return out;
}

}  // namespace fa::toolui
