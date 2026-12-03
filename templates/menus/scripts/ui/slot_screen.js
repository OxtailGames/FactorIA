// @ts-check
// The save / load screen (prefabs/ui/slots.prefab.json) and the small dialog that names a save or asks before a delete
// (prefabs/ui/slot_dialog.prefab.json). Not a behaviour: the pause menu (save and load) and the title screen (load) each build one
// with their MenuStack and call tick() every frame.
//
//   const slots = new Slots();                                 // scripts/slots.js: the records
//   const screen = new SlotScreen(menus, {
//     slots,
//     launch: (data) => startGameFrom(data),                    // load: put the game back from a slot's data -> { ok, message?, hint? }
//     snapshot: () => ({ data: mySave(), chapter: 3, playTime: 3725.5 }),   // save: what goes into the slot
//     cannotSave: () => (cutscene ? "slots.busy" : ""),         // a string-table key saying why saving is not possible now, or ""
//     defaultName: () => i18n.t("level.title"),                 // the name of a save the player left unnamed
//     getPic: () => this.pic,                                   // the picture to keep with a save (capturePic() taken before the menu opened) or null
//   });
//   screen.open("save");  // or "load"
//
// Six rows: the autosave (never a save target) and the five slots, each with its picture, name, chapter and play time. Mouse, touch and
// gamepad all use the same Buttons. Saving a slot opens the dialog with a TextField for the name (the on-screen keyboard of
// scripts/ui/keyboard.js opens by itself for a gamepad player, and its entity is spawned here); Enter or Done saves, Cancel / Escape / B
// goes back. The host's ui.on("cancel") handler returns screen.cancel() first, which closes the dialog and consumes the press (ui_cancel).
// The cloud copies are compared when the screen opens (slots.syncCloud) and the rows are drawn again if one replaced a slot.
// A slot the secret store would not open (slots.peek says "damaged" with `problem`: a lost key or counter, an older file put back,
// another account) shows why in the note under the title (the string table's "slots.problem..." keys). When the cloud holds a copy
// of it (Slots option `cloud`), the row says so and picking it in load mode restores that copy. A slot that opened but whose cloud
// copy is not one this device saw or wrote (slots.peek says `cloudNewer`: usually another device saved later) says "a different copy is in the cloud" on its row:
// picking it asks which copy to use (load mode: the cloud copy replaces this device's; "keep" loads this device's and asks no more
// until the cloud copy changes) or asks before a save overwrites it (the engine copies a save up at once, so the other cloud copy
// would be lost): the screen then saves with { overwriteNewer: true }. A `save` callback of the host gets `overwriteNewer` in its
// second argument and passes it on to slots.write; Slots.write throws without it while the slot has a different cloud copy.
import { ui, i18n, world, scene, render } from "factoria";
import { MenuStack } from "./menu_stack.js";
import OnScreenKeyboard from "./keyboard.js";
import { formatTime } from "../slots.js";

/** The storage.problems reasons that have a note of their own ("slots.problem<Reason>" in the string tables). */
const PROBLEM_NOTES = ["keyLost", "counterLost", "rolledBack", "unavailable", "busy", "notSignedIn", "otherAccount", "damaged"];

