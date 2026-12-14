// The save slots (scripts/slots.js) and their screen (scripts/ui/slot_screen.js): the record, the counter, a bare save, a damaged
// slot, the cloud merge by counter, the screen's save dialog (a name typed, the default name, cancel), loading, deleting (the cloud
// copy too) and a game that cannot be saved right now. The scene is built here, so this test passes in any game that has the slots part.
import { test, expect, game } from "factoria:test";
import { world, ui, storage, platform, scene, i18n } from "factoria";
import { MenuStack } from "../scripts/ui/menu_stack.js";
import { Slots, formatTime, hashText } from "../scripts/slots.js";
import { SlotScreen } from "../scripts/ui/slot_screen.js";
import { keysFor, hangulIme, IME, imeFor } from "../scripts/ui/keyboard.js";
MenuStack.motion = "none"; // these tests press and click at once: panels switch with no transition (tests/menu_stack.test.js plays them)

// A 1x1 PNG: a picture that is certainly valid, whatever a headless renderer captures.
const PNG = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/q842iQAAAABJRU5ErkJggg==";
const label = (id) => world.find(id).get("Button").text;

/** The slots of this test's imaginary game: its save is { level, gold } and a save with "old" in it is from a game version nobody can read. */
function makeSlots() {
  return new Slots({
    upgrade: (data) => (data.old ? { ok: false, message: "this save is from an older version", hint: "Delete the slot." } : { ok: true, data }),
    describe: (data) => ({ chapter: data.level, playTime: data.seconds }),
  });
}

/** Lets the store's answers through (they are Promises). */
async function settle() {
  for (let frame = 0; frame < 12; frame++) {
    for (let i = 0; i < 10; i++) await Promise.resolve();
    game.step(1);
  }
}

/** A clean run: empty storage, a signed-in fake store, an empty scene. */
function clean() {
  storage.clear();
  game.platform.reset();
  game.loadJson({ format: "factoria.scene/1", entities: [] });
  game.step(2);
}

/** The screen over a menu stack of its own, for a game that can always be saved except when `state.busy`. */
function openScreen(mode, state = { busy: false, level: 3, loaded: [] }, seed = () => {}) {
  clean();
  const slots = makeSlots();
  seed(slots);
  const menus = new MenuStack(null);
  const screen = new SlotScreen(menus, {
    slots,
    snapshot: () => ({ data: { level: state.level, gold: 40, seconds: 3725.5 }, chapter: state.level, playTime: 3725.5 }),
    launch: (data) => {
      state.loaded.push(data);
      return { ok: true };
    },
    cannotSave: () => (state.busy ? "slots.busy" : ""),
    defaultName: () => `Level ${state.level}`,
    getPic: () => PNG,
  });
  screen.open(mode);
  game.step(2);
  return { slots, menus, screen, state };
}

test("a record: counter, name, chapter, play time, picture and data; the counter goes up by one on every save", () => {
  clean();
  const slots = makeSlots();
  expect(slots.ALL).toEqual(["auto", 1, 2, 3, 4, 5]);
  expect(slots.key(2)).toBe("slot2");
  expect(slots.key("auto")).toBe("slot_auto");
  expect(slots.peek(1).status).toBe("empty");
  const a = slots.write(1, { data: { level: 2, gold: 5, seconds: 70 }, name: "  Before the cellar  ", chapter: 2, playTime: 70, pic: PNG });
  const b = slots.write(2, { data: { level: 3, gold: 9, seconds: 80 }, chapter: 3, playTime: 80 });
  expect([a.counter, b.counter]).toEqual([1, 2]);
  const p = slots.peek(1);
  expect(p.status).toBe("used");
  expect(p.record).toEqual({ version: 0, counter: 1, name: "Before the cellar", chapter: 2, playTime: 70, pic: PNG, data: { level: 2, gold: 5, seconds: 70 } });
  expect(slots.peek(2).record.pic).toBe(null);
  expect(slots.last()).toBe(2);
  slots.remove(2);
  expect(slots.peek(2).status).toBe("empty");
  expect(slots.last()).toBe(null);
  expect(slots.write(3, { data: { level: 1 } }).counter).toBe(3); // a removed slot's counter is not given again
  expect(formatTime(3725.5)).toBe("1:02:05");
  expect(formatTime(-4)).toBe("0:00:00");
});

test("a bare save is read as a record without a name; text that is not a save damages the slot with a reason", () => {
  clean();
  const slots = makeSlots();
  storage.set("slot1", JSON.stringify({ level: 4, gold: 1, seconds: 125 })); // no "data" field: the game's save as it is
  const bare = slots.peek(1);
  expect(bare.status).toBe("used");
  expect(bare.record).toEqual({ version: 0, counter: 0, name: "", chapter: 4, playTime: 125, pic: null, data: { level: 4, gold: 1, seconds: 125 } });
  storage.set("slot2", "{ not json");
  storage.set("slot3", "[1, 2]");
  storage.set("slot4", JSON.stringify({ counter: 3, name: "x", data: { old: true } }));
  for (const id of [2, 3, 4]) {
    const p = slots.peek(id);
    expect(p.status).toBe("damaged");
    expect(p.reason.length).toBeGreaterThan(0);
    expect(p.hint).toBeTruthy();
  }
  expect(slots.peek(4).reason).toBe("this save is from an older version");
  expect(slots.parse("{ not json").ok).toBe(false);
  expect(slots.nextCounter()).toBe(1); // counters of readable slots only: the damaged slot 4 (counter 3) does not count
});

test("the version: a record carries it, upgrade gets the version it was written with, a newer save is refused", () => {
  clean();
  const seen = [];
  const slots = new Slots({
    version: 2,
    upgrade: (data, from) => {
      seen.push(from);
      let d = data;
      if (from < 1) d = { ...d, gold: d.coins ?? 0 }; // version 0 called it "coins"
      if (from < 2) d = { ...d, items: d.items ?? [] };
      return { ok: true, data: d };
    },
  });
  expect(slots.version).toBe(2);
  const written = slots.write(1, { data: { gold: 7, items: ["key"] } });
  expect(written.version).toBe(2);
  expect(JSON.parse(storage.get("slot1")).version).toBe(2);
  expect(slots.peek(1).record.data).toEqual({ gold: 7, items: ["key"] });
  expect(seen).toEqual([2]); // the peek: the record's own version
  seen.length = 0;
  storage.set("slot2", JSON.stringify({ counter: 1, name: "old record", data: { coins: 4 } })); // before the version field: version 0
  storage.set("slot3", JSON.stringify({ coins: 9 })); // a bare save: version 0
  storage.set("slot4", JSON.stringify({ version: 1, counter: 2, data: { gold: 3 } }));
  expect(slots.peek(2).record).toMatchObject({ version: 2, data: { coins: 4, gold: 4, items: [] } });
  expect(slots.peek(3).record.data).toEqual({ coins: 9, gold: 9, items: [] });
  expect(slots.peek(4).record.data).toEqual({ gold: 3, items: [] });
  expect(seen).toEqual([0, 0, 1]);
  storage.set("slot5", JSON.stringify({ version: 3, counter: 5, data: { gold: 1 } })); // written by a build of the game that is newer than this one
  const newer = slots.peek(5);
  expect(newer.status).toBe("damaged");
  expect(newer.reason).toContain("newer version");
  expect(newer.hint).toContain("Update the game");
  storage.set("slot1", JSON.stringify({ version: "2", counter: 1, data: { gold: 1 } })); // a version that is not a number is damage, not 0
  expect(slots.peek(1).status).toBe("damaged");
  expect(slots.peek(1).reason).toContain("version");
  storage.set("slot1", JSON.stringify({ version: -1, counter: 1, data: { gold: 1 } }));
  expect(slots.peek(1).status).toBe("damaged");
  expect(() => new Slots({ version: -1 })).toThrow("version must be a whole number");
  expect(() => new Slots({ version: 1.5 })).toThrow("version must be a whole number");
  expect(() => new Slots({ encrypt: "yes" })).toThrow("encrypt must be true or false");
});

