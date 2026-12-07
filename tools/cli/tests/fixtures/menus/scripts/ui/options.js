// @ts-check
// The options panel (prefabs/ui/options.prefab.json), opened by the main menu and by the pause menu. Tabs: Video (window mode,
// monitor, size, vsync, frame cap, the interface size and the colour filter, two accessibility options that work without a window),
// Graphics (the quality of the screen effects, the main effects one by one, HDR output where the display can show it; its second page, "Preset and upscaling":
// the graphics preset, the upscaler mode and quality, the render scale and the sharpness), Audio (one slider per bus), Controls (rebinding every action of the game; with `players` above 1, for the player you pick) and Language
// (cycles through the game's languages). Every change is applied at once and saved (scripts/settings.js), so the next run starts with it. The texts are string-table keys
// (locales/*.json): the widgets with a `key` are translated by the engine, the ones this script writes use i18n.t().
import { Behaviour, ui, input, window, audio, world, i18n, platform, analytics, screen, game } from "factoria";
import * as settings from "../settings.js";
import { MenuStack } from "./menu_stack.js";

const round2 = (v) => Math.round(v * 100) / 100;
const TABS = ["video", "audio", "controls", "language", "graphics"]; // Graphics last: the tabs a game's tests walk to keep their place
/** Frame caps the "Frame cap" button cycles through (0 = off). */
const FRAME_CAPS = [0, 30, 60, 120, 144];
/** Interface sizes (ui.scale) the "Interface size" button cycles through; only the ones this panel still fits the screen at are offered. */
const UI_SCALES = [0.75, 1, 1.25, 1.5, 2];
const TAB_COLOR = [0.16, 0.18, 0.24, 0.92];
const TAB_SELECTED = [0.3, 0.36, 0.52, 0.96];

/** @type {Array<{ section: string, id: string, text: () => string, click: () => void }>} */
const gameRows = [];

/**
 * Adds a row of the GAME to a section of the options (a Button that the panel keeps in step with the language), without editing the
 * panel's files. Call it before the panel is spawned: when the module that owns the game's setting loads, or in the host's onStart before
 * it spawns prefabs/ui/options.prefab.json. `section` is "video", "audio", "controls", "language" or "graphics". `text()` returns the label (use
 * i18n.t; it is called again when the language changes and after every click), `click()` changes the setting (save it with
 * settings.save, the panel does not know it). The section grows by one row; the panel is sized for its Video tab, so a section with more
 * rows than that needs a taller prefab. A second call with the same id replaces the row.
 *   addOptionsRow("audio", { id: "screen_shake", text: () => i18n.t("options.shake", { on: s.shake }), click: () => toggleShake() });
 * @param {string} section
 * @param {{ id: string, text: () => string, click: () => void }} row
 */
export function addOptionsRow(section, row) {
  if (!TABS.includes(section)) throw new Error(`addOptionsRow: there is no options section "${section}". The sections are ${TABS.join(", ")}.`);
  const at = gameRows.findIndex((r) => r.id === row.id);
  if (at >= 0) gameRows.splice(at, 1);
  gameRows.push({ section, ...row });
}

export default class Options extends Behaviour {
  runWhilePaused = true; // the pause menu opens it while game.paused
  /**
   * Actions the Controls tab lets the player rebind, in this order. null (the default) lists every action the game has
   * except the ui_* ones. Set it in the prefab: "Script": { "path": "scripts/ui/options.js", "props": { "actions": ["move", "dig"] } }.
   * The labels are the strings "options.action.<action>"; an action without one is labelled with its name.
   */
  actions = null;
  /**
   * Local players that rebind their own controls (docs: scripting, input.player). 1 (the default) is a game with one set of
   * bindings: the Controls tab changes the global input. Above 1 the tab gets a "Player N" button on top that cycles through the
   * players, and each rebinds the keys and the gamepad buttons of input.player(i) only; what a player rebound is saved by player
   * (settings.playerBindings) and put back by settings.apply(). Set it in the prefab: "Script": { "path": "scripts/ui/options.js", "props": { "players": 2 } }.
   */
  players = 1;

  onStart() {
    this.s = settings.load();
    this.waiting = null; // the action waiting for "press a key or button"
    this.seat = 0; // the player the Controls tab shows (only when players > 1)
    this.release = false;
    for (const tab of TABS) ui.on("click", `tab_${tab}`, () => this.showTab(tab));
    this.showTab("video");
    this.setupVideo();
    this.setupGraphics();
    this.setupAudio();
    this.setupTextSpeed();
    this.setupControls();
    this.setupLanguage();
    this.setupPrivacy();
    this.setupGameRows();
    // The texts this script writes are not translated by the engine: write them again in the new language.
    i18n.on("change", () => {
      this.refreshVideo();
      this.refreshGraphics();
      this.refreshTextSpeed();
      this.refreshControls();
      this.refreshLanguage();
      this.refreshGameRows();
    });
  }

  showTab(name) {
    for (const tab of TABS) {
      world.find(`${tab}_section`).active = tab === name;
      world.find(`tab_${tab}`).get("Button").color = tab === name ? TAB_SELECTED : TAB_COLOR;
    }
    world.find("quality_section").active = false; // the Graphics tab always opens on its first page
    world.find("latency_section").active = false;
    world.find("framegen_section").active = false;
    world.find("raytracing_section").active = false;
    world.find("retro_section").active = false;
  }