export class SlotScreen {
  /**
   * @param {MenuStack} menus the host's panel stack
   * @param {object} opts
   * @param {import("../slots.js").Slots} opts.slots the records
   * @param {(data: any) => { ok: boolean, message?: string, hint?: string }} [opts.launch] load mode: starts playing from a slot's data; not ok = it shows `message` and `hint` on the screen. Without it the screen only saves.
   * @param {() => { data: any, chapter?: number, playTime?: number }} [opts.snapshot] save mode: what goes into the slot (the screen adds the name and the picture). Without it (and without `save`) the screen only loads.
   * @param {(id: number | string, save: { name: string, pic: string | null, overwriteNewer: boolean }) => (import("../slots.js").SlotRecord | null)} [opts.save] save mode, instead of `snapshot`: writes the slot yourself (slots.write(id, save, { overwriteNewer })) and returns the record, or null when the game cannot be saved now
   * @param {() => string} [opts.cannotSave] a string-table key that says why saving is not possible now ("" = it is); the save rows are greyed out and the key is the note under the title
   * @param {() => string} [opts.defaultName] the name offered for a new save (and used when the player clears the field)
   * @param {() => (string | null)} [opts.getPic] the picture to keep with a save (base64 PNG) or null
   */
  constructor(menus, opts) {
    this.menus = menus;
    this.slots = opts.slots;
    this.launch = opts.launch ?? null;
    this.snapshot = opts.snapshot ?? null;
    this.saveSlot = opts.save ?? null;
    this.cannotSave = opts.cannotSave ?? (() => (this.saveSlot || this.snapshot ? "" : "slots.noSave"));
    this.defaultName = opts.defaultName ?? (() => "");
    this.getPic = opts.getPic ?? (() => null);
    /** "save" | "load" */
    this.mode = "load";
    /** The line under the title: a result ("Saved to slot 2."), else why saving is not possible, else nothing. */
    this.message = "";
    /** @type {{ kind: "name" | "delete" | "cloud", id: any, overwrite?: boolean } | null} */
    this.dialog = null;
    /** Runtime textures of the pictures shown, freed before they are drawn again. */
    this.pics = [];
    this.kbWasOpen = false;
    for (const id of ["slots", "slot_dialog"]) {
      const panel = world.spawnPrefab(`prefabs/ui/${id}.prefab.json`);
      panel.id = id; // MenuStack shows panels by id
      panel.active = false;
    }
    // The on-screen keyboard for a gamepad player who names a save (it opens by itself on a TextField).
    world.spawn({ id: "keyboard_host", components: { Script: { path: "scripts/ui/keyboard.js" } } });
    for (const id of this.slots.ALL) {
      ui.on("click", `slot_${id}`, () => this.pick(id));
      ui.on("click", `delete_${id}`, () => this.openDialog("delete", id));
    }
    ui.on("click", "dialog_confirm", () => this.confirm());
    ui.on("click", "dialog_cancel", () => this.decline());
    ui.on("submit", "save_name", () => this.confirm());
    i18n.on("change", () => this.menus.top === "slots" && this.refresh());
  }

  /** Call every frame: remembers whether the on-screen keyboard was open before this frame's presses. */
  tick() {
    this.kbWasOpen = OnScreenKeyboard.isOpen;
  }

  /**
   * The host calls this for Escape / the pad's B: while the dialog is on top it closes it (but not when the on-screen keyboard was open
   * at the start of the frame: that press only closes the keyboard) and returns true, so the host does not also go back.
   */
  cancel() {
    if (!this.dialogOpen) return false;
    if (!this.kbWasOpen) this.closeDialog();
    return true;
  }

  /** True while the dialog is the panel on top. */
  get dialogOpen() {
    return this.menus.top === "slot_dialog";
  }

  /** Shows the screen in mode "save" or "load". */
  open(mode) {
    this.mode = mode;
    this.message = "";
    this.menus.show("slots");
    this.refresh();
    this.focusFirst();
    const generation = scene.generation; // a reload of the same scene counts too
    this.slots
      .syncCloud()
      .then((changed) => {
        if (changed && scene.generation === generation && this.menus.top === "slots") this.refresh(); // the scene may be gone by now
      })
      .catch(() => {});
  }

  focusFirst() {
    let first = "slots_back";
    if (this.mode === "save") {
      if (!this.cannotSave()) first = "slot_1";
    } else {
      const id = this.slots.ALL.find((i) => this.slots.peek(i).status === "used");
      if (id !== undefined) first = `slot_${id}`;
    }
    ui.focus(world.find(first));
  }

  /** Frees the runtime textures (the host calls it when the scene goes). */
  dispose() {
    for (const id of this.slots.ALL) {
      const row = world.find(`pic_${id}`);
      if (row) row.get("Panel").texture = "";
    }
    for (const tex of this.pics) tex.destroy();
    this.pics = [];
  }

