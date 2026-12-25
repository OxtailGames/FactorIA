// The referee. Only the server runs it (a game with no session is its own server): it makes the players and the gems,
// and it alone decides who picked up what. Clients are told the result: entities with Networked and `banner` below.
import { Behaviour, game, net, world } from "factoria";

export const COLORS = [[0.95, 0.35, 0.3, 1], [0.3, 0.65, 1, 1], [0.45, 0.85, 0.4, 1], [1, 0.75, 0.25, 1]];
const STARTS = [[-240, 100], [240, -100], [240, 100], [-240, -100]];

export default class Rules extends Behaviour {
  static runsOn = "server";
  gems = 5; // on the floor at a time
  goal = 10; // gems that win a round
  round = 1;
  banner = ""; // replicated: who took the last round
  seats = new Map(); // peer -> its player (0 is the player at the server's own screen)

  onStart() {
    game.on("netJoined", ({ peer }) => this.seat(peer));
    game.on("netLeft", ({ peer }) => this.unseat(peer));
    if (!net.dedicated) this.seat(0); // nobody sits at a dedicated server
    for (const peer of net.peers) this.seat(peer); // peers already here when the scene was loaded again
  }

  seat(peer) {
    if (this.seats.has(peer) || this.seats.size >= COLORS.length) return; // a fifth one watches
    const taken = new Set([...this.seats.values()].map((p) => p.behaviour.slot));
    const slot = [0, 1, 2, 3].find((i) => !taken.has(i));
    const player = world.spawnPrefab("prefabs/player.prefab.json", { position: [...STARTS[slot], 0] });
    player.behaviour.slot = slot;
    player.set("Sprite", { color: COLORS[slot] });
    if (peer !== 0) net.setOwner(player, peer);
    this.seats.set(peer, player);
  }

  unseat(peer) {
    const player = this.seats.get(peer);
    if (player?.alive) player.destroy();
    this.seats.delete(peer);
  }

  onFixedUpdate() {
    const gems = world.findByTag("gem");
    for (let i = gems.length; i < this.gems; i++) {
      world.spawnPrefab("prefabs/gem.prefab.json", {
        position: [Math.round(Math.random() * 560 - 280), Math.round(Math.random() * 260 - 130), 0],
      });
    }
    const taken = new Set(); // a destroyed gem is gone at the end of the step: nobody else takes it in this one
    for (const player of this.seats.values()) {
      const p = player.transform.position;
      for (const gem of gems) {
        const g = gem.transform.position;
        if (taken.has(gem.id) || Math.abs(p.x - g.x) > 20 || Math.abs(p.y - g.y) > 20) continue;
        taken.add(gem.id);
        gem.destroy();
        this.score(player);
      }
    }
  }

  score(player) {
    player.behaviour.score += 1;
    if (player.behaviour.score < this.goal) return;
    this.banner = `P${player.behaviour.slot + 1} takes round ${this.round}`;
    this.round += 1;
    for (const other of this.seats.values()) other.behaviour.score = 0;
  }
}