test("the version: a game without one writes 0 and upgrade still gets (data, 0)", () => {
  clean();
  const froms = [];
  const slots = new Slots({ upgrade: (data, from) => (froms.push(from), { ok: true, data }) });
  slots.write(1, { data: { a: 1 } });
  expect(slots.version).toBe(0);
  expect(JSON.parse(storage.get("slot1")).version).toBe(0);
  froms.length = 0;
  expect(slots.peek(1).status).toBe("used");
  expect(froms).toEqual([0]);
});

// Whether this project has a storage secret (the CLI fixture has one; a new game has none until `factoria call project.create_storage_secret`).
function hasSecret() {
  try {
    storage.set("probe.secret", 1, { encrypt: true });
    storage.remove("probe.secret");
    return true;
  } catch (e) {
    expect(e.message).toContain("project.create_storage_secret");
    return false;
  }
}

test("encrypt (the project has a secret): every slot is written sealed, the counters stay plain, a plain slot written before is still read", async () => {
  clean();
  if (!hasSecret()) return; // the next test covers a project without one
  const real = storage.set;
  const calls = [];
  storage.set = (key, value, options) => (calls.push({ key, options }), real.call(storage, key, value, options));
  try {
    new Slots().write(1, { data: { gold: 1 } });
    expect(calls.find((c) => c.key === "slot1").options).toBe(undefined);
    expect(storage.isEncrypted("slot1")).toBe(false);
    calls.length = 0;
    const sealed = new Slots({ encrypt: true });
    expect(sealed.encrypt).toBe(true);
    sealed.write(2, { data: { gold: 2 }, name: "Sealed" });
    expect(calls.find((c) => c.key === "slot2").options).toEqual({ encrypt: true, rollback: true });
    expect(calls.find((c) => c.key === "saveCounter").options).toBe(undefined);
    expect(storage.isEncrypted("slot2")).toBe(true);
    expect(storage.isEncrypted("saveCounter")).toBe(false);
    expect(sealed.peek(2).record).toMatchObject({ name: "Sealed", data: { gold: 2 } });
    // The plain slot written before encrypt was turned on is still read, and sealed the next time it is written.
    expect(sealed.peek(1).status).toBe("used");
    sealed.write(1, { data: { gold: 11 } });
    expect(storage.isEncrypted("slot1")).toBe(true);
    // A cloud copy that wins is stored sealed too.
    await platform.cloud.save("slot4", JSON.stringify({ counter: 50, name: "cloud", chapter: 1, playTime: 1, pic: null, data: { gold: 4 } }));
    calls.length = 0;
    expect(await sealed.syncCloud()).toBe(true);
    expect(calls.find((c) => c.key === "slot4").options).toEqual({ encrypt: true, rollback: true });
    expect(storage.isEncrypted("slot4")).toBe(true);
    expect(sealed.peek(4).record.name).toBe("cloud");
  } finally {
    storage.set = real;
  }
});

test("encrypt (a project without a secret): the write throws an error that names the command and saves nothing", () => {
  clean();
  if (hasSecret()) return; // the previous test covers a project with one
  const sealed = new Slots({ encrypt: true });
  let failure = null;
  try {
    sealed.write(2, { data: { gold: 2 }, name: "Sealed" });
  } catch (e) {
    failure = e;
  }
  expect(failure).not.toBe(null);
  expect(failure.message).toContain("project.create_storage_secret");
  expect(sealed.peek(2).status).toBe("empty");
});

test("rollback and cloud options: what a slot file is written with, and what they need", () => {
  expect(new Slots().storeOptions()).toBe(undefined);
  expect(new Slots({ encrypt: true }).storeOptions()).toEqual({ encrypt: true, rollback: true });
  expect(new Slots({ encrypt: true, rollback: false }).storeOptions()).toEqual({ encrypt: true });
  // the counter lives in each device's store: a save another device made later would be refused here as an older copy
  expect(new Slots({ encrypt: true, cloud: true }).storeOptions()).toEqual({ encrypt: true, cloud: true });
  expect(new Slots({ encrypt: true, cloud: true, rollback: true }).storeOptions()).toEqual({ encrypt: true, rollback: true, cloud: true });
  expect(() => new Slots({ cloud: true })).toThrow("cloud needs encrypt: true");
  expect(() => new Slots({ encrypt: true, cloud: "yes" })).toThrow("cloud must be true or false");
  expect(() => new Slots({ encrypt: true, rollback: 1 })).toThrow("rollback must be true or false");
});

test("cloud: true: a slot is bound to the account, the engine copies it, and another device restores it", async () => {
  clean();
  if (!hasSecret()) return;
  platform.signIn();
  await settle();
  const slots = new Slots({ encrypt: true, cloud: true });
  await slots.syncCloud(); // (a write before the cloud copies are compared is refused: see "cloud: a write ...")
  slots.write(1, { data: { gold: 5 }, name: "Account" });
  await settle();
  expect(typeof (await platform.cloud.load("save.slot1"))).toBe("string"); // the engine's sealed copy
  expect(await platform.cloud.load("slot1")).toBe(undefined); // this class uploads no plain copy of its own
  // another device: nothing here, the copy is in the cloud
  const device = new Slots({ encrypt: true, cloud: true });
  storage.remove("slot1"); // (removes the engine's copy too)
  expect(await platform.cloud.load("save.slot1")).toBe(undefined);
  expect(device.peek(1).status).toBe("empty");
  // nobody signed in: the slot is written for this device only
  game.platform.set({ signedIn: false });
  game.step(2);
  device.write(2, { data: { gold: 7 } });
  expect(device.peek(2).record.data.gold).toBe(7);
  expect(storage.problems.length).toBe(0);
  expect(storage.isEncrypted("slot2")).toBe(true);
  clean();
});

/**
 * Two devices of one account, as far as a test can: this device holds an older save of slot 1 (record counter 1) and the cloud holds
 * the newer one the other device made (record counter 2). Returns the slots and the cloud text of the newer copy.
 */
async function olderThanTheCloud() {
  clean();
  platform.signIn();
  await settle();
  const slots = new Slots({ encrypt: true, cloud: true });
  await slots.syncCloud();
  slots.write(1, { data: { gold: 1 }, name: "Chapter 5", chapter: 5 });
  slots.write(1, { data: { gold: 2 }, name: "Chapter 7", chapter: 7 }); // what the other device saved last
  await settle();
  const newer = await platform.cloud.load("save.slot1");
  const old = JSON.stringify({ version: 0, counter: 1, name: "Chapter 5", chapter: 5, playTime: 0, pic: null, data: { gold: 1 } });
  storage.set("slot1", old, slots.storeOptions()); // this device's own, older save (the engine uploads it...)
  await settle();
  await platform.cloud.save("save.slot1", newer); // ...so the newer copy is put back: the cloud holds the other device's
  storage.remove(slots.baseKey); // this device never saw it: the copies it wrote above were another device's as far as this test goes
  return { slots, newer, old };
}

