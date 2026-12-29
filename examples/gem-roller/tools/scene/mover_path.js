// Where each moving platform goes, drawn in the scene view: the line it travels and an arrow at its far end that you
// drag to change how far. `always` draws every mover, selected or not.
//
// scripts/mover.js moves a platform from where it starts by amplitude * (sin(t * speed + phase) - sin(phase)).
// So the middle of the line is start - amplitude * sin(phase), and its ends are the middle plus and minus amplitude.
// While the game runs the platform is not at its start any more: the line stays where it was when Play was pressed.

const middles = new Map(); // entity id -> the middle of its line, as last seen with the game stopped

const add = (a, b, k = 1) => [a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k];

function lineOf(entity, playing) {
  const amplitude = entity.values.amplitude ?? [4, 0, 0];
  const sin = Math.sin(entity.values.phase ?? 0);
  if (!playing || !middles.has(entity.id)) middles.set(entity.id, add(entity.position, amplitude, -sin));
  const middle = middles.get(entity.id);
  // The handle is at the end farther from the start, so that a drag of it always means something.
  const side = sin > 0 ? -1 : 1;
  return { amplitude, sin, side, a: add(middle, amplitude, -1), b: add(middle, amplitude), end: add(middle, amplitude, side) };
}

/** @type {import("factoria:window").SceneFile} */
export default {
  title: { en: "Mover paths", es: "Recorrido de las plataformas" },
  for: "scripts/mover.js",
  always: true,
  capabilities: ["read", "state"],
  draw(ctx) {
    return ctx.entities.flatMap((e) => {
      const line = lineOf(e, ctx.playing);
      const color = e.selected ? "ok" : "text";
      const shapes = [
        { kind: "line", space: "world", from: line.a, to: line.b, color, width: e.selected ? 3 : 1 },
        { kind: "sphere", space: "world", at: line.a, radius: 0.25, color },
        { kind: "sphere", space: "world", at: line.b, radius: 0.25, color },
      ];
      if (e.selected && !ctx.playing && Math.hypot(...line.amplitude) > 0) {
        shapes.push({ kind: "handle", space: "world", of: e.id, id: "travel", at: line.end, axis: line.amplitude, shape: "arrow", on: "travel" });
      }
      return shapes;
    });
  },
  on: {
    travel(drag, ctx) {
      const e = ctx.entities.find((each) => each.id === drag.of);
      if (!e) return;
      const amplitude = e.values.amplitude ?? [4, 0, 0];
      const length = Math.hypot(...amplitude);
      if (length === 0) return;
      const way = amplitude.map((v) => v / length);
      const sin = Math.sin(e.values.phase ?? 0);
      const side = sin > 0 ? -1 : 1;
      const out = drag.point.reduce((sum, v, i) => sum + (v - e.position[i]) * way[i], 0);
      const next = Math.max(0.1, Math.round((out / (side - sin)) * 10) / 10);
      ctx.set("amplitude", way.map((v) => Math.round(v * next * 100) / 100), { id: drag.of });
    },
  },
};
