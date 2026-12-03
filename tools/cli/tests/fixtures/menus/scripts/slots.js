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
// copy's record counter is higher (or equal but a different text: two devices saved from the same point), marks the slot: peek() then
// says `cloudNewer: true` and the slot screen offers the newer copy. The engine copies a save up the moment it is written, so a save
// over such a slot would replace the newer cloud copy. THE GUARANTEE: with `cloud`, write() never saves over a slot whose cloud copy is
// newer, and throws (`cloudUnchecked`) for a slot whose cloud copy nobody tried to compare for the account signed in now, unless the
// caller passes { overwriteNewer: true } after the PLAYER chose to. So an autosave, a quick save or a checkpoint cannot lose the newer
// save: `await slots.syncCloud()` (or `await slots.checkCloud(id)`) when the game starts AND again after a sign-in or an account change
// (the "player" event of `platform.on`; the slot screen does it each time it opens), and ask the player when a write throws
// `cloudNewer` or when peek(id).cloudNewer is true before "Continue" loads the slot. A sign-out, a sign-in or another account makes
// every earlier comparison stale. The player's three answers: restoreFromCloud(id, { force: true }) brings the newer copy here (the
// replaced file is kept aside), keepLocal(id) keeps this device's copy (no question again until the cloud copy changes),
// write(id, save, { overwriteNewer: true }) saves over it (the record then gets a counter above the cloud copy's, so every other device
// sees it as the newer one).
//
// OFFLINE. A player who is signed in but cannot reach the cloud (no network, a store that does not answer within CLOUD_WAIT seconds)
// can still save: when the comparison of a slot was tried for this account and got no answer, write() stores the save on THIS DEVICE
// ONLY (storage.set with `upload: false`: nothing goes to the cloud) and never throws for it. The slot stays "not compared". The next
// checkCloud/syncCloud that the cloud answers either marks the slot (`cloudNewer`: the cloud copy has a higher counter, the player
// decides, nothing is lost: the device-only save is still here until the player picks) or, when this device's counter is higher or the
// cloud has no copy, uploads it then. The counters keep counting on this device (a device-only save gets the next one, above every slot
// here), so the comparison after it is the same as between two devices. A `cloudNewer` mark still stops a write while offline.
// What the kit does NOT guard: a game that calls storage.set(key, ..., { cloud: true }) itself, a game with nobody signed in (no
// account: nothing is uploaded, so writes are never refused; if the player signs in later, the next write throws until syncCloud
// runs), a "player" event that arrives while no kit call runs after a scene load that cleared the listener (the next call that looks
// at the account drops what is stale, and syncCloud registers the listener again), and a newer save that another device uploads AFTER
// this device compared. A slot that failed to open and has a cloud copy is marked: restoreFromCloud(id) brings it (the slot screen
// calls it when the player picks that slot). Nobody signed in: the slot is written for this device only.
//
//   const slots = new Slots({ version: 2, encrypt: true, upgrade: migrate, describe: (data) => ({ chapter: data.chapter, playTime: data.playTime }) });
//   slots.write(1, { name: "Before the cellar", data: mySave, chapter: 3, playTime: 3725.5, pic: capturePic() });
//   const p = slots.peek(1);                  // { status: "used", record } | { status: "empty" } | { status: "damaged", reason, hint }
//   if (p.status === "used") load(p.record.data);
//   await slots.syncCloud();                  // when the slot screen opens, and again when the game starts (before the first write with `cloud`)
//
// The game decides WHEN it may save (a cut-scene or a loading screen may not) and what is in `data`; this file never looks inside it
// except through `upgrade` (migrates an older save when it is read) and `describe` (chapter and play time of a bare save).
import { storage, platform, render, scene, time } from "factoria";

