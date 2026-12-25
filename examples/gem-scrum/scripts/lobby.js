// The lobby screen, for players who do not know each other's address: L finds an open lobby (or makes one), everybody
// says when ready, and its owner starts the game. Two machines need a relay (factoria.json "network": {"relay":
// "host:port"}); without one a development run keeps lobbies in memory.
import { Behaviour, game, input, net } from "factoria";

export default class Lobby extends Behaviour {
  advertise = "127.0.0.1:7777"; // without a relay: where the others reach the owner (a prop)
  looking = false; // the lobby service is only asked after the player pressed L
  message = ""; // why the last request was refused

  onStart() {
    game.on("netLobbyLeft", ({ reason }) => {
      this.looking = false;
      this.message = `out of the lobby: ${reason}`;
    });
    game.on("netLobbyStarted", ({ error }) => (this.message = error ?? ""));
  }

  onUpdate() {
    let text = "";
    if (net.role !== "off") {
      this.looking = false; // the game has started: there is no lobby to show
    } else if (!this.looking && input.pressed("lobby")) {
      this.looking = true;
      this.find();
    } else if (this.looking) {
      const { provider, lobby, you } = net.lobby.info();
      if (lobby) this.choose(provider, lobby, you);
      text = lobby ? this.screen(lobby, you) : "looking for a lobby...";
    } else {
      text = this.message;
    }
    if (this.entity.get("Text").text !== text) this.entity.set("Text", { text });
  }

  choose(provider, lobby, you) {
    const me = lobby.members.find((member) => member.id === you);
    if (me && input.pressed("ready")) this.ask(() => net.lobby.setReady(!me.ready));
    if (input.pressed("leave")) this.ask(() => net.lobby.leave().then(() => (this.looking = false)));
    if (lobby.owner === you && input.pressed("start") && lobby.members.every((member) => member.ready)) {
      // With a relay the game goes through it; without, the others connect to the owner.
      const port = Number(this.advertise.split(":").pop());
      this.ask(() => net.lobby.start(provider === "relay" ? {} : { address: "*", port, advertise: this.advertise }));
    }
  }

  // A refusal is thrown at once or rejects later: `await` takes both.
  async ask(request) {
    this.message = "";
    try {
      await request();
    } catch (error) {
      this.message = error.message;
    }
  }

  async find() {
    this.message = "";
    try {
      await net.quickMatch({ players: 4 });
    } catch (error) {
      this.looking = false;
      this.message = error.message;
    }
  }

  screen(lobby, you) {
    const members = lobby.members.map(
      (m) => `${m.id === you ? "> " : "  "}${m.name}${m.id === lobby.owner ? " (owner)" : ""}: ${m.ready ? "ready" : "not ready"}`,
    );
    const start = lobby.owner === you ? "   Enter start, once all are ready" : "";
    return [
      `Lobby ${lobby.code} (${lobby.members.length}/${lobby.maxPlayers})`,
      ...members,
      `R ready   Q leave${start}`,
      this.message,
    ]
      .filter(Boolean)
      .join("\n");
  }
}
