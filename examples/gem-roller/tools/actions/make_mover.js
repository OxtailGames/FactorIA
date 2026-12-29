// "Make a moving platform", in the menu of the Hierarchy, of the scene view and in the search: the selected platforms
// start moving 3 m each way. `when` is data the editor reads without running this file; a tag cannot be asked there, so
// `run` leaves alone what is not a platform. One run is one step of Undo.

/** @type {import("factoria:window").Action} */
export default {
  title: { en: "Make a moving platform", es: "Convertir en plataforma móvil" },
  where: ["hierarchy", "scene", "search"],
  when: { all: ["MeshRenderer", "RigidBody3D", "Collider3D"], playing: false },
  capabilities: ["read", "state"],
  run(ctx) {
    let made = 0;
    for (const id of ctx.selection.ids) {
      const tags = ctx.call("scene.get_entity", { id }).tags;
      if (!tags.includes("platform")) continue;
      ctx.call("scene.set_component", { id, component: "Script", fields: { path: "scripts/mover.js", props: { amplitude: [3, 0, 0], speed: 0.8 } } });
      // A platform that moves is kinematic: it pushes and carries the ball and nothing pushes it.
      ctx.call("scene.set_component", { id, component: "RigidBody3D", fields: { type: "kinematic" } });
      ctx.call("scene.set_component", { id, component: "EntityInfo", fields: { tags: tags.map((t) => (t === "platform" ? "mover" : t)) } });
      made++;
    }
    if (!made) throw new Error('Select a platform: an entity with the tag "platform".');
  },
};
