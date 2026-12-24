// Runs on every machine. The owner reads its keys and says what it wants; the server moves and judges. A client never
// sends a position, so a changed client cannot teleport, run faster or shove from across the arena.
import { Behaviour, input, net, world } from "factoria";

const SPEED = 170; // pixels a second
const REACH = 46; // how close a shove reaches
const unit = (v) => Math.max(-1, Math.min(1, Number(v) || 0));

export default class Player extends Behaviour {
  static calls = {
    steer: { from: "owner", perSecond: 100 },
    shove: { from: "owner", perSecond: 10 },
  };

  score = 0; // replicated
  slot = 0; // replicated
  dirX = 0;
  dirY = 0;
  pushX = 0;
  pushY = 0;
  cooldown = 0; // seconds until the next shove
  sentX = 0;
  sentY = 0;

  onUpdate() {
    if (!this.isMine) return;
    const move = input.vector("move_left", "move_right", "move_down", "move_up");
    const x = Math.round(move.x);
    const y = Math.round(move.y);
    if (x !== this.sentX || y !== this.sentY) {
      this.sentX = x;
      this.sentY = y;
      this.call("steer", { x, y });
    }
    if (input.pressed("shove")) this.call("shove");
  }

  // On the server: the arguments are what a peer sent, so they are checked here.
  steer({ x, y }) {
    this.dirX = unit(x);
    this.dirY = unit(y);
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

  onFixedUpdate(dt) {
    if (!net.isServer) return; // a client's copy goes where the server says
    this.cooldown = Math.max(0, this.cooldown - dt);
    const length = Math.max(1, Math.hypot(this.dirX, this.dirY));
    const p = this.entity.transform.position;
    p.x = Math.max(-298, Math.min(298, p.x + ((this.dirX / length) * SPEED + this.pushX) * dt));
    p.y = Math.max(-144, Math.min(144, p.y + ((this.dirY / length) * SPEED + this.pushY) * dt));
    this.pushX *= 0.85;
    this.pushY *= 0.85;
  }
}