test("cloud: a slot older than the cloud copy is marked, never uploaded over, and the player chooses", async () => {
  if (!hasSecret()) return;
  const { slots, newer } = await olderThanTheCloud();
  expect(slots.peek(1).record.name).toBe("Chapter 5");
  expect(slots.peek(1).cloudNewer).toBe(undefined);
  expect(await slots.syncCloud()).toBe(true); // a mark changed
  expect(slots.peek(1).cloudNewer).toBe(true);
  expect(slots.peek(1).record.name).toBe("Chapter 5"); // nothing was replaced
  expect(await platform.cloud.load("save.slot1")).toBe(newer); // nothing was uploaded
  expect(await slots.syncCloud()).toBe(false); // nothing changed the second time
  // load mode: the row says so, picking it asks, "use the cloud copy" brings the newer save here
  const menus = new MenuStack(null);
  const loaded = [];
  const screen = new SlotScreen(menus, { slots, launch: (data) => (loaded.push(data), { ok: true }) });
  screen.open("load");
  await settle();
  expect(label("slot_1")).toContain("A different copy is in the cloud");
  expect(world.find("slots_note").get("Text").text).toContain("different copy");
  game.click(world.find("slot_1"));
  game.step(2);
  expect(world.find("slot_dialog").active).toBe(true);
  expect(world.find("save_name").active).toBe(false);
  expect(world.find("dialog_title").get("Text").text).toContain("different copy in the cloud");
  expect(loaded.length).toBe(0); // nothing loaded before the player chose
  game.click(world.find("dialog_confirm"));
  await settle();
  expect(slots.peek(1).record.name).toBe("Chapter 7");
  expect(slots.peek(1).cloudNewer).toBe(undefined);
  expect(world.find("slots_note").get("Text").text).toBe("Slot 1 restored from the cloud.");
  expect(label("slot_1")).not.toContain("different copy");
  screen.dispose();
  clean();
});

test("cloud: keeping this device's copy loads it and is remembered until the cloud copy changes", async () => {
  if (!hasSecret()) return;
  const { slots, newer } = await olderThanTheCloud();
  await slots.syncCloud();
  const menus = new MenuStack(null);
  const loaded = [];
  const screen = new SlotScreen(menus, { slots, launch: (data) => (loaded.push(data), { ok: true }) });
  screen.open("load");
  await settle();
  game.click(world.find("slot_1"));
  game.step(2);
  game.click(world.find("dialog_cancel")); // "keep this device's copy"
  game.step(2);
  expect(slots.peek(1).cloudNewer).toBe(undefined);
  game.click(world.find("slot_1"));
  game.step(2);
  expect(loaded).toEqual([{ gold: 1 }]); // this device's own save
  // the next sync (the screen opening again) does not ask again about the same cloud copy...
  expect(await slots.syncCloud()).toBe(false);
  expect(slots.peek(1).cloudNewer).toBe(undefined);
  // ...but a cloud copy that changed is a new question
  const other = JSON.stringify({ version: 0, counter: 9, name: "Elsewhere", chapter: 9, playTime: 0, pic: null, data: { gold: 9 } });
  storage.set("slot1", other, slots.storeOptions()); // seals a record with counter 9 the way the engine would
  await settle();
  const sealed = await platform.cloud.load("save.slot1");
  expect(sealed).not.toBe(newer);
  storage.set("slot1", JSON.stringify({ version: 0, counter: 1, name: "Chapter 5", chapter: 5, playTime: 0, pic: null, data: { gold: 1 } }), slots.storeOptions());
  await settle();
  await platform.cloud.save("save.slot1", sealed);
  expect(await slots.syncCloud()).toBe(true);
  expect(slots.peek(1).cloudNewer).toBe(true);
  screen.dispose();
  clean();
});

test("cloud: the screen asks before a save goes over a newer cloud copy, and the save then outranks it", async () => {
  if (!hasSecret()) return;
  const { slots, newer } = await olderThanTheCloud();
  await slots.syncCloud();
  const menus = new MenuStack(null);
  const screen = new SlotScreen(menus, { slots, snapshot: () => ({ data: { gold: 99 }, chapter: 6, playTime: 1 }) });
  screen.open("save");
  await settle();
  expect(label("slot_1")).toContain("different copy");
  game.click(world.find("slot_1"));
  game.step(2);
  expect(world.find("save_name").active).toBe(false); // the question comes before the name
  game.step(1);
  expect(world.find("dialog_confirm").get("Button").text).toBe("Overwrite it");
  expect(world.find("dialog_title").get("Text").text).toBe("Slot 1 has a different copy in the cloud");
  game.click(world.find("dialog_cancel"));
  game.step(2);
  await settle();
  expect(slots.peek(1).record.name).toBe("Chapter 5"); // cancelled: nothing was saved
  expect(await platform.cloud.load("save.slot1")).toBe(newer);
  game.click(world.find("slot_1"));
  game.step(2);
  game.click(world.find("dialog_confirm"));
  game.step(2);
  expect(world.find("save_name").active).toBe(true); // now the name
  game.click(world.find("dialog_confirm"));
  game.step(2);
  await settle();
  expect(slots.peek(1).record.data).toEqual({ gold: 99 });
  expect(slots.peek(1).record.counter).toBe(3); // above the cloud copy's 2: the other device sees this one as the newer
  expect(slots.peek(1).cloudNewer).toBe(undefined);
  expect(await platform.cloud.load("save.slot1")).not.toBe(newer); // the player chose: the cloud has this save now
  screen.dispose();
  clean();
});

test("cloud: a write from the game (autosave, quick save) never goes over a newer cloud copy without the player's choice", async () => {
  if (!hasSecret()) return;
  const { slots, newer } = await olderThanTheCloud();
  await slots.syncCloud();
  const save = { data: { gold: 50 }, name: "Autosave" };
  // the autosave slot is the one the screen never saves into, and the one a game writes by itself
  const auto = slots.AUTO;
  expect(() => slots.write(1, save)).toThrow("the cloud holds a copy of it");
  try {
    slots.write(1, save);
  } catch (e) {
    expect(e.reason).toBe("cloudNewer");
    expect(e.message).toContain("overwriteNewer: true");
  }
  await settle();
  expect(slots.peek(1).record.name).toBe("Chapter 5"); // nothing stored...
  expect(storage.get("saveCounter", 0)).toBe(2); // ...no counter handed out...
  expect(await platform.cloud.load("save.slot1")).toBe(newer); // ...nothing uploaded
  // the same with the player's choice
  const record = slots.write(1, save, { overwriteNewer: true });
  expect(record.counter).toBe(3);
  await settle();
  expect(await platform.cloud.load("save.slot1")).not.toBe(newer);
  expect(slots.cloudNewer.has(1)).toBe(false);
  expect(await slots.syncCloud()).toBe(false); // its own copy is not "newer" than itself
  // the autosave slot is guarded like the others: here nothing is in the cloud, so it saves
  slots.write(auto, save);
  expect(slots.peek(auto).status).toBe("used");
  clean();
});

