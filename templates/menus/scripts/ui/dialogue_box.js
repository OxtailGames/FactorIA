// @ts-check
// The dialogue box of a conversation run by a DialogueRunner (docs/DIALOGUE.md): put this behaviour on one entity of every scene
// that has conversations. It listens to the game events of the runner ("dialogue.line", "dialogue.choices", "dialogue.ended"), so the
// document decides what is said and the box only shows it:
//  - a line: the speaker and the text, revealed at the player's text speed (settings.textSpeed, characters per second) and all at
//    once when the speed is 0 or the system asks for reduced motion (game.accessibility.reduceMotion). The Continue button (Enter,
//    Space, the pad's A, a click or a tap) first completes the text and, pressed again, advances the conversation.
//  - the choices: a button per option, in the order of the document; an option the document disables is greyed out with its reason
//    under it and the focus skips it; the arrows, the pad and touch pick one. Choosing sends dialogue.choose.
//  - the voice: the clip the line names (event.voice, empty when there is none) plays with the line and stops when the player
//    advances, chooses or the conversation ends.
//  - read aloud: with the "read menus aloud" option on (settings.readAloud) each line is said with the system's speech, and the
//    focused choice by readMenusAloud(); change what is said by overriding describeLine(line).
//  - the box closes (its panel is destroyed) on "dialogue.ended" of the runner it shows. When the conversation ended with an error
//    (reason "error") the box shows the event's message instead and closes with the Continue button.
//  - a choice list whose options are all disabled still shows them with their reasons, and a line that says so ("dialogueBox.noChoices").
// `runner` limits the box to one DialogueRunner entity (its id); empty listens to every runner.
import { Behaviour, world, ui, audio, game, dialogue, i18n, time } from "factoria";
import * as settings from "../settings.js";
import { readMenusAloud } from "./read_aloud.js";

const REASON_COLOR = "#ff8a80";
const COLOR_CHOICE = [0.18, 0.26, 0.38, 1];
const COLOR_DISABLED = [0.14, 0.16, 0.2, 1];

export default class DialogueBox extends Behaviour {
  /** The DialogueRunner entity this box shows (its id); empty: every runner. */
  runner = "";
  /** The box's prefab, when the game keeps its own copy. */
  prefab = "prefabs/ui/dialogue_box.prefab.json";
  /** Draw the line with rich text (Text.markup: [b], [c:colour]). */
  markup = false;

  /** The dialogue calls the box makes: a game (or a test) can put its own here. */
  api = dialogue;

  /** The typewriter runs on the real frame time, also while the game is paused or slowed (a pause menu over a conversation). */
  runWhilePaused = true;

