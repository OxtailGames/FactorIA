// The dialogue box (scripts/ui/dialogue_box.js): it shows the events of a DialogueRunner. The scene is built here and the events
// are sent by the test (world.emit), the box's calls go to a recorder, so this test passes in any game that has the part and no
// conversation file is needed.
import { test, expect, game } from "factoria:test";
import { world, ui, storage } from "factoria";
import * as settings from "../scripts/settings.js";

const text = () => world.find("dialogue_text")?.get("Text");
const LINE = { entity: "elder", id: "a1", speaker: "Elder", speakerId: "elder", text: "Welcome, traveller. The road is long.", voice: "" };
const CHOICES = {
  entity: "elder",
  node: "ask",
  choices: [
    { index: 0, id: "c1", text: "Who are you?", enabled: true, reason: "" },
    { index: 1, id: "c2", text: "Buy a drink", enabled: false, reason: "Not enough gold." },
    { index: 2, id: "c3", text: "Leave", enabled: true, reason: "" },
  ],
};

/** A scene with the box's entity; `calls` records what the box asks of the conversation. */
function open(textSpeed = 10) {
  storage.set("settings", { ...settings.load(), textSpeed, readAloud: false });
  game.setAccessibility({ reduceMotion: false });
  game.loadJson({ format: "factoria.scene/1", entities: [{ id: "box_host", components: { Script: { path: "scripts/ui/dialogue_box.js" } } }] });
  game.step(2);
  const calls = [];
  const host = world.find("box_host");
  const box = host.behaviour;
  box.api = { advance: (e) => calls.push(["advance", e]), choose: (i, e) => calls.push(["choose", i, e]) };
  return { calls, box };
}
function send(name, data) {
  world.emit(name, data);
  game.step(2);
}

test("a line shows its speaker and is typed out; the first press completes it and the second advances", () => {
  const { calls } = open(10);
  expect(world.find("dialogue_box")).toBe(null);
  send("dialogue.line", LINE);
  expect(world.find("dialogue_speaker").get("Text").text).toBe("Elder");
  expect(text().text).toBe(LINE.text);
  expect(ui.focused.id).toBe("dialogue_next");
  const early = text().visibleCharacters;
  expect(early).toBeGreaterThanOrEqual(0);
  expect(early).toBeLessThan(LINE.text.length);
  game.step(30);
  expect(text().visibleCharacters).toBeGreaterThan(early); // 10 characters a second
  expect(text().visibleCharacters).toBeLessThan(LINE.text.length);
  game.click("dialogue_next"); // first press: the whole line
  game.step(2);
  expect(text().visibleCharacters).toBe(-1);
  expect(calls).toEqual([]);
  game.click("dialogue_next"); // second press: on
  game.step(2);
  expect(calls).toEqual([["advance", "elder"]]);
});

test("a text speed of 0, or reduce motion, shows the whole line at once", () => {
  open(0);
  send("dialogue.line", LINE);
  expect(text().visibleCharacters).toBe(-1);
  open(10);
  game.setAccessibility({ reduceMotion: true });
  send("dialogue.line", LINE);
  expect(text().visibleCharacters).toBe(-1);
  game.setAccessibility({ reduceMotion: false });
});

test("the choices: the arrows skip the disabled one, which shows why; a choice is sent by position", () => {
  const { calls } = open(0);
  send("dialogue.line", LINE);
  send("dialogue.choices", CHOICES);
  expect(world.find("dialogue_next").active).toBe(false);
  expect(ui.focused.id).toBe("dialogue_choice_0");
  expect(world.find("dialogue_choice_1").get("Button").interactable).toBe(false);
  expect(world.find("dialogue_choice_1_reason").get("Text").text).toContain("Not enough gold.");
  game.tap("ui_down");
  game.step(2);
  expect(ui.focused.id).toBe("dialogue_choice_2");
  game.click("dialogue_choice_1"); // disabled: nothing
  game.step(2);
  expect(calls).toEqual([]);
  game.tap("ui_submit");
  game.step(2);
  expect(calls).toEqual([["choose", 2, "elder"]]);
});

test("the box closes on dialogue.ended, and a line of another runner is ignored when the box has a runner", () => {
  const { box } = open(0);
  box.runner = "other";
  send("dialogue.line", LINE);
  expect(world.find("dialogue_box")).toBe(null);
  box.runner = "";
  send("dialogue.line", LINE);
  expect(world.find("dialogue_box")).not.toBe(null);
  send("dialogue.ended", { entity: "elder", reason: "end" });
  game.step(2);
  expect(world.find("dialogue_box")).toBe(null);
});

test("with the read-aloud option on, a line is said with its speaker", () => {
  open(0);
  storage.set("settings", { ...settings.load(), readAloud: true });
  send("dialogue.line", LINE);
  expect(game.spoken().map((s) => s.text)).toContain("Elder: Welcome, traveller. The road is long.");
});