test("cloud: a write before the start-up comparison is refused, and one racing it cannot get ahead of it", async () => {
  if (!hasSecret()) return;
  const { newer } = await olderThanTheCloud();
  const late = new Slots({ encrypt: true, cloud: true }); // a new session: nothing compared yet
  expect(() => late.write(1, { data: { gold: 7 } })).toThrow("was not compared");
  const pending = late.syncCloud();
  late.write(2, { data: { gold: 6 } }); // the wait is not over: the save stays on this device, nothing goes up
  expect(late.peek(2).record.data.gold).toBe(6);
  await pending;
  expect(() => late.write(1, { data: { gold: 7 } })).toThrow("the cloud holds a copy of it"); // the wait found it
  await settle();
  expect(await platform.cloud.load("save.slot1")).toBe(newer);
  expect(typeof (await platform.cloud.load("save.slot2"))).toBe("string"); // the device-only save reached the cloud once it was compared
  // the player keeps this device's copy: the slot may be saved, and that uploads over the cloud copy
  late.keepLocal(1);
  late.write(1, { data: { gold: 8 } }); // the player kept this device's copy: saving uploads it
  await settle();
  expect(await platform.cloud.load("save.slot1")).not.toBe(newer);
  // nobody signed in: nothing is uploaded, so nothing needs comparing
  game.platform.set({ signedIn: false });
  game.step(2);
  const offline = new Slots({ encrypt: true, cloud: true });
  expect(offline.write(2, { data: { gold: 1 } }).counter).toBeGreaterThan(0);
  clean();
});

test("cloud: a sign-in after the start-up comparison reopens it: nothing is compared for nobody, so the first write waits for it", async () => {
  if (!hasSecret()) return;
  const { newer } = await olderThanTheCloud();
  game.platform.set({ signedIn: false });
  game.step(2);
  const slots = new Slots({ encrypt: true, cloud: true });
  expect(await slots.syncCloud()).toBe(false); // the cloud answers nobody: nothing is compared
  slots.write(2, { data: { gold: 1 } }); // nobody signed in: no account, nothing is uploaded, nothing to guard
  // the player signs in a moment later
  game.platform.set({ signedIn: true });
  game.step(2);
  await settle();
  expect(() => slots.write(3, { data: { gold: 2 } })).toThrow("was not compared"); // the autosave of that moment
  expect(() => slots.write(1, { data: { gold: 2 } })).toThrow("was not compared");
  expect(await platform.cloud.load("save.slot1")).toBe(newer);
  await slots.syncCloud();
  expect(() => slots.write(1, { data: { gold: 2 } })).toThrow("the cloud holds a copy of it"); // now the newer copy is found
  slots.write(3, { data: { gold: 2 } }); // a slot without a cloud copy is free
  expect(slots.peek(3).status).toBe("used");
  expect(await platform.cloud.load("save.slot1")).toBe(newer);
  // the account signs out and in again: the comparison is made for the account, so it is made again
  game.platform.set({ signedIn: false });
  game.step(2);
  game.platform.set({ signedIn: true });
  game.step(2);
  await settle();
  expect(() => slots.write(3, { data: { gold: 3 } })).toThrow("was not compared");
  await slots.checkCloud(3);
  slots.write(3, { data: { gold: 3 } });
  clean();
});

test("cloud: restoring a slot counts as comparing it", async () => {
  if (!hasSecret()) return;
  await olderThanTheCloud();
  const slots = new Slots({ encrypt: true, cloud: true }); // a new session
  expect((await slots.restoreFromCloud(1, { force: true })).ok).toBe(true);
  slots.write(1, { data: { gold: 4 } }); // it is the cloud copy now: no comparison needed before the next save
  clean();
});

/** How many cloud.save requests the game has made so far. */
const cloudSaves = () => game.platform.calls().filter((c) => c.method === "cloud.save").length;

test("cloud: a player who is signed in but offline saves on this device only; a cloud copy another device made is asked about, not replaced", async () => {
  if (!hasSecret()) return;
  const { newer } = await olderThanTheCloud(); // here counter 1, the cloud holds the other device's counter 2; no base
  const slots = new Slots({ encrypt: true, cloud: true }); // a new session
  expect(() => slots.write(3, { data: { gold: 5 } })).toThrow("was not compared"); // nobody started a comparison: say so to the developer
  game.platform.respond("cloud.load", { error: "network" }, 6); // the six slots of the sync
  await slots.syncCloud();
  expect(slots.cloudNewer.size).toBe(0); // nothing is known
  const before = cloudSaves();
  const record = slots.write(3, { data: { gold: 5 }, name: "Subway" }); // the airplane-mode save: no throw
  slots.write(slots.AUTO, { data: { gold: 6 } });
  slots.write(1, { data: { gold: 7 }, name: "Chapter 8" }); // the slot the cloud holds the other device's save of
  await settle();
  expect(slots.peek(3).record.name).toBe("Subway");
  expect(slots.peek(1).record.name).toBe("Chapter 8");
  expect(record.counter).toBeGreaterThan(2);
  expect(cloudSaves()).toBe(before); // nothing was uploaded...
  expect(await platform.cloud.load("save.slot3")).toBe(undefined);
  expect(await platform.cloud.load("save.slot1")).toBe(newer); // ...the cloud copy is as it was
  expect(storage.problems.length).toBe(0);
  // the network is back: the slots nobody else touched go up, the one the other device saved is asked about
  expect(await slots.syncCloud()).toBe(true);
  await settle();
  expect(typeof (await platform.cloud.load("save.slot3"))).toBe("string");
  expect(typeof (await platform.cloud.load(`save.slot_${slots.AUTO}`))).toBe("string");
  expect(await platform.cloud.load("save.slot1")).toBe(newer); // never replaced without the player
  expect(slots.peek(1).cloudNewer).toBe(true);
  expect(slots.peek(1).record.name).toBe("Chapter 8"); // the offline save is still here
  expect(() => slots.write(1, { data: { gold: 8 } })).toThrow("the cloud holds a copy of it");
  slots.write(3, { data: { gold: 8 } }); // compared now: the ordinary path
  clean();
});

test("cloud: the cloud unchanged since this device saw it takes the offline save with no question, also after a restart", async () => {
  if (!hasSecret()) return;
  clean();
  platform.signIn();
  await settle();
  const first = new Slots({ encrypt: true, cloud: true });
  await first.syncCloud();
  first.write(1, { data: { gold: 1 }, name: "Online" }); // uploaded: the cloud copy is this device's now
  await settle();
  const online = await platform.cloud.load("save.slot1");
  expect(first.base(1).wrote).not.toBe(null); // sent: the base says so
  expect(first.base(1).seen).toBe(null); // (whether it arrived is not known)
  // the subway: a new session (a restart) finds the base in storage
  const second = new Slots({ encrypt: true, cloud: true });
  expect(second.base(1).wrote).toBe(first.base(1).wrote);
  game.platform.respond("cloud.load", { error: "network" }, 6);
  await second.syncCloud();
  for (let i = 0; i < 12; i++) second.write(1, { data: { gold: 2 + i }, name: `Offline ${i}` }); // more saves than any history would hold
  await settle();
  expect(second.base(1).wrote).toBe(first.base(1).wrote); // device-only saves do not touch the base
  expect(await platform.cloud.load("save.slot1")).toBe(online); // nothing went up
  expect(await second.syncCloud()).toBe(false); // the network is back: nobody else saved, no question
  await settle();
  expect(second.cloudNewer.size).toBe(0);
  expect(await platform.cloud.load("save.slot1")).not.toBe(online); // the offline save is in the cloud
  const copy = await second.cloudCopy(1);
  expect(JSON.parse(copy.text).name).toBe("Offline 11");
  clean();
});