  onStart() {
    this.root = null;
    this.parts = null; // the entities of the open box, found once under `root` (a closed box's ids may still exist until the frame ends)
    this.rows = [];
    this.buttons = [];
    this.full = "";
    this.elapsed = 0;
    this.revealing = false;
    this.voice = null;
    this.stage = "none"; // "line" | "choices" | "error" | "none": what a click on the box means now
    this.source = ""; // the id of the runner whose event is on screen: the calls go to it
    readMenusAloud();
    this.offs = [
      this.on("dialogue.line", (d) => this.#line(d)),
      this.on("dialogue.choices", (d) => this.#choices(d)),
      this.on("dialogue.ended", (d) => this.#ended(d)),
      // A click that arrives after the box closed does nothing.
      ui.on("click", (e) => this.#click(e.id)),
    ];
  }

  onUpdate() {
    if (!this.revealing || !this.parts) return;
    this.elapsed += time.unscaledDt;
    const n = settings.revealedCharacters(this.elapsed);
    if (n < 0 || n >= this.visibleLength) this.#complete();
    else this.parts.text.get("Text").visibleCharacters = n;
  }

  onDestroy() {
    for (const off of this.offs ?? []) if (typeof off === "function") off();
    this.offs = [];
    this.close();
  }

  /** True while the box is on screen. */
  get isOpen() {
    return !!this.root && this.root.alive;
  }

  /** What is said aloud for a line (the read-aloud option); "" says nothing. */
  describeLine(line) {
    return line.speaker ? `${line.speaker}: ${line.text}` : line.text;
  }

  /** Closes the box: its panel goes and the voice stops. Safe to call twice; the conversation itself goes on (dialogue.stop ends it). */
  close() {
    this.#stopVoice();
    this.revealing = false;
    this.#clearRows();
    if (this.root && this.root.alive) this.root.destroy();
    this.root = null;
    this.parts = null;
    this.stage = "none";
    this.source = "";
  }

  /** @param {any} d */
  #mine(d) {
    return !this.runner || d?.entity === this.runner;
  }

  /** @param {any} d */
  #ended(d) {
    if (!this.#mine(d)) return;
    if (this.isOpen && this.source && d?.entity !== this.source) return; // another runner's conversation ended: this one goes on
    if (d?.reason === "error") return this.#error(d);
    this.close();
  }

  /** A conversation that failed while it ran: the box says why, and Continue closes it. @param {any} d */
  #error(d) {
    this.#open();
    this.#stopVoice();
    this.stage = "error";
    this.source = d.entity ?? "";
    this.revealing = false;
    this.#clearRows();
    const p = /** @type {any} */ (this.parts);
    p.choices.active = false;
    p.speaker.active = false;
    const text = p.text.get("Text");
    text.markup = false; // the message is not markup
    text.text = String(d.message || "The conversation stopped because of an error.");
    text.visibleCharacters = -1;
    p.next.active = true;
    ui.focus(p.next);
  }

  #open() {
    if (this.isOpen) return;
    this.root = world.spawnPrefab(this.prefab);
    this.root.id = "dialogue_box";
    // Found under the new root: a box closed in this same step has panels with the same ids that are destroyed at the end of the frame.
    const under = (id) => {
      const stack = [this.root];
      while (stack.length) {
        const e = stack.pop();
        if (e.id === id) return e;
        stack.push(...e.children);
      }
      return null;
    };
    this.parts = { speaker: under("dialogue_speaker"), text: under("dialogue_text"), choices: under("dialogue_choices"), next: under("dialogue_next") };
  }

  /** @param {any} d */
  #line(d) {
    if (!this.#mine(d)) return;
    this.#open();
    this.#stopVoice();
    this.stage = "line";
    this.source = d.entity ?? "";
    this.#clearRows();
    const p = /** @type {any} */ (this.parts);
    p.choices.active = false;
    p.speaker.get("Text").text = d.speaker || "";
    p.speaker.active = !!d.speaker;
    const text = p.text;
    text.get("Text").markup = this.markup;
    text.get("Text").text = d.text || "";
    this.full = d.text || "";
    this.visibleLength = visibleLength(this.full, this.markup);
    this.elapsed = 0;
    const instant = game.accessibility.reduceMotion || settings.revealedCharacters(0) < 0;
    this.revealing = !instant && this.visibleLength > 0;
    text.get("Text").visibleCharacters = this.revealing ? 0 : -1;
    const next = p.next;
    next.active = true;
    ui.focus(next);
    if (d.voice) this.voice = audio.play(d.voice);
    if (settings.load().readAloud) ui.speak(this.describeLine(d));
  }

  /** @param {any} d */
  #choices(d) {
    if (!this.#mine(d)) return;
    this.#open();
    this.#stopVoice();
    this.stage = "choices";
    this.source = d.entity ?? "";
    this.revealing = false;
    this.#clearRows();
    const p = /** @type {any} */ (this.parts);
    const parent = p.choices;
    parent.active = true;
    p.next.active = false;
    let first = true;
    for (const choice of d.choices ?? []) {
      const enabled = choice.enabled !== false;
      const row = world.spawn(
        { id: `dialogue_row_${choice.index}`, components: { Panel: { layer: 261, color: [0, 0, 0, 0], layout: "column", align: "start", spacing: 2, padding: [0, 0, 0, 0], fit: true } } },
        { parent },
      );
      world.spawn(
        {
          id: `dialogue_choice_${choice.index}`,
          components: {
            Button: {
              text: choice.text,
              size: [832, 40],
              autoSize: true,
              maxWidth: 810,
              autoShrink: true,
              minFontSize: 10,
              maxTextScale: 1.25,
              markup: this.markup,
              layer: 262,
              interactable: enabled,
              color: enabled ? COLOR_CHOICE : COLOR_DISABLED,
              autoFocus: enabled && first,
            },
          },
        },
        { parent: row },
      );
      if (enabled) first = false;
      this.buttons.push(row.children[0]);
      if (!enabled && choice.reason)
        world.spawn(
          {
            id: `dialogue_choice_${choice.index}_reason`,
            components: { Text: { text: `[c:${REASON_COLOR}]${choice.reason}[/c]`, fontSize: 18, space: "screen", align: "start", maxWidth: 810, maxTextScale: 1.25, markup: true, color: [0.75, 0.8, 0.9, 1], layer: 261 } },
          },
          { parent: row },
        );
      this.rows.push(row);
    }
    const choices = d.choices ?? [];
    if (choices.length > 0 && choices.every((c) => c.enabled === false)) {
      // Nothing can be picked: say so, so the player does not take the box for frozen (the reasons are above).
      const note = world.spawn(
        {
          id: "dialogue_choices_none",
          components: { Text: { text: i18n.t("dialogueBox.noChoices"), fontSize: 18, space: "screen", align: "start", maxWidth: 810, maxTextScale: 1.25, color: [0.75, 0.8, 0.9, 1], layer: 261 } },
        },
        { parent },
      );
      this.rows.push(note);
    }
    const target = this.buttons.find((b) => b.get("Button").interactable);
    if (target) ui.focus(target);
  }

  #complete() {
    this.revealing = false;
    if (this.parts) this.parts.text.get("Text").visibleCharacters = -1;
  }

