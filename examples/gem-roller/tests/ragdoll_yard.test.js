import { test, expect, game } from "factoria:test";
import { camera } from "factoria";

const SCOUTS = ["climber", "guard_1", "guard_2"];

function load() {
  game.load("scenes/ragdoll_yard.scene.json");
  game.step(30);
  return game.find("yard").behaviour;
}

const stateOf = (id) => game.find(id).get("Ragdoll").state;
const bodyOf = (id, bone) => game.find(id).children.find((c) => c.name === `ragdoll_${bone}`);

const TRUNK = ["ragdoll_root", "ragdoll_spine_1", "ragdoll_spine_2", "ragdoll_spine_3", "ragdoll_head"];

// The lowest body centre: nobody may be under the floor's top (y = 0). Every body counts while a scout is limp or on its
// feet; while it gets up only the trunk and the head do, since the blend into the get-up clip may take a hand through
// the floor for a moment (docs/animation/ANIMATION_RAGDOLL.md, "Getting up").
function lowestBody() {
  let low = Infinity;
  for (const id of SCOUTS) {
    const gettingUp = stateOf(id) === "gettingUp";
    for (const body of game.find(id).children)
      if (!gettingUp || TRUNK.includes(body.name)) low = Math.min(low, body.worldPosition.y);
  }
  return low;
}

// Steps until the scout is on its feet again, watching the floor on the way.
function stepUntilUp(id) {
  let low = Infinity;
  for (let i = 0; i < 120 && stateOf(id) !== "animated"; i++) {
    game.step(10);
    low = Math.min(low, lowestBody());
  }
  expect(stateOf(id)).toBe("animated");
  return low;
}

const pointAt = (p) => game.mouseMove(camera.worldToScreen(p));

test("the climber is pushed down the stairs, stays on the floor and gets up", () => {
  const yard = load();
  expect(game.find("climber").worldPosition.y).toBeGreaterThan(1.4);
  game.tap("push");
  game.step(5);
  expect(stateOf("climber")).toBe("ragdoll");
  let low = Infinity;
  for (let i = 0; i < 12; i++) {
    game.step(10);
    low = Math.min(low, lowestBody());
  }
  // It left the landing (1.5 m up, ending at z = -2.4) and came down the steps.
  const pelvis = bodyOf("climber", "root").worldPosition;
  expect(pelvis.y).toBeLessThan(1.1);
  expect(pelvis.z).toBeGreaterThan(-2.4);
  low = Math.min(low, stepUntilUp("climber"));
  expect(low).toBeGreaterThan(0);
  expect(yard.falls).toBe(1);
  expect(yard.gotUp).toBe(1);
});

test("a shot makes a scout give; a hard one knocks it down and it gets up", () => {
  const yard = load();
  const head = bodyOf("guard_1", "head");
  pointAt(head.worldPosition);
  game.click(camera.worldToScreen(head.worldPosition));
  expect(yard.shots).toBe(1);
  expect(stateOf("guard_1")).toBe("animated");
  game.step(90);
  game.press("strong");
  game.click(camera.worldToScreen(bodyOf("guard_1", "spine_3").worldPosition));
  game.release("strong");
  game.step(30);
  expect(yard.shots).toBe(2);
  expect(stateOf("guard_1")).toBe("ragdoll");
  expect(stepUntilUp("guard_1")).toBeGreaterThan(0);
  expect(yard.falls).toBe(1);
  expect(yard.gotUp).toBe(1);
});

test("the right button drags a scout that was knocked down", () => {
  load();
  game.press("strong");
  game.click(camera.worldToScreen(bodyOf("guard_2", "spine_3").worldPosition));
  game.release("strong");
  game.step(120);
  expect(stateOf("guard_2")).toBe("ragdoll");
  const chest = bodyOf("guard_2", "spine_3");
  const from = chest.worldPosition.clone();
  pointAt(from);
  game.mouseDown("right");
  game.step(5);
  pointAt([from.x - 1.2, from.y + 0.6, from.z]);
  game.step(120);
  expect(chest.worldPosition.x).toBeLessThan(from.x - 0.6);
  expect(game.find("guard_2").get("Ragdoll").reactions.grabs.length).toBe(1);
  expect(lowestBody()).toBeGreaterThan(0);
  game.mouseUp("right");
  game.step(5);
  expect((game.find("guard_2").get("Ragdoll").reactions.grabs ?? []).length).toBe(0);
  expect(stepUntilUp("guard_2")).toBeGreaterThan(0);
});

test("the door slides open and shut", () => {
  load();
  const door = game.find("door");
  const x = door.position.x;
  game.tap("door");
  game.step(120);
  expect(door.position.x).toBeGreaterThan(x + 1.2);
  game.tap("door");
  game.step(120);
  expect(door.position.x).toBeLessThan(x + 0.1);
});

test("the chain holds its weight until a hard shot breaks it", () => {
  const yard = load();
  const weight = game.find("weight");
  game.step(240);
  expect(yard.chainBroken).toBe(false);
  expect(weight.position.y).toBeGreaterThan(1.2);
  game.press("strong");
  game.click(camera.worldToScreen(weight.worldPosition));
  game.release("strong");
  game.step(120);
  expect(yard.chainBroken).toBe(true);
  expect(weight.position.y).toBeLessThan(0.5);
});