test("cloud: two devices that both saved since they last met are both asked, and nothing is replaced", async () => {
  if (!hasSecret()) return;
  const { slots, newer, old } = await olderThanTheCloud(); // the other device uploaded `newer` after this device's `old`
  slots.markSeen(1, old); // this device saw `old` in the cloud once
  const phone = new Slots({ encrypt: true, cloud: true });
  game.platform.respond("cloud.load", { error: "network" }, 6);
  await phone.syncCloud();
  phone.write(1, { data: { gold: 9 }, name: "Phone, offline" }); // a higher counter than the cloud's: it is not about counters
  phone.write(1, { data: { gold: 10 }, name: "Phone, offline 2" });
  expect(phone.peek(1).record.counter).toBeGreaterThan(JSON.parse(old).counter + 1);
  await phone.syncCloud();
  await settle();
  expect(phone.peek(1).cloudNewer).toBe(true); // asked
  expect(await platform.cloud.load("save.slot1")).toBe(newer); // the other device's save is still there
  expect(phone.peek(1).record.name).toBe("Phone, offline 2"); // and so is this one
  // the player keeps this device's: the other device's copy is known now, so the save goes up
  phone.keepLocal(1);
  await phone.syncCloud();
  await settle();
  expect(phone.cloudNewer.size).toBe(0);
  expect(JSON.parse((await phone.cloudCopy(1)).text).name).toBe("Phone, offline 2");
  clean();
});

test("cloud: the cloud going back to an older copy is asked about, never answered with an upload (no ping-pong between two devices)", async () => {
  if (!hasSecret()) return;
  clean();
  platform.signIn();
  await settle();
  const one = new Slots({ encrypt: true, cloud: true });
  await one.syncCloud();
  one.write(1, { data: { gold: 1 }, name: "A" });
  await settle();
  const textA = await platform.cloud.load("save.slot1");
  one.write(1, { data: { gold: 2 }, name: "B" }); // device 1 uploads B
  await settle();
  const textB = await platform.cloud.load("save.slot1");
  expect(textB).not.toBe(textA);
  // device 2's player chose its copy A over B: the cloud holds A again
  await platform.cloud.save("save.slot1", textA);
  const again = new Slots({ encrypt: true, cloud: true }); // device 1 starts again
  expect(await again.checkCloud(1)).toBe(true); // A is not what it saw or wrote last (B): asked
  expect(await platform.cloud.load("save.slot1")).toBe(textA); // nothing was uploaded
  expect(again.peek(1).record.name).toBe("B");
  clean();
});

test("cloud: an upload that did not arrive is sent again with no question, and the bases of two accounts stay apart", async () => {
  if (!hasSecret()) return;
  clean();
  platform.signIn();
  await settle();
  const slots = new Slots({ encrypt: true, cloud: true });
  await slots.syncCloud();
  game.platform.respond("cloud.save", { error: "network" }, 1);
  slots.write(1, { data: { gold: 1 }, name: "Lost on the way" });
  await settle();
  expect(await platform.cloud.load("save.slot1")).toBe(undefined); // it did not arrive
  expect(slots.base(1).wrote).not.toBe(null);
  expect(await slots.checkCloud(1)).toBe(false); // the cloud has no copy: sent again, nothing asked
  await settle();
  expect(typeof (await platform.cloud.load("save.slot1"))).toBe("string");
  // another account's base is kept next to this one's, and is not read as this one's
  const text = storage.get("slot1");
  const mine = slots.base(1);
  storage.set(slots.baseKey, { ...storage.get(slots.baseKey), slot1: { ...storage.get(slots.baseKey).slot1, "a:other": { seen: "x:1", wrote: "y:1" } } });
  expect(slots.base(1)).toEqual(mine);
  slots.markSame(1, text);
  expect(storage.get(slots.baseKey).slot1["a:other"]).toEqual({ seen: "x:1", wrote: "y:1" });
  clean();
});

test("cloud: a device-only save is compared again by itself later in the session, when the next save comes", async () => {
  if (!hasSecret()) return;
  clean();
  platform.signIn();
  await settle();
  const slots = new Slots({ encrypt: true, cloud: true });
  game.platform.respond("cloud.load", { error: "network" }, 6);
  await slots.syncCloud();
  slots.write(1, { data: { gold: 1 }, name: "Offline" });
  await settle();
  expect(await platform.cloud.load("save.slot1")).toBe(undefined);
  for (let i = 0; i < 6 * 60; i++) game.step(1); // RETRY_FIRST seconds of game time later the network is back
  slots.write(2, { data: { gold: 2 } }); // an autosave: it asks the retry
  await settle();
  expect(typeof (await platform.cloud.load("save.slot1"))).toBe("string");
  expect(slots.deviceOnly.size).toBe(0);
  clean();
});

test("cloud: a comparison that has not been answered yet does not stop a save, and the answer then uploads it", async () => {
  if (!hasSecret()) return;
  clean();
  platform.signIn();
  await settle();
  game.platform.set({ delayFrames: 30 }); // every answer is held for 30 frames
  const slots = new Slots({ encrypt: true, cloud: true });
  const pending = slots.syncCloud();
  slots.write(1, { data: { gold: 1 }, name: "Waiting" }); // device only: the cloud has not answered
  expect(slots.peek(1).status).toBe("used");
  for (let i = 0; i < 400; i++) {
    for (let k = 0; k < 10; k++) await Promise.resolve();
    game.step(1);
  }
  await pending;
  game.platform.set({ delayFrames: 0 });
  await settle();
  expect(typeof (await platform.cloud.load("save.slot1"))).toBe("string"); // the answer found nobody else's copy and uploaded it
  clean();
});

test("cloud: a save made while the cloud copy is being read is not called older than itself", async () => {
  if (!hasSecret()) return;
  const { slots } = await olderThanTheCloud(); // here: counter 1, cloud: counter 2
  const pending = slots.checkCloud(1);
  slots.write(1, { data: { gold: 3 } }, { overwriteNewer: true }); // counter 3, saved during the wait
  expect(await pending).toBe(false);
  expect(slots.cloudNewer.has(1)).toBe(false);
  clean();
});

test("cloud: two devices that saved from the same point (equal counters, different saves) are told apart", async () => {
  if (!hasSecret()) return;
  clean();
  platform.signIn();
  await settle();
  const slots = new Slots({ encrypt: true, cloud: true });
  await slots.syncCloud();
  slots.write(1, { data: { gold: 1 }, name: "Device A" });
  await settle();
  const fromA = await platform.cloud.load("save.slot1");
  // this device saves the same counter with another text; the engine uploads it, then device A's copy is put back
  storage.set("slot1", JSON.stringify({ version: 0, counter: 1, name: "Device B", chapter: 0, playTime: 0, pic: null, data: { gold: 2 } }), slots.storeOptions());
  await settle();
  await platform.cloud.save("save.slot1", fromA);
  storage.remove(slots.baseKey); // this device is B: it never saw A's copy
  expect(await slots.checkCloud(1)).toBe(true);
  expect(slots.peek(1).record.name).toBe("Device B"); // the player decides which one stays
  slots.keepLocal(1);
  expect(await slots.checkCloud(1)).toBe(false);
  clean();
});

