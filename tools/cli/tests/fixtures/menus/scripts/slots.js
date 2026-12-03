// @ts-check
// Save slots: named slots and an autosave in `storage`, each a string of JSON text and, when the player is signed in to a store,
// a copy in the cloud under the same key. A slot holds a RECORD:
//
//   { "version": 2, "counter": 7, "name": "Before the cellar", "chapter": 3, "playTime": 3725.5, "pic": "<base64 PNG>" | null, "data": <the game's save> }
//
// `data` is whatever the game saves (any JSON); the rest is what the slot screen (scripts/ui/slot_screen.js) shows without opening
// the slot. `counter` goes up by one on every save (the wall clock is never read): when a cloud copy and a local one differ, the
// higher counter wins (syncCloud). A text that is not a record (no "data" field) is read as a bare save: a record without a
// name, picture or counter, so a game can start with plain saves and move to slots later.
//
// VERSION. `version` (an option, a whole number, default 0) is the layout of `data` that this build of the game writes; every record
// carries the version it was written with. When a slot is read, `upgrade(data, fromVersion)` gets the data and the version in the
// record (a bare save and a record from before this field count as version 0) and returns the data in the newest layout. Change
// `version` whenever the layout of `data` changes, and let `upgrade` step an old save forward:
//
//   upgrade: (data, from) => { if (from < 1) data = { ...data, gold: data.coins ?? 0 }; if (from < 2) data = addInventory(data); return { ok: true, data }; }
//
// A record written by a NEWER build (its version is higher than `version`) is not guessed at: the slot is "damaged" with a hint to
// update the game. `upgrade` is called for every read, also when the record is already at `version`; it must leave such data as it is.
//
// ENCRYPTION. `encrypt: true` seals the slot files (storage.set(key, text, { encrypt: true }): ChaCha20-Poly1305, so a text editor
// shows nothing and a changed byte makes the save unreadable instead of loading edited gold). It needs the project's secret
// (`factoria call project.create_storage_secret`, once) and it is tamper-evidence, not secrecy: the secret ships with the game
// (docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves"). The counter and last-slot keys and the cloud copies stay plain text.
// A slot that was saved before `encrypt` was turned on is still read, and is sealed the next time it is written. That also means
// a player can delete a sealed slot file and write a plain one by hand, and it loads: `requireEncrypted: true` (it needs `encrypt`)
// closes that, a slot that is not sealed is "damaged" (the player can delete it). Turn it on for a new game, or once your players'
// saves are sealed (a game that already shipped plain saves would show them all as damaged).
//
// ROLLBACK. With `encrypt` (and without `cloud`) every slot file is also written with `rollback: true` (the secret store counts the
// saves of each key, so an older copy of a slot file put back by hand or by a restored backup is refused instead of loaded).
// `rollback: false` turns that off. With `cloud` it is off by default: the counter lives in each device's store, so a newer save that
// another device made would be refused here as an older copy (`rollback: true` asks for it anyway). A slot the secret store would not open (a lost key or counter, an older copy, a store that does not answer, another account)
// is not hidden: peek() says "damaged" with the reason (`problem`, a storage.problems reason) and the screen shows it.
//
// CLOUD. `cloud: true` (it needs `encrypt`) writes the slot files bound to the platform account (storage.set(key, text, { cloud: true }))
// and the engine copies each file to the player's cloud: another device of the same account opens it, a file from another account
// does not. The account id is not a secret: this binds a save to an account, it does not hide it from its owner (docs/scripting/
// SCRIPTING_UI_SCENES.md, "Encrypted saves"). Then this class uploads no plain copy of its own, and syncCloud() restores the slots
// that are empty here; for a slot that has a save here it reads the cloud copy (storage.peekCloud, nothing changes) and, when that
// copy's record counter is higher, marks the slot: peek() then says `cloudNewer: true` and the slot screen offers the newer copy.
// The engine copies a save up the moment it is written, so a device that saves over such a slot WITHOUT the player choosing would
// replace the newer cloud copy: the screen asks first, and restoreFromCloud(id, { force: true }) brings the newer one here. A slot
// that failed to open and has a cloud copy is restored by restoreFromCloud(id) (the slot screen calls it when the player picks that
// slot: the cloud copy may be older than what the player expects). Nobody signed in: the slot is written for this device only.
//
//   const slots = new Slots({ version: 2, encrypt: true, upgrade: migrate, describe: (data) => ({ chapter: data.chapter, playTime: data.playTime }) });
//   slots.write(1, { name: "Before the cellar", data: mySave, chapter: 3, playTime: 3725.5, pic: capturePic() });
//   const p = slots.peek(1);                  // { status: "used", record } | { status: "empty" } | { status: "damaged", reason, hint }
//   if (p.status === "used") load(p.record.data);
//   await slots.syncCloud();                  // when the slot screen opens, and again when the game starts
//
// The game decides WHEN it may save (a cut-scene or a loading screen may not) and what is in `data`; this file never looks inside it
// except through `upgrade` (migrates an older save when it is read) and `describe` (chapter and play time of a bare save).
import { storage, platform, render } from "factoria";

