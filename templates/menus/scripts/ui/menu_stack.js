// @ts-check
// A stack of menu panels. show(id) puts a panel over the current one, back() returns to the previous panel and gives the
// focus back to the widget that had it, replace(id) swaps the top one. Panels are entities shown and hidden with `active`;
// the first widget with autoFocus in a panel that appears takes the focus by itself (docs: UI focus rules).
//
// Motion (docs/menus/MENUS_HOW.md, "Motion and screen transitions"): every panel the stack shows gets a UiMotion, and its buttons and rows get the feedback
// of a preset family, "subtle" (the default), "bouncy" or "none" (nothing moves: the panels switch at once, as before).
// A push, a pop and a replace play a transition between the two panels: "fade", "slideLeft", "slideRight", "slideUp",
// "scale" or "none". The pointer and the navigation are blocked while it plays; back() during one finishes it first.
// Reduce motion (feel.reduceMotion) turns every transition into a short fade.
// A transition sets the appear of the panel that comes in and the leave of the one that goes out (the other fields of their
// UiMotion stay); show() and replace() of a panel that does not exist throw.
import { Behaviour, world, ui, feel, time } from "factoria";

/** The presets of a family: `widget` goes on every Button, Toggle, Slider and TextField of a panel, `row` on the direct
 *  children of a panel (they appear one after the other), `transition` is the stack's default transition. */
const FAMILIES = {
  subtle: {
    transition: "fade",
    duration: 0.18,
    widget: { hover: "scale", hoverAmount: 0.03, press: "scale", pressAmount: 0.04, focus: "scale", focusAmount: 0.03 },
    row: { appear: "fade", appearDuration: 0.18 },
    stagger: 0.03,
  },
  bouncy: {
    transition: "scale",
    duration: 0.28,
    widget: { hover: "pop", hoverAmount: 0.08, press: "scale", pressAmount: 0.08, focus: "pulse", focusAmount: 0.06 },
    row: { appear: "slideUp", appearDuration: 0.28, appearEasing: "backOut", appearAmount: 24 },
    stagger: 0.05,
  },
  none: null,
};

/** The transition names, for the error message. */
const TRANSITIONS = ["fade", "slideLeft", "slideRight", "slideUp", "scale", "none"];
// How a pop reverses a push: the panel that comes back arrives from where the one that left went.
const REVERSE = { slideLeft: "slideRight", slideRight: "slideLeft", slideUp: "slideDown" };
const WIDGETS = ["Button", "Toggle", "Slider", "TextField"];
const ROWS = [...WIDGETS, "ScrollList", "Text"];
const BLOCKER = "menu_transition";
/** Seconds after a transition's end at which the engine removes its blocker anyway, if its script never ended it. */
const BLOCKER_MARGIN = 0.25;
/** The stacks that play a transition, by the token their blocker carries (each blocker finishes its own stack). */
const PLAYING = new Map();
let nextToken = 1;

/** @param {any} e @param {string[]} kinds */
function hasAny(e, kinds) {
  return kinds.some((k) => e.has(k));
}

export class MenuStack {
  /** True while a panel captures input for itself (options: "press a key"): back() does nothing then. */
  static busy = false;
  /** The preset family of every stack built after this is set: "subtle" (default), "bouncy" or "none". */
  static motion = "subtle";
  /** The transition of every stack built after this is set; null = the family's own ("fade" for subtle, "scale" for bouncy). */
  static transition = null;
  /** The path of this file in the project: the blocker of a transition runs it. Set it when a game moves the file. */
  static scriptPath = "scripts/ui/menu_stack.js";

  /**
   * @param {string | null} root the panel that is always there (the main menu), or null (gameplay: nothing open)
   * @param {{ motion?: "subtle" | "bouncy" | "none", transition?: string | null }} [options] this stack's family and
   *   default transition; omitted = MenuStack.motion and MenuStack.transition
   */
  constructor(root, options = {}) {
    MenuStack.busy = false; // a new scene builds a new stack: a flag a scene that went left on must not block the next one
    const motion = options.motion ?? MenuStack.motion;
    if (!(motion in FAMILIES)) {
      throw new Error(`MenuStack motion must be "subtle", "bouncy" or "none", e.g. new MenuStack("main_menu", { motion: "bouncy" }), but got ${JSON.stringify(motion)}`);
    }
    this.motion = motion;
    this.family = FAMILIES[motion];
    this.transition = this.checkTransition(options.transition ?? MenuStack.transition ?? (this.family ? this.family.transition : "none"));
    this.root = root;
    /** @type {Array<{ id: string, focus: any }>} */
    this.open = root ? [{ id: root, focus: null }] : [];
    /** The transition that plays now: the panel that leaves, the focus to restore, its blocker and the token of the blocker. */
    this.playing = /** @type {{ out: any, focus: any, blocker: any, token: number } | null} */ (null);
    if (root) this.dress(world.find(root));
  }

