// @ts-check
// The bot: how this game plays itself when `factoria call play.auto` (or the editor's automatic play) tests it.
// Keys are too coarse to drive with, so it writes the car's Vehicle inputs itself (throttle, brake, steer) with the same
// line follower as the rivals, only braver. It wins when it finishes first; the score is its best lap in seconds.
// Because it writes inputs instead of pressing actions, the recorded input.json does not replay its driving.
// Only play.auto imports this file: an exported game does not ship it (docs/SCRIPTING.md, "The bot").
import { game, scene } from "factoria";
import { session } from "./race.js";
import { Driver } from "./track.js";

let driving = null; // { generation, driver }

game.autoplay(() => {
  const race = session.race;
  if (!race || !race.player || !race.player.entity.alive) return { actions: [] };
  if (!driving || driving.generation !== scene.generation) {
    driving = { generation: scene.generation, driver: new Driver(race.track, { grip: 8, top: 40 }) };
    race.autopilot = true;
  }
  const me = race.player;
  const score = me.bestLap === null ? 0 : Math.round(me.bestLap * 1000) / 1000;
  if (me.finished !== null) {
    const place = race.positionOf(me);
    return { end: place === 1 ? "won" : "lost", score, note: `Finished ${place} of ${race.cars.length} in ${me.finished.toFixed(2)} s, best lap ${score} s.` };
  }
  if (race.state === "racing") driving.driver.drive(me.entity, me.d, race.cars.filter((c) => c !== me));
  return { actions: [], score };
});
