// The credits panel (scripts/ui/credits.js) loads and lists what the game has: with no data/credits.json (a game that never ran
// project.credits) it shows the game's own lines and the engine's software only; with the file it adds a heading and the
// groups of the file. The test reads the same glob the panel does, so it passes in a game with or without the file (the
// kit's own test in tools/cli/tests/menu_kit_test.cpp runs it both ways). The panel is built here, so it passes in any game
// that has the credits part.
import { test, expect, game } from "factoria:test";
import { world, game as runtime } from "factoria";
import creditFiles from "../data/credits*.json";

// An empty scene, then the panel over a list of its own; returns the texts and keys it wrote.
function open() {
  game.loadJson({ format: "factoria.scene/1", entities: [] });
  world.spawn({ id: "credits_list", components: { ScrollList: { size: [712, 476] } } });
  world.spawn({ id: "credits", components: { Script: { path: "scripts/ui/credits.js" } } });
  game.step(2);
  return world.entities().filter((e) => e.has("Text")).flatMap((e) => [e.get("Text").text, e.get("Text").key]); // a keyed text shows its translation: the key is checked too
}

test("the panel loads and shows the game's name, its own line and the engine's software", () => {
  const texts = open();
  expect(texts).toContain(runtime.project.name);
  expect(texts).toContain("credits.madeWith");
  expect(texts).toContain("credits.software");
  expect(texts).toContain("credits.licenses");
});

test("the asset credits show only when data/credits.json exists", () => {
  const groups = (creditFiles["credits.json"] || {}).groups || [];
  const texts = open();
  if (groups.length === 0) {
    expect(texts).not.toContain("credits.assets");
  } else {
    expect(texts).toContain("credits.assets");
    for (const group of groups) {
      if (group.kind !== "ai") expect(texts).toContain(group.title);
      for (const line of group.lines || []) expect(texts).toContain(line);
    }
  }
});
