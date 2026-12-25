import { Behaviour, input, net } from "factoria";

// The only part of the game that knows about the network: H hosts, J joins. The rules are the same ones two players at
// one keyboard play.
export default class Online extends Behaviour {
  address = "127.0.0.1:7777"; // where J joins (a prop: set it to the host's address)

  onUpdate() {
    if (net.role === "off" && input.pressed("host")) net.host({ mode: "rollback", address: "*" });
    else if (net.role === "off" && input.pressed("join"))
      net.join(this.address).catch((error) => console.warn(error.message));
    const help = "A/D and Space against Left/Right and Enter";
    this.entity.set("Text", { text: net.role === "off" ? `${help}\nH host    J join ${this.address}` : help });
  }
}