/** Size of the picture kept with a slot (16:9, a few KB as PNG). */
export const PIC = Object.freeze({ width: 192, height: 108 });

/** "h:mm:ss" for a number of seconds. */
export function formatTime(seconds) {
  const s = Math.max(0, Math.floor(Number(seconds) || 0));
  const pad = (n) => String(n).padStart(2, "0");
  return `${Math.floor(s / 3600)}:${pad(Math.floor(s / 60) % 60)}:${pad(s % 60)}`;
}

/**
 * A picture of the game as the player sees it (render.captureTexture), as base64 PNG, or null when nothing real can be drawn (a
 * headless run has no graphics). Take it before a menu covers the game.
 * @param {{ width: number, height: number }} [size]
 */
export function capturePic(size = PIC) {
  try {
    const tex = render.captureTexture({ width: size.width, height: size.height });
    const png = tex.placeholder ? null : tex.toPNG();
    tex.destroy();
    return png;
  } catch (e) {
    console.warn(`slots: no picture for the slot: ${e.message}`);
    return null;
  }
}

/**
 * @typedef {{ version: number, counter: number, name: string, chapter: number, playTime: number, pic: string | null, data: any }} SlotRecord
 * @typedef {{ ok: true, data: any } | { ok: false, message: string, hint?: string }} Upgraded
 */

