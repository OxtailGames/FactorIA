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

test("the camera quantizes to a 16-colour palette", () => {
  const scene = read("scenes/main.scene.json");
  const camera = scene.entities.find((e) => e.components.Camera && e.components.Camera.primary);
  expect(camera === undefined).toBe(false);
  const post = camera.components.PostProcess;
  expect(post.paletteEnabled).toBe(true);
  expect(post.palette).toBe("pc16");
});
