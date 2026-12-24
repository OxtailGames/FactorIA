// A game of one (no session: this machine is its own server). The sessions of a server and two clients are tested in
// the engine's runtime tests ("net example: ..."), which load this project.
import { test, expect, game } from "factoria:test";

const players = () => game.world.findByTag("player");
const gems = () => game.world.findByTag("gem");

function load() {
  game.load("scenes/arena.scene.json");
  game.step(2);
}
// Puts a gem where the player stands, so the next step picks it up.
function feed(player) {
  const p = player.transform.position;
  gems()[0].transform.position = { x: p.x, y: p.y, z: 0 };
}

test("one player and five gems", () => {
  load();
  expect(players().length).toBe(1);
  expect(gems().length).toBe(5);
  expect(game.find("hud").get("Text").text).toContain("P1 (you): 0");
});

test("the keys move the player", () => {
  load();
  const before = players()[0].transform.position.x;
  game.press("move_right");
  game.step(30);
  game.release("move_right");
  expect(players()[0].transform.position.x).toBeGreaterThan(before + 60);
});

test("a gem scores a point and another appears; ten win the round", () => {
  load();
  const player = players()[0];
  feed(player);
  game.step(2);
  expect(player.behaviour.score).toBe(1);
  expect(gems().length).toBe(5);
  player.behaviour.score = 9;
  feed(player);
  game.step(2);
  expect(player.behaviour.score).toBe(0);
  expect(game.find("rules").behaviour.banner).toBe("P1 takes round 1");
});

test("a shove pushes whoever is close, and not who is far", () => {
  load();
  const me = players()[0];
  const at = { x: me.transform.position.x, y: me.transform.position.y }; // numbers, not the live view
  const near = game.world.spawnPrefab("prefabs/player.prefab.json", { position: [at.x + 30, at.y, 0] });
  const far = game.world.spawnPrefab("prefabs/player.prefab.json", { position: [at.x + 200, at.y, 0] });
  game.step(1);
  game.tap("shove");
  game.step(20);
  expect(near.transform.position.x).toBeGreaterThan(at.x + 60);
  expect(far.transform.position.x).toBeCloseTo(at.x + 200, 3);
});