export class Slots {
  /**
   * @param {object} [options]
   * @param {Array<number | string>} [options.ids] the manual slots, default 1 to 5. The slot screen's prefab has a row for each of 1..5 and "auto".
   * @param {string | null} [options.auto] id of the autosave slot ("auto"); null = no autosave
   * @param {string} [options.keyPrefix] storage (and cloud) key of slot N is `${keyPrefix}${N}`, "slot1"; the autosave is `${keyPrefix}_${auto}`
   * @param {string} [options.counterKey] storage key of the highest counter handed out
   * @param {string} [options.lastKey] storage key of the id of the slot saved last (for a "Continue" button)
   * @param {number} [options.version] the layout of `data` this build writes (a whole number, default 0); stored in every record and given to `upgrade`
   * @param {boolean} [options.encrypt] seal the slot files with the project's storage secret (default false)
   * @param {boolean} [options.rollback] with `encrypt`: number every write in the secret store so an older file is refused (default true, or false with `cloud`: the counter is per device)
   * @param {boolean} [options.cloud] with `encrypt`: bind the slot files to the signed-in platform account and let the engine copy them to the cloud (default false)
   * @param {boolean} [options.requireEncrypted] with `encrypt`: a slot that is not sealed is "damaged" instead of read (default false, so saves written before `encrypt` was turned on still load)
   * @param {(data: any, fromVersion: number) => Upgraded} [options.upgrade] migrates the data of a slot to the newest layout when it is read, knowing the version it was written with (0 for a bare save or a record without a version); a not-ok result makes the slot "damaged" with that message
   * @param {(data: any) => { chapter?: number, playTime?: number }} [options.describe] chapter and play time of a bare save (a record's own fields win)
   */
  constructor(options = {}) {
    this.SLOTS = Object.freeze([...(options.ids ?? [1, 2, 3, 4, 5])]);
    this.AUTO = options.auto === undefined ? "auto" : options.auto;
    /** Every slot the screen shows, the autosave first. */
    this.ALL = Object.freeze(this.AUTO === null ? [...this.SLOTS] : [this.AUTO, ...this.SLOTS]);
    this.keyPrefix = options.keyPrefix ?? "slot";
    this.counterKey = options.counterKey ?? "saveCounter";
    this.lastKey = options.lastKey ?? "lastSlot";
    const version = options.version ?? 0;
    if (!Number.isInteger(version) || version < 0) throw new Error(`Slots: version must be a whole number from 0 up, but got ${JSON.stringify(version)}. It is the layout of the saved data; raise it by one when that layout changes.`);
    if (options.encrypt !== undefined && typeof options.encrypt !== "boolean") throw new Error(`Slots: encrypt must be true or false, but got ${JSON.stringify(options.encrypt)}.`);
    if (options.requireEncrypted !== undefined && typeof options.requireEncrypted !== "boolean") throw new Error(`Slots: requireEncrypted must be true or false, but got ${JSON.stringify(options.requireEncrypted)}.`);
    if (options.requireEncrypted === true && options.encrypt !== true) throw new Error("Slots: requireEncrypted needs encrypt: true (a game that never seals its slots cannot ask for sealed ones). Add encrypt: true, and run `factoria call project.create_storage_secret` once.");
    if (options.rollback !== undefined && typeof options.rollback !== "boolean") throw new Error(`Slots: rollback must be true or false, but got ${JSON.stringify(options.rollback)}.`);
    if (options.cloud !== undefined && typeof options.cloud !== "boolean") throw new Error(`Slots: cloud must be true or false, but got ${JSON.stringify(options.cloud)}.`);
    if (options.cloud === true && options.encrypt !== true) throw new Error("Slots: cloud needs encrypt: true (the cloud copy is the sealed file). Add encrypt: true, and run `factoria call project.create_storage_secret` once.");
    this.version = version;
    this.encrypt = options.encrypt === true;
    this.cloud = options.cloud === true;
    this.rollback = this.encrypt && (options.rollback ?? !this.cloud);
    /** Ids of the slots whose cloud copy has a higher counter than the save here (set by syncCloud, cleared by a restore, a save or a delete). */
    this.cloudNewer = new Set();
    this.requireEncrypted = options.requireEncrypted === true;
    this.upgrade = options.upgrade ?? ((data) => ({ ok: true, data }));
    this.describe = options.describe ?? (() => ({}));
  }

  /** The options of the storage.set that writes a slot. */
  storeOptions() {
    if (!this.encrypt) return undefined;
    const options = { encrypt: true };
    if (this.rollback) options.rollback = true;
    if (this.cloud) options.cloud = true;
    return options;
  }

  /**
   * storage.set of a slot's text. A cloud slot with nobody signed in is written for this device only (the engine refuses it with the
   * reason "notSignedIn"); a slot that was saved with the account before cannot be written without it, and that error is passed on.
   */
  store(key, text) {
    const options = this.storeOptions();
    try {
      storage.set(key, text, options);
    } catch (e) {
      if (!this.cloud || e.reason !== "notSignedIn") throw e;
      const { cloud, ...deviceOnly } = options;
      storage.set(key, text, deviceOnly);
    }
  }

  /** The entry of storage.problems for slot `id` (a file the secret store would not open, or a damaged one), or null. */
  problem(id) {
    const key = this.key(id);
    return storage.problems.find((p) => p.key === key) ?? null;
  }

  /** The storage key (and cloud key) of a slot id. */
  key(id) {
    return id === this.AUTO ? `${this.keyPrefix}_${id}` : `${this.keyPrefix}${id}`;
  }

