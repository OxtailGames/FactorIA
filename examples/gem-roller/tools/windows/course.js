// The "Course" window (Panels menu, under the project's group): can every jump of the course be made?
// It lists the platforms from the start to the goal with the gap between each pair, and marks a gap the ball cannot
// jump. A window only needs `view` (what to show) and `on` (what to do); `open` runs once, before the first view.
// docs: factoria docs project-windows

// From scripts/ball.js (maxSpeed 8, jumpSpeed 8) and the scene's gravity (20): a jump lasts 2 * 8 / 20 = 0.8 s.
const REACH = 8 * ((2 * 8) / 20);

// The floor an entity covers, seen from above. A moving platform reaches further by its amplitude.
function piece(ctx, listed) {
  const e = ctx.call("scene.get_entity", { id: listed.id });
  const { position, scale } = e.components.Transform;
  const travel = e.tags.includes("mover") ? (e.components.Script?.props?.amplitude ?? [4, 0, 0]) : [0, 0, 0];
  return { id: e.id, x: position[0], z: position[2], halfX: scale[0] / 2 + Math.abs(travel[0]), halfZ: scale[2] / 2 + Math.abs(travel[2]) };
}

// Edge to edge, at the best moment of a mover.
function gap(a, b) {
  const x = Math.max(0, Math.abs(a.x - b.x) - a.halfX - b.halfX);
  const z = Math.max(0, Math.abs(a.z - b.z) - a.halfZ - b.halfZ);
  return Math.hypot(x, z);
}

function measure(ctx) {
  const tagged = (tag) => ctx.call("scene.list_entities", { tag, limit: 200 }).entities;
  const pieces = [...tagged("platform"), ...tagged("mover")].map((e) => piece(ctx, e));
  pieces.sort((a, b) => b.z - a.z); // the course goes toward -Z
  let widest = 0;
  let tooFar = 0;
  ctx.state.rows = pieces.slice(1).map((to, i) => {
    const d = gap(pieces[i], to);
    widest = Math.max(widest, d);
    if (d > REACH) tooFar++;
    return `${pieces[i].id} to ${to.id}: ${d.toFixed(1)} m${d > REACH ? "  TOO FAR" : ""}`;
  });
  ctx.state.summary =
    `${pieces.length} platforms, widest jump ${widest.toFixed(1)} m of ${REACH.toFixed(1)} m` +
    (tooFar ? `, ${tooFar} too far` : ", all can be made");
}

/** @type {import("factoria:window").Window} */
export default {
  title: { en: "Course", es: "Circuito" },
  minSize: [320, 220],
  capabilities: ["read"], // it looks, it changes nothing
  state: { summary: "", rows: [] },
  open(ctx) {
    measure(ctx);
  },
  view(ctx) {
    return {
      kind: "column",
      id: "root",
      props: { gap: 8 },
      children: [
        { kind: "text", id: "summary", props: { text: ctx.state.summary } },
        { kind: "button", id: "measure", name: "Measure again" },
        { kind: "list", id: "jumps", name: "Jumps", props: { items: ctx.state.rows, grow: 1 } },
      ],
    };
  },
  on: {
    measure(event, ctx) {
      if (event.event === "press") measure(ctx);
    },
  },
};