test("a slot the secret store would not open is damaged with its reason, and a cloud copy is offered and restored", async () => {
  clean();
  const key = "slot2";
  const real = Object.getOwnPropertyDescriptor(storage, "problems");
  const restoreReal = storage.restoreFromCloud;
  let restored = null;
  let list = [{ key, reason: "rolledBack", message: "an older copy of this save was put back", cloud: true }];
  Object.defineProperty(storage, "problems", { configurable: true, get: () => list });
  storage.restoreFromCloud = async (k) => {
    if (k !== key) throw new Error("the cloud holds no copy"); // the other slots are empty and have none
    restored = k;
    list = [];
    storage.set(k, JSON.stringify({ version: 0, counter: 4, name: "From the cloud", chapter: 2, playTime: 5, pic: null, data: { gold: 3 } }));
  };
  try {
    const slots = new Slots({ encrypt: true, cloud: true });
    const p = slots.peek(2);
    expect(p.status).toBe("damaged");
    expect(p.problem).toBe("rolledBack");
    expect(p.cloud).toBe(true);
    expect(p.reason).toContain("older copy");
    expect(p.hint).toContain("restoreFromCloud");
    const menus = new MenuStack(null);
    const screen = new SlotScreen(menus, { slots, launch: () => ({ ok: true }) });
    screen.open("load");
    game.step(2);
    expect(label("slot_2")).toContain("restore the cloud copy");
    expect(world.find("slot_2").get("Button").interactable).toBe(true); // picking it restores the copy
    expect(world.find("slots_note").get("Text").text).toContain("older than the last save");
    game.click(world.find("slot_2"));
    await settle();
    expect(restored).toBe(key);
    expect(world.find("slots_note").get("Text").text).toBe("Slot 2 restored from the cloud.");
    expect(label("slot_2")).toContain("From the cloud");
    // a problem without a cloud copy is not offered: the row is damaged and cannot be picked, only deleted
    list = [{ key, reason: "keyLost", message: "the key is gone", cloud: false }];
    expect(slots.peek(2).cloud).toBe(false);
    screen.message = "";
    screen.refresh();
    expect(label("slot_2")).toContain("damaged");
    expect(world.find("slot_2").get("Button").interactable).toBe(false);
    expect(world.find("slots_note").get("Text").text).toContain("lost the key");
    screen.dispose();
  } finally {
    Object.defineProperty(storage, "problems", real);
    storage.restoreFromCloud = restoreReal;
  }
});

test("requireEncrypted: a slot that is not sealed is damaged, a sealed one loads, and it needs encrypt", () => {
  clean();
  expect(() => new Slots({ requireEncrypted: true })).toThrow("requireEncrypted needs encrypt: true");
  expect(() => new Slots({ encrypt: true, requireEncrypted: "yes" })).toThrow("requireEncrypted must be true or false");
  if (!hasSecret()) return;
  const strict = new Slots({ encrypt: true, requireEncrypted: true });
  strict.write(1, { data: { gold: 1 } });
  expect(strict.peek(1).status).toBe("used");
  // A player replaced the sealed file by a hand-written plain one: it does not load.
  storage.set("slot2", JSON.stringify({ version: 0, counter: 9, name: "edited", data: { gold: 999999 } }));
  const p = strict.peek(2);
  expect(p.status).toBe("damaged");
  expect(p.reason).toContain("not encrypted");
  expect(p.hint).toBe("Delete the slot.");
  expect(strict.last()).toBe(1);
  // The default still reads it (a game that turns encrypt on later keeps its old saves), and delete clears the damaged row.
  expect(new Slots({ encrypt: true }).peek(2).record.data.gold).toBe(999999);
  strict.remove(2);
  expect(strict.peek(2).status).toBe("empty");
});

test("the cloud: a save is uploaded, a delete removes the copy, the higher counter wins, failures never lose the local save", async () => {
  clean();
  const slots = makeSlots();
  slots.write(2, { data: { level: 1 }, name: "Cloudy" });
  await settle();
  expect(Object.keys(game.platform.state().fake.cloud)).toContain("slot2");
  expect(JSON.parse(await platform.cloud.load("slot2")).name).toBe("Cloudy");
  slots.remove(2);
  await settle();
  expect(Object.keys(game.platform.state().fake.cloud)).not.toContain("slot2");
  expect(await slots.syncCloud()).toBe(false);
  expect(slots.peek(2).status).toBe("empty");

  const rec = (counter, name) => JSON.stringify({ counter, name, chapter: 1, playTime: 10, pic: null, data: { level: 1 } });
  storage.set("slot1", rec(2, "local old"));
  storage.set("slot2", rec(9, "local new"));
  storage.set("slot3", "{ damaged");
  await platform.cloud.save("slot1", rec(4, "cloud new"));
  await platform.cloud.save("slot2", rec(3, "cloud old"));
  await platform.cloud.save("slot3", rec(1, "cloud only"));
  expect(await slots.syncCloud()).toBe(true);
  expect(slots.peek(1).record.name).toBe("cloud new");
  expect(slots.peek(2).record.name).toBe("local new");
  expect(JSON.parse(await platform.cloud.load("slot2")).counter).toBe(9); // the better local one went up
  expect(slots.peek(3).record.name).toBe("cloud only");

  game.platform.respond("cloud.save", { error: "network" });
  expect(slots.write(1, { data: { level: 1 }, name: "Offline" })).toBeTruthy();
  await settle();
  expect(slots.peek(1).record.name).toBe("Offline");
  game.platform.set({ backend: "none" }); // no store: nothing to do
  expect(await slots.syncCloud()).toBe(false);
  expect(slots.write(2, { data: { level: 1 }, name: "No store" })).toBeTruthy();
  game.platform.reset();
});

test("the screen saves: a click on a slot asks for a name; typing one and Save writes it with the picture", () => {
  const { slots, menus } = openScreen("save");
  expect(world.find("slots").active).toBe(true);
  expect(world.find("slots_title").get("Text").text).toBe("Save game");
  expect(world.find("slot_auto").get("Button").interactable).toBe(false); // the autosave is never a target
  expect(label("slot_1")).toBe("Slot 1: empty");
  expect(ui.focused.id).toBe("slot_1");
  game.click(world.find("slot_1"));
  game.step(2);
  expect(menus.top).toBe("slot_dialog");
  const field = world.find("save_name").get("TextField");
  expect(field.text).toBe("Level 3"); // the default name
  field.text = "";
  game.typeText("Pale oil");
  game.step(2);
  game.click(world.find("dialog_confirm"));
  game.step(2);
  const r = slots.peek(1).record;
  expect([r.name, r.chapter, r.playTime, r.pic]).toEqual(["Pale oil", 3, 3725.5, PNG]);
  expect(r.data).toEqual({ level: 3, gold: 40, seconds: 3725.5 });
  expect(menus.top).toBe("slots");
  expect(label("slot_1")).toBe("Slot 1: Pale oil\nChapter 3, 1:02:05");
  expect(world.find("slots_note").get("Text").text).toBe("Saved to slot 1.");
  expect(world.find("pic_1").get("Panel").texture).not.toBe("");
  expect(world.find("pic_2").get("Panel").texture).toBe("");
});

test("an empty name saves under the default one; cancel writes nothing and Escape closes the dialog before the screen", () => {
  const { slots, menus, screen } = openScreen("save");
  game.click(world.find("slot_2"));
  game.step(2);
  world.find("save_name").get("TextField").text = "   ";
  game.click(world.find("dialog_confirm"));
  game.step(2);
  expect(slots.peek(2).record.name).toBe("Level 3");
  game.click(world.find("slot_3"));
  game.step(2);
  expect(screen.dialogOpen).toBe(true);
  expect(screen.cancel()).toBe(true); // what the host's ui.on("cancel") handler asks first
  game.step(1);
  expect(menus.top).toBe("slots");
  expect(slots.peek(3).status).toBe("empty");
  expect(screen.cancel()).toBe(false); // nothing to close: the host goes back itself
});