  // ------------------------------------------------------------------------------------------------------------ video
  setupVideo() {
    const s = this.s;
    const has = window.available; // false in headless runs and tests: the rows stay visible, greyed out
    world.find("video_note").active = !has;
    const vsync = world.find("vsync").get("Toggle");
    vsync.value = window.vsync;
    vsync.interactable = world.find("frame_cap").get("Button").interactable = world.find("window_mode").get("Button").interactable = has;
    // The monitor row only exists where the game can move between monitors and this computer has more than one.
    world.find("monitor").active = window.supports("monitors") && window.monitors().length > 1;
    this.refreshVideo();
    ui.on("scale", () => this.refreshVideo()); // the size changed (here, or a script): write the percentage again

    ui.on("click", "window_mode", () => {
      // windowed -> borderless -> fullscreen -> windowed (macOS cannot go from fullscreen straight to borderless); a platform without borderless skips it.
      const modes = window.supports("borderless") ? ["windowed", "borderless", "fullscreen"] : ["windowed", "fullscreen"];
      const next = modes[(modes.indexOf(window.mode) + 1) % modes.length];
      this.video("window mode", () => { window.setMode(next); s.windowMode = next; });
    });
    ui.on("click", "monitor", () => {
      const count = window.monitors().length;
      const next = (window.monitor + 1) % count;
      this.video("monitor", () => { window.setMonitor(next); s.monitor = settings.monitorChoice(next); });
    });
    ui.on("change", "vsync", (e) => this.video("vsync", () => { window.setVsync(e.value); s.vsync = e.value; }));
    ui.on("click", "resolution", () => {
      const sizes = window.resolutions();
      const now = window.size;
      const i = sizes.findIndex((r) => r.width === Math.round(now.x) && r.height === Math.round(now.y));
      const next = sizes[(i + 1) % sizes.length];
      this.video("window size", () => { window.setSize(next.width, next.height); s.resolution = [next.width, next.height]; });
    });
    ui.on("click", "frame_cap", () => {
      const next = FRAME_CAPS[(FRAME_CAPS.indexOf(window.frameCap) + 1) % FRAME_CAPS.length];
      this.video("frame cap", () => { window.frameCap = next; s.frameCap = next; });
    });
    ui.on("click", "ui_scale", () => {
      const sizes = this.uiScales();
      const next = sizes.find((k) => k > ui.scale + 1e-3) ?? sizes[0];
      ui.scale = next; // every widget of every screen, this panel included, at once (docs/TEXT.md, "Interface size")
      s.uiScale = next;
      settings.save(s);
      this.refreshVideo();
    });
    ui.on("click", "color_filter", () => {
      const all = settings.COLOR_FILTERS;
      s.colorFilter = all[(all.indexOf(s.colorFilter) + 1) % all.length];
      settings.applyColorFilter(s); // PostProcess colour filter: the whole frame, this panel included
      settings.save(s);
      this.refreshVideo();
    });
  }

  /**
   * The interface sizes to offer: the ones where this panel, drawn ui.scale times as big, still fits the screen (a bigger one
   * would leave the panel's edges and its Back button off screen), plus the size now in use, whatever it is.
   */
  uiScales() {
    const panel = this.entity.get("Panel").size; // in UI units: the size before ui.scale
    const screenSize = screen.size;
    const fits = UI_SCALES.filter((k) => panel.x * k <= screenSize.x && panel.y * k <= screenSize.y);
    if (!fits.includes(ui.scale)) fits.push(ui.scale);
    return fits.sort((a, b) => a - b);
  }

  /** Runs a window change (which also updates this.s); saves it when it worked, shows why when it did not. */
  video(what, change) {
    try {
      change();
      settings.save(this.s);
    } catch (e) {
      console.warn(`options: ${what} could not be changed: ${e.message}`);
    }
    this.refreshVideo();
  }

  refreshVideo() {
    const size = window.size;
    world.find("window_mode").get("Button").text = i18n.t("options.windowMode", { mode: i18n.t(`options.mode.${window.mode}`) });
    const monitors = window.monitors();
    world.find("monitor").get("Button").text = i18n.t("options.monitor", { n: window.monitor + 1, name: monitors[window.monitor]?.name ?? "" });
    const resolution = world.find("resolution").get("Button");
    resolution.text = window.fullscreen
      ? i18n.t("options.windowSizeFullscreen")
      : i18n.t("options.windowSize", { width: Math.round(size.x), height: Math.round(size.y) });
    resolution.interactable = window.available && !window.fullscreen; // full screen uses the display's size
    world.find("frame_cap").get("Button").text = window.frameCap
      ? i18n.t("options.frameCap", { fps: window.frameCap })
      : i18n.t("options.frameCapOff");
    const uiScale = world.find("ui_scale").get("Button");
    uiScale.text = i18n.t("options.uiScale", { percent: Math.round(ui.scale * 100) });
    uiScale.interactable = this.uiScales().length > 1; // nothing to choose when no other size fits
    world.find("color_filter").get("Button").text = i18n.t("options.colorFilter", { filter: i18n.t(`options.filter.${this.s.colorFilter}`) });
  }

  // -------------------------------------------------------------------------------------------------------- graphics
  /**
   * The screen effects (PostProcess): the quality button and one switch per main effect write settings.graphics and call
   * settings.applyPostProcess(), which sets the PostProcess fields of the scene; the next scene gets them from settings.applyScene().
   * Choosing a quality clears the switches the player touched, so the quality always shows what it does.
   */
  setupGraphics() {
    const s = this.s;
    ui.on("click", "gfx_quality", () => {
      const all = settings.GRAPHICS_QUALITIES;
      s.graphics.quality = all[(all.indexOf(s.graphics.quality) + 1) % all.length];
      s.graphics.effects = {};
      this.changeGraphics();
    });
    for (const effect of settings.GRAPHICS_EFFECTS) {
      ui.on("change", this.gfxRow(effect.id), (e) => {
        if (this.syncing || e.value === this.effectShown(effect.id)) return; // refreshGraphics() moving the switch, not the player
        s.graphics.effects[effect.id] = e.value;
        this.changeGraphics();
      });
    }
    // 2D lighting (GlobalIllumination2D): Off, Low, Medium, High. The first click moves on from what the scene shows.
    ui.on("click", "gfx_light", () => {
      const all = settings.lightingChoices();
      s.graphics.lighting2d = all[(all.indexOf(settings.lightingShown(s)) + 1) % all.length];
      settings.applyLighting2D(s);
      settings.save(s);
      this.refreshGraphics();
    });
    // HDR output only where the window's display can show it (render.supports hdrOutput); the row is greyed out otherwise.
    ui.on("change", "gfx_hdr", (e) => {
      if (this.syncing || !settings.renderSupports("hdrOutput")) return;
      s.graphics.hdr = e.value;
      this.changeGraphics();
    });
    this.setupQuality();
    this.refreshGraphics();
  }