  #stopVoice() {
    if (this.voice !== null) audio.stop(this.voice);
    this.voice = null;
  }

  #clearRows() {
    for (const row of this.rows) {
      if (!row.alive) continue;
      row.active = false; // destroy() happens at the end of the frame: until then the old rows must not take room in the layout
      row.destroy();
    }
    this.rows = [];
    this.buttons = [];
  }

  /** @param {string} id */
  #click(id) {
    if (!this.isOpen || typeof id !== "string") return;
    const entity = this.source || undefined;
    if (this.stage === "error" && id === "dialogue_next") {
      this.close();
    } else if (this.stage === "line" && id === "dialogue_next") {
      if (this.revealing) return this.#complete(); // the first press shows the whole line
      this.#stopVoice();
      this.stage = "none"; // a second click before the runner answers must not advance (or choose) twice
      this.api.advance(entity);
    } else if (this.stage === "choices" && id.startsWith("dialogue_choice_")) {
      const button = this.buttons.find((b) => b.alive && b.id === id);
      if (!button?.get("Button")?.interactable) return;
      this.#stopVoice();
      this.stage = "none";
      this.api.choose(Number(id.slice("dialogue_choice_".length)), entity);
    }
  }
}

/**
 * How many characters of `text` the typewriter reveals (Text.visibleCharacters counts them, docs/TEXT.md): with markup the tags
 * are not characters and an [icon:name] is one. Counted in code points, which is never fewer than the engine's clusters.
 * @param {string} text
 * @param {boolean} markup
 */
function visibleLength(text, markup) {
  const plain = markup ? text.replace(/\[\[/g, "\u0001").replace(/\[icon:[^\]]*\]/g, "\u0001").replace(/\[\/?(?:b|i|c(?::[^\]]*)?)\]/g, "") : text;
  return Array.from(plain).length;
}
