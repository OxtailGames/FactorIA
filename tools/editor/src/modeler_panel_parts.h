// The parts of the evaluated model as the list widget of the Model panel reads them.
#pragma once

#include <cstddef>
#include <cstdint>
#include <map>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/toolui/widgets/lists.h"
#include "modeler_panel.h"

namespace fa::editor {

struct ModelPanel::Parts final : toolui::ListModel {
    std::vector<std::string> keys, texts, tips;  // row 0: none
    std::map<std::string, std::size_t, std::less<>> rows;
    std::string path;
    std::uint64_t build = 0, made = 0;

    std::size_t count() const override { return keys.size(); }
    std::string key(std::size_t row) const override { return keys[row]; }
    std::optional<std::size_t> index_of(std::string_view key) const override {
        const auto it = rows.find(key);
        if (it == rows.end()) return std::nullopt;
        return it->second;
    }
    std::string text(std::size_t row) const override { return texts[row]; }
    std::string tip(std::size_t row) const override { return tips[row]; }
    std::uint64_t revision() const override { return made; }
};

}  // namespace fa::editor