  gfxRow(effectId) {
    return `gfx_${effectId}`;
  }

  /** What a switch shows: the effect as the scene draws it, or, in a scene without PostProcess, what the player chose (it applies to the scenes that have one). */
  effectShown(effectId, hasPost = settings.postProcessEntities().length > 0) {
    return hasPost ? settings.effectOn(effectId) : (this.s.graphics.effects[effectId] ?? false);
  }

  /** A graphics choice changed: apply it to the scene, save it, show what is now on. */
  changeGraphics() {
    settings.applyPostProcess(this.s);
    settings.save(this.s);
    this.refreshGraphics();
  }

  refreshGraphics() {
    settings.resetRenderSupports(); // one render.supports call for the whole refresh
    const s = this.s;
    this.syncing = true;
    try {
      const hasPost = settings.postProcessEntities().length > 0; // one scan of the scene per refresh
      world.find("gfx_quality").get("Button").text = i18n.t("options.gfx.quality", { quality: i18n.t(`options.gfx.q.${s.graphics.quality}`) });
      world.find("gfx_light").get("Button").text = i18n.t("options.gfx.light", { quality: i18n.t(`options.gfx.lq.${settings.lightingShown(s)}`) });
      for (const effect of settings.GRAPHICS_EFFECTS) world.find(this.gfxRow(effect.id)).get("Toggle").value = this.effectShown(effect.id, hasPost);
      const hdr = world.find("gfx_hdr").get("Toggle");
      const hdrAvailable = settings.renderSupports("hdrOutput");
      hdr.interactable = hdrAvailable;
      hdr.value = hdrAvailable && (s.graphics.hdr ?? world.settings?.hdrOutput === "auto");
      const note = world.find("graphics_note");
      const none = !hasPost;
      // the 2D lighting button has nothing to change in a 2D scene without a GlobalIllumination2D (a 3D scene never shows this note)
      const noLight = settings.lightingEntities().length === 0 && settings.lightingRelevant(s);
      note.active = none || noLight || !hdrAvailable;
      const lines = [];
      if (none) lines.push(i18n.t("options.gfx.note"));
      if (noLight) lines.push(i18n.t("options.gfx.lightNote"));
      if (!hdrAvailable) lines.push(i18n.t("options.gfx.hdrNote"));
      note.get("Text").text = lines.join(" ");
    } finally {
      this.syncing = false;
    }
    this.refreshQuality();
  }