  /** Writes the rows from the slots. */
  refresh() {
    this.dispose();
    const reason = this.mode === "save" ? this.cannotSave() : "";
    let damaged = false;
    let newer = false;
    let problem = "";
    for (const id of this.slots.ALL) {
      const p = this.slots.peek(id);
      const auto = id === this.slots.AUTO;
      const button = world.find(`slot_${id}`).get("Button");
      if (p.status === "used") {
        const r = p.record;
        if (p.cloudNewer) newer = true;
        button.text = i18n.t(auto ? (p.cloudNewer ? "slots.usedAutoNewer" : "slots.usedAuto") : p.cloudNewer ? "slots.usedNewer" : "slots.used", {
          n: id,
          name: r.name || i18n.t("slots.unnamed"),
          chapter: r.chapter,
          time: formatTime(r.playTime),
        });
      } else if (p.status === "damaged") {
        button.text = i18n.t(p.cloud ? (auto ? "slots.damagedCloudAuto" : "slots.damagedCloud") : auto ? "slots.damagedAuto" : "slots.damaged", { n: id });
        damaged = true;
        if (p.problem && !problem) problem = p.problem;
      } else {
        button.text = i18n.t(auto ? "slots.emptyAuto" : "slots.empty", { n: id });
      }
      button.interactable = this.mode === "save" ? !auto && !reason : p.status === "used" || (p.status === "damaged" && p.cloud === true);
      world.find(`delete_${id}`).get("Button").interactable = p.status !== "empty";
      const pic = world.find(`pic_${id}`).get("Panel");
      if (p.status === "used" && p.record.pic) {
        try {
          const tex = render.textureFromPNG(p.record.pic);
          this.pics.push(tex);
          pic.texture = tex.id;
          pic.color = [1, 1, 1, 1];
        } catch (e) {
          console.warn(`slots: the picture of slot ${id} is not an image: ${e.message}`);
          pic.color = [0.08, 0.09, 0.12, 1];
        }
      } else pic.color = [0.08, 0.09, 0.12, 1];
    }
    world.find("slots_title").get("Text").text = i18n.t(this.mode === "save" ? "slots.titleSave" : "slots.titleLoad");
    const problemKey = PROBLEM_NOTES.includes(problem) ? `slots.problem${problem[0].toUpperCase()}${problem.slice(1)}` : "slots.damagedNote";
    const note = this.message || (reason ? i18n.t(reason) : damaged ? i18n.t(problemKey) : newer ? i18n.t("slots.cloudNewerNote") : "");
    world.find("slots_note").get("Text").text = note;
  }

  pick(id) {
    const p = this.slots.peek(id);
    if (this.mode === "load") {
      if (p.status === "damaged" && p.cloud) {
        this.restore(id);
        return;
      }
      if (p.status !== "used") return;
      if (p.cloudNewer) {
        this.openDialog("cloud", id);
        return;
      }
      this.dispose();
      const r = this.launch ? this.launch(p.record.data) : { ok: false, message: "this screen has no launch()", hint: "pass launch to the SlotScreen" };
      if (!r.ok) {
        this.message = `${r.message}. ${r.hint ?? ""}`;
        this.refresh();
      }
      return;
    }
    if (id === this.slots.AUTO || this.cannotSave()) return;
    this.openDialog(this.slots.cloudNewer.has(id) ? "cloud" : "name", id); // (an empty slot whose cloud copy was not restored yet counts too)
  }

  /** Brings back the cloud copy of slot `id` (`force`: over a slot that opened fine), then draws the rows again (unless the scene or the panel is gone by then). */
  restore(id, force = false) {
    const generation = scene.generation;
    this.slots.restoreFromCloud(id, force ? { force: true } : undefined).then((r) => {
      if (scene.generation !== generation || this.menus.top !== "slots") return;
      this.message = r.ok ? i18n.t("slots.restored", { n: id }) : i18n.t("slots.restoreFailed", { n: id, reason: r.reason });
      this.refresh();
    });
  }

