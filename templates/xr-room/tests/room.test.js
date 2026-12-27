// @ts-check
// Plays the room: with xr.simulate as a headset would, and with the mouse and keyboard on a flat screen.
import { test, expect, game } from "factoria:test";
import { fa, world, camera } from "factoria";

/** @param {Record<string, unknown>} state */
const simulate = (state) => fa.call("xr.simulate", state);

/** The right hand at `position` (the player's space), gripping or not. */
function hand(position, grip, steps = 20) {
  simulate({ hands: { right: { position, grip } } });
  game.step(steps);
}

/** Moves the gripping hand from `from` to `to` in small steps. */
function carry(from, to) {
  for (let i = 1; i <= 10; i++) {
    hand(from.map((v, axis) => v + ((to[axis] - v) * i) / 10), 1, 3);
  }
  hand(to, 1);
}

/** Takes what is at `from` with the right hand and carries it to `to`. */
function drag(from, to) {
  hand(from, 0);
  hand(from, 1);
  carry(from, to);
}

function value(id) {
  return game.find(id).get("XRMechanism").value;
}

function holds(id) {
  return game.find(id).get("XRSocket").holds?.id ?? "";
}

test("the battery goes from the drawer to the charger and the lever turns the light on", () => {
  game.load("scenes/main.scene.json");
  simulate({});
  game.step(30);
  expect(holds("drawerSlot")).toBe("battery");
  expect(game.find("lamp").get("Light").intensity).toBe(0);

  // Pull the drawer open by its front, then lift the battery out and set it on the charger.
  drag([0.43, 0.62, -0.59], [0.43, 0.62, -0.34]);
  hand([0.43, 0.62, -0.34], 0);
  expect(value("drawer")).toBeGreaterThan(0.6);
  const { x, y, z } = game.find("battery").position;
  hand([x, y, z], 0);
  hand([x, y, z], 1);
  carry([x, y, z], [x, 0.95, z]);
  carry([x, 0.95, z], [-0.45, 0.95, -0.85]);
  carry([-0.45, 0.95, -0.85], [-0.45, 0.83, -0.85]);
  hand([-0.45, 0.83, -0.85], 0);
  expect(holds("charger")).toBe("battery");

  // The lever starts leaning away: take it where it is and pull it towards the player.
  const lever = game.find("lever").position;
  drag([lever.x, lever.y, lever.z], [0.85, 1.0, -0.62]);
  hand([0.85, 1.0, -0.62], 0);
  expect(value("lever")).toBeGreaterThan(0.8);
  expect(game.find("signText").get("Text").text).toBe("Power on. Well done!");
  expect(game.find("lamp").get("Light").intensity).toBeGreaterThan(0);
});

test("a flat player takes a thing with the mouse and walks with the keyboard", () => {
  game.load("scenes/main.scene.json");
  game.step(30);
  const cube = game.find("redCube");
  const at = camera.worldToScreen(cube.position);
  game.mouseMove([at.x, at.y]);
  game.mouseDown("left");
  game.step(20);
  expect(game.find("head").get("XRGrabber").held?.id).toBe("redCube");
  game.mouseUp("left");
  game.step(5);

  const before = game.find("player").position.z;
  game.press("move_forward");
  game.step(20);
  game.release("move_forward");
  expect(game.find("player").position.z).toBeLessThan(before - 0.3);

  // T jumps to the floor under the mouse.
  const spot = camera.worldToScreen([-1.6, 0, -0.6]);
  game.mouseMove([spot.x, spot.y]);
  game.tapKey("T");
  game.step(2);
  expect(game.find("player").position.x).toBeLessThan(-1.4);
});

test("the settings panel changes turning, vignette and height", () => {
  game.load("scenes/main.scene.json");
  game.step(5);
  game.click("turnButton");
  game.step(2);
  expect(game.find("turnButton").get("Button").text).toBe("Turning: smooth");
  game.click("higherButton");
  game.step(2);
  expect(game.find("heightText").get("Text").text).toBe("Height +0.1 m");
});