  // ----------------------------------------------------------------------------------- graphics, preset and upscaling
  /**
   * The second page of the Graphics tab (quality_section): the preset (game.graphics), the upscaler mode, its quality (a button that cycles) and the sharpness (window.upscaler),
   * the render scale (window.renderScale). Every choice is applied at once and saved in settings.graphics (scripts/settings.js).
   * The preset drives the "Effects quality" row: picking a preset sets that quality and clears the effect switches and the upscaler keys the player
   * set, so the rows always show what the preset does; a row touched afterwards is the player's own fine adjustment and wins over the preset.
   * The "Low latency" rows are the third page (latency_section, opened by gfx_latency_page; render.latency, docs/LATENCY.md): gfx_latency_<mode> picks off, auto, reflex, antilag2 or xell (a mode this machine cannot run is greyed
   * out and named in the note, like an upscaler mode), gfx_latency_boost is the boost switch of the modes that have one; saved in settings.graphics.latency.
   * The "Frame generation" rows are a fourth page (framegen_section, opened by gfx_fg_page from the low-latency page; render.frameGeneration, docs/FRAME_GENERATION.md): gfx_fg_<mode> picks off, auto, dlss, fsr or xess
   * (an SDK this machine cannot run is greyed out and named in the note), gfx_fg_minfps is the frame rate the game must render at for it to stay on; saved in settings.graphics.frameGeneration. The note says
   * what runs now (the engine's own state), and recommends a low-latency mode while there is none. A game that started with frame generation off cannot turn a provider on while it runs: the note says so.
   * The "Ray tracing" rows are a fifth page (raytracing_section, opened by gfx_rt_page from the frame-generation page; render.rayTracing, docs/RAY_TRACING.md): gfx_rt_enabled is the switch and gfx_rt_quality cycles high (hard shadows and ambient
   * occlusion) and ultra (everything the engine traces), the tiers of the High and Ultra presets; saved in settings.graphics.rayTracing. The graphics preset only caps what is drawn, and the note says when it does. A device that cannot trace
   * (render.supports "raytracing") greys both rows out and the note says why and how to get one.
   * The "Retro display" rows are a sixth page (retro_section, opened by gfx_retro_page from the ray tracing page, gfx_retro_back returns; render.screen and render.lowRes, docs/rendering/RENDERING_SCREENS.md): gfx_rs_mode cycles
   * the display screens this renderer can draw (settings.screenModes(): none, crt, lcd, composite, vhs, and text where the engine has it), gfx_rs_scan and gfx_rs_curve are the CRT's scanline and curvature strength (shown while the mode is crt),
   * gfx_lr_scaling and gfx_lr_filter cycle the pixel scaling (integer, fit) and filter (nearest, sharpBilinear) of a game that draws at a low resolution, gfx_palette switches off the colour palette the game's scenes define. A row the
   * renderer cannot do, or the game does not use, is hidden, and the page's button with them when none is left; saved in settings.graphics.screen, .lowRes and .palette.
   * gfx_dynamic (in gfx_dynamic_slot) cycles the dynamic resolution: off, 30 fps, 60 fps, the display's refresh (window.dynamicResolution); an old save has none
   * (null) and the row shows what the game set.
   */
  setupQuality() {
    const g = this.s.graphics;
    ui.on("click", "gfx_page", () => this.showGraphicsPage("quality"));
    ui.on("click", "gfx_page_back", () => this.showGraphicsPage("effects"));
    ui.on("click", "gfx_latency_page", () => this.showGraphicsPage("latency"));
    ui.on("click", "gfx_latency_back", () => this.showGraphicsPage("quality"));
    ui.on("click", "gfx_fg_page", () => this.showGraphicsPage("framegen"));
    ui.on("click", "gfx_fg_back", () => this.showGraphicsPage("latency"));
    ui.on("click", "gfx_rt_page", () => this.showGraphicsPage("raytracing"));
    ui.on("click", "gfx_rt_back", () => this.showGraphicsPage("framegen"));
    ui.on("click", "gfx_retro_page", () => this.showGraphicsPage("retro"));
    ui.on("click", "gfx_retro_back", () => this.showGraphicsPage("raytracing"));
    ui.on("click", "gfx_rs_mode", () => {
      const all = settings.screenModes();
      this.chooseRetro({ screen: { mode: all[(all.indexOf(settings.screenState().mode) + 1) % all.length] } }); // a mode the engine has but this renderer cannot draw is not in the list: -1 + 1 = the first
    });
    ui.on("change", "gfx_rs_scan", (e) => {
      const value = round2(Math.min(1, Math.max(0, e.value)));
      if (this.syncing || value === round2(settings.screenState().scanlines)) return;
      this.chooseRetro({ screen: { scanlines: value } });
    });
    ui.on("change", "gfx_rs_curve", (e) => {
      const value = round2(Math.min(1, Math.max(0, e.value)));
      if (this.syncing || value === round2(settings.screenState().curvature)) return;
      this.chooseRetro({ screen: { curvature: value } });
    });
    ui.on("click", "gfx_lr_scaling", () => {
      const all = settings.LOWRES_SCALINGS;
      this.chooseRetro({ lowRes: { scaling: all[(all.indexOf(settings.lowResState().scaling) + 1) % all.length] } });
    });
    ui.on("click", "gfx_lr_filter", () => {
      const all = settings.LOWRES_FILTERS;
      this.chooseRetro({ lowRes: { filter: all[(all.indexOf(settings.lowResState().filter) + 1) % all.length] } });
    });
    ui.on("change", "gfx_palette", (e) => {
      if (this.syncing || e.value === (this.s.graphics.palette !== false)) return;
      this.chooseRetro({ palette: e.value });
    });
    ui.on("change", "gfx_rt_enabled", (e) => {
      if (this.syncing || e.value === settings.rayTracingState().enabled) return;
      this.chooseRayTracing({ enabled: e.value });
    });
    ui.on("click", "gfx_rt_quality", () => {
      const all = settings.RAYTRACING_QUALITIES;
      this.chooseRayTracing({ quality: all[(all.indexOf(settings.rayTracingState().quality) + 1) % all.length] });
    });
    for (const mode of settings.FRAMEGEN_MODES) ui.on("click", `gfx_fg_${mode}`, () => this.chooseFrameGen({ mode }));
    ui.on("change", "gfx_fg_minfps", (e) => {
      const value = Math.round(Math.min(settings.FRAMEGEN_MIN_FPS_MAX, Math.max(0, e.value)));
      if (this.syncing || value === settings.frameGenState().minBaseFps) return;
      this.chooseFrameGen({ minBaseFps: value });
    });
    for (const name of settings.GRAPHICS_PRESETS) ui.on("click", `gfx_preset_${name}`, () => this.choosePreset(name));
    for (const mode of settings.UPSCALER_MODES) ui.on("click", `gfx_mode_${mode}`, () => this.chooseUpscaler({ mode }));
    for (const mode of settings.LATENCY_MODES) ui.on("click", `gfx_latency_${mode}`, () => this.chooseLatency({ mode }));
    ui.on("change", "gfx_latency_boost", (e) => {
      if (this.syncing || e.value === settings.latencyState().boost) return;
      this.chooseLatency({ boost: e.value });
    });
    ui.on("click", "gfx_uq", () => {
      const all = settings.UPSCALER_QUALITIES;
      this.chooseUpscaler({ quality: all[(all.indexOf(window.upscaler.quality) + 1) % all.length] });
    });
    ui.on("click", "gfx_dynamic", () => {
      const all = settings.DYNAMIC_CHOICES;
      const next = all[(all.indexOf(settings.dynamicChoice(this.s)) + 1) % all.length]; // "custom" is not in the list: -1 + 1 = off
      this.applyQuality(
        () => settings.applyDynamicChoice(next),
        () => (g.dynamicResolution = next),
      );
    });
    ui.on("change", "gfx_render_scale", (e) => {
      const value = Math.round(Math.min(settings.RENDER_SCALE_MAX, Math.max(settings.RENDER_SCALE_MIN, e.value)) * 100) / 100;
      if (this.syncing || value === (g.renderScale ?? window.renderScale)) return;
      this.applyQuality(
        () => (window.renderScale = value),
        () => (g.renderScale = value),
      );
    });
    ui.on("change", "gfx_sharpness", (e) => {
      const value = Math.round(Math.min(1, Math.max(0, e.value)) * 100) / 100;
      if (this.syncing || value === round2(g.upscaler.sharpness ?? window.upscaler.sharpness)) return;
      this.chooseUpscaler({ sharpness: value });
    });
  }

  /** Shows a page of the Graphics tab ("effects", "quality" for preset and upscaling, "latency", "framegen", "raytracing", "retro"), with the focus on the page's first row. */
  showGraphicsPage(page) {
    world.find("graphics_section").active = page === "effects";
    world.find("quality_section").active = page === "quality";
    world.find("latency_section").active = page === "latency";
    world.find("framegen_section").active = page === "framegen";
    world.find("raytracing_section").active = page === "raytracing";
    world.find("retro_section").active = page === "retro";
    if (page !== "effects") this.refreshQuality();
    const first = { effects: "gfx_page", quality: "gfx_preset_auto", latency: "gfx_latency_auto", framegen: "gfx_fg_auto", raytracing: "gfx_rt_enabled" }[page];
    // The retro page hides the rows that do not apply: the focus goes to the first one that is shown.
    ui.focus(world.find(first ?? ["gfx_rs_mode", "gfx_rs_scan", "gfx_rs_curve", "gfx_lr_scaling", "gfx_lr_filter", "gfx_palette", "gfx_retro_back"].find((id) => world.find(id).active)));
  }

