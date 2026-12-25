import { Behaviour, input, world } from "factoria";

const EDGE = 320; // half the width of the platform
const SIDE = 48; // of a fighter
const SPEED = 220; // pixels a second
const REACH = 96; // how close a shove has to be
const SHOVE = 560; // the speed a shove gives
const WEAR = 1400; // how fast that speed wears off, pixels a second each second
const COOLDOWN = 36; // steps between two shoves
const WIN = 3;

// The whole game, on every machine: it asks nothing but the players' input, and everything it decides with is in
// fields of this script or in components, so a match can put a step back and run it again (docs/MULTIPLAYER.md,
// "Games that run the same on every machine").
export default class Rules extends Behaviour {
  score = [0, 0];
  push = [0, 0];
  cooldown = [0, 0];
  pause = 0;
  winner = 0;

  onStart() {
    // Two at one keyboard. In a match over the network each machine is one player, whatever it presses.
    input.player(0).use({ keys: "left", pad: 0 });
    input.player(1).use({ keys: "right", pad: 1 });
    this.reset();
  }

  reset() {
    if (this.winner !== 0) this.score = [0, 0];
    this.winner = 0;
    this.push = [0, 0];
    this.cooldown = [0, 0];
    world.find("p1").transform.position.x = -150;
    world.find("p2").transform.position.x = 150;
    this.show();
  }

  show() {
    const banner = this.winner === 0 ? "" : `\nPlayer ${this.winner} wins`;
    world.find("score").set("Text", { text: `${this.score[0]} : ${this.score[1]}${banner}` });
  }

  onFixedUpdate(dt) {
    if (this.pause > 0) {
      if (--this.pause === 0) this.reset();
      return;
    }
    const fighters = [world.find("p1").transform, world.find("p2").transform];
    for (let i = 0; i < 2; i++) {
      const player = input.player(i);
      const me = fighters[i];
      const other = fighters[1 - i];
      if (this.cooldown[i] > 0) this.cooldown[i]--;
      if (player.pressed("shove") && this.cooldown[i] === 0) {
        this.cooldown[i] = COOLDOWN;
        const gap = other.position.x - me.position.x;
        if (Math.abs(gap) <= REACH) this.push[1 - i] += (gap < 0 ? -1 : 1) * SHOVE;
      }
      me.position.x += (player.axis("move_left", "move_right") * SPEED + this.push[i]) * dt;
      const wear = WEAR * dt;
      this.push[i] = Math.abs(this.push[i]) <= wear ? 0 : this.push[i] - Math.sign(this.push[i]) * wear;
    }
    this.separate(fighters);
    this.judge(fighters);
  }

  // Two squares do not pass through each other: they part by the same amount each.
  separate([a, b]) {
    const gap = b.position.x - a.position.x;
    const inside = SIDE - Math.abs(gap);
    if (inside <= 0) return;
    const half = (gap < 0 ? -inside : inside) / 2;
    a.position.x -= half;
    b.position.x += half;
  }

  judge(fighters) {
    const out = fighters.map((t) => Math.abs(t.position.x) > EDGE);
    if (!out[0] && !out[1]) return;
    if (out[0] !== out[1]) {
      const scorer = out[0] ? 1 : 0;
      if (++this.score[scorer] >= WIN) this.winner = scorer + 1;
    }
    this.pause = this.winner === 0 ? 60 : 180;
    this.show();
  }
}
