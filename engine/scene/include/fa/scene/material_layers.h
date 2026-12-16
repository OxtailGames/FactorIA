// The material layers of a glTF material (M73.6): clear coat, sheen, anisotropy, the dielectric specular, transmission and volume.
// Read from the KHR_materials_clearcoat, _sheen, _anisotropy, _specular, _ior, _transmission and _volume extensions by read_material_layers (gltf_file.h), which the
// two glTF readers of the engine call (the model loader of the renderer and the editable-mesh importer, gltf_mesh.cpp).
#pragma once

#include <array>

namespace fa {

// The factors of the extensions. The defaults are "no layer": a material that has none of the extensions is drawn as before.
// What the renderer does with them: docs/design/ARCHITECTURE_RENDERING_LIGHTING.md, "The material layers".
struct MaterialLayers {
    float clearcoat = 0.0f;                             // 0..1 strength of the clear coat (clearcoatFactor)
    float clearcoatRoughness = 0.0f;                    // 0..1 (clearcoatRoughnessFactor)
    std::array<float, 3> sheenColor{0.0f, 0.0f, 0.0f};  // linear colour of the sheen (sheenColorFactor); black = none
    float sheenRoughness = 0.0f;                        // 0..1 (sheenRoughnessFactor)
    float anisotropy = 0.0f;          // -1..1 stretch of the highlight (anisotropyStrength; glTF allows 0..1)
    float anisotropyRotation = 0.0f;  // radians (anisotropyRotation)
    float specular = 1.0f;            // 0..1 (specularFactor)
    std::array<float, 3> specularColor{1.0f, 1.0f, 1.0f};     // 0..16 (specularColorFactor)
    float ior = 1.5f;                                         // 1..3 (ior)
    float transmission = 0.0f;                                // 0..1 (transmissionFactor); 0 = opaque
    float thickness = 0.0f;                                   // metres, 0..1000 (thicknessFactor); 0 = a thin surface
    std::array<float, 3> attenuationColor{1.0f, 1.0f, 1.0f};  // 0..1 (attenuationColor)
    float attenuationDistance = 0.0f;  // metres, 0..100000 (attenuationDistance); 0 = no tint (glTF: infinity)

    // The hair shading of the standard material (M82): two shifted highlights along the strand tangent and a soft wrap of the diffuse light.
    // Not a glTF extension: the factors travel in the material's extras ({"factoriaHair": {...}}), which read_material_layers reads and mesh_to_glb writes.
    float hair =
        0.0f;  // 0..1 how much the hair model replaces the surface's GGX specular; 0 = off (every other hair field is ignored)
    float hairShift =
        -0.1f;  // -1..1 where the primary highlight sits along the strand: negative toward the root, positive toward the tip
    float hairSecondaryShift = 0.2f;                            // -1..1 the same for the coloured secondary highlight
    std::array<float, 3> hairSecondaryColor{1.0f, 1.0f, 1.0f};  // 0..4 linear colour of the secondary highlight
    float hairWrap = 0.3f;  // 0..1 how far the diffuse light wraps past the terminator
    bool hairFlowMap =
        false;  // the strand direction is the RG of the normal map (0.5, 0.5 = along the tangent) instead of the mesh tangent

    // The light a leaf lets through (M111.2): the sun and the local lights behind a two-sided leaf light its far side. Not a glTF extension: the
    // factors travel in the material's extras ({"factoriaLeaf": {...}}), so a baked tree carries them in its .glb.
    float leafTransmission =
        0.0f;  // 0..1 share of the light behind the leaf that shows on the side the camera sees; 0 = off (the rest is ignored)
    std::array<float, 3> leafTransmissionColor{
        1.0f, 1.0f, 1.0f};  // 0..4 linear tint of the transmitted light, times the albedo; white = the albedo alone
    float leafBacklightFalloff =
        2.0f;  // 0..16 exponent of the cosine between the view ray and the light: how fast the glow dies off the light's axis

    bool operator==(const MaterialLayers&) const = default;
    // True when the material uses any layer or a specular / ior that is not the engine's own. The other hair fields mean nothing while
    // `hair` is 0 (the hair model is off), so they do not count then.
    bool any() const {
        const MaterialLayers none;
        MaterialLayers l = *this;
        if (!(l.hair > 0.0f)) {
            l.hair = none.hair;
            l.hairShift = none.hairShift;
            l.hairSecondaryShift = none.hairSecondaryShift;
            l.hairSecondaryColor = none.hairSecondaryColor;
            l.hairWrap = none.hairWrap;
            l.hairFlowMap = none.hairFlowMap;
        }
        if (!(l.leafTransmission > 0.0f)) {
            l.leafTransmissionColor = none.leafTransmissionColor;
            l.leafBacklightFalloff = none.leafBacklightFalloff;
        }
        return !(l == none);
    }
};

}  // namespace fa
