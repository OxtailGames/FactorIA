// @ts-check
// The settings panel: turning and vignette are the engine's comfort options (kept in the player's storage), the height
// moves the eyes up or down.
import { Behaviour, game, storage, ui, world } from "factoria";

const TURNS = ["snap", "smooth", "none"];
const STEP = 0.1;

export default class Settings extends Behaviour {
  onStart() {
    this.height = storage.get("height", 0);
    this.apply();
    ui.on("click", (e) => this.onClick(e.entity.id));
  }

  /** @param {string} id */
  onClick(id) {
    const comfort = game.xr.comfort;
    if (!comfort) return;
    if (id === "turnButton") game.xr.setComfort({ turn: TURNS[(TURNS.indexOf(comfort.turn) + 1) % TURNS.length] });
    else if (id === "vignetteButton") game.xr.setComfort({ vignette: comfort.vignette > 0 ? 0 : 0.6 });
    else if (id === "lowerButton" || id === "higherButton") {
      const by = id === "higherButton" ? STEP : -STEP;
      this.height = Math.round(Math.max(-0.5, Math.min(0.5, this.height + by)) * 10) / 10;
      storage.set("height", this.height);
    } else return;
    this.apply();
  }

  apply() {
    const origin = world.find("player")?.get("XROrigin");
    if (origin) origin.heightOffset = this.height;
    // Without a headset the camera is where the eyes would be.
    const head = world.find("head");
    if (head && game.xr.state === "off") head.position = [0, 1.6 + this.height, 0];
    const comfort = game.xr.comfort;
    if (!comfort) return;
    this.label("turnButton", `Turning: ${comfort.turn}`);
    this.label("vignetteButton", `Vignette: ${comfort.vignette > 0 ? "on" : "off"}`);
    this.label("heightText", `Height ${this.height > 0 ? "+" : ""}${this.height.toFixed(1)} m`);
  }

  /**
   * @param {string} id
   * @param {string} text
   */
  label(id, text) {
    const widget = world.find(id);
    const view = widget?.get("Button") ?? widget?.get("Text");
    if (view) view.text = text;
  }
}
