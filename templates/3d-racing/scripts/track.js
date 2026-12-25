// @ts-check
// The race track as the scripts see it, and the line follower that drives the rivals and the bot.
// The "track" entity's Spline is sampled once, every 2 metres; after that everything is plain arithmetic: where a car is
// along the lap, how far from the middle of the road, and where the road goes next.
import { fa, math } from "factoria";

const STEP = 2; // metres between samples

export class Track {
  constructor(entity = "track") {
    const sampled = fa.call("spline.sample", { entity, step: STEP, space: "world" });
    /** Length of one lap in metres. */
    this.length = sampled.length;
    this.points = sampled.samples.map((s) => ({ d: s.distance, x: s.position[0], z: s.position[2] }));
  }

  /** A short name of the circuit's shape, to keep records by: it changes when the road does. */
  get key() {
    let hash = 0x811c9dc5;
    for (const p of this.points)
      for (const v of [p.x, p.z]) hash = Math.imul(hash ^ Math.round(v * 10), 0x01000193) >>> 0;
    return hash.toString(16);
  }

  /** A distance brought into 0..length. */
  wrap(d) {
    return ((d % this.length) + this.length) % this.length;
  }

  /** Metres from distance a forward to distance b, the short way round: negative = b is behind a. */
  between(a, b) {
    const d = this.wrap(b - a);
    return d > this.length / 2 ? d - this.length : d;
  }

  // The straight piece of the line that holds distance d: its ends and its length (the last one closes the loop).
  segment(i) {
    const n = this.points.length;
    const a = this.points[((i % n) + n) % n];
    const b = this.points[(((i + 1) % n) + n) % n];
    return { a, b, length: (b === this.points[0] ? this.length : b.d) - a.d };
  }

  /** The middle of the road at distance d: position (x, z) and the unit direction of travel (tx, tz). */
  at(d) {
    d = this.wrap(d);
    const { a, b, length } = this.segment(Math.min(Math.floor(d / STEP), this.points.length - 1));
    const t = math.clamp((d - a.d) / length, 0, 1);
    const tx = (b.x - a.x) / length;
    const tz = (b.z - a.z) / length;
    return { x: a.x + (b.x - a.x) * t, z: a.z + (b.z - a.z) * t, tx, tz };
  }

  /**
   * The point of the line nearest to (x, z), looked for only from `back` metres behind `around` to `ahead` metres after
   * it: {d, side}, side = metres to the right of the direction of travel (negative = left).
   */
  nearest(x, z, around, back, ahead) {
    let best = { d: this.wrap(around), side: 0, far2: Infinity };
    for (let i = Math.floor((around - back) / STEP); i <= Math.ceil((around + ahead) / STEP); i++) {
      const n = this.points.length;
      const { a, b, length } = this.segment(((i % n) + n) % n);
      const dx = b.x - a.x;
      const dz = b.z - a.z;
      const t = math.clamp(((x - a.x) * dx + (z - a.z) * dz) / (dx * dx + dz * dz), 0, 1);
      const ox = x - a.x - dx * t;
      const oz = z - a.z - dz * t;
      const far2 = ox * ox + oz * oz;
      if (far2 < best.far2) best = { d: this.wrap(a.d + t * length), side: (dx * oz - dz * ox) / length, far2 };
    }
    return { d: best.d, side: Math.sign(best.side || 1) * Math.sqrt(best.far2) };
  }

  /** How sharp the road turns around distance d, 1 / radius in metres. */
  curvature(d) {
    const a = this.at(d - 5);
    const b = this.at(d + 5);
    return Math.abs(Math.atan2(a.tx * b.tz - a.tz * b.tx, a.tx * b.tx + a.tz * b.tz)) / 10;
  }
}

/**
 * The unit direction a car faces on the ground: [x, z]. A car's front is its local -Z, whatever wheels it has. Cars are
 * root entities here, so `rotation` (like `position`) is the world's.
 */
export function headingOf(car) {
  const radians = Math.PI / 180;
  const r = car.transform.rotation;
  // The same direction can be written as a half turn of pitch and roll: cos(pitch) tells the two apart.
  const sign = Math.cos(r.x * radians) < 0 ? -1 : 1;
  return [-Math.sin(r.y * radians) * sign, -Math.cos(r.y * radians) * sign];
}

/**
 * Follows the line with the same inputs a player has (throttle, brake, steer of the Vehicle). `grip` is how hard it
 * corners and brakes (m/s2), `top` its highest speed (m/s), `lane` how far right of the middle it likes to drive (m).
 */
export class Driver {
  constructor(track, { lane = 0, grip = 8, top = 50 } = {}) {
    this.track = track;
    this.lane = lane;
    this.grip = grip;
    this.top = top;
  }

  /** Writes the inputs of `car`, at distance `d` of the lap. `others` are [{d, side}] of the cars it must not hit. */
  drive(car, d, others = []) {
    const track = this.track;
    const vehicle = car.vehicle;
    const speed = Math.max(0, vehicle.speed);
    const p = car.position;

    // Keep the lane, or move aside for a car just ahead in it.
    let lane = this.lane;
    for (const other of others) {
      const gap = track.between(d, other.d);
      if (gap > 0 && gap < 6 + speed * 0.5 && Math.abs(other.side - lane) < 2.4)
        lane = math.clamp(other.side + (other.side > 0 ? -3.2 : 3.2), -3.6, 3.6);
    }

    // Steer at a point of the line a little ahead, farther the faster the car goes.
    const goal = track.at(d + 6 + speed * 0.35);
    const gx = goal.x - goal.tz * lane - p.x;
    const gz = goal.z + goal.tx * lane - p.z;
    const [fx, fz] = headingOf(car);
    const angle = Math.atan2(fx * gz - fz * gx, fx * gx + fz * gz);
    // Never exactly -1, 0 or 1: the engine reads those as a key held down and ramps them.
    vehicle.steer = math.clamp(angle * 2.5 + 0.0001, -0.999, 0.999);

    // As fast as every bend in sight allows, braking in time for it.
    let limit = this.top;
    for (let ahead = 0; ahead <= 80; ahead += 5) {
      const corner = this.grip / Math.max(track.curvature(d + ahead), 0.001);
      limit = Math.min(limit, Math.sqrt(corner + 2 * this.grip * ahead));
    }
    vehicle.throttle = math.clamp((limit - speed) * 0.6, 0, 1);
    vehicle.brake = math.clamp((speed - limit - 0.5) * 0.3, 0, 1);
    vehicle.handbrake = 0;
  }
}
