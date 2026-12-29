#pragma once

// The Inspector's host for a section that draws fields of its own with the Inspector's drawers (the Scene settings, the
// post-processing stack): everything is answered as the Inspector answers it, but where an edit goes and, when asked,
// what a control is called.

#include <functional>
#include <string>
#include <string_view>
#include <utility>

#include "inspector_drawers.h"

namespace fa::editor {

class EditHost final : public InspectorHost {
public:
    using Edit = std::function<void(const std::string& field, const InspectorChange& change)>;
    using Rename = std::function<std::string(const std::string& name)>;

    EditHost(InspectorHost& base, Edit edit, Rename rename = {})
        : base_(base), edit_(std::move(edit)), rename_(std::move(rename)) {}

    toolui::ColorAt dropper() override { return base_.dropper(); }
    std::span<const toolui::DropOption> asset_options(const std::string& type, bool looked,
                                                      std::uint64_t& revision) override {
        return base_.asset_options(type, looked, revision);
    }
    std::span<const toolui::DropOption> entities(std::uint64_t& revision) override { return base_.entities(revision); }
    std::string entity_label(const std::string& id) override { return base_.entity_label(id); }
    void show_entity(const std::string& id) override { base_.show_entity(id); }
    void show_asset(const std::string& path) override { base_.show_asset(path); }
    std::string asset_note(const std::string& type, const std::string& path) override {
        return base_.asset_note(type, path);
    }
    Json full_value(const std::string& component, const std::string& field) override {
        return base_.full_value(component, field);
    }
    FieldRange range(const std::string& component, const std::string& field, std::size_t from,
                     std::size_t count) override {
        return base_.range(component, field, from, count);
    }
    Result<Json> material_info(const std::string& path) override { return base_.material_info(path); }
    void edit(const std::string&, const std::string& field, const InspectorChange& change) override {
        edit_(field, change);
    }
    void named(const std::string& name, std::string_view node, bool enabled) override {
        base_.named(rename_ ? rename_(name) : name, node, enabled);
    }

private:
    InspectorHost& base_;
    Edit edit_;
    Rename rename_;
};

}  // namespace fa::editor
