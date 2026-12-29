// What a gem is made of. Two places make gems: the scatter (scripts/scatter_gems.js, when the game starts) and the
// editor's brush (tools/scene/gem_brush.js). Both import this, so a painted gem and a scattered one are the same thing.
// No "factoria" import: the editor's brush runs outside the game.

/** The components of a gem whose centre is at `position` ([x, y, z], world). */
export function gemComponents(position) {
  return {
    Transform: { position, scale: [0.8, 0.8, 0.8] },
    MeshRenderer: {
      mesh: "assets/models/gem.glb",
      emissive: [0.05, 0.3, 0.4, 1],
      castShadows: true,
      material: "materials/gem.material.json",
    },
    RigidBody3D: { type: "static" },
    Collider3D: { shape: "sphere", radius: 0.7, isTrigger: true },
    Light: { type: "point", color: [0.4, 0.9, 1, 1], intensity: 1.5, range: 5 },
    Script: { path: "scripts/gem.js" },
  };
}