  /**
   * Runs `change` (an engine call) and, only when the engine accepted it, `record` (what puts the choice in the settings), then saves and shows the result.
   * A call the engine refuses is logged: nothing is recorded or saved, and the page shows what is in force.
   */
  applyQuality(change, record) {
    let applied = true;
    try {
      change();
    } catch (e) {
      applied = false;
      console.warn(`options: the graphics choice was not applied: ${e.message}`);
    }
    if (applied) {
      record?.();
      settings.save(this.s);
    }
    this.refreshQuality();
  }

  /** A preset button: Auto detects once and keeps the pick. The preset's quality replaces the effects quality, and the player's own switches and upscaler keys are cleared. */
  choosePreset(name) {
    const g = this.s.graphics;
    const pick = name === "auto" ? settings.detectPreset(this.s) : name;
    if (name === "auto" && !pick) return this.applyQuality(() => {}); // the detection failed (logged): nothing changes
    const was = g.preset;
    g.preset = name;
    g.upscaler = {};
    const quality = settings.PRESET_QUALITY[pick];
    if (quality) {
      g.quality = quality;
      g.effects = {};
    }
    settings.applyRenderSettings(this.s);
    if (name === "custom" && was && was !== "custom") {
      // The engine put back the upscaler the game had before a preset (a manual choice made earlier included): save what the page shows,
      // so the next start draws the same.
      const { mode, quality, sharpness } = window.upscaler;
      g.upscaler = { mode, quality, sharpness };
    }
    this.changeGraphics(); // the post stack, the save and refreshGraphics()
  }

  /** An upscaler mode, quality or sharpness: it applies at once and wins over what the preset wrote. */
  chooseUpscaler(keys) {
    this.applyQuality(
      () => (window.upscaler = keys),
      () => Object.assign(this.s.graphics.upscaler, keys),
    );
  }

  /** A low-latency mode or its boost: it applies at once and is saved. A mode with no boost switch drops the boost. */
  chooseLatency(keys) {
    const chosen = keys.mode !== undefined && !settings.latencyHasBoost(keys.mode) ? { ...keys, boost: false } : keys;
    this.applyQuality(
      () => settings.setLatency(chosen),
      () => Object.assign(this.s.graphics.latency, chosen),
    );
  }

  /** A frame-generation mode or its minimum base frame rate: it applies at once and is saved (a game that started with it off answers `refused`: the note says so). */
  chooseFrameGen(keys) {
    this.applyQuality(
      () => settings.setFrameGeneration(keys),
      () => Object.assign(this.s.graphics.frameGeneration, keys),
    );
  }

  /** The ray tracing switch or its quality: it applies at once and is saved (the graphics preset still caps what is drawn). A device that cannot trace has both rows greyed out, so nothing reaches here. */
  chooseRayTracing(keys) {
    this.applyQuality(
      () => settings.setRayTracing(keys),
      () => {
        const g = this.s.graphics;
        Object.assign(g.rayTracing, keys);
        // Turning it on: record the tier the engine ended up with (the preset's, when the player never chose one), so the next start draws the same.
        if (keys.enabled === true && keys.quality === undefined) g.rayTracing.quality = settings.rayTracingState().quality;
      },
    );
  }

  /**
   * A choice of the retro page: { screen: { mode, scanlines, curvature }, lowRes: { scaling, filter }, palette }. It applies at once and is saved; `palette` true gives the game's own palette back (null in the save), false switches it off.
   */
  chooseRetro(keys) {
    const g = this.s.graphics;
    this.applyQuality(
      () => {
        if (keys.screen) settings.setScreen(keys.screen);
        if (keys.lowRes) window.lowRes = keys.lowRes;
      },
      () => {
        Object.assign(g.screen, keys.screen);
        Object.assign(g.lowRes, keys.lowRes);
        if (keys.palette !== undefined) {
          g.palette = keys.palette ? null : false;
          settings.applyPostProcess(this.s);
        }
      },
    );
  }

