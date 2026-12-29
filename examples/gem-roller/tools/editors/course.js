// The editor of the course's rules: a double click on data/main.course.json in the Project panel opens it in a tab.
// The game reads that file (scripts/game.js imports it). `view` draws the document, `on` changes it with ctx.edit;
// Undo, Save and the "changed outside" question are the editor's. The head (title, kind, new, schema, capabilities) is
// read without running the file.

// A row: what the number is, then the number. `name` is what a screen reader and an agent call the field.
const field = (id, name, value, min, max, unit) => ({
  kind: "row", id: `${id}Row`, props: { gap: 8, align: "center" },
  children: [
    { kind: "text", id: `${id}Label`, props: { text: name, width: 130 } },
    { kind: "numberField", id, name, props: { value, min, max, step: 1, unit } },
  ],
});

// A number typed or dragged: `change` while it moves, `commit` once at the end.
const edits = (path) => (event, ctx) => {
  if (event.event === "change" || event.event === "commit") ctx.edit(path, Math.round(event.value));
};

/** @type {import("factoria:window").FileEditor} */
export default {
  title: { en: "Course rules", es: "Reglas del circuito" },
  kind: { endings: [".course.json"], name: "Course rules", badge: "CRS", icon: "file" },
  new: { timeLimit: 90, fallPenalty: 5, gems: { count: 8, seed: 1 } },
  schema: "tools/editors/course.schema.json",
  view(ctx) {
    const { timeLimit, fallPenalty, gems } = ctx.doc;
    return {
      kind: "column",
      id: "root",
      props: { gap: 8 },
      children: [
        field("timeLimit", "Time limit", timeLimit, 10, 600, "s"),
        field("fallPenalty", "A fall costs", fallPenalty, 0, 60, "s"),
        field("gemCount", "Scattered gems", gems?.count, 0, 40, ""),
        field("gemSeed", "Layout (seed)", gems?.seed, 0, 1000000, ""),
        {
          kind: "text", id: "hint",
          props: { text: gems?.count ? `${(timeLimit / gems.count).toFixed(1)} s per gem` : "Only the gems placed in the scene count" },
        },
      ],
    };
  },
  on: {
    timeLimit: edits("/timeLimit"),
    fallPenalty: edits("/fallPenalty"),
    gemCount: edits("/gems/count"),
    gemSeed: edits("/gems/seed"),
  },
};
