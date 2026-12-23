// @ts-check
// The ragdoll yard (scenes/ragdoll_yard.scene.json). The scouts are one prefab with a ragdoll
// (prefabs/scout_doll.prefab.json, made with ragdoll.create): they are pushed down the stairs, shot, dragged and get up
// on their own (Ragdoll.autoGetUp). The door slides on a slider joint; the last joint of the chain breaks.
import { Behaviour, camera, input, physics, ragdoll, scene } from "factoria";

export default class RagdollYard extends Behaviour {
  /** Id of the scout at the top of the stairs, which "push" shoves down them. */
  climber = "climber";
  /** Impulse of a shot (N*s): the struck part gives and comes back. */
  shotImpulse = 12;
  /** Impulse of a shot with "strong" held (N*s): over Ragdoll.fallImpulse, so it knocks a scout down. */
  hardImpulse = 70;
  /** Impulse of the push at the top of the stairs (N*s, on the chest). */
  pushImpulse = 90;
  /** Speed of the door's motor (m/s). */
  doorSpeed = 1.2;

  onStart() {
    this.status = this.world.find("status");
    this.falls = 0;
    this.gotUp = 0;
    this.shots = 0;
    this.doorOpen = false;
    this.chainBroken = false;
    /** The body a drag holds and how far along the pointer's ray it is. */
    this.held = null;
    this.world.on("ragdoll.state", (d) => {
      // A get-up with no room starts the fall again: the same fall, not another one.
      if (d.state === "ragdoll" && d.previous !== "ragdoll") this.falls++;
      if (d.state === "animated" && d.previous === "gettingUp") this.gotUp++;
      this.report();
    });
    this.world.on("joint.broken", () => {
      this.chainBroken = true;
      this.report();
    });
    this.report();
  }

  onUpdate() {
    if (input.pressed("restart")) {
      scene.load(scene.current);
      return;
    }
    if (input.pressed("push")) this.pushDownStairs();
    if (input.pressed("door")) this.slideDoor();
    if (input.mouse.pressed("left")) this.shoot(input.down("strong"));
    if (input.mouse.pressed("right")) this.startDrag();
    if (this.held) this.drag();
  }

  /** What the pointer is over: the ray and its first hit (null when it is over nothing). */
  aim() {
    const ray = camera.screenRay(input.mouse.position);
    return { ray, hit: physics.raycast3d(ray.origin, ray.direction, 100) };
  }

  /** Whether an entity is a body of a scout's ragdoll. */
  isBody(e) {
    return !!e.parent && e.parent.tags.includes("scout");
  }

  shoot(hard) {
    const { ray, hit } = this.aim();
    if (!hit) return;
    const impulse = ray.direction.mul(hard ? this.hardImpulse : this.shotImpulse);
    if (this.isBody(hit.entity)) {
      // What a raycast finds is a body: ragdoll.hit takes it for the character and the bone.
      const result = ragdoll.hit(hit.entity, { point: hit.point, impulse });
      if (!result.ignored) this.shots++;
    } else if (hit.entity.has("RigidBody3D")) {
      physics.applyImpulse(hit.entity, impulse);
      this.shots++;
    }
    this.report();
  }

  pushDownStairs() {
    const scout = this.world.find(this.climber);
    if (!scout || scout.get("Ragdoll").state !== "animated") return;
    // Forward and a little up, on the chest, so that it pitches over the edge of the landing.
    ragdoll.activate(scout, { impulse: [0, this.pushImpulse * 0.25, this.pushImpulse], bone: "spine_3" });
  }

  startDrag() {
    const { ray, hit } = this.aim();
    if (!hit || !this.isBody(hit.entity)) return;
    this.held = { body: hit.entity, distance: hit.point.sub(ray.origin).length() };
  }

  drag() {
    const { body, distance } = this.held;
    if (!body.alive) {
      this.held = null;
      return;
    }
    if (!input.mouse.down("right")) {
      ragdoll.release(body);
      this.held = null;
      return;
    }
    const ray = camera.screenRay(input.mouse.position);
    const to = ray.origin.add(ray.direction.mul(distance));
    to.y = Math.max(to.y, 0.15); // not under the floor
    // The same part grabbed again moves the hold.
    ragdoll.grab(body, { to });
  }

  slideDoor() {
    this.doorOpen = !this.doorOpen;
    const joint = this.world.find("door").get("Joint3D");
    joint.motorSpeed = this.doorOpen ? this.doorSpeed : -this.doorSpeed;
    this.report();
  }

  report() {
    if (!this.status) return;
    const chain = this.chainBroken ? "broken" : "holding";
    const door = this.doorOpen ? "open" : "closed";
    this.status.set("Text", {
      text: `Falls ${this.falls}   Got up ${this.gotUp}   Shots ${this.shots}   Door ${door}   Chain ${chain}`,
    });
  }
}