/** Seconds (of time.elapsed) a cloud comparison may stay unanswered before a save goes to this device only. */
export const CLOUD_WAIT = 5;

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
    /** Slot id -> { counter, text } of the cloud copy that is newer than the save here (set by checkCloud, cleared by a restore, a save, keepLocal or a delete). */
    this.cloudNewer = new Map();
    /** Slot id -> the text of a newer cloud copy the player chose not to use (not marked again until the cloud copy changes). */
    this.keptLocal = new Map();
    /** Slot id -> the platform account id its cloud copy was compared for (a sign-in or an account change makes the entry stale). */
    this.cloudChecked = new Map();
    /** Slot id -> { account, since, failed }: a comparison for that account was started (`since` = time.elapsed) and is still waiting (`failed: false`), or got no answer (`failed: true`). A save then stays on this device (see write). */
    this.cloudTried = new Map();
    /** The scene.generation the "player" listener was registered in (a scene load clears platform.on's listeners). */
    this.listenedIn = -1;
    this.listen();
    this.requireEncrypted = options.requireEncrypted === true;
    this.upgrade = options.upgrade ?? ((data) => ({ ok: true, data }));
    this.describe = options.describe ?? (() => ({}));
  }

  /**
   * A player who signs out and in again (or another one) makes every comparison stale: the cloud may have changed meanwhile. The
   * "player" event drops them; a scene load clears the listener, so the next sync registers it again, and every call of the kit that
   * looks at the account drops what is stale as well (watchAccount).
   */
  listen() {
    if (!this.cloud || this.listenedIn === scene.generation) return;
    this.listenedIn = scene.generation;
    platform.on("player", (e) => this.watchAccount(e.signedIn ? String(e.id) : null));
  }

  /** Forgets the comparisons, the unanswered ones and the newer-copy marks that were made for another account than `account` (default: the one signed in now). */
  watchAccount(account = this.account()) {
    for (const [id, a] of this.cloudChecked) if (a !== account) this.cloudChecked.delete(id);
    for (const [id, t] of this.cloudTried) if (t.account !== account) this.cloudTried.delete(id);
    if (account !== null) for (const [id, mark] of this.cloudNewer) if (mark.account !== account) this.cloudNewer.delete(id);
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
   * storage.set of a slot's text. `deviceOnly` keeps the file from being copied to the cloud now (upload: false). A cloud slot with
   * nobody signed in is written for this device only (the engine refuses it with the reason "notSignedIn"); a slot that was saved
   * with the account before cannot be written without it, and that error is passed on.
   */
  store(key, text, deviceOnly = false) {
    const options = this.storeOptions();
    if (deviceOnly && this.cloud) options.upload = false;
    try {
      storage.set(key, text, options);
    } catch (e) {
      if (!this.cloud || e.reason !== "notSignedIn") throw e;
      const { cloud, upload, ...local } = options;
      storage.set(key, text, local);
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
    if (this.cloud) this.watchAccount();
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

  /** The next record counter: above every slot here, the counter handed out last and `atLeast` (the counter of a cloud copy being replaced). */
  nextCounter(atLeast = 0) {
    let top = Math.max(storage.get(this.counterKey, 0), atLeast);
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
   * Returns the record. With `cloud` it THROWS (and saves nothing) when slot `id` has a newer cloud copy, or when nobody tried to
   * compare its cloud copy for the account signed in now (`await slots.syncCloud()` first): `options.overwriteNewer: true` saves
   * anyway and is for a game that asked the player (the record then gets a counter above the cloud copy's). When the comparison was
   * tried and the cloud did not answer (no network, or no answer within CLOUD_WAIT seconds), the save is written for THIS DEVICE ONLY:
   * nothing is uploaded, and the next comparison that is answered uploads it, or marks the slot when the cloud copy is newer.
   * @param {number | string} id
   * @param {{ data: any, name?: string, chapter?: number, playTime?: number, pic?: string | null }} save
   * @param {{ overwriteNewer?: boolean }} [options]
   * @returns {SlotRecord}
   */
  write(id, { data, name = "", chapter = 0, playTime = 0, pic = null }, options = {}) {
    const deviceOnly = this.guardCloud(id, options.overwriteNewer === true);
    const mark = this.cloudNewer.get(id);
    const record = { version: this.version, counter: this.nextCounter(mark ? mark.counter : 0), name: String(name).trim(), chapter, playTime, pic, data };
    const text = JSON.stringify(record);
    this.store(this.key(id), text, deviceOnly);
    this.cloudNewer.delete(id); // the save the player chose to make now is the newest
    this.keptLocal.delete(id);
    storage.set(this.lastKey, id);
    this.upload(id, text);
    return record;
  }

  /**
   * Throws when a save into slot `id` would replace a newer cloud copy, or one nobody tried to look at (see write). Returns true when
   * the cloud did not answer a comparison that was tried: the save then stays on this device (`upload: false`).
   */
  guardCloud(id, overwrite) {
    if (!this.cloud || overwrite) return false;
    this.watchAccount();
    const slot = JSON.stringify(id);
    const account = this.account();
    const unchecked = account !== null && platform.has("cloudSave") && this.cloudChecked.get(id) !== account;
    if (unchecked && !this.cloudWaitOver(id))
      throw Object.assign(
        new Error(
          `Slots: slot ${slot} was not saved: its cloud copy was not compared with this device's for the account signed in now, and the engine would upload this save over a newer one. ` +
            `Call \`await slots.syncCloud()\` when the game starts and after every sign-in or account change (or \`await slots.checkCloud(${slot})\`), then save.`,
        ),
        { reason: "cloudUnchecked" },
      );
    const mark = this.cloudNewer.get(id);
    if (mark)
      throw Object.assign(
        new Error(
          `Slots: slot ${slot} was not saved: the cloud holds a newer copy of it (counter ${mark.counter}), and the engine would upload this save over it. ` +
            `Ask the player: slots.restoreFromCloud(${slot}, { force: true }) brings the newer copy here, slots.keepLocal(${slot}) keeps this device's copy and then saves, ` +
            `slots.write(${slot}, save, { overwriteNewer: true }) saves over it.`,
        ),
        { reason: "cloudNewer" },
      );
    return unchecked;
  }

  /** Whether a comparison of slot `id` was tried for the account signed in and got no answer, or has waited CLOUD_WAIT seconds (time.elapsed restarts with a scene: that counts as over). */
  cloudWaitOver(id) {
    const t = this.cloudTried.get(id);
    return t !== undefined && t.account === this.account() && (t.failed || time.elapsed < t.since || time.elapsed - t.since >= CLOUD_WAIT);
  }

  /** A comparison of slot `id` starts for `account` (null: nobody): it counts as waiting until `noteFailed` or a compared slot. */
  noteTrying(id, account) {
    if (account !== null && !this.cloudTried.has(id)) this.cloudTried.set(id, { account, since: time.elapsed, failed: false });
  }

  /** The cloud did not answer the comparison of slot `id` that started for `account`: saves go to this device only until it does. */
  noteFailed(id, account) {
    if (account !== null && account === this.account()) this.cloudTried.set(id, { account, since: time.elapsed, failed: true });
  }

  /** The cloud answered for slot `id` with `account` signed in before and after: the slot is compared for that account. */
  noteChecked(id, account) {
    if (account === null || account !== this.account()) return;
    this.cloudChecked.set(id, account);
    this.cloudTried.delete(id);
  }

  /** The id of the platform account signed in now, or null (nobody signed in, or no store). */
  account() {
    const player = platform.player;
    return player && player.signedIn && player.id !== undefined && player.id !== null ? String(player.id) : null;
  }

  /** The player keeps this device's copy of slot `id` over the newer cloud one: no mark, and none again until the cloud copy changes. A save may follow (it uploads over the cloud copy). */
  keepLocal(id) {
    const mark = this.cloudNewer.get(id);
    if (mark) this.keptLocal.set(id, mark.text);
    this.cloudNewer.delete(id);
  }

  /** Empties slot `id` here and in the cloud (otherwise the next sync would bring it back). */
  remove(id) {
    this.cloudNewer.delete(id);
    this.keptLocal.delete(id);
    storage.remove(this.key(id));
    if (storage.get(this.lastKey, null) === id) storage.remove(this.lastKey);
    if (!this.cloud && platform.has("cloudSave")) platform.cloud.remove(this.key(id)).catch(() => {}); // a failed delete can come back at the next sync (storage.remove took the engine's own copy)
  }

  /**
   * Brings back the cloud copy of slot `id` that the engine made (the option `cloud`): checked with this account (and this device's
   * counter when `rollback` is on), so another account's copy is refused. `force: true` replaces a slot that opened fine (the screen
   * asks the player first; the replaced file is kept aside as storage.corrupt.json, or storage.corrupt.2.json, .3... when one is there). Resolves `{ ok: true }` or `{ ok: false, reason }`;
   * never rejects; `failed` (only on the ok: false answer) is true when the platform did not answer (network, nobody signed in), false for
   * "no copy" or a copy that does not open. The caller checks that its scene is still the current one before it draws the result.
   * @param {number | string} id
   * @param {{ force?: boolean }} [options]
   * @returns {Promise<{ ok: true } | { ok: false, reason: string, failed: boolean }>}
   */
  async restoreFromCloud(id, options) {
    try {
      const account = this.account();
      await storage.restoreFromCloud(this.key(id), options);
      this.cloudNewer.delete(id);
      this.keptLocal.delete(id);
      this.noteChecked(id, account); // the slot is the cloud copy now
      return { ok: true };
    } catch (e) {
      // `failed`: the platform did not answer (a network error, nobody signed in), not "no copy" or a copy that does not open
      return { ok: false, reason: e.message, failed: e.code !== undefined && e.reason === undefined };
    }
  }

  /**
   * The cloud copy of slot `id` as `{ text, counter }`; null when the cloud answered that there is none; `{ unusable: true }` when it
   * holds a copy that does not open here (another account, damaged); `{ failed: true }` when the platform did not answer (network,
   * nobody signed in).
   */
  async cloudCopy(id) {
    try {
      const text = await storage.peekCloud(this.key(id));
      if (typeof text !== "string") return null;
      const r = this.parse(text);
      return r.ok ? { text, counter: r.record.counter } : { unusable: true };
    } catch (e) {
      return e.reason === undefined && e.code !== undefined ? { failed: true } : { unusable: true };
    }
  }

  /**
   * Compares the cloud copy of slot `id` with the save here (with `cloud` only): marks the slot (peek says `cloudNewer`) when the copy
   * has a higher record counter, or the same counter and another text (two devices saved from the same point), and the player did not
   * choose to keep this device's copy of exactly that text; an empty slot or one that does not open, with a cloud copy, is marked too.
   * When the cloud answered and the same account was signed in before and after, the slot is "compared" and write() may save into it;
   * if the save here is ahead of the cloud copy (or the cloud has none), it is uploaded now (the saves made while the cloud did not
   * answer). A store that does not answer, nobody signed in or another account leaves the slot as it was: a save into it then stays on
   * this device (see write). Resolves with true when the slot is marked. The local slot is read AFTER the wait, so a save made
   * meanwhile is not called older than itself.
   * @param {number | string} id
   * @returns {Promise<boolean>}
   */
  async checkCloud(id) {
    if (!this.cloud || !platform.has("cloudSave")) return false;
    this.listen();
    this.watchAccount();
    const account = this.account();
    this.noteTrying(id, account);
    const copy = await this.cloudCopy(id);
    this.watchAccount();
    if (account === null || account !== this.account()) return this.cloudNewer.has(id); // nobody, or somebody else, answered: nothing is known
    if (copy !== null && copy.failed) {
      this.noteFailed(id, account);
      return this.cloudNewer.has(id);
    }
    const local = this.peek(id);
    this.noteChecked(id, account);
    const usable = copy !== null && !copy.unusable;
    let newer = false;
    if (usable && local.status === "used") {
      const counter = local.record.counter;
      newer = copy.counter > counter || (copy.counter === counter && copy.text !== storage.get(this.key(id), null));
    } else if (usable) newer = true; // nothing here, or a slot that does not open: the cloud copy is offered
    if (newer && this.keptLocal.get(id) === copy.text) newer = false;
    if (newer) this.cloudNewer.set(id, { ...copy, account });
    else {
      this.cloudNewer.delete(id);
      if (local.status === "used" && (copy === null || (usable && copy.counter < local.record.counter))) this.uploadLocal(id);
    }
    return newer;
  }

  /** Copies the save here up to the cloud (the engine does it when a file is written with `cloud`): the saves that were made while the cloud did not answer. */
  uploadLocal(id) {
    try {
      const key = this.key(id);
      storage.set(key, storage.get(key), this.storeOptions());
    } catch (e) {
      console.warn(`slots: the save of slot ${JSON.stringify(id)} was not copied to the cloud: ${e.message}`);
    }
  }

  upload(id, text) {
    if (this.cloud) return; // the engine copied the sealed file itself
    if (platform.has("cloudSave")) platform.cloud.save(this.key(id), text).catch(() => {}); // the local save stands whatever the store says
  }

  /**
   * Compares every slot with its cloud copy. Without `cloud`: the one with the higher counter wins (a cloud copy replaces the local
   * slot, a better local one is uploaded). With `cloud`: an empty slot is restored, a slot with a save is only MARKED when the cloud
   * copy is newer (checkCloud; peek() says `cloudNewer`): the player decides. A store that is down or a player who is not signed in
   * changes nothing. Resolves with true when a local slot was replaced or a mark changed. The caller checks that its scene is still
   * the current one before it draws the result.
   */
  async syncCloud() {
    if (!platform.has("cloudSave")) return false;
    let replaced = false;
    if (this.cloud) {
      this.listen();
      const started = this.account();
      for (const id of this.ALL) this.noteTrying(id, started); // the slots wait for each other: the wait of every one starts now
      for (const id of this.ALL) {
        const local = this.peek(id);
        if (local.status === "empty") {
          const account = this.account();
          this.noteTrying(id, account);
          const r = await this.restoreFromCloud(id); // no copy or a copy that does not open: keep what is here
          if (r.ok) replaced = true;
          else if (r.failed) this.noteFailed(id, account);
          else this.noteChecked(id, account); // the cloud answered: there is nothing to restore
        } else if (local.status === "used") {
          const was = this.cloudNewer.has(id);
          if ((await this.checkCloud(id)) !== was) replaced = true;
        } else {
          // a slot that failed to open is restored only when the player picks it; the cloud copy is looked at for the guard all the same
          await this.checkCloud(id);
        }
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
