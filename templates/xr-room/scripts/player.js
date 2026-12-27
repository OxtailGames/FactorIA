// @ts-check
// The same room on a flat screen: W A S D walk, a drag with the right button looks around, the left button takes what
// the mouse points at, T jumps to the floor under the mouse. With a headset (or xr.simulate) the head and the hands are the player's own, and this steps aside.
import { Behaviour, camera, game, input, physics, world } from "factoria";

export default class Player extends Behaviour {
  /** Walking speed on a flat screen, metres per second. */
  speed = 2;
  /** Degrees the view turns for a pixel of mouse drag. */
  look = 0.2;

  onStart() {
    game.xr.restoreComfort();
    this.yaw = 0;
    this.pitch = -27;
  }

  get flat() {
    return game.xr.state === "off";
  }

  onUpdate() {
    const flat = this.flat;
    // A headset hand grabs with its own controls; without one only the camera does, with the mouse.
    for (const id of ["rightHand", "leftHand"]) {
      const grabber = world.find(id)?.get("XRGrabber");
      if (grabber && grabber.enabled === flat) grabber.enabled = !flat;
    }
    const head = world.find("head");
    const grabber = head?.get("XRGrabber");
    if (grabber && grabber.enabled !== flat) grabber.enabled = flat;
    if (!head || !flat) return;
    if (input.mouse.down("right")) {
      const delta = input.mouse.delta;
      this.yaw -= delta.x * this.look;
      this.pitch = Math.max(-80, Math.min(80, this.pitch - delta.y * this.look));
    }
    head.rotation = [this.pitch, this.yaw, 0];
    if (input.keyPressed("T")) this.jump();
  }

  /** The flat teleport: to the floor the mouse points at, if it points at the floor. */
  jump() {
    const { origin, direction } = camera.screenRay(input.mouse.position);
    const end = [origin.x + direction.x * 20, origin.y + direction.y * 20, origin.z + direction.z * 20];
    const hit = physics.raycast([origin.x, origin.y, origin.z], end, { ignore: this.entity });
    if (hit?.entity.id === "floor") game.xr.teleport([hit.point.x, hit.point.y, hit.point.z]);
  }

  /** @param {number} dt */
  onFixedUpdate(dt) {
    if (!this.flat) return;
    const forward = input.axis("move_back", "move_forward");
    const side = input.axis("move_left", "move_right");
    if (!forward && !side) return;
    const a = (this.yaw * Math.PI) / 180;
    const step = (this.speed * dt) / Math.hypot(forward, side);
    const x = (-Math.sin(a) * forward + Math.cos(a) * side) * step;
    const z = (-Math.cos(a) * forward - Math.sin(a) * side) * step;
    game.xr.move([x, 0, z]); // with collisions, like a step of the headset player
  }
}