test("the screen loads: only used slots can be picked, and the slot's data reaches launch()", () => {
  const state = { busy: false, level: 3, loaded: [] };
  clean();
  const first = makeSlots();
  first.write(4, { data: { level: 2, gold: 7, seconds: 9 }, name: "Night 4", chapter: 2, playTime: 9 });
  storage.set("slot5", "{ damaged");
  const menus = new MenuStack(null);
  const screen = new SlotScreen(menus, { slots: makeSlots(), launch: (data) => (state.loaded.push(data), { ok: true }) });
  screen.open("load");
  game.step(2);
  expect(world.find("slots_title").get("Text").text).toBe("Load game");
  expect(ui.focused.id).toBe("slot_4"); // the first used slot
  expect(world.find("slot_1").get("Button").interactable).toBe(false);
  expect(label("slot_5")).toContain("damaged");
  expect(world.find("slots_note").get("Text").text).toContain("cannot be read");
  game.click(world.find("slot_1"));
  game.step(1);
  expect(state.loaded.length).toBe(0);
  game.click(world.find("slot_4"));
  game.step(1);
  expect(state.loaded).toEqual([{ level: 2, gold: 7, seconds: 9 }]);
  screen.dispose();
});

test("a load that fails says why on the screen", () => {
  clean();
  const slots = makeSlots();
  slots.write(1, { data: { level: 1 }, name: "Broken" });
  const screen = new SlotScreen(new MenuStack(null), { slots, launch: () => ({ ok: false, message: "the level is gone", hint: "Start again." }) });
  screen.open("load");
  game.step(2);
  game.click(world.find("slot_1"));
  game.step(1);
  expect(world.find("slots_note").get("Text").text).toBe("the level is gone. Start again.");
});

test("a delete asks first and removes the slot and its cloud copy", async () => {
  const { slots } = openScreen("load", undefined, (slots) => slots.write(3, { data: { level: 1 }, name: "Under the stairs" }));
  await settle();
  expect(Object.keys(game.platform.state().fake.cloud)).toContain("slot3");
  expect(label("slot_3")).toContain("Under the stairs");
  game.click(world.find("delete_3"));
  game.step(2);
  expect(world.find("slot_dialog").active).toBe(true);
  expect(world.find("save_name").active).toBe(false); // a delete asks, it does not name
  game.click(world.find("dialog_confirm"));
  game.step(2);
  await settle();
  expect(slots.peek(3).status).toBe("empty");
  expect(label("slot_3")).toBe("Slot 3: empty");
  expect(Object.keys(game.platform.state().fake.cloud)).not.toContain("slot3");
});

test("a game that cannot be saved right now greys the slots out and says why", () => {
  const { slots, menus } = openScreen("save", { busy: true, level: 1, loaded: [] });
  expect(world.find("slot_1").get("Button").interactable).toBe(false);
  expect(world.find("slots_note").get("Text").text).toBe("You cannot save right now.");
  game.click(world.find("slot_1"));
  game.step(1);
  expect(menus.top).toBe("slots"); // no dialog
  expect(slots.peek(1).status).toBe("empty");
});

/** A screen opened while the cloud holds a better copy of slot 4; counts how often it draws its rows. */
async function openWithCloudCopy() {
  clean();
  const slots = makeSlots();
  await platform.cloud.save("slot4", JSON.stringify({ counter: 5, name: "From the cloud", chapter: 1, playTime: 1, pic: null, data: { level: 1 } }));
  const screen = new SlotScreen(new MenuStack(null), { slots });
  const counter = { draws: 0 };
  const draw = screen.refresh.bind(screen);
  screen.refresh = () => (counter.draws++, draw());
  screen.open("load"); // draws the rows once; the store's answer comes later, not before this test lets a frame or a Promise through
  return { slots, counter };
}

test("the cloud answer redraws the screen while its scene is current", async () => {
  const { counter } = await openWithCloudCopy();
  const before = counter.draws;
  await settle();
  expect(counter.draws).toBeGreaterThan(before);
  expect(label("slot_4")).toContain("From the cloud");
});

test("the cloud answer draws nothing into a scene that replaced the screen's", async () => {
  const { slots, counter } = await openWithCloudCopy();
  const before = counter.draws;
  const generation = scene.generation;
  game.loadJson({ format: "factoria.scene/1", entities: [] });
  game.step(2);
  expect(scene.generation).not.toBe(generation);
  await settle();
  expect(counter.draws).toBe(before);
  expect(slots.peek(4).record.name).toBe("From the cloud"); // the sync still stored the copy
});

test("Hangul: jamo make syllables, a final consonant moves to the next syllable, Delete takes the last jamo away", () => {
  const type = (...keys) => keys.reduce((text, ch) => hangulIme.compose(text, ch), "");
  expect(type("ㅎ", "ㅏ", "ㄴ", "ㄱ", "ㅡ", "ㄹ")).toBe("한글");
  expect(type("ㄱ", "ㅏ", "ㄱ", "ㅏ")).toBe("가가"); // 각 + ㅏ
  expect(type("ㄷ", "ㅏ", "ㄹ", "ㄱ", "ㅏ")).toBe("달가"); // 닭 + ㅏ: the second part of a compound final moves
  expect(type("ㅇ", "ㅗ", "ㅏ")).toBe("와"); // ㅗ + ㅏ = ㅘ
  expect(type("ㄱ", "ㅏ", "ㅃ")).toBe("가ㅃ"); // ㅃ cannot end a syllable
  expect(type("ㄱ", "ㅏ", "1", "ㄴ")).toBe("가1ㄴ"); // a digit ends the composition
  expect(type("ㅏ", "ㅏ")).toBe("ㅏㅏ");
  let text = "읽";
  const steps = [];
  for (let i = 0; i < 4; i++) steps.push((text = hangulIme.decompose(text)));
  expect(steps).toEqual(["일", "이", "ㅇ", ""]);
  expect(hangulIme.decompose("과")).toBe("고");
  expect(hangulIme.decompose("한글 ")).toBe("한글");
  expect(imeFor("ko-KR")).toBe(IME.ko);
  expect(imeFor("en").compose("a", "b")).toBe("ab");
  expect(keysFor("ko")).toContain("ㅎ");
  expect(keysFor("ko")).not.toContain("a");
});

test("the save dialog takes a Korean name from the pad: jamo become syllables, Delete takes one jamo away, Done saves", () => {
  const pad = game.gamepad(0);
  const { slots, menus } = openScreen("save");
  // The keyboard follows i18n.language; this test has no Korean table, so the language is answered by hand.
  const own = Object.getOwnPropertyDescriptor(i18n, "language");
  Object.defineProperty(i18n, "language", { get: () => "ko", configurable: true });
  try {
    pad.tap("A"); // on slot 1: the dialog opens, its name field takes the focus, and the keyboard opens for a pad player
    game.step(2);
    expect(menus.top).toBe("slot_dialog");
    const field = world.find("save_name").get("TextField");
    field.text = "";
    expect(world.find("keyboard").activeInHierarchy).toBe(true);
    const chars = keysFor("ko");
    const typeKey = (ch) => {
      const target = chars.indexOf(ch);
      const at = Number(ui.focused.id.slice("osk_key_".length));
      for (let i = 0; i < Math.abs((target % 10) - (at % 10)); i++) pad.tap(target % 10 > at % 10 ? "DpadRight" : "DpadLeft");
      for (let i = 0; i < Math.abs(Math.floor(target / 10) - Math.floor(at / 10)); i++) pad.tap(Math.floor(target / 10) > Math.floor(at / 10) ? "DpadDown" : "DpadUp");
      expect(ui.focused.get("Button").text).toBe(ch);
      pad.tap("A");
    };
    for (const ch of ["ㅎ", "ㅏ", "ㄴ", "ㄱ", "ㅡ", "ㄹ"]) typeKey(ch);
    expect(field.text).toBe("한글");
    expect(world.find("keyboard_preview").get("Text").text).toBe("한글_");
    for (let i = 0; i < 8 && ui.focused.id.startsWith("osk_key_"); i++) pad.tap("DpadDown");
    while (ui.focused.id !== "osk_delete") pad.tap("DpadRight");
    pad.tap("A"); // 글 -> 그
    expect(field.text).toBe("한그");
    while (ui.focused.id !== "osk_done") pad.tap("DpadRight");
    pad.tap("A");
    game.step(3);
    expect(slots.peek(1).record.name).toBe("한그");
    expect(menus.top).toBe("slots");
  } finally {
    if (own) Object.defineProperty(i18n, "language", own);
    else delete i18n.language;
  }
});

