#include "fa/scene/level_brush.h"

namespace fa {

namespace {
Error not_built(const char* what) {
    return Error{
        std::string(what) + ": not built yet (M113.1a)",
        "The brush kernel (the meshes of the brush kinds, the fold of add and subtract brushes and the world UVs) is "
        "package M113.1a; level_brush.h declares it."};
}
}  // namespace

LevelSlotOfFace level_slot_function(const LevelDoc& doc, const LevelBrush& brush) {
    // Copies what it needs: the function outlives neither the document nor the brush in a caller that edits them.
    std::vector<std::string> names;
    names.reserve(doc.materials.size());
    for (const LevelMaterial& m : doc.materials) names.push_back(m.name);
    return [names = std::move(names), brush](std::string_view faceKey) -> std::uint32_t {
        const std::string slot = level_face_material(brush, faceKey);
        for (std::size_t i = 0; i < names.size(); ++i)
            if (names[i] == slot) return std::uint32_t(i);
        for (std::size_t i = 0; i < names.size(); ++i)
            if (names[i] == "default") return std::uint32_t(i);
        return 0;
    };
}

Result<ModelMesh> brush_mesh(const LevelBrush&, const LevelSlotOfFace&) { return not_built("brush_mesh"); }

Result<ModelMesh> brush_mesh(const LevelDoc&, std::size_t brushIndex) {
    return not_built(("/brushes/" + std::to_string(brushIndex) + ": brush_mesh").c_str());
}

Result<ModelMesh> level_fold(const std::vector<LevelFoldItem>&) { return not_built("level_fold"); }

Result<void> level_world_uv(ModelMesh&, const std::vector<LevelMaterial>&) { return not_built("level_world_uv"); }

}  // namespace fa