  /** What the page shows: the preset and the upscaler in force, the modes this GPU cannot draw greyed out, and the notes that say why. */
  refreshQuality() {
    const g = this.s.graphics;
    const up = window.upscaler;
    const t = (key, args) => i18n.t(key, args);
    const preset = g.preset ?? game.graphics.preset().preset; // never chose: the engine's own (the project's render.graphicsPreset, else custom)
    const pick = settings.presetInForce(this.s);
    const sep = t("options.gfx.listSep"); // between the modes that share a reason, and between the reasons ("، " and "؛ " in Arabic)
    const groupSep = t("options.gfx.groupSep");
    const mark = (id, on) => (world.find(id).get("Button").color = on ? TAB_SELECTED : TAB_COLOR);
    this.syncing = true;
    try {
      for (const name of settings.GRAPHICS_PRESETS) {
        const button = world.find(`gfx_preset_${name}`).get("Button");
        mark(`gfx_preset_${name}`, name === preset);
        button.text = name === "auto" && pick ? t("options.gfx.p.autoPick", { preset: t(`options.gfx.p.${pick}`) }) : t(`options.gfx.p.${name}`);
      }
      world.find("gfx_preset_label").get("Text").text = t("options.gfx.presetLabel", {
        preset: preset === "auto" ? t("options.gfx.p.autoPick", { preset: t(`options.gfx.p.${pick ?? "custom"}`) }) : t(`options.gfx.p.${preset}`),
      });
      const mode = t(`options.gfx.um.${up.mode}`);
      world.find("gfx_mode_label").get("Text").text = t("options.gfx.modeLabel", {
        mode: up.effectiveMode === up.mode ? mode : t("options.gfx.modeDrawn", { mode, drawn: t(`options.gfx.um.${up.effectiveMode}`) }),
      });
      const reasons = new Map(); // reason -> the modes that share it ("DLSS, XeSS, FSR: ..."), so the note stays short
      for (const name of settings.UPSCALER_MODES) {
        const ok = settings.upscalerModeSupported(name);
        const widget = world.find(`gfx_mode_${name}`).get("Button");
        widget.interactable = ok;
        mark(`gfx_mode_${name}`, name === up.mode);
        if (ok) continue;
        const reason = t(`options.gfx.unsup.${name}`);
        reasons.set(reason, [...(reasons.get(reason) ?? []), t(`options.gfx.um.${name}`)]);
      }
      const lat = settings.latencyState();
      const latReasons = new Map(); // the same, for the low-latency modes (their own page)
      world.find("gfx_latency_label").get("Text").text = t("options.gfx.latLabel", {
        mode: lat.mode === "off" || lat.driver === lat.mode ? t(`options.gfx.latm.${lat.mode}`) : t("options.gfx.latDrawn", { mode: t(`options.gfx.latm.${lat.mode}`), drawn: t(`options.gfx.latd.${lat.driver}`) }),
      });
      for (const name of settings.LATENCY_MODES) {
        const ok = settings.latencyModeSupported(name);
        const widget = world.find(`gfx_latency_${name}`).get("Button");
        widget.interactable = ok;
        widget.text = t(`options.gfx.latm.${name}`);
        mark(`gfx_latency_${name}`, name === lat.mode);
        if (ok) continue;
        const reason = t(`options.gfx.latunsup.${name}`);
        latReasons.set(reason, [...(latReasons.get(reason) ?? []), t(`options.gfx.latm.${name}`)]);
      }
      const boost = world.find("gfx_latency_boost");
      boost.active = settings.latencyHasBoost(lat.mode);
      boost.get("Toggle").value = lat.boost;
      const fg = settings.frameGenState();
      const fgReasons = new Map(); // the same, for the frame-generation modes (their own page)
      world.find("gfx_fg_label").get("Text").text = t("options.gfx.fgLabel", { mode: t(`options.gfx.fgm.${fg.mode}`) });
      for (const name of settings.FRAMEGEN_MODES) {
        const ok = settings.frameGenModeSupported(name);
        const widget = world.find(`gfx_fg_${name}`).get("Button");
        widget.interactable = ok;
        widget.text = t(`options.gfx.fgm.${name}`);
        mark(`gfx_fg_${name}`, name === fg.mode);
        if (ok) continue;
        const reason = t(`options.gfx.fgunsup.${name}`);
        fgReasons.set(reason, [...(fgReasons.get(reason) ?? []), t(`options.gfx.fgm.${name}`)]);
      }
      const minFps = world.find("gfx_fg_minfps");
      minFps.active = fg.mode !== "off";
      const minSlider = minFps.get("Slider");
      if (Math.abs(minSlider.value - fg.minBaseFps) > 0.5) minSlider.value = Math.min(fg.minBaseFps, settings.FRAMEGEN_MIN_FPS_MAX);
      minSlider.label = fg.minBaseFps === 0 ? t("options.gfx.fgMinFpsNever") : t("options.gfx.fgMinFps", { fps: fg.minBaseFps });
      const fgLines = [];
      const fgUnsupported = [...fgReasons].map(([reason, names]) => `${names.join(sep)}: ${reason}`);
      if (fgUnsupported.length) fgLines.push(t("options.gfx.unsupNote", { modes: fgUnsupported.join(groupSep) }));
      if (fg.mode !== "off") {
        // What runs now: the engine's own state (docs/FRAME_GENERATION.md, "The command"); "refused" covers a game that started with frame generation off.
        const fgState = { measuring: "fgMeasuring", paused: "fgPaused", active: "fgActive" }[fg.state] ?? "fgRefused";
        fgLines.push(t(`options.gfx.${fgState}`, { min: fg.minBaseFps, base: Math.round(fg.baseFps), presented: Math.round(fg.presentedFps) }));
        // Frame generation adds delay: a low-latency mode is recommended; DLSS forces NVIDIA Reflex on itself, so that case says so.
        if (lat.mode === "off") fgLines.push(t(fg.mode === "dlss" ? "options.gfx.fgHintDlss" : "options.gfx.fgHint"));
      }
      const fgNote = world.find("framegen_note");
      fgNote.active = fgLines.length > 0;
      fgNote.get("Text").text = fgLines.join(" ");
      const rt = settings.rayTracingState();
      const rtCan = settings.rayTracingSupported();
      world.find("gfx_rt_label").get("Text").text = t("options.gfx.rtLabel", { state: t(rt.enabled ? "options.gfx.rtOn" : "options.gfx.rtOff") });
      const rtSwitch = world.find("gfx_rt_enabled").get("Toggle");
      rtSwitch.interactable = rtCan;
      rtSwitch.value = rtCan && rt.enabled;
      const rtQuality = world.find("gfx_rt_quality").get("Button");
      rtQuality.interactable = rtCan && rt.enabled;
      rtQuality.text = t("options.gfx.rtqLabel", { quality: t(`options.gfx.rtq.${rt.quality}`) });
      const rtLines = [];
      if (!rtCan) rtLines.push(t("options.gfx.rtUnsupported"));
      else if (rt.enabled) {
        rtLines.push(t(`options.gfx.rtTier.${rt.quality}`));
        if (rt.capped) rtLines.push(t(`options.gfx.rtCap.${rt.drawn}`, { preset: t(`options.gfx.p.${rt.preset}`) }));
      }
      const rtNote = world.find("raytracing_note");
      rtNote.active = rtLines.length > 0;
      rtNote.get("Text").text = rtLines.join(" ");
      // The sixth page: every row is shown only where this renderer can do it and the game uses it.
      const screen = settings.screenState();
      const modes = settings.screenModes();
      world.find("gfx_retro_page").active = settings.retroAvailable();
      const modeRow = world.find("gfx_rs_mode");
      modeRow.active = modes.length > 1;
      modeRow.get("Button").text = t("options.gfx.rsMode", { mode: t(`options.gfx.rs.${screen.mode}`) });
      const crt = screen.mode === "crt" && settings.screenModeSupported("crt");
      for (const [id, key, shown] of [["gfx_rs_scan", "rsScan", screen.scanlines], ["gfx_rs_curve", "rsCurve", screen.curvature]]) {
        world.find(id).active = crt;
        const slider = world.find(id).get("Slider");
        if (Math.abs(slider.value - shown) > 0.004) slider.value = round2(shown);
        slider.label = t(`options.gfx.${key}`, { percent: Math.round(round2(shown) * 100) });
      }
      const low = settings.lowResAvailable();
      const lowState = settings.lowResState();
      world.find("gfx_lr_scaling").active = low;
      world.find("gfx_lr_filter").active = low;
      world.find("gfx_lr_scaling").get("Button").text = t("options.gfx.lrScaling", { value: t(`options.gfx.lrs.${lowState.scaling}`) });
      world.find("gfx_lr_filter").get("Button").text = t("options.gfx.lrFilter", { value: t(`options.gfx.lrf.${lowState.filter}`) });
      world.find("gfx_palette").active = settings.paletteAvailable();
      world.find("gfx_palette").get("Toggle").value = g.palette !== false;
      const unsupported = [...reasons].map(([reason, names]) => `${names.join(sep)}: ${reason}`);
      world.find("gfx_uq").get("Button").text = t("options.gfx.uqLabel", { quality: t(`options.gfx.uq.${up.quality}`) });
      world.find("gfx_dynamic_slot").active = settings.renderSupports("dynamicResolution");
      world.find("gfx_dynamic").get("Button").text = t("options.gfx.dynLabel", { choice: t(`options.gfx.dyn.${settings.dynamicChoice(this.s)}`) });
      const scale = world.find("gfx_render_scale").get("Slider");
      const shownScale = g.renderScale ?? window.renderScale;
      if (Math.abs(scale.value - shownScale) > 0.004) scale.value = shownScale;
      scale.label = t("options.gfx.renderScale", { percent: Math.round(shownScale * 100) });
      const sharp = world.find("gfx_sharpness");
      sharp.active = up.effectiveMode !== "stretch"; // the plain stretch has no sharpen stage
      const sharpness = world.find("gfx_sharpness").get("Slider");
      const shownSharpness = round2(up.sharpness); // the engine keeps a float: the slider and its label show hundredths
      if (Math.abs(sharpness.value - shownSharpness) > 0.004) sharpness.value = shownSharpness;
      sharpness.label = t("options.gfx.sharpness", { percent: Math.round(shownSharpness * 100) });
      const latUnsupported = [...latReasons].map(([reason, names]) => `${names.join(sep)}: ${reason}`);
      const latNote = world.find("latency_note");
      latNote.active = latUnsupported.length > 0;
      latNote.get("Text").text = latUnsupported.length ? t("options.gfx.unsupNote", { modes: latUnsupported.join(groupSep) }) : "";
      const lines = [];
      if (unsupported.length) lines.push(t("options.gfx.unsupNote", { modes: unsupported.join(groupSep) }));
      if (up.effectiveMode === "stretch" && up.mode !== "stretch") lines.push(t("options.gfx.stretchNote"));
      const note = world.find("quality_note");
      note.active = lines.length > 0;
      note.get("Text").text = lines.join(" ");
    } finally {
      this.syncing = false;
    }
  }

