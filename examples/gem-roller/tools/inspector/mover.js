// The Inspector's control for a moving platform (scripts/mover.js): instead of a list of three numbers and a speed in
// radians, how far it travels each way, along which axis, and how long a round trip takes.
// `for` says what it draws; `fields` which of the script's properties it stands for (the others, such as `phase`,
// stay as the Inspector shows them).

const AXES = ["X", "Y", "Z"];
const round = (v) => Math.round(v * 100) / 100;

// The axis it moves along the most.
function axisOf(amplitude) {
  let axis = 0;
  for (let i = 1; i < 3; i++) if (Math.abs(amplitude[i]) > Math.abs(amplitude[axis])) axis = i;
  return axis;
}

const amplitudeOf = (ctx) => ctx.values.amplitude ?? [4, 0, 0];
const speedOf = (ctx) => ctx.values.speed ?? 1;

// The same travel with `metres` along the axis in use; the way it goes first (its sign) is kept.
function travelled(ctx, metres) {
  const amplitude = [...amplitudeOf(ctx)];
  const axis = axisOf(amplitude);
  amplitude[axis] = amplitude[axis] < 0 ? -metres : metres;
  return amplitude;
}

function along(ctx, axis) {
  const amplitude = amplitudeOf(ctx);
  const moved = [0, 0, 0];
  moved[axis] = amplitude[axisOf(amplitude)];
  ctx.set("amplitude", moved);
}

// A row: what the slider is, then the slider with the rest of the width. `name` is what a screen reader calls it.
const slider = (id, name, props) => ({
  kind: "row", id: `${id}Row`, props: { gap: 8, align: "center" },
  children: [
    { kind: "text", id: `${id}Label`, props: { text: name, width: 96 } },
    { kind: "slider", id, name, props: { ...props, grow: 1 } },
  ],
});

/** @type {import("factoria:window").Control} */
export default {
  for: "scripts/mover.js",
  fields: ["amplitude", "speed"],
  view(ctx) {
    const amplitude = amplitudeOf(ctx);
    const axis = axisOf(amplitude);
    const speed = speedOf(ctx);
    const travel = Math.abs(amplitude[axis]);
    const mixed = ctx.mixed.includes("amplitude");
    return {
      kind: "column",
      id: "root",
      props: { gap: 8 },
      children: [
        slider("travel", "Travel each way", { value: travel, min: 0, max: 12, step: 0.1, unit: "m", mixed }),
        slider("trip", "Round trip", {
          value: round((2 * Math.PI) / Math.max(speed, 0.01)), min: 2, max: 30, step: 0.1, unit: "s", mixed: ctx.mixed.includes("speed"),
        }),
        {
          kind: "row", id: "axes", props: { gap: 4 },
          children: AXES.map((name, i) => ({
            kind: "button", id: `axis${name}`, name: `Along ${name}`,
            props: i === axis && !mixed ? { enabled: false, reason: "It moves this way now" } : {},
          })),
        },
        { kind: "text", id: "peak", props: { text: mixed ? "" : `Peak speed ${(Math.hypot(...amplitude) * speed).toFixed(1)} m/s` } },
      ],
    };
  },
  on: {
    // While a slider is dragged: preview (no Undo step yet); on release: set (one step for the whole drag).
    travel(event, ctx) {
      if (event.event === "change") ctx.preview("amplitude", travelled(ctx, event.value));
      else if (event.event === "commit") ctx.set("amplitude", travelled(ctx, event.value));
    },
    trip(event, ctx) {
      const speed = Math.round(((2 * Math.PI) / Math.max(event.value, 0.01)) * 1000) / 1000;
      if (event.event === "change") ctx.preview("speed", speed);
      else if (event.event === "commit") ctx.set("speed", speed);
    },
    axisX(event, ctx) { if (event.event === "press") along(ctx, 0); },
    axisY(event, ctx) { if (event.event === "press") along(ctx, 1); },
    axisZ(event, ctx) { if (event.event === "press") along(ctx, 2); },
  },
};
