// "Paint gems": a brush of the scene view. Drag over a platform and a gem appears every two metres, one metre up.
// A painted gem is also tagged "bonus": the scatter at the start of the game replaces the other gems and keeps these.
// Each gem has its own light, so a few dozen are fine and hundreds are not.
import { gemComponents } from "../../scripts/gem_entity.js";

/** @type {import("factoria:window").SceneFile} */
export default {
  title: { en: "Paint gems", es: "Pintar gemas" },
  brush: { radius: 0.5, spacing: 4, on: "surface" },
  capabilities: ["read", "state"],
  on: {
    // A whole stroke is one step of Undo, however many batches of dabs it has.
    stroke(ctx, dabs) {
      for (const dab of dabs) {
        if (!dab.entity || !ctx.call("scene.get_entity", { id: dab.entity }).tags.includes("platform")) continue;
        const position = [dab.point[0], dab.point[1] + 1, dab.point[2]].map((v) => Math.round(v * 1000) / 1000);
        ctx.call("scene.spawn", { entity: { name: "Bonus gem", tags: ["gem", "bonus"], components: gemComponents(position) } });
      }
    },
  },
};