  /**
   * Reads the text of a slot (or a cloud copy). `{ ok: true, record }` with the data in the newest layout, or `{ ok: false, reason, hint }`
   * for text that is not JSON, not an object, written by a newer version of the game, or refused by `upgrade`. Never throws.
   * @param {any} text
   * @returns {{ ok: true, record: SlotRecord } | { ok: false, reason: string, hint: string }}
   */
  parse(text) {
    let raw;
    try {
      raw = typeof text === "string" ? JSON.parse(text) : text;
    } catch (e) {
      return { ok: false, reason: `not valid JSON (${e.message})`, hint: "Delete the slot." };
    }
    if (!raw || typeof raw !== "object" || Array.isArray(raw)) return { ok: false, reason: "not a JSON object", hint: "Delete the slot." };
    const bare = !Object.hasOwn(raw, "data");
    if (!bare && Object.hasOwn(raw, "version") && !(Number.isInteger(raw.version) && raw.version >= 0))
      return { ok: false, reason: `the save has a version that is not a whole number from 0 up (${JSON.stringify(raw.version)})`, hint: "Delete the slot." };
    const from = bare ? 0 : (raw.version ?? 0);
    if (from > this.version) {
      return {
        ok: false,
        reason: `this save was made by a newer version of the game (save version ${from}, this game reads up to ${this.version})`,
        hint: "Update the game to open it, or delete the slot.",
      };
    }
    let up;
    try {
      up = this.upgrade(bare ? raw : raw.data, from);
    } catch (e) {
      up = { ok: false, message: `the save could not be read (${e.message})` };
    }
    if (!up.ok) return { ok: false, reason: up.message, hint: up.hint ?? "Delete the slot." };
    const info = this.describe(up.data) ?? {};
    const number = (v) => (typeof v === "number" && Number.isFinite(v) ? v : undefined);
    return {
      ok: true,
      record: {
        version: this.version, // the data is in this layout now, whatever it was saved as
        counter: !bare && Number.isInteger(raw.counter) && raw.counter >= 0 ? raw.counter : 0,
        name: !bare && typeof raw.name === "string" ? raw.name : "",
        chapter: (bare ? undefined : number(raw.chapter)) || number(info.chapter) || 0,
        playTime: (bare ? undefined : number(raw.playTime)) ?? number(info.playTime) ?? 0,
        pic: !bare && typeof raw.pic === "string" && raw.pic !== "" ? raw.pic : null,
        data: up.data,
      },
    };
  }

  /** What the slot screen shows: `{ status: "empty" | "used" | "damaged", reason?, hint?, record? }`. */
  peek(id) {
    const key = this.key(id);
    const problem = this.problem(id);
    if (problem)
      return {
        status: "damaged",
        reason: problem.message,
        hint: problem.cloud ? `Restore the cloud copy (restoreFromCloud(${JSON.stringify(id)})), or delete the slot.` : "Delete the slot.",
        problem: problem.reason,
        cloud: problem.cloud,
      };
    if (this.requireEncrypted && storage.isEncrypted(key) === false)
      return {
        status: "damaged",
        reason: "this slot is not encrypted, but the game only reads sealed slots (it was saved before encryption was turned on, or the file was replaced by hand)",
        hint: "Delete the slot.",
      };
    const text = storage.get(key, null, this.requireEncrypted ? { encrypted: true } : undefined);
    if (text === null) return { status: "empty" };
    const r = this.parse(text);
    if (!r.ok) return { status: "damaged", reason: r.reason, hint: r.hint };
    return this.cloudNewer.has(id) ? { status: "used", record: r.record, cloudNewer: true } : { status: "used", record: r.record };
  }

  /** The id of the slot that was saved last, if it still exists, else null. */
  last() {
    const id = storage.get(this.lastKey, null);
    return id !== null && this.ALL.includes(id) && this.peek(id).status === "used" ? id : null;
  }

  nextCounter() {
    let top = storage.get(this.counterKey, 0);
    for (const id of this.ALL) {
      const p = this.peek(id);
      if (p.status === "used") top = Math.max(top, p.record.counter);
    }
    storage.set(this.counterKey, top + 1);
    return top + 1;
  }

  /**
   * Saves into slot `id`: the record gets the next counter, is written to storage and uploaded to the cloud when the player is signed in
   * (a failed upload never matters: the local save stands). `name` is trimmed; empty stays empty (the screen shows "Unnamed").
   * Returns the record.
   * @param {number | string} id
   * @param {{ data: any, name?: string, chapter?: number, playTime?: number, pic?: string | null }} save
   * @returns {SlotRecord}
   */
  write(id, { data, name = "", chapter = 0, playTime = 0, pic = null }) {
    const record = { version: this.version, counter: this.nextCounter(), name: String(name).trim(), chapter, playTime, pic, data };
    const text = JSON.stringify(record);
    this.cloudNewer.delete(id); // the save the player chose to make now is the newest
    this.store(this.key(id), text);
    storage.set(this.lastKey, id);
    this.upload(id, text);
    return record;
  }

