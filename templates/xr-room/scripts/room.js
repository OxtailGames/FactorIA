// @ts-check
// The goal of the room: the battery in the charger and the lever pulled turn the light on.
import { Behaviour, world } from "factoria";

const HINT = "1. Open the drawer\n2. Charge the battery\n3. Pull the lever";

export default class Room extends Behaviour {
  onStart() {
    this.powered = null;
  }

  onUpdate() {
    const held = world.find("charger")?.get("XRSocket").holds;
    const lever = world.find("lever")?.get("XRMechanism");
    const powered = held?.id === "battery" && (lever?.value ?? 0) > 0.8;
    if (powered === this.powered) return;
    this.powered = powered;
    const light = world.find("lamp")?.get("Light");
    if (light) light.intensity = powered ? 2 : 0;
    const bulb = world.find("bulb")?.get("MeshRenderer");
    if (bulb) bulb.emissive = powered ? [1, 0.85, 0.4, 1] : [0, 0, 0, 1];
    const sign = world.find("signText")?.get("Text");
    if (sign) sign.text = powered ? "Power on. Well done!" : HINT;
  }
}
