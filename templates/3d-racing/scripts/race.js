// @ts-check
// The race: start lights, the four cars, laps that cannot be cut, lap times, the saved best lap, the HUD, pause and the
// results. The cars are Vehicles; this script only writes their inputs, the engine does the driving.
import { Behaviour, audio, game, input, math, scene, storage, time, ui } from "factoria";
import { Driver, Track } from "./track.js";

/** The race of the scene that is running, for scripts/autoplay.js and the tests. */
export const session = { race: null };

// How far from the middle of the road a car still counts, metres: the road is 10 m wide, the rest is the grass verge.
const TRACK_LIMIT = 8.2;
const LIGHT_OFF = [0.12, 0.05, 0.05, 1];
const LIGHT_RED = [1, 0.16, 0.12, 1];
const LIGHT_GREEN = [0.25, 0.95, 0.35, 1];

/** "1:05.32" from seconds. */
export function clock(seconds) {
  const hundredths = Math.round(seconds * 100);
  const s = (hundredths % 6000) / 100;
  return `${Math.floor(hundredths / 6000)}:${s < 10 ? "0" : ""}${s.toFixed(2)}`;
}

export default class Race extends Behaviour {
  runWhilePaused = true;
  /** Laps of the race (a scene prop `laps` overrides it: scene.load(path, { laps: 1 })). */
  laps = 3;
  /** The rivals: the entity, how far right of the middle it drives (m), its grip (m/s2) and top speed (m/s). */
  rivals = [
    { id: "rival_blue", lane: -2.4, grip: 6.4, top: 36 },
    { id: "rival_yellow", lane: 2.4, grip: 6.0, top: 35 },
    { id: "rival_green", lane: 0, grip: 5.6, top: 34 },
  ];

  onStart() {
    session.race = this;
    this.laps = game.sceneProps().laps ?? this.laps;
    this.track = new Track("track");
    /** "lights" (on the grid), "racing" or "finished" (the player crossed the line). */
    this.state = "lights";
    this.ticks = 0;
    // The record belongs to this circuit: a changed track starts without one.
    this.recordKey = `bestLap:${this.track.key}`;
    const saved = storage.get(this.recordKey, null);
    this.best = Number.isFinite(saved) && saved > 0 ? saved : null;
    this.messageUntil = 0;
    /** true = something else writes the player's inputs (the bot). */
    this.autopilot = false;
    this.cars = [{ id: "player" }, ...this.rivals].map((setup) => this.enter(setup));
    this.player = this.cars[0];
    ui.on("click", "resume", () => this.pause(false));
    ui.on("click", "restart", () => this.restart());
    ui.on("click", "again", () => this.restart());
    this.hud();
  }

  enter(setup) {
    const entity = this.world.find(setup.id);
    if (!entity) throw new Error(`Race: there is no entity "${setup.id}". The cars of the race are "player" and the ids in the rivals prop.`);
    // The grid is just behind the line, so the car starts with a little less than zero progress.
    const d = this.track.nearest(entity.position.x, entity.position.z, 0, this.track.length / 2, this.track.length / 2).d;
    return {
      id: setup.id, entity, d, side: 0, progress: this.track.between(0, d), lapsDone: 0, lapStart: 0, bestLap: null,
      finished: null, off: false, stuck: 0, driver: setup.lane === undefined ? null : new Driver(this.track, setup),
    };
  }

  /** Seconds since the start lights went out. */
  get time() {
    return this.state === "lights" ? 0 : this.ticks * time.fixedDt;
  }

  /** 1 = leading. */
  positionOf(car) {
    const ahead = (o) => (o.finished !== null && car.finished !== null ? o.finished < car.finished
      : o.finished !== null || (car.finished === null && o.progress > car.progress));
    return 1 + this.cars.filter((o) => o !== car && ahead(o)).length;
  }

  onFixedUpdate() {
    if (game.paused) return;
    this.ticks++;
    if (this.state === "lights") this.countdown();
    for (const car of this.cars) this.follow(car);
    for (const car of this.cars) this.control(car);
  }

  // Three red lights, one a second, then all green: go.
  countdown() {
    const second = Math.round(1 / time.fixedDt);
    const lit = Math.floor(this.ticks / second);
    if (this.ticks % second !== 0 || lit < 1) return;
    for (let i = 1; i <= 3; i++) this.light(i, lit >= 4 ? LIGHT_GREEN : i <= lit ? LIGHT_RED : LIGHT_OFF);
    if (lit >= 4) {
      this.state = "racing";
      this.ticks = 0;
      audio.play("assets/audio/go.wav");
      this.message("GO!", 1.2);
    } else {
      audio.play("assets/audio/beep.wav");
    }
  }

  // Where the car is along the lap. Progress only grows while it stays on the track and near where it was, so a short
  // cut across the grass does not count: the lap goes on from the place where the car left.
  follow(car) {
    const p = car.entity.position;
    const here = this.track.nearest(p.x, p.z, car.d, 12, 8);
    car.off = Math.abs(here.side) > TRACK_LIMIT || Math.abs(this.track.between(car.d, here.d)) > 7;
    if (car.off) return;
    car.progress += this.track.between(car.d, here.d);
    car.d = here.d;
    car.side = here.side;
    if (this.state === "lights" || car.finished !== null) return;
    const gate = Math.floor(car.progress / (this.track.length / 4));
    if (car === this.player && gate > (car.gate ?? 0) && gate % 4 !== 0) this.message(`CHECKPOINT  ${clock(this.time - car.lapStart)}`, 1.5);
    car.gate = Math.max(gate, car.gate ?? 0);
    if (car.progress >= (car.lapsDone + 1) * this.track.length) this.lap(car);
  }