  /** Empties slot `id` here and in the cloud (otherwise the next sync would bring it back). */
  remove(id) {
    this.cloudNewer.delete(id);
    storage.remove(this.key(id));
    if (storage.get(this.lastKey, null) === id) storage.remove(this.lastKey);
    if (!this.cloud && platform.has("cloudSave")) platform.cloud.remove(this.key(id)).catch(() => {}); // a failed delete can come back at the next sync (storage.remove took the engine's own copy)
  }

  /**
   * Brings back the cloud copy of slot `id` that the engine made (the option `cloud`): checked with this account (and this device's
   * counter when `rollback` is on), so another account's copy is refused. `force: true` replaces a slot that opened fine (the screen
   * asks the player first; the replaced file is kept aside as storage.corrupt.json). Resolves `{ ok: true }` or `{ ok: false, reason }`;
   * never rejects. The caller checks that its scene is still the current one before it draws the result.
   * @param {number | string} id
   * @param {{ force?: boolean }} [options]
   * @returns {Promise<{ ok: true } | { ok: false, reason: string }>}
   */
  async restoreFromCloud(id, options) {
    try {
      await storage.restoreFromCloud(this.key(id), options);
      this.cloudNewer.delete(id);
      return { ok: true };
    } catch (e) {
      return { ok: false, reason: e.message };
    }
  }

  /** True when the cloud copy of slot `id` is a save of this game with a higher counter than `counter`; false for no copy, no answer, another account. */
  async cloudIsNewer(id, counter) {
    try {
      const copy = await storage.peekCloud(this.key(id));
      if (copy === undefined) return false;
      const r = this.parse(copy);
      return r.ok && r.record.counter > counter;
    } catch {
      return false; // nobody signed in, another account, a copy that does not open: nothing to offer
    }
  }

  upload(id, text) {
    if (this.cloud) return; // the engine copied the sealed file itself
    if (platform.has("cloudSave")) platform.cloud.save(this.key(id), text).catch(() => {}); // the local save stands whatever the store says
  }

  /**
   * Compares every slot with its cloud copy. Without `cloud`: the one with the higher counter wins (a cloud copy replaces the local
   * slot, a better local one is uploaded). With `cloud`: an empty slot is restored, a slot with a save is only MARKED when the cloud
   * copy's counter is higher (peek() says `cloudNewer`): the player decides. A store that is down or a player who is not signed in
   * changes nothing. Resolves with true when a local slot was replaced or a mark changed. The caller checks that its scene is still
   * the current one before it draws the result.
   */
  async syncCloud() {
    if (!platform.has("cloudSave")) return false;
    let replaced = false;
    if (this.cloud) {
      for (const id of this.ALL) {
        const local = this.peek(id);
        if (local.status === "empty") {
          if ((await this.restoreFromCloud(id)).ok) replaced = true; // no copy, nobody signed in or refused: keep what is here
        } else if (local.status === "used") {
          const newer = await this.cloudIsNewer(id, local.record.counter);
          if (newer !== this.cloudNewer.has(id)) replaced = true;
          if (newer) this.cloudNewer.add(id);
          else this.cloudNewer.delete(id);
        } // a slot that failed to open is restored only when the player picks it
      }
      return replaced;
    }
    for (const id of this.ALL) {
      try {
        const cloud = await platform.cloud.load(this.key(id));
        const local = this.peek(id);
        const remote = cloud === undefined || cloud === null ? null : this.parse(cloud);
        if (remote?.ok && (local.status !== "used" || remote.record.counter > local.record.counter)) {
          this.store(this.key(id), JSON.stringify(remote.record));
          replaced = true;
        } else if (local.status === "used" && (!remote?.ok || local.record.counter > remote.record.counter)) {
          this.upload(id, storage.get(this.key(id)));
        }
      } catch {
        return replaced; // offline or signed out: keep what is here
      }
    }
    return replaced;
  }
}
