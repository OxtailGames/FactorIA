import { test, expect } from "factoria:test";
import { fa } from "factoria";

// The README names what makes the diorama look: these tests keep it in the starting scene.
const scene = () => JSON.parse(fa.call("fs.read", { path: "scenes/main.scene.json" }).content);
const component = (name) => scene().entities.filter((e) => e.components[name]).map((e) => e.components[name]);

test("the camera looks down through a narrow lens with the tilt-shift blur on", () => {
  const cam = scene().entities.find((e) => e.components.Camera);
  expect(cam.components.Camera.projection).toBe("perspective");
  expect(cam.components.Camera.fov < 40).toBe(true);
  expect(cam.components.Transform.rotation[0] < -30).toBe(true);
  expect(cam.components.PostProcess.depthOfFieldEnabled).toBe(true);
  expect(cam.components.PostProcess.depthOfFieldMode).toBe("tiltShift");
});

test("the sprites are cylindrical billboards with a size and a shadow", () => {
  const billboards = scene().entities.filter((e) => e.components.Billboard);
  expect(billboards.length >= 4).toBe(true);
  for (const e of billboards) {
    expect(e.components.Billboard.mode).toBe("cylindrical");
    expect(e.components.Billboard.castShadows).toBe(true);
    expect(e.components.Sprite.size[0] > 0 && e.components.Sprite.size[1] > 0).toBe(true);
  }
});

test("a sun with shadows is driven by the time of day", () => {
  const lights = component("Light");
  expect(lights.some((l) => l.type === "directional" && l.castShadows)).toBe(true);
  expect(component("TimeOfDay").length).toBe(1);
});
