// The motion of the menu kit (docs/menus/MENUS_HOW.md, "Motion and screen transitions"): a pushed panel appears with its transition, a pop removes the panel
// after its leave, the pointer and the navigation do nothing while it plays, back() during it finishes it, reduce motion
// plays a short fade, and the family "none" switches panels at once, as the kit always did.
import { test, expect, game } from "factoria:test";
import { scene, world, ui, time } from "factoria";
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

test("show and replace of a panel that does not exist throw, and leave the stack as it was", () => {
  const menus = openMenu();
  expect(() => menus.show("missing_panel")).toThrow(/no entity with id "missing_panel"/);
  expect(() => menus.replace("missing_panel")).toThrow(/menu.scene.json/);
  expect(menus.top).toBe("main_menu");
  expect(menus.transitioning).toBe(false);
  expect(world.find("main_menu").active).toBe(true);
});

test("a bad show during a transition changes nothing: the transition goes on", () => {
  const menus = openMenu();
  menus.show("credits", { duration: 0.5 });
  game.step(3);
  expect(() => menus.show("missing_panel")).toThrow(/no entity/);
  expect(() => menus.replace("options", { transition: "spin" })).toThrow(/slideLeft/);
  expect(menus.transitioning).toBe(true);
  expect(menus.top).toBe("credits");
  game.step(40);
  expect(menus.transitioning).toBe(false);
});

test("a blocker whose script never runs is removed by the engine soon after the transition's end", () => {
  game.expectErrors(/does_not_exist/); // the engine says which script it could not load
  const menus = openMenu();
  const saved = MenuStack.scriptPath;
  try {
    MenuStack.scriptPath = "scripts/ui/does_not_exist.js";
    menus.show("credits", { duration: 0.2 });
    expect(menus.transitioning).toBe(true);
    game.step(60); // 1 s: past 0.2 s + 0.25 s
  } finally {
    MenuStack.scriptPath = saved;
  }
  expect(menus.transitioning).toBe(false);
  const clicks = [];
  ui.on("click", (e) => clicks.push(e.id));
  game.click("credits_back");
  game.step(1);
  expect(clicks).toContain("credits_back");
});

test("a back() with a bad transition name throws before the stack changes", () => {
  const menus = openMenu();
  menus.show("credits");
  game.step(30);
  expect(() => menus.back({ transition: "spin" })).toThrow(/slideLeft/);
  expect(menus.top).toBe("credits");
  expect(world.find("credits").active).toBe(true);
  expect(menus.back()).toBe(true);
});

test("a transition replaces the appear and the leave of the panels and leaves the rest of their UiMotion alone", () => {
  const menus = openMenu();
  world.find("credits").add("UiMotion", { appear: "slideUp", hover: "pop", stagger: 0.5 });
  menus.show("credits", { transition: "fade" });
  const m = world.find("credits").get("UiMotion");
  expect(m.appear).toBe("fade");
  expect(m.hover).toBe("pop");
  expect(m.stagger).toBe(0.5);
});

test("two stacks each end their own transition, and a new stack does not end another's", () => {
  const a = openMenu();
  a.show("credits", { duration: 0.5 });
  const b = new MenuStack(null, { motion: "subtle" });
  expect(a.transitioning).toBe(true);
  expect(b.transitioning).toBe(false);
  b.show("options", { duration: 0.1 });
  expect(b.transitioning).toBe(true);
  game.step(15); // b (0.1 s) is over, a (0.5 s) is not
  expect(b.transitioning).toBe(false);
  expect(a.transitioning).toBe(true);
  game.step(40);
  expect(a.transitioning).toBe(false);
});

test("the focus does not move with the keyboard or the pad while a transition plays, and does after it", () => {
  const menus = openMenu();
  game.step(2);
  ui.focus(world.find("play"));
  menus.show("credits", { duration: 0.5 });
  game.step(1);
  const during = ui.focused ? ui.focused.id : null;
  game.tap("ui_down");
  game.step(2);
  game.gamepad(0).tap("DpadDown");
  game.step(2);
  expect(menus.transitioning).toBe(true);
  expect(ui.focused ? ui.focused.id : null).toBe(during);
  game.step(40);
  expect(menus.transitioning).toBe(false);
});

test("closeAll in the middle of a transition ends it, closes the panels and gives the input back", () => {
  const menus = openMenu();
  menus.show("credits", { duration: 0.5 });
  game.step(3);
  menus.closeAll();
  expect(menus.transitioning).toBe(false);
  expect(menus.top).toBe("main_menu");
  expect(world.find("main_menu").active).toBe(true);
  expect(world.find("credits").active).toBe(false);
  game.step(30);
  const clicks = [];
  ui.on("click", (e) => clicks.push(e.id));
  game.click("credits_button");
  game.step(1);
  expect(clicks).toContain("credits_button");
});

test("closeAll does nothing while a panel captures input (MenuStack.busy), like back()", () => {
  const menus = openMenu({ motion: "none" });
  menus.show("credits");
  MenuStack.busy = true;
  menus.closeAll();
  expect(menus.top).toBe("credits");
  MenuStack.busy = false;
  menus.closeAll();
  expect(menus.top).toBe("main_menu");
});

test("a transition runs on real time: it ends with time.scale 0", () => {
  const menus = openMenu();
  try {
    time.scale = 0;
    menus.show("credits", { duration: 0.2 });
    game.step(40);
  } finally {
    time.scale = 1;
  }
  expect(menus.transitioning).toBe(false);
  expect(world.find("main_menu").active).toBe(false);
});

test("a scene change in the middle of a transition does not leave the input blocked", () => {
  const menus = openMenu();
  menus.show("credits", { duration: 0.5 });
  game.step(3);
  scene.load("scenes/menu.scene.json");
  game.step(2);
  expect(menus.transitioning).toBe(false);
  const fresh = new MenuStack("main_menu");
  const clicks = [];
  ui.on("click", (e) => clicks.push(e.id));
  game.click("credits_button");
  game.step(1);
  expect(clicks).toContain("credits_button");
  expect(fresh.transitioning).toBe(false);
});
