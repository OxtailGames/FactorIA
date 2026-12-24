import { test, expect, game } from "factoria:test";
import { fa, storage } from "factoria";
import { session } from "../scripts/race.js";
import { Driver, Track } from "../scripts/track.js";

const LIGHTS = 4 * 60; // the lights take four seconds

function load(props) {
  game.load("scenes/main.scene.json", props);
  game.step(1);
  return session.race;
}

test("the cars wait on the grid for the lights, then the rivals drive off", () => {
  const race = load();
  game.press("throttle");
  game.step(LIGHTS - 30);
  for (const car of race.cars) expect(Math.abs(car.entity.vehicle.speed)).toBeLessThan(0.5);
  game.step(30 + 3 * 60);
  for (const car of race.cars) expect(car.entity.vehicle.speed).toBeGreaterThan(5);
});

test("a short cut across the grass does not count, and reset goes back to the road", () => {
  const race = load();
  game.step(LIGHTS + 60);
  const me = race.player;
  const before = me.progress;
  // Over the infield to a point half a lap away.
  const ahead = race.track.at(race.track.length / 2);
  me.entity.vehicle.teleport([ahead.x, 0.15, ahead.z], 90);
  game.step(30);
  expect(me.off).toBe(true);
  expect(me.progress).toBeCloseTo(before, 0);
  game.tap("reset");
  game.step(30);
  expect(me.off).toBe(false);
  const spot = race.track.at(me.d);
  expect(Math.hypot(me.entity.position.x - spot.x, me.entity.position.z - spot.z)).toBeLessThan(1);
});

test("pause freezes the race and the Resume button goes on with it", () => {
  const race = load();
  game.step(LIGHTS + 120);
  const rival = race.cars[1].entity;
  game.tap("pause");
  const z = rival.position.z;
  game.step(60);
  expect(rival.position.z).toBe(z);
  expect(game.find("pause_panel").active).toBe(true);
  game.click("resume");
  game.step(60);
  expect(game.find("pause_panel").active).toBe(false);
  expect(Math.abs(rival.position.z - z)).toBeGreaterThan(1);
});

test("finishing a one-lap race shows the results and saves the best lap", () => {
  const race = load({ laps: 1 });
  storage.remove(race.recordKey);
  race.best = null;
  race.autopilot = true;
  const driver = new Driver(race.track, { grip: 8, top: 40 });
  const me = race.player;
  for (let step = 0; step < 90 * 60 && race.state !== "finished"; step += 2) {
    if (race.state === "racing") driver.drive(me.entity, me.d, race.cars.filter((c) => c !== me));
    game.step(2);
  }
  expect(race.state).toBe("finished");
  expect(game.find("results_panel").active).toBe(true);
  expect(storage.get(race.recordKey)).toBeCloseTo(me.bestLap, 3);
  // A lap of this circuit takes about half a minute.
  expect(me.bestLap).toBeGreaterThan(20);
  expect(me.bestLap).toBeLessThan(40);
});

test("the gas button on a touch screen drives the car", () => {
  const race = load();
  fa.call("ui.force_touch", { enabled: true });
  game.step(LIGHTS);
  game.touchStart("touch_gas");
  game.step(120);
  game.touchEnd();
  expect(race.player.entity.vehicle.speed).toBeGreaterThan(5);
  fa.call("ui.force_touch", { enabled: false });
});

test("a saved record that is not a lap time, or of another circuit, is not shown", () => {
  const key = load().recordKey;
  for (const bad of ["fast", -3, 0, { time: 30 }]) {
    storage.set(key, bad);
    expect(load().best).toBe(null);
  }
  storage.set(key, 30);
  expect(load().best).toBe(30);
  // Move one point of the road: the record of the old shape does not count on the new one.
  const points = fa.call("scene.get_entity", { id: "track" }).components.Spline.points;
  points[2].position[0] += 3;
  fa.call("scene.set_component", { id: "track", component: "Spline", fields: { points }, merge: true });
  expect(`bestLap:${new Track("track").key}`).not.toBe(key);
  storage.remove(key);
});

test("restart starts over from the grid", () => {
  const key = load().recordKey;
  storage.set(key, 30);
  load();
  game.step(LIGHTS + 120);
  game.tap("restart");
  game.step(2);
  const race = session.race;
  expect(race.state).toBe("lights");
  expect(race.best).toBe(30);
  storage.remove(key);
});
