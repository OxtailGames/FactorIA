import { test, expect } from "factoria:test";
import { fa } from "factoria";

// The README's table says what each look setting does; these two tests keep the starting values it names.
const read = (path) => JSON.parse(fa.call("fs.read", { path }).content);

test("the project draws a 320x240 picture in whole pixels", () => {
  const lowRes = read("factoria.json").render.lowRes;
  expect(lowRes.enabled).toBe(true);
  expect(lowRes.width).toBe(320);
  expect(lowRes.height).toBe(240);
  expect(lowRes.scaling).toBe("integer");
  expect(lowRes.filter).toBe("nearest");
});

test("the scene turns the console 3D look on", () => {
  const s = read("scenes/main.scene.json").settings;
  expect(s.retro3dVertexSnap).toBe(240);
  expect(s.retro3dAffine).toBe(true);
  expect(s.retro3dFilter).toBe("nearest");
  expect(s.retro3dColorDepth).toBe(5);
  expect(s.fogMode).toBe("linear");
});