  /** Id of the panel on top, or null when nothing is open. */
  get top() {
    return this.open.length ? this.open[this.open.length - 1].id : null;
  }

  /** True while a transition plays: the pointer and the navigation do nothing. */
  get transitioning() {
    // A blocker that is gone (its scene left, the engine removed it) ends the transition: the input never stays blocked.
    if (this.playing && !(this.playing.blocker && this.playing.blocker.alive)) this.finish(true);
    return this.playing !== null;
  }

  /** @param {string} name */
  checkTransition(name) {
    if (!TRANSITIONS.includes(name)) {
      throw new Error(`unknown menu transition ${JSON.stringify(name)}; use one of ${TRANSITIONS.map((t) => `"${t}"`).join(", ")}, e.g. menus.show("options", { transition: "slideLeft" })`);
    }
    return name;
  }

  /** Gives a panel its UiMotion and its buttons and rows the family's presets (once: what a game already put on one stays). */
  dress(/** @type {any} */ panel) {
    if (!panel || !this.family) return;
    if (!panel.has("UiMotion")) panel.add("UiMotion", { stagger: this.family.stagger });
    const walk = (/** @type {any} */ e, /** @type {boolean} */ direct) => {
      for (const c of e.children) {
        if (!c.has("UiMotion")) {
          if (hasAny(c, WIDGETS)) c.add("UiMotion", { ...this.family.widget, ...(direct ? this.family.row : {}) });
          else if (direct && hasAny(c, ROWS)) c.add("UiMotion", { ...this.family.row });
        }
        walk(c, false);
      }
    };
    walk(panel, true);
  }

  /** The transition and duration of this call, after reduce motion. @param {{ transition?: string, duration?: number } | undefined} o */
  plan(o) {
    let name = o && o.transition !== undefined ? this.checkTransition(o.transition) : this.transition;
    let duration = o && typeof o.duration === "number" ? Math.max(0, o.duration) : this.family ? this.family.duration : 0;
    if (!this.family && !(o && o.transition !== undefined)) name = "none";
    if (name !== "none" && feel.reduceMotion) {
      name = "fade";
      duration = Math.min(duration, 0.12);
    }
    if (duration <= 0) name = "none";
    return { name, duration };
  }

  /** Shows panel `id` over the current one, with a transition. @param {string} id @param {{ transition?: string, duration?: number }} [options] */
  show(id, options) {
    this.push(id, options, false);
  }

  /** Swaps the top panel for `id` (the root stays under it). @param {string} id @param {{ transition?: string, duration?: number }} [options] */
  replace(id, options) {
    this.push(id, options, true);
  }

  /** @param {string} id @param {{ transition?: string, duration?: number } | undefined} options @param {boolean} swap */
  push(id, options, swap) {
    const into = world.find(id);
    if (!into) {
      throw new Error(`MenuStack.${swap ? "replace" : "show"}(${JSON.stringify(id)}): no entity with id ${JSON.stringify(id)}; panels are found by entity id (see scenes/menu.scene.json)`);
    }
    const plan = this.plan(options); // a bad call throws before it changes anything, also during a transition
    this.finish(); // a call during a transition finishes it first
    const below = this.open[this.open.length - 1];
    const out = below ? world.find(below.id) : null;
    if (below) below.focus = ui.focused;
    if (swap && below && !(this.root && this.open.length === 1)) this.open.pop();
    this.open.push({ id, focus: null });
    this.dress(into);
    this.start(out, into, plan, plan.name, false, below ? below.focus : null);
  }

