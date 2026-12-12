// The dialogue box (scripts/ui/dialogue_box.js) with a real conversation (assets/dialogue/box.dialogue): the engine's runner sends the
// events, the box shows them and its buttons call dialogue.advance and dialogue.choose. The voice clip of the first line plays with it
// and stops when the player moves on.
import { test, expect, game } from "factoria:test";
import { world, ui, audio, storage, dialogue } from "factoria";
import * as settings from "../scripts/settings.js";

const text = () => world.find("dialogue_text").get("Text").text;

test("a conversation from the first line to its end, with the voice of a line", () => {
  storage.set("settings", { ...settings.load(), textSpeed: 0, readAloud: false });
  game.loadJson({
    format: "factoria.scene/1",
    entities: [
      { id: "box_host", components: { Script: { path: "scripts/ui/dialogue_box.js" } } },
      { id: "elder", components: { DialogueRunner: { file: "assets/dialogue/box.dialogue" } } },
    ],
  });
  game.step(2);
  dialogue.start("elder");
  game.step(3);
  expect(text()).toBe("Welcome, traveller.");
  expect(audio.activeVoices().length).toBe(1);
  game.click("dialogue_next"); // textSpeed 0: the line is complete, one press advances
  game.step(3);
  expect(audio.activeVoices().length).toBe(0);
  expect(text()).toBe("The road is long.");
  game.click("dialogue_next");
  game.step(3);
  expect(ui.focused.id).toBe("dialogue_choice_0");
  expect(world.find("dialogue_choice_1_reason").get("Text").text).toContain("Not enough gold.");
  game.click("dialogue_choice_0");
  game.step(3);
  expect(text()).toBe("Just an old traveller.");
  game.click("dialogue_next");
  game.step(3);
  expect(world.find("dialogue_box")).toBe(null);
  expect(dialogue.state("elder").state).not.toBe("line");
});