test("cloud: a base that cannot be stored (a full disk) does not fail a save that landed", async () => {
  if (!hasSecret()) return;
  clean();
  platform.signIn();
  await settle();
  const slots = new Slots({ encrypt: true, cloud: true });
  await slots.syncCloud();
  const realSet = storage.set;
  const realWarn = console.warn;
  const warnings = [];
  console.warn = (...a) => warnings.push(a.join(" "));
  storage.set = (key, ...rest) => {
    if (key === slots.baseKey) throw new Error("disk full");
    return realSet.call(storage, key, ...rest);
  };
  try {
    const record = slots.write(1, { data: { gold: 1 }, name: "Landed" }); // no throw: the save was written and sent
    expect(record.name).toBe("Landed");
    expect(slots.last()).toBe(1); // the last slot was updated after the base
    expect(warnings.some((w) => w.includes("base of slot 1") && w.includes("disk full"))).toBe(true);
  } finally {
    storage.set = realSet;
    console.warn = realWarn;
  }
  await settle();
  expect(typeof (await platform.cloud.load("save.slot1"))).toBe("string");
  clean();
});

test("cloud: a half-done upload (the save went out, the cloud kept the old copy) is asked about once", async () => {
  if (!hasSecret()) return;
  clean();
  platform.signIn();
  await settle();
  const slots = new Slots({ encrypt: true, cloud: true });
  await slots.syncCloud();
  slots.write(1, { data: { gold: 1 }, name: "A" });
  await settle();
  const textA = await platform.cloud.load("save.slot1");
  game.platform.respond("cloud.save", { error: "network" }, 1);
  slots.write(1, { data: { gold: 2 }, name: "B" }); // online: sent, but the cloud keeps A
  await settle();
  expect(await platform.cloud.load("save.slot1")).toBe(textA);
  const again = new Slots({ encrypt: true, cloud: true }); // a restart
  expect(await again.checkCloud(1)).toBe(true); // asked
  expect(await again.checkCloud(1)).toBe(true); // (still marked; nothing was uploaded behind the player's back)
  expect(await platform.cloud.load("save.slot1")).toBe(textA);
  again.keepLocal(1); // the player keeps B: it goes up now
  await settle();
  expect(await again.checkCloud(1)).toBe(false); // not asked again
  expect(JSON.parse((await again.cloudCopy(1)).text).name).toBe("B");
  clean();
});

test("cloud: keepLocal uploads at once, also a device-only save; the second device is asked in its turn", async () => {
  if (!hasSecret()) return;
  const { newer, old } = await olderThanTheCloud(); // here `old`, the cloud holds `newer`, no base
  const slots = new Slots({ encrypt: true, cloud: true }); // a new session
  game.platform.respond("cloud.load", { error: "network" }, 6);
  await slots.syncCloud();
  slots.write(1, { data: { gold: 9 }, name: "Offline here" }); // device only
  await settle();
  expect(slots.deviceOnly.has(1)).toBe(true);
  expect(await slots.syncCloud()).toBe(true); // the network is back: another copy is in the cloud
  expect(slots.peek(1).cloudNewer).toBe(true);
  expect(slots.deviceOnly.has(1)).toBe(true); // the save is still waiting while the slot is marked
  expect(await platform.cloud.load("save.slot1")).toBe(newer);
  slots.keepLocal(1);
  await settle();
  expect(slots.deviceOnly.has(1)).toBe(false);
  expect(JSON.parse((await slots.cloudCopy(1)).text).name).toBe("Offline here"); // uploaded, with no further sync
  // the other device still holds `newer` as its own save (the base says it wrote it): the cloud is another copy for it
  const other = JSON.stringify({ version: 0, counter: 2, name: "Chapter 7", chapter: 7, playTime: 0, pic: null, data: { gold: 2 } });
  storage.set("slot1", other, { ...slots.storeOptions(), upload: false });
  slots.setBase(1, { seen: null, wrote: hashText(other) });
  const hop = await slots.checkCloud(1);
  expect(hop).toBe(true); // the second hop asks too
  slots.keepLocal(1);
  await settle();
  expect(await slots.checkCloud(1)).toBe(false);
  expect(JSON.parse((await slots.cloudCopy(1)).text).name).toBe("Chapter 7"); // the other device's save is back (sealed again)
  expect(old).not.toBe(newer);
  clean();
});

test("cloud: the base of an older format ({ account, hashes }) asks once and loses no save", async () => {
  if (!hasSecret()) return;
  const { slots, newer, old } = await olderThanTheCloud();
  storage.set(slots.baseKey, { slot1: { account: "x", hashes: [hashText(newer), hashText(old)] } });
  expect(slots.base(1)).toEqual({ seen: null, wrote: null });
  expect(await slots.checkCloud(1)).toBe(true); // asked once
  expect(slots.peek(1).record.name).toBe("Chapter 5"); // this device's save is still here
  expect(await platform.cloud.load("save.slot1")).toBe(newer); // and so is the cloud's
  slots.keepLocal(1);
  await settle();
  expect(storage.get(slots.baseKey).slot1.hashes).toBe(undefined); // the old fields are gone
  expect(await slots.checkCloud(1)).toBe(false);
  clean();
});

test("cloud: a cloud copy that does not open counts as none and the console says which slot", async () => {
  if (!hasSecret()) return;
  await olderThanTheCloud();
  await platform.cloud.save("save.slot1", "this is not a save");
  const slots = new Slots({ encrypt: true, cloud: true });
  const realWarn = console.warn;
  const warnings = [];
  console.warn = (...a) => warnings.push(a.join(" "));
  try {
    expect(await slots.checkCloud(1)).toBe(false);
  } finally {
    console.warn = realWarn;
  }
  expect(warnings.some((w) => w.includes("slot 1") && w.includes("does not open here"))).toBe(true);
  clean();
});

test("cloud: keepLocal whose upload does not arrive is not asked about again, and the next comparison sends the save", async () => {
  if (!hasSecret()) return;
  const { slots, newer } = await olderThanTheCloud(); // here "Chapter 5", the cloud holds "Chapter 7", no base
  expect(await slots.checkCloud(1)).toBe(true);
  game.platform.respond("cloud.save", { error: "network" }, 1);
  slots.keepLocal(1); // the engine's copy-up fails: the storage.set itself does not throw
  await settle();
  expect(await platform.cloud.load("save.slot1")).toBe(newer); // nothing arrived
  expect(await slots.checkCloud(1)).toBe(false); // the cloud copy is the one the player replaced: no second question
  await settle();
  expect(JSON.parse((await slots.cloudCopy(1)).text).name).toBe("Chapter 5"); // this device's save went up silently
  clean();
});