  lap(car) {
    const lapTime = this.time - car.lapStart;
    car.lapStart = this.time;
    car.lapsDone++;
    car.bestLap = car.bestLap === null ? lapTime : Math.min(car.bestLap, lapTime);
    if (car.lapsDone >= this.laps) car.finished = this.time;
    if (car !== this.player) return;
    audio.play("assets/audio/beep.wav", { pitch: 1.5 });
    if (this.best === null || lapTime < this.best) {
      this.best = lapTime;
      storage.set(this.recordKey, lapTime);
      this.message(`BEST LAP  ${clock(lapTime)}`, 2.5);
    } else {
      this.message(`LAP  ${clock(lapTime)}`, 2);
    }
    if (car.finished !== null) this.finish();
  }

  control(car) {
    const vehicle = car.entity.vehicle;
    if (this.state === "lights") {
      vehicle.throttle = 0;
      vehicle.handbrake = 1; // not the brake: an automatic that stands with the brake held selects reverse
      return;
    }
    const others = this.cars.filter((o) => o !== car);
    if (car === this.player) {
      if (car.finished !== null) car.cooldown.drive(car.entity, car.d, others);
      else if (!this.autopilot) this.playerInputs(car);
      return;
    }
    car.driver.drive(car.entity, car.d, others);
    // A rival that is stuck (on its roof, against the barrier) is put back on the road.
    car.stuck = Math.abs(vehicle.speed) < 1 || car.off ? car.stuck + 1 : 0;
    if (car.stuck > 4 / time.fixedDt) this.putBack(car);
  }

  // Keys, gamepad and touch, all through the input actions of factoria.json. The gearbox is automatic: braking when the
  // car stands still backs it up, and the throttle drives forward again.
  playerInputs(car) {
    const vehicle = car.entity.vehicle;
    vehicle.throttle = input.value("throttle");
    vehicle.brake = input.value("brake");
    vehicle.steer = input.value("steer_right") - input.value("steer_left");
    vehicle.handbrake = input.value("handbrake");
  }

  /** Puts a car on the middle of the road where it last counted, facing the way of the race. */
  putBack(car) {
    const spot = this.track.at(car.d);
    car.entity.vehicle.teleport([spot.x, 0.15, spot.z], math.radToDeg(Math.atan2(-spot.tx, -spot.tz)));
    car.stuck = 0;
  }

  finish() {
    this.state = "finished";
    const car = this.player;
    car.cooldown = new Driver(this.track, { grip: 4, top: 14 });
    const place = this.positionOf(car);
    this.world.find("results_title").get("Text").text = place === 1 ? "YOU WIN" : `FINISHED ${place} OF ${this.cars.length}`;
    this.world.find("results_lines").get("Text").text =
      `Time  ${clock(car.finished)}\nBest lap  ${clock(car.bestLap)}\nRecord  ${clock(this.best)}`;
    this.world.find("results_panel").active = true;
    ui.focus("again");
  }

  pause(paused) {
    game.paused = paused;
    this.world.find("pause_panel").active = paused;
    if (paused) ui.focus("resume");
  }

  restart() {
    game.paused = false; // time.scale outlives a scene load
    scene.reload();
  }

  onUpdate() {
    if (input.pressed("pause") && this.state !== "finished") this.pause(!game.paused);
    if (input.pressed("restart")) this.restart();
    if (game.paused) return;
    if (input.pressed("reset") && this.state === "racing") this.putBack(this.player);
    this.hud();
  }

  light(i, color) {
    this.world.find(`light_${i}`).get("Panel").color = color;
  }

  message(text, seconds) {
    this.world.find("hud_message").get("Text").text = text;
    this.messageUntil = this.time + seconds;
  }

  hud() {
    const car = this.player;
    const vehicle = car.entity.vehicle;
    const set = (id, text) => (this.world.find(id).get("Text").text = text);
    const gear = vehicle.currentGear;
    set("hud_speed", `${Math.round(Math.abs(vehicle.speedKmh))} km/h`);
    set("hud_gear", gear < 0 ? "R" : gear === 0 ? "N" : `${gear}`);
    set("hud_lap", `LAP ${Math.min(car.lapsDone + 1, this.laps)}/${this.laps}`);
    set("hud_pos", `POS ${this.positionOf(car)}/${this.cars.length}`);
    set("hud_time", clock(car.finished ?? this.time));
    set("hud_best", this.best === null ? "BEST  -" : `BEST  ${clock(this.best)}`);
    // The lights go away a moment after the start.
    this.world.find("lights").active = this.state === "lights" || this.time < 1.5;
    if (car.off && car.finished === null) this.message("BACK TO THE TRACK  (R)", 0.2);
    else if (this.time > this.messageUntil) set("hud_message", "");
  }
}
