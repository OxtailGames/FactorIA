// The motion of the menu kit (docs/MENUS.md, "Motion and screen transitions"): a pushed panel appears with its transition, a pop removes the panel
// after its leave, the pointer and the navigation do nothing while it plays, back() during it finishes it, reduce motion
// plays a short fade, and the family "none" switches panels at once, as the kit always did.
import { test, expect, game } from "factoria:test";
import { scene, world, ui } from "factoria";
import { MenuStack } from "../scripts/ui/menu_stack.js";

/** Loads the title screen and builds a stack over it. */
function openMenu(options) {
  scene.load("scenes/menu.scene.json");
  game.step(30); // the first appear of the title screen is over
  return new MenuStack("main_menu", options);
}

test("a pushed panel appears with its transition and the one under it leaves", () => {
  const menus = openMenu();
  menus.show("credits", { transition: "slideLeft" });
  expect(menus.top).toBe("credits");
  expect(menus.transitioning).toBe(true);
  expect(world.find("credits").active).toBe(true);
  expect(world.find("credits").get("UiMotion").appear).toBe("slideLeft");
  expect(world.find("main_menu").get("UiMotion").leaving).toBe(true);
  game.step(5);
  expect(world.find("main_menu").active).toBe(true); // still leaving
  game.step(30);
  expect(menus.transitioning).toBe(false);
  expect(world.find("main_menu").active).toBe(false);
  expect(world.find("credits").active).toBe(true);
});

test("a pop removes the panel after its leave and brings the focus back", () => {
  const menus = openMenu();
  game.step(2);
  ui.focus(world.find("credits_button"));
  menus.show("credits");
  game.step(30);
  expect(menus.back()).toBe(true);
  expect(world.find("credits").get("UiMotion").leaving).toBe(true);
  expect(world.find("credits").active).toBe(true);
  expect(world.find("main_menu").get("UiMotion").appear).toBe("fade");
  game.step(30);
  expect(world.find("credits").active).toBe(false);
  expect(world.find("main_menu").active).toBe(true);
  expect(ui.focused.id).toBe("credits_button");
  expect(menus.back()).toBe(false); // the root stays
});

test("the pointer and the navigation do nothing while a transition plays", () => {
  const menus = openMenu();
  game.step(2);
  menus.show("credits", { duration: 0.5 });
  game.step(3);
  expect(menus.transitioning).toBe(true);
  const clicks = [];
  ui.on("click", (e) => clicks.push(e.id));
  game.click("credits_back");
  game.step(1);
  expect(clicks.length).toBe(0);
  game.step(40);
  expect(menus.transitioning).toBe(false);
  game.click("credits_back");
  game.step(1);
  expect(clicks).toContain("credits_back");
});

test("back() during a transition finishes it and closes the panel", () => {
  const menus = openMenu();
  menus.show("credits", { duration: 0.5 });
  game.step(3);
  expect(menus.back()).toBe(true);
  expect(menus.top).toBe("main_menu");
  expect(world.find("main_menu").active).toBe(true);
  game.step(40);
  expect(menus.transitioning).toBe(false);
  expect(world.find("credits").active).toBe(false);
  expect(world.find("main_menu").active).toBe(true);
});

test("reduce motion turns a slide into a short fade", () => {
  game.setAccessibility({ reduceMotion: true });
  const menus = openMenu();
  menus.show("credits", { transition: "slideLeft", duration: 0.5 });
  const m = world.find("credits").get("UiMotion");
  expect(m.appear).toBe("fade");
  expect(m.appearDuration).toBeLessThan(0.2);
  game.step(30);
  expect(menus.transitioning).toBe(false);
  game.setAccessibility({ reduceMotion: false });
});

test("replace swaps the top panel and keeps the root under it", () => {
  const menus = openMenu();
  menus.show("credits");
  game.step(30);
  menus.replace("options");
  game.step(30);
  expect(menus.top).toBe("options");
  expect(world.find("credits").active).toBe(false);
  menus.back();
  game.step(30);
  expect(menus.top).toBe("main_menu");
  expect(world.find("main_menu").active).toBe(true);
});

test("the family none switches panels at once, with no UiMotion and no blocker", () => {
  const menus = openMenu({ motion: "none" });
  menus.show("credits");
  expect(menus.transitioning).toBe(false);
  expect(world.find("main_menu").active).toBe(false);
  expect(world.find("credits").active).toBe(true);
  expect(world.find("credits").has("UiMotion")).toBe(false);
  menus.back();
  expect(world.find("main_menu").active).toBe(true);
  expect(world.find("credits").active).toBe(false);
});

test("the family gives buttons their feedback, and an unknown one teaches", () => {
  const subtle = openMenu();
  expect(world.find("play").get("UiMotion").hover).toBe("scale");
  expect(subtle.motion).toBe("subtle");
  const bouncy = openMenu({ motion: "bouncy" });
  bouncy.show("credits");
  expect(world.find("credits_back").get("UiMotion").hover).toBe("pop");
  expect(() => new MenuStack("main_menu", { motion: "wobbly" })).toThrow(/subtle/);
  expect(() => bouncy.show("credits", { transition: "spin" })).toThrow(/slideLeft/);
});
