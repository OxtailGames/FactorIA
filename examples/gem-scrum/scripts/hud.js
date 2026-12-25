// The scores and the two keys that start a session by address (lobby.js is the way without one). Every machine draws it from what it has been told.
import { Behaviour, game, input, net, scene, world } from "factoria";

export default class Hud extends Behaviour {
  address = "127.0.0.1:7777"; // where J joins (a prop: set it to the host's address)

  onStart() {
    // The session ended: what it spawned is gone, so start again as a game of one.
    game.on("netDisconnected", ({ reason }) => scene.load("scenes/arena.scene.json", { note: reason }));
  }

  onUpdate() {
    if (net.role === "off") {
      if (input.pressed("host")) net.host({ address: "*" });
      else if (input.pressed("join")) net.join(this.address).catch((error) => console.warn(error.message));
    }
    const players = world
      .findByTag("player")
      .map((p) => p.behaviour)
      .sort((a, b) => a.slot - b.slot);
    const scores = players.map((b) => `P${b.slot + 1}${b.isMine ? " (you)" : ""}: ${b.score}`).join("   ");
    const session = {
      off: `H host   J join ${this.address}   L find a lobby`,
      server: `hosting, ${net.peers.length} joined`,
      client: net.joined ? "joined" : "joining...",
    }[net.role];
    const banner = world.find("rules").behaviour.banner;
    const note = game.sceneProps().note ?? "";
    this.entity.set("Text", { text: [scores, banner, session, note].filter(Boolean).join("\n") });
  }
}