  // ------------------------------------------------------------------------------------------------------------ audio
  setupAudio() {
    for (const bus of settings.BUSES) {
      world.find(`${bus}_volume`).get("Slider").value = this.s.volume[bus];
      ui.on("change", `${bus}_volume`, (e) => {
        this.s.volume[bus] = e.value;
        audio.setVolume(bus, e.value);
        settings.save(this.s);
      });
    }
    // Only where the system can speak (Linux without speech-dispatcher, Android without a speech engine: hidden).
    const readAloud = world.find("read_aloud");
    readAloud.active = ui.speechAvailable;
    readAloud.get("Toggle").value = this.s.readAloud;
    ui.on("change", "read_aloud", (e) => {
      this.s.readAloud = e.value;
      settings.save(this.s);
      if (e.value) ui.speak(readAloud.get("Toggle").label); // so the player hears that it works
      else ui.stopSpeaking();
    });
    // Subtitles: captions are drawn by the scene's "captions" entity; the option switches it (settings.applySubtitles).
    world.find("subtitles").get("Toggle").value = this.s.subtitles;
    ui.on("change", "subtitles", (e) => {
      this.s.subtitles = e.value;
      settings.applySubtitles(this.s);
      settings.save(this.s);
    });
  }

  // ------------------------------------------------------------------------------------------------------ text speed
  /** The "Text speed" button (the textSpeed part; without it the prefab has no such row and this does nothing). */
  setupTextSpeed() {
    const row = world.find("text_speed");
    if (!row) return;
    const panel = world.find("audio_section")?.get("Panel"); // the prefab's panel is sized without the row: grow it by one row, as addOptionsRow() does
    if (panel) panel.size = [panel.size.x, panel.size.y + 44 + panel.spacing];
    ui.on("click", "text_speed", () => {
      const all = settings.TEXT_SPEEDS;
      const at = all.findIndex((x) => x.cps === this.s.textSpeed);
      this.s.textSpeed = all[(at + 1) % all.length].cps;
      settings.save(this.s);
      this.refreshTextSpeed();
    });
    this.refreshTextSpeed();
  }

  refreshTextSpeed() {
    const row = world.find("text_speed");
    if (!row) return;
    const speed = settings.TEXT_SPEEDS.find((x) => x.cps === this.s.textSpeed);
    row.get("Button").text = i18n.t("options.textSpeed", { speed: i18n.t(`options.speed.${speed ? speed.name : "custom"}`) });
  }

  // ------------------------------------------------------------------------------------------------------- game rows
  /** Builds the buttons of addOptionsRow(). */
  setupGameRows() {
    for (const row of gameRows) {
      const section = world.find(`${row.section}_section`);
      if (!section || world.find(row.id)) continue;
      world.spawn({ id: row.id, components: { Button: { text: "", size: [560, 44], fontSize: 22, layer: 302, autoSize: true } } }, { parent: section });
      const panel = section.get("Panel");
      panel.size = [panel.size.x, panel.size.y + 44 + panel.spacing];
      ui.on("click", row.id, () => {
        row.click();
        this.refreshGameRows();
      });
    }
    this.refreshGameRows();
  }

  refreshGameRows() {
    for (const row of gameRows) {
      const entity = world.find(row.id);
      if (entity) entity.get("Button").text = row.text();
    }
  }

