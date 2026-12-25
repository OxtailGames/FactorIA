import { test, expect, game } from "factoria:test";

const x = (id) => game.find(id).get("Transform").position[0];
const score = () => game.find("score").get("Text").text;

function start() {
  game.load("scenes/main.scene.json");
  game.step(1);
}

test("each half of the keyboard moves its own fighter", () => {
  start();
  game.keyDown("D");
  game.step(30);
  game.keyUp("D");
  expect(x("p1")).toBeGreaterThan(-150);
  expect(x("p2")).toBe(150);
  game.keyDown("Left");
  game.step(30);
  game.keyUp("Left");
  expect(x("p2")).toBeLessThan(150);
});

test("a shove from close by sends the other off the platform and scores", () => {
  start();
  game.keyDown("D");
  game.step(70); // walk up to the other one
  game.keyUp("D");
  for (let i = 0; i < 5 && score() === "0 : 0"; i++) {
    game.tap("shove");
    game.keyDown("D");
    game.step(40);
    game.keyUp("D");
  }
  expect(score()).toBe("1 : 0");
});

test("whoever walks off the edge gives the point away, and both start again", () => {
  start();
  game.keyDown("A");
  game.step(60);
  game.keyUp("A");
  expect(score()).toBe("0 : 1");
  game.step(60);
  expect(x("p1")).toBe(-150);
  expect(x("p2")).toBe(150);
});

test("the third point wins and the next round starts from nothing", () => {
  start();
  for (let i = 0; i < 3; i++) {
    game.keyDown("A");
    game.step(60);
    game.keyUp("A");
    if (i < 2) game.step(60);
  }
  expect(score()).toBe("0 : 3\nPlayer 2 wins");
  game.step(240);
  expect(score()).toBe("0 : 0");
});
