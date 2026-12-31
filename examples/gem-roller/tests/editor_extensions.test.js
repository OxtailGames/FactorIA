// What can be checked without the editor of the files the project adds to it (tools/windows, tools/inspector, ...):
// the window, with window_test.*, and what the game does with what they write. The other files need the editor: the
// engine's own editor test drives each of them on a copy of this project.
import { test, expect, game } from "factoria:test";
import { fa } from "factoria";

test("the Course window lists the jumps from the start to the goal, and all of them can be made", () => {
  game.load("scenes/main.scene.json");
  fa.call("window_test.open", { window: "course" });
  const read = () => JSON.stringify(fa.call("window_test.read", { window: "course" }));
  expect(read()).toContain("8 platforms, widest jump");
  expect(read()).toContain("all can be made");
  expect(read()).toContain("plat_start to plat_a");

  // Move the goal away: measuring again says which jump cannot be made any more.
  game.find("plat_goal").position.z -= 20;
  fa.call("window_test.press", { window: "course", role: "button", name: "Measure again" });
  expect(read()).toContain("1 too far");
  expect(read()).toContain("TOO FAR");
  fa.call("window_test.close", { window: "course" });
});

test("the game plays by the rules of data/main.course.json", () => {
  game.load("scenes/main.scene.json");
  game.step(1); // onStart
  const mgr = game.find("game").behaviour;
  const course = JSON.parse(fa.call("fs.read", { path: "data/main.course.json" }).content);
  expect(mgr.timeLimit).toBe(course.timeLimit);
  expect(mgr.fallPenalty).toBe(course.fallPenalty);
  expect(mgr.total).toBe(course.gems.count);
  expect(game.world.findByTag("gem")).toHaveLength(course.gems.count);
});

test("a gem painted in the editor (tag bonus) stays through the scatter and counts", () => {
  game.load("scenes/main.scene.json");
  game.world.spawn({ name: "Bonus gem", tags: ["gem", "bonus"], components: { Transform: { position: [0, 1, 0] } } });
  fa.call("project.scatter_gems", { count: 4, seed: 3, clear: true });
  expect(game.world.findByTag("bonus")).toHaveLength(1);
  expect(game.world.findByTag("gem")).toHaveLength(5);
});
