// The bot of play.auto: on every machine it walks to the gem nearest its own player and shoves now and then. With
// {"clients": 2} each machine runs it for the player it owns.
import { game, world } from "factoria";

game.autoplay((bot) => {
  const me = world.findByTag("player").find((player) => player.behaviour?.isMine);
  if (!me) return [];
  const p = me.transform.position;
  let to = null;
  let best = Infinity;
  for (const gem of world.findByTag("gem")) {
    const g = gem.transform.position;
    const far = Math.hypot(g.x - p.x, g.y - p.y);
    if (far < best) [to, best] = [{ x: g.x, y: g.y }, far];
  }
  const actions = [];
  if (to) {
    if (to.x > p.x + 6) actions.push("move_right");
    if (to.x < p.x - 6) actions.push("move_left");
    if (to.y > p.y + 6) actions.push("move_up");
    if (to.y < p.y - 6) actions.push("move_down");
  }
  if (bot.rng.chance(0.02)) actions.push("shove");
  return { actions, score: me.behaviour.score };
});