  /** Writes slot `id`; null when the game cannot be saved now. */
  write(id, typed, overwriteNewer = false) {
    if (this.cannotSave()) return null;
    const name = typed.trim() || this.defaultName();
    const pic = this.getPic();
    if (this.saveSlot) return this.saveSlot(id, { name, pic, overwriteNewer });
    if (!this.snapshot) return null;
    return this.slots.write(id, { ...this.snapshot(), name, pic }, { overwriteNewer });
  }

  openDialog(kind, id) {
    this.dialog = { kind, id };
    const name = world.find("save_name");
    const field = name.get("TextField");
    // A Button with a `key` is written from the string table every frame: the labels are keys, not text.
    const confirmButton = world.find("dialog_confirm").get("Button");
    const cancel = world.find("dialog_cancel").get("Button");
    cancel.key = "slots.cancel";
    if (kind === "cloud") {
      world.find("dialog_title").get("Text").text = id === this.slots.AUTO ? i18n.t("slots.cloudNewerTitleAuto") : i18n.t("slots.cloudNewerTitle", { n: id });
      confirmButton.key = this.mode === "save" ? "slots.confirmOverwrite" : "slots.confirmUseCloud";
      if (this.mode === "load") cancel.key = "slots.keepLocal";
    } else if (kind === "name") {
      const p = this.slots.peek(id);
      field.text = p.status === "used" ? p.record.name : this.defaultName();
      world.find("dialog_title").get("Text").text = i18n.t("slots.nameTitle", { n: id });
      confirmButton.key = "slots.confirmSave";
    } else {
      world.find("dialog_title").get("Text").text = i18n.t("slots.deleteTitle", { n: id === this.slots.AUTO ? i18n.t("slots.autoName") : id });
      confirmButton.key = "slots.confirmDelete";
    }
    this.menus.show("slot_dialog");
    name.active = kind === "name";
    ui.focus(world.find(kind === "name" ? "save_name" : "dialog_cancel")); // a destructive choice starts on Cancel
  }

  /** The Cancel button: in load mode the "different copy in the cloud" question's other answer is to keep this device's copy. */
  decline() {
    const d = this.dialog;
    if (d && d.kind === "cloud" && this.mode === "load") this.slots.keepLocal(d.id);
    this.closeDialog();
  }

  closeDialog() {
    this.dialog = null;
    this.menus.back(); // gives the focus back to the button that opened the dialog
    this.refresh();
  }

  confirm() {
    const d = this.dialog;
    if (!d || this.menus.top !== "slot_dialog") return;
    if (d.kind === "cloud") {
      if (this.mode === "load") {
        this.closeDialog();
        this.restore(d.id, true);
        return;
      }
      this.menus.back(); // the player chose to overwrite the cloud copy: the name dialog follows
      this.openDialog("name", d.id);
      this.dialog.overwrite = true;
      return;
    }
    if (d.kind === "name") {
      let record = null;
      let failure = "";
      let retry = true;
      try {
        record = this.write(d.id, world.find("save_name").get("TextField").text, d.overwrite === true);
      } catch (e) {
        failure = e.message;
        retry = !["keyLost", "counterLost", "rolledBack", "otherAccount", "damaged"].includes(e.reason); // a secret store that lost its key or counter, or another account: trying again changes nothing
        // the secret store refused the write, or the slot has to be compared first: the log has the developer's message, the screen a text for the player
        console.warn(`slot screen: slot ${JSON.stringify(d.id)} was not saved: ${e.message}`);
      }
      this.message = failure ? i18n.t(retry ? "slots.saveFailed" : "slots.saveFailedNoRetry", { n: d.id }) : record ? i18n.t("slots.saved", { n: d.id }) : i18n.t(this.cannotSave() || "slots.busy");
    } else {
      this.slots.remove(d.id);
      this.message = "";
    }
    this.closeDialog();
    if (d.kind === "name") ui.focus(world.find(`slot_${d.id}`));
    else this.focusFirst();
  }
}