  /** Closes the top panel (never the root). Returns false when there was nothing to close. @param {{ transition?: string, duration?: number }} [options] */
  back(options) {
    if (MenuStack.busy || this.open.length === 0 || (this.root && this.open.length === 1)) return false;
    const plan = this.plan(options); // a bad transition name throws before the stack changes
    this.finish(); // back during a transition: it ends now, then the panel closes
    const out = world.find(this.open.pop().id);
    const below = this.open[this.open.length - 1];
    const into = below ? world.find(below.id) : null;
    if (into) this.dress(into);
    this.start(out, into, plan, REVERSE[plan.name] || plan.name, true, below ? below.focus : null);
    return true;
  }

  /** Closes every panel but the root (at once, with no transition). Does nothing while MenuStack.busy, like back(). */
  closeAll() {
    if (MenuStack.busy) return;
    this.finish();
    while (this.open.length > (this.root ? 1 : 0)) {
      const gone = world.find(this.open.pop().id);
      if (gone) gone.active = false; // a panel that no longer exists (its scene left) is skipped
    }
    const below = this.open[this.open.length - 1];
    const panel = below ? world.find(below.id) : null;
    if (panel) {
      panel.active = true;
      if (below.focus && below.focus.alive) ui.focus(below.focus);
    }
  }

  /** Ends the transition that plays: the panel that left is hidden, the focus is restored, the input is back.
   *  @param {boolean} [blockerGone] true when the blocker is already gone or going (nothing to destroy) */
  finish(blockerGone = false) {
    const p = this.playing;
    if (!p) return;
    this.playing = null;
    PLAYING.delete(p.token);
    if (!blockerGone && p.blocker && p.blocker.alive) p.blocker.destroy();
    if (p.out && p.out.alive) {
      p.out.active = false;
      if (p.out.has("UiMotion")) p.out.set("UiMotion", { leaving: false });
    }
    if (p.focus && p.focus.alive) ui.focus(p.focus);
  }

  /** @param {any} out @param {any} into @param {{ duration: number }} plan @param {string} name @param {boolean} popping @param {any} focus */
  start(out, into, plan, name, popping, focus) {
    if (name === "none") {
      if (out) out.active = false;
      if (into) into.active = true;
      if (popping && focus && focus.alive) ui.focus(focus);
      return;
    }
    const preset = name === "scale" ? "pop" : name;
    if (out) {
      if (!out.has("UiMotion")) out.add("UiMotion");
      out.set("UiMotion", { leave: preset, leaveDuration: plan.duration, leaveAmount: 0, leaveEasing: "", leaveDelay: 0, onLeave: "hide", leaving: true });
    }
    if (into) {
      if (!into.has("UiMotion")) into.add("UiMotion");
      into.set("UiMotion", { appear: preset, appearDuration: plan.duration, appearAmount: 0, appearEasing: "", appearDelay: 0 });
      into.active = true;
    }
    // The blocker is an empty modal panel above everything: only widgets inside it get the pointer and the navigation. Its
    // script ends the transition after the real seconds of `plan`; if that script does not run (a game moved this file and
    // did not set MenuStack.scriptPath), its UiMotion removes the blocker a margin later and the stack sees it gone.
    const token = nextToken++;
    const blocker = world.spawn(
      {
        id: `${BLOCKER}_${token}`,
        components: {
          Panel: { size: [8, 8], layer: 100000, color: [0, 0, 0, 0], modal: true },
          Script: { path: MenuStack.scriptPath },
          UiMotion: { leave: "fade", leaveDuration: plan.duration + BLOCKER_MARGIN, onLeave: "destroy", leaving: true },
        },
      },
      { props: { seconds: plan.duration, token } },
    );
    this.playing = { out, focus: popping ? focus : null, blocker, token };
    PLAYING.set(token, this);
  }
}

/** The script of the blocker entity: it counts the real seconds of the transition and ends it (finish() restores the focus). */
export default class MenuTransition extends Behaviour {
  runWhilePaused = true;
  seconds = 0.2;
  token = 0;
  elapsed = 0;

  onUpdate() {
    this.elapsed += time.unscaledDt;
    if (this.elapsed >= this.seconds) {
      const stack = PLAYING.get(this.token);
      if (stack) stack.finish();
      else this.entity.destroy();
    }
  }

  /** The blocker goes (its scene left, or the engine removed it): the stack that waited for it is done. */
  onDestroy() {
    const stack = PLAYING.get(this.token);
    if (stack) stack.finish(true);
  }
}