  // --------------------------------------------------------------------------------------------------------- controls
  setupControls() {
    const list = world.find("bindings");
    this.players = Math.max(1, Math.min(4, Math.round(Number(this.players)) || 1));
    if (this.players > 1) {
      world.spawn({ id: "controls_player", components: { Button: { text: "Player 1", size: [560, 44], fontSize: 22, layer: 302 } } }, { parent: list });
      ui.on("click", "controls_player", () => {
        if (this.waiting) return;
        this.seat = (this.seat + 1) % this.players;
        this.refreshControls();
      });
    }
    const have = input.actions();
    // An action the game does not have gets no row; without a list, every action but the menus' own ui_* ones.
    this.actions = this.actions ? this.actions.filter((action) => have.includes(action)) : have.filter((action) => !action.startsWith("ui_"));
    for (const action of this.actions) {
      const button = world.spawn({ id: `bind_${action}`, components: { Button: { text: action, size: [560, 44], fontSize: 22, layer: 302 } } }, { parent: list });
      ui.on("click", button, () => {
        if (this.waiting) return; // a press while waiting is the new binding (onUpdate), not a click
        this.waiting = { action, button, since: world.frame };
        MenuStack.busy = true; // Escape cancels the rebinding instead of closing the panel
        this.refreshControls();
      });
    }
    ui.on("click", "reset_controls", () => {
      if (this.players > 1) {
        input.player(this.seat).reset(); // this player only
        delete this.s.playerBindings[String(this.seat)];
      } else {
        input.resetBindings();
        this.s.bindings = {};
      }
      settings.save(this.s);
      this.refreshControls();
    });
    this.refreshControls();
  }

  /** The translated name of an action; the action's own name when the game has no "options.action.<action>" string. */
  actionLabel(action) {
    const key = `options.action.${action}`;
    return i18n.has(key) ? i18n.t(key) : action;
  }

  /** The buttons bound to an action for one list of a player ("keys" or "pad") as the player reads them: "Space / J", or "-" for none. */
  playerButtons(action, family) {
    const player = input.player(this.seat);
    const names = player.bindings(action, family);
    return names.length ? names.map((name) => input.buttonName(name, Math.max(0, player.pad))).join(" / ") : "-";
  }

  refreshControls() {
    if (this.players > 1) world.find("controls_player").get("Button").text = i18n.t("options.player", { n: this.seat + 1 });
    for (const action of this.actions) {
      const label = this.actionLabel(action);
      const text =
        this.players > 1
          ? i18n.t("options.playerBinding", { action: label, keys: this.playerButtons(action, "keys"), pad: this.playerButtons(action, "pad") })
          : i18n.t("options.binding", { action: label, button: input.buttonName(action) });
      world.find(`bind_${action}`).get("Button").text = this.waiting?.action === action ? i18n.t("options.pressKey", { action: label }) : text;
    }
  }

  // ------------------------------------------------------------------------------------------------------- language
  setupLanguage() {
    ui.on("click", "language", () => {
      const all = i18n.languages;
      const next = all[(all.indexOf(i18n.language) + 1) % all.length];
      i18n.setLanguage(next); // every Text and widget with a key changes at once; "change" listeners run next frame
      this.s.language = next;
      settings.save(this.s);
    });
    this.refreshLanguage();
  }

  refreshLanguage() {
    const button = world.find("language").get("Button");
    button.text = i18n.t("options.language", { language: i18n.name(i18n.language) });
    button.interactable = i18n.languages.length > 1; // a game with one language has nothing to choose
  }

  // ------------------------------------------------------------------------------------------------------- privacy
  /** The "Ad privacy settings" button: only where ads exist and the consent sheet says the player must be able to change their choice. */
  setupPrivacy() {
    this.setupAnalytics();
    if (!platform.has("ads")) return;
    const button = world.find("privacy_options");
    platform.ads
      .consent()
      .then((consent) => {
        if (button.alive) button.active = consent.privacyOptions === "required"; // the panel may be gone by now
      })
      .catch((e) => console.warn(`options: the ad consent state could not be read: ${e.message}`));
    ui.on("click", "privacy_options", () => {
      platform.ads.privacyOptions().catch((e) => console.warn(`options: the privacy form did not open: ${e.message}`));
    });
  }

  /** The usage-data switch: only in a game whose factoria.json has an "analytics" section. It is the player's answer (analytics.setConsent); off forgets what waits to be sent. */
  setupAnalytics() {
    const row = world.find("analytics_toggle");
    row.active = analytics.configured;
    if (!analytics.configured) return;
    row.get("Toggle").value = analytics.consent() === "granted";
    ui.on("change", "analytics_toggle", (e) => row.alive && analytics.setConsent(e.value));
  }

  onUpdate() {
    if (this.release) {
      // One frame after the capture, so the menus (and the pause key) ignored the press that was captured.
      MenuStack.busy = this.release = false;
    }
    if (!this.waiting || world.frame === this.waiting.since) return; // skip the press that clicked the button
    const pressed = input.lastPressed();
    if (!pressed) return;
    const { action, button } = this.waiting;
    this.waiting = null;
    this.release = true;
    if (pressed !== "Escape" && this.players > 1) {
      // A key or a chord (Ctrl+Z) replaces the keyboard list of the action for this player and a gamepad button or stick replaces its gamepad list; the
      // mouse and touch (also in a chord) belong to every player, so they are not bindings. The engine refuses a name the player's key scheme does not have.
      const player = input.player(this.seat);
      if (!/(^|\+)(Mouse|Touch)/.test(pressed)) {
        try {
          player.rebind(action, [pressed], pressed.startsWith("Gamepad") ? "pad" : "keys");
          this.s.playerBindings[String(this.seat)] = player.export();
          settings.save(this.s);
        } catch (e) {
          console.warn(`options: ${pressed} was not taken as a binding: ${e.message}`);
        }
      }
    } else if (pressed !== "Escape") {
      // Replace the bindings of the device that was pressed and keep the other device's: rebinding the keyboard
      // does not take the gamepad's buttons away.
      const pad = (b) => b.startsWith("Gamepad");
      const keep = input.bindings(action).filter((b) => pad(b) !== pad(pressed));
      const list = [pressed, ...keep];
      input.rebind(action, list);
      this.s.bindings[action] = list;
      settings.save(this.s);
    }
    this.refreshControls();
    ui.focus(button); // the key that was pressed may also have moved the focus
  }
}
