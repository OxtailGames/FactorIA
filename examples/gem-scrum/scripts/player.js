// Runs on every machine. The server moves every player and judges. The owner's machine also moves its own player at
// once (Networked.predict in the prefab): the same code reads the same input on both, and where the server's result
// differs the client takes it. A client never sends a position, so a changed client cannot teleport, run faster or
// shove from across the arena.
import { Behaviour, input, net, world } from "factoria";

const SPEED = 170; // pixels a second
const REACH = 46; // how close a shove reaches

export default class Player extends Behaviour {
  score = 0; // replicated
  slot = 0; // replicated
  pushX = 0; // replicated: the owner's machine has to know it was shoved
  pushY = 0; // replicated
  cooldown = 0; // seconds until the next shove

  onFixedUpdate(dt) {
    // A client runs the player it owns; the others go where the server says.
    if (!net.isServer && !this.isMine) return;
    this.cooldown = Math.max(0, this.cooldown - dt);
    // `input` is that of the player who owns this entity, on the server as on that player's machine.
    const move = input.vector("move_left", "move_right", "move_down", "move_up");
    const x = Math.round(move.x);
    const y = Math.round(move.y);
    const length = Math.max(1, Math.hypot(x, y));
    const p = this.entity.transform.position;
    p.x = Math.max(-298, Math.min(298, p.x + ((x / length) * SPEED + this.pushX) * dt));
    p.y = Math.max(-144, Math.min(144, p.y + ((y / length) * SPEED + this.pushY) * dt));
    this.pushX *= 0.85;
    this.pushY *= 0.85;
    // Who was hit is the server's to say.
    if (net.isServer && input.pressed("shove")) this.shove();
  }

  shove() {
    if (this.cooldown > 0) return;
    this.cooldown = 0.8;
    const from = this.entity.transform.position;
    for (const other of world.findByTag("player")) {
      if (other.id === this.entity.id) continue;
      const to = other.transform.position;
      const far = Math.hypot(to.x - from.x, to.y - from.y);
      if (far > REACH) continue;
      other.behaviour.pushX += far > 0 ? ((to.x - from.x) / far) * 500 : 500;
      other.behaviour.pushY += far > 0 ? ((to.y - from.y) / far) * 500 : 0;
    }
  }
}
