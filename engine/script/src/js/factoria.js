// FactorIA scripting prelude. Evaluated once per ScriptSystem as `(function (N) {...})`, where N is the object of
// native engine functions (script_natives.cpp). Everything user-facing ("factoria" and "factoria:test" modules) is
// built here on top of N. Keep this file dependency-free; it is baked into the binary.
(function (N) {
  "use strict";

  // ======================================================================================================== helpers
  const isObj = (v) => v !== null && typeof v === "object";
  const num = (v) => (typeof v === "number" ? v : Number(v));

  function editDistance(a, b) {
    a = String(a).toLowerCase(); b = String(b).toLowerCase();
    const dp = Array.from({ length: a.length + 1 }, (_, i) => [i]);
    for (let j = 1; j <= b.length; j++) dp[0][j] = j;
    for (let i = 1; i <= a.length; i++)
      for (let j = 1; j <= b.length; j++)
        dp[i][j] = Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
    return dp[a.length][b.length];
  }
  function closest(name, candidates) {
    let best = "", bd = Infinity;
    for (const c of candidates) { const d = editDistance(name, c); if (d < bd) { bd = d; best = c; } }
    return bd <= Math.max(2, Math.floor(String(name).length / 3)) ? best : "";
  }

  // ===================================================================================================== read checks
  // Development runs (`factoria test` / `run` / `mcp`, the editor) give `Entity`, the namespaces of "factoria" (`input`, `world`,
  // ...) and the `expect` matchers a check on reads: a member they do not have throws, with a "did you mean" and the members,
  // instead of being `undefined` (or "x is not a function" one line later). It is a Proxy that sits as the PROTOTYPE of the
  // object, not around it: a member that exists (own or inherited from the class) is found before the Proxy is asked, so a hit
  // costs nothing and there is no Proxy per entity; only a miss runs the trap. Symbols, `then` (await probes it), `toJSON`
  // (JSON.stringify) and the members of Object.prototype pass as undefined / as they are. Writes are not touched: a game may add
  // its own fields to an entity, and reading back one it wrote finds the own property. The exported player has none of this.
  const STRICT = !N.exportedPlayer;
  function strictProto(label, namesOf, advice) {
    return new Proxy(Object.prototype, {
      get(target, key, recv) {
        if (typeof key === "symbol" || key in target || key === "then" || key === "toJSON") return Reflect.get(target, key, recv);
        const names = namesOf(recv), sug = closest(key, names);  // namesOf lists the object's own (game) fields first: the list below is cut at 60
        throw new Error(`'${label}' has no '${key}'.${sug ? ` Did you mean '${sug}'?` : ""} Its members: ` +
          `${names.length > 60 ? names.slice(0, 60).join(", ") + `, ... (${names.length - 60} more)` : names.join(", ")}.${advice ? " " + advice : ""}`);
      },
    });
  }
  // A plain object of the API (an object literal): its members are its own keys.
  function strictNamespace(label, obj) {
    if (STRICT && isObj(obj) && Object.isExtensible(obj) && Object.getPrototypeOf(obj) === Object.prototype)
      Object.setPrototypeOf(obj, strictProto(label, (o) => Object.keys(o)));
    return obj;
  }

  // didYouMean(word, choices): the choice closest to `word`, or "" when none is near. Exported from "factoria".
  function didYouMean(word, choices) {
    if (typeof word !== "string" || !Array.isArray(choices)) {
      throw new Error(`didYouMean(word, choices) expects a string and an array of strings, e.g. didYouMean("woood", ["wood", "stone"]), but got ${typeof word} and ${Array.isArray(choices) ? "an array" : typeof choices}`);
    }
    return closest(word, choices.map(String));
  }

  // ======================================================================================================= console
  function inspect(x, depth = 0) {
    if (typeof x === "string") return x;
    if (x === undefined) return "undefined";
    if (typeof x === "function") return `[Function ${x.name || "anonymous"}]`;
    if (typeof x === "symbol" || typeof x === "bigint") return String(x);
    if (x instanceof Error) return x.stack ? String(x.stack) : `${x.name}: ${x.message}`;
    try {
      const seen = new WeakSet();
      const out = JSON.stringify(x, function (k, v) {
        if (v instanceof Entity) return `Entity(${v.id})`;
        if (typeof v === "function") return `[Function ${v.name || "anonymous"}]`;
        if (typeof v === "bigint") return String(v) + "n";
        if (typeof v === "object" && v !== null) {
          if (seen.has(v)) return "[Circular]";
          seen.add(v);
        }
        return v;
      });
      return out === undefined ? String(x) : out;
    } catch (e) {
      return String(x);
    }
  }
  const fmt = (args) => args.map((a) => inspect(a)).join(" ");
  // console.error and console.assert are not errors of the game for a test (testRun): they log at ERROR level like a script error, so
  // their texts are counted here, only while a test runs (the Map is emptied when it ends: a running game keeps nothing), and
  // subtracted from the ERROR records the test saw.
  const consoleErrorTexts = new Map();
  let consoleErrorsOn = false;
  const noteConsoleError = (text) => {
    if (consoleErrorsOn) consoleErrorTexts.set(text, (consoleErrorTexts.get(text) || 0) + 1);
    return text;
  };
  const consoleObj = {
    log: (...a) => N.log(2, fmt(a)),
    info: (...a) => N.log(2, fmt(a)),
    debug: (...a) => N.log(1, fmt(a)),
    warn: (...a) => N.log(3, fmt(a)),
    error: (...a) => N.log(4, noteConsoleError(fmt(a))),
    assert: (c, ...a) => { if (!c) N.log(4, noteConsoleError("Assertion failed: " + fmt(a))); },
    trace: (...a) => N.log(1, fmt(a) + "\n" + new Error().stack),
  };
  globalThis.console = consoleObj;

  // Determinism: Math.random uses the world RNG (seeded per run) instead of the wall clock.
  Math.random = () => N.rngFloat();
  // In a step of a match that runs on every machine (and in net.sync_test) the machine's own clock is not the game's.
  const RealDate = globalThis.Date;
  const ownClock = (what) => {
    if (N.inMatchStep())
      throw new Error(`${what} reads this machine's clock, and every machine of a match that runs on all of them must compute the same: ` +
        "count time with time.elapsed or the dt of onFixedUpdate (docs/multiplayer/MULTIPLAYER_MATCH.md)");
  };
  const dateNow = () => { ownClock("Date.now()"); return RealDate.now(); };
  globalThis.Date = new Proxy(RealDate, {
    construct(target, args, newTarget) { if (args.length === 0) ownClock("new Date()"); return Reflect.construct(target, args, newTarget); },
    apply(target, self, args) { ownClock("Date()"); return Reflect.apply(target, self, args); },
    get(target, key, receiver) { return key === "now" ? dateNow : Reflect.get(target, key, receiver); },
  });
  RealDate.prototype.constructor = globalThis.Date;  // so new Date().constructor === Date still holds
  if (globalThis.performance && typeof globalThis.performance.now === "function") {
    const realPerformance = globalThis.performance, realNow = realPerformance.now.bind(realPerformance);
    globalThis.performance = Object.freeze({ now: () => { ownClock("performance.now()"); return realNow(); },
                                             get timeOrigin() { return realPerformance.timeOrigin; } });
  }

  // =================================================================================================== vector values
  const Vec2Methods = {
    set(x, y) { this.x = x; this.y = y; return this; },
    copy(v) { this.x = v.x; this.y = v.y; return this; },
    add(v) { return new Vec2(this.x + v.x, this.y + v.y); },
    sub(v) { return new Vec2(this.x - v.x, this.y - v.y); },
    mul(v) { return typeof v === "number" ? new Vec2(this.x * v, this.y * v) : new Vec2(this.x * v.x, this.y * v.y); },
    scale(s) { return new Vec2(this.x * s, this.y * s); },
    div(v) { return typeof v === "number" ? new Vec2(this.x / v, this.y / v) : new Vec2(this.x / v.x, this.y / v.y); },
    dot(v) { return this.x * v.x + this.y * v.y; },
    cross(v) { return this.x * v.y - this.y * v.x; },
    length() { return Math.hypot(this.x, this.y); },
    lengthSq() { return this.x * this.x + this.y * this.y; },
    normalized() { const l = Math.hypot(this.x, this.y); return l > 1e-6 ? new Vec2(this.x / l, this.y / l) : new Vec2(0, 0); },
    distance(v) { return Math.hypot(v.x - this.x, v.y - this.y); },
    lerp(v, t) { return new Vec2(this.x + (v.x - this.x) * t, this.y + (v.y - this.y) * t); },
    clone() { return new Vec2(this.x, this.y); },
    equals(v, eps = 1e-5) { return Math.abs(this.x - v.x) <= eps && Math.abs(this.y - v.y) <= eps; },
    angle() { return Math.atan2(this.y, this.x) * 180 / Math.PI; },
    rotated(deg) {
      const r = deg * Math.PI / 180, c = Math.cos(r), s = Math.sin(r);
      return new Vec2(this.x * c - this.y * s, this.x * s + this.y * c);
    },
    toArray() { return [this.x, this.y]; },
    toJSON() { return [this.x, this.y]; },
    toString() { return `vec2(${this.x}, ${this.y})`; },
  };
  const Vec3Methods = {
    set(x, y, z) { this.x = x; this.y = y; this.z = z; return this; },
    copy(v) { this.x = v.x; this.y = v.y; if (v.z !== undefined) this.z = v.z; return this; },
    add(v) { return new Vec3(this.x + v.x, this.y + v.y, this.z + (v.z || 0)); },
    sub(v) { return new Vec3(this.x - v.x, this.y - v.y, this.z - (v.z || 0)); },
    mul(v) { return typeof v === "number" ? new Vec3(this.x * v, this.y * v, this.z * v) : new Vec3(this.x * v.x, this.y * v.y, this.z * (v.z ?? 1)); },
    scale(s) { return new Vec3(this.x * s, this.y * s, this.z * s); },
    div(v) { return typeof v === "number" ? new Vec3(this.x / v, this.y / v, this.z / v) : new Vec3(this.x / v.x, this.y / v.y, this.z / (v.z ?? 1)); },
    dot(v) { return this.x * v.x + this.y * v.y + this.z * (v.z || 0); },
    cross(v) { return new Vec3(this.y * v.z - this.z * v.y, this.z * v.x - this.x * v.z, this.x * v.y - this.y * v.x); },
    length() { return Math.hypot(this.x, this.y, this.z); },
    lengthSq() { return this.x * this.x + this.y * this.y + this.z * this.z; },
    normalized() { const l = Math.hypot(this.x, this.y, this.z); return l > 1e-6 ? new Vec3(this.x / l, this.y / l, this.z / l) : new Vec3(0, 0, 0); },
    distance(v) { return Math.hypot(v.x - this.x, v.y - this.y, (v.z || 0) - this.z); },
    lerp(v, t) { return new Vec3(this.x + (v.x - this.x) * t, this.y + (v.y - this.y) * t, this.z + ((v.z || 0) - this.z) * t); },
    clone() { return new Vec3(this.x, this.y, this.z); },
    equals(v, eps = 1e-5) { return Math.abs(this.x - v.x) <= eps && Math.abs(this.y - v.y) <= eps && Math.abs(this.z - (v.z || 0)) <= eps; },
    toArray() { return [this.x, this.y, this.z]; },
    toJSON() { return [this.x, this.y, this.z]; },
    toString() { return `vec3(${this.x}, ${this.y}, ${this.z})`; },
  };
  const ColorMethods = {
    set(r, g, b, a = 1) { this.r = r; this.g = g; this.b = b; this.a = a; return this; },
    copy(c) { this.r = c.r; this.g = c.g; this.b = c.b; this.a = c.a ?? 1; return this; },
    clone() { return new Color(this.r, this.g, this.b, this.a); },
    withAlpha(a) { return new Color(this.r, this.g, this.b, a); },
    lerp(c, t) { return new Color(this.r + (c.r - this.r) * t, this.g + (c.g - this.g) * t, this.b + (c.b - this.b) * t, this.a + (c.a - this.a) * t); },
    mul(c) { return typeof c === "number" ? new Color(this.r * c, this.g * c, this.b * c, this.a) : new Color(this.r * c.r, this.g * c.g, this.b * c.b, this.a * c.a); },
    equals(c, eps = 1e-5) { return Math.abs(this.r - c.r) <= eps && Math.abs(this.g - c.g) <= eps && Math.abs(this.b - c.b) <= eps && Math.abs(this.a - c.a) <= eps; },
    toHex() {
      const h = (v) => Math.max(0, Math.min(255, Math.round(v * 255))).toString(16).padStart(2, "0");
      return "#" + h(this.r) + h(this.g) + h(this.b) + (this.a < 1 ? h(this.a) : "");
    },
    toArray() { return [this.r, this.g, this.b, this.a]; },
    toJSON() { return [this.r, this.g, this.b, this.a]; },
    toString() { return `color(${this.r}, ${this.g}, ${this.b}, ${this.a})`; },
  };

  class Vec2 {
    constructor(x = 0, y = 0) { this.x = x; this.y = y; }
    static fromAngle(deg) { const r = deg * Math.PI / 180; return new Vec2(Math.cos(r), Math.sin(r)); }
    static get zero() { return new Vec2(0, 0); }
    static get one() { return new Vec2(1, 1); }
  }
  class Vec3 {
    constructor(x = 0, y = 0, z = 0) { this.x = x; this.y = y; this.z = z; }
    get xy() { return new Vec2(this.x, this.y); }
    static get zero() { return new Vec3(0, 0, 0); }
    static get one() { return new Vec3(1, 1, 1); }
    static get up() { return new Vec3(0, 1, 0); }
  }
  class Color {
    constructor(r = 1, g = 1, b = 1, a = 1) { this.r = r; this.g = g; this.b = b; this.a = a; }
    static hex(s) { return parseColor(s); }
    static get white() { return new Color(1, 1, 1, 1); }
    static get black() { return new Color(0, 0, 0, 1); }
    static get red() { return new Color(1, 0, 0, 1); }
    static get green() { return new Color(0, 1, 0, 1); }
    static get blue() { return new Color(0, 0, 1, 1); }
    static get clear() { return new Color(0, 0, 0, 0); }
  }
  for (const [C, M] of [[Vec2, Vec2Methods], [Vec3, Vec3Methods], [Color, ColorMethods]])
    for (const k of Object.keys(M)) Object.defineProperty(C.prototype, k, { value: M[k], writable: true, configurable: true, enumerable: false });

  // Vectors, colours and rects are array-like too (live views included, they inherit this): v[1], [...v], destructuring,
  // for...of, Array.from(v). `length` is the count only where there is no length() method (Color, Rect); Vec2/Vec3/Vec4 keep
  // length() as the vector's magnitude. Not enumerable: Object.keys stays x y z w.
  function arrayLike(proto, keys) {
    keys.forEach((k, i) => Object.defineProperty(proto, i, {
      get() { return this[k]; }, set(v) { this[k] = v; }, configurable: true,
    }));
    Object.defineProperty(proto, Symbol.iterator, {
      value: function* () { for (const k of keys) yield this[k]; }, writable: true, configurable: true,
    });
    if (!("length" in proto)) Object.defineProperty(proto, "length", { value: keys.length, configurable: true });
  }
  arrayLike(Vec2.prototype, ["x", "y"]);
  arrayLike(Vec3.prototype, ["x", "y", "z"]);
  arrayLike(Color.prototype, ["r", "g", "b", "a"]);

  const NAMED_COLORS = {
    white: [1, 1, 1], black: [0, 0, 0], red: [1, 0, 0], green: [0, 0.5, 0], lime: [0, 1, 0], blue: [0, 0, 1],
    yellow: [1, 1, 0], cyan: [0, 1, 1], magenta: [1, 0, 1], gray: [0.5, 0.5, 0.5], grey: [0.5, 0.5, 0.5],
    orange: [1, 0.65, 0], purple: [0.5, 0, 0.5], pink: [1, 0.75, 0.8], brown: [0.65, 0.16, 0.16], transparent: [0, 0, 0, 0],
  };
  function parseColor(s) {
    if (typeof s !== "string") throw new Error(`color() expects a hex string like "#ffcc00" but got ${inspect(s)}`);
    const t = s.trim().toLowerCase();
    if (NAMED_COLORS[t]) { const c = NAMED_COLORS[t]; return new Color(c[0], c[1], c[2], c.length > 3 ? c[3] : 1); }
    let h = t.startsWith("#") ? t.slice(1) : t;
    if (!/^[0-9a-f]+$/.test(h) || ![3, 4, 6, 8].includes(h.length))
      throw new Error(`invalid color '${s}'. Use "#rgb", "#rrggbb", "#rrggbbaa" or a name like "red".`);
    if (h.length <= 4) h = h.split("").map((c) => c + c).join("");
    const v = (i) => parseInt(h.slice(i, i + 2), 16) / 255;
    return new Color(v(0), v(2), v(4), h.length === 8 ? v(6) : 1);
  }

  // Live views over engine memory --------------------------------------------------------------------------------
  function makeViewClass(Base, keys) {
    function View(h, t, f) { this.$h = h; this.$t = t; this.$f = f; Object.preventExtensions(this); }
    View.prototype = Object.create(Base.prototype, { constructor: { value: View, writable: true, configurable: true } });
    keys.forEach((k, i) => Object.defineProperty(View.prototype, k, {
      get() { return N.fgetn(this.$h, this.$t, this.$f, i); },
      set(v) { N.fsetn(this.$h, this.$t, this.$f, i, v); },
      enumerable: true, configurable: true,
    }));
    return View;
  }
  class Rect {
    constructor(x = 0, y = 0, w = 0, h = 0) { this.x = x; this.y = y; this.w = w; this.h = h; }
    contains(p) { return p.x >= this.x && p.y >= this.y && p.x <= this.x + this.w && p.y <= this.y + this.h; }
    toArray() { return [this.x, this.y, this.w, this.h]; }
    toJSON() { return [this.x, this.y, this.w, this.h]; }
  }
  arrayLike(Rect.prototype, ["x", "y", "w", "h"]);
  const Vec2View = makeViewClass(Vec2, ["x", "y"]);
  const Vec3View = makeViewClass(Vec3, ["x", "y", "z"]);
  const Vec4View = makeViewClass(Vec3, ["x", "y", "z", "w"]);
  const ColorView = makeViewClass(Color, ["r", "g", "b", "a"]);
  const RectView = makeViewClass(Rect, ["x", "y", "w", "h"]);
  arrayLike(Vec4View.prototype, ["x", "y", "z", "w"]);
  // Vec3 methods use .z only; Vec4 views keep w as an extra accessor.
  Object.defineProperty(Vec4View.prototype, "toJSON", { value() { return [this.x, this.y, this.z, this.w]; }, configurable: true });
  Object.defineProperty(Vec4View.prototype, "toArray", { value() { return [this.x, this.y, this.z, this.w]; }, configurable: true });

  function vec2(x, y) {
    if (x === undefined) return new Vec2(0, 0);
    if (typeof x === "number") return new Vec2(x, y === undefined ? x : y);
    if (Array.isArray(x)) return new Vec2(x[0] ?? 0, x[1] ?? 0);
    if (isObj(x)) return new Vec2(x.x ?? 0, x.y ?? 0);
    throw new Error(`vec2() expects numbers, an [x, y] array or an {x, y} object but got ${inspect(x)}`);
  }
  function vec3(x, y, z) {
    if (x === undefined) return new Vec3(0, 0, 0);
    if (typeof x === "number") return new Vec3(x, y === undefined ? x : y, z === undefined ? (y === undefined ? x : 0) : z);
    if (Array.isArray(x)) return new Vec3(x[0] ?? 0, x[1] ?? 0, x[2] ?? 0);
    if (isObj(x)) return new Vec3(x.x ?? 0, x.y ?? 0, x.z ?? 0);
    throw new Error(`vec3() expects numbers, an [x, y, z] array or an {x, y, z} object but got ${inspect(x)}`);
  }
  function color(r, g, b, a) {
    if (typeof r === "string") return parseColor(r);
    if (Array.isArray(r)) return new Color(r[0], r[1], r[2], r[3] ?? 1);
    if (isObj(r)) return new Color(r.r ?? 1, r.g ?? 1, r.b ?? 1, r.a ?? 1);
    if (r === undefined) return new Color(1, 1, 1, 1);
    if (g === undefined) return new Color(r, r, r, 1);
    return new Color(r, g, b, a ?? 1);
  }

  // Converts any script value into plain JSON-able data (entities -> ids, vectors -> arrays).
  function plain(v) {
    if (v === undefined) return null;
    if (v instanceof Entity) return v.id;
    if (Array.isArray(v)) return v.map(plain);
    if (ArrayBuffer.isView(v) && !(v instanceof DataView)) return Array.from(v); // Int32Array etc.: a flat JSON array
    if (isObj(v)) {
      if (typeof v.toJSON === "function") return plain(v.toJSON());
      const o = {};
      for (const k of Object.keys(v)) { if (v[k] !== undefined && typeof v[k] !== "function") o[k] = plain(v[k]); }
      return o;
    }
    return v;
  }

  // plain() for a save, without recursion: a value as deep as a save may hold (255 levels) converts in every build (an
  // unoptimised build's script stack holds about 220 nested calls), and one nested deeper, or one that contains itself,
  // is refused with the reason before anything changes, instead of "Maximum call stack size exceeded".
  const SAVE_DEPTH = 255;
  function plainForSave(api, key, value) {
    const tooDeep = () => { throw new RangeError(api + ": " + N.storageTooDeep(key) + " Nothing was changed."); };
    const root = [null];
    const todo = [value, root, 0, 0];  // groups of four: a value, the container it goes in, its key there, its depth
    while (todo.length) {
      const depth = todo.pop(), at = todo.pop(), into = todo.pop();
      let v = todo.pop();
      for (let n = 0; isObj(v) && !Array.isArray(v) && !(v instanceof Entity) && !ArrayBuffer.isView(v) &&
           typeof v.toJSON === "function"; ++n) {
        if (n >= SAVE_DEPTH) tooDeep();
        v = v.toJSON();
      }
      if (v === undefined) { into[at] = null; continue; }
      if (v instanceof Entity) { into[at] = v.id; continue; }
      const arr = Array.isArray(v);
      if (!arr && ArrayBuffer.isView(v) && !(v instanceof DataView)) { into[at] = Array.from(v); continue; }
      if (!arr && !isObj(v)) { into[at] = v; continue; }
      if (depth >= SAVE_DEPTH) tooDeep();
      const keys = arr ? null : Object.keys(v).filter((k) => v[k] !== undefined && typeof v[k] !== "function");
      const out = arr ? new Array(v.length) : {};
      if (!arr) for (const k of keys) out[k] = null;  // the keys keep their order
      into[at] = out;
      for (let i = (arr ? v.length : keys.length) - 1; i >= 0; --i) {
        const k = arr ? i : keys[i];
        todo.push(v[k], out, k, depth + 1);
      }
    }
    return root[0];
  }

  // ===================================================================================================== components
  const types = N.types();
  const typeByName = new Map();
  for (const t of types) typeByName.set(t.name, t);
  const TRANSFORM = typeByName.get("Transform");
  const SETTINGS = typeByName.get("SceneSettings");
  const viewClasses = new Map();
  const DEBUG_VIEW = Symbol.for("factoria.debugView");  // the script debugger (js/debugger.js) asks a view for its values

  function typeOf(name) {
    const t = typeByName.get(name);
    if (t) return t;
    return types[N.compType(name)]; // throws with a "did you mean" message
  }

  const FIELD_VIEW = { vec2: Vec2View, vec3: Vec3View, vec4: Vec4View, color: ColorView, rect: RectView };
  const FIELD_N = { vec2: 2, vec3: 3, vec4: 4, color: 4, rect: 4 };
  const FIELD_KEYS = { vec2: ["x", "y"], vec3: ["x", "y", "z"], vec4: ["x", "y", "z", "w"], color: ["r", "g", "b", "a"], rect: ["x", "y", "w", "h"] };

  // Converts any accepted vector form (Vec2/Vec3 instance, plain {x, y(, z)} object, [x, y(, z)] array) into a
  // plain array of n numbers (n = 2 or 3). A missing z becomes `zDefault` (0 for positions, 1 for scale).
  function vecArr(v, n, label, zDefault = 0) {
    let x, y, z;
    if (Array.isArray(v)) { x = v[0]; y = v[1]; z = v[2]; }
    else if (isObj(v) && !(v instanceof Entity)) { x = v.x; y = v.y; z = v.z; }
    const ok = typeof x === "number" && typeof y === "number" && (z === undefined || typeof z === "number") &&
      Number.isFinite(x) && Number.isFinite(y) && (z === undefined || Number.isFinite(z));
    if (!ok)
      throw new Error(`${label} expects ${n === 2 ? "a 2D vector" : "a 2D or 3D vector"}: a Vec2/Vec3 (vec2(x, y)), a plain ` +
        `{ x, y${n === 3 ? ", z?" : ""} } object or an [x, y${n === 3 ? ", z?" : ""}] array of finite numbers, but got ${inspect(v)}`);
    return n === 2 ? [x, y] : [x, y, z === undefined ? zDefault : z];
  }
  const rectArr = (r, label) => {
    const a = Array.isArray(r) ? r : isObj(r) ? [r.x, r.y, r.w, r.h] : null;
    if (!a || a.length < 4 || !a.slice(0, 4).every((x) => typeof x === "number" && Number.isFinite(x)))
      throw new Error(`${label} expects a Rect, a plain { x, y, w, h } object or an [x, y, w, h] array, but got ${inspect(r)}`);
    return a.slice(0, 4);
  };

  function toFloats(v, kind, label) {
    if (kind === "vec2") return vecArr(v, 2, label);
    if (kind === "vec3") {
      if (typeof v === "number" && label === "Transform.rotation") return [0, 0, v];
      if (typeof v === "number" && label === "Transform.scale") return [v, v, v];
      return vecArr(v, 3, label, label === "Transform.scale" ? 1 : 0);
    }
    if (Array.isArray(v)) return v;
    if (typeof v === "string" && kind === "color") return parseColor(v).toArray();
    if (isObj(v)) {
      const keys = FIELD_KEYS[kind];
      const out = keys.map((k) => v[k]);
      if (kind === "vec2" && out[0] === undefined && v[0] !== undefined) return [v[0], v[1]];
      return out;
    }
    throw new Error(`${label} expects ${kind === "color" ? '{r, g, b, a}, [r, g, b, a] or "#rrggbb"' : "{" + FIELD_KEYS[kind].join(", ") + "} or an array"}, got ${inspect(v)}`);
  }

  function unknownField(t, k, names) {
    const sug = closest(k, names);
    return new Error(`${t.name} has no field '${String(k)}'.` + (sug ? ` Did you mean '${sug}'?` : "") + ` Fields: ${names.join(", ")}`);
  }

  // A component view is a handle: the entity's handle plus the component's type, and nothing else (no engine memory, no
  // copy), so one view per (entity, type) can be kept for as long as the entity's JS object lives (Entity.$view) and it
  // never goes stale: every read and write resolves the entity and the component again in the engine. A destroyed entity
  // or a removed component therefore gives the engine's teaching error ("entity 'x' was destroyed", "has no Sprite
  // component"), and adding the component again makes the same view work again.
  // Per type, once: the getters and setters of every field (the field's index is fixed here, no name is looked up on an
  // access) as ready property descriptors, and a prototype that holds the methods. A view gets the fields as OWN
  // accessors (Object.keys, spread and for...in list them as before) and no Proxy of its own: the only Proxy of a type
  // sits at the end of the prototype chain, so a field that exists is found before it and only a name that does not
  // exist runs it, to say "did you mean". The private members ($h, the field-view cache $c) are not enumerable.
  const NO_FIELD_VIEWS = Object.freeze([]);
  function viewClassFor(t) {
    let make = viewClasses.get(t.id);
    if (make) return make;
    const names = t.fields.map((f) => f.name);
    // $c holds the live field views by field index, as a dense array (an empty one filled at index 3 would turn slow); a type
    // with no vector field shares one empty array.
    const hasVecField = t.fields.some((f) => f.kind in FIELD_VIEW);
    const C = function ComponentView() {};
    Object.defineProperty(C, "name", { value: t.name + "View" });
    const proto = C.prototype;
    const fieldDescs = {};
    t.fields.forEach((f, fi) => {
      const label = `${t.name}.${f.name}`;
      const ti = t.id;
      let get, set;
      switch (f.kind) {
        case "vec2": case "vec3": case "vec4": case "color": case "rect": {
          const V = FIELD_VIEW[f.kind];
          // the live view of the field holds only (handle, type, field): one per component view is enough
          get = function () { const c = this.$c; return c[fi] ?? (c[fi] = new V(this.$h, ti, fi)); };
          set = function (v) { N.fset(this.$h, ti, fi, toFloats(v, f.kind, label)); };
          break;
        }
        case "entity":
          get = function () { return entityOf(N.fget(this.$h, ti, fi)); };
          set = function (v) { N.fset(this.$h, ti, fi, v instanceof Entity ? v.$h : v); };
          break;
        case "json":
          get = function () { return N.fget(this.$h, ti, fi); };
          set = function (v) { N.fset(this.$h, ti, fi, plain(v)); };
          break;
        default:
          get = function () { return N.fget(this.$h, ti, fi); };
          set = function (v) { N.fset(this.$h, ti, fi, v); };
      }
      fieldDescs[f.name] = { get, set, enumerable: true, configurable: true };
    });
    Object.defineProperties(proto, {
      toJSON: { value() { return N.compJson(this.$h, t.id); }, configurable: true },
      toString: { value() { return `${t.name}(${this.$h < 0 ? "settings" : N.idOf(this.$h)})`; }, configurable: true },
      $type: { get() { return t.name; }, set() { throw new Error(`${t.name} view: '$type' is read-only`); } },
      // What the script debugger shows for a view: the values of the fields (it never runs a getter itself).
      [DEBUG_VIEW]: { value() { const o = {}; for (const k of names) { try { o[k] = this[k]; } catch (e) { o[k] = `<${e.message}>`; } } return o; }, configurable: true },
    });
    // The names a view does not have: a read says "did you mean" when a field is close, a write always throws.
    Object.setPrototypeOf(proto, new Proxy(Object.prototype, {
      get(target, k, recv) {
        if (typeof k === "symbol" || k in target) return Reflect.get(target, k, recv);
        if (typeof k === "string" && k !== "then" && !k.startsWith("$")) {
          const sug = closest(k, names);
          if (sug) throw unknownField(t, k, names);
        }
        return undefined;
      },
      set(target, k) { throw unknownField(t, k, names); },
    }));
    make = function (h) {
      const v = Object.create(proto, fieldDescs);
      Object.defineProperty(v, "$h", { value: h });
      Object.defineProperty(v, "$c", { value: hasVecField ? new Array(t.fields.length).fill(undefined) : NO_FIELD_VIEWS });
      return v;
    };
    viewClasses.set(t.id, make);
    return make;
  }
  // The view of a component of the entity with handle h (-1: the scene settings): kept on the entity's JS object when it
  // has one (Entity.$view), made for the call otherwise.
  const settingsViews = new Map();
  function viewOf(h, t) {
    if (h < 0) {
      let v = settingsViews.get(t.id);
      if (v === undefined) { v = viewClassFor(t)(h); settingsViews.set(t.id, v); }
      return v;
    }
    const e = entityCache.get(h);
    return e !== undefined ? e.$view(t) : viewClassFor(t)(h);
  }

  // Converts component fields written by a script into JSON for the engine: Entity -> id, vectors -> arrays
  // (any accepted vector form; 2D values get z = 0, scale z = 1, a number rotation means z degrees).
  function lookupType(name) {
    if (typeByName.has(name)) return typeByName.get(name);
    const l = String(name).toLowerCase();
    for (const t of types) if (t.name.toLowerCase() === l) return t;
    return undefined;
  }
  function fieldsPlain(typeName, fields) {
    if (!isObj(fields) || Array.isArray(fields)) return plain(fields);
    const t = lookupType(typeName);
    const out = {};
    for (const k of Object.keys(fields)) {
      const v = fields[k];
      if (v === undefined || typeof v === "function") continue;
      const f = t && t.fields.find((x) => x.name === k);
      if (f && (f.kind === "vec2" || f.kind === "vec3") && v !== null) out[k] = toFloats(v, f.kind, `${t.name}.${k}`);
      else out[k] = plain(v);
    }
    return out;
  }
  function entityPlain(j) {
    if (!isObj(j) || Array.isArray(j)) return plain(j);
    const out = {};
    for (const k of Object.keys(j)) {
      const v = j[k];
      if (v === undefined) continue;
      if (k === "components" && isObj(v)) {
        out.components = {};
        for (const c of Object.keys(v)) out.components[c] = fieldsPlain(c, v[c]);
      } else if (k === "children" && Array.isArray(v)) out.children = v.map(entityPlain);
      else out[k] = plain(v);
    }
    return out;
  }
  // position / rotation / scale / props options shared by world.spawn and world.spawnPrefab.
  function applySpawnOptions(ov, opts, what) {
    ov.components = ov.components || {};
    if (opts.position !== undefined || opts.rotation !== undefined || opts.scale !== undefined) {
      const tr = ov.components.Transform = ov.components.Transform || {};
      if (opts.position !== undefined) tr.position = vecArr(opts.position, 3, `${what} position`);
      if (opts.rotation !== undefined) tr.rotation = typeof opts.rotation === "number" ? [0, 0, opts.rotation] : vecArr(opts.rotation, 3, `${what} rotation (a number = degrees around z, or a vector)`);
      if (opts.scale !== undefined) tr.scale = typeof opts.scale === "number" ? [opts.scale, opts.scale, opts.scale] : vecArr(opts.scale, 3, `${what} scale`, 1);
    }
    if (opts.props !== undefined) {
      if (!isObj(opts.props) || Array.isArray(opts.props)) throw new Error(`${what} props must be an object merged into Script.props, e.g. { speed: 3 }`);
      const sc = ov.components.Script = ov.components.Script || {};
      sc.props = Object.assign({}, sc.props || {}, plain(opts.props));
    }
    return ov;
  }

  // ========================================================================================================= Entity
  const entityCache = new Map();
  function entityOf(h) {
    if (h === null || h === undefined) return null;
    let e = entityCache.get(h);
    if (e === undefined) { e = new Entity(h); entityCache.set(h, e); }
    return e;
  }
  function entityHandle(e, what) {
    if (e instanceof Entity) return e.$h;
    if (typeof e === "string") {
      const h = N.find(e);
      if (h === null) throw new Error(`${what}: no entity with id or name '${e}'`);
      return h;
    }
    throw new Error(`${what}: expected an Entity but got ${inspect(e)}`);
  }

  // A game feel action ({ action: name, ...options }) from the options a script passed: colours and vectors become plain
  // arrays, the rest goes through, so an option the engine does not know is reported there with a "did you mean".
  function feelAction(name, opts, what) {
    if (opts !== undefined && opts !== null && (!isObj(opts) || Array.isArray(opts)))
      throw new Error(`${what}: the options must be an object such as { duration: 0.1 } but got ${inspect(opts)}`);
    const a = { action: name };
    for (const k of Object.keys(opts ?? {})) {
      const v = opts[k];
      if (v === undefined) continue;
      if (k === "color") a[k] = typeof v === "string" ? v : Array.isArray(v) ? v : [v.r, v.g, v.b, v.a ?? 1];
      else if (k === "direction" && name !== "fade") a[k] = vecArr(v, 3, `${what} \`direction\``);
      else if (k === "at") a[k] = vecArr(v, 3, `${what} \`at\``);
      else if (k === "anchor") a[k] = vecArr(v, 2, `${what} \`anchor\``).slice(0, 2);
      else if (k === "screen") a[k] = vecArr(v, 2, `${what} \`screen\``);
      else if (k === "world") a[k] = vecArr(v, 3, `${what} \`world\``);
      else if (k === "region") a[k] = rectArr(v, `${what} \`region\``).slice(0, 4);
      else a[k] = v;
    }
    return a;
  }

  // Starts a transient screen effect (camera.shockwave ...): opts.camera picks the camera, default every camera.
  function screenFx(name, opts, what, extra) {
    let cam;
    if (isObj(opts) && !Array.isArray(opts)) {
      opts = { ...opts };
      cam = opts.camera;
      delete opts.camera;
    }
    const a = feelAction(name, extra ? { ...(opts ?? {}), ...extra } : opts, what);
    N.feelDo(cam === undefined || cam === null ? null : entityHandle(cam, `${what} option camera`), a);
  }

  class Entity {
    // $h and $v are private: not enumerable, so Object.keys(entity), a spread and the "its members" list of a miss do not show them.
    // $v (the views by type id) is a dense array of one slot per component type: filled by index it stays a fast array.
    constructor(h) {
      Object.defineProperty(this, "$h", { value: h, writable: true });
      Object.defineProperty(this, "$v", { value: null, writable: true });
    }
    // The component view of this entity for type t: made once, kept here (a view is only a handle, so it cannot go stale).
    $view(t) {
      let a = this.$v;
      if (a === null) a = this.$v = new Array(types.length).fill(undefined);
      return a[t.id] ?? (a[t.id] = viewClassFor(t)(this.$h));
    }
    get id() { return N.idOf(this.$h); }
    set id(v) { N.setId(this.$h, v); }
    get name() { return N.getName(this.$h); }
    set name(v) { N.setName(this.$h, String(v)); }
    get tags() { return N.tags(this.$h); }
    set tags(v) { N.setTags(this.$h, v); }
    get active() { return N.getActive(this.$h); }
    set active(v) { N.setActive(this.$h, !!v); }
    get activeInHierarchy() { return N.activeInHierarchy(this.$h); }
    get alive() { return N.alive(this.$h); }
    get transform() { return this.$view(TRANSFORM); }
    get position() { return this.$view(TRANSFORM).position; }
    set position(v) { this.$view(TRANSFORM).position = v; }
    get worldPosition() { const p = N.worldPos(this.$h); return new Vec3(p[0], p[1], p[2]); }
    set worldPosition(v) { N.setWorldPos(this.$h, vecArr(v, 3, "entity.worldPosition")); }
    get absolutePosition() { return N.absolutePos(this.$h); }
    get(name) {
      const t = typeOf(name);
      return N.hasCompT(this.$h, t.id) ? this.$view(t) : null;
    }
    has(name) { return N.hasComp(this.$h, name); }
    add(name, fields) { const ti = N.addComp(this.$h, name, fields === undefined ? null : fieldsPlain(name, fields)); return this.$view(types[ti]); }
    set(name, fields) { N.patchComp(this.$h, name, fieldsPlain(name, fields)); return this.get(name); }
    remove(name) { return N.removeComp(this.$h, name); }
    components() { return N.compNames(this.$h); }
    destroy() { if (N.alive(this.$h)) N.destroy(this.$h); }
    get parent() { return entityOf(N.parent(this.$h)); }
    get children() { return N.children(this.$h).map(entityOf); }
    setParent(parent, keepWorld = false, index = undefined) {
      N.setParent(this.$h, parent === null || parent === undefined ? null : entityHandle(parent, "setParent"), keepWorld, index);
    }
    hasTag(t) { return N.hasTag(this.$h, t); }
    addTag(t) { N.addTag(this.$h, t); }
    removeTag(t) { N.removeTag(this.$h, t); }
    get behaviour() { return N.behaviour(this.$h); }
    send(method, ...args) {
      const b = N.behaviour(this.$h);
      if (!b || typeof b[method] !== "function") return undefined;
      const previous = running.of;  // the method is the receiver's code, not the caller's: so is what it registers
      running.of = b;
      try { return b[method](...args); } finally { running.of = previous; }
    }
    bounds() { const b = N.bounds(this.$h); return b === null ? null : new Rect(b[0], b[1], b[2], b[3]); }
    teleport() { N.interpTeleport(this.$h); }
    isGrounded(tolerance) { return N.isGrounded(this.$h, tolerance === undefined ? -1 : tolerance); }
    isTouching(direction, tolerance) { const d = vecArr(direction, 3, "entity.isTouching(direction)"); return N.isTouching(this.$h, d[0], d[1], d[2], tolerance === undefined ? (N.hasComp(this.$h, "RigidBody3D") || N.hasComp(this.$h, "Collider3D") ? 0.05 : 2) : tolerance); }
    emitBurst(count = 10) { N.particlesBurst(this.$h, count); }
    // Game feel (docs/GAME_FEEL.md). Each one starts a short effect that never changes the entity's own Transform.
    flash(opts) { N.feelDo(this.$h, feelAction("flash", opts, "entity.flash(opts)")); }
    squash(opts) { N.feelDo(this.$h, feelAction("squash", opts, "entity.squash(opts)")); }
    knockback(direction, opts) {
      if (isObj(direction) && !Array.isArray(direction) && direction.x === undefined && opts === undefined) { opts = direction; direction = opts.direction; }
      N.feelDo(this.$h, feelAction("knockback", { ...(opts ?? {}), direction }, "entity.knockback(direction, opts)"));
    }
    get isKnockedBack() { return N.feelInfo(this.$h)[0] > 0; }
    get knockbackRemaining() { return N.feelInfo(this.$h)[0]; }
    get animator() {
      if (!N.hasComp(this.$h, "Animator"))
        throw new Error(`entity '${this.id}' has no Animator component; add one next to a MeshRenderer with a skinned glTF: entity.add("Animator", {clip: "Idle"})`);
      return new AnimatorApi(this.$h);
    }
    get spriteAnimator() {
      if (!N.hasComp(this.$h, "SpriteAnimator"))
        throw new Error(`entity '${this.id}' has no SpriteAnimator component; add one next to a Sprite whose texture has a sheet: entity.add("SpriteAnimator", {clip: "idle"})`);
      return new SpriteAnimatorApi(this.$h);
    }
    get textReveal() {
      if (!N.hasComp(this.$h, "Text"))
        throw new Error(`entity '${this.id}' has no Text component; add one: entity.add("Text", {text: "Hello", revealSpeed: 30})`);
      return new TextRevealApi(this.$h);
    }
    get tilemap() {
      if (!N.hasComp(this.$h, "Tilemap"))
        throw new Error(`entity '${this.id}' has no Tilemap component; add one with entity.add("Tilemap", {...}) or build it with scene.place_ascii`);
      return new TilemapApi(this.$h);
    }
    get vehicle() {
      if (!N.hasComp(this.$h, "Vehicle"))
        throw new Error(`entity '${this.id}' has no Vehicle component; vehicle.create makes a whole vehicle, or add one to the entity with a dynamic RigidBody3D and a Wheel on a child per wheel`);
      return new VehicleApi(this.$h);
    }
    get video() {
      if (!N.hasComp(this.$h, "Video"))
        throw new Error(`entity '${this.id}' has no Video component; add one: entity.add("Video", {path: "assets/video/intro.mpg"})`);
      return new VideoApi(this.$h);
    }
    get music() {
      if (!N.hasComp(this.$h, "MusicPlayer"))
        throw new Error(`entity '${this.id}' has no MusicPlayer component; add one: entity.add("MusicPlayer", {song: "music/theme.song.json"})`);
      return new MusicApi(this.$h);
    }
    toJSON() { return N.entityJson(this.$h, true, false); }
    toString() { return `Entity(${this.id})`; }
  }
  if (STRICT) {
    const entityMembers = Object.getOwnPropertyNames(Entity.prototype).filter((k) => k !== "constructor" && !k.startsWith("$"));
    Object.setPrototypeOf(Entity.prototype, strictProto("entity", (e) => [...Object.keys(e).filter((k) => !k.startsWith("$")), ...entityMembers],
      "An entity has no field of your own until you assign one (entity.hp = 3); keep game state in the Behaviour (this.hp) or in a component's fields, and read a component with entity.get(\"Name\")."));
  }

  // ============================================================================================ behaviour context
  // What a behaviour registers (timers, tweens, listeners) ends with it. `running.of` is the Behaviour whose code runs: the engine
  // sets it around every lifecycle hook (Impl::call_method), entity.send() sets the receiver, and timers, tweens and listeners run
  // their callbacks as the one that registered them. Promise jobs carry no context: in the code after an `await` it is null.
  const running = { of: null };
  const born = new WeakMap();  // instance -> { scene, path }
  const endedBehaviours = new WeakSet();  // destroyed, removed or replaced by a hot reload
  const endingBehaviours = new WeakSet();  // destroy_behaviour is running their onDisable / onDestroy: they own nothing new
  let sceneNumber = 0;  // bumped by resetScene: the instances of an earlier scene ended with it
  const isEnded = (b) => endedBehaviours.has(b) || born.get(b)?.scene !== sceneNumber;
  const liveBehaviour = (b) => (b !== null && !isEnded(b) && !endingBehaviours.has(b) ? b : null);
  const warnedEnded = new WeakSet();  // classes
  // True when `b` already ended, so that this.after and friends do nothing: they can only be reached then from code after an
  // `await` (or a callback that outlived the behaviour). Said once per class.
  function refuseEnded(b, call) {
    if (!isEnded(b)) return false;
    if (!warnedEnded.has(b.constructor)) {
      warnedEnded.add(b.constructor);
      N.log(3, `${born.get(b)?.path || b.constructor.name}: this.${call}() was called by a ${b.constructor.name} that had already ended ` +
        "(its entity was destroyed, its Script removed or changed, a hot reload or a scene load), usually by code after an `await`: it does nothing.");
    }
    return true;
  }
  // Map key -> Set: what an owner (or a target entity) holds, so dropping it never scans the others.
  function indexAdd(map, key, item) {
    if (key === null) return;
    let set = map.get(key);
    if (!set) map.set(key, (set = new Set()));
    set.add(item);
  }
  function indexDelete(map, key, item) {
    const set = map.get(key);
    if (set && set.delete(item) && set.size === 0) map.delete(key);
  }

  // A listener about entity `h` (the events of one entity, ui.on with an Entity target) ends with that entity: the whole handle,
  // not the id, which a new entity may take. It also ends with a behaviour only when the running one is that entity's own:
  // ownerAmong(h) is then `h`. One registered on another entity (an effect the behaviour spawned) outlives the behaviour.
  function ownerAmong(h) {
    const b = liveBehaviour(running.of);
    return b !== null && b.entity?.$h === h ? h : null;
  }
  // The .on of entity.animator, spriteAnimator, textReveal, video and music.
  function addEntityListener(name, fn, h) {
    if (!N.alive(h)) return () => {};
    const id = N.idOf(h);
    return addListener(name, (data, source) => { if (data && data.id === id) fn(data, source); }, ownerAmong(h), h);
  }

  // ===================================================================================================== animator
  // entity.animator: skeletal animation of a skinned glTF or keyframed 2D clips (*.anim.json). The Animator component (scene JSON) holds the state; the
  // engine advances it in the fixed step. Everything here is a thin wrapper over that component.
  class AnimatorApi {
    constructor(h) { this.$h = h; }
    get component() { return viewOf(this.$h, typeOf("Animator")); }
    play(clip, fadeSeconds = this.component.fade) { N.animCall(this.$h, "play", String(clip), fadeSeconds); }
    stop() { N.animCall(this.$h, "stop"); }
    sample(clip, time) { N.animCall(this.$h, "sample", String(clip), time); }
    setLayerWeight(layer, weight, options) { N.animCall(this.$h, "layerWeight", String(layer), weight, options); }
    playLayer(layer, clip, options = this.component.fade) {
      const o = typeof options === "object" && options !== null ? { fade: this.component.fade, ...options } : options;
      N.animCall(this.$h, "layerPlay", String(layer), String(clip), o);
    }
    aim(point, options) {
      const r = N.animCall(this.$h, "aim", point, options);
      return { yaw: r[0], pitch: r[1] };
    }
    set(name, value) { N.animCall(this.$h, "set", String(name), value); }
    get(name) {
      const c = this.component, v = c.values;
      if (name in v) return v[name];
      const p = c.params;
      if (name in p) return p[name];
      if (name === "state") return c.state;
      throw new Error(`the Animator has no parameter '${name}'${closest(name, Object.keys(p)) ? `; did you mean '${closest(name, Object.keys(p))}'?` : "; declare it in the Animator's params"}`);
    }
    trigger(name) { N.animCall(this.$h, "trigger", String(name)); }
    boneTransform(name) {
      const t = N.animCall(this.$h, "boneTransform", String(name));
      return { position: new Vec3(t[0], t[1], t[2]), rotation: new Vec3(t[3], t[4], t[5]), scale: new Vec3(t[6], t[7], t[8]) };
    }
    get clips() { return N.animCall(this.$h, "clips").map((c) => c.name); }
    duration(clip) {
      const c = N.animCall(this.$h, "clips").find((x) => x.name === clip);
      if (!c) throw new Error(`no animation clip '${clip}'; the model has: ${this.clips.join(", ") || "(none)"}${closest(clip, this.clips) ? `. Did you mean '${closest(clip, this.clips)}'?` : ""}`);
      return c.duration;
    }
    on(name, fn) { return addEntityListener(name, fn, this.$h); }
    get state() { return this.component.state; }
    get clip() { return this.component.clip; }
    set clip(v) { this.component.clip = v; }
    get time() { return this.component.time; }
    set time(v) { this.component.time = v; }
    get speed() { return this.component.speed; }
    set speed(v) { this.component.speed = v; }
    get loop() { return this.component.loop; }
    set loop(v) { this.component.loop = v; }
    get playing() { return this.component.playing; }
    set playing(v) { this.component.playing = v; }
    // Root motion (Animator.rootMotion): what the last fixed step took from the clip's root, in the entity's frame (model units) and as a turn in degrees.
    get rootDelta() { return this.component.rootDelta; }
    get rootYawDelta() { return this.component.rootYawDelta; }
  }

  // ====================================================================================================== vehicle
  // entity.vehicle: the inputs and the state of a Vehicle component. The engine drives it in the fixed step.
  class VehicleApi {
    constructor(h) { this.$h = h; }
    get component() { return viewOf(this.$h, typeOf("Vehicle")); }
    get throttle() { return this.component.throttle; }
    set throttle(v) { this.component.throttle = math.clamp(+v || 0, 0, 1); }
    get brake() { return this.component.brake; }
    set brake(v) { this.component.brake = math.clamp(+v || 0, 0, 1); }
    get steer() { return this.component.steer; }
    set steer(v) { this.component.steer = math.clamp(+v || 0, -1, 1); }
    get handbrake() { return this.component.handbrake; }
    set handbrake(v) { this.component.handbrake = math.clamp(+v || 0, 0, 1); }
    get clutch() { return this.component.clutch; }
    set clutch(v) { this.component.clutch = math.clamp(+v || 0, 0, 1); }
    get gear() { return this.component.gear; }
    set gear(v) { this.component.gear = math.clamp(Math.trunc(+v) || 0, -1, 16); }
    get speed() { return this.component.speed; }
    get speedKmh() { return this.component.speed * 3.6; }
    get rpm() { return this.component.rpm; }
    get currentGear() { return this.component.currentGear; }
    get grounded() { return this.component.airTime === 0; }
    info() { return fa.call("vehicle.info", { entity: N.idOf(this.$h) }); }
    resetUpright(yaw) {
      const args = { entity: N.idOf(this.$h), upright: true };
      if (yaw !== undefined && yaw !== null) args.yaw = +yaw;
      fa.call("vehicle.set", args);
    }
    teleport(position, yaw) {
      const args = { entity: N.idOf(this.$h), position: vecArr(position, 3, "vehicle.teleport(position, yaw) `position`") };
      if (yaw !== undefined && yaw !== null) args.yaw = +yaw;
      fa.call("vehicle.set", args);
    }
    setWheelEnabled(wheel, enabled) {
      const id = typeof wheel === "string" ? wheel : wheel?.id;
      fa.call("vehicle.set", { entity: N.idOf(this.$h), wheel: id, enabled: !!enabled });
    }
    hitch(options) {
      const args = { entity: N.idOf(this.$h) };
      const other = options?.other;
      if (other !== undefined && other !== null) args.other = typeof other === "string" ? other : other.id;
      if (options?.range !== undefined && options.range !== null) args.range = +options.range;
      return fa.call("vehicle.hitch", args);
    }
    unhitch() { return fa.call("vehicle.unhitch", { entity: N.idOf(this.$h) }).trailers; }
    on(name, fn) { return addEntityListener("vehicle." + name, fn, this.$h); }
  }

  // ============================================================================================== sprite animator
  // entity.spriteAnimator: plays the named clips of a sprite sheet (the `sheet` entry of the texture in assets.json). The
  // SpriteAnimator component holds the state; the fixed simulation step advances it.
  class SpriteAnimatorApi {
    constructor(h) { this.$h = h; }
    get component() { return viewOf(this.$h, typeOf("SpriteAnimator")); }
    play(name, restart = false) { N.spriteAnimCall(this.$h, "play", String(name), !!restart); }
    stop() { this.component.playing = false; }
    resume() { this.component.playing = true; }
    get clips() { return N.spriteAnimCall(this.$h, "clips").map((c) => c.name); }
    clipInfo(name) {
      const all = N.spriteAnimCall(this.$h, "clips");
      const c = all.find((x) => x.name === name);
      if (!c) { const names = all.map((x) => x.name); throw new Error(`no sprite clip '${name}'; the sheet has: ${names.join(", ") || "(none)"}${closest(name, names) ? `. Did you mean '${closest(name, names)}'?` : ""}`); }
      return c;
    }
    on(name, fn) { return addEntityListener(name, fn, this.$h); }
    get clip() { return this.component.clip; }
    set clip(v) { this.component.clip = v; }
    get mode() { return this.component.mode; }
    set mode(v) { this.component.mode = v; }
    get loopMode() { return this.component.loopMode; }
    set loopMode(v) { this.component.loopMode = v; }
    get frame() { return this.component.frame; }
    get time() { return this.component.time; }
    set time(v) { this.component.time = v; }
    get playing() { return this.component.playing; }
    set playing(v) { this.component.playing = v; }
    get ended() { return this.component.ended; }
  }

  // ======================================================================================================== text reveal
  // entity.textReveal: control and follow the timed reveal of a Text (Text.revealSpeed). The Text component holds the state
  // (revealElapsed); the simulation step (world space) or the UI frame (screen space) advances it.
  class TextRevealApi {
    constructor(h) { this.$h = h; }
    get component() { return viewOf(this.$h, typeOf("Text")); }
    skip() { return N.textRevealCall(this.$h, "skip"); }
    restart() { return N.textRevealCall(this.$h, "restart"); }
    get isRevealing() { return N.textRevealCall(this.$h, "info").revealing; }
    get progress() { const i = N.textRevealCall(this.$h, "info"); return i.total > 0 ? i.revealed / i.total : 1; }
    get revealed() { return N.textRevealCall(this.$h, "info").revealed; }
    get total() { return N.textRevealCall(this.$h, "info").total; }
    get elapsed() { return N.textRevealCall(this.$h, "info").elapsed; }
    get duration() { return N.textRevealCall(this.$h, "info").duration; }
    onEnded(fn) { return addEntityListener("textRevealed", fn, this.$h); }
    onChar(fn) { return addEntityListener("textRevealChar", fn, this.$h); }
  }

  // ======================================================================================================== tilemap
  // entity.tilemap: reads and writes single tiles of a Tilemap component in place (the tiles array is not copied or
  // replaced), so a script can dig, build or open doors every frame. 2D physics rebuilds only the colliders it changes.
  class TilemapApi {
    constructor(h) { this.$h = h; }
    get component() { return viewOf(this.$h, typeOf("Tilemap")); }
    // The size drawing and collision use, read natively: `tiles` is not copied to the script.
    get width() { return N.tileDims(this.$h)[0]; }
    get height() { return N.tileDims(this.$h)[1]; }
    getTile(x, y) {
      if (typeof x !== "number" || typeof y !== "number") throw new Error(`tilemap.getTile(x, y) expects two cell numbers, got ${inspect(x)}, ${inspect(y)}`);
      return N.tileGet(this.$h, x, y);
    }
    setTile(x, y, tile) {
      if (typeof x !== "number" || typeof y !== "number" || typeof tile !== "number")
        throw new Error(`tilemap.setTile(x, y, tile) expects three numbers (cell column, cell row, tile index or -1), got ${inspect(x)}, ${inspect(y)}, ${inspect(tile)}`);
      N.tileSet(this.$h, x, y, tile);
    }
    // The cell under a WORLD point (a Vec2, {x, y} or [x, y]; for the mouse use camera.screenToWorld first), by the entity's
    // transform and the map's projection (square or diamond). null when the point is outside the map.
    cellAt(point) {
      const p = vecArr(point, 2, "tilemap.cellAt(point)");
      const [col, row, inside] = N.tileCellAt(this.$h, p[0], p[1]);
      return inside ? { col, row } : null;
    }
    // The WORLD position of the centre of cell (col, row); the cell may lie outside the map.
    cellToWorld(col, row) {
      if (typeof col !== "number" || typeof row !== "number" || !Number.isFinite(col) || !Number.isFinite(row))
        throw new Error(`tilemap.cellToWorld(col, row) expects two cell numbers, got ${inspect(col)}, ${inspect(row)}`);
      const w = N.tileCellToWorld(this.$h, col, row);
      return vec2(w[0], w[1]);
    }
    // Autotile (Tilemap.terrains): sets the cells to a terrain and re-tiles them and the cells around them. `cells` is a list
    // of [col, row] pairs or {col, row} objects. Returns {painted, outside, changed, changes: [{col, row, from, to}]}.
    paintTerrain(terrain, cells) { return N.tilePaintTerrain(this.$h, terrainName(terrain, "paintTerrain"), terrainCells(cells, "paintTerrain"), 0); }
    // The same with the cells emptied (-1); the cells next to them are re-tiled.
    eraseTerrain(terrain, cells) { return N.tilePaintTerrain(this.$h, terrainName(terrain, "eraseTerrain"), terrainCells(cells, "eraseTerrain"), 1); }
    // Re-tiles every cell that belongs to a terrain (after writing tiles by hand or changing the rules).
    retile() { return N.tileRetile(this.$h); }
    // Block editing (the commands tilemap.set_tiles, tilemap.fill, tilemap.stamp, tilemap.copy). `options.layer` is "tiles"
    // (default) or "logic". Writing calls return {id, layer, changed, outside, previous}: `previous` is what setTiles takes to undo.
    setTiles(cells, options) {
      if (!Array.isArray(cells)) throw new Error(`tilemap.setTiles(cells) expects a list of {col, row, tile} (or [col, row, tile]), got ${inspect(cells)}`);
      const list = cells.map((c, i) => {
        if (Array.isArray(c) && c.length === 3) return { col: c[0], row: c[1], tile: c[2] };
        if (c && typeof c === "object") return { col: c.col, row: c.row, tile: c.tile !== undefined ? c.tile : c.value };
        throw new Error(`tilemap.setTiles: cells[${i}] is ${inspect(c)}, not {col, row, tile} or [col, row, tile]`);
      });
      return fa.call("tilemap.set_tiles", Object.assign({ id: N.idOf(this.$h), cells: list }, tileLayerOption(options)));
    }
    // `region` is {rect: {col, row, w, h}} or {flood: {col, row, diagonal?}}.
    fill(value, region, options) {
      if (typeof value !== "number" || !region || typeof region !== "object")
        throw new Error(`tilemap.fill(value, {rect} or {flood}) expects a number and {rect: {col, row, w, h}} or {flood: {col, row}}, got ${inspect(value)}, ${inspect(region)}`);
      return fa.call("tilemap.fill", Object.assign({ id: N.idOf(this.$h), value, rect: region.rect, flood: region.flood }, tileLayerOption(options)));
    }
    // `block` is {w, h, tiles} as copy() returns; options {flipX, flipY, rotate: 0|90|180|270, layer}.
    stamp(col, row, block, options) {
      if (typeof col !== "number" || typeof row !== "number" || !block || typeof block !== "object")
        throw new Error(`tilemap.stamp(col, row, block) expects two cell numbers and a block {w, h, tiles}, got ${inspect(col)}, ${inspect(row)}, ${inspect(block)}`);
      const o = options || {};
      return fa.call("tilemap.stamp", Object.assign({ id: N.idOf(this.$h), col, row, block, flipX: o.flipX, flipY: o.flipY, rotate: o.rotate }, tileLayerOption(options)));
    }
    // Reads {col, row, w, h} as a block {w, h, tiles}.
    copy(rect, options) {
      if (!rect || typeof rect !== "object") throw new Error(`tilemap.copy(rect) expects {col, row, w, h}, got ${inspect(rect)}`);
      return fa.call("tilemap.copy", Object.assign({ id: N.idOf(this.$h), rect }, tileLayerOption(options))).block;
    }
    // Rule layers (Tilemap.rules): the commands tilemap.apply_rules and tilemap.check_rules. applyRules(rect?) dresses the map from
    // its logic layer (rect {col, row, w, h}, default the whole map) and returns {region, changed, outputs: [{target, id, changed,
    // previous, changes, changesTruncated}]}; checkRules() returns {ok, errors, warnings, semantic, issues: [{severity, pointer, rule, message}]}.
    applyRules(rect) {
      if (rect !== undefined && (!rect || typeof rect !== "object"))
        throw new Error(`tilemap.applyRules(rect?) expects {col, row, w, h} or nothing, got ${inspect(rect)}`);
      return fa.call("tilemap.apply_rules", Object.assign({ id: N.idOf(this.$h) }, rect ? { rect } : {}));
    }
    checkRules() { return fa.call("tilemap.check_rules", { id: N.idOf(this.$h) }); }
    // The logic layer (Tilemap.logic): 0..65535, 0 = empty or no layer.
    logicAt(col, row) {
      if (typeof col !== "number" || typeof row !== "number") throw new Error(`tilemap.logicAt(col, row) expects two cell numbers, got ${inspect(col)}, ${inspect(row)}`);
      return N.tileLogicAt(this.$h, col, row);
    }
    setLogic(col, row, value) {
      if (typeof col !== "number" || typeof row !== "number" || typeof value !== "number")
        throw new Error(`tilemap.setLogic(col, row, value) expects three numbers (cell column, cell row, value 0..65535), got ${inspect(col)}, ${inspect(row)}, ${inspect(value)}`);
      N.tileLogicSet(this.$h, col, row, value);
    }
    // The name of the terrain the tile at (col, row) belongs to, or null.
    terrainAt(col, row) {
      if (typeof col !== "number" || typeof row !== "number") throw new Error(`tilemap.terrainAt(col, row) expects two cell numbers, got ${inspect(col)}, ${inspect(row)}`);
      return N.tileTerrainAt(this.$h, col, row);
    }
  }
  const tileLayerOption = (o) => (o && o.layer !== undefined ? { layer: o.layer } : {});
  const terrainName = (t, fn) => {
    if (typeof t !== "string" || !t) throw new Error(`tilemap.${fn}(terrain, cells) expects the name of a terrain of Tilemap.terrains first, got ${inspect(t)}`);
    return t;
  };
  const terrainCells = (cells, fn) => {
    if (!Array.isArray(cells)) throw new Error(`tilemap.${fn}(terrain, cells) expects a list of cells, [[col, row], ...] or [{col, row}, ...], got ${inspect(cells)}`);
    return cells.map((c, i) => {
      if (Array.isArray(c) && c.length === 2 && typeof c[0] === "number" && typeof c[1] === "number") return [c[0], c[1]];
      if (c && typeof c.col === "number" && typeof c.row === "number") return [c.col, c.row];
      throw new Error(`tilemap.${fn}: cells[${i}] is ${inspect(c)}, not a [col, row] pair or a {col, row} object`);
    });
  };

  // ========================================================================================================== video
  // entity.video: a Video component (an .mpg on a UI rectangle). The component holds the state and the engine advances it with
  // the game clock; everything here is a thin wrapper over its fields.
  class VideoApi {
    constructor(h) { this.$h = h; }
    get component() { return viewOf(this.$h, typeOf("Video")); }
    play() { this.component.playing = true; }
    pause() { this.component.playing = false; }
    stop() { const c = this.component; c.playing = false; c.time = 0; }
    seek(seconds) {
      if (typeof seconds !== "number" || !Number.isFinite(seconds)) throw new Error(`video.seek(seconds) expects a number of seconds, got ${seconds}`);
      this.component.time = Math.max(0, seconds);
    }
    on(name, fn) {
      if (name !== "ended")
        throw new Error(`video.on: unknown event '${name}'${closest(name, ["ended"]) ? `; did you mean 'ended'?` : ""}; the only event is "ended" (a video that does not loop reached its end)`);
      return addEntityListener("video.ended", fn, this.$h);
    }
    get time() { return this.component.time; }
    get duration() { return this.component.duration; }
    get playing() { return this.component.playing; }
    get ended() { return this.component.ended; }
    get loop() { return this.component.loop; }
    set loop(v) { this.component.loop = v; }
    get volume() { return this.component.volume; }
    set volume(v) { this.component.volume = v; }
  }

  // entity.music: a MusicPlayer component (a song played as layers, sections, stingers and beat events). The mixer does the playing;
  // everything here asks it, and a change that waits for a beat or a bar is queued there and lands on that exact audio frame.
  const MUSIC_QUANTIZE = ["none", "beat", "bar", "section"];
  const MUSIC_EVENTS = ["ready", "beat", "bar", "section", "loop", "ended", "stinger", "crossfade"];
  function musicOptions(call, options, allowed) {
    if (options === undefined || options === null) return {};
    if (typeof options !== "object" || Array.isArray(options))
      throw new Error(`music.${call}(options) expects an object like {${allowed[0]}: ...}, got ${Array.isArray(options) ? "an array" : typeof options}`);
    for (const k of Object.keys(options)) {
      if (!allowed.includes(k)) {
        const c = closest(k, allowed);
        throw new Error(`music.${call}: unknown option '${k}'${c ? `; did you mean '${c}'?` : ""}; the options are ${allowed.join(", ")}`);
      }
      if (options[k] === undefined) continue;
      if (k === "quantize") {
        if (!MUSIC_QUANTIZE.includes(options[k]))
          throw new Error(`music.${call}: quantize must be ${MUSIC_QUANTIZE.map((x) => `"${x}"`).join(", ")}, got ${JSON.stringify(options[k])}${closest(String(options[k]), MUSIC_QUANTIZE) ? `; did you mean '${closest(String(options[k]), MUSIC_QUANTIZE)}'?` : ""}`);
      } else if (["song", "section", "clip", "bus"].includes(k)) {
        if (typeof options[k] !== "string") throw new Error(`music.${call}: ${k} must be a string, got ${typeof options[k]}`);
      } else if (typeof options[k] !== "number" || !Number.isFinite(options[k])) {
        throw new Error(`music.${call}: ${k} must be a number, got ${typeof options[k]}`);
      }
    }
    return options;
  }
  class MusicApi {
    constructor(h) { this.$h = h; }
    get component() { return viewOf(this.$h, typeOf("MusicPlayer")); }
    play(options) {
      const o = typeof options === "string" ? { song: options } : musicOptions("play", options, ["song", "section", "intensity"]);
      N.musicCall(this.$h, "play", o);
    }
    stop(options) { N.musicCall(this.$h, "stop", musicOptions("stop", options, ["quantize", "fade"])); }
    setIntensity(intensity, options) {
      if (typeof intensity !== "number" || !Number.isFinite(intensity))
        throw new Error(`music.setIntensity(intensity) expects a number from 0 (calm) to 1 (full), got ${typeof intensity === "number" ? intensity : typeof intensity}`);
      return N.musicCall(this.$h, "setIntensity", Object.assign({}, musicOptions("setIntensity", options, ["quantize"]), { intensity }));
    }
    goToSection(section, options) {
      if (typeof section !== "string" || !section)
        throw new Error(`music.goToSection(section) expects the name of a section of the song, e.g. "battle"; music.sections lists them`);
      return N.musicCall(this.$h, "goToSection", Object.assign({}, musicOptions("goToSection", options, ["quantize", "fade"]), { section }));
    }
    playStinger(options) {
      const o = typeof options === "string" ? { clip: options } : musicOptions("playStinger", options, ["clip", "section", "quantize", "volume", "tail", "bus", "duck", "duckAttack", "duckHold", "duckRelease"]);
      N.musicCall(this.$h, "playStinger", o);
    }
    crossfadeTo(song, options) {
      if (typeof song !== "string" || !song)
        throw new Error(`music.crossfadeTo(song) expects the path of a song, e.g. "music/battle.song.json"`);
      return N.musicCall(this.$h, "crossfadeTo", Object.assign({}, musicOptions("crossfadeTo", options, ["section", "quantize", "bars"]), { song }));
    }
    on(name, fn) {
      if (!MUSIC_EVENTS.includes(name)) {
        const c = closest(name, MUSIC_EVENTS);
        throw new Error(`music.on: unknown event '${name}'${c ? `; did you mean '${c}'?` : ""}; the events are ${MUSIC_EVENTS.join(", ")}`);
      }
      return addEntityListener("music." + name, fn, this.$h);
    }
    get status() { return N.musicCall(this.$h, "status"); }
    get ready() { return this.status.ready; }
    get playing() { return this.status.playing; }
    get song() { return this.status.song; }
    get section() { return this.status.section; }
    get bar() { return this.status.bar; }
    get beat() { return this.status.beat; }
    get tempo() { return this.status.tempo; }
    get intensity() { return this.component.intensity; }
    get requestedIntensity() { return this.component.intensity; }
    get appliedIntensity() { return this.status.appliedIntensity; }
    get pendingSong() { return this.status.pendingSong; }
    get pendingSection() { return this.status.pendingSection; }
    get pendingAt() { return this.status.pendingAt; }
    get sections() { return N.musicCall(this.$h, "status").sections; }
  }

  // ========================================================================================================= tween
  // tween(target, props, options): moves numbers, vectors and colors of any object (a component view, a vector, a plain
  // object) to new values over time, driven by the game clock (the fixed step and time.scale, never the wall clock).
  const bounceOut = (t) => {
    const n1 = 7.5625, d1 = 2.75;
    if (t < 1 / d1) return n1 * t * t;
    if (t < 2 / d1) return n1 * (t -= 1.5 / d1) * t + 0.75;
    if (t < 2.5 / d1) return n1 * (t -= 2.25 / d1) * t + 0.9375;
    return n1 * (t -= 2.625 / d1) * t + 0.984375;
  };
  const EASE_IN = {
    quad: (t) => t * t, cubic: (t) => t * t * t, quart: (t) => t * t * t * t, quint: (t) => t * t * t * t * t,
    sine: (t) => 1 - Math.cos(t * Math.PI / 2),
    expo: (t) => (t === 0 ? 0 : Math.pow(2, 10 * t - 10)),
    circ: (t) => 1 - Math.sqrt(1 - t * t),
    back: (t) => { const c1 = 1.70158; return (c1 + 1) * t * t * t - c1 * t * t; },
    elastic: (t) => (t === 0 ? 0 : t === 1 ? 1 : -Math.pow(2, 10 * t - 10) * Math.sin((t * 10 - 10.75) * (2 * Math.PI / 3))),
    bounce: (t) => 1 - bounceOut(1 - t),
  };
  const ease = { linear: (t) => t };
  for (const [name, f] of Object.entries(EASE_IN)) {
    ease[name + "In"] = f;
    ease[name + "Out"] = (t) => 1 - f(1 - t);
    ease[name + "InOut"] = (t) => (t < 0.5 ? f(2 * t) / 2 : 1 - f(2 - 2 * t) / 2);
  }
  const CHANNELS = ["x", "y", "z", "w", "r", "g", "b", "a"];

  // list: the running tweens, in the order they were added. allPaused / timeScale: tween.pauseAll() and tween.timeScale. A tween
  // that is DROPPED (its target or its owning Behaviour ended, or the scene was reloaded) leaves `finished` pending forever, so
  // the code that awaits it never resumes; the promise and everything it holds become garbage as soon as nothing else refers to
  // them.
  const tweens = {
    list: new Set(), allPaused: false, timeScale: 1,
    owned: new Map(),  // owner handle -> Set of its tweens (this.tween and its next()), running or still waiting
    remove(t) { this.list.delete(t); indexDelete(this.owned, t.owner, t); },
    dropOwner(owner) { for (const t of [...(this.owned.get(owner) ?? [])]) t.$drop(); },
    // The world's origin when the tweens last looked: a rebase (an automatic one, `world.rebase`, a script's command) moves it, and
    // tickTweens shifts the running tweens by the difference BEFORE any of them writes, so none ever writes the old position.
    origin: [0, 0, 0],
    syncOrigin() {
      const o = N.worldOrigin(), last = this.origin;
      if (o[0] === last[0] && o[1] === last[1] && o[2] === last[2]) return;
      this.origin = o;
      this.shiftOrigin([o[0] - last[0], o[1] - last[1], o[2] - last[2]]);
    },
    // The world's origin moved by `offset` (floating origin): a running tween of a root entity's position holds its start and end
    // as world numbers, so both move with the world and the entity keeps its way. Tweens of a child, of a UI element or of
    // a value that is not a Transform.position are left alone.
    shiftOrigin(offset) {
      const posField = TRANSFORM.fields.findIndex((f) => f.name === "position");
      const isPos = (v) => v !== null && typeof v === "object" && v.$t === TRANSFORM.id && v.$f === posField && N.followsOrigin(v.$h);
      for (const t of this.list) {
        if (!t.started || typeof t.target === "number") continue;
        const whole = isPos(t.target);
        for (const p of t.parts) {
          if (p.num) {
            const i = whole ? "xyz".indexOf(p.k) : -1;
            if (i >= 0) { p.a -= offset[i]; p.b -= offset[i]; }
          } else if (isPos(p.cur)) {
            p.keys.forEach((c, i) => { const j = "xyz".indexOf(c); if (j >= 0) { p.a[i] -= offset[j]; p.b[i] -= offset[j]; } });
          }
        }
      }
    },
    dropAll() { for (const t of [...this.list]) t.$drop(); this.list.clear(); this.owned.clear(); },
    reset() { this.dropAll(); this.allPaused = false; this.timeScale = 1; this.origin = N.worldOrigin(); },
  };

  class Tween {
    constructor(target, props, o) {
      this.target = target; this.props = props; this.o = o;
      this.elapsed = 0; this.started = false; this.paused = false; this.done = false; this.cancelled = false;
      this.dropped = false; this.owner = null;
      this.behaviour = running.of;  // whose code its callbacks are
      this.parts = []; this.nexts = [];
      this.finished = new Promise((res) => { this.$resolve = res; });
    }
    get active() { return !this.done && !this.cancelled; }
    get progress() { const d = this.o.duration * (this.o.repeat + 1); return d > 0 ? Math.min(1, Math.max(0, (this.elapsed - this.o.delay) / d)) : (this.done ? 1 : 0); }
    pause() { this.paused = true; return this; }
    resume() { this.paused = false; return this; }
    // Ends the tween without settling `finished` (see tweens above): used when the target, the owner or the scene is gone.
    $drop() {
      if (this.done || this.cancelled) return this;
      this.cancelled = true; this.dropped = true;
      tweens.remove(this);
      for (const n of this.nexts) n.$drop();
      return this;
    }
    // Jumps to `seconds` after the tween was created (the delay counts) and applies the values there, paused or not.
    seek(seconds) {
      if (!(seconds >= 0)) throw new Error(`tween.seek(seconds) expects a number of seconds >= 0 but got ${inspect(seconds)}`);
      if (this.done || this.cancelled) throw new Error("tween.seek: this tween is already " + (this.done ? "complete" : "cancelled") + "; seek only works on a tween that is still active. Start the tween again to replay it.");
      this.elapsed = seconds;
      this.$tick(0, true);
      return this;
    }
    cancel() {
      if (this.done || this.cancelled) return this;
      this.cancelled = true;
      tweens.remove(this);
      this.$resolve(false);
      for (const n of this.nexts) n.cancel();
      return this;
    }
    onComplete(fn) { fn = bindUntrusted(fn); this.o.onComplete = ((prev) => () => { if (prev) prev(this); fn(this); })(this.o.onComplete); return this; }
    next(target, props, options) {
      const t = makeTween(target, props, options);
      if (this.cancelled) { t.cancelled = true; if (this.dropped) t.dropped = true; else t.$resolve(false); return t; }
      if (this.owner !== null) {
        // Chained after an `await` of a behaviour that has ended since: dropped, like this.tween() then.
        if (isEnded(this.behaviour)) { t.cancelled = t.dropped = true; return t; }
        t.owner = this.owner; t.behaviour = this.behaviour;
        indexAdd(tweens.owned, t.owner, t);
      }
      if (this.done) tweens.list.add(t); else this.nexts.push(t);
      return t;
    }
    $begin() {
      this.started = true;
      if (typeof this.target === "number") {
        this.from = this.o.from !== undefined ? this.o.from : this.target;
      } else {
        const t = this.target;
        for (const k of Object.keys(this.props)) {
          const end = this.props[k], cur = t[k];
          if (typeof end === "number" && typeof cur === "number") { this.parts.push({ k, num: true, a: this.o.from && k in this.o.from ? this.o.from[k] : cur, b: end }); continue; }
          if (cur === undefined || cur === null || typeof cur !== "object")
            throw new Error(`tween: the target has no numeric property '${k}'${isObj(t) && closest(k, Object.keys(t)) ? `; did you mean '${closest(k, Object.keys(t))}'?` : ""}. Vectors and colors can be tweened too: tween(sprite, { color: "#ff0000" }).`);
          const keys = CHANNELS.filter((c) => typeof cur[c] === "number");
          const e = typeof end === "string" ? parseColor(end) : end;
          const from = isObj(this.o.from) ? this.o.from[k] : undefined;
          const fv = from === undefined ? null : (typeof from === "string" ? parseColor(from) : from);
          const a = [], b = [];
          keys.forEach((c, i) => {
            const pick = (v, d) => (v === null || v === undefined ? d : Array.isArray(v) ? (v[i] ?? d) : (typeof v[c] === "number" ? v[c] : d));
            a.push(pick(fv, cur[c])); b.push(pick(e, cur[c]));
          });
          this.parts.push({ k, num: false, cur, keys, a, b });
        }
      }
      if (this.o.onStart) this.o.onStart(this);
    }
    $apply(f) {
      if (typeof this.target === "number") {
        const v = this.from + (this.props - this.from) * f;
        if (this.o.onUpdate) this.o.onUpdate(v, this);
        return;
      }
      for (const p of this.parts) {
        if (p.num) this.target[p.k] = p.a + (p.b - p.a) * f;
        else p.keys.forEach((c, i) => { p.cur[c] = p.a[i] + (p.b[i] - p.a[i]) * f; });
      }
      if (this.o.onUpdate) this.o.onUpdate(f, this);
    }
    $tick(dt, force) {
      const previous = running.of;
      running.of = liveBehaviour(this.behaviour) ?? previous;
      try { this.$advance(dt, force); } finally { running.of = previous; }
    }
    $advance(dt, force) {
      if (this.paused && !force) return;
      this.elapsed += dt;
      const o = this.o;
      const local = this.elapsed - o.delay;
      if (local < 0) return;
      if (!this.started) this.$begin();
      const total = o.duration * (o.repeat + 1);
      let p, cycle = 0, end = false;
      if (o.duration <= 0 || local >= total) { end = true; cycle = Number.isFinite(o.repeat) ? o.repeat : 0; p = 1; }
      else { cycle = Math.floor(local / o.duration); p = (local - cycle * o.duration) / o.duration; }
      if (o.yoyo && cycle % 2 === 1) p = 1 - p;
      this.$apply(p <= 0 ? 0 : p >= 1 ? 1 : o.ease(p));
      if (end) {
        this.done = true;
        tweens.remove(this);
        if (o.onComplete) o.onComplete(this);
        this.$resolve(true);
        for (const n of this.nexts) if (n.active) tweens.list.add(n);
      }
    }
  }

  function makeTween(target, props, options) {
    const o = Object.assign({ duration: 1, delay: 0, ease: "linear", repeat: 0, yoyo: false }, options || {});
    for (const k of ["onStart", "onUpdate", "onComplete", "ease"]) o[k] = bindUntrusted(o[k]);
    if (typeof target === "number") {
      if (typeof props !== "number") throw new Error("tween(from, to, { onUpdate }): both values must be numbers, e.g. tween(0, 100, { duration: 2, onUpdate: (v) => label.text = String(v) })");
      if (typeof o.onUpdate !== "function") throw new Error("tween(from, to, options) needs options.onUpdate(value) to receive the value");
    } else if (!isObj(target) || !isObj(props)) {
      throw new Error(`tween(target, props, options) expects an object to move and an object of end values, e.g. tween(entity.position, { y: 5 }, { duration: 1 }), but got ${inspect(target)}`);
    }
    if (typeof o.ease === "string") {
      if (!Object.hasOwn(ease, o.ease)) throw new Error(`tween: unknown ease '${o.ease}'${closest(o.ease, Object.keys(ease)) ? `; did you mean '${closest(o.ease, Object.keys(ease))}'?` : ""} Names: ${Object.keys(ease).join(", ")}`);
      o.ease = ease[o.ease];
    } else if (typeof o.ease !== "function") throw new Error("tween: options.ease is a name like \"quadOut\" or a function (t) => t");
    for (const k of ["duration", "delay"]) if (!(o[k] >= 0)) throw new Error(`tween: options.${k} must be a number of seconds >= 0 but is ${inspect(o[k])}`);
    if (!(o.repeat >= 0)) throw new Error("tween: options.repeat is the number of EXTRA plays (0 = once, Infinity = forever)");
    return new Tween(target, props, o);
  }

  function tween(target, props, options) {
    const t = makeTween(target, props, options);
    tweens.list.add(t);
    return t;
  }
  function tickTweens(dt) {
    if (tweens.list.size === 0) return;
    tweens.syncOrigin();
    if (tweens.allPaused) return;
    dt *= tweens.timeScale;
    if (!(dt > 0)) return;
    for (const t of [...tweens.list]) {
      if (!t.active) continue;
      N.guardBegin("tween", 2.0);
      try { t.$tick(dt); } catch (e) {
        if (/destroyed/.test(String(e && e.message))) t.$drop();  // a destroyed target ends its tween; whoever awaits it is not resumed
        else { t.cancel(); N.reportError(e, "", "tween update"); }
      }
      N.guardEnd();
    }
  }
  Object.defineProperties(tween, {
    pauseAll: { value() { tweens.allPaused = true; } },
    resumeAll: { value() { tweens.allPaused = false; } },
    paused: { get() { return tweens.allPaused; } },
    timeScale: {
      get() { return tweens.timeScale; },
      set(v) {
        if (typeof v !== "number" || !(v >= 0) || !Number.isFinite(v)) throw new Error(`tween.timeScale must be a number >= 0 (1 = normal speed, 0 freezes every tween) but is ${inspect(v)}`);
        tweens.timeScale = v;
      },
    },
  });
  function cancelTweens(target) {
    for (const t of [...tweens.list]) if (target === undefined || t.target === target) t.cancel();
  }

  // ======================================================================================================== untrusted callbacks
  // A callback that the code of an untrusted project's tool registers (a timer, a world.on listener, an input.onBack handler, a
  // WebSocket handler, a tween callback) is called later, by the game's frames, outside that tool. It remembers where it came from:
  // the engine calls it counted as untrusted code, with {read, state} as the most a command can do (ScriptSystem::Impl::callUntrusted).
  // Every place that keeps a function for later goes through it: timers, listeners (world/game/ui/platform/i18n/animation/video/music
  // .on), input.onBack, WebSocket handlers, tween callbacks, audio.play onEnded, ui drop targets and tooltips, game.autoplay and the
  // functions of a behaviour tree. Not wrapped: promise continuations a tool leaves pending (the job queue is the engine's, a
  // continuation cannot be tagged) and behaviours (an entity's Script component names a project script, which is game code the engine
  // builds at the next sync).
  function bindUntrusted(fn) {
    if (typeof fn !== "function" || !N.untrustedNow()) return fn;
    const bound = function (...args) { return N.callUntrusted(fn, this, ...args); };
    bound.$orig = fn;
    return bound;
  }

  // ======================================================================================================== timers
  const timers = {
    list: [], nextId: 1, now: 0,
    owned: new Map(),  // owner handle -> Set of its timers: dropping an owner never scans the others
    add(behaviour, seconds, fn, repeat, call) {
      if (typeof fn !== "function") throw new Error("after/every expect a function as second argument");
      if (!(seconds >= 0)) throw new Error("after/every expect a duration in seconds >= 0");
      if (refuseEnded(behaviour, call)) return { cancel() {}, get active() { return false; } };
      const owner = behaviour.entity.$h;
      const t = { id: this.nextId++, owner, behaviour, due: this.now + seconds, interval: seconds, repeat, fn: bindUntrusted(fn), cancelled: false };
      this.list.push(t);
      indexAdd(this.owned, owner, t);
      return { cancel() { t.cancelled = true; }, get active() { return !t.cancelled; } };
    },
    tick(dt) {
      this.now += dt;
      if (this.list.length === 0) return;
      const due = this.list.filter((t) => !t.cancelled && t.due <= this.now).sort((a, b) => a.due - b.due || a.id - b.id);
      for (const t of due) {
        if (t.cancelled) continue;
        let guard = 0;
        do {
          if (t.repeat) t.due += Math.max(t.interval, 1e-4); else t.cancelled = true;
          const previous = running.of;
          running.of = liveBehaviour(t.behaviour);
          N.guardBegin("timer callback", 2.0);
          try { t.fn(); } catch (e) { N.reportError(e, N.idOf(t.owner), "timer"); }
          N.guardEnd();
          running.of = previous;
        } while (t.repeat && !t.cancelled && t.due <= this.now && ++guard < 100);
      }
      this.list = this.list.filter((t) => {
        if (t.cancelled) indexDelete(this.owned, t.owner, t);
        return !t.cancelled;
      });
    },
    dropOwner(owner) {
      for (const t of this.owned.get(owner) ?? []) t.cancelled = true;
      this.owned.delete(owner);
    },
    reset() { this.list = []; this.owned.clear(); },
  };

  // ======================================================================================================== events
  const backHandlers = [];  // input.onBack
  // Called by the engine when Back was pressed (ScriptSystem::dispatch_back): true when a handler consumed it.
  function deliverBack() {
    for (const handler of backHandlers.slice().reverse()) {
      if (!backHandlers.includes(handler)) continue;  // removed by a handler that ran before
      let result;
      const previous = running.of;
      running.of = liveBehaviour(handler.behaviour);
      N.guardBegin("input.onBack handler", 2.0);
      try { result = handler.fn(); } catch (e) { N.reportError(e, "", "input.onBack"); result = true; }  // reported; not a reason to quit
      N.guardEnd();
      running.of = previous;
      if (result !== false) return true;
    }
    return false;
  }
  const listeners = new Map();  // event name -> Set of listeners, in the order they were added
  // Two ways a listener ends before the scene does: its owner (the entity of the behaviour that registered it: this.on, and the
  // entity listeners above) or its target (the entity whose events it hears).
  const ownedListeners = new Map();  // owner handle -> Set of its listeners
  const targetedListeners = new Map();  // target handle -> Set of its listeners
  function emitToListeners(name, data, source) {
    const set = listeners.get(name);
    if (!set) return;
    for (const l of [...set]) {
      // entity.destroy() takes effect at the end of the frame: its listeners stop at once all the same.
      if (l.dead || (l.owner !== null && N.pendingDestroy(l.owner)) || (l.target !== null && N.pendingDestroy(l.target))) continue;
      const previous = running.of;
      running.of = liveBehaviour(l.behaviour);
      N.guardBegin(`world.on('${name}') listener`, 2.0);
      try { l.fn(data, source); } catch (e) { N.reportError(e, l.owner ? N.idOf(l.owner) : "", `world.on('${name}')`); }
      N.guardEnd();
      running.of = previous;
    }
  }
  function addListener(name, fn, owner, target = null, behaviour = running.of) {
    if (typeof name !== "string" || typeof fn !== "function") throw new Error("world.on(name, fn) expects an event name and a function");
    let set = listeners.get(name);
    if (!set) { set = new Set(); listeners.set(name, set); }
    const l = { name, fn: bindUntrusted(fn), owner: owner ?? null, target, behaviour, dead: false };
    set.add(l);
    indexAdd(ownedListeners, l.owner, l);
    indexAdd(targetedListeners, l.target, l);
    return () => removeListener(l);
  }
  function removeListener(l) {
    l.dead = true;
    listeners.get(l.name)?.delete(l);
    indexDelete(ownedListeners, l.owner, l);
    indexDelete(targetedListeners, l.target, l);
  }
  // What a behaviour owns and the engine drops with it (entity destroyed, Script removed or changed, hot reload).
  function dropOwner(owner, behaviour) {
    timers.dropOwner(owner);
    tweens.dropOwner(owner);
    for (const l of [...(ownedListeners.get(owner) ?? [])]) removeListener(l);
    if (behaviour) endedBehaviours.add(behaviour);
  }
  // What hears the events of a destroyed entity, whoever registered it.
  function dropTarget(h) { for (const l of [...(targetedListeners.get(h) ?? [])]) removeListener(l); }

  // ===================================================================================================== Behaviour
  let binding = null;
  class Behaviour {
    constructor() {
      if (!binding) throw new Error("Behaviour instances are created by the engine from a Script component; do not call `new` on them");
      Object.defineProperty(this, "entity", { value: binding, writable: false, enumerable: false, configurable: true });
      this.enabled = true;
      this.runWhilePaused = false;  // true: onUpdate/onLateUpdate keep running (with the real dt) while time.scale is 0
      born.set(this, { scene: sceneNumber, path: null });
      running.of = this;  // for the field initializers, which run next; whoever constructs puts it back
    }
    get world() { return world; }
    // Multiplayer (docs/MULTIPLAYER.md): whether this machine owns the entity (always true with no session), and a call
    // about it, to the server unless `to` says otherwise.
    get isMine() { return N.netOwns(this.entity.$h); }
    call(name, args, options) {
      if (refuseEnded(this, "call")) return;
      netCall("this.call", name, args, netOptions(options, ["to", "reliable"], "this.call"), this.entity.$h);
    }
    after(seconds, fn) { return timers.add(this, seconds, fn, false, "after"); }
    every(seconds, fn) { return timers.add(this, seconds, fn, true, "every"); }
    on(name, fn) { return refuseEnded(this, "on") ? () => {} : addListener(name, fn, this.entity.$h, null, this); }
    // Like tween(), but owned by this behaviour: when the behaviour ends the tween is dropped and `await this.tween(...).finished`
    // never resumes, so the code after it needs no alive check.
    tween(target, props, options) {
      const t = makeTween(target, props, options);
      if (refuseEnded(this, "tween")) { t.cancelled = t.dropped = true; return t; }
      t.owner = this.entity.$h; t.behaviour = this;
      indexAdd(tweens.owned, t.owner, t);
      tweens.list.add(t);
      return t;
    }
    // Resolves after `seconds` of scaled game time; never resolves if this behaviour ends first (or the scene unloads).
    wait(seconds) {
      if (!(seconds >= 0)) throw new Error(`this.wait(seconds) expects a number of seconds >= 0 but got ${inspect(seconds)}`);
      return new Promise((res) => { timers.add(this, seconds, () => res(), false, "wait"); });
    }
  }

  function isBehaviourClass(c) { return typeof c === "function" && c.prototype instanceof Behaviour; }

  // The lifecycle methods the engine calls by name (script_behaviours.cpp, script_system.cpp).
  const HOOKS = ["onStart", "onEnable", "onDisable", "onUpdate", "onFixedUpdate", "onLateUpdate", "onDestroy",
    "onCollisionEnter", "onCollisionExit", "onTriggerEnter", "onTriggerExit", "onEvent", "onSpawnRemote", "onOwnerChanged",
    "onReplicated", "onHover", "onGrab", "onRelease", "onSocket", "onUnsocket", "onValue", "onPress", "onTeleport"];
  const HOOK_ARGS = { onStart: 0, onEnable: 0, onDisable: 0, onUpdate: 1, onFixedUpdate: 1, onLateUpdate: 1, onDestroy: 0,
    onCollisionEnter: 2, onCollisionExit: 1, onTriggerEnter: 1, onTriggerExit: 1, onEvent: 3, onSpawnRemote: 0, onOwnerChanged: 1,
    onReplicated: 1, onHover: 2, onGrab: 1, onRelease: 1, onSocket: 1, onUnsocket: 1, onValue: 2, onPress: 2, onTeleport: 2 };
  // The hooks of the XR interaction kit: without their `on` they are everyday method names (press(), value(), grab()).
  const XR_HOOKS = ["onHover", "onGrab", "onRelease", "onSocket", "onUnsocket", "onValue", "onPress", "onTeleport"];
  // Methods that were meant to be hooks but are never called: a hook without its `on` (update, fixedUpdate, Start) or a
  // near-miss of a name that starts with `on` (onupdate, onStrat). Helpers (loadLevel, clickCell) are not near a hook,
  // and the XR hooks are only looked for among names that start with `on`.
  // `factoria validate`: the same, plus the fields that shadow a Behaviour member (needs a throw-away instance).
  function checkHooks(Cls) {
    if (!isBehaviourClass(Cls)) return [];
    const out = [];
    const dummy = new Entity(-2);
    binding = dummy;
    const previous = running.of;
    try { out.push(...checkShadowed(Cls, new Cls())); } catch (e) { /* checkProps reports a constructor that throws */ }
    finally { binding = null; running.of = previous; dropOwner(-2); }
    return out.concat(hookTypos(Cls));
  }
  function hookTypos(Cls) {
    const out = [];
    for (const m of Object.getOwnPropertyNames(Cls.prototype)) {
      const fn = Object.getOwnPropertyDescriptor(Cls.prototype, m).value;
      if (HOOKS.includes(m) || typeof fn !== "function") continue;
      const bare = HOOKS.find((h) => !XR_HOOKS.includes(h) && h.toLowerCase() === "on" + m.toLowerCase());
      const hook = bare || (/^on/i.test(m) ? closest(m, HOOKS) : "");
      // A hook-without-`on` is only a lookalike when it takes no more arguments than the hook: start(seconds) is a method of
      // the game (onStart takes none), update(dt) is a misspelt onUpdate(dt).
      if (!hook || (bare && fn.length > HOOK_ARGS[bare])) continue;
      out.push(`class ${Cls.name}: method '${m}()' is not a lifecycle hook, so the engine never calls it ` +
        `(did you mean '${hook}()'?). Rename it to ${hook}, or give a helper a name that is not close to a hook.`);
    }
    return out;
  }
  const checkedHookClasses = new WeakSet();

  // Fields of `inst` that replace a method or getter of Behaviour (on, after, every, world): the class field is an own
  // property, so it wins over the prototype and the base member silently stops working.
  const BEHAVIOUR_MEMBERS = Object.getOwnPropertyNames(Behaviour.prototype).filter((m) => m !== "constructor");
  function checkShadowed(Cls, inst) {
    const out = [];
    for (const k of Object.keys(inst)) {
      if (!BEHAVIOUR_MEMBERS.includes(k)) continue;
      out.push(`class ${Cls.name}: the field '${k}' shadows Behaviour.${k}, so this.${k} is the field and not the Behaviour member. ` +
        `Rename the field (for example '${k}Flag').`);
    }
    return out;
  }

  const checkedShadowClasses = new WeakSet();
  const warnedProps = new Set();
  function unknownProps(inst, props) {
    const out = [];
    const own = Object.keys(inst);
    for (const k of Object.keys(props || {})) {
      if (Object.prototype.hasOwnProperty.call(inst, k)) continue;
      const sug = closest(k, own);
      out.push({ key: k, text: `Script.props '${k}' is not a field of ${inst.constructor.name}` + (sug ? ` (did you mean '${sug}'?)` : "") +
        `. Declare it as a class field: ${k} = <default>;` });
    }
    return out;
  }
  function instantiate(Cls, h, props, entityId, path) {
    if (!checkedHookClasses.has(Cls)) {  // once per class (a hot reload is a new class)
      checkedHookClasses.add(Cls);
      for (const t of hookTypos(Cls)) N.log(3, `${path}: ${t}`);
    }
    binding = entityOf(h);
    let inst;
    const previous = running.of;
    try { inst = new Cls(); } finally { binding = null; running.of = previous; }
    born.get(inst).path = path;
    netClassCheck(Cls, inst);
    if (!checkedShadowClasses.has(Cls)) {  // once per class, from the first instance
      checkedShadowClasses.add(Cls);
      for (const t of checkShadowed(Cls, inst)) N.log(3, `${path}: ${t}`);
    }
    const bad = unknownProps(inst, props);
    if (bad.length) {
      const key = `${path}|${bad.map((b) => b.key).join(",")}`;
      if (!warnedProps.has(key)) {
        warnedProps.add(key);
        N.log(3, `entity '${entityId}' (${path}): ` + bad.map((b) => b.text).join(" "));
      }
    }
    for (const k of Object.keys(props || {})) assignField(inst, k, props[k]);
    return inst;
  }
  // One Script field: a field that holds a vector or a colour keeps its type.
  function assignField(inst, k, v) {
    if (Object.prototype.hasOwnProperty.call(inst, k)) {
      const cur = inst[k];
      if (cur instanceof Vec2 && (Array.isArray(v) || isObj(v))) v = vec2(v);
      else if (cur instanceof Vec3 && (Array.isArray(v) || isObj(v))) v = vec3(v);
      else if (cur instanceof Color && (Array.isArray(v) || isObj(v) || typeof v === "string")) v = color(v);
    }
    inst[k] = v;
  }
  // Side-effect free check used by `factoria validate`: constructs a throw-away instance.
  function checkProps(Cls, props, path) {
    if (!isBehaviourClass(Cls)) return [`${path}: the default export must extend Behaviour`];
    const dummy = new Entity(-2);
    binding = dummy;
    let inst;
    const previous = running.of;
    try { inst = new Cls(); } catch (e) { return [`${path}: the constructor threw while checking props: ${e && e.message}`]; }
    finally { binding = null; running.of = previous; dropOwner(-2); }
    const out = unknownProps(inst, props).map((b) => `${path}: ${b.text}`);
    try { netClassCheck(Cls, inst); } catch (e) { out.push(`${path}: ${e.message}`); }
    return out;
  }

  function makeInfo(is2d, px, py, pz, nx, ny, nz, impulse) {
    return is2d ? { point: new Vec2(px, py), normal: new Vec2(nx, ny), impulse }
                : { point: new Vec3(px, py, pz), normal: new Vec3(nx, ny, nz), impulse };
  }

  // ========================================================================================================= modules
  const world = {
    find(idOrName) { return entityOf(N.find(String(idOrName))); },
    findAll(name) { return N.findAll(name).map(entityOf); },
    findByTag(tag) { return N.findByTag(tag).map(entityOf); },
    entities() { return N.entities().map(entityOf); },
    spawn(entityJson, opts = {}) {
      const parent = opts && opts.parent ? entityHandle(opts.parent, "world.spawn parent") : null;
      const j = applySpawnOptions(entityPlain(entityJson), opts || {}, "world.spawn");
      return entityOf(N.spawn(j, parent, opts && opts.index));
    },
    spawnPrefab(path, opts = {}) {
      const ov = applySpawnOptions(opts.overrides ? entityPlain(opts.overrides) : {}, opts, "world.spawnPrefab");
      if (opts.childOverrides !== undefined) ov.overrides = plain(opts.childOverrides);
      const parent = opts.parent ? entityHandle(opts.parent, "world.spawnPrefab parent") : null;
      return entityOf(N.spawnPrefab(path, parent, ov, opts.index));
    },
    emit(name, data, source) { N.emit(name, data === undefined ? null : plain(data), source instanceof Entity ? source.$h : null); },
    on(name, fn) { return addListener(name, fn, null); },
    get settings() { return viewOf(-1, SETTINGS); },
    get time() { return N.timeInfo()[2]; },
    get frame() { return N.timeInfo()[3]; },
  };

  const KEY_DOC = null;
  const players = [];  // input.player(i) objects, made on first use
  const input = {
    down: (a) => N.inAction(0, a), pressed: (a) => N.inAction(1, a), released: (a) => N.inAction(2, a),
    // consume(action): this frame's press of the action is handled; later readers (input.pressed of the same action or of any
    // action that shares one of its bindings) read false until the next frame. The UI consumes ui_submit when it clicks a
    // focused Button or Toggle, and ui_cancel when a ui.on("cancel") handler returns true or a drag takes it.
    consume: (a) => N.inConsume(a),
    // value(action): 0..1, analog for gamepad sticks and triggers (the action is "down" from 0.5). axis() and vector() are analog too.
    value: (a) => N.inValue(a),
    axis: (neg, pos) => N.inAxis(neg, pos),
    vector(l, r, d, u) { const v = N.inVector(l, r, d, u); return new Vec2(v[0], v[1]); },
    // gamepad(index = 0): one pad (0..3) for local multiplayer. axis() has the deadzone applied (what the bindings see),
    // rawAxis() is as the device reported it. Names: see GamepadButton / GamepadAxis in the typings.
    gamepad(index = 0) {
      N.inPad(0, index, "");  // validates the index
      return {
        get connected() { return N.inPad(0, index, ""); },
        // "xbox" | "playstation" | "nintendo" | "steamdeck" | "generic": the family of a connected pad, from its vendor id and name.
        get type() { return N.inPadType(index); },
        // The stable id of the pad in this slot (the same physical pad gives the same id every time; "" for a slot that never had a
        // pad) and the name the OS gave it. Both are kept after the pad is unplugged, until another pad takes the slot.
        get id() { return N.inPadInfo(index).id; },
        get name() { return N.inPadInfo(index).name; },
        // True when this pad has motors the platform can drive right now (input.rumble(pad, ...) then shakes it); false for a
        // slot with no pad. Games need not check it: input.rumble on a pad that cannot rumble does nothing.
        get canRumble() { return N.inPadCanRumble(index); },
        down: (b) => N.inPad(1, index, b), pressed: (b) => N.inPad(2, index, b), released: (b) => N.inPad(3, index, b),
        axis: (a) => N.inPad(4, index, a), rawAxis: (a) => N.inPad(5, index, a),
      };
    },
    // ---- players (M29.15): local multiplayer. player(i) reads the project's actions (the same names as input.down, ...)
    // through ONE player's own devices: its gamepad (use({pad: 0}) or use({padId: gamepad.id})) and/or a key scheme
    // (use({keys: "left"}): the left half of the keyboard; "right", "all" and the factoria.json input.schemes are the others).
    // A player with no device reads nothing; the global input.down(...) keeps hearing every device.
    maxPlayers: 4,
    player(index) {
      if (typeof index !== "number" || !Number.isInteger(index) || index < 0 || index >= 4)
        throw new Error(`input.player(index) expects a whole number from 0 to 3 (a player, the first is 0), e.g. input.player(1).down("jump"), but got ${inspect(index)}`);
      let p = players[index];
      if (!p) {
        p = players[index] = {
          index,
          // Assigns the devices ({pad, padId, keys}; null or {} for none) or reads them back: { pad, padId, keys, slot }, where
          // slot is the pad the player reads now (-1 for none, or for a padId pad that is unplugged). A bad scheme or slot throws.
          use(device) { N.inPlayerDevice(index, device === undefined ? null : plain(device)); },
          get device() { return N.inPlayerDevice(index); },
          get pad() { return N.inPlayerDevice(index).slot; },
          down: (a) => N.inPlayerRead(0, index, a), pressed: (a) => N.inPlayerRead(1, index, a), released: (a) => N.inPlayerRead(2, index, a),
          value: (a) => N.inPlayerRead(3, index, a),
          axis: (neg, pos) => N.inPlayerRead(4, index, neg, pos),
          vector(l, r, d, u) { const v = N.inPlayerRead(5, index, l, r, d, u); return new Vec2(v[0], v[1]); },
          // The bindings of an action for this player, one family ("keys" or "pad") or those of the devices it has now. Defaults:
          // the project's bindings that belong to the player's key scheme and to a pad.
          bindings: (action, family) => N.inPlayerBindings(index, action, family),
          // Replaces one family of an action for this player only (names of one family, or pass "keys" / "pad"); all or nothing.
          rebind(action, bindings, family) { N.inPlayerRebind(index, action, bindings, family); },
          reset(action) { N.inPlayerReset(index, action); },
          lastPressed: () => N.inPlayerLastPressed(index),
          // What the player rebound ({keys: {...}, pad: {...}}), for the game to save; import() takes it back and returns the
          // problems of the entries it skipped (an action the project dropped, a bad name).
          export: () => N.inPlayerData(index),
          import: (data) => N.inPlayerData(index, plain(data === undefined || data === null ? {} : data)),
        };
      }
      return p;
    },
    // The key schemes players can use: "all", "left", "right" and the project's. keySchemeKeys(name) lists a scheme's keys.
    keySchemes: () => N.inKeySchemes(),
    keySchemeKeys: (name) => N.inKeySchemes(name),
    // ---- settings an options menu needs (M10): text, rebinding, last input, button names, cursor, on-screen keyboard
    // Characters typed this frame (UTF-8), from the keyboard or the on-screen keyboard.
    get text() { return N.inText(); },
    // An input method (IME) is composing text: true from the first pre-edit string until it is committed (the committed text then
    // arrives in `text`) or cancelled. compositionText is the pre-edit string ("" when none). Read-only.
    get composing() { return N.inComposition(0); },
    get compositionText() { return N.inComposition(1); },
    showKeyboard(on = true) { N.inCursor(2, !!on); },
    get keyboardShown() { return N.inCursor(2); },
    // True while the platform shows its own keyboard for the focused TextField (the Steam Deck's, through a native plugin):
    // the menu kit's on-screen keyboard stays closed then. Read-only; false without such a plugin.
    get platformKeyboard() { return N.inCursor(3); },
    // Text input mode: true while a TextField has the focus (the engine sets it) or a script turned it on. Actions bound to
    // printable keys (letters, digits, Space, punctuation) read as not down / pressed meanwhile, so typing P does not pause. A
    // script that runs its own text entry (the menu kit's on-screen keyboard) sets it true while it is open and false after;
    // setting it never turns off the TextField's own mode, and a scene load turns the script's flag off.
    get textInputMode() { return N.inCursor(4); },
    set textInputMode(on) { N.inCursor(4, !!on); },
    // The system Back button or gesture (Android). Handlers run newest first at the start of the frame; the first one that
    // does not return false consumes the press. When none does (or there is none), the game quits, as Back always did.
    // Handlers end with the scene, like ui.on. Returns the function that removes the handler.
    onBack(fn) {
      if (typeof fn !== "function")
        throw new Error(`input.onBack(fn) expects a function, e.g. input.onBack(() => { if (menu.open) { menu.close(); return true; } return false; }), but got ${inspect(fn)}`);
      const handler = { fn: bindUntrusted(fn), behaviour: running.of };
      backHandlers.push(handler);
      return () => { const i = backHandlers.indexOf(handler); if (i >= 0) backHandlers.splice(i, 1); };
    },
    // One pulse of the vibration motor of a phone (iOS: a haptic tap for short ones, the system vibration for long ones).
    // A no-op on desktop; a headless run or test records it (game.vibrations()).
    vibrate(seconds = 0.1) {
      if (typeof seconds !== "number" || !(seconds > 0) || seconds > 5)
        throw new Error(`input.vibrate(seconds) expects a number above 0 and up to 5, e.g. input.vibrate(0.05) for a tap, but got ${inspect(seconds)}`);
      N.inVibrate(seconds);
    },
    // Shakes the motors of gamepad `pad` (0..3): `low` is the heavy, low-frequency motor and `high` the light, high-frequency
    // one, each 0..1 (outside it is clamped), for `seconds` (above 0, up to 10). A new call on the same pad replaces the one
    // playing; both strengths 0 is a stop. It ends by itself (the seconds count the frames' own duration, not scaled by
    // time.scale), and the engine also stops every pad when the game pauses itself (a rumble of the frame that pauses never
    // reaches the pad), loses the focus, changes scene or quits. A pad that is not there or cannot rumble (input.gamepad(pad).canRumble) ignores it; a headless run or test
    // records it (game.rumbles()).
    rumble(pad, low, high, seconds) {
      // A headset's controller: rumble("left"|"right", amplitude, seconds, frequency?).
      if (pad === "left" || pad === "right") {
        const hand = pad === "left" ? 0 : 1;
        if (typeof low !== "number" || typeof high !== "number" || (seconds !== undefined && typeof seconds !== "number"))
          throw new Error(`input.rumble(hand, amplitude, seconds, frequency?) expects "left" or "right" and numbers, e.g. input.rumble("right", 0.6, 0.1), but got (${inspect(pad)}, ${inspect(low)}, ${inspect(high)}, ${inspect(seconds)})`);
        N.inHaptic(hand, low, high, seconds === undefined ? 0 : seconds);
        return;
      }
      for (const [name, v] of [["pad", pad], ["low", low], ["high", high], ["seconds", seconds]])
        if (typeof v !== "number")
          throw new Error(`input.rumble(pad, low, high, seconds) expects four numbers, e.g. input.rumble(0, 0.6, 0.2, 0.15) for a thump on pad 0, but ${name} is ${inspect(v)}${typeof v === "string" ? ' (a headset\'s hand is "left" or "right")' : ""}`);
      N.inRumble(pad, low, high, seconds);
    },
    // Stops the rumble of gamepad `pad` now; without an argument it stops every pad. A pad outside 0..3 (-1 too) throws.
    stopRumble(pad) {
      if (pad === "left" || pad === "right") {
        N.inStopHaptics(pad === "left" ? 0 : 1);
        return;
      }
      if (pad !== undefined && typeof pad !== "number")
        throw new Error(`input.stopRumble(pad) expects a pad number from 0 to 3, "left" or "right" (or nothing for every pad and hand), but got ${inspect(pad)}`);
      N.inStopRumble(pad);
      if (pad === undefined) N.inStopHaptics(-1);
    },
    // Rebinding. rebind() replaces an action's bindings and validates the names (an unknown action or binding throws with
    // a suggestion); resetBindings() goes back to factoria.json (one action, or all of them).
    actions: () => N.inActions(),
    bindings: (action) => N.inBindings(action),
    rebind(action, bindings) { N.inRebind(action, bindings); },
    resetBindings(action) { N.inResetBindings(action); },
    // The binding that went down this frame ("Space", "MouseLeft", "GamepadA", or a chord with the modifiers held: "Ctrl+Z",
    // "Shift+MouseLeft") or null: for "press a key" screens. A modifier pressed alone is reported when released.
    lastPressed: () => N.inLastPressed(),
    get lastDevice() { return N.inLastDevice(); },
    // The label a player sees for a binding or an action: "Space", "Cross" (PlayStation A), "ZL"...
    buttonName: (bindingOrAction, pad = 0) => N.inButtonName(bindingOrAction, pad),
    // Deadzone of sticks (radial) and triggers, from factoria.json input.deadzone (default 0.2). Assign to offer calibration.
    get deadzone() { return N.inDeadzone(); },
    set deadzone(v) { N.inDeadzone(v); },
    // keyDown / keyPressed / keyReleased take a key name ("Space", "LeftShift") or a modifier ("Ctrl", "Shift", "Alt", "Super"),
    // which names either side's key.
    keyDown: (k) => N.inKey(0, k), keyPressed: (k) => N.inKey(1, k), keyReleased: (k) => N.inKey(2, k),
    mouse: {
      get position() { const m = N.inMouse().position; return new Vec2(m[0], m[1]); },
      get world() { return camera.screenToWorld(this.position); },
      get delta() { const m = N.inMouse().delta; return new Vec2(m[0], m[1]); },
      get wheel() { return N.inMouse().wheel; },
      down: (b = "left") => N.inMouseButton(0, b), pressed: (b = "left") => N.inMouseButton(1, b), released: (b = "left") => N.inMouseButton(2, b),
      // Cursor visibility (default true) and lock (hidden, held in the window, delta reports raw movement). A headless run
      // only records them.
      get visible() { return N.inCursor(0); },
      set visible(v) { N.inCursor(0, !!v); },
      get locked() { return N.inCursor(1); },
      set locked(v) { N.inCursor(1, !!v); },
    },
    get touches() {
      return N.inTouches().map((t) => {
        const position = new Vec2(t.position[0], t.position[1]);
        return { id: t.id, position, world: camera.screenToWorld(position), pressed: t.pressed };
      });
    },
  };

  // ---- window (M10): full screen, size, vsync and frame cap for options menus. Getters work everywhere (a run without a
  // window answers from factoria.json); every setter throws a teaching Error when there is no window (headless, tests).
  const winSet = (fn, kind, a, b) => {
    const err = N.windowSet(kind, a, b);
    if (err) throw new Error(`window.${fn}: ${err}`);
  };
  const needBool = (fn, v) => {
    if (typeof v !== "boolean") throw new Error(`window.${fn}(on) expects true or false, e.g. window.${fn}(true), but got ${inspect(v)}`);
  };
  const windowApi = {
    get available() { return N.windowInfo().available; },
    get fullscreen() { return N.windowInfo().fullscreen; },
    setFullscreen(on) { needBool("setFullscreen", on); winSet("setFullscreen", 0, on ? "fullscreen" : "windowed"); },
    get mode() { return N.windowInfo().mode; },
    setMode(mode) {
      const modes = ["windowed", "borderless", "fullscreen"];
      if (!modes.includes(mode)) {
        const sug = typeof mode === "string" ? closest(mode, modes) : "";
        throw new Error(`window.setMode(mode) expects "windowed", "borderless" or "fullscreen", e.g. window.setMode("borderless"), but got ${inspect(mode)}${sug ? ` (did you mean "${sug}"?)` : ""}`);
      }
      winSet("setMode", 0, mode);
    },
    monitors() { return N.windowMonitors().map((m, index) => ({ index, name: m.name, size: new Vec2(m.width, m.height), primary: m.primary, current: m.current, refreshHz: m.refreshHz })); },
    get monitor() { const i = N.windowMonitors().findIndex((m) => m.current); return i < 0 ? 0 : i; },
    setMonitor(index) {
      if (!Number.isInteger(index) || index < 0) {
        throw new Error(`window.setMonitor(index) expects the number of a monitor from window.monitors(), counted from 0, e.g. window.setMonitor(1), but got ${inspect(index)}`);
      }
      winSet("setMonitor", 4, index);
    },
    get size() { const w = N.windowInfo(); return new Vec2(w.width, w.height); },
    get displaySize() { const w = N.windowInfo(); return new Vec2(w.displayWidth, w.displayHeight); },
    setSize(width, height) {
      const ok = (v) => Number.isInteger(v) && v >= 160 && v <= 16384;
      if (!ok(width) || !ok(height)) {
        throw new Error(`window.setSize(width, height) expects whole numbers of pixels from 160 to 16384, e.g. window.setSize(1280, 720), but got ${inspect(width)} and ${inspect(height)}`);
      }
      winSet("setSize", 1, width, height);
    },
    // Common 16:9 and 16:10 sizes, plus the game's design size, that fit the monitor: [{ width, height }], smallest first.
    resolutions() {
      const w = N.windowInfo(), d = N.project().display || {};
      const all = [[640, 360], [960, 540], [1280, 720], [1600, 900], [1920, 1080], [2560, 1440], [3840, 2160],
                   [1280, 800], [1440, 900], [1680, 1050], [1920, 1200], [2560, 1600]];
      if (d.width > 0 && d.height > 0 && !all.some(([x, y]) => x === d.width && y === d.height)) all.push([d.width, d.height]);
      return all.filter(([x, y]) => x <= w.displayWidth && y <= w.displayHeight)
        .sort((a, b) => a[0] * a[1] - b[0] * b[1] || a[0] - b[0]).map(([width, height]) => ({ width, height }));
    },
    get vsync() { return N.windowInfo().vsync; },
    setVsync(on) { needBool("setVsync", on); winSet("setVsync", 2, on); },
    get frameCap() { return N.windowInfo().frameCap; },
    set frameCap(fps) {
      if (!Number.isInteger(fps) || (fps !== 0 && (fps < 15 || fps > 1000))) {
        throw new Error(`window.frameCap expects 0 (unlimited) or a whole number of frames per second from 15 to 1000, e.g. window.frameCap = 60, but got ${inspect(fps)}`);
      }
      winSet("frameCap", 3, fps);
    },
    // Resolution of the picture as a fraction of the window: 1 (default) draws at full size, 0.5 at half the width and height
    // (a quarter of the pixels) and scales it up, for a "performance" graphics option. The HUD and the UI (screen-space Text,
    // Sprite, Shape2D, UI widgets) are drawn after the scale-up, at full size, so text stays sharp, unless a bloom with PostProcess.bloomScreenSpace true (the
    // default) makes the HUD glow and no final pass follows: then it stays in the smaller picture, glow included (bloomScreenSpace
    // false gives the sharp HUD). 0.33 is the lowest (a third).
    // Works in every run with graphics, headless tests included (game.screenshot is then the full size picture, HUD included);
    // a run without a renderer only remembers the value.
    get renderScale() { return N.renderScaleGet(); },
    set renderScale(v) {
      if (typeof v !== "number" || !Number.isFinite(v) || v < 0.33 || v > 1) {
        throw new Error(`window.renderScale expects a number from 0.33 to 1 (1 = full resolution), e.g. window.renderScale = 0.75, but got ${inspect(v)}`);
      }
      const err = N.renderScaleSet(v);
      if (err) throw new Error(`window.renderScale = ${v}: ${err}`);
    },
    // The upscaler (M76, docs/UPSCALING.md): { mode: "stretch" | "spatial" | "temporal" | "metalfx" | "auto", quality: "native" | "quality" |
    // "balanced" | "performance" | "ultraPerformance", sharpness: 0..1 }. Reading gives the three settings plus effectiveMode (the mode the
    // renderer draws with: "stretch" or "spatial" today, "stretch" for pixel art) and scale (the quality's share of the output size). Writing
    // takes any of the three keys; the others stay. The game is drawn at renderScale * scale (never below 0.25).
    get upscaler() { return N.upscalerGet(); },
    set upscaler(v) {
      if (v === null || typeof v !== "object" || Array.isArray(v)) {
        throw new Error(`window.upscaler expects an object like { mode: "spatial", quality: "balanced", sharpness: 0.5 } (every key is optional), but got ${inspect(v)}`);
      }
      const { effectiveMode, scale, dynamicScale, frameMs, ...settings } = v;  // what a read gave back can be written back
      const err = N.upscalerSet(settings);
      if (err) throw new Error(`window.upscaler = ${inspect(v)}: ${err}`);
    },
    // Low-resolution rendering (M80.1, docs/UPSCALING.md): { enabled, width, height, scaling: "integer" | "fit" | "stretch", filter: "nearest" |
    // "sharpBilinear" | "linear", pixelAspect, hud: "low" | "native" }. Writing takes any of the seven keys; the others stay. While enabled it wins
    // over renderScale, dynamicResolution and upscaler (they are ignored).
    get lowRes() { return N.lowResGet(); },
    set lowRes(v) {
      if (v === null || typeof v !== "object" || Array.isArray(v)) {
        throw new Error(`window.lowRes expects an object like { enabled: true, width: 320, height: 240, scaling: "integer", filter: "nearest" } (every key is optional), but got ${inspect(v)}`);
      }
      const err = N.lowResSet(v);
      if (err) throw new Error(`window.lowRes = ${inspect(v)}: ${err}`);
    },
    // The display screen (M80.3, docs/rendering/RENDERING_SCREENS.md): { mode: "none" | "crt" | "lcd" | "composite" | "vhs" | "text", crt: {...}, lcd: {...},
    // composite: {...}, vhs: {...}, text: {...} }. Writing takes any key (a mode's own object any of its keys); the others stay. "none" (default) draws nothing.
    get screen() { return N.screenGet(); },
    set screen(v) {
      if (v === null || typeof v !== "object" || Array.isArray(v)) {
        throw new Error(`window.screen expects an object like { mode: "crt", crt: { scanlines: 0.6 } } (every key is optional), but got ${inspect(v)}`);
      }
      const err = N.screenSet(v);
      if (err) throw new Error(`window.screen = ${inspect(v)}: ${err}`);
    },
    // The dynamic resolution (M76, docs/UPSCALING.md): { enabled, targetMs (0 = the display's refresh), minScale, maxScale } plus, read-only,
    // effectiveTargetMs, scale (the factor in force), frameMs (the smoothed frame time) and source. Writing takes any of the four keys.
    get dynamicResolution() { return N.dynamicResolutionGet(); },
    set dynamicResolution(v) {
      if (v === null || typeof v !== "object" || Array.isArray(v)) {
        throw new Error(`window.dynamicResolution expects an object like { enabled: true, targetMs: 16.7, minScale: 0.6, maxScale: 1 } (every key is optional), but got ${inspect(v)}`);
      }
      const { effectiveTargetMs, scale, frameMs, source, refreshHz, refreshSource, ...settings } = v;  // what a read gave back can be written back
      const err = N.dynamicResolutionSet(settings);
      if (err) throw new Error(`window.dynamicResolution = ${inspect(v)}: ${err}`);
    },
    // supports("frameCap" | "renderScale" | "fullscreen" | "borderless" | "monitors" | "resize" | "clipboard"): whether this run can do it, so an options menu hides what a
    // phone or a test cannot: frameCap, fullscreen and resize need a desktop window (window.available and game.device.formFactor
    // "desktop"; fullscreen and resize setters throw otherwise), renderScale needs only a renderer. An unknown name throws
    // with a "did you mean".
    supports(feature) {
      const names = ["frameCap", "renderScale", "fullscreen", "borderless", "monitors", "resize", "clipboard"];
      if (!names.includes(feature)) {
        const sug = typeof feature === "string" ? closest(feature, names) : "";
        throw new Error(`window.supports(feature): unknown feature ${inspect(feature)}${sug ? ` (did you mean "${sug}"?)` : ""}; use one of ${names.map((n) => `"${n}"`).join(", ")}`);
      }
      if (feature === "renderScale") return true;
      if (feature === "clipboard") return N.clipboardSupported();
      if (feature === "borderless") return N.windowInfo().supportsModes;
      if (feature === "monitors") return N.windowInfo().supportsMonitors;
      return N.windowInfo().available && N.deviceInfo().formFactor === "desktop";
    },
  };

  // The clipboard. A game with a window reads and writes the system's (Windows, macOS, Linux, web); headless runs and tests have
  // an in-memory one; phones and tablets have none (window.supports("clipboard") is false, read() rejects with code "unsupported").
  const clipboardApi = {
    // read(): a Promise of the text on the clipboard ("" when it holds none). On the web the browser lets a page read only inside a
    // paste, so it resolves with the text of the last paste.
    read() {
      if (!N.clipboardSupported()) return clipboardUnsupported("clipboard.read()");
      const text = N.clipboardGet();
      return Promise.resolve().then(() => text);
    },
    // write(text): puts a string on the clipboard. Throws on a non-string; does nothing where there is no clipboard.
    write(text) {
      if (typeof text !== "string") throw new Error(`clipboard.write(text) expects a string, e.g. clipboard.write("ABC123"), but got ${inspect(text)}`);
      N.clipboardSet(text);
    },
  };
  // Playable ads: the page that wraps the game as an ad (`factoria export --platform playable`) shows its end card and opens the
  // store; everywhere else (desktop, phones, a plain web page, tests) these calls only leave a record (game.playableEvents()).
  const playableApi = {
    // end(result): the game is over ("won" by default, or "lost"): the ad page shows its end card.
    end(result = "won") {
      if (result !== "won" && result !== "lost")
        throw new Error(`playable.end(result) expects "won" or "lost", e.g. playable.end("won"), but got ${inspect(result)}`);
      N.playableEnd(result === "won");
    },
    // install(): asks the ad page to open the store, as the Install button does.
    install() { N.playableInstall(); },
  };
  function clipboardUnsupported(label) {
    const e = new Error(`${label} failed: this platform has no clipboard for games (hint: check window.supports("clipboard") first)`);
    e.code = "unsupported";
    e.hint = 'check window.supports("clipboard") first';
    return Promise.reject(e);
  }

  // audio.play(path, { onEnded }): voice id -> callback. The engine reports the ends (tickVoices, once per fixed step); a scene load
  // forgets them: the sounds were cut with the scene that asked.
  const voiceEnded = new Map();
  function tickVoices() {
    if (voiceEnded.size === 0) return;
    for (const id of N.audioTakeEnded()) {
      const fn = voiceEnded.get(id);
      if (!fn) continue;
      voiceEnded.delete(id);
      try { fn(id); } catch (err) { N.reportError(err, "", "audio.play onEnded"); }
    }
  }

  // The last variant played per clip, so that the same take is not heard twice in a row (audio.play(path, { variants })).
  const lastVariant = new Map();
  // The per-word timing of a caption: [{ t, text }], t in seconds from the start of the line, ascending. `seconds` (when the
  // line's length is known) is where it ends: a word that starts there or later would never show.
  // Bytes of a string in UTF-8 (a lone surrogate counts as the 3 bytes of U+FFFD).
  function utf8Length(str) {
    let n = 0;
    for (let i = 0; i < str.length; i++) {
      const c = str.charCodeAt(i);
      if (c < 0x80) n += 1;
      else if (c < 0x800) n += 2;
      else if (c >= 0xd800 && c < 0xdc00 && i + 1 < str.length && (str.charCodeAt(i + 1) & 0xfc00) === 0xdc00) { n += 4; i++; }
      else n += 3;
    }
    return n;
  }
  function captionWords(words, where, seconds) {
    const example = `e.g. [{ t: 0, text: "Find" }, { t: 0.4, text: "the" }, { t: 0.7, text: "light" }]`;
    if (!Array.isArray(words) || words.length === 0) throw new Error(`${where}: words must be a non-empty array of { t, text }, ${example}, but got ${inspect(words)}`);
    // The same limits as a Timeline card (kTimelineMaxWords, kTimelineMaxTextBytes): the words of a line, and their text together.
    if (words.length > 400) throw new Error(`${where}: a caption has at most 400 words, this one has ${words.length}; split it into two lines`);
    const out = [];
    let last = 0;
    let bytes = 0;
    words.forEach((w, i) => {
      if (w === null || typeof w !== "object" || typeof w.text !== "string" || w.text === "")
        throw new Error(`${where}: words[${i}] must be { t: seconds, text: "word" } with a non-empty text, but got ${inspect(w)}`);
      bytes += utf8Length(w.text) + (i > 0 ? 1 : 0);
      if (bytes > 4000) throw new Error(`${where}: the words of a caption have at most 4000 bytes of text together (words[${i}] has ${utf8Length(w.text)} bytes and brings the running total to ${bytes}); split it into two lines`);
      if (typeof w.t !== "number" || !Number.isFinite(w.t) || w.t < 0)
        throw new Error(`${where}: words[${i}].t must be the seconds from the start of the line, 0 or more, but got ${inspect(w.t)}`);
      if (w.t < last) throw new Error(`${where}: words[${i}].t (${w.t}) is before the previous word's (${last}); words are in the order they are said, ascending t`);
      if (seconds !== undefined && w.t >= seconds) throw new Error(`${where}: words[${i}] ("${w.text}") starts at t=${w.t}, when the line ends (${seconds} s), so it would never show; use a smaller t or a longer line`);
      last = w.t;
      out.push({ t: w.t, text: w.text });
    });
    return out;
  }

  const audio = {
    // variantPath(path, variant, count) -> the file name of baked variant `variant` (1..count) of `path`: "assets/sfx/step.wav", 3, 8 ->
    // "assets/sfx/step_03.wav". The naming of sfx.bake for a patch with `variations`.
    variantPath(path, variant, count) {
      if (typeof path !== "string") throw new Error(`audio.variantPath(path, variant, count): path is a clip path such as "assets/sfx/step.wav", but got ${inspect(path)}`);
      if (!Number.isInteger(count) || count < 2 || count > 64) throw new Error(`audio.variantPath(path, variant, count): count is the number of variants, a whole number from 2 to 64, but got ${inspect(count)}`);
      if (!Number.isInteger(variant) || variant < 1 || variant > count) throw new Error(`audio.variantPath(${inspect(path)}, variant, ${count}): variant is a whole number from 1 to ${count}, but got ${inspect(variant)}`);
      return N.audioVariantPath(path, variant, count);
    },
    // play(path, { volume, pitch, pan, loop, bus, variants, caption, captionKey, speaker, captionSeconds }) -> voice id. A caption (plain
    // text, or a localization key that follows a language change) shows on the Captions component while the sound plays and goes
    // when it ends or is stopped; `speaker` is a name shown before the line; `captionSeconds` shows it for that long instead.
    // A looping sound never ends, so with `loop` a caption needs captionSeconds.
    play(path, o = {}) {
      if (o === null || typeof o !== "object") throw new Error(`audio.play(path, options): the second argument is an options object such as { volume: 0.5, caption: "Hello" }, but got ${inspect(o)}`);
      let words;
      if (o.caption !== null && typeof o.caption === "object") {  // caption: { text?, words, speaker?, seconds? }: revealed word by word
        const c = o.caption;
        for (const k of Object.keys(c))
          if (!["text", "words", "speaker", "seconds"].includes(k)) throw new Error(`audio.play(path, { caption: { ${k} } }): unknown key ${k}; a caption object has text, words, speaker and seconds, e.g. { caption: { words: [{ t: 0, text: "Hello" }, { t: 0.5, text: "there" }], speaker: "Mara" } }`);
        if (c.seconds !== undefined && !(typeof c.seconds === "number" && c.seconds > 0)) throw new Error(`audio.play(path, { caption: { seconds } }): seconds must be a number above 0, but got ${inspect(c.seconds)}`);
        if (o.captionKey) throw new Error(`audio.play(path, { caption: { words }, captionKey }): words are text of their own and cannot follow a localization key; drop captionKey, or use a plain caption: "text" with captionKey`);
        const seconds = c.seconds ?? o.captionSeconds;
        words = captionWords(c.words, "audio.play(path, { caption: { words } })", seconds);
        const joined = words.map((w) => w.text).join(" ");
        if (c.text !== undefined && c.text !== joined) throw new Error(`audio.play(path, { caption: { text, words } }): text and words say different things (the words read ${inspect(joined)}); leave text out, it is the words joined with a space`);
        o = { ...o, caption: joined, speaker: c.speaker ?? o.speaker, captionSeconds: seconds };
      }
      for (const k of ["caption", "captionKey", "speaker"])
        if (o[k] !== undefined && typeof o[k] !== "string") throw new Error(`audio.play(path, { ${k} }): ${k} must be a string, e.g. { caption: "Hello there.", captionKey: "intro.line1", speaker: "Mara" }, but got ${inspect(o[k])}`);
      if (o.captionSeconds !== undefined && !(typeof o.captionSeconds === "number" && o.captionSeconds > 0))
        throw new Error(`audio.play(path, { captionSeconds }): captionSeconds must be a number of seconds above 0, e.g. { captionSeconds: 4 }, but got ${inspect(o.captionSeconds)}`);
      const hasCaption = !!(o.caption || o.captionKey);
      if (!hasCaption && (o.speaker !== undefined || o.captionSeconds !== undefined))
        throw new Error(`audio.play(path, { ${o.speaker !== undefined ? "speaker" : "captionSeconds"} }) has no caption to apply it to: add caption: "text" or captionKey: "your.key" (a localization key, docs/TEXT.md, "Captions")`);
      if (hasCaption && o.loop && o.captionSeconds === undefined)
        throw new Error(`audio.play(${inspect(path)}, { loop: true, caption }): a looping sound never ends, so its caption would never go. Add captionSeconds: 5 (how long it shows), or play the sound without a caption`);
      if (o.onEnded !== undefined && typeof o.onEnded !== "function")
        throw new Error(`audio.play(path, { onEnded }): onEnded must be a function, e.g. { onEnded: (id) => console.log("done", id) }, but got ${inspect(o.onEnded)}`);
      if (o.variants !== undefined) {
        const n = o.variants;
        if (!Number.isInteger(n) || n < 2 || n > 64) throw new Error(`audio.play(path, { variants }): variants is the number of baked variants of the clip, a whole number from 2 to 64 (sfx.bake writes name_01.wav ... for a patch with "variations"), but got ${inspect(n)}`);
        // The world RNG picks (seeded per run, so a replay hears the same takes); never the one played last.
        const last = lastVariant.get(path) ?? 0;
        let pick;
        if (last > 0 && last <= n) { pick = N.rngInt(1, n - 1); if (pick >= last) pick++; }
        else pick = N.rngInt(1, n);
        lastVariant.set(path, pick);
        path = N.audioVariantPath(path, pick, n);
      }
      if (o.priority !== undefined && !(typeof o.priority === "number" && o.priority >= 0 && o.priority <= 255))
        throw new Error(`audio.play(path, { priority }): priority is a number from 0 to 255 (default 128; higher wins a voice when all 64 play), but got ${inspect(o.priority)}`);
      let at = null;
      if (o.position !== undefined) {
        const q = o.position;
        const xyz = Array.isArray(q) ? q : (q !== null && typeof q === "object" ? [q.x, q.y, q.z ?? 0] : null);
        if (!xyz || (xyz.length !== 2 && xyz.length !== 3) || !xyz.every((v) => typeof v === "number" && Number.isFinite(v)))
          throw new Error(`audio.play(path, { position }): position is [x, y, z] (or [x, y] in a 2D game, or an object { x, y, z }), numbers in world units, but got ${inspect(q)}`);
        if (o.range !== undefined && !(typeof o.range === "number" && o.range > 0))
          throw new Error(`audio.play(path, { range }): range is the distance in world units where the sound reaches 0 (default 800, as AudioSource.range), a number above 0, but got ${inspect(o.range)}`);
        if (o.loop)
          throw new Error(`audio.play(path, { position, loop: true }): a sound from a place is attenuated once, when it starts, so a loop would keep that volume (and never start if the place is out of range then). Put an AudioSource with spatial: true, loop: true on an entity at that place instead (docs/sound/SOUND_SPATIAL.md, "A sound at a place")`);
        const rolloffs = ["linear", "inverse", "exponential", "curve"];
        if (o.rolloff !== undefined && !rolloffs.includes(o.rolloff))
          throw new Error(`audio.play(path, { rolloff }): rolloff is "linear" (default), "inverse", "exponential" or "curve", but got ${inspect(o.rolloff)}${typeof o.rolloff === "string" && didYouMean(o.rolloff, rolloffs) ? ` (did you mean "${didYouMean(o.rolloff, rolloffs)}"?)` : ""}`);
        if (o.refDistance !== undefined && !(typeof o.refDistance === "number" && o.refDistance >= 0))
          throw new Error(`audio.play(path, { refDistance }): refDistance is the distance in world units up to which the sound is at full volume (0 = the default of the rolloff), a number from 0, but got ${inspect(o.refDistance)}`);
        if (o.rolloffFactor !== undefined && !(typeof o.rolloffFactor === "number" && o.rolloffFactor >= 0 && o.rolloffFactor <= 100))
          throw new Error(`audio.play(path, { rolloffFactor }): rolloffFactor is how fast the volume falls (default 1), a number from 0 to 100, but got ${inspect(o.rolloffFactor)}`);
        if (o.rolloff === "curve" && o.rolloffCurve === undefined)
          throw new Error(`audio.play(path, { rolloff: "curve" }): needs rolloffCurve, the gain over distance / range, e.g. rolloffCurve: [[0, 1], [0.3, 0.8], [1, 0]]`);
        if (o.rolloffCurve !== undefined && o.rolloff !== "curve")
          throw new Error(`audio.play(path, { rolloffCurve }): rolloffCurve is only used with rolloff: "curve", add it (or drop rolloffCurve)`);
        const vec3 = (name, v) => {
          if (v === undefined) return [0, 0, 0];
          const a = Array.isArray(v) ? v : (v !== null && typeof v === "object" ? [v.x, v.y, v.z ?? 0] : null);
          if (!a || (a.length !== 2 && a.length !== 3) || !a.every((n) => typeof n === "number" && Number.isFinite(n)))
            throw new Error(`audio.play(path, { ${name} }): ${name} is [x, y, z] (or [x, y], or { x, y, z }), numbers, but got ${inspect(v)}`);
          return [a[0], a[1], a[2] ?? 0];
        };
        const num = (name, v, lo, hi, dflt) => {
          if (v === undefined) return dflt;
          if (!(typeof v === "number" && v >= lo && v <= hi)) throw new Error(`audio.play(path, { ${name} }): ${name} is a number from ${lo} to ${hi} (default ${dflt}), but got ${inspect(v)}`);
          return v;
        };
        const dir = vec3("direction", o.direction), vel = vec3("velocity", o.velocity);
        const cone = [num("coneInnerAngle", o.coneInnerAngle, 0, 360, 360), num("coneOuterAngle", o.coneOuterAngle, 0, 360, 360), num("coneOuterGain", o.coneOuterGain, 0, 1, 0)];
        const occ = [!!o.occlusion, o.occlusionMask === undefined ? -1 : num("occlusionMask", o.occlusionMask, -2147483648, 2147483647, -1), num("occlusionGain", o.occlusionGain, 0, 1, 0.4), num("occlusionLowpass", o.occlusionLowpass, 20, 20000, 1500)];
        at = [xyz[0], xyz[1], xyz[2] ?? 0, o.range ?? 800, Math.max(0, rolloffs.indexOf(o.rolloff ?? "linear")), o.refDistance ?? 0, o.rolloffFactor ?? 1,
          o.rolloffCurve === undefined ? "" : JSON.stringify(o.rolloffCurve), dir, cone, vel, num("dopplerLevel", o.dopplerLevel, 0, 10, 0), occ];
      } else {
        for (const k of ["range", "rolloff", "refDistance", "rolloffFactor", "rolloffCurve", "direction", "coneInnerAngle", "coneOuterAngle", "coneOuterGain", "velocity", "dopplerLevel", "occlusion", "occlusionMask", "occlusionGain", "occlusionLowpass"])
          if (o[k] !== undefined) throw new Error(`audio.play(path, { ${k} }) needs a position: add position: [x, y, z], or drop ${k}`);
      }
      const id = N.audioPlay(path, o.volume ?? 1, o.pitch ?? 1, o.pan ?? 0, !!o.loop, o.bus ?? "", o.caption ?? "", o.captionKey ?? "", o.speaker ?? "", o.captionSeconds ?? 0, !!o.onEnded, o.priority ?? 128,
        !!at, at ? at[0] : 0, at ? at[1] : 0, at ? at[2] : 0, at ? at[3] : 800,
        at ? at[4] : 0, at ? at[5] : 0, at ? at[6] : 1,
        at ? at[7] : "", at ? at[8][0] : 0, at ? at[8][1] : 0, at ? at[8][2] : 0, at ? at[9][0] : 360, at ? at[9][1] : 360, at ? at[9][2] : 0,
        at ? at[10][0] : 0, at ? at[10][1] : 0, at ? at[10][2] : 0, at ? at[11] : 0,
        at ? at[12][0] : false, at ? at[12][1] : -1, at ? at[12][2] : 0.4, at ? at[12][3] : 1500, words ?? null);
      if (o.onEnded && id) voiceEnded.set(id, bindUntrusted(o.onEnded));  // a sound that did not start (id 0) never ends: no callback
      return id;
    },
    // activeVoices() -> [{ id, path, bus, volume, pitch, pan, loop, music, source }], oldest first: the sounds that play now.
    activeVoices: () => N.audioActiveVoices(),
    stop: (id) => N.audioStop(id), stopAll: () => { voiceEnded.clear(); N.audioStopAll(); },
    // music(path, { volume, fade, persist }): looping music on the "music" bus. A scene load stops it unless persist is true.
    music(path, o = {}) { N.audioMusic(path, o.volume ?? 0.6, o.fade ?? 0.5, o.persist ? 1 : 0); },
    // musicLayers({ name: path }, { volume, fade, persist, levels }) -> true when every layer started. All layers start on the
    // same sample and loop; setLayer fades them in and out. levels = starting level per name (default 1).
    musicLayers(layers, o = {}) {
      if (layers === null || typeof layers !== "object" || Array.isArray(layers)) throw new Error(`audio.musicLayers(layers, options): layers is an object of layer name to clip path, e.g. { base: "assets/music/base.ogg", drums: "assets/music/drums.ogg" }, but got ${inspect(layers)}`);
      const names = Object.keys(layers);
      if (names.length === 0) throw new Error("audio.musicLayers(layers): needs at least one layer, e.g. { base: \"assets/music/base.ogg\" }");
      const levels = o.levels ?? {};
      for (const n of Object.keys(levels)) {
        if (!(n in layers)) throw new Error(`audio.musicLayers(layers, { levels }): '${n}' is not a layer; the layers are ${names.join(", ")}`);
      }
      const list = names.map((name) => {
        if (typeof layers[name] !== "string") throw new Error(`audio.musicLayers(layers): layer '${name}' must be a clip path string, e.g. "assets/music/${name}.ogg", but got ${inspect(layers[name])}`);
        return { name, path: layers[name], level: levels[name] ?? 1 };
      });
      return N.audioMusicLayers(list, o.volume ?? 0.6, o.fade ?? 0.5, o.persist ? 1 : 0);
    },
    setLayer(name, level, fade = 0) {
      if (!N.audioSetLayer(name, level, fade)) {
        const current = N.audioLayerNames();
        throw new Error(`audio.setLayer(${inspect(name)}, ...): no such music layer. ${current.length ? "The layers playing are " + current.join(", ") : "No layered music is playing: start it with audio.musicLayers({ name: path, ... })"}`);
      }
    },
    setVoiceVolume(id, volume, fade = 0) { return N.audioSetVoiceVolume(id, volume, fade); },
    stopMusic: (fade = 0.5) => N.audioStopMusic(fade),
    setVolume: (bus, v) => N.audioVolume(bus, v),
    getVolume: (bus) => N.audioGetVolume(bus),
    // Bus effects (docs/SCRIPTING.md, "Audio buses"). audio.bus("music") is a handle on the bus "sfx", "music", "ui", "master" or a bus of factoria.json "audio"."buses";
    // its methods return the handle, so audio.bus("music").lowpass(800).reverb(0.2) chains. Each takes an optional { fade }
    // (seconds): the value slides instead of jumping. Ducking has no fade (it follows the other bus on its own).
    //   .lowpass(hz, { fade })    12 dB per octave low-pass at hz (20..20000); 0 or null = off.
    //   .reverb(mix, { fade })    small room reverb, wet mix 0..1; 0 = off.
    //   .duck(byBus, amount = 0.5, attack = 0.05, release = 0.5)  lowers this bus by `amount` while byBus plays; duck(null) or
    //                             .unduck() = off.
    //   .volume(v, { fade })      the bus volume, like audio.setVolume (the player's volume; snapshots scale on top of it).
    //   .state()                  { volume, snapshotVolume, lowpass, reverb, duck } as they are now.
    bus(name) {
      if (typeof name !== "string") throw new Error(`audio.bus(name): name is "sfx", "music", "ui", "master" or a project bus, but got ${inspect(name)}`);
      const bus = name.toLowerCase();
      N.audioBusState(bus);  // throws for an unknown bus, with a did-you-mean
      const fadeOf = (fn, o) => {
        if (o === undefined || o === null) return 0;
        if (typeof o !== "object" || (o.fade !== undefined && (typeof o.fade !== "number" || !(o.fade >= 0))))
          throw new Error(`audio.bus(${inspect(name)}).${fn}(value, options): options is { fade: seconds }, e.g. { fade: 0.5 }, but got ${inspect(o)}`);
        return o.fade ?? 0;
      };
      const num = (fn, v, what) => {
        if (typeof v !== "number" || !Number.isFinite(v))
          throw new Error(`audio.bus(${inspect(name)}).${fn}(${what}): ${what} must be a number, but got ${inspect(v)}`);
        return v;
      };
      const handle = {
        name: bus,
        lowpass(hz, o) {
          N.audioBusLowpass(bus, hz === null || hz === undefined ? 0 : num("lowpass", hz, "hz"), fadeOf("lowpass", o));
          return handle;
        },
        reverb(mix, o) { N.audioBusReverb(bus, num("reverb", mix, "mix"), fadeOf("reverb", o)); return handle; },
        duck(by, amount = 0.5, attack = 0.05, release = 0.5) {
          if (by === null || by === undefined) { N.audioBusDuck(bus, "", 0, 0, 0); return handle; }
          if (typeof by !== "string")
            throw new Error(`audio.bus(${inspect(name)}).duck(byBus, amount, attack, release): byBus is the bus that ducks this one (any bus but the master: "sfx", "music", "ui" or a project bus), e.g. audio.bus("music").duck("sfx", 0.5), but got ${inspect(by)}. Pass null to switch ducking off.`);
          N.audioBusDuck(bus, by.toLowerCase(), num("duck", amount, "amount"), num("duck", attack, "attack"), num("duck", release, "release"));
          return handle;
        },
        unduck() { N.audioBusDuck(bus, "", 0, 0, 0); return handle; },
        volume(v, o) { N.audioBusVolume(bus, num("volume", v, "volume"), fadeOf("volume", o)); return handle; },
        state() { return N.audioBusState(bus); },
      };
      return handle;
    },
    // snapshot(name, { fade }): moves every bus to the named snapshot of factoria.json "audio"."snapshots" (a bus the snapshot
    // does not list goes back to neutral). `fade` is in seconds; without it the snapshot's own "fade" (0.5 by default) applies.
    // An unknown name throws with a did-you-mean. snapshots() -> { names, current }.
    snapshot(name, o) {
      if (typeof name !== "string") throw new Error(`audio.snapshot(name, options): name is a snapshot of factoria.json "audio"."snapshots", e.g. audio.snapshot("underwater", { fade: 1 }), but got ${inspect(name)}`);
      if (o !== undefined && o !== null && (typeof o !== "object" || (o.fade !== undefined && (typeof o.fade !== "number" || !(o.fade >= 0)))))
        throw new Error(`audio.snapshot(${inspect(name)}, options): options is { fade: seconds }, e.g. { fade: 1 }, but got ${inspect(o)}`);
      N.audioSnapshot(name, o && o.fade !== undefined ? o.fade : -1);
    },
    snapshots() { return N.audioSnapshots(); },
  };

  const maskOf = (o) => (o && typeof o.mask === "number" ? o.mask : -1);
  const ignoreOf = (o) => (o && o.ignore !== undefined && o.ignore !== null ? entityHandle(o.ignore, "physics option `ignore`") : null);
  const maxHitsOf = (o) => (o && typeof o.maxHits === "number" ? Math.max(0, Math.floor(o.maxHits)) : 32);
  const trigOf = (o) => !(o && o.ignoreTriggers === false);
  function hitOf(r, is2d) {
    if (!r) return null;
    const p = r.point, n = r.normal;
    return { entity: entityOf(r.entity), point: is2d ? new Vec2(p[0], p[1]) : new Vec3(p[0], p[1], p[2]),
             normal: is2d ? new Vec2(n[0], n[1]) : new Vec3(n[0], n[1], n[2]), distance: r.distance };
  }
  const is3dVec = (v) => (Array.isArray(v) ? v.length >= 3 : isObj(v) && v.z !== undefined && !(v instanceof Vec2));
  const physics = {
    // raycast(from, to, { mask, ignore, ignoreTriggers }): 2D when `from` is 2D, else 3D. Pass { ignore: this.entity }
    // when casting from a behaviour so the ray does not hit its own collider.
    raycast(from, to, o) {
      const is3d = is3dVec(from);
      if (!is3d) {
        const a = vecArr(from, 2, "physics.raycast(from, to) `from`"), b = vecArr(to, 2, "physics.raycast(from, to) `to`");
        return hitOf(N.raycast2d(a[0], a[1], b[0], b[1], maskOf(o), ignoreOf(o), trigOf(o)), true);
      }
      const a = vecArr(from, 3, "physics.raycast(from, to) `from`"), b = vecArr(to, 3, "physics.raycast(from, to) `to`");
      const d = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
      const len = Math.hypot(d[0], d[1], d[2]);
      if (len < 1e-6) return null;
      return hitOf(N.raycast3d(a[0], a[1], a[2], d[0] / len, d[1] / len, d[2] / len, len, maskOf(o), ignoreOf(o), trigOf(o)), false);
    },
    raycast3d(origin, dir, maxDistance = 1000, o) {
      const a = vecArr(origin, 3, "physics.raycast3d(origin, dir) `origin`"), d = vecArr(dir, 3, "physics.raycast3d(origin, dir) `dir`");
      return hitOf(N.raycast3d(a[0], a[1], a[2], d[0], d[1], d[2], maxDistance, maskOf(o), ignoreOf(o), trigOf(o)), false);
    },
    // raycast2dAll / raycast3dAll: every collider the ray crosses, nearest first (see api.json).
    raycast2dAll(from, to, o) {
      const a = vecArr(from, 2, "physics.raycast2dAll(from, to) `from`"), b = vecArr(to, 2, "physics.raycast2dAll(from, to) `to`");
      return N.raycast2dAll(a[0], a[1], b[0], b[1], maskOf(o), ignoreOf(o), trigOf(o), maxHitsOf(o)).map((r) => hitOf(r, true));
    },
    raycast3dAll(origin, dir, maxDistance = 1000, o) {
      const a = vecArr(origin, 3, "physics.raycast3dAll(origin, dir) `origin`"), d = vecArr(dir, 3, "physics.raycast3dAll(origin, dir) `dir`");
      return N.raycast3dAll(a[0], a[1], a[2], d[0], d[1], d[2], maxDistance, maskOf(o), ignoreOf(o), trigOf(o), maxHitsOf(o)).map((r) => hitOf(r, false));
    },
    // shapeCast(shape, from, to, { mask, ignore, ignoreTriggers }): sweeps a shape from `from` to `to` (2D when `from` is 2D, else 3D)
    // and returns the first collider it touches like raycast does ({ entity, point, normal, distance } | null). distance = how far the
    // CENTRE travels before contact. shape: { shape: "circle", radius } or { shape: "box", size: [w, h] } in 2D;
    // { shape: "sphere", radius } or { shape: "box", size: [x, y, z] } in 3D. Bad shapes throw an Error that explains the fix.
    shapeCast(shape, from, to, o) {
      if (!is3dVec(from)) {
        const a = vecArr(from, 2, "physics.shapeCast(shape, from, to) `from`"), b = vecArr(to, 2, "physics.shapeCast(shape, from, to) `to`");
        return hitOf(N.shapeCast2d(shape, a[0], a[1], b[0], b[1], maskOf(o), ignoreOf(o), trigOf(o)), true);
      }
      const a = vecArr(from, 3, "physics.shapeCast(shape, from, to) `from`"), b = vecArr(to, 3, "physics.shapeCast(shape, from, to) `to`");
      return hitOf(N.shapeCast3d(shape, a[0], a[1], a[2], b[0], b[1], b[2], maskOf(o), ignoreOf(o), trigOf(o)), false);
    },
    overlapCircle(c, r, o) { const v = vecArr(c, 2, "physics.overlapCircle(center, r) `center`"); return N.overlapCircle(v[0], v[1], r, maskOf(o)).map(entityOf); },
    overlapBox(r, o) { const q = rectArr(r, "physics.overlapBox(rect)"); return N.overlapBox(q[0], q[1], q[2], q[3], maskOf(o)).map(entityOf); },
    overlapSphere(c, r, o) { const v = vecArr(c, 3, "physics.overlapSphere(center, r) `center`"); return N.overlapSphere(v[0], v[1], v[2], r, maskOf(o)).map(entityOf); },
    applyImpulse(e, v) { const a = vecArr(v, 3, "physics.applyImpulse(entity, v)"); N.physicsApply(0, entityHandle(e, "applyImpulse"), a[0], a[1], a[2]); },
    applyForce(e, v) { const a = vecArr(v, 3, "physics.applyForce(entity, v)"); N.physicsApply(1, entityHandle(e, "applyForce"), a[0], a[1], a[2]); },
    applyForceAtPoint(e, force, point) { const f = vecArr(force, 3, "physics.applyForceAtPoint(entity, force, point)"); const p = vecArr(point, 3, "physics.applyForceAtPoint(entity, force, point)"); N.physicsForceAt(entityHandle(e, "applyForceAtPoint"), f[0], f[1], f[2], p[0], p[1], p[2]); },
    applyTorque(e, t) { const a = vecArr(t, 3, "physics.applyTorque(entity, torque)"); N.physicsApply(3, entityHandle(e, "applyTorque"), a[0], a[1], a[2]); },
    isSleeping(e) { return N.physicsSleeping(entityHandle(e, "isSleeping")); },
    setVelocity(e, v) { const a = vecArr(v, 3, "physics.setVelocity(entity, v)"); N.physicsApply(2, entityHandle(e, "setVelocity"), a[0], a[1], a[2]); },
    // moveCharacter(entity, delta): moves an entity that has a CharacterController3D by `delta` (metres, this frame's walk plus
    // your own gravity/jump) with collide-and-slide, step climbing and ground snapping. Returns the result of the move.
    moveCharacter(e, delta) {
      const d = vecArr(delta, 3, "physics.moveCharacter(entity, delta) `delta`");
      const r = N.moveCharacter(entityHandle(e, "moveCharacter"), d[0], d[1], d[2]);
      return { position: new Vec3(r.position[0], r.position[1], r.position[2]), moved: new Vec3(r.moved[0], r.moved[1], r.moved[2]),
               isGrounded: r.isGrounded, groundNormal: new Vec3(r.groundNormal[0], r.groundNormal[1], r.groundNormal[2]),
               ground: entityOf(r.ground), hitWall: r.hitWall, hitCeiling: r.hitCeiling };
    },
  };

  let pausedScale = null; // time.scale to restore on game.paused = false, null when not paused through game.paused
  const time = {
    get dt() { return N.timeInfo()[0]; },
    get fixedDt() { return N.timeInfo()[1]; },
    get elapsed() { return N.timeInfo()[2]; },
    get frame() { return N.timeInfo()[3]; },
    get scale() { return N.timeInfo()[4]; },
    set scale(v) {
      if (pausedScale !== null && v > 0) pausedScale = v; // paused: the new scale is what game.paused = false restores
      else { pausedScale = null; N.setTimeScale(v); }
    },
    get unscaledDt() { return N.timeInfo()[5]; },
    // Freezes (scale 0) or slows the game for `seconds` of REAL time: the hit-stop that makes an impact land. UI, audio and
    // runWhilePaused behaviours keep running, `time.scale` and `game.paused` do not change, and overlapping calls do not add
    // up (the longest wins; the strongest scale applies while they overlap). Shorter with the player's reduce motion on.
    hitStop(seconds, opts) { N.feelDo(null, feelAction("hitStop", { ...(opts ?? {}), duration: seconds }, "time.hitStop(seconds, opts)")); },
    // Real seconds left of the longest running hit-stop (0 = none).
    get hitStopRemaining() { return N.timeInfo()[6]; },
  };

  // The camera argument of a conversion: an Entity (or its id) naming one of the drawn cameras, or none (null for "the one
  // under the point, else the first").
  const cameraArg = (c, what) => (c === undefined || c === null ? null : entityHandle(c, what));
  // The camera entity a helper works on: the one given, the one under the point, or the first drawn.
  const cameraView = (what, cam, point) => {
    let e = cam === undefined || cam === null ? null : entityOf(entityHandle(cam, what));
    if (!e && point) e = camera.at(point);
    if (!e) e = camera.main;
    if (!e) throw new Error(`${what}: there is no camera in the scene (add an entity with a Camera component)`);
    const c = e.get("Camera");
    if (!c || c.projection !== "orthographic") throw new Error(`${what}: the camera '${e.id}' is not orthographic; these helpers are for 2D cameras`);
    const s = N.screenSize();
    const vp = c.viewport;
    const w = s[0] * vp.w, h = s[1] * vp.h;
    const ortho = c.orthoSize > 0 ? c.orthoSize : h / 2; // orthoSize 0 = one world unit per design pixel
    return { e, c, cx: s[0] * (vp.x + vp.w / 2), cy: s[1] * (vp.y + vp.h / 2), w, h, ppu: h / 2 / ortho };
  };
  const camera = {
    // The first camera drawn (lowest depth) among the active cameras with primary = true; null when there is none.
    get main() { return entityOf(N.cameraMain()); },
    // Every camera drawn, in draw order (ascending depth): one per player view in a split screen.
    get all() { return N.cameraAll().map(entityOf); },
    // Camera shake (docs/GAME_FEEL.md): adds `amount` (0..1) of trauma, which stacks up to opts.cap and dies out over
    // opts.duration seconds; the shake is trauma squared, so small bumps stay small. Only what is DRAWN moves: the camera's
    // Transform does not change, so a follow script never chases it. opts.camera = which camera (default camera.main).
    shake(amount = 0.4, opts) {
      const o = { ...(opts ?? {}) };
      const cam = o.camera;
      delete o.camera;
      N.feelDo(cam === undefined || cam === null ? null : entityHandle(cam, "camera.shake(amount, { camera })"),
        feelAction("shake", { ...o, amount }, "camera.shake(amount, opts)"));
    },
    // Transient screen effects (docs/rendering/RENDERING_SCREEN_EFFECTS.md): drawn by the camera's post-processing pass, on the
    // game clock, on every camera unless opts.camera names one. At most 16 are alive; the oldest goes when one more starts.
    // shockwave: an expanding ring that bends the picture; heatHaze: a rippling distortion over opts.region; radialBlur: a streak
    // pulse; flash: the screen in one colour that fades; fadeOut / fadeIn: to / from a colour (a fade out is held).
    shockwave(opts) { screenFx("shockwave", opts, "camera.shockwave(opts)"); },
    heatHaze(opts) { screenFx("heatHaze", opts, "camera.heatHaze(opts)"); },
    radialBlur(opts) { screenFx("radialBlur", opts, "camera.radialBlur(opts)"); },
    flash(opts) { screenFx("screenFlash", opts, "camera.flash(opts)"); },
    fadeOut(opts) { screenFx("fade", opts, "camera.fadeOut(opts)", { direction: "out" }); },
    fadeIn(opts) { screenFx("fade", opts, "camera.fadeIn(opts)", { direction: "in" }); },
    // The camera whose viewport contains the screen point (design pixels), else the first one. Null when no camera is active.
    at(v) { const a = vecArr(v, 2, "camera.at(v)"); return entityOf(N.cameraAt(a[0], a[1])); },
    // World point to design pixels, as seen by `cam` (default: the first camera drawn).
    worldToScreen(v, cam) {
      const a = vecArr(v, 3, "camera.worldToScreen(v)");
      const s = N.worldToScreen(a[0], a[1], a[2], cameraArg(cam, "camera.worldToScreen(v, camera)"));
      return new Vec2(s[0], s[1]);
    },
    // Design pixels to a world point. `depth` is the world z of a 2D view (default 0), or the distance along the ray of a
    // perspective view. `cam` defaults to the camera whose viewport contains the point; either argument may be the camera:
    // screenToWorld(v, cam) is screenToWorld(v, 0, cam).
    screenToWorld(v, depth = 0, cam) {
      const a = vecArr(v, 2, "camera.screenToWorld(v)");
      if (typeof depth !== "number") { cam = depth; depth = 0; }
      const w = N.screenToWorld(a[0], a[1], depth, cameraArg(cam, "camera.screenToWorld(v, camera)"));
      return new Vec3(w[0], w[1], w[2]);
    },
    // The ray under a screen point: where it starts and where it points, through `cam` (default: the camera under the point).
    screenRay(v, cam) {
      const a = vecArr(v, 2, "camera.screenRay(v)");
      const r = N.screenRay(a[0], a[1], cameraArg(cam, "camera.screenRay(v, camera)"));
      return { origin: new Vec3(r[0], r[1], r[2]), direction: new Vec3(r[3], r[4], r[5]) };
    },
    // --- the 2D strategy-camera helpers (an orthographic camera that is not rotated) ---
    // Pixels per world unit of a camera (how many design pixels one world unit covers): 1 at the pixel-perfect orthoSize 0.
    zoomOf(cam) { return cameraView("camera.zoomOf(camera)", cam).ppu; },
    // Sets the pixels per world unit: orthoSize = (the viewport's height in design pixels) / 2 / zoom.
    setZoom(zoom, cam) {
      if (!(zoom > 0) || !Number.isFinite(zoom)) throw new Error(`camera.setZoom(zoom): zoom must be a positive number but got ${inspect(zoom)}`);
      const v = cameraView("camera.setZoom(zoom, camera)", cam);
      v.c.orthoSize = v.h / 2 / zoom;
    },
    // orthoSize that shows `designHeight` design pixels of the screen at `zoom` pixels per world unit (default: the whole
    // screen height, zoom 1): designHeight / 2 / zoom.
    orthoSizeFor(zoom = 1, designHeight) {
      if (!(zoom > 0)) throw new Error(`camera.orthoSizeFor(zoom): zoom must be a positive number but got ${inspect(zoom)}`);
      return (designHeight === undefined ? N.screenSize()[1] : designHeight) / 2 / zoom;
    },
    // Multiplies the zoom by `factor` and moves the camera so the world point under the screen point stays under it.
    zoomAt(point, factor, opts = {}) {
      const p = vecArr(point, 2, "camera.zoomAt(screenPoint, factor)");
      if (!(factor > 0) || !Number.isFinite(factor)) throw new Error(`camera.zoomAt(screenPoint, factor): factor must be a positive number but got ${inspect(factor)}`);
      const v = cameraView("camera.zoomAt(screenPoint, factor)", opts.camera, p);
      let ppu = v.ppu * factor;
      if (opts.min !== undefined && ppu < opts.min) ppu = opts.min;
      if (opts.max !== undefined && ppu > opts.max) ppu = opts.max;
      const pos = v.e.position;
      const wx = pos.x + (p[0] - v.cx) / v.ppu, wy = pos.y - (p[1] - v.cy) / v.ppu;
      v.c.orthoSize = v.h / 2 / ppu;
      v.e.position = [wx - (p[0] - v.cx) / ppu, wy + (p[1] - v.cy) / ppu, pos.z];
      return ppu;
    },
    // Moves the camera so the world follows a screen movement (a drag): a delta of (+10, 0) shows what was 10 pixels to the left.
    panBy(delta, cam) {
      const d = vecArr(delta, 2, "camera.panBy(screenDelta)");
      const v = cameraView("camera.panBy(screenDelta, camera)", cam);
      const pos = v.e.position;
      v.e.position = [pos.x - d[0] / v.ppu, pos.y + d[1] / v.ppu, pos.z];
    },
    // Keeps the view inside the world rectangle (grown by `margin`); an axis where the view is wider than the rectangle is centred on it.
    clampTo(rect, opts = {}) {
      const r = rectArr(rect, "camera.clampTo(rect)");
      const v = cameraView("camera.clampTo(rect)", opts.camera);
      const m = opts.margin || 0;
      const hw = v.w / 2 / v.ppu, hh = v.h / 2 / v.ppu;
      const axis = (pos, lo, hi, half) => (lo + half > hi - half ? (lo + hi) / 2 : Math.min(Math.max(pos, lo + half), hi - half));
      const p = v.e.position;
      v.e.position = [axis(p.x, r[0] - m, r[0] + r[2] + m, hw), axis(p.y, r[1] - m, r[1] + r[3] + m, hh), p.z];
    },
  };

  const colorArg = (c) => (c === undefined ? [1, 1, 1, 1] : toFloats(c, "color", "debug color"));
  const debug = {
    line(a, b, c) { const p = vecArr(a, 3, "debug.line(a, b) `a`"), q = vecArr(b, 3, "debug.line(a, b) `b`"); N.debugDraw(0, p[0], p[1], p[2], q[0], q[1], q[2], colorArg(c)); },
    // rect(x, y, w, h, color) or rect({x, y, w, h}, color)
    rect(x, y, w, h, c) {
      if (isObj(x)) { const q = rectArr(x, "debug.rect(rect)"); N.debugDraw(1, q[0], q[1], q[2], q[3], colorArg(y), false); }
      else N.debugDraw(1, x, y, w, h, colorArg(c), false);
    },
    circle(center, r, c) { const p = vecArr(center, 2, "debug.circle(center, r) `center`"); N.debugDraw(2, p[0], p[1], r, colorArg(c), false); },
    text(pos, str, c) { const p = vecArr(pos, 2, "debug.text(pos, str) `pos`"); N.debugDraw(3, p[0], p[1], String(str), colorArg(c)); },
    box(center, size, c) { const p = vecArr(center, 3, "debug.box(center, size) `center`"), q = vecArr(size, 3, "debug.box(center, size) `size`", 1); N.debugDraw(4, p[0], p[1], p[2], q[0], q[1], q[2], colorArg(c)); },
    sphere(center, r, c) { const p = vecArr(center, 3, "debug.sphere(center, r) `center`"); N.debugDraw(5, p[0], p[1], p[2], r, colorArg(c)); },
    // bones(root?, color?): the Bone2D entities of `root` and everything under it (every bone of the scene without `root`).
    bones(root, c) {
      if (root !== undefined && root !== null && typeof root !== "object") throw new Error("debug.bones(root, color): `root` must be an entity (or omitted to draw every bone), not " + typeof root + ". Example: debug.bones(world.find(\"hip\"));");
      N.debugDraw(6, root === undefined || root === null ? null : root.$h, colorArg(c));
    },
  };

  // scene.preload / assets.preload / scene.load(path, props, {async: true}): a handle for a background load the engine
  // advances every frame (engine/runtime/src/background_loader.h; engine.cpp tick_background_loads -> preloadDeliver). The
  // numbers only change between frames, and a test or headless run takes a fixed share per frame, so a script sees the same
  // values on any machine.
  const preloadJobs = new Map();  // job id -> handle state
  class Preload {
    constructor(id, label) {
      this.$id = id;
      this.$label = label;
      this.$progress = 0; this.$done = false; this.$files = 0; this.$total = 1; this.$bytes = 0; this.$uploaded = 0;
      this.$error = ""; this.$cancelled = false;
      this.promise = new Promise((resolve, reject) => { this.$resolve = resolve; this.$reject = reject; });
      this.promise.catch(() => {});  // a script that only polls `done` is not reported for a failure it can read in `error`
    }
    /** How much of the work is done, 0..1. Never goes down; 1 once `done` without an error. */
    get progress() { return this.$progress; }
    /** True once everything is loaded, or the job failed (see `error`) or was cancelled (see `cancelled`). */
    get done() { return this.$done; }
    /** Items loaded so far: the scan of the scene (or the listed files) counts as one, then one per texture, model, font, sound or other file. */
    get files() { return this.$files; }
    /** Items in the job (1 until the scan is done, then the real count). */
    get total() { return this.$total; }
    /** Bytes read so far. */
    get bytes() { return this.$bytes; }
    /** Bytes uploaded to the GPU so far (textures and models). */
    get uploadedBytes() { return this.$uploaded; }
    /** Why the job failed, or "". */
    get error() { return this.$error; }
    /** True when the job was cancelled (cancel(), release(), or a newer scene load replaced an async one). */
    get cancelled() { return this.$cancelled; }
    /** Stops the job now: its Promise rejects with "cancelled" and the files it read ahead are dropped. An async scene load does not switch, also in the frame its files were ready. */
    cancel() { this.$stop("cancelled"); }
    /** Gives the files read ahead back: stops a job still running (like cancel()), or drops a finished job's files now. */
    release() { this.$stop("released before it finished"); }
    $stop(why) {
      N.preloadRelease(this.$id);
      preloadJobs.delete(this.$id);
      if (!this.$done) { this.$done = true; this.$cancelled = true; this.$error = why; this.$reject(new Error(`${this.$label}: ${why}`)); }
    }
  }
  function preloadStart(kind, arg, label, props) {
    const r = N.preloadStart(kind, arg, props);
    if (r.mistake) {
      const e = new Error(r.mistake.message);
      e.hint = r.mistake.hint || "";
      throw e;
    }
    const h = new Preload(r.id, label);
    preloadJobs.set(r.id, h);
    return h;
  }
  function preloadDeliver(updates) {
    for (const u of updates) {
      const h = preloadJobs.get(u.id);
      if (!h) continue;
      h.$total = u.total;
      h.$progress = Math.max(h.$progress, u.total > 0 ? Math.min(1, u.done / u.total) : 1);
      h.$files = u.done; h.$bytes = u.bytes; h.$uploaded = u.uploadedBytes || 0;
      if (!u.finished) continue;
      preloadJobs.delete(u.id);
      h.$done = true;
      if (u.cancelled) {
        h.$cancelled = true;
        h.$error = u.error || "cancelled";
        const e = new Error(`${h.$label}: ${h.$error}` + (u.hint ? ` (hint: ${u.hint})` : ""));
        e.hint = u.hint || "";
        h.$reject(e);
      } else if (u.error) {
        h.$error = u.error;
        const e = new Error(`${h.$label} failed: ${u.error}` + (u.hint ? ` (hint: ${u.hint})` : ""));
        e.hint = u.hint || "";
        h.$reject(e);
      } else {
        h.$progress = 1;
        h.$resolve({ files: h.$files, bytes: h.$bytes, uploadedBytes: h.$uploaded });
      }
    }
  }
  function preloadReset() { preloadJobs.clear(); }

  // tilemap.generate: a level made from an example (Wave Function Collapse) while the game runs. The engine command
  // tilemap.generate_start checks the arguments at once, then dispatch_platform calls generateTick every frame
  // (script_system.cpp) and each job does a bounded amount of work through tilemap.generate_step: a fixed number of work units per
  // frame in tests and headless runs (so the frames it takes never depend on the machine), as many as fit in a few ms in a game
  // with a window. The level does not depend on how the work is cut. A generation belongs to the scene that started it: a scene
  // load rejects it, and a result is placed only while that scene is still the current one.
  const generateJobs = new Map();  // job id -> handle
  // level.assemble (below) is stepped by the same generateTick: its jobs are another id space (level.assemble_start), kept apart.
  const assembleJobs = new Map();  // job id -> LevelAssembly
  const activeGenerations = () => generateJobs.size + assembleJobs.size;
  class TilemapGeneration {
    constructor(id, info, label, sceneGen, place) {
      this.$id = id; this.$label = label; this.$gen = sceneGen; this.$place = place;
      this.$progress = 0; this.$done = false; this.$error = ""; this.$hint = ""; this.$result = null;
      this.$attempts = 0; this.$work = 0; this.$preview = null;
      this.$info = info;
      this.promise = new Promise((resolve, reject) => { this.$resolve = resolve; this.$reject = reject; });
      this.promise.catch(() => {});  // a script that only polls `done` is not reported for a failure it can read in `error`
    }
    /** How much of the level is decided, 0..1 (cells decided in the attempt that is running). Never goes down; 1 when `done` and it worked. */
    get progress() { return this.$progress; }
    /** True once the level is ready (see `result`) or the generation failed (see `error`). */
    get done() { return this.$done; }
    /** Why it failed, or "". */
    get error() { return this.$error; }
    /** How to fix `error`, or "". */
    get hint() { return this.$hint; }
    /** What tilemap.generate returns (rows, legend, counts, stats...; `placed` has the scene.place_ascii report when `place` was given; a classic method adds method, options, attempt, rooms, doors, links and deadEnds), or null until done. */
    get result() { return this.$result; }
    /** Attempts started so far (a dead end restarts with the next derived seed). */
    get attempts() { return this.$attempts; }
    /** Units of work done so far (the same unit as stats.work, counted the same on every machine). */
    get work() { return this.$work; }
    /** Classic methods (`method` "rooms", "caves", "walk", "maze") with `preview: true`: the level as the generator has it now, as the rows of the final level (an array of strings, row 0 on top), or null before the first one and for the wfc method. Updated every frame until `done`. */
    get preview() { return this.$preview; }
    /** Classic methods, once `done`: [{id, x, y, w, h, cells}] in cell coordinates (column x, row y from the top-left; tilemap.cell_to_world gives the world position). An empty array for the wfc method and before the level is ready. */
    get rooms() { return this.$result && this.$result.rooms ? this.$result.rooms : []; }
    /** Classic methods, once `done`: [{x, y, roomA, roomB}], the cells where a corridor enters a room as a door (rooms with `doors: true`). */
    get doors() { return this.$result && this.$result.doors ? this.$result.doors : []; }
    /** Classic methods, once `done`: [{roomA, roomB, loop}], the rooms a corridor joins (`loop` true for a link beyond the tree of rooms). */
    get links() { return this.$result && this.$result.links ? this.$result.links : []; }
    /** Classic methods, once `done`: [{x, y}], the floor cells at the end of a dead-end corridor (good places for a treasure). */
    get deadEnds() { return this.$result && this.$result.deadEnds ? this.$result.deadEnds : []; }
    /** Stops a generation that is still running and frees its memory; the Promise rejects. */
    cancel() {
      if (this.$done) return;
      generateFail(this, { message: "cancelled before it finished", hint: "" }, true);
    }
  }
  function generateFail(h, err, cancelNative) {
    generateJobs.delete(h.$id);
    if (cancelNative) N.callCommand("tilemap.generate_cancel", { job: h.$id });
    N.generateActive(activeGenerations());
    h.$done = true;
    h.$error = err.message || "unknown error"; h.$hint = err.hint || "";
    const e = new Error(`${h.$label} failed: ${h.$error}` + (h.$hint ? ` (hint: ${h.$hint})` : ""));
    e.code = err.code; e.hint = h.$hint;
    h.$reject(e);
  }
  function generateFinish(h, result) {
    generateJobs.delete(h.$id);
    N.generateActive(activeGenerations());
    if (h.$place) {
      if (N.sceneGeneration() !== h.$gen) return generateFail(h, { message: "the scene that asked for this level is no longer the current one, so its objects were not placed", hint: "Start the generation again in the new scene." }, false);
      const args = Object.assign({}, h.$place, { rows: result.rows, legend: result.legend });
      // scene.place_ascii is the running-world half of scene.import_ascii: it never writes a file, so a game script (read + state) may place a level.
      const r = N.callCommand("scene.place_ascii", plain(args));
      if (!r.ok) {
        const err = r.error || {};
        return generateFail(h, { message: `placing the level with scene.place_ascii failed: ${err.message || "unknown error"}`, hint: err.hint, code: err.code }, false);
      }
      result.placed = r.result;
    }
    h.$done = true; h.$progress = 1; h.$result = result;
    h.$resolve(result);
  }
  // The work of all live generations in one frame: the budget is shared (each job gets an equal part), so eight jobs cost a frame
  // what one does. Without a time budget (tests, headless) it is a fixed number of work units, kFrameWork of wfc_commands.cpp, shared too.
  const GENERATE_FRAME_WORK = 500000;
  function generateTick(budgetMs) {
    const live = Array.from(generateJobs);
    const liveAssemblies = Array.from(assembleJobs);
    const share = Math.max(1, live.length + liveAssemblies.length);
    for (const [id, h] of live) {
      if (N.sceneGeneration() !== h.$gen) { generateFail(h, { message: "the scene was unloaded before the level was finished", hint: "Start the generation again in the new scene." }, true); continue; }
      const args = { job: id };
      if (budgetMs > 0) args.budgetMs = budgetMs / share;
      else args.work = Math.max(1, Math.floor(GENERATE_FRAME_WORK / share));
      const r = N.callCommand("tilemap.generate_step", args);
      if (!r.ok) { generateFail(h, r.error || {}, false); continue; }
      const st = r.result;
      h.$progress = Math.max(h.$progress, st.progress); h.$attempts = st.attempts; h.$work = st.work;
      if (st.rows) h.$preview = st.rows;
      if (st.done) generateFinish(h, st.result);
    }
    for (const [id, h] of liveAssemblies) {
      if (h.$done) continue;  // a handle that a script cancelled from a callback of this very tick is not stepped
      if (N.sceneGeneration() !== h.$gen) { assembleFail(h, { message: "the scene was unloaded before the level was finished, so no piece was created", hint: "Start the assembly again in the new scene." }, true); continue; }
      const args = { job: id };
      if (budgetMs > 0) args.budgetMs = budgetMs / share;
      else args.work = Math.max(1, Math.floor(ASSEMBLE_FRAME_WORK / share));
      if (h.$wantPreview) args.preview = true;
      const r = N.callCommand("level.assemble_step", args);
      if (!r.ok) { assembleFail(h, r.error || {}, false); continue; }
      const st = r.result;
      h.$progress = Math.max(h.$progress, st.progress); h.$work = st.work;
      if (st.done) { assembleFinish(h, st.result); continue; }
      h.$pieces = st.pieces;
      if (st.level) h.$preview = st.level;
    }
  }
  function generateReset() {
    for (const h of Array.from(generateJobs.values())) generateFail(h, { message: "the scene was unloaded before the level was finished", hint: "Start the generation again in the new scene." }, true);
    for (const h of Array.from(assembleJobs.values())) assembleFail(h, { message: "the scene was unloaded before the level was finished, so no piece was created", hint: "Start the assembly again in the new scene." }, true);
  }
  // level.assemble: a level built from the developer's own prefabs (rooms, corridors, junctions) while the game runs. The command
  // level.assemble_start checks the arguments and measures the prefabs at once, generateTick then advances the job every frame
  // through level.assemble_step (a fixed number of work units per frame without a window, a few ms with one), and the last step
  // creates the entities. Like a generation, an assembly belongs to the scene that started it.
  const ASSEMBLE_FRAME_WORK = 20000;
  class LevelAssembly {
    constructor(id, info, label, sceneGen, wantPreview) {
      this.$id = id; this.$label = label; this.$gen = sceneGen; this.$wantPreview = wantPreview;
      this.$progress = 0; this.$done = false; this.$error = ""; this.$hint = ""; this.$result = null;
      this.$work = 0; this.$pieces = 0; this.$preview = null; this.$info = info;
      this.promise = new Promise((resolve, reject) => { this.$resolve = resolve; this.$reject = reject; });
      this.promise.catch(() => {});  // a script that only polls `done` is not reported for a failure it can read in `error`
    }
    /** How far the assembler is, 0..1. Never goes down; 1 when `done` and it worked. */
    get progress() { return this.$progress; }
    /** True once the level is built (see `result`) or the assembly failed or was cancelled (see `error`). */
    get done() { return this.$done; }
    /** Why it failed, or "". */
    get error() { return this.$error; }
    /** How to fix `error`, or "". */
    get hint() { return this.$hint; }
    /** What level.assemble returns (pieces with their entity ids, connections, open, items, mainPath, proof, stats...), or null until done. */
    get result() { return this.$result; }
    /** Units of work done so far (the same unit as stats.work, counted the same on every machine). */
    get work() { return this.$work; }
    /** Pieces placed so far in the attempt that is running (it can fall when an attempt restarts); 0 once done: read `result.pieces`. */
    get pieces() { return this.$pieces; }
    /** With `preview: true`: the level as the assembler has it now, {pieces, connections, open} (no entities yet), updated every frame until `done`; null before the first one. */
    get preview() { return this.$preview; }
    /** Stops an assembly that is still running; nothing is created and the Promise rejects. */
    cancel() {
      if (this.$done) return;
      assembleFail(this, { message: "cancelled before it finished, so no piece was created", hint: "" }, true);
    }
  }
  function assembleFail(h, err, cancelNative) {
    assembleJobs.delete(h.$id);
    if (cancelNative) N.callCommand("level.assemble_cancel", { job: h.$id });
    N.generateActive(activeGenerations());
    h.$done = true; h.$pieces = 0;
    h.$error = err.message || "unknown error"; h.$hint = err.hint || "";
    const e = new Error(`${h.$label} failed: ${h.$error}` + (h.$hint ? ` (hint: ${h.$hint})` : ""));
    e.code = err.code; e.hint = h.$hint;
    h.$reject(e);
  }
  function assembleFinish(h, result) {
    assembleJobs.delete(h.$id);
    N.generateActive(activeGenerations());
    h.$done = true; h.$progress = 1; h.$pieces = 0; h.$result = result;
    h.$resolve(result);
  }
  const levelApi = {
    assemble(options) {
      if (options === null || typeof options !== "object" || Array.isArray(options)) {
        throw new Error(`level.assemble(options) expects an object such as { pieces: [{ prefab: "prefabs/room.prefab.json", start: true }, { prefab: "prefabs/hall.prefab.json", passage: true }], count: { min: 6, max: 10 }, seed: 7 }, got ${inspect(options)}`);
      }
      const args = Object.assign({}, options);
      let wantPreview = false;
      if (args.preview !== undefined) {
        if (typeof args.preview !== "boolean") throw new Error(`level.assemble: \`preview\` must be true or false, got ${inspect(args.preview)}`);
        wantPreview = args.preview;
        delete args.preview;
      }
      if (args.parent instanceof Entity) args.parent = args.parent.id;
      const r = N.callCommand("level.assemble_start", plain(args));
      if (!r.ok) {
        const err = r.error || {};
        const e = new Error(`level.assemble failed: ${err.message || "unknown error"}` + (err.hint ? ` (hint: ${err.hint})` : ""));
        e.code = err.code; e.hint = err.hint;
        throw e;
      }
      const info = r.result;
      const h = new LevelAssembly(info.job, info, `level.assemble(${info.kinds} kinds of piece, seed ${info.seed})`, N.sceneGeneration(), wantPreview);
      assembleJobs.set(info.job, h);
      N.generateActive(activeGenerations());
      return h;
    },
  };
  const tilemapApi = {
    generate(options) {
      if (options === null || typeof options !== "object" || Array.isArray(options)) {
        throw new Error(`tilemap.generate(options) expects an object such as { sample: ["#####", "#...#", "#####"], legend: { "#": 0 }, size: [32, 20], seed: 7 } or { method: "rooms", legend: { wall: 0, floor: 1 }, size: [48, 32], seed: 7 }, got ${inspect(options)}`);
      }
      const args = Object.assign({}, options);
      let place = null;
      if (args.place !== undefined) {
        const p = args.place;
        delete args.place;
        if (p === true) place = {};
        else if (p !== null && typeof p === "object" && !Array.isArray(p) && !(p instanceof Entity)) place = Object.assign({}, p);
        else if (p !== false) throw new Error(`tilemap.generate: \`place\` must be true or an object with the options of scene.place_ascii (entity, tilemap, position, anchor, replace), got ${inspect(p)}`);
        if (place) {
          // Checked now: a mistake found by scene.place_ascii would only show after the whole generation, and lose its result.
          const allowed = ["entity", "tilemap", "position", "anchor", "replace"];
          for (const k of Object.keys(place)) {
            if (allowed.includes(k) || ["rows", "legend", "legendFrom", "path", "from", "save", "dryRun"].includes(k)) continue;
            const sug = closest(k, allowed);
            throw new Error(`tilemap.generate: \`place.${k}\` is not an option of \`place\`.${sug ? ` Did you mean \`${sug}\`?` : ""} Allowed: ${allowed.join(", ")}.`);
          }
          const placeBad = (k, want) => { throw new Error(`tilemap.generate: \`place.${k}\` must be ${want}, got ${inspect(place[k])}`); };
          if (place.entity !== undefined && (typeof place.entity !== "string" || place.entity === "")) placeBad("entity", "the id of the Tilemap entity (a non-empty string)");
          if (place.tilemap !== undefined && (place.tilemap === null || typeof place.tilemap !== "object" || Array.isArray(place.tilemap))) placeBad("tilemap", "an object with the Tilemap fields (tileSize, tileset...)");
          if (place.position !== undefined && !(Array.isArray(place.position) && (place.position.length === 2 || place.position.length === 3) && place.position.every((n) => typeof n === "number" && Number.isFinite(n)))) placeBad("position", "an array of 2 or 3 finite numbers such as [0, 0]");
          if (place.anchor !== undefined && !["top-left", "bottom-left", "center"].includes(place.anchor)) {
            const sug = typeof place.anchor === "string" ? closest(place.anchor, ["top-left", "bottom-left", "center"]) : "";
            throw new Error(`tilemap.generate: \`place.anchor\` must be "top-left", "bottom-left" or "center", got ${inspect(place.anchor)}.${sug ? ` Did you mean "${sug}"?` : ""}`);
          }
          if (place.replace !== undefined && typeof place.replace !== "boolean") placeBad("replace", "true or false");
          for (const k of ["rows", "legend", "legendFrom", "path", "from", "save", "dryRun"]) {
            if (k in place) throw new Error(`tilemap.generate: \`place.${k}\` is not allowed: the generated rows and legend are what is placed (put the sample's legend in \`legend\`), and the level is placed in the running scene, never saved to a file. Allowed: entity, tilemap, position, anchor, replace.`);
          }
          if (args.into !== undefined) throw new Error("tilemap.generate: give `place` or `into`, not both. `place` creates or updates the Tilemap entity itself (with the objects of the sample); `into` only writes the tiles of an entity that exists.");
          args.rows = true;
        }
      }
      for (const key of ["sample", "into"]) {
        if (args[key] instanceof Entity) args[key] = args[key].id;
      }
      const r = N.callCommand("tilemap.generate_start", plain(args));
      if (!r.ok) {
        const err = r.error || {};
        const e = new Error(`tilemap.generate failed: ${err.message || "unknown error"}` + (err.hint ? ` (hint: ${err.hint})` : ""));
        e.code = err.code; e.hint = err.hint;
        throw e;
      }
      const info = r.result;
      const h = new TilemapGeneration(info.job, info, `tilemap.generate(${info.width} x ${info.height}, seed ${info.seed})`, N.sceneGeneration(), place);
      generateJobs.set(info.job, h);
      N.generateActive(activeGenerations());
      return h;
    },
  };

  const scene = {
    preload(path) {
      if (typeof path !== "string" || path === "") throw new Error(`scene.preload(path) expects a scene path such as "scenes/level1.scene.json", got ${inspect(path)}`);
      return preloadStart(0, path, `scene.preload(${JSON.stringify(path)})`);
    },
    // load(path, props?, options?): props is a plain object the new scene's scripts read with game.sceneProps() from their
    // first start(). options.async: true reads the scene's files in the background first and switches at the end of the
    // frame they are ready (a frame never waits for a file); it returns the load's handle (progress, done, cancel(), promise).
    load(path, props, options) {
      if (options !== undefined && options !== null) {
        if (typeof options !== "object" || Array.isArray(options)) throw new Error(`scene.load(path, props, options): \`options\` must be an object such as {async: true}, got ${inspect(options)}`);
        for (const k of Object.keys(options)) {
          if (k === "async") continue;
          const sug = closest(k, ["async"]);
          throw new Error(`scene.load: \`options.${k}\` is not an option.${sug ? ` Did you mean \`${sug}\`?` : ""} Allowed: async.`);
        }
        if (options.async !== undefined && typeof options.async !== "boolean") throw new Error(`scene.load: \`options.async\` must be true or false, got ${inspect(options.async)}`);
        if (options.async) {
          if (typeof path !== "string" || path === "") throw new Error(`scene.load(path, props, {async: true}) expects a scene path such as "scenes/level1.scene.json", got ${inspect(path)}`);
          if (props !== undefined && props !== null && (typeof props !== "object" || Array.isArray(props))) throw new Error(`scene.load(path, props, {async: true}): \`props\` must be a plain object (or null), got ${inspect(props)}`);
          return preloadStart(2, path, `scene.load(${JSON.stringify(path)}, {async: true})`, props === undefined || props === null ? undefined : plain(props));
        }
      }
      N.requestScene(path, props);
    },
    reload() { N.requestScene(""); },
    get current() { return N.scenePath(); },
    get generation() { return N.sceneGeneration(); },
  };

  // ============================================================================================== net (multiplayer)
  // The session is the engine's (fa/runtime/replication.h): here are who may call what, the handlers and the events.
  // Offline and on the server a call for the server runs at once, so one code base plays alone, hosted and joined.
  const NET_ROLES = ["off", "server", "client"];
  const NET_EVENTS = ["netJoined", "netLeft", "netReconnecting", "netReconnected", "netHost", "netSpawn", "netDespawn", "netOwner", "netDisconnected", "netRoom", "netLobby", "netLobbyChat", "netLobbyLeft", "netLobbyStarted", "netInvite", "netStart", "netSample", "netCommand", "netLagging", "netDesync"];
  const RUNS_ON = ["everywhere", "server", "owner"];
  const CALL_FROM = ["server", "owner", "any"];
  const CALL_TO = ["server", "owner", "all"];
  const netCallSpecs = new WeakMap();  // behaviour class -> Map(name -> spec), from its `static calls`
  let netJoinWait = null;  // { resolve, reject } of the net.join that has no answer yet
  let netDiscoverWait = null;  // resolve of the net.discover that is still listening
  const netLobbyWaits = new Map();  // id -> { what, resolve, reject } of the lobby requests with no answer yet
  let netLobbyNext = 1;
  const netUnhandled = new Set();  // names of arrived calls that nothing here handles, warned about once each
  const netRole = () => N.netRole();  // 0 off, 1 server, 2 client
  const suggest = (word, choices) => { const s = closest(String(word), choices); return s ? ` (did you mean '${s}'?)` : ""; };
  function netOptions(o, keys, what) {
    if (o === undefined || o === null) return {};
    if (!isObj(o) || Array.isArray(o)) throw new Error(`${what} takes an object { ${keys.join(", ")} }, but got ${inspect(o)}`);
    for (const k of Object.keys(o))
      if (!keys.includes(k)) throw new Error(`${what}: unknown option '${k}'${suggest(k, keys)}; use ${keys.join(", ")}`);
    return o;
  }
  function netRequest(what, op, args, h) {
    const r = N.netRequest(op, args, h);
    if (r.mistake) {
      const { message, hint } = r.mistake;  // a command's own errors already start with its name
      const text = message.startsWith(`${what}:`) ? message : `${what}: ${message}`;
      const e = new Error(text + (hint ? ` (hint: ${hint})` : ""));
      e.hint = r.mistake.hint || "";
      throw e;
    }
    return r.ok;
  }
  function netSpecOf(options, what) {
    const o = netOptions(options, ["from", "perSecond", "maxBytes", "reliable"], what);
    const spec = { from: o.from ?? "server", perSecond: o.perSecond ?? 20, maxBytes: o.maxBytes ?? 8192, reliable: o.reliable ?? true };
    if (!CALL_FROM.includes(spec.from))
      throw new Error(`${what}.from is "server" (default), "owner" or "any", but got ${inspect(spec.from)}${suggest(spec.from, CALL_FROM)}`);
    if (!(typeof spec.perSecond === "number" && spec.perSecond > 0 && spec.perSecond <= 1000))
      throw new Error(`${what}.perSecond is a number of calls a second above 0 and at most 1000, but got ${inspect(spec.perSecond)}`);
    if (!(Number.isInteger(spec.maxBytes) && spec.maxBytes >= 2 && spec.maxBytes <= 65536))
      throw new Error(`${what}.maxBytes is a whole number from 2 to 65536, but got ${inspect(spec.maxBytes)}`);
    if (typeof spec.reliable !== "boolean") throw new Error(`${what}.reliable is true or false, but got ${inspect(spec.reliable)}`);
    return Object.freeze(spec);
  }
  function classCalls(Cls) {
    let map = netCallSpecs.get(Cls);
    if (map) return map;
    map = new Map();
    const calls = Cls.calls;
    if (calls !== undefined) {
      if (!isObj(calls) || Array.isArray(calls))
        throw new Error(`class ${Cls.name}: static calls is an object { name: { from, perSecond, maxBytes, reliable } }, but got ${inspect(calls)}`);
      for (const name of Object.keys(calls)) {
        if (name.length < 1 || name.length > 64) throw new Error(`class ${Cls.name}: a call's name has 1 to 64 characters, not '${name}'`);
        map.set(name, netSpecOf(calls[name], `class ${Cls.name}: static calls.${name}`));
      }
    }
    netCallSpecs.set(Cls, map);
    return map;
  }
  // `static runsOn` and `static calls` of a class, against one instance.
  function netClassCheck(Cls, inst) {
    const where = Cls.runsOn;
    if (where !== undefined && !RUNS_ON.includes(where))
      throw new Error(`class ${Cls.name}: static runsOn is "everywhere" (default), "server" or "owner", but got ${inspect(where)}${suggest(where, RUNS_ON)}`);
    for (const name of classCalls(Cls).keys())
      if (typeof inst[name] !== "function")
        throw new Error(`class ${Cls.name}: static calls declares '${name}', but the class has no method ${name}(args, { from, entity })`);
  }
  const netListener = (name) => {
    for (const l of listeners.get("net:" + name) ?? [])
      if (!l.dead && !(l.owner !== null && N.pendingDestroy(l.owner))) return l;
    return null;
  };
  // Who handles `name`: the behaviour of the entity when its class declares it, else what net.on registered.
  function netLookup(name, h) {
    if (h !== null) {
      const b = N.behaviour(h);
      const spec = b ? classCalls(b.constructor).get(name) : undefined;
      if (spec) return { spec, behaviour: b, listener: null };
    }
    const listener = netListener(name);
    return listener ? { spec: listener.spec, behaviour: listener.behaviour, listener } : null;
  }
  function netGuarded(label, entityId, behaviour, fn) {
    const previous = running.of;
    running.of = liveBehaviour(behaviour);
    N.guardBegin(label, 2.0);
    try {
      const r = fn();
      if (r && typeof r.then === "function") r.then(undefined, (e) => N.reportError(e, entityId, label));
    } catch (e) { N.reportError(e, entityId, label); }
    N.guardEnd();
    running.of = previous;
  }
  // Runs the one handler of a call here. `from` is the peer that sent it, 0 for the server or this machine itself.
  function netRun(name, args, from, h) {
    const found = netLookup(name, h);
    if (!found) {
      if (!netUnhandled.has(name)) N.log(3, `net: the call '${name}' came from peer ${from}, but nothing here handles it`);
      netUnhandled.add(name);
      return;
    }
    // The engine checked the caller when the call came; an earlier one of this step may have changed who may.
    if (from !== 0 && found.spec.from !== "any" && !(found.spec.from === "owner" && h !== null && N.netOwner(h) === from)) return;
    const info = Object.freeze({ from, entity: entityOf(h) });
    netGuarded(`call '${name}'`, h === null ? "" : N.idOf(h), found.behaviour,
      () => (found.listener ? found.listener.fn(args, info) : found.behaviour[name](args, info)));
  }
  function netCall(what, name, args, options, h) {
    if (typeof name !== "string" || !name) throw new Error(`${what}(name, args): the call's name is a string, e.g. ${what}("fire", { x: 1 }), but got ${inspect(name)}`);
    const to = options.to ?? "server";
    if (!(typeof to === "string" ? CALL_TO.includes(to) : Number.isInteger(to) && to > 0))
      throw new Error(`${what}("${name}", args, { to }): to is "server" (default), "owner", "all" or the number of a peer (net.peers), but got ${inspect(to)}${typeof to === "string" ? suggest(to, CALL_TO) : ""}`);
    const found = netLookup(name, h);
    if (!found) {
      const b = h === null ? null : N.behaviour(h);
      const known = b ? [...classCalls(b.constructor).keys()] : [];
      for (const [key, set] of listeners) if (key.startsWith("net:") && set.size) known.push(key.slice(4));
      throw new Error(`${what}("${name}"): nothing declares a call '${name}'${suggest(name, known)}. ` +
        `Every machine that calls or handles it declares it: on the entity's behaviour, static calls = { ${name}: { from: "owner" } }, or with net.on("${name}", options, handler)` +
        (known.length ? `. Declared: ${known.join(", ")}` : ""));
    }
    const reliable = options.reliable ?? found.spec.reliable;
    if (typeof reliable !== "boolean") throw new Error(`${what}("${name}"): reliable is true or false, but got ${inspect(reliable)}`);
    // The same plain JSON a remote machine gets, so that a handler sees no difference.
    let data = null;
    if (args !== undefined) {
      try { data = JSON.parse(JSON.stringify(plain(args)) ?? "null"); }
      catch (e) { throw new Error(`${what}("${name}"): the arguments have to be plain JSON (${e.message})`); }
    }
    const role = netRole();
    const request = (target) => netRequest(what, "call", { name, args: data, to: target, reliable }, h);
    if (role === 2) {
      if (to !== "server") throw new Error(`${what}("${name}"): a client can only call the server (to: "server"), which calls the others`);
      if (found.spec.from === "server")
        throw new Error(`${what}("${name}"): only the server may call '${name}' (from: "server", the default). Declare it with from: "owner" or "any" if a client may`);
      if (found.spec.from === "owner" && (h === null || !N.netOwns(h)))
        throw new Error(`${what}("${name}"): only the peer that owns the entity may call '${name}' (from: "owner"), and this machine does not own ${h === null ? "one: pass the entity" : "it (this.isMine)"}`);
      request("server");
      return;
    }
    if (to === "server") return netRun(name, data, 0, h);
    if (to === "all") {
      if (role === 1) request("all");
      return netRun(name, data, 0, h);
    }
    if (to === "owner") {
      if (h === null) throw new Error(`${what}("${name}", args, { to: "owner" }) needs an entity: the call goes to whoever owns it`);
      if (role === 0 || N.netOwns(h)) return netRun(name, data, 0, h);
    }
    request(to);
  }
  function netEmit(name, data) { emitToListeners("app." + name, Object.freeze(data), null); }
  function netHook(h, hook, args) {
    if (h === null) return;
    const b = N.behaviour(h);
    if (!b || typeof b[hook] !== "function" || N.pendingDestroy(h)) return;
    netGuarded(hook, N.idOf(h), b, () => b[hook](...args));
  }
  function netJoinFailed(why) {
    const wait = netJoinWait;
    netJoinWait = null;
    if (wait) wait.reject(new Error(`net.join: ${why}`));
  }
  // A lobby request: a Promise of what the server answers.
  function netLobbyAsk(what, method, args) {
    const id = netLobbyNext++;
    netRequest(what, "lobby", { method, id, args: plain(args) }, null);
    return new Promise((resolve, reject) => { netLobbyWaits.set(id, { what, resolve, reject }); });
  }
  function netLobbyReply(id, reply) {
    const wait = netLobbyWaits.get(id);
    if (!wait) return;
    netLobbyWaits.delete(id);
    const { op, rid, ...answer } = reply;
    if (op === "ok") return wait.resolve(Object.freeze(answer));
    const e = new Error(`${wait.what}: ${answer.message}` + (answer.hint ? ` (hint: ${answer.hint})` : ""));
    e.code = answer.code;
    e.hint = answer.hint || "";
    wait.reject(e);
  }
  const lobby = {
    create(options) {
      return netLobbyAsk("net.lobby.create", "create",
        netOptions(options, ["name", "maxPlayers", "public", "data", "player", "memberData", "server", "token"], "net.lobby.create"));
    },
    list(options) { return netLobbyAsk("net.lobby.list", "list", netOptions(options, ["filter", "limit", "server"], "net.lobby.list")); },
    join(target, options) {
      const o = netOptions(options, ["player", "memberData", "server"], "net.lobby.join");
      if (target !== null && typeof target === "object") target = target.invite; // a netInvite event
      const key = typeof target === "number" ? "id" : /^(lobby:|\+connect_lobby )/.test(target) ? "invite" : "code";
      return netLobbyAsk("net.lobby.join", "join", { ...o, [key]: target });
    },
    invite(friend) { return netLobbyAsk("net.lobby.invite", "invite", friend === undefined ? {} : { friend }); },
    leave() { return netLobbyAsk("net.lobby.leave", "leave", {}); },
    setData(changes) { return netLobbyAsk("net.lobby.set_data", "set_data", netOptions(changes, ["data", "name", "public"], "net.lobby.setData")); },
    setMember(changes) { return netLobbyAsk("net.lobby.set_member", "set_member", netOptions(changes, ["name", "data", "ready"], "net.lobby.setMember")); },
    setReady(ready = true) { return netLobbyAsk("net.lobby.set_ready", "set_ready", { ready }); },
    kick(member) { return netLobbyAsk("net.lobby.kick", "kick", { member }); },
    chat(text) { return netLobbyAsk("net.lobby.chat", "chat", { text }); },
    start(options) {
      return netLobbyAsk("net.lobby.start", "start", netOptions(options, ["relay", "token", "code", "port", "address", "advertise", "radius", "grabReach", "rigMaxSpeed", "rigMaxReach", "maxPeers", "kilobytesPerSecond", "sendRate", "reconnectSeconds"], "net.lobby.start"));
    },
    info() { return netRequest("net.lobby.info", "lobby", { method: "info" }, null); },
  };
  // What the session brought since the last time, in order (the engine calls this; see ScriptSystem::deliver_net).
  function netDeliver(list) {
    const running = netRole() !== 0;
    for (const item of list) {
      const h = item.entity ?? null;
      if (item.k === "call" && running && netRole() === 0) continue;  // a handler of this batch left the session
      if (item.k === "call" && h !== null && N.pendingDestroy(h)) continue;  // an earlier call of this batch destroyed it
      if (item.k === "call") netRun(item.name, item.args, item.from, h);
      else if (item.k === "replicated") netHook(h, "onReplicated", [Object.freeze(item.fields)]);
      else if (item.k === "lobbyReply") netLobbyReply(item.id, item.reply);
      else if (item.type === "lobby") netEmit("netLobby", { lobby: item.lobby, you: item.you });
      else if (item.type === "invite") netEmit("netInvite", item.from === undefined ? { invite: item.invite } : { invite: item.invite, from: item.from });
      else if (item.type === "lobbyChat") netEmit("netLobbyChat", { from: item.from, name: item.name, text: item.text });
      else if (item.type === "lobbyLeft") netEmit("netLobbyLeft", { reason: item.reason });
      else if (item.type === "lobbyStarted") netEmit("netLobbyStarted", item.error === undefined ? {} : { error: item.error });
      else if (item.type === "joined") {
        if (netRole() === 2 && netJoinWait && !item.stale) {
          const wait = netJoinWait;
          netJoinWait = null;
          wait.resolve(Object.freeze({ peer: item.peer }));
        }
        netEmit("netJoined", { peer: item.peer });
      } else if (item.type === "left") netEmit("netLeft", { peer: item.peer });
      else if (item.type === "reconnecting") netEmit("netReconnecting", { peer: item.peer });
      else if (item.type === "reconnected") netEmit("netReconnected", { peer: item.peer });
      else if (item.type === "host") netEmit("netHost", { peer: item.peer, previous: item.previous, wasLocal: item.local === true });
      else if (item.type === "spawned") {
        netEmit("netSpawn", { entity: entityOf(h), owner: item.peer });
        netHook(h, "onSpawnRemote", []);
      } else if (item.type === "despawned" || item.type === "irrelevant")
        netEmit("netDespawn", { entity: entityOf(h), id: item.id, irrelevant: item.type === "irrelevant" });
      else if (item.type === "owner") {
        netEmit("netOwner", { entity: entityOf(h), owner: item.peer });
        netHook(h, "onOwnerChanged", [item.peer]);
      } else if (item.type === "room") netEmit("netRoom", { code: item.text });
      else if (item.type === "start") netEmit("netStart", { player: item.peer });
      else if (item.type === "sample") netEmit("netSample", { player: item.peer });
      else if (item.type === "command") netCommandHeard(item);
      else if (item.type === "lagging") netEmit("netLagging", { player: item.peer });
      else if (item.type === "desync") netEmit("netDesync", { reason: item.text });
      else if (item.type === "discovered") {
        const resolve = netDiscoverWait;
        netDiscoverWait = null;
        if (resolve) resolve(Object.freeze(item.games.map((game) => Object.freeze(game))));
      } else if (item.type === "disconnected") {
        if (!item.stale) netJoinFailed(item.text);
        netEmit("netDisconnected", { reason: item.text });
      } else if (item.type === "closed" && !item.stale) netJoinFailed("the session was left before the server answered");
    }
  }
  // A command of a rollback or lockstep match: its arguments were written by the machine of the player who gave it.
  function netCommandHeard(item) {
    let args = null;
    try { args = JSON.parse(item.data); } catch (e) { /* not JSON: it says nothing */ }
    netEmit("netCommand", { player: item.peer, name: item.text, args });
  }
  // The declarations of the call `name` about the entity `h`, for the session: { from, perSecond, maxBytes } or null.
  function netSpec(name, h) {
    const found = netLookup(name, h);
    return found ? found.spec : null;
  }
  // The net.call command: the same checks and the same ways as a script's call.
  function netCommandCall(a) {
    try {
      const h = a.entity === undefined || a.entity === null ? null : entityHandle(a.entity, "net.call entity");
      netCall("net.call", a.name, a.args, a, h);
      return null;
    } catch (e) {
      return { error: String(e && e.message || e), hint: (e && e.hint) || "" };
    }
  }
  const net = {
    lobby: Object.freeze(lobby),
    quickMatch(options) {
      return netLobbyAsk("net.quick_match", "quick_match",
        netOptions(options, ["data", "players", "player", "memberData", "server", "token"], "net.quickMatch"));
    },
    host(options) {
      return netRequest("net.host", "host", plain(netOptions(options, ["port", "address", "radius", "grabReach", "rigMaxSpeed", "rigMaxReach", "maxPeers", "kilobytesPerSecond", "sendRate", "reconnectSeconds", "relay", "token", "code", "lan", "mode", "players", "inputDelay", "maxRollback", "seed", "desync", "spectatorDelay", "dropSeconds", "migration"], "net.host")), null);
    },
    discover(options) {
      const o = netOptions(options, ["seconds"], "net.discover");
      if (netDiscoverWait) throw new Error("net.discover: a search is already waiting for its answer");
      netRequest("net.discover", "discover", o, null);
      return new Promise((resolve) => { netDiscoverWait = resolve; });
    },
    join(target, options) {
      const o = netOptions(options, ["serverKey", "spectate", "delay"], "net.join");
      if (netJoinWait) throw new Error("net.join: a join is already waiting for its answer");
      netRequest("net.join", "join", plain({ server: target, ...o }), null);
      return new Promise((resolve, reject) => { netJoinWait = { resolve, reject }; });
    },
    leave(options) {
      netRequest("net.leave", "leave", plain(netOptions(options, ["end"], "net.leave")), null);
      netJoinFailed("net.leave was called before the server answered");
    },
    get role() { return NET_ROLES[netRole()]; },
    get isServer() { return netRole() !== 2; },
    get dedicated() { return N.netStatus().dedicated === true; },
    get localPeer() { return N.netStatus().localPeer; },
    get peers() { return Object.freeze(N.netStatus().peers); },
    get joined() { return N.netStatus().joined; },
    owns(entity) { return N.netOwns(entityHandle(entity, "net.owns")); },
    setOwner(entity, peer) { netRequest("net.setOwner", "set_owner", { peer }, entityHandle(entity, "net.setOwner")); },
    setTeam(peer, team) { netRequest("net.setTeam", "set_team", { peer, team }, null); },
    setView(point) { netRequest("net.setView", "set_view", { point: plain(point) }, null); },
    info() { return netRequest("net.info", "info", {}, null); },
    // A server (this engine) and clients of its own, for a test (docs/MULTIPLAYER.md, "Playing with several").
    testSession(options = {}) {
      if (testCurrentName === "") throw new Error("net.testSession() works inside a test (tests/*.js): the game itself connects with net.host and net.join");
      if (!isObj(options)) throw new Error(`net.testSession(options) expects an object like { clients: 2 }, but got ${inspect(options)}`);
      const ask = (op, args = {}) => netRequest("net.testSession", "test", { ...args, op }, null);
      ask("start", plain(options));
      netTestOpen = true;
      // The game's own net.host, with its mode, comes first: it gets a few frames.
      for (let i = 0; i < 5 && !ask("hosted"); i++) N.testStep(1);
      ask("connect");
      const client = (n) => Object.freeze({
        press(action) { ask("press", { client: n, action }); },
        release(action) { ask("release", { client: n, action }); },
        get(entity) { return ask("get", { client: n, entity: typeof entity === "string" ? entity : String(entity.id) }); },
        get status() { return ask("status", { client: n }); },
      });
      return Object.freeze({
        step(frames = 1) {
          if (!Number.isInteger(frames) || frames < 0 || frames > 1000000) throw new Error(`session.step(frames): frames must be a whole number from 0 to 1000000, but got ${inspect(frames)}`);
          for (let i = 0; i < frames; i++) { N.testStep(1); ask("step"); }
        },
        client,
        get server() { return ask("status", { client: 0 }); },
        differences() { return ask("differences"); },
        close() { ask("close"); netTestOpen = false; },
      });
    },
    on(name, options, handler) {
      if (typeof options === "function" && handler === undefined) { handler = options; options = undefined; }
      if (typeof name !== "string" || name.length < 1 || name.length > 64 || typeof handler !== "function")
        throw new Error(`net.on(name, options, handler) takes a name of 1 to 64 characters and a function, e.g. net.on("chat", { from: "any" }, (args, { from }) => {}), but got ${inspect(name)} and ${inspect(handler)}`);
      if (netListener(name)) throw new Error(`net.on("${name}"): the call already has a handler (there is one per name); call the function net.on returned before registering another`);
      const spec = netSpecOf(options, `net.on("${name}", options)`);
      const off = addListener("net:" + name, handler, running.of ? running.of.entity.$h : null);
      for (const l of listeners.get("net:" + name)) if (!l.dead) l.spec = spec;
      return off;
    },
    command(name, args) {
      netRequest("net.command", "command", { name, args: args === undefined ? null : plain(args) }, null);
    },
    call(name, args, options) {
      const o = netOptions(options, ["to", "entity", "reliable"], "net.call");
      netCall("net.call", name, args, o, o.entity === undefined || o.entity === null ? null : entityHandle(o.entity, "net.call entity"));
    },
  };

  const APP_EVENTS = ["suspend", "resume", "focus", "blur", "dayChanged", "quit", "gamepadConnected", "gamepadDisconnected", "originShifted", "tampered", "restored", "xrState", "xrRecentred", "roomAdded", "roomChanged", "roomRemoved", "anchorFound", "anchorLost", "anchorSaved", "anchorNotFound", "anchorFailed", "anchorRemoved", "xrPermission", ...NET_EVENTS];
  const graphicsResult = (r) => {
    if (!r.ok) throw new Error(r.error);
    return r.value;
  };
  const graphicsApi = Object.freeze({
    preset(name) {
      if (name === undefined) return graphicsResult(N.graphicsPreset({}));
      if (typeof name !== "string") {
        throw new Error(`game.graphics.preset(name) expects one of "low", "medium", "high", "ultra", "custom", but got ${inspect(name)}`);
      }
      return graphicsResult(N.graphicsPreset({ name }));
    },
    // What a script reads leaves out the times of the benchmark (benchmarkMs, benchmark.frameMs and totalMs): they differ from machine to
    // machine and run to run, so a game that branched on one would not play the same twice. The preset, the GPU and the device class
    // are what a game decides on; the command graphics.detect (tools, MCP) answers the times too.
    detect() {
      const { benchmarkMs, benchmark, ...rest } = graphicsResult(N.graphicsDetect());
      const { frameMs, totalMs, ...bench } = benchmark;
      // Deeply frozen: the GPU and the device class are objects of their own.
      const freezeAll = (o) => {
        if (o !== null && typeof o === "object") for (const k of Object.keys(o)) freezeAll(o[k]);
        return Object.freeze(o);
      };
      return freezeAll({ ...rest, benchmark: bench });
    },
  });
  // ---- game.secure(value, name?): a number that resists a memory editor (docs/scripting/SCRIPTING_RENDER_SERVICES.md, "Values that resist a memory editor: `game.secure`").
  // The number is never stored as itself: its two 32-bit halves are XOR-ed with random masks that change on EVERY read and write, and
  // a keyed check value sits beside them. A second copy (halves swapped, other masks, own check) is the "last good value": when the
  // first copy fails its check the value is restored from it. The masks and the key start from the system's random source, which no
  // simulation reads, so a replay still plays the same; the heap only ever holds masked words. What it stops: scanners that look for
  // the number, for "changed" or "unchanged" values, and freezing an address. What it does not: a debugger, a modified game.
  const secureScratch = new Float64Array(1);
  const secureWords = new Int32Array(secureScratch.buffer);
  const secureStates = new WeakMap();
  const secureCheck = (w0, w1, k) => (Math.imul(w0 ^ k, 0x9E3779B1) ^ Math.imul((w1 + k) | 0, 0x85EBCA6B) ^ (k >>> 7)) | 0;
  const secureNext = (st) => {  // xorshift128 over the instance's own seed words
    let t = st.r3, x = st.r0;
    st.r3 = st.r2; st.r2 = st.r1; st.r1 = x;
    t ^= t << 11; t ^= t >>> 8;
    st.r0 = (t ^ x ^ (x >>> 19)) | 0;
    return st.r0;
  };
  const secureStore = (st, v) => {
    secureScratch[0] = v;
    const w0 = secureWords[0], w1 = secureWords[1];
    const k = secureNext(st) | 1;
    st.m0 = secureNext(st); st.m1 = secureNext(st); st.k = k;
    st.a0 = (w0 ^ st.m0) | 0; st.a1 = (w1 ^ st.m1) | 0; st.ac = secureCheck(w0, w1, k);
    st.n0 = secureNext(st); st.n1 = secureNext(st); st.j = secureNext(st) | 1;
    st.b0 = (w1 ^ st.n0) | 0; st.b1 = (w0 ^ st.n1) | 0; st.bc = secureCheck(w1, w0, st.j);
  };
  const secureLoad = (st) => {
    let w0 = st.a0 ^ st.m0, w1 = st.a1 ^ st.m1;
    if (secureCheck(w0, w1, st.k) !== st.ac) {
      if (!st.reported) { st.reported = true; N.tamper("secure", st.name); }
      w1 = st.b0 ^ st.n0; w0 = st.b1 ^ st.n1;
      if (secureCheck(w1, w0, st.j) !== st.bc) { w0 = 0; w1 = 0; }
    }
    secureWords[0] = w0; secureWords[1] = w1;
    const v = secureScratch[0];
    secureStore(st, v);  // a new mask on every read, and a damaged first copy is repaired
    return v;
  };
  class SecureNumber {
    constructor(value, name) {
      const seed = N.secureSeed();
      const st = { name, r0: seed[0] | 1, r1: seed[1], r2: seed[2], r3: seed[3], reported: false };
      secureStore(st, value);
      secureStates.set(this, st);
    }
    get value() { return secureLoad(secureStates.get(this)); }
    set value(v) {
      if (typeof v !== "number" || !Number.isFinite(v)) throw new Error(`secure value${secureStates.get(this).name ? ` "${secureStates.get(this).name}"` : ""} takes a finite number, e.g. coins.value = 10, but got ${inspect(v)}`);
      secureStore(secureStates.get(this), v);
    }
    add(n) {
      if (typeof n !== "number" || !Number.isFinite(n)) throw new Error(`secure.add(n) expects a finite number, e.g. coins.add(5), but got ${inspect(n)}`);
      const st = secureStates.get(this);
      const v = secureLoad(st) + n;
      if (!Number.isFinite(v)) throw new Error(`secure.add(${n}) would leave the value past what a number holds`);
      secureStore(st, v);
      return v;
    }
    get name() { return secureStates.get(this).name; }
    get tampered() { return secureStates.get(this).reported; }
    valueOf() { return this.value; }
    toJSON() { return this.value; }
    toString() { return String(this.value); }
    [Symbol.toPrimitive](hint) { return hint === "string" ? String(this.value) : this.value; }
  }
  Object.freeze(SecureNumber.prototype);
  const secureNumber = (value, name) => {
    if (typeof value !== "number" || !Number.isFinite(value)) throw new Error(`game.secure(value, name) expects a finite number, e.g. game.secure(100, "coins"), but got ${inspect(value)}`);
    if (name !== undefined && typeof name !== "string") throw new Error(`game.secure(value, name): name is an optional string such as "coins", but got ${inspect(name)}`);
    return new SecureNumber(value, name === undefined ? "" : name);
  };

  // game.xr: the headset as this step knows it (docs/XR.md, "Controllers and hands").
  const XR_HANDS = ["left", "right"];
  function xrSide(side, what) {
    const index = XR_HANDS.indexOf(side);
    if (index < 0)
      throw new Error(`game.xr.${what} expects the hand "left" or "right", but got ${inspect(side)}`);
    return index;
  }
  // The interaction kit (docs/XR_INTERACTION.md): requests are written to the components and taken at the next step.
  const XR_COMFORT = ["move", "direction", "moveHand", "speed", "teleport", "teleportHand", "turn", "turnHand", "snapAngle", "turnSpeed", "wall", "vignette"];
  const XR_COMFORT_KEY = "xr.comfort";
  function xrMover(what) {
    const e = entityOf(N.xrMover());
    if (e === null) throw new Error(`game.xr.${what}: no entity has XRLocomotion; add it to the player's XROrigin (docs/XR_INTERACTION.md)`);
    return e;
  }
  function xrGrabber(side, what) {
    const e = entityOf(N.xrGrabber(xrSide(side, what)));
    if (e === null) throw new Error(`game.xr.${what}: no active XRGrabber is the ${side} hand (its "hand" field, or an XRTracked or XRHand on it or above it says which)`);
    return e;
  }
  function xrComfortOptions(options, what) {
    if (!isObj(options) || Array.isArray(options)) throw new Error(`game.xr.${what} expects an object such as { turn: "smooth", vignette: 0.3 }, but got ${inspect(options)}`);
    for (const k of Object.keys(options)) {
      if (XR_COMFORT.includes(k)) continue;
      const sug = closest(k, XR_COMFORT);
      throw new Error(`game.xr.${what}: unknown option '${k}'${sug ? `; did you mean '${sug}'?` : ""} The options are ${XR_COMFORT.join(", ")}.`);
    }
    return options;
  }
  function xrComfort(mover) {
    const view = mover.get("XRLocomotion");
    const out = {};
    for (const k of XR_COMFORT) out[k] = view[k];
    return out;
  }
  // A piece of the player's room as scripts read it: its entity as an entity.
  function xrPiece(p) {
    return Object.freeze(Object.assign({}, p, { entity: p.entity === null ? null : world.find(p.entity) }));
  }
  // game.xr.anchors (docs/XR_MIXED_REALITY.md, "Anchors"). What the headset keeps for later sessions is in the save
  // data, under this key: {name: what the headset calls it}.
  const ANCHOR_KEY = "xr.anchors";
  function anchorName(name, what) {
    if (typeof name !== "string" || name.length === 0 || utf8Length(name) > 64)
      throw new Error(`game.xr.anchors.${what} expects a name of 1 to 64 bytes, but got ${inspect(name)}`);
    return name;
  }
  function anchorRecord() {
    const stored = storage.get(ANCHOR_KEY, {});
    return isObj(stored) ? stored : {};
  }
  function anchorAsk(what, kind, name, position, rotation, id) {
    if (!N.xrAnchorRequest(kind, name, position[0], position[1], position[2], rotation[0], rotation[1], rotation[2], id))
      throw new Error(`game.xr.anchors.${what}: there is no headset session (game.xr.state is "${N.xrState()}"); in a test, xr.simulate {} starts a simulated one`);
  }
  function anchorOf(a) {
    return Object.freeze(Object.assign({}, a, { entity: a.entity === null ? null : world.find(a.entity) }));
  }
  const ZERO = [0, 0, 0];
  const anchorsApi = Object.freeze({
    create(name, pose) {
      const what = "create(name, {position, rotation?})";
      anchorName(name, what);
      if (!isObj(pose)) throw new Error(`game.xr.anchors.${what} expects where to make it, but got ${inspect(pose)}`);
      for (const k of Object.keys(pose)) {
        if (k === "position" || k === "rotation") continue;
        const sug = closest(k, ["position", "rotation"]);
        throw new Error(`game.xr.anchors.${what}: unknown field '${k}'${sug ? `; did you mean '${sug}'?` : ""}`);
      }
      const position = vecArr(pose.position, 3, `game.xr.anchors.${what}`);
      const rotation = pose.rotation === undefined || pose.rotation === null ? ZERO : vecArr(pose.rotation, 3, `game.xr.anchors.${what}`);
      anchorAsk(what, 0, name, position, rotation, "");
    },
    save(name) {
      anchorName(name, "save(name)");
      const before = anchorRecord()[name];  // the headset forgets what this name was saved as
      anchorAsk("save(name)", 2, name, ZERO, ZERO, typeof before === "string" ? before : "");
    },
    load(name) {
      anchorName(name, "load(name)");
      const id = anchorRecord()[name];
      if (typeof id !== "string") return false;
      anchorAsk("load(name)", 1, name, ZERO, ZERO, id);
      return true;
    },
    remove(name) {
      anchorName(name, "remove(name)");
      const record = anchorRecord();
      const before = record[name];
      // Asked first: with no session it throws, and the save data still says what the headset keeps.
      anchorAsk("remove(name)", 3, name, ZERO, ZERO, typeof before === "string" ? before : "");
      if (Object.prototype.hasOwnProperty.call(record, name)) {
        delete record[name];
        storage.set(ANCHOR_KEY, record);
      }
    },
    get(name) {
      anchorName(name, "get(name)");
      const a = N.xrAnchors().find((x) => x.name === name);
      return a === undefined ? null : anchorOf(a);
    },
    list() { return N.xrAnchors().map(anchorOf); },
    saved() { return Object.keys(anchorRecord()).sort(); },
  });
  function anchorsStore(list) {
    const record = anchorRecord();
    for (const a of list) record[a.name] = a.id;
    storage.set(ANCHOR_KEY, record);
  }
  const xrApi = Object.freeze({
    get state() { return N.xrState(); },
    anchors: anchorsApi,
    permission(feature) {
      const needs = ["room", "anchors"];
      const need = needs.indexOf(feature);
      if (need < 0) {
        const sug = closest(String(feature), needs);
        throw new Error(`game.xr.permission(feature): there is no feature ${inspect(feature)}${sug ? ` (did you mean "${sug}"?)` : ""}; it takes "room" and "anchors"`);
      }
      return N.xrPermission(need);
    },
    room() {
      const pieces = N.xrRoom();
      return pieces === null ? null : pieces.map((p) => xrPiece(p));
    },
    get head() { return N.xrPose(0); },
    get gaze() { return N.xrPose(1); },
    get jointNames() { return N.xrJointNames(); },
    hand(side) { return N.xrHand(xrSide(side, "hand(side)")); },
    joint(side, name) {
      const index = xrSide(side, "joint(side, name)");
      const names = N.xrJointNames();
      const joint = names.indexOf(name);
      if (joint < 0) {
        const sug = closest(String(name), names);
        throw new Error(`game.xr.joint(side, name): there is no joint ${inspect(name)}${sug ? ` (did you mean "${sug}"?)` : ""}; game.xr.jointNames lists them`);
      }
      return N.xrJoint(index, joint);
    },
    get player() { return entityOf(N.xrMover()); },
    grabber(side) { return entityOf(N.xrGrabber(xrSide(side, "grabber(side)"))); },
    holding(side) {
      const e = entityOf(N.xrGrabber(xrSide(side, "holding(side)")));
      return e === null ? null : e.get("XRGrabber").held;
    },
    grab(side, target) {
      const hand = xrGrabber(side, "grab(side, entity)");
      hand.set("XRGrabber", { give: entityOf(entityHandle(target, "game.xr.grab(side, entity)")) });
    },
    release(side) { xrGrabber(side, "release(side)").set("XRGrabber", { drop: true }); },
    teleport(position, yaw) {
      const to = vecArr(position, 3, "game.xr.teleport(position, yaw?)");
      const turn = yaw !== undefined && yaw !== null;
      if (turn && !Number.isFinite(yaw)) throw new Error(`game.xr.teleport(position, yaw?): yaw is degrees, but got ${inspect(yaw)}`);
      xrMover("teleport(position, yaw?)").set("XRLocomotion", { teleportRequest: true, teleportTo: to, teleportYaw: turn ? yaw : 0, teleportTurn: turn });
    },
    turn(degrees) {
      if (!Number.isFinite(degrees)) throw new Error(`game.xr.turn(degrees) expects a finite number, but got ${inspect(degrees)}`);
      const e = xrMover("turn(degrees)");
      e.set("XRLocomotion", { turnBy: e.get("XRLocomotion").turnBy + degrees });
    },
    move(delta) {
      const by = vecArr(delta, 3, "game.xr.move(delta)");
      const e = xrMover("move(delta)");
      const was = e.get("XRLocomotion").moveBy;
      e.set("XRLocomotion", { moveBy: [was.x + by[0], was.y + by[1], was.z + by[2]] });
    },
    recenter() { xrMover("recenter()").set("XRLocomotion", { recentre: true }); },
    calibrate(eyeHeight = 1.6) {
      if (!Number.isFinite(eyeHeight) || eyeHeight < 0 || eyeHeight > 3) throw new Error(`game.xr.calibrate(eyeHeight) expects meters from 0 to 3, but got ${inspect(eyeHeight)}`);
      const e = xrMover("calibrate(eyeHeight)");
      const origin = e.get("XROrigin"), head = N.xrPose(0);
      if (origin === null || head === null) return false;
      // heightOffset is in the player's own metres: a scaled origin (a giant, an ant) measures them differently.
      let scale = 1;
      for (let p = e; p !== null; p = p.parent) scale *= Math.abs(p.get("Transform")?.scale.y ?? 1);
      const offset = origin.heightOffset + eyeHeight - (head.position.y - e.worldPosition.y) / (scale || 1);
      origin.heightOffset = Math.round(Math.min(3, Math.max(-3, offset)) * 1000) / 1000;
      return true;
    },
    get comfort() {
      const e = entityOf(N.xrMover());
      return e === null ? null : xrComfort(e);
    },
    setComfort(options) {
      xrComfortOptions(options, "setComfort(options)");
      const e = xrMover("setComfort(options)");
      e.set("XRLocomotion", options);
      const saved = storage.get(XR_COMFORT_KEY, {});
      storage.set(XR_COMFORT_KEY, { ...(isObj(saved) ? saved : {}), ...options });
    },
    restoreComfort() {
      const saved = storage.get(XR_COMFORT_KEY, null);
      const e = entityOf(N.xrMover());
      if (e === null || !isObj(saved)) return false;
      const known = {};  // a save of another version of the game may hold what this one does not have
      for (const k of XR_COMFORT) if (saved[k] !== undefined) known[k] = saved[k];
      e.set("XRLocomotion", known);
      return true;
    },
    haptic(side, amplitude, seconds, frequency) {
      xrSide(side, "haptic(side, amplitude, seconds, frequency?)");
      input.rumble(side, amplitude, seconds, frequency);
    },
  });

  const game = {
    get xr() { return xrApi; },
    quit() { N.quit(); },
    get paused() { return N.timeInfo()[4] === 0; },
    set paused(v) {
      const s = N.timeInfo()[4];
      if (v) { if (s > 0) pausedScale = s; N.setTimeScale(0); }
      else { N.setTimeScale(s === 0 ? (pausedScale || 1) : s); pausedScale = null; }
    },
    get project() { return Object.freeze(N.project()); },
    // The world's origin as [x, y, z] doubles: [0, 0, 0] until a floating-origin rebase moved it (factoria.json "floatingOrigin",
    // world.rebase). entity.absolutePosition is origin + entity.worldPosition: it does not change when the origin shifts.
    get origin() { return N.worldOrigin(); },
    // The props the running scene was started with (scene.load(path, props), `factoria run --props`, game.load(path, props)): a
    // fresh plain object every call, {} when there are none. Valid from the first onStart.
    sceneProps() { return N.sceneProps(); },
    // Takes the running game back (docs/REWIND.md, the play.* commands). Asked for inside the game, each happens at the end
    // of the frame: game.on("restored", ({ step, name, time }) => ...) is how a script learns it came back, and a behaviour's
    // `static keepOnRestore = ["field"]` names the fields a restore leaves as they are.
    snapshot(name = "default") { fa.call("play.snapshot", { name }); },
    restore(name = "default") { fa.call("play.restore", { name }); },
    rewind(seconds) { fa.call("play.restore", { secondsAgo: seconds }); },
    // What this copy of the game can tell about its own files: { pack: { present, encrypted, signed, signatureVerified, keyId?, release },
    // executable: { checkedBy: "system" | "hash" | "none", ok, detail, signer }, installer?: (Android only) { packageName, installerPackage,
    // signingCertSha256 }, checkedAt: { frame, time } }. Synchronous and lazy: nothing is read until the first call, which starts
    // the check of the executable in a background thread and waits for it (about 0.1 s at most); later calls answer at once. A fresh frozen object each call. A
    // modified client can lie: a server must not trust this alone (docs/platform/PLATFORM_API.md, "game.integrity()").
    integrity() {
      const deepFreeze = (o) => {
        if (o !== null && typeof o === "object") for (const k of Object.keys(o)) deepFreeze(o[k]);
        return Object.freeze(o);
      };
      return deepFreeze(N.integrity());
    },
    // game.secure(value, name?): a number kept masked in memory with a check value; read and write `.value`, or `.add(n)`. A failed check
    // raises game.on("tampered") once and restores the last good value. See docs/scripting/SCRIPTING_RENDER_SERVICES.md, "Values that resist a memory editor: `game.secure`".
    secure(value, name) { return secureNumber(value, name); },
    // The calendar date: { year, month, day, weekday (0 = Sunday), hour, minute, second (the local time of day), utcOffsetMinutes,
    // iso: "YYYY-MM-DD", utc: { year, month, day, iso } (the date in UTC, the day stores use for their daily boards), clock: { source, status } }.
    // The player's real local date and time in a game with a window (read again about once a minute, see game.on("dayChanged")); a fixed
    // date (2026-01-01 00:00:00, or --date) in tests and headless runs; the recorded one in a replay. options.source chooses where it
    // comes from: "device" (the default: the device's clock as it is), "guarded" (the device's clock checked against the device's
    // monotonic clock: it never goes back and a clock moved by more than a few minutes is noticed: status "jumped" or "wentBack", and the date does not follow it) or "validator" (a time the
    // project's validator signed). clock.status says how far to trust it.
    today(options) {
      ownClock("game.today()");
      let source = "device";
      if (options !== undefined) {
        if (!isObj(options) || Array.isArray(options)) throw new Error(`game.today(options) expects an object like { source: "guarded" }, but got ${inspect(options)}`);
        if (options.source !== undefined) source = options.source;
      }
      const sources = ["device", "guarded", "validator"];
      const code = sources.indexOf(source);
      if (code < 0) throw new Error(`game.today({ source }): source is "device" (default), "guarded" or "validator", but got ${inspect(source)}${typeof source === "string" && didYouMean(source, sources) ? ` (did you mean "${didYouMean(source, sources)}"?)` : ""}`);
      const t = N.today(code);
      const pad = (n, w) => String(n).padStart(w, "0");
      const utc = Object.freeze({ year: t[8], month: t[9], day: t[10], iso: `${pad(t[8], 4)}-${pad(t[9], 2)}-${pad(t[10], 2)}` });
      return Object.freeze({ year: t[0], month: t[1], day: t[2], weekday: t[3], hour: t[5], minute: t[6], second: t[7], utcOffsetMinutes: t[4],
        iso: `${pad(t[0], 4)}-${pad(t[1], 2)}-${pad(t[2], 2)}`, utc, clock: Object.freeze({ source, status: t[11] }) });
    },
    // True while the game's window has the focus (always true on a phone that is in the foreground).
    get focused() { return N.appState()[0]; },
    // on(event, fn): "suspend" (the app goes to the background), "resume" (comes back), "focus" and "blur" (the window gains or
    // loses the keyboard focus), "dayChanged" (the local calendar day changed while the game ran: past midnight, or the clock was
    // set; fn gets game.today()). fn gets no arguments otherwise. Returns the function that stops listening; listeners end with the scene,
    // like world.on. With factoria.json "pauseOnSuspend" (default true) the engine freezes the game and the music after the
    // "suspend" handlers ran (unless a handler paused it already) and unfreezes it before the "resume" handlers.
    // "quit" (the close button, Cmd+Q, Alt+F4 of a desktop window; the web's pagehide; Android destroying the activity) gets an
    // event { cancel(), cancelled }: event.cancel() keeps a desktop window open, for a "Really quit?" menu or a last save; call
    // game.quit() later to close it. The web and Android cannot be kept open. A quit the game asked for with game.quit() does not
    // raise "quit".
    // "gamepadConnected" and "gamepadDisconnected" (a pad was plugged in or out, or paired or lost over Bluetooth) get
    // { slot, id, name, type }: the slot is the pad number input.gamepad(slot) answers for, the id stays the same for the same
    // physical pad every time (use it to give a player their pad back), the name is what the OS calls it and the type is
    // "xbox" | "playstation" | "nintendo" | "steamdeck" | "generic". A pad that comes back takes the slot it had when that is
    // free. Pads that are already plugged in when the first scene starts are not announced: read input.gamepad(i).connected.
    // "xrState" (the headset changed state, docs/XR.md) gets { state, previous, closed }; "xrRecentred" no arguments.
    on(event, fn) {
      if (!APP_EVENTS.includes(event)) {
        const sug = closest(String(event), APP_EVENTS);
        throw new Error(`game.on(event, fn): unknown event ${inspect(event)}${sug ? ` (did you mean "${sug}"?)` : ""}; use one of ${APP_EVENTS.map((n) => `"${n}"`).join(", ")}`);
      }
      if (typeof fn !== "function") throw new Error(`game.on("${event}", fn) expects a function, e.g. game.on("${event}", () => console.log("${event}")), but got ${inspect(fn)}`);
      if (event === "quit") {
        // The player's close button, Cmd+Q or Alt+F4 (and the web's pagehide, Android's end, which cannot be cancelled).
        // event.cancel() keeps the window open; game.quit() closes it for good (it does not come back to this handler).
        return addListener("app.quit", () => {
          const ev = { cancelled: false, cancel() { ev.cancelled = true; N.quitCancel(); } };
          fn(ev);
        }, null);
      }
      if (event === "roomAdded" || event === "roomChanged" || event === "roomRemoved") {
        N.xrWantRoom();
        return addListener(`app.${event}`, (data) => fn(xrPiece(data)), null);
      }
      if (typeof event === "string" && event.startsWith("anchor") && APP_EVENTS.includes(event))
        return addListener(`app.${event}`, (data) => fn(Object.freeze({ name: data.name, error: data.error, entity: data.entity === null ? null : world.find(data.entity) })), null);
      if (event === "originShifted")
        return addListener("app.originShifted", (data) => fn(Object.freeze({ offset: Object.freeze(data.offset.slice()), origin: Object.freeze(data.origin.slice()) })), null);
      if (event === "restored")
        return addListener("app.restored", (data) => fn(Object.freeze(Object.assign({}, data))), null);
      if (event === "tampered")
        return addListener("app.tampered", (data) => fn(Object.freeze({ kind: data.kind, detail: data.detail })), null);
      if (event === "gamepadConnected" || event === "gamepadDisconnected")
        return addListener("app." + event, (data) => fn(Object.freeze({ slot: data.slot, id: data.id, name: data.name, type: data.type })), null);
      if (event === "xrPermission")
        return addListener("app.xrPermission", (data) => fn(Object.freeze({ feature: data.feature, state: data.state })), null);
      if (event === "xrState")
        return addListener("app.xrState", (data) => fn(Object.freeze({ state: data.state, previous: data.previous, closed: data.closed })), null);
      if (NET_EVENTS.includes(event)) return addListener("app." + event, (data) => fn(data), null);
      return addListener("app." + event, () => (event === "dayChanged" ? fn(game.today()) : fn()), null);
    },
    // The device the game runs on, to pick a graphics preset: { formFactor: "desktop" | "phone" | "tablet", gpuBackend ("metal",
    // "d3d11", "glcore", "gles3", "headless" in headless runs and tests, or "unknown" for a backend the engine does not know), memoryGB (physical memory), tier:
    // "low" | "medium" | "high" from the graphics backend and the memory, steamDeck: true on a Steam Deck, handheld: true on a Steam Deck,
    // a phone or a tablet }. Headless runs and tests always read
    // { formFactor: "desktop", gpuBackend: "headless", memoryGB: 8, tier: "high", steamDeck: false, handheld: false } (tests change it with game.setDevice).
    get device() { return Object.freeze(N.deviceInfo()); },
    // The graphics presets (M76, docs/UPSCALING_PRESETS.md "Graphics presets"): preset() reads the current one, preset("high") applies it (low,
    // medium, high, ultra, custom) and returns what changed; detect() measures the GPU with a short off-screen benchmark and returns the
    // preset it suggests, changing nothing. A wrong name throws with a "did you mean".
    get graphics() { return graphicsApi; },
    get screenSize() { const s = N.screenSize(); return new Vec2(s[0], s[1]); },
    notices() { return N.notices(); },
    // The bot hook (docs/SCRIPTING.md, "The bot"): fn(bot) is called once per step by `play.auto` (never by a shipped game, which
    // does not import scripts/autoplay.js) and answers what to press. See autoplayStep for the answers it takes.
    autoplay(fn) {
      if (typeof fn !== "function") {
        throw new Error(`game.autoplay(fn) expects a function that gets the bot state and returns the actions to hold, e.g. game.autoplay((bot) => ["move_right"]), but got ${inspect(fn)}`);
      }
      autoplayFn = bindUntrusted(fn);
    },
    // A named mark of the run in the play.auto report ("boss", "shop"); { ends: "won" | "lost" } also ends the run. Does nothing outside play.auto.
    phase(name, options) {
      if (typeof name !== "string" || name === "") {
        throw new Error(`game.phase(name, options?) expects a non-empty string such as "boss", but got ${inspect(name)}`);
      }
      let ends = "";
      if (options !== undefined) {
        if (options === null || typeof options !== "object" || Array.isArray(options)) {
          throw new Error(`game.phase("${name}", options) expects an object like { ends: "won" }, but got ${inspect(options)}`);
        }
        for (const key of Object.keys(options)) {
          if (key !== "ends") {
            const sug = closest(key, ["ends"]);
            throw new Error(`game.phase("${name}", options): unknown option "${key}"${sug ? ` (did you mean "${sug}"?)` : ""}; the only option is ends: "won" | "lost"`);
          }
        }
        if (options.ends !== undefined) {
          if (options.ends !== "won" && options.ends !== "lost") {
            throw new Error(`game.phase("${name}", { ends }): ends must be "won" or "lost", but got ${inspect(options.ends)}`);
          }
          ends = options.ends;
        }
      }
      N.autoplayPhase(name, ends);
    },
    get platform() { return N.platform(); },
    // The operating system's accessibility settings (read when the game starts and again when the window regains focus).
    get accessibility() {
      const a = N.accessibility();
      return Object.freeze({ textScale: a[0], reduceMotion: a[1], highContrast: a[2], screenReader: a[3] });
    },
  };

  // The screen in design pixels, origin top-left, +Y down. The safe area is what a notch, rounded corners and the system bars
  // of a phone leave (the whole screen on desktop); items with `safeArea: true` are anchored to it.
  const screen = {
    get size() { const s = N.screenSize(); return new Vec2(s[0], s[1]); },
    get insets() { const i = N.screenInsets(); return { left: i[0], top: i[1], right: i[2], bottom: i[3] }; },
    get safeArea() {
      const i = N.screenInsets(), s = N.screenSize();
      return new Rect(i[0], i[1], s[0] - i[0] - i[2], s[1] - i[1] - i[3]);
    },
  };

  // storage.setAsync: the writes the engine is doing between frames or on its worker thread, by job id (script_system.cpp
  // dispatch_platform -> storageDeliver).
  const storageJobs = new Map();
  function storageDeliver(list) {
    for (const j of list) {
      const p = storageJobs.get(j.id);
      if (!p) continue;  // asked for by an earlier test file or run
      storageJobs.delete(j.id);
      if (j.ok) p.resolve(j.bytes);
      else p.reject(storageError(j.reason, `storage.setAsync(${JSON.stringify(p.key)}) could not write the file: ${j.error}`));
    }
  }
  // An Error that carries the typed reason of a secret store or account failure in .reason ("keyLost", "counterLost",
  // "rolledBack", "unavailable", "busy", "notSignedIn", "otherAccount", "damaged"); a failure with no reason has none.
  function storageError(reason, message) {
    const e = new Error(message);
    if (reason) e.reason = reason;
    return e;
  }
  // What a native storage call answered: undefined / a job id, or { reason, message } for a secret store failure.
  function storageThrow(answer) {
    if (isObj(answer) && typeof answer.reason === "string") throw storageError(answer.reason, answer.message);
    return answer;
  }
  function storageReset() { storageJobs.clear(); }
  // The options of set / setAsync: { compress?, encrypt?, rollback?, cloud?, upload? } (booleans) -> [compress, encrypt, rollback, cloud, upload].
  function storageOptions(fn, options) {
    if (options === undefined || options === null) return [false, false, false, false, true];
    if (!isObj(options)) throw new Error(`${fn}: the options must be an object like { compress: true } or { encrypt: true }, but got ${inspect(options)}`);
    const names = ["compress", "encrypt", "rollback", "cloud", "upload"];
    for (const k of Object.keys(options)) {
      if (names.includes(k)) continue;
      const sug = closest(k, names);
      throw new Error(`${fn}: unknown option '${k}'${sug ? `; did you mean '${sug}'?` : ""} The options are compress, encrypt, rollback, cloud and upload.`);
    }
    for (const k of names)
      if (options[k] !== undefined && typeof options[k] !== "boolean") throw new Error(`${fn}: ${k} must be true or false, but got ${inspect(options[k])}`);
    if (options.rollback === true && options.encrypt !== true)
      throw new Error(`${fn}: rollback needs encrypt: true (the counter lives inside the sealed file); use { encrypt: true, rollback: true}`);
    if (options.cloud === true && options.encrypt !== true)
      throw new Error(`${fn}: cloud needs encrypt: true (the save is sealed with a key bound to the platform account); use { encrypt: true, cloud: true}`);
    if (options.upload === false && options.cloud !== true)
      throw new Error(`${fn}: upload: false needs cloud: true (it keeps a save bound to the platform account from being copied to the cloud now); use { encrypt: true, cloud: true, upload: false }`);
    return [options.compress === true, options.encrypt === true, options.rollback === true, options.cloud === true, options.upload !== false];
  }
  // A save sealed for the platform account is copied to the player's cloud (the file's text, under N.storageCloudName(key)) when the
  // platform has cloud saves. Not awaited by set: a failure is a warning, the local file is the save.
  function storageMirror(key) {
    try {
      if (!platform.has("cloudSave")) return;
      const text = N.storageFileText(key);
      if (!text) return;
      platform.cloud.save(N.storageCloudName(key), text).catch((e) => console.warn(`storage.set(${JSON.stringify(key)}, value, { cloud: true }): the cloud copy was not saved (${e && e.message ? e.message : e}); the file on this device is saved`));
    } catch (e) {
      console.warn(`storage.set(${JSON.stringify(key)}, value, { cloud: true }): the cloud copy was not saved (${e && e.message ? e.message : e}); the file on this device is saved`);
    }
  }
  const storage = {
    get(key, fallback, options) {
      let encrypted = false;
      if (options !== undefined && options !== null) {
        if (!isObj(options)) throw new Error(`storage.get(key, fallback, options): the options must be an object like { encrypted: true }, but got ${inspect(options)}`);
        for (const k of Object.keys(options)) {
          if (k === "encrypted") continue;
          const sug = closest(k, ["encrypted"]);
          throw new Error(`storage.get(key, fallback, options): unknown option '${k}'${sug ? `; did you mean '${sug}'?` : ""} The only option is encrypted.`);
        }
        if (options.encrypted !== undefined && typeof options.encrypted !== "boolean") throw new Error(`storage.get(key, fallback, options): encrypted must be true or false, but got ${inspect(options.encrypted)}`);
        encrypted = options.encrypted === true;
      }
      const v = N.storageGet(key, encrypted);
      return v === undefined ? fallback : v;
    },
    isEncrypted(key) { return N.storageIsEncrypted(key); },
    set(key, value, options) {
      const [compress, encrypt, rollback, cloud, upload] = storageOptions("storage.set(key, value, options)", options);
      storageThrow(N.storageSet(key, plainForSave("storage.set(key, value)", key, value), compress, encrypt, rollback, cloud));
      if (cloud && upload) storageMirror(key);
    },
    setAsync(key, value, options) {
      const [compress, encrypt, rollback, cloud, upload] = storageOptions("storage.setAsync(key, value, options)", options);
      const id = N.storageSetAsync(key, plainForSave("storage.setAsync(key, value)", key, value), compress, encrypt, rollback, cloud);
      if (isObj(id)) return Promise.reject(storageError(id.reason, id.message));  // the secret store refused before the write began
      const written = new Promise((resolve, reject) => { storageJobs.set(id, { key, resolve, reject }); });
      return cloud && upload ? written.then((bytes) => { storageMirror(key); return bytes; }) : written;
    },
    size(key) { return N.storageSize(key); },
    // Removes the value and its file, and the cloud copy of a save made with { cloud: true } (best effort: a failure is a warning).
    remove(key) {
      if (!N.storageRemove(key)) return;
      try {
        if (platform.has("cloudSave")) platform.cloud.remove(N.storageCloudName(key)).catch((e) => console.warn(`storage.remove(${JSON.stringify(key)}): the cloud copy was not removed (${e && e.message ? e.message : e})`));
      } catch (e) {
        console.warn(`storage.remove(${JSON.stringify(key)}): the cloud copy was not removed (${e && e.message ? e.message : e})`);
      }
    },
    // The keys of the game's own values; the engine's ("factoria.analytics", "factoria.remoteConfig": the player's analytics
    // answer and the cached remote config) are not listed. clear() removes them too: the player is asked again.
    keys() { return N.storageKeys().filter((k) => !k.startsWith("factoria.")); },
    clear() { N.storageClear(); },
    get corrupt() { return N.storageCorrupt(); },
    // The sealed values that did not open at the load: [{ key, reason, message, cloud }]; cloud: true when the player's cloud holds a
    // copy that storage.restoreFromCloud(key) can bring back (docs: "Encrypted saves").
    get problems() { return N.storageProblems(); },
    // Brings back the cloud copy of a save made with { cloud: true }: resolves when the value is in storage, rejects (an Error with
    // .reason when a check failed) and changes nothing otherwise. Storage is the game's, not a scene's: the result is applied even
    // when the scene changed while the cloud answered.
    async restoreFromCloud(key, options) {
      if (typeof key !== "string" || key === "") throw new Error(`storage.restoreFromCloud(key, options?): key must be a non-empty string, but got ${inspect(key)}`);
      let force = false;
      if (options !== undefined && options !== null) {
        if (!isObj(options)) throw new Error(`storage.restoreFromCloud(key, options?): the options must be an object like { force: true }, but got ${inspect(options)}`);
        for (const k of Object.keys(options)) {
          if (k === "force") continue;
          const sug = closest(k, ["force"]);
          throw new Error(`storage.restoreFromCloud(key, options?): unknown option '${k}'${sug ? `; did you mean '${sug}'?` : ""} The only option is force.`);
        }
        if (options.force !== undefined && typeof options.force !== "boolean") throw new Error(`storage.restoreFromCloud(key, options?): force must be true or false, but got ${inspect(options.force)}`);
        force = options.force === true;
      }
      if (!platform.has("cloudSave"))
        throw new Error(`storage.restoreFromCloud(${JSON.stringify(key)}): this platform has no cloud saves (platform.has("cloudSave") is false), so there is no copy to bring back`);
      const text = await platform.cloud.load(N.storageCloudName(key));
      if (text === undefined)
        throw new Error(`storage.restoreFromCloud(${JSON.stringify(key)}): the player's cloud holds no copy of '${key}' (it is saved there by storage.set(key, value, { encrypt: true, cloud: true }) while the player is signed in)`);
      if (typeof text !== "string")
        throw storageError("damaged", `storage.restoreFromCloud(${JSON.stringify(key)}): the cloud entry is not a save written by storage.set; nothing was changed`);
      storageThrow(N.storageRestore(key, text, force));
    },
    // Reads the cloud copy of a save made with { cloud: true } WITHOUT changing anything: resolves with its value, undefined when the
    // cloud holds none, rejects (an Error with .reason) when it does not open with this account. This device's save counters are not
    // asked: the copy may come from another device (the Slots kit compares its own record counter to find a newer copy).
    async peekCloud(key) {
      if (typeof key !== "string" || key === "") throw new Error(`storage.peekCloud(key): key must be a non-empty string, but got ${inspect(key)}`);
      if (!platform.has("cloudSave"))
        throw new Error(`storage.peekCloud(${JSON.stringify(key)}): this platform has no cloud saves (platform.has("cloudSave") is false)`);
      const text = await platform.cloud.load(N.storageCloudName(key));
      if (text === undefined || text === null) return undefined;
      if (typeof text !== "string")
        throw storageError("damaged", `storage.peekCloud(${JSON.stringify(key)}): the cloud entry is not a save written by storage.set`);
      const r = N.storagePeekCloud(key, text);
      if (r.reason !== undefined) storageThrow(r);
      return r.value;
    },
    resetProtection(key, options) {
      if (isObj(key) && options === undefined) { options = key; key = undefined; }  // resetProtection({ force: true })
      if (key !== undefined && (typeof key !== "string" || key === "")) throw new Error(`storage.resetProtection(key?, options?): key must be a non-empty string or nothing, but got ${inspect(key)}`);
      let force = false;
      if (options !== undefined && options !== null) {
        if (!isObj(options)) throw new Error(`storage.resetProtection(key?, options?): the options must be an object like { force: true }, but got ${inspect(options)}`);
        for (const k of Object.keys(options)) {
          if (k === "force") continue;
          const sug = closest(k, ["force"]);
          throw new Error(`storage.resetProtection(key?, options?): unknown option '${k}'${sug ? `; did you mean '${sug}'?` : ""} The only option is force.`);
        }
        if (options.force !== undefined && typeof options.force !== "boolean") throw new Error(`storage.resetProtection(key?, options?): force must be true or false, but got ${inspect(options.force)}`);
        force = options.force === true;
      }
      storageThrow(N.storageResetProtection(key === undefined ? "" : key, force));
    },
  };

  // rng.create(seed): an independent seeded generator that never touches the world RNG (see rng in docs/SCRIPTING.md).
  // The algorithm is mulberry32 (32-bit state, one step per draw, 32-bit output / 2^32). The algorithm and the number of
  // draws each method consumes are documented as stable across engine versions, so a stored seed keeps giving the same
  // level, name or loot table: float/range/int/chance draw once per call, pick draws once (not for an empty array),
  // shuffle draws length - 1 times (Fisher-Yates from the end).
  function createRng(seed) {
    if (typeof seed !== "number" || !Number.isFinite(seed)) {
      throw new Error(`rng.create(seed) expects a finite number, e.g. rng.create(12345), but got ${inspect(seed)}`);
    }
    let state = seed >>> 0;
    const next = () => {
      state = (state + 0x6d2b79f5) >>> 0;
      let t = state;
      t = Math.imul(t ^ (t >>> 15), t | 1);
      t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
    const nums = (method, a, b) => {
      if (typeof a !== "number" || typeof b !== "number" || !Number.isFinite(a) || !Number.isFinite(b)) {
        throw new Error(`generator.${method}(min, max) expects two finite numbers, e.g. generator.${method}(1, 6), but got ${inspect(a)} and ${inspect(b)}`);
      }
    };
    return {
      float: () => next(),
      range(a, b) { nums("range", a, b); return a + (b - a) * next(); },
      int(a, b) {
        nums("int", a, b);
        const lo = Math.trunc(a), hi = Math.trunc(b);
        const r = next();  // always one draw, also for an empty range, so the sequence does not depend on the arguments
        return hi <= lo ? lo : lo + Math.floor(r * (hi - lo + 1));
      },
      chance(p = 0.5) { return next() < p; },
      pick(arr) { if (!arr || arr.length === 0) return undefined; return arr[Math.floor(next() * arr.length)]; },
      shuffle(arr) { const a = arr.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(next() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; },
      // The 32-bit state (an integer 0..4294967295): store it in a save, assign it to resume the stream where it stopped.
      get state() { return state; },
      set state(n) {
        if (typeof n !== "number" || !Number.isInteger(n) || n < 0 || n > 4294967295) {
          throw new Error(`generator.state expects an integer from 0 to 4294967295 (a value read from generator.state), but got ${inspect(n)}`);
        }
        state = n;
      },
      seed(n) {
        if (typeof n !== "number" || !Number.isFinite(n)) throw new Error(`generator.seed(n) expects a finite number, e.g. generator.seed(12345), but got ${inspect(n)}`);
        state = n >>> 0;
      },
    };
  }

  const rng = {
    float: () => N.rngFloat(),
    range: (a, b) => N.rngRange(a, b),
    int: (a, b) => N.rngInt(a, b),
    chance: (p = 0.5) => N.rngChance(p),
    pick(arr) { if (!arr || arr.length === 0) return undefined; return arr[N.rngInt(0, arr.length - 1)]; },
    seed(n) { if (typeof n !== "number" || !Number.isFinite(n)) throw new Error("rng.seed(n) expects a finite number, e.g. rng.seed(12345)"); N.rngSeed(n); },
    shuffle(arr) { const a = arr.slice(); for (let i = a.length - 1; i > 0; i--) { const j = N.rngInt(0, i); [a[i], a[j]] = [a[j], a[i]]; } return a; },
    create: (seed) => createRng(seed),
  };

  // Cross-scene game state: a plain object that survives scene loads for the whole run (reset per test file).
  const session = {};
  function resetSession() { netJoinWait = null; netDiscoverWait = null; netLobbyWaits.clear(); netUnhandled.clear(); for (const k of Object.keys(session)) delete session[k]; platformReset(); preloadReset(); generateReset(); storageReset(); servicesReset(); wsReset(true); }

  class ToolError extends Error {
    // Expected failure of a tool: `hint` says how to fix it, `data` (optional object) is reported with the error.
    constructor(message, hint = "", data = undefined) {
      super(message);
      this.name = "ToolError";
      this.hint = hint;
      if (data !== undefined) this.data = data;
    }
  }

  const particles = {
    // Immediately spawns `count` particles at the ParticleEmitter on `entity` (works with emitting = false).
    burst(entity, count = 10) { N.particlesBurst(entityHandle(entity, "particles.burst"), count); },
  };

  const DRAG_EVENTS = ["dragStart", "dragOver", "drop", "dragCancel"];
  const UI_EVENTS = ["click", "change", "submit", "focus", "blur", "hover", "press", "release", "cancel", "scale", "textScale", "chartHover", "viewPointer", ...DRAG_EVENTS];
  const ui = {
    // Size of `text` laid out like Text rendering: { width, height }. The same numbers with and without graphics.
    // space: "screen" (default: a UI label or screen-space Text, drawn at fontSize * ui.textScale) or "world".
    // maxTextScale caps that scale; autoShrink (with minFontSize, maxHeight and maxWidth as the box) shrinks the font to fit,
    // exactly as Text does; `fontSize` in the result is the size it would be drawn at. markup / bold: the Text fields of
    // the same names (tags are not measured as characters, an icon is as tall as the line).
    measureText(text, o = {}) {
      const space = o.space ?? "screen";
      if (space !== "screen" && space !== "world") throw new Error(`ui.measureText(text, { space }): space must be "screen" or "world", got ${inspect(space)}`);
      const m = N.measureText(String(text), o.fontSize ?? 16, o.font ?? "", o.maxWidth ?? 0, space === "screen", o.maxTextScale ?? 0,
        o.autoShrink ?? false, o.minFontSize ?? 10, o.maxHeight ?? 0, o.markup ?? false, o.bold ?? false);
      return { width: m[0], height: m[1], fontSize: m[2] };
    },
    // What is wrong with the markup of `text` (Text.markup): an unknown tag, a "[" without "]", an unclosed [b] or [c:], a colour
    // or icon the project's "text" section does not define. [] = clean. Each entry says where and how to fix it.
    markupProblems(text) { return N.markupProblems(String(text)); },
    // True when the text of a Text entity (with a maxWidth / maxHeight box) or the label of a widget still does not fit its box at
    // the size it is drawn at (autoShrink and maxTextScale applied). Read it after game.step or ui.layout().
    overflowed(entityOrId) { return N.overflowed(entityHandle(entityOrId, "ui.overflowed")); },
    // Where a widget, an Interactable (a world-space one as the camera shows it) or a screen-space Text really is: a Rect { x, y, w, h } in design pixels, (x, y) the TOP-LEFT corner, y down,
    // the safe area included (not the +Y-up convention of entity.bounds()). Takes an Entity or an id/name; null for anything
    // that is neither (a world-space sprite). Layout runs each frame: read it after game.step or ui.layout().
    rectOf(entityOrId) {
      const r = N.screenRect(entityHandle(entityOrId, "ui.rectOf"));
      return r === null ? null : new Rect(r[0], r[1], r[2], r[3]);
    },
    // The player's "text size" option, 0.5 .. 3 (1 = normal): screen-space Text and the labels of UI widgets are drawn and
    // measured at their font size times this; world-space Text is not scaled. Not saved by the engine: store it with `storage`.
    // Setting a number outside 0.5 .. 3 throws. Changing it sends the "textScale" event (ui.on).
    get textScale() { return N.textScale(); },
    set textScale(v) { N.setTextScale(v); },
    // The interface scale, 0.5 .. 3 (1 = as authored; the `ui.scale` of factoria.json is where a game starts): every screen-space
    // widget (Panel, Button, Toggle, Slider, TextField, ScrollList...) and screen-space Text and Sprite is laid out in UI units and
    // drawn this many times as big: size, offset, padding, spacing, margins and font size. Anchors stay put. Not saved by the engine:
    // store it with `storage`. Setting a number outside 0.5 .. 3 throws. Changing it sends the "scale" event (ui.on).
    get scale() { return N.uiScale(); },
    set scale(v) { N.setUiScale(v); },
    // Whether the screen-space UI is mirrored in a right-to-left language (i18n.direction "rtl"): anchor.x, pivot.x and position.x
    // flip, Toggle boxes and Sliders run right to left; a widget with `mirror: false` stays. The `ui.mirrorRtl` of factoria.json
    // (default true) is where a game starts. Not saved by the engine.
    get mirrorRtl() { return N.uiMirrorRtl(); },
    set mirrorRtl(v) { N.setUiMirrorRtl(v); },
    // on(type, fn) / on(type, target, fn): the widget events the engine sends as "ui.<type>" (see world.on), with the id
    // of the widget in `e.id` and, for "change" and "submit", the new value in `e.value`. `target` (an Entity or an entity
    // id) limits it to one widget. Returns the function that stops listening.
    // "hover", "blur", "press" and "release" are sent by Interactable widgets (the Interactable component, docs/MENUS.md "Widgets from your
    // own entities"), not by Button, Toggle or Slider: "hover" has `e.value` true when the pointer came over the widget and false when
    // it left; "blur" is the focus leaving (the counterpart of "focus"); "press" is the pointer going down on it; "release" is the pointer
    // going up, with `e.value` true when it was still over the widget (then "click" follows). An Interactable also sends "click",
    // "focus", "submit" (confirm on the focused one), "change" (its toggle or slider value in `e.value`) and "cancel".
    // "chartHover": the sample of a Chart under the pointer changed; the event has `index` (0 = the first value of the series), `series`
    // and `value`; index and series are -1 (and there is no value) when the pointer left the chart.
    // "viewPointer": the pointer pressed, dragged, released or turned the wheel over a CameraView; the event has `phase` ("down", "drag", "up" or
    // "wheel"), `x` and `y` (the pointer in design pixels), `u` and `v` (where it is in the view, 0..1 from its top-left corner), `dx` and `dy`
    // (how far it moved since the last event of the press) and `wheel` (the steps of a "wheel" event).
    // "scale" and "textScale" are about no widget: they fire once each time ui.scale / ui.textScale changes to another value,
    // with `e.value` the new one and `e.previous` the old one (no target; like i18n.on("change")). They arrive with the
    // game events of the frame, after the script that changed the option has returned.
    on(type, a, b) {
      const fn = typeof a === "function" ? a : b, target = typeof a === "function" ? undefined : a;
      if (!UI_EVENTS.includes(type)) {
        const sug = closest(String(type), UI_EVENTS);
        throw new Error(`ui.on(type, fn): unknown event type ${inspect(type)}${sug ? ` (did you mean "${sug}"?)` : ""}; use one of ${UI_EVENTS.map((t) => `"${t}"`).join(", ")}`);
      }
      if (typeof fn !== "function") throw new Error(`ui.on("${type}", [target,] fn) expects a function as its last argument, e.g. ui.on("${type}", (e) => console.log(e.id)), but got ${inspect(fn)}`);
      let id = null, h = null;  // h: a target given as an Entity; the listener ends with it (see ownerAmong)
      if (target !== undefined && (type === "scale" || type === "textScale"))
        throw new Error(`ui.on("${type}", target, fn): the "${type}" event is about no widget, so it takes no target; use ui.on("${type}", (e) => console.log(e.value, e.previous))`);
      if (target !== undefined && target !== null) {
        if (target instanceof Entity) {
          if (!N.alive(target.$h)) return () => {};
          h = target.$h;
          id = N.idOf(h);
        }
        else if (typeof target === "string") { const h = N.find(target); id = h === null ? target : N.idOf(h); }
        else throw new Error(`ui.on("${type}", target, fn): target must be an Entity or an entity id such as "play_button", but got ${inspect(target)}`);
      }
      if (DRAG_EVENTS.includes(type)) {
        // The target filter of dragOver / drop is the drop target; of dragStart / dragCancel it is the dragged widget.
        const byTarget = type === "dragOver" || type === "drop";
        // The destruction of a dragged widget is what sends its dragCancel "gone", after its behaviour and its listeners are dropped.
        // So this listener has no owner and no target entity, and ends here: at the first event it hears once either has ended.
        const cancel = type === "dragCancel" && h !== null;
        const own = cancel && ownerAmong(h) !== null ? running.of : null;
        const off = addListener(`ui.${type}`, (data, source) => {
          if (id !== null && (!data || (byTarget ? data.target : data.id) !== id)) return;
          if (cancel) {
            const alive = N.alive(h), ended = own !== null && isEnded(own);
            if (!alive || ended) off();
            if (alive ? ended : data.reason !== "gone") return;
          }
          const targetHandle = data.target === null || data.target === undefined ? null : N.find(data.target);
          fn({ type, id: data.id, entity: source, source, payload: data.payload, x: data.x, y: data.y,
            target: targetHandle === null ? null : entityOf(targetHandle), accepts: data.accepts, reason: data.reason });
        }, cancel ? null : ownerAmong(h), cancel ? null : h);
        return off;
      }
      return addListener(`ui.${type}`, (data, source) => {
        if (id !== null && (!data || data.id !== id)) return;
        if (type === "cancel") {  // a handler that returns true handled the press: input.pressed("ui_cancel" | "pause"...) reads false after it
          if (fn({ type, id: data?.id ?? null, entity: source, value: data?.value, previous: data?.previous }) === true) N.inConsume("ui_cancel");
          return;
        }
        if (type === "viewPointer") fn({ type, id: data?.id ?? null, entity: source, phase: data?.phase, x: data?.x ?? 0, y: data?.y ?? 0, u: data?.u ?? 0, v: data?.v ?? 0, dx: data?.dx ?? 0, dy: data?.dy ?? 0, wheel: data?.wheel ?? 0 });
        else if (type === "chartHover") fn({ type, id: data?.id ?? null, entity: source, index: data?.index ?? -1, series: data?.series ?? -1, value: data?.value });
        else fn({ type, id: data?.id ?? null, entity: source, value: data?.value, previous: data?.previous });
      }, ownerAmong(h), h);
    },
    // Runs the UI layout now (autoSize sizes, fit sizes, positions, fallbackLayout), exactly what each frame does.
    layout() { N.uiLayout(); },
    // Says `text` aloud with the system's text to speech, in the current language (i18n.language). `interrupt` (default true) stops
    // what is being said first; false waits for it. A no-op (one warning per run) where the system has no speech. Headless runs
    // and tests say nothing and record the line: game.spoken().
    speak(text, o = {}) {
      if (typeof text !== "string") throw new Error(`ui.speak(text, { interrupt }) expects the text as a string, e.g. ui.speak(i18n.t("menu.play")), but got ${inspect(text)}`);
      if (o === null || typeof o !== "object") throw new Error(`ui.speak(text, { interrupt }): the second argument is an options object such as { interrupt: false }, but got ${inspect(o)}`);
      if (o.interrupt !== undefined && typeof o.interrupt !== "boolean") throw new Error(`ui.speak(text, { interrupt }): interrupt must be true (stop what is being said first, the default) or false (queue), but got ${inspect(o.interrupt)}`);
      N.speak(text, o.interrupt ?? true);
    },
    // caption(text, seconds = 3, { key, speaker, words }): shows a line on the Captions component for `seconds` of the game clock, for
    // dialogue or sounds without a sound file of their own (a sound's caption is audio.play(path, { caption })). `key` is a
    // localization key: the line is then the translation, and follows a language change while it shows (`text` is the fallback
    // and may be ""). `speaker` is a name drawn before the line. The newest Captions.maxLines lines show; with no Captions entity
    // the line is only tracked (game.captions() in tests).
    caption(text, seconds = 3, o = {}) {
      if (o === null || typeof o !== "object") throw new Error(`ui.caption(text, seconds, { key, speaker }): the third argument is an options object such as { speaker: "Mara" }, but got ${inspect(o)}`);
      if (typeof text !== "string") throw new Error(`ui.caption(text, seconds, { key, speaker }) expects the text as a string, e.g. ui.caption("Watch out!", 3), but got ${inspect(text)}. For a translated line use ui.caption("", 3, { key: "hint.watch_out" })`);
      if (typeof seconds !== "number" || !(seconds > 0)) throw new Error(`ui.caption(text, seconds): seconds must be a number above 0 (how long the line shows), e.g. ui.caption(${inspect(text)}, 3), but got ${inspect(seconds)}`);
      for (const k of ["key", "speaker"])
        if (o[k] !== undefined && typeof o[k] !== "string") throw new Error(`ui.caption(text, seconds, { ${k} }): ${k} must be a string, but got ${inspect(o[k])}`);
      if (text === "" && !o.key && o.words === undefined) throw new Error(`ui.caption("", seconds): there is nothing to show; pass the text or { key: "your.localization.key" }`);
      let words = null;
      if (o.words !== undefined) {
        if (o.key) throw new Error(`ui.caption(text, seconds, { words, key }): words are text of their own and cannot follow a localization key; drop key`);
        words = captionWords(o.words, "ui.caption(text, seconds, { words })", seconds);
        const joined = words.map((w) => w.text).join(" ");
        if (text !== "" && text !== joined) throw new Error(`ui.caption(text, seconds, { words }): text and words say different things (the words read ${inspect(joined)}); pass "" as text, it is the words joined with a space`);
        text = joined;
      }
      N.captionAdd(text, o.key ?? "", o.speaker ?? "", seconds, words);
    },
    // Removes every caption from the screen at once (also the ones that live with a sound; the sound keeps playing).
    clearCaptions() { N.captionClear(); },
    // Stops what is being said and drops what was queued.
    stopSpeaking() { N.stopSpeaking(); },
    // True when the system can speak (headless runs and tests: always true, they record). Hide a "read menus aloud" option when false.
    get speechAvailable() { return N.speechAvailable(); },
    // Gives keyboard / gamepad focus to a Button, Toggle, Slider, TextField or Interactable (null clears it). Returns false for a
    // disabled one. Throws, saying why, when the entity cannot take focus.
    focus(target) { return N.uiFocus(target === null || target === undefined ? null : entityHandle(target, "ui.focus(target)")); },
    // The topmost visible widget (Button, Toggle, Slider, TextField, Panel, ScrollList... or an Interactable, also one in world space,
    // seen through the camera that draws at the point; a screen-space widget wins over a world one) under the screen point, or null over
    // empty space or what a ScrollList clips away. x, y in design pixels, y down, like ui.rectOf.
    widgetAt(x, y) {
      if (typeof x !== "number" || typeof y !== "number" || !Number.isFinite(x) || !Number.isFinite(y)) throw new Error(`ui.widgetAt(x, y) expects two numbers (design pixels, y down), e.g. ui.widgetAt(640, 360), but got ${inspect(x)}, ${inspect(y)}`);
      return entityOf(N.uiWidgetAt(x, y));
    },
    // Drives hover, press and click like the mouse from a point of your own (a gamepad cursor, a test), from the next UI update on.
    // setPointer(null) gives the pointer back to the real mouse.
    setPointer(x, y, o = {}) {
      if (x === null && y === undefined) { N.uiSetPointer(); return; }
      if (typeof x !== "number" || typeof y !== "number" || !Number.isFinite(x) || !Number.isFinite(y)) throw new Error(`ui.setPointer(x, y, { down }) expects two numbers (design pixels, y down), e.g. ui.setPointer(640, 360, { down: true }), or null to give the pointer back to the mouse, but got ${inspect(x)}, ${inspect(y)}`);
      if (o === null || typeof o !== "object" || (o.down !== undefined && typeof o.down !== "boolean")) throw new Error(`ui.setPointer(x, y, { down }): the third argument is an options object such as { down: true }, but got ${inspect(o)}`);
      N.uiSetPointer(x, y, o.down ?? false);
    },
    // True when the pointer (the mouse, or the one of setPointer) is over a visible widget or Panel at the last UI update.
    get pointerOverUi() { return N.uiPointerState()[0]; },
    // True when the wheel of this frame scrolled a ScrollList: input.mouse.wheel reads 0 then.
    get wheelConsumed() { return N.uiPointerState()[1]; },
    get focused() { return entityOf(N.uiState()[0]); },
    get hovered() { return entityOf(N.uiState()[1]); },
    // The drag in progress, or null: { source: Entity, payload, from: {x, y}, x, y, target: Entity | null, accepts }. Truthy exactly while
    // a draggable widget is being dragged, so a script that reads the pointer for the map can test `if (ui.dragging) return;`.
    get dragging() {
      const d = N.uiDragState();
      if (d === null) return null;
      const th = d.target === null ? null : N.find(d.target), sh = N.find(d.id);
      return { source: sh === null ? null : entityOf(sh), payload: d.payload, from: { x: d.from[0], y: d.from[1] }, x: d.x, y: d.y,
        target: th === null ? null : entityOf(th), accepts: d.accepts };
    },
    // Says whether a widget takes drops: true, false, a function ({ source, payload, x, y }) => boolean asked while a drag is over it, or
    // null to remove the rule. A drag over a widget with no rule (or a descendant of one) is refused; the nearest ancestor with a rule counts.
    setDropTarget(target, rule) {
      const h = entityHandle(target, "ui.setDropTarget(widget, rule)");
      if (rule !== null && typeof rule !== "boolean" && typeof rule !== "function") throw new Error(`ui.setDropTarget(widget, rule): rule is true, false, a function ({ source, payload }) => boolean, or null to remove it, but got ${inspect(rule)}`);
      dropFns.delete(h);
      if (typeof rule === "function") dropFns.set(h, bindUntrusted(rule));
      N.uiSetDropTarget(h, rule === null ? 0 : typeof rule === "function" ? 3 : rule ? 1 : 2);
    },
    // The same for a drop over no widget (the map): true by default; false refuses; a function ({ source, payload, x, y }) => boolean can look at the map.
    setWorldDropTarget(rule) {
      if (rule !== null && typeof rule !== "boolean" && typeof rule !== "function") throw new Error(`ui.setWorldDropTarget(rule): rule is true, false, a function ({ source, payload, x, y }) => boolean, or null for the default (true), but got ${inspect(rule)}`);
      worldDropFn = typeof rule === "function" ? bindUntrusted(rule) : null;
      N.uiSetDropTarget(null, rule === null ? 0 : typeof rule === "function" ? 3 : rule ? 1 : 2);
    },
    // The widget that follows the pointer during the drag (its centre under the pointer, ignored by hit tests). Call it from the
    // dragStart handler; the engine only moves it, so hide or destroy it in drop / dragCancel. null stops it.
    setDragImage(target) { N.uiSetDragImage(target === null || target === undefined ? null : entityHandle(target, "ui.setDragImage(widget)")); },
    // Ends the drag in progress with a dragCancel event (reason "script"). Does nothing when nothing is dragged.
    cancelDrag() { N.uiCancelDrag(); },
    // The tooltip on screen now, or null: { title, lines: [text], rect: [x, y, w, h] in pixels, source, widget }.
    get tooltip() { return N.uiTooltipView(); },
    // Seconds the pointer rests on a widget before its tooltip shows (factoria.json "ui": {"tooltipDelay"}, default 0.5).
    get tooltipDelay() { return N.uiTooltipDelay(); },
    set tooltipDelay(v) { N.uiSetTooltipDelay(v); },
    // Shows a tooltip now at a screen point (design pixels): for what is not a widget. `content` is a string (a locale key or the
    // text) or { title, lines: [text | { text, color }], args }. It stays until ui.hideTooltip(), the pointer moving more than 5 px or a scene load.
    showTooltip(content, at) {
      if (at === null || typeof at !== "object" || typeof at.x !== "number" || typeof at.y !== "number" || !Number.isFinite(at.x) || !Number.isFinite(at.y))
        throw new Error(`ui.showTooltip(content, { x, y }) expects the screen point (design pixels, y down) as the second argument, e.g. ui.showTooltip("Market", { x: 640, y: 360 }), but got ${inspect(at)}`);
      N.uiTooltipShow(plain(content), at.x, at.y);
    },
    hideTooltip() { N.uiTooltipHide(); },
    // The tooltip of a widget: content (the same shapes as the widget's `tooltip` field), a function that returns the content (or null
    // for none) each time the tooltip is about to show, or null to remove it. A function is asked every frame while the pointer is on the widget.
    setTooltip(target, what) {
      const h = entityHandle(target, "ui.setTooltip(entity, tooltip)");
      tooltipFns.delete(h);
      N.uiSetTooltipFn(h, false);
      if (typeof what === "function") {
        tooltipFns.set(h, bindUntrusted(what));
        N.uiSetTooltipFn(h, true);
        return;
      }
      if (what !== null && typeof what !== "string" && (typeof what !== "object" || Array.isArray(what)))
        throw new Error(`ui.setTooltip(entity, tooltip): tooltip is a string, { title, lines }, a function that returns one, or null, but got ${inspect(what)}`);
      const e = entityOf(h);
      const kind = ["Button", "Toggle", "Slider", "TextField", "Panel", "ScrollList", "TouchStick", "TouchButton", "Captions", "Video", "Chart", "CameraView", "UiMeter"].find((k) => e.has(k));
      if (!kind) throw new Error(`ui.setTooltip(entity, tooltip): '${e.id}' is not a widget (it has no Panel, Button, Toggle, Slider, TextField, ScrollList, Chart or UiMeter component), so it has no tooltip. For something else use ui.setWorldTooltip or ui.showTooltip.`);
      e.set(kind, { tooltip: what });
    },
    // A function (x, y) => content | null asked while the pointer rests on no widget, for what the player points at in the world (a building).
    // null removes it. It lasts until the scene unloads.
    setWorldTooltip(fn) {
      if (fn !== null && typeof fn !== "function") throw new Error(`ui.setWorldTooltip(fn) expects a function (x, y) => content | null, or null to remove it, but got ${inspect(fn)}`);
      worldTooltipFn = bindUntrusted(fn);
      N.uiSetWorldTooltipFn(fn !== null);
    },
  };
  const tooltipFns = new Map();  // widget handle -> function, ui.setTooltip
  const dropFns = new Map();     // widget handle -> function, ui.setDropTarget
  let worldDropFn = null;
  // What the engine asks while a drag is over a target whose rule is a function (UiSystem drop hooks): the answer as a boolean.
  function dropInfo(d) {
    const sh = N.find(d.id);
    return { source: sh === null ? null : entityOf(sh), payload: d.payload, x: d.x, y: d.y };
  }
  function dropAccepts(h, d) { const fn = dropFns.get(h); return fn ? fn(dropInfo(d)) === true : false; }
  function worldDropAccepts(d) { return worldDropFn ? worldDropFn(dropInfo(d)) === true : false; }
  let worldTooltipFn = null;
  // What the engine asks when the pointer rests (UiSystem tooltip hooks): the answer as plain data, null for none or an error.
  function tooltipFor(h) {
    const fn = tooltipFns.get(h);
    return fn ? plain(fn(entityOf(h))) ?? null : null;
  }
  function worldTooltip(x, y) {
    return worldTooltipFn ? plain(worldTooltipFn(x, y)) ?? null : null;
  }

  const assets = {
    // Reads the files ahead of time, a few per frame: returns a handle { progress, done, promise, ... } like scene.preload.
    // options.fullTextures: streamed textures arrive with every mip level.
    preload(paths, options) {
      if (!Array.isArray(paths) || paths.length === 0 || paths.some((p) => typeof p !== "string" || p === ""))
        throw new Error(`assets.preload(paths) expects a non-empty array of project paths such as ["assets/hero.glb", "assets/theme.ogg"], got ${inspect(paths)}`);
      if (options !== undefined && options !== null) {
        if (typeof options !== "object" || Array.isArray(options)) throw new Error(`assets.preload(paths, options): \`options\` must be an object such as {fullTextures: true}, got ${inspect(options)}`);
        for (const k of Object.keys(options)) {
          if (k === "fullTextures") continue;
          const sug = closest(k, ["fullTextures"]);
          throw new Error(`assets.preload: \`options.${k}\` is not an option.${sug ? ` Did you mean \`${sug}\`?` : ""} Allowed: fullTextures.`);
        }
        if (options.fullTextures !== undefined && typeof options.fullTextures !== "boolean") throw new Error(`assets.preload: \`options.fullTextures\` must be true or false, got ${inspect(options.fullTextures)}`);
      }
      return preloadStart(1, paths, `assets.preload([${paths.length} files])`, options && options.fullTextures ? { fullTextures: true } : undefined);
    },
    // Pixel size { width, height } of the texture file at `path` (project-relative), as the renderer and entity.bounds() see it.
    // 32 x 32 (the missing-texture checker) when the file is missing or unreadable.
    textureSize(path) {
      if (typeof path !== "string" || path === "") throw new Error(`assets.textureSize(path) expects a project path such as "assets/hero.png", got ${inspect(path)}`);
      const s = N.textureSize(path);
      return { width: s[0], height: s[1] };
    },
  };

  const math = {
    clamp: (v, lo, hi) => (v < lo ? lo : v > hi ? hi : v),
    lerp: (a, b, t) => a + (b - a) * t,
    inverseLerp: (a, b, v) => (b !== a ? (v - a) / (b - a) : 0),
    remap: (v, a0, a1, b0, b1) => b0 + (b1 - b0) * (a1 !== a0 ? (v - a0) / (a1 - a0) : 0),
    damp: (cur, target, smoothing, dt) => cur + (target - cur) * (1 - Math.exp(-smoothing * dt)),
    moveTowards: (cur, target, maxDelta) => (Math.abs(target - cur) <= maxDelta ? target : cur + Math.sign(target - cur) * maxDelta),
    approach: (cur, target, maxDelta) => (Math.abs(target - cur) <= maxDelta ? target : cur + Math.sign(target - cur) * maxDelta),
    sign: (v) => (v > 0 ? 1 : v < 0 ? -1 : 0),
    degToRad: (d) => d * Math.PI / 180,
    radToDeg: (r) => r * 180 / Math.PI,
    wrapAngle(a) { a = (a + 180) % 360; if (a < 0) a += 360; return a - 180; },
  };

  const fa = {
    call(name, args = {}) {
      const r = N.callCommand(name, plain(args));
      if (!r.ok) {
        const err = r.error || {};
        let hint = err.hint;
        // The mesh, vfx and anim commands of developer tools are not in a shipped game: say which script API a game uses instead.
        const api = err.code === "unknown_command" && /^(mesh|vfx|anim)\./.exec(String(name));
        if (api) hint = `${hint ? hint + " " : ""}A shipped game does not have ${api[1] === "vfx" ? "the vfx.check, vfx.budget and vfx.filmstrip" : api[1] === "mesh" ? "the mesh.* tool" : "the anim.* tool"} commands (CLI, editor, MCP); ` +
          (api[1] === "anim" ? "play clips with the Animator component (entity.animator)." : `use the \`${api[1]}\` script API.`);
        const e = new Error(`${name} failed: ${err.message || "unknown error"}` + (hint ? ` (hint: ${hint})` : ""));
        e.code = err.code; e.hint = hint;
        if (err.data !== undefined) e.data = err.data; // structured details, e.g. the report of a ToolError(message, hint, data)
        throw e;
      }
      return r.result;
    },
    commands() { return N.commands(); },
    progress(message) { N.reportProgress(String(message)); },
  };

  // vfx.play(effect, { position, entity, rotation, scale, speed, loop }) -> the entity that plays the effect (null when 64 effects already
  // play). The effect is a *.vfx.json (docs/PARTICLES.md, "Effect documents"); a file with errors throws with the JSON pointer.
  const vfx = {
    play(effect, options = {}) {
      if (typeof effect !== "string" || !effect)
        throw new Error(`vfx.play(effect, options): effect is the path of an effect document such as "assets/vfx/hit.vfx.json", but got ${inspect(effect)}`);
      if (!isObj(options) || Array.isArray(options))
        throw new Error(`vfx.play(effect, options): options is an object like { position: [120, 64], scale: 2 }, but got ${inspect(options)}`);
      const r = fa.call("vfx.play", { effect, ...plain(options) });
      return r.id === null ? null : entityOf(N.find(r.id));
    },
    stop(entity, options = {}) {
      if (!(entity instanceof Entity) && typeof entity !== "string")
        throw new Error(`vfx.stop(entity, options): entity is what vfx.play returned (or its id), but got ${inspect(entity)}`);
      if (!isObj(options) || Array.isArray(options))
        throw new Error(`vfx.stop(entity, options): options is an object like { immediate: true }, but got ${inspect(options)}`);
      fa.call("vfx.stop", { id: plain(entity), immediate: !!options.immediate });
    },
    playing() { return fa.call("vfx.list").playing; },
  };

  // timeline.play(target?, { from, loop }) / stop(entity?) / seek(t, entity?) / state(entity?): the timeline documents (*.timeline.json,
  // docs/animation/ANIMATION_TIMELINE.md). `target` is an Entity with a Timeline component (or its id), or the path of a document
  // ("assets/timelines/intro.timeline.json"): a path plays it on the Timeline entity that has it, or on one the call makes.
  const timeline = {
    play(target, options = {}) {
      if (!isObj(options) || Array.isArray(options))
        throw new Error(`timeline.play(target, options): options is an object like { from: 4, loop: true }, but got ${inspect(options)}`);
      const args = {};
      if (target instanceof Entity) args.entity = plain(target);
      else if (typeof target === "string" && /\.timeline\.json$/i.test(target)) args.path = target;
      else if (typeof target === "string" && target) args.entity = target;
      else if (target !== undefined && target !== null)
        throw new Error(`timeline.play(target, options): target is an entity with a Timeline, its id, or the path of a document such as "assets/timelines/intro.timeline.json", but got ${inspect(target)}`);
      if (options.from !== undefined) args.from = options.from;
      if (options.loop !== undefined) args.loop = !!options.loop;
      return fa.call("timeline.play", args);
    },
    stop(entity) {
      if (entity !== undefined && entity !== null && !(entity instanceof Entity) && typeof entity !== "string")
        throw new Error(`timeline.stop(entity): entity is an entity with a Timeline or its id (none = every timeline), but got ${inspect(entity)}`);
      fa.call("timeline.stop", entity === undefined || entity === null ? {} : { entity: plain(entity) });
    },
    seek(t, entity) {
      if (typeof t !== "number" || !Number.isFinite(t) || t < 0)
        throw new Error(`timeline.seek(t, entity): t is a number of seconds from 0 such as 12.5, but got ${inspect(t)}`);
      return fa.call("timeline.seek", entity === undefined || entity === null ? { t } : { t, entity: plain(entity) });
    },
    state(entity) {
      return fa.call("timeline.state", entity === undefined || entity === null ? {} : { entity: plain(entity) }).timelines;
    },
  };

  // voxel.getAt(entity, where) / setAt(entity, where, value) / dig(entity, point, radius) / fillSphere(entity, point, radius, value) /
  // raycast(entity, origin, direction, maxDistance): the cells of a VoxelVolume (docs/SCRIPTING.md, "Voxel volumes") through the
  // voxel.* game commands. `where` is a world point (Vec3, {x, y, z} or [x, y, z]) or { cell: [x, y, z] }; radius and distances
  // are world units. The engine meshes the chunks in the fixed steps: the step that runs the edit (a script's) or the first one after it (a call from outside) starts the meshing and the next step adopts it before its physics, so the mesh is drawn and the collider is in the physics from that next step on. The editor's edit mode runs no fixed steps and meshes once per frame.
  const voxelWhere = (where, fn) => {
    if (isObj(where) && !Array.isArray(where) && !(where instanceof Entity) && where.cell !== undefined) {
      const c = where.cell;
      if (!Array.isArray(c) || c.length !== 3 || !c.every((n) => Number.isInteger(n)))
        throw new Error(`voxel.${fn}: { cell } expects [x, y, z] whole numbers such as { cell: [3, 10, 4] }, but got ${inspect(where.cell)}`);
      return { cell: c };
    }
    return { position: vecArr(where, 3, `voxel.${fn}(entity, where) \`where\` (a world point or { cell: [x, y, z] })`) };
  };
  const voxelEntity = (entity, fn) => {
    if (!(entity instanceof Entity) && !(typeof entity === "string" && entity))
      throw new Error(`voxel.${fn}(entity, ...): entity is the Entity with a VoxelVolume component (or its id), but got ${inspect(entity)}`);
    return plain(entity);
  };
  const voxel = {
    getAt(entity, where) {
      return fa.call("voxel.get_at", { entity: voxelEntity(entity, "getAt"), ...voxelWhere(where, "getAt") }).value;
    },
    setAt(entity, where, value) {
      if (!Number.isInteger(value) || value < 0 || value > 255)
        throw new Error(`voxel.setAt(entity, where, value): value is a palette index, a whole number 0..255 (0 digs the cell), but got ${inspect(value)}`);
      return fa.call("voxel.set_at", { entity: voxelEntity(entity, "setAt"), ...voxelWhere(where, "setAt"), value }).changed;
    },
    dig(entity, point, radius) {
      if (typeof radius !== "number" || !Number.isFinite(radius) || radius < 0)
        throw new Error(`voxel.dig(entity, point, radius): radius is a number of world units from 0 such as 0.5, but got ${inspect(radius)}`);
      return fa.call("voxel.dig", { entity: voxelEntity(entity, "dig"), position: vecArr(point, 3, "voxel.dig(entity, point, radius) `point`"), radius }).changed;
    },
    fillSphere(entity, point, radius, value) {
      if (typeof radius !== "number" || !Number.isFinite(radius) || radius < 0)
        throw new Error(`voxel.fillSphere(entity, point, radius, value): radius is a number of world units from 0 such as 0.5, but got ${inspect(radius)}`);
      if (!Number.isInteger(value) || value < 1 || value > 255)
        throw new Error(`voxel.fillSphere(entity, point, radius, value): value is a palette index, a whole number 1..255 (voxel.dig removes cells), but got ${inspect(value)}`);
      return fa.call("voxel.fill_sphere", { entity: voxelEntity(entity, "fillSphere"), position: vecArr(point, 3, "voxel.fillSphere(entity, point, radius, value) `point`"), radius, value }).changed;
    },
    raycast(entity, origin, direction, maxDistance = 100) {
      if (typeof maxDistance !== "number" || !Number.isFinite(maxDistance) || maxDistance <= 0)
        throw new Error(`voxel.raycast(entity, origin, direction, maxDistance): maxDistance is a number of world units above 0 (default 100), but got ${inspect(maxDistance)}`);
      const r = fa.call("voxel.raycast", {
        entity: voxelEntity(entity, "raycast"),
        origin: vecArr(origin, 3, "voxel.raycast(entity, origin, direction) `origin`"),
        direction: vecArr(direction, 3, "voxel.raycast(entity, origin, direction) `direction`"),
        maxDistance,
      });
      if (!r.hit) return null;
      const { hit, ...rest } = r;
      return rest;
    },
  };

  // ragdoll.activate / recover / hit / grab / release: the ragdoll.* commands (docs/animation/ANIMATION_RAGDOLL.md).
  // activate and recover return the Ragdoll.state they left; hit { state, bone, knockedDown, ignored }; grab { state,
  // joint }; release how many holds it took away.
  const ragdollEntity = (entity, fn) => {
    if (!(entity instanceof Entity) && !(typeof entity === "string" && entity))
      throw new Error(`ragdoll.${fn}(entity, ...): entity is the Entity with a Ragdoll component (or its id), but got ${inspect(entity)}`);
    return plain(entity);
  };
  const ragdoll = {
    activate(entity, options = {}) {
      if (!isObj(options) || options instanceof Entity)
        throw new Error(`ragdoll.activate(entity, options): options is an object like { impulse: [0, 60, -150], bone: "spine_02" }, but got ${inspect(options)}`);
      const args = { entity: ragdollEntity(entity, "activate") };
      if (options.impulse !== undefined && options.impulse !== null) args.impulse = vecArr(options.impulse, 3, "ragdoll.activate(entity, { impulse }) `impulse`");
      if (options.bone !== undefined && options.bone !== null) args.bone = String(options.bone);
      return fa.call("ragdoll.activate", args).state;
    },
    recover(entity) {
      return fa.call("ragdoll.recover", { entity: ragdollEntity(entity, "recover") }).state;
    },
    hit(entity, options) {
      if (!isObj(options) || options instanceof Entity)
        throw new Error(`ragdoll.hit(entity, options): options is an object like { bone: "head", impulse: [0, 0, -20] }, but got ${inspect(options)}`);
      const args = { entity: ragdollEntity(entity, "hit"), impulse: vecArr(options.impulse, 3, "ragdoll.hit(entity, { impulse }) `impulse`") };
      if (options.bone !== undefined && options.bone !== null) args.bone = String(options.bone);
      if (options.point !== undefined && options.point !== null) args.point = vecArr(options.point, 3, "ragdoll.hit(entity, { point }) `point`");
      for (const key of ["duration", "strength"])
        if (options[key] !== undefined && options[key] !== null) args[key] = options[key];
      const { entity: id, ...out } = fa.call("ragdoll.hit", args);
      return out;
    },
    grab(entity, options) {
      if (!isObj(options) || options instanceof Entity || options.to === undefined || options.to === null)
        throw new Error(`ragdoll.grab(entity, options): options is an object like { bone: "hand_r", to: [0, 1.5, 0] } (to: a point or an Entity), but got ${inspect(options)}`);
      const to = options.to instanceof Entity || typeof options.to === "string" ? plain(options.to)
        : vecArr(options.to, 3, "ragdoll.grab(entity, { to }) `to`");
      const args = { entity: ragdollEntity(entity, "grab"), to };
      if (options.bone !== undefined && options.bone !== null) args.bone = String(options.bone);
      for (const key of ["breakForce", "strength"])
        if (options[key] !== undefined && options[key] !== null) args[key] = options[key];
      const { entity: id, ...out } = fa.call("ragdoll.grab", args);
      return out;
    },
    release(entity, options = {}) {
      const args = { entity: ragdollEntity(entity, "release") };
      if (isObj(options) && options.bone !== undefined && options.bone !== null) args.bone = String(options.bone);
      return fa.call("ragdoll.release", args).released;
    },
  };

  // data.table("items").get("sword") / rows() / query({ where, sort, limit }) / find(column, value) / column(name) / ids() / has(id) / count,
  // data.get("items", "sword", "price"), data.tables(): the data tables of the project (*.table.json, docs/DATA_TABLES.md) through the
  // data.* commands. A row is a plain object {column: value} in column order, computed columns evaluated; every call reads the table as it
  // is now (a table edited on disk is read again, "data.reloaded" {table, path} says when), so a script keeps ids, not rows, across frames.
  // rows(), find(), where(), column() and count send the whole table (or every match) through the command: in code that runs every frame
  // keep the ids, or use query({ where, limit }) / get(id), which send only what they ask for. A packaged or Android game reads its
  // tables from the pack or the APK, which never change: there is no reload there.
  const dataTableName = (fn, name) => {
    if (typeof name !== "string" || !name)
      throw new Error(`${fn}: table is the name of a data table such as "items" (assets/data/items.table.json), but got ${inspect(name)}`);
    return name;
  };
  const dataColumnCheck = (table, fn, rows, column) => {
    if (typeof column !== "string" || !column)
      throw new Error(`data.table("${table}").${fn}: column is the name of a column such as "price", but got ${inspect(column)}`);
    if (rows.length && !Object.prototype.hasOwnProperty.call(rows[0], column)) {
      const near = didYouMean(column, Object.keys(rows[0]));
      throw new Error(`data.table("${table}").${fn}: the table has no column "${column}"${near ? ` (did you mean "${near}"?)` : ` (columns: ${Object.keys(rows[0]).join(", ")})`}`);
    }
  };
  const dataSame = (a, b) => (a !== null && typeof a === "object") || (b !== null && typeof b === "object") ? JSON.stringify(a) === JSON.stringify(b) : a === b;
  const data = {
    table(name) {
      dataTableName("data.table(name)", name);
      const table = fa.call("data.list", { table: name }).table; // throws, listing the tables, when there is none
      const query = (args) => fa.call("data.query", { table, ...args }).rows;
      return Object.freeze({
        name: table,
        get(id) {
          if (typeof id !== "string") throw new Error(`data.table("${table}").get(id): id is a row's id such as "sword", but got ${inspect(id)}`);
          return fa.call("data.get", { table, row: id, orNull: true }).row;
        },
        has(id) { return typeof id === "string" && fa.call("data.get", { table, row: id, orNull: true }).row !== null; },
        ids() { return fa.call("data.list", { table }).ids; },
        rows() { return query({}); },
        get count() { return fa.call("data.list", { table }).count; },
        find(column, value) {
          const rows = fa.call("data.query", { table, raw: true }).rows; // the file's text, like where and sort see it
          dataColumnCheck(table, "find(column, value)", rows, column);
          return rows.find((r) => dataSame(r[column], value)) ?? null;
        },
        where(expr) {
          if (typeof expr !== "string") throw new Error(`data.table("${table}").where(expr): expr is a condition over the columns such as "price > 50 and rarity != 'common'", but got ${inspect(expr)}`);
          return query({ where: expr });
        },
        query(options = {}) {
          if (!isObj(options) || Array.isArray(options))
            throw new Error(`data.table("${table}").query(options): options is an object like { where: "price > 50", sort: "-price", limit: 3 }, but got ${inspect(options)}`);
          const args = {};
          if (options.where !== undefined) args.where = options.where;
          if (options.sort !== undefined) args.sort = options.sort;
          if (options.limit !== undefined) args.limit = options.limit;
          return query(args);
        },
        column(column) {
          const rows = query({});
          dataColumnCheck(table, "column(name)", rows, column);
          return rows.map((r) => r[column]);
        },
      });
    },
    get(table, row, column) {
      dataTableName("data.get(table, row, column)", table);
      if (typeof row !== "string") throw new Error(`data.get(table, row, column): row is a row's id such as "sword", but got ${inspect(row)}`);
      if (column === undefined) return fa.call("data.get", { table, row }).row;
      if (typeof column !== "string") throw new Error(`data.get(table, row, column): column is a column's name such as "price", but got ${inspect(column)}`);
      return fa.call("data.get", { table, row, column }).value;
    },
    tables() { return fa.call("data.list").tables; },
  };

  // dialogue.start(entity?, { file, node, vars }) / advance / choose / stop / state / set / snapshot / resume / on: the conversation
  // documents (*.dialogue, docs/DIALOGUE.md). The same as the dialogue.* commands; the events are the game events "dialogue.<name>", so
  // dialogue.on("line", fn) is world.on("dialogue.line", fn) and not a second path.
  const DIALOGUE_EVENTS = ["started", "node", "line", "tag", "choices", "chosen", "call", "ended"];
  function dialogueTarget(entity, what) {
    if (entity === undefined || entity === null) return {};
    if (entity instanceof Entity || (typeof entity === "string" && entity)) return { entity: plain(entity) };
    throw new Error(`${what}: entity is the entity with the DialogueRunner or its id (nothing = the only DialogueRunner of the scene), but got ${inspect(entity)}`);
  }
  const dialogue = {
    start(entity, options) {
      if (options === undefined && isObj(entity) && !(entity instanceof Entity) && !Array.isArray(entity)) { options = entity; entity = undefined; }  // start({ file })
      options = options ?? {};
      if (!isObj(options) || Array.isArray(options))
        throw new Error(`dialogue.start(entity, options): options is an object like { file: "assets/dialogue/elder.dialogue", node: "start", vars: { gold: 3 } }, but got ${inspect(options)}`);
      const args = dialogueTarget(entity, "dialogue.start(entity, options)");
      if (options.file !== undefined) {
        if (typeof options.file !== "string" || !options.file)
          throw new Error(`dialogue.start(entity, options): options.file is the path of a document such as "assets/dialogue/elder.dialogue", but got ${inspect(options.file)}`);
        args.path = options.file;
      }
      if (options.node !== undefined) {
        if (typeof options.node !== "string" || !options.node)
          throw new Error(`dialogue.start(entity, options): options.node is the name of a node of the document, but got ${inspect(options.node)}`);
        args.node = options.node;
      }
      if (options.vars !== undefined) {
        if (!isObj(options.vars) || Array.isArray(options.vars))
          throw new Error(`dialogue.start(entity, options): options.vars is an object { name: value } of declared variables, but got ${inspect(options.vars)}`);
        args.variables = plain(options.vars);
      }
      return fa.call("dialogue.start", args);
    },
    advance(entity) { return fa.call("dialogue.advance", dialogueTarget(entity, "dialogue.advance(entity)")); },
    choose(choice, entity) {
      const args = dialogueTarget(entity, "dialogue.choose(choice, entity)");
      if (typeof choice === "number" && Number.isInteger(choice) && choice >= 0) args.index = choice;
      else if (typeof choice === "string" && choice) args.id = choice;
      else throw new Error(`dialogue.choose(choice, entity): choice is the position of the option (0 is the first listed) or its line id, but got ${inspect(choice)}`);
      return fa.call("dialogue.choose", args);
    },
    stop(entity) { return fa.call("dialogue.stop", dialogueTarget(entity, "dialogue.stop(entity)")); },
    state(entity) { return fa.call("dialogue.state", dialogueTarget(entity, "dialogue.state(entity)")); },
    set(name, value, entity) {
      if (typeof name !== "string" || !name)
        throw new Error(`dialogue.set(name, value, entity): name is the declared variable without the $, e.g. "gold", but got ${inspect(name)}`);
      return fa.call("dialogue.set", { ...dialogueTarget(entity, "dialogue.set(name, value, entity)"), name, value: plain(value) });
    },
    snapshot(entity) { return fa.call("dialogue.snapshot", dialogueTarget(entity, "dialogue.snapshot(entity)")).state; },
    resume(state, entity) {
      if (!isObj(state) || Array.isArray(state))
        throw new Error(`dialogue.resume(state, entity): state is what dialogue.snapshot() returned, but got ${inspect(state)}`);
      return fa.call("dialogue.resume", { ...dialogueTarget(entity, "dialogue.resume(state, entity)"), state: plain(state) });
    },
    on(name, fn) {
      if (!DIALOGUE_EVENTS.includes(name)) {
        const sug = closest(String(name), DIALOGUE_EVENTS);
        throw new Error(`dialogue.on(name, fn): unknown event ${inspect(name)}${sug ? ` (did you mean "${sug}"?)` : ""}; use one of ${DIALOGUE_EVENTS.map((n) => `"${n}"`).join(", ")}`);
      }
      if (typeof fn !== "function") throw new Error(`dialogue.on("${name}", fn) expects a function, but got ${inspect(fn)}`);
      return addListener("dialogue." + name, fn, null);
    },
  };

  // plugins.<plugin>.<function>(...args): the functions of the game's native plugins (factoria.json "plugins",
  // docs/EXTENDING.md). A plugin not built for this platform is undefined; one that failed to load throws why on use.
  const plugins = {};
  for (const p of N.pluginList()) {
    const fns = {}, names = p.functions.map((f) => f.name);
    for (const f of names) {
      fns[f] = (...args) => {
        const r = N.pluginCall(p.name, f, plain(args));
        if (r.ok) return r.result;
        const e = new Error(`plugins.${p.name}.${f} failed: ${r.error.message}` + (r.error.hint ? ` (hint: ${r.error.hint})` : ""));
        e.hint = r.error.hint;
        throw e;
      };
    }
    plugins[p.name] = new Proxy(Object.freeze(fns), {
      get(target, key) {
        // `then` and `toJSON` are what await and JSON.stringify probe for: absent, not an error.
        if (typeof key === "symbol" || key in target || key === "then" || key === "toJSON") return target[key];
        if (p.error) throw new Error(`plugins.${p.name}.${key}: the native plugin '${p.name}' is not loaded: ${p.error}`);
        const near = closest(key, names);
        throw new Error(`plugins.${p.name}.${key}: the plugin '${p.name}' has no function '${key}'.` +
          (near ? ` Did you mean '${near}'?` : "") + ` It has: ${names.join(", ") || "no functions"}.`);
      },
    });
  }
  Object.freeze(plugins);

  // ====================================================================================================== platform
  // Store and platform services: achievements, stats, leaderboards, cloud saves, purchases, overlay, presence, integrity
  // (docs/PLATFORM.md). Every call returns a Promise. A programmer's mistake (an id the catalog in factoria.json does not
  // declare, a wrong argument) throws at once; a store failure rejects with an Error that has .code and .hint. Answers that
  // arrive later settle the promises, and events reach platform.on listeners, at the start of the next engine frame.
  const PLATFORM_SERVICES = ["achievements", "stats", "leaderboards", "cloudSave", "purchases", "overlay", "presence", "integrity", "ads", "remotePlay", "ownership", "http", "wallet"];
  const PLATFORM_EVENTS = ["purchase", "overlay", "player", "remotePlay"];
  const platformPending = new Map();  // request id -> { resolve, reject, label, map }
  let purchaseBacklog = [];           // purchase events nobody was listening for: a paid transaction is never lost
  const quotedList = (names) => names.map((n) => `"${n}"`).join(", ");
  const platformArg = (v) => {
    const s = typeof v === "string" ? JSON.stringify(v) : inspect(v);
    return s.length > 40 ? s.slice(0, 37) + "..." : s;
  };
  const platformLabel = (name, args) => `platform.${name}(${args.filter((a) => a !== undefined).map(platformArg).join(", ")})`;

  function platformSettle(entry, a) {
    if (a.ok) {
      let value;
      try { value = entry.map ? entry.map(a.result) : a.result; }
      catch (e) { entry.reject(new Error(`${entry.label} failed: the answer could not be read (${e.message})`)); return; }
      entry.resolve(value);
      return;
    }
    const err = a.error || {};
    const e = new Error(`${entry.label} failed: ${err.message || "unknown error"}` + (err.hint ? ` (hint: ${err.hint})` : ""));
    e.code = err.code;
    e.hint = err.hint || "";
    entry.reject(e);
  }
  function platformCall(method, label, args, map) {
    const r = N.platformStart(method, plain(args));
    if (r.mistake) {
      const e = new Error(`${label}: ${r.mistake.message}` + (r.mistake.hint ? ` (hint: ${r.mistake.hint})` : ""));
      e.hint = r.mistake.hint || "";
      throw e;
    }
    return new Promise((resolve, reject) => {
      const entry = { resolve, reject, label, map };
      // Answered inside the call: no need to wait for a frame. It settles in the next microtask, so that a rejection never
      // happens before the caller could attach its handler (the engine reports a rejection nobody handles as a script error).
      if (r.answer) Promise.resolve().then(() => platformSettle(entry, r.answer));
      else platformPending.set(r.id, entry);
    });
  }
  const noResult = () => undefined;
  // With Steam the player is proved by a session ticket (the validator asks Steam who it belongs to); every other store sends none.
  // A ticket is kept for a minute and the calls in that minute share it: each one would otherwise start a ticket in Steam that
  // stays alive on the player's account (the steam plugin cancels every ticket five minutes after it gave it, so a ticket reused for
  // one minute is always far inside its life; keep this well under the plugin's 300 s).
  const STEAM_PROOF_REUSE_MS = 60000;
  let steamChallengeCounter = 0;
  let steamProofKept = null;  // { player, at, proof: { ticket, identity } }
  let steamProofAsking = null;  // { player, promise }: a ticket that Steam is still making
  let steamClockSkewMs = 0;  // game.advanceClock in a test moves the time the kept ticket is judged by (every test starts at 0)
  const steamNowMs = () => N.nowMs() + steamClockSkewMs;
  async function steamTicketProof() {
    const info = N.platformInfo();
    if (info.backend !== "steam" || !info.services.includes("integrity")) return {};
    const player = info.player && info.player.id ? info.player.id : "x";
    if (steamProofKept && steamProofKept.player === player && steamNowMs() - steamProofKept.at < STEAM_PROOF_REUSE_MS) return steamProofKept.proof;
    if (steamProofAsking && steamProofAsking.player === player) return steamProofAsking.promise;
    const challenge = `factoria-wallet-${++steamChallengeCounter}-${player}`;
    const asking = { player, promise: null };
    asking.promise = platformCall("integrity.token", "platform.wallet (Steam ticket)", { challenge }).then((r) => {
      if (steamProofAsking === asking) steamProofAsking = null;
      const proof = { ticket: r.token, identity: challenge };
      steamProofKept = { player, at: steamNowMs(), proof };
      return proof;
    }, (e) => {
      if (steamProofAsking === asking) steamProofAsking = null;
      throw e;
    });
    steamProofAsking = asking;
    return asking.promise;
  }
  // A backend answers the entries of a daily or weekly board as { entries, periodStart, periodEnd } when its store says when the
  // period runs; the game still gets the array, with those two as properties of it (ISO 8601 UTC text).
  function leaderboardEntries(r) {
    if (Array.isArray(r) || !isObj(r) || !Array.isArray(r.entries)) return r;
    const list = r.entries.slice();
    if (r.periodStart) list.periodStart = r.periodStart;
    if (r.periodEnd) list.periodEnd = r.periodEnd;
    return list;
  }
  function deliverPlatformEvent(name, data) {
    const key = "platform." + name;
    if (listeners.get(key)?.size) emitToListeners(key, data, null);
    else if (name === "purchase" && purchaseBacklog.length < 100) purchaseBacklog.push({ name, data });
  }
  // Called by the engine at the start of every frame with what arrived since the last one.
  function platformDeliver(answers, events) {
    for (const a of answers) {
      const entry = platformPending.get(a.id);
      if (!entry) continue;  // asked before a reset: nobody is waiting
      platformPending.delete(a.id);
      platformSettle(entry, a);
    }
    const queue = purchaseBacklog.concat(events);
    purchaseBacklog = [];
    for (const ev of queue) deliverPlatformEvent(ev.name, ev.data);
  }
  function platformReset() { platformPending.clear(); purchaseBacklog = []; }

  const platformStats = {
    get(id) { return platformCall("stats.get", platformLabel("stats.get", [id]), { id }, (r) => r.value); },
    set(id, value) { return platformCall("stats.set", platformLabel("stats.set", [id, value]), { id, value }, (r) => r.value); },
    // Resolves with the new value. An int stat needs a whole delta. The fake store (development, tests) adds on the value it holds
    // when it serves the request, so two adds made in one frame both count; a real store gets a get, then a set.
    add(id, delta) {
      if (typeof delta !== "number" || !Number.isFinite(delta))
        throw new Error(`${platformLabel("stats.add", [id, delta])}: delta must be a finite number, e.g. platform.stats.add("wins", 1), got ${platformArg(delta)}`);
      if (N.platformInfo().backend === "fake") return platformCall("stats.add", platformLabel("stats.add", [id, delta]), { id, delta }, (r) => r.value);
      return platformStats.get(id).then((v) => platformStats.set(id, v + delta));
    },
  };
  const platform = {
    // "fake" (development, tests), "none" (no store), or the backend plugin's name ("steam", "apple").
    get backend() { return N.platformInfo().backend; },
    // The backend that answers platform.ads: an ads plugin ("admob"), the store backend when it offers ads ("fake"), or "none".
    get adsBackend() { return N.platformInfo().adsBackend; },
    // True in a shipped game, false in development runs and tests: switch off what is only for development with it.
    get release() { return N.platformInfo().release === true; },
    // Does the backend offer the service? One of "achievements", "stats", "leaderboards", "cloudSave", "purchases", "overlay",
    // "presence", "integrity", "ads", "remotePlay", "ownership", "http" (http.fetch: false when the system's HTTP client cannot run on this computer),
    // "wallet" (platform.wallet: true when the game has a validator, factoria.json platform.validator.url).
    has(service) {
      if (!PLATFORM_SERVICES.includes(service)) {
        const sug = closest(String(service), PLATFORM_SERVICES);
        throw new Error(`platform.has(service): unknown service ${platformArg(service)}${sug ? ` (did you mean "${sug}"?)` : ""}; use one of ${quotedList(PLATFORM_SERVICES)}`);
      }
      return N.platformInfo().services.includes(service);
    },
    // The last known player { id, name, signedIn } (from signIn and "player" events).
    get player() { return N.platformInfo().player; },
    signIn() { return platformCall("player.signIn", "platform.signIn()", {}); },
    // on(event, fn): "purchase" { status, productId, transactionId, receipt }, "overlay" { open }, "player" { id, name, signedIn },
    // "remotePlay" { status: "connected" | "disconnected", session }.
    // Returns the function that stops listening. Listeners end with the scene, like ui.on.
    on(event, fn) {
      if (!PLATFORM_EVENTS.includes(event)) {
        const sug = closest(String(event), PLATFORM_EVENTS);
        throw new Error(`platform.on(event, fn): unknown event ${platformArg(event)}${sug ? ` (did you mean "${sug}"?)` : ""}; use one of ${quotedList(PLATFORM_EVENTS)}`);
      }
      if (typeof fn !== "function")
        throw new Error(`platform.on("${event}", fn) expects a function, e.g. platform.on("${event}", (e) => console.log(e)), but got ${platformArg(fn)}`);
      const off = addListener("platform." + event, (data) => fn(data), null);
      if (event === "purchase" && purchaseBacklog.length)  // transactions that arrived before anyone listened
        Promise.resolve().then(() => { const queue = purchaseBacklog; purchaseBacklog = []; for (const ev of queue) deliverPlatformEvent(ev.name, ev.data); });
      return off;
    },
    achievements: {
      unlock(id) { return platformCall("achievements.unlock", platformLabel("achievements.unlock", [id]), { id }); },
      // fraction 0..1; 1 unlocks it.
      progress(id, fraction) { return platformCall("achievements.progress", platformLabel("achievements.progress", [id, fraction]), { id, progress: fraction }); },
      list() { return platformCall("achievements.list", "platform.achievements.list()", {}); },
      // Development only: locks every achievement again.
      reset() { return platformCall("achievements.reset", "platform.achievements.reset()", {}, noResult); },
    },
    stats: platformStats,
    leaderboards: {
      // options.day: "YYYY-MM-DD" on a daily board, to write the board of another day (default: the local date, game.today().iso;
      // game.today().utc.iso, passed to submit and entries alike, gives one board worldwide).
      // options.proof: "replay" (the validator plays the run's input recording again and accepts only the same score; the board
      // declares "proof": "replay"), "limits" (it refuses scores the board's declared limits make impossible) or "none" (the
      // default: the store takes the score as submitted). options.level and options.timeMs (the run's time) feed the limits.
      submit(id, score, options = {}) {
        const o = isObj(options) ? options : {};
        const args = { id, score, day: o.day, proof: o.proof, level: o.level, timeMs: o.timeMs };
        const label = platformLabel("leaderboards.submit", [id, score]);
        const info = N.platformInfo();
        // With Steam a proved score carries the player's session ticket: the validator asks Steam whose score it is. A ticket that
        // cannot be made only leaves it out (a score without proof does not need one; the validator says so for one that does).
        if (info.backend === "steam" && info.services.includes("integrity"))
          return steamTicketProof().then((proof) => platformCall("leaderboards.submit", label, Object.assign(args, proof)), () => platformCall("leaderboards.submit", label, args));
        return platformCall("leaderboards.submit", label, args);
      },
      // range: "top" (default), "around" (the player's neighbours) or "friends"; count 1..100 (default 10); day: "YYYY-MM-DD" on a
      // daily board (the board of that day instead of today's, keyed as submit wrote it).
      entries(id, options = {}) {
        const o = isObj(options) ? options : {};
        return platformCall("leaderboards.entries", platformLabel("leaderboards.entries", [id, options]), { id, range: o.range, count: o.count, day: o.day }, leaderboardEntries);
      },
    },
    cloud: {
      // value: anything JSON can hold. load resolves with it, or undefined when the key does not exist.
      save(key, value) {
        const data = value === undefined || typeof value === "function" ? undefined : JSON.stringify(plain(value));
        if (data === undefined) throw new Error(`${platformLabel("cloud.save", [key, "..."])}: ${platformArg(value)} cannot be saved; use anything JSON can hold (objects, arrays, strings, numbers, booleans, null)`);
        return platformCall("cloud.save", platformLabel("cloud.save", [key, "..."]), { key, data });
      },
      load(key) { return platformCall("cloud.load", platformLabel("cloud.load", [key]), { key }, (r) => (r === null || r === undefined ? undefined : JSON.parse(r.data))); },
      list() { return platformCall("cloud.list", "platform.cloud.list()", {}); },
      remove(key) { return platformCall("cloud.remove", platformLabel("cloud.remove", [key]), { key }, noResult); },
      // stat(key): { exists: false }, or { exists: true, size (bytes), modified (Unix seconds, or null when the store keeps no time) }.
      stat(key) { return platformCall("cloud.stat", platformLabel("cloud.stat", [key]), { key }); },
    },
    remotePlay: {
      // sessions(): the guests connected through Remote Play Together now: [{ id, guestName, guestId, deviceName, formFactor, resolution }].
      sessions() { return platformCall("remotePlay.sessions", "platform.remotePlay.sessions()", {}); },
    },
    purchases: {
      // Titles and prices as the store shows them (ids: catalog ids; all products when omitted).
      products(ids) { return platformCall("purchases.products", platformLabel("purchases.products", [ids]), ids === undefined ? {} : { ids }); },
      // Resolves { status: "purchased" | "pending" | "cancelled", productId, transactionId?, receipt? }. Finish a purchased
      // transaction once the game delivered the goods. With platform.purchases.validate on, "purchased" also carries
      // validated: true and the validator's entitlement, and "pending" carries the reason the validator was not reached.
      buy(id) { return platformCall("purchases.buy", platformLabel("purchases.buy", [id]), { id }); },
      finish(transactionId) { return platformCall("purchases.finish", platformLabel("purchases.finish", [transactionId]), { transactionId }, noResult); },
      restore() { return platformCall("purchases.restore", "platform.purchases.restore()", {}); },
    },
    overlay: {
      // page: "achievements", "leaderboards", "friends" or "store"; id: an achievement, leaderboard or product of the catalog.
      open(page, id) { return platformCall("overlay.open", platformLabel("overlay.open", [page, id]), { page, id }, noResult); },
    },
    presence: {
      // text: what friends see ("" clears it); data: an object of string values.
      set(text, data) { return platformCall("presence.set", platformLabel("presence.set", [text, data]), { text, data }, noResult); },
    },
    ads: {
      // Is a rewarded ad ready at this placement of factoria.json platform.ads.placements? Resolves true or false.
      available(placement) { return platformCall("ads.available", platformLabel("ads.available", [placement]), { placement }, (r) => r.available === true); },
      // Shows a rewarded ad. Resolves { rewarded, reason? }: rewarded true when the player watched it to the end (give the
      // reward only then); otherwise reason is "closedEarly", "noFill" or "consentRefused". It rejects when the network fails.
      showRewarded(placement) { return platformCall("ads.showRewarded", platformLabel("ads.showRewarded", [placement]), { placement }); },
      // What the consent sheets answered: { gdpr, tracking, canShowAds, privacyOptions }.
      consent() { return platformCall("ads.consent", "platform.ads.consent()", {}); },
      // Tells the ad network whether the player is under the age of consent, after the game asked their age (the menu kit's
      // ageGate part does). The engine keeps the answer for the session and sends it to the consent sheet and the network.
      setUnderAge(underAge) { return platformCall("ads.setUnderAge", platformLabel("ads.setUnderAge", [underAge]), { underAge }, noResult); },
      // Opens the consent form where the player changes their ad choices. Only when consent().privacyOptions is "required";
      // resolves { shown } when the form closes (shown false: there was nothing to open).
      privacyOptions() { return platformCall("ads.privacyOptions", "platform.ads.privacyOptions()", {}); },
      // Who plays, from factoria.json platform.ads.audience: "general", "children" or "mixed".
      get audience() { return N.platformInfo().audience; },
      // The answer of setUnderAge: true or false, true for a children's game, null while the game has not asked.
      get underAge() { return N.platformInfo().underAge; },
    },
    wallet: {
      // The currency the game's validator keeps for the player (docs/platform/PLATFORM_VALIDATOR.md, "Currency kept on the server").
      // The number is the server's: the game keeps none. balance() resolves { balances: { gems: 120 }, verified }; spend(currency,
      // amount, key, reason?) resolves { balance, balances, duplicate, verified } and rejects with code "insufficient_funds",
      // "idempotency_conflict", "player_not_verified", "network" (nothing is known: ask the same spend again with the same key)...
      // `key` names ONE spend: the same key asked again takes nothing more, so keep it until the call answered.
      async balance() { return platformCall("wallet.balance", "platform.wallet.balance()", await steamTicketProof()); },
      async spend(currency, amount, key, reason) {
        const proof = await steamTicketProof();
        return platformCall("wallet.spend", platformLabel("wallet.spend", [currency, amount, key, reason]), Object.assign({ currency, amount, key, reason }, proof));
      },
    },
    // Does the player own this game, and which of its DLC? Resolves { owned, kind, dlc: [{ id, owned }], verified, source }: owned is
    // true, false, or null when the store could not tell; kind is "purchased", "familyShared", "free" or "unknown"; verified is true
    // only when the game's validator judged a proof from the store (docs/platform/PLATFORM_API.md, "Ownership"). Without a store
    // backend that offers "ownership" (check platform.has("ownership")) it rejects with code "unavailable", like the other services.
    ownership() { return platformCall("ownership.get", "platform.ownership()", {}); },
    integrity: {
      // challenge: a nonce the game's server made (16 to 500 characters of URL-safe Base64). Resolves { token }: a signed
      // statement that this is the genuine app on a genuine device, for the server to verify and to check the challenge in.
      token(challenge) { return platformCall("integrity.token", platformLabel("integrity.token", [challenge]), { challenge }); },
    },
  };

  // ======================================================================================================== http
  // http.fetch(url, options): one HTTP request to a host that factoria.json "network" declares (docs/NETWORKING.md). It is a
  // platform request like the store calls above: a mistake in the call (an undeclared host, a bad header) throws at once, a
  // failure of the network rejects with an Error that has .code ("network", "unavailable") and .hint, and the answer settles
  // at the start of an engine frame. A server's error status (404, 500) is NOT a failure: the promise resolves with it.
  const HTTP_OPTIONS = ["method", "headers", "body", "timeout"];
  const httpLabel = (url) => `http.fetch(${platformArg(url)})`;
  function httpResponse(label, r) {
    const text = r.text;
    const response = {
      status: r.status,
      ok: r.status >= 200 && r.status < 300,
      // Header names in lower case; a header the server sent twice is joined with ", ".
      headers: Object.freeze(Object.assign({}, r.headers)),
      text,
      // The body parsed as JSON. Throws an Error that says what came back when it is not JSON.
      json() {
        try { return JSON.parse(text); }
        catch (e) {
          const shown = text.length > 60 ? text.slice(0, 57) + "..." : text;
          throw new Error(`${label}: the response body is not JSON (${e.message}); it starts with ${JSON.stringify(shown)}` +
            ` (hint: check response.status and response.headers["content-type"] before response.json())`);
        }
      },
    };
    return Object.freeze(response);
  }
  const http = {
    // fetch(url, { method?, headers?, body?, timeout? }) -> Promise<{ status, ok, headers, text, json() }>
    // method: "GET" (default), "HEAD", "POST", "PUT", "PATCH" or "DELETE". headers: an object of strings. body: a string, or an
    // object / array that is sent as JSON (with Content-Type application/json unless you set one). timeout: seconds, 15 by default.
    fetch(url, options) {
      if (options !== undefined && options !== null && (!isObj(options) || Array.isArray(options)))
        throw new Error(`${httpLabel(url)}: options must be an object like { method: "POST", body: { score: 10 } }, but got ${platformArg(options)}`);
      const o = options || {};
      for (const k of Object.keys(o)) {
        if (HTTP_OPTIONS.includes(k)) continue;
        const sug = closest(k, HTTP_OPTIONS);
        throw new Error(`${httpLabel(url)}: unknown option '${k}'${sug ? ` (did you mean '${sug}'?)` : ""}; use ${quotedList(HTTP_OPTIONS)}`);
      }
      const args = { url };
      if (o.method !== undefined) args.method = o.method;
      let headers = o.headers;
      if (isObj(headers) && !Array.isArray(headers)) headers = Object.assign({}, headers);
      if (o.body !== undefined && o.body !== null) {
        if (typeof o.body === "string") args.body = o.body;
        else if (typeof o.body === "object" || typeof o.body === "number" || typeof o.body === "boolean") {
          args.body = JSON.stringify(plain(o.body));
          if (isObj(headers) && !Array.isArray(headers)) {
            if (!Object.keys(headers).some((h) => h.toLowerCase() === "content-type")) headers["Content-Type"] = "application/json";
          } else if (headers === undefined || headers === null) {
            headers = { "Content-Type": "application/json" };
          }
        } else {
          throw new Error(`${httpLabel(url)}: body must be a string or something JSON can hold (an object, an array), but got ${platformArg(o.body)}`);
        }
      }
      if (headers !== undefined && headers !== null) args.headers = headers;
      if (o.timeout !== undefined) args.timeout = o.timeout;
      const label = httpLabel(url);
      return platformCall("http.fetch", label, args, (r) => httpResponse(label, r));
    },
  };

  // ================================================================================================== websocket
  // websocket.connect(url, options): a WebSocket to a host that factoria.json "network" declares, the same list as http.fetch
  // (docs/NETWORKING.md, "WebSocket"). What happens on the network arrives as events at the start of an engine frame, never in
  // the middle of a script. A mistake in the call (an undeclared host, a bad option) throws at once; a failure of the network is
  // an "error" event followed by a "close" event, and with options.reconnect the connection tries again after a delay that grows
  // (exponential backoff with a jitter that is the same on every run: no rand(), the engine clock). A scene change closes every
  // connection without events: what the old scene's server sends later is dropped.
  const WS_OPTIONS = ["protocols", "headers", "timeout", "maxMessageBytes", "reconnect"];
  const WS_RECONNECT_OPTIONS = ["maxAttempts", "minDelay", "maxDelay", "factor", "jitter"];
  const WS_EVENTS = ["open", "message", "error", "close", "reconnecting"];
  const WS_RECONNECT_DEFAULTS = Object.freeze({ maxAttempts: 10, minDelay: 1, maxDelay: 30, factor: 2, jitter: 0.25 });
  const wsStates = new WeakMap();   // connection -> its state
  // The bytes a DataView shows (its byteOffset and byteLength), as a Uint8Array over the same buffer: the native side reads
  // ArrayBuffers and typed arrays.
  const wsViewBytes = (view) => new Uint8Array(view.buffer, view.byteOffset, view.byteLength);
  const wsByNative = new Map();     // id of the engine's connection -> state (a reconnect gets a new id)
  const wsAll = new Set();          // states of the connections that are not closed for good (waiting to reconnect included)
  const wsWaiting = new Set();      // the ones that wait for their reconnect time
  const wsLocal = [];               // failures made here (a platform with no client): delivered at the next serviceTick
  let wsClock = 0;                  // engine seconds since the last reset, whatever the time scale
  let wsSeq = 0;                    // connections made since the last reset: part of the seed of the jitter
  const wsLabel = (url) => `websocket.connect(${platformArg(url)})`;
  const wsFail = (label, m) => { const e = new Error(`${label}: ${m.message}` + (m.hint ? ` (hint: ${m.hint})` : "")); e.hint = m.hint || ""; return e; };

  // mulberry32: the same sequence for the same seed on every machine.
  function wsRandom(st) {
    st.seed = (st.seed + 0x6D2B79F5) | 0;
    let t = Math.imul(st.seed ^ (st.seed >>> 15), 1 | st.seed);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  }
  // The wait before reconnect number st.attempt (1 for the first): minDelay * factor^(attempt-1), at most maxDelay, moved by up to
  // +-jitter of itself.
  function wsDelay(st) {
    const r = st.reconnect;
    const base = Math.min(r.maxDelay, r.minDelay * Math.pow(r.factor, st.attempt - 1));
    const moved = base * (1 + r.jitter * (wsRandom(st) * 2 - 1));
    return Math.round(Math.min(r.maxDelay, Math.max(0, moved)) * 1000) / 1000;
  }
  function wsNormalizeReconnect(label, v) {
    if (v === undefined || v === null || v === false) return null;
    if (v === true) return Object.assign({}, WS_RECONNECT_DEFAULTS);
    if (!isObj(v) || Array.isArray(v))
      throw new Error(`${label}: reconnect must be true, false or an object like { maxAttempts: 5, minDelay: 1 }, but got ${platformArg(v)}`);
    for (const k of Object.keys(v)) {
      if (WS_RECONNECT_OPTIONS.includes(k)) continue;
      const sug = closest(k, WS_RECONNECT_OPTIONS);
      throw new Error(`${label}: unknown reconnect option '${k}'${sug ? ` (did you mean '${sug}'?)` : ""}; use ${quotedList(WS_RECONNECT_OPTIONS)}`);
    }
    const r = Object.assign({}, WS_RECONNECT_DEFAULTS, v);
    const num = (k, ok, rule) => { if (typeof r[k] !== "number" || Number.isNaN(r[k]) || !ok(r[k])) throw new Error(`${label}: reconnect.${k} must be ${rule}, but got ${platformArg(v[k])}`); };
    num("maxAttempts", (x) => x >= 1 && (x === Infinity || Number.isInteger(x)), "a whole number of 1 or more (Infinity never gives up)");
    num("minDelay", (x) => x > 0 && x < Infinity, "seconds above 0");
    num("maxDelay", (x) => x >= r.minDelay && x < Infinity, "seconds, at least minDelay");
    num("factor", (x) => x >= 1 && x < Infinity, "1 or more");
    num("jitter", (x) => x >= 0 && x <= 1, "a fraction from 0 to 1");
    return r;
  }
  function wsEmit(st, name, data) {
    const list = st.handlers[name];
    if (!list || !list.length) return;
    for (const fn of list.slice()) {
      if (st.dead) return;
      N.guardBegin(`websocket '${name}' handler`, 2.0);
      try { fn.call(st.conn, data); } catch (e) { N.reportError(e, "", `websocket.on('${name}')`); }
      N.guardEnd();
    }
  }
  // Starts one attempt. Returns null, or { message, hint } when the engine refuses the call.
  function wsStart(st) {
    const o = { protocols: st.protocols, headers: st.headers, timeout: st.timeout, maxMessageBytes: st.maxMessageBytes };
    const r = N.wsOpen(st.url, o);
    if (r.mistake) return r.mistake;
    st.state = "connecting";
    if (r.unavailable !== undefined) { wsLocal.push({ st, reason: r.unavailable }); return null; }
    st.id = r.id;
    wsByNative.set(r.id, st);
    return null;
  }
  function wsHandle(st, ev) {
    if (st.dead) return;
    switch (ev.type) {
      case "open":
        st.state = "open"; st.protocol = ev.subprotocol; st.attempt = 0;
        wsEmit(st, "open", { protocol: ev.subprotocol, reconnected: st.opened });
        st.opened = true;
        break;
      case "text": wsEmit(st, "message", { data: ev.data, binary: false }); break;
      case "binary": wsEmit(st, "message", { data: ev.data, binary: true }); break;
      case "error": wsEmit(st, "error", { message: ev.message, hint: ev.hint, httpStatus: ev.httpStatus }); break;
      case "close": {
        if (st.id) wsByNative.delete(st.id);
        st.id = 0; st.protocol = "";
        const will = !!st.reconnect && !st.userClosed && !ev.unavailable && st.attempt < st.reconnect.maxAttempts;
        st.state = will ? "connecting" : "closed";
        wsEmit(st, "close", { code: ev.code, reason: ev.reason, wasClean: ev.wasClean, willReconnect: will });
        if (st.dead) break;
        if (will && !st.userClosed) {
          st.attempt++;
          const delay = wsDelay(st);
          st.retryAt = wsClock + delay;
          wsWaiting.add(st);
          wsEmit(st, "reconnecting", { attempt: st.attempt, delay });
        } else {
          st.state = "closed";
          wsAll.delete(st);
        }
        break;
      }
    }
  }
  function websocketDeliver(list) {
    for (const ev of list) {
      const st = wsByNative.get(ev.id);
      if (!st || st.id !== ev.id) continue;  // a connection of an old scene, or one that was closed: nobody is waiting
      wsHandle(st, ev);
    }
  }
  function wsTick(dt) {
    wsClock += dt;
    if (wsLocal.length) {
      for (const l of wsLocal.splice(0)) {
        if (l.st.dead || l.st.state !== "connecting") continue;
        wsHandle(l.st, { type: "error", message: `WebSocket is not available here: ${l.reason}`,
          hint: "Check websocket.supported before connecting, and play the game on a platform that has a WebSocket client.", httpStatus: 0 });
        wsHandle(l.st, { type: "close", code: 1006, reason: "", wasClean: false, unavailable: true });
      }
    }
    if (wsWaiting.size) {
      for (const st of Array.from(wsWaiting)) {
        if (wsClock < st.retryAt) continue;
        wsWaiting.delete(st);
        const m = wsStart(st);
        if (m) {  // the call is refused now (too many connections open): the attempt fails like any other
          wsLocal.push({ st, reason: m.message });
        }
      }
    }
  }
  function wsReset(testRun) {
    for (const st of wsAll) { st.dead = true; st.state = "closed"; st.id = 0; }
    wsAll.clear(); wsByNative.clear(); wsWaiting.clear(); wsLocal.length = 0;
    wsClock = 0; wsSeq = 0;
    N.wsRelease(0, !!testRun);
  }

  class WebSocketConnection {
    // The address, as given to websocket.connect.
    get url() { return wsStates.get(this).url; }
    // "connecting" (also while it waits to reconnect), "open", "closing" or "closed".
    get readyState() { return wsStates.get(this).state; }
    // The subprotocol the server chose ("" = none); empty until open.
    get protocol() { return wsStates.get(this).protocol; }
    // Reconnects tried since the connection was last open (0 while it is open or after the first connect).
    get attempt() { return wsStates.get(this).attempt; }
    // Bytes that send() accepted and the network has not taken yet.
    get bufferedAmount() { const st = wsStates.get(this); return st.id ? N.wsBuffered(st.id) : 0; }
    // on(event, fn) -> a function that removes the handler. Events: "open" { protocol, reconnected }, "message" { data, binary }
    // (data is a string, or an ArrayBuffer for a binary message), "error" { message, hint, httpStatus }, "close" { code, reason,
    // wasClean, willReconnect }, "reconnecting" { attempt, delay }.
    on(event, fn) {
      const st = wsStates.get(this);
      if (!WS_EVENTS.includes(event)) {
        const sug = closest(String(event), WS_EVENTS);
        throw new Error(`websocket.on(${platformArg(event)}, fn): unknown event${sug ? ` (did you mean '${sug}'?)` : ""}; use ${quotedList(WS_EVENTS)}`);
      }
      if (typeof fn !== "function") throw new Error(`websocket.on(${platformArg(event)}, fn): fn must be a function, but got ${platformArg(fn)}`);
      st.handlers[event].push(bindUntrusted(fn));
      return () => this.off(event, fn);
    }
    off(event, fn) {
      const list = wsStates.get(this).handlers[event];
      const i = list ? list.findIndex((h) => h === fn || h.$orig === fn) : -1;
      if (i >= 0) list.splice(i, 1);
    }
    // send(data) -> true when the message was queued, false when the connection is not open (still connecting, waiting to
    // reconnect, closing or closed). data is a string, an ArrayBuffer or a typed array; to send an object use
    // ws.send(JSON.stringify(obj)). Throws when the data cannot be sent at all (another type, a message over maxMessageBytes).
    send(data) {
      const st = wsStates.get(this);
      const binary = typeof data !== "string";
      if (binary && !(data instanceof ArrayBuffer) && !ArrayBuffer.isView(data))
        throw new Error(`websocket.send(data): data must be a string, an ArrayBuffer or a typed array, but got ${platformArg(data)} (hint: send an object as ws.send(JSON.stringify(obj)))`);
      if (data instanceof DataView) data = wsViewBytes(data);
      if (st.state !== "open" || !st.id) return false;
      const r = N.wsSend(st.id, binary, data, binary ? data.byteLength : 0);
      if (r === true) return true;
      if (r && r.error && r.error.code === "state") return false;
      throw wsFail("websocket.send(data)", r.error);
    }
    // close(code = 1000, reason = ""): starts the closing handshake; a "close" event follows. code is 1000 or 3000 to 4999,
    // reason at most 123 bytes of UTF-8. A connection that waits to reconnect stops waiting. Closing twice does nothing.
    close(code = 1000, reason = "") {
      const st = wsStates.get(this);
      if (typeof code !== "number" || typeof reason !== "string")
        throw new Error(`websocket.close(code, reason): expected a number and a string like ws.close(1000, "bye"), but got ${platformArg(code)} and ${platformArg(reason)}`);
      if (st.state === "closed" || st.state === "closing") return;
      if (st.id) {
        const r = N.wsClose(st.id, code, reason);
        if (r && r.error) throw wsFail("websocket.close(code, reason)", r.error);
        st.userClosed = true; st.state = "closing";
        return;
      }
      st.userClosed = true;
      if (wsWaiting.has(st)) { wsWaiting.delete(st); st.state = "closed"; wsAll.delete(st); }
      // else: an attempt that failed at once is reported at the next frame; its "close" event ends the connection.
    }
  }

  const websocket = {
    // connect(url, options?) -> WebSocketConnection, connecting. url: ws:// or wss://, its host declared in factoria.json "network".
    // options: { protocols?: string[], headers?: { name: value }, timeout?: seconds (15), maxMessageBytes?: number (4194304),
    // reconnect?: true | { maxAttempts = 10, minDelay = 1, maxDelay = 30, factor = 2, jitter = 0.25 } }. Headers are not sent by the
    // browser's WebSocket (web builds): a game for the web leaves them out.
    connect(url, options) {
      const label = wsLabel(url);
      if (typeof url !== "string") throw new Error(`${label}: url must be a string like "wss://game.example.com/room", but got ${platformArg(url)}`);
      if (options !== undefined && options !== null && (!isObj(options) || Array.isArray(options)))
        throw new Error(`${label}: options must be an object like { reconnect: true }, but got ${platformArg(options)}`);
      const o = options || {};
      for (const k of Object.keys(o)) {
        if (WS_OPTIONS.includes(k)) continue;
        const sug = closest(k, WS_OPTIONS);
        throw new Error(`${label}: unknown option '${k}'${sug ? ` (did you mean '${sug}'?)` : ""}; use ${quotedList(WS_OPTIONS)}`);
      }
      if (o.protocols !== undefined && (!Array.isArray(o.protocols) || o.protocols.some((p) => typeof p !== "string")))
        throw new Error(`${label}: protocols must be an array of strings like ["chat.v1"], but got ${platformArg(o.protocols)}`);
      if (o.headers !== undefined && (!isObj(o.headers) || Array.isArray(o.headers) || Object.values(o.headers).some((v) => typeof v !== "string")))
        throw new Error(`${label}: headers must be an object of strings like { Authorization: "Bearer ..." }, but got ${platformArg(o.headers)}`);
      for (const k of ["timeout", "maxMessageBytes"])
        if (o[k] !== undefined && (typeof o[k] !== "number" || !(o[k] > 0)))
          throw new Error(`${label}: ${k} must be a number above 0, but got ${platformArg(o[k])}`);
      const reconnect = wsNormalizeReconnect(label, o.reconnect);
      let seed = 2166136261;
      for (let i = 0; i < url.length; i++) seed = Math.imul(seed ^ url.charCodeAt(i), 16777619);
      const st = {
        conn: null, url, protocols: o.protocols ? o.protocols.slice() : [], headers: Object.assign({}, o.headers),
        timeout: o.timeout, maxMessageBytes: o.maxMessageBytes, reconnect, id: 0, state: "connecting", protocol: "", attempt: 0,
        userClosed: false, opened: false, dead: false, retryAt: 0, seed: (seed ^ Math.imul(wsSeq + 1, 0x9E3779B1)) | 0,
        handlers: { open: [], message: [], error: [], close: [], reconnecting: [] },
      };
      const m = wsStart(st);
      if (m) throw wsFail(label, m);
      wsSeq++;
      const conn = new WebSocketConnection();
      st.conn = conn;
      wsStates.set(conn, st);
      wsAll.add(st);
      return conn;
    },
    // True when this platform has a WebSocket client; false: connect() still returns a connection, which fails with an "error"
    // and a "close" event at the next frame.
    get supported() { return N.wsInfo().supported; },
    // The name of the client that opens connections: "memory" in tests and headless runs, or the platform's ("winhttp",
    // "network" on macOS and iOS, "curl", "socket", "browser"), or "unavailable".
    get backend() { return N.wsInfo().backend; },
    // Why websocket.supported is false ("" when it is true).
    get unsupportedReason() { const i = N.wsInfo(); return i.supported ? "" : i.reason; },
  };

  // ============================================================================================ analytics, remoteConfig
  // Two services on top of http.fetch (docs/ANALYTICS.md): analytics.event(name, props) queues a small event and sends the
  // queue in batches, only after the player consented; remoteConfig.get(key, default) reads values the game's server hands out,
  // cached for offline runs. Both read their section of factoria.json ("analytics", "remoteConfig"); both keep their state in
  // this closure (a scene change does not touch it) and the player's choices in storage under "factoria.*" keys. The engine
  // calls serviceTick every frame with the unscaled dt (the engine clock, never the wall clock), serviceSuspend when the app is
  // suspended and serviceQuit when the game is about to close.
  const SVC_KEY_CONSENT = "factoria.analytics";
  const SVC_KEY_CONFIG = "factoria.remoteConfig";
  const AN_NAME = /^[A-Za-z][A-Za-z0-9_.-]{0,63}$/;
  const AN_LIMITS = Object.freeze({ nameLength: 64, props: 20, keyLength: 40, stringLength: 200, eventBytes: 2048, queue: 500, batch: 100, attempts: 3 });
  const AN_DEFAULTS = Object.freeze({ batch: 20, flushSeconds: 30, timeoutSeconds: 10 });
  const RC_LIMITS = Object.freeze({ bytes: 65536, keys: 500 });
  let anGen = 0, rcGen = 0;        // bumped by a reset: an answer that arrives after it belongs to the old run and is ignored
  let svcClock = 0;                // seconds of engine time since the session started, whatever the time scale
  let svcConfig = null;            // the sections of game.project, read once per session
  const an = { queue: [], inflight: null, failures: 0, retryAt: 0, dropped: 0, requests: [], sent: [], adsAnswer: null, adsAsked: false, warned: false };
  const rc = { started: false, values: {}, source: "default", loading: false, waiters: [], fetched: false };

  function svcSettings() {
    if (svcConfig) return svcConfig;
    const p = N.project() || {};
    svcConfig = { analytics: isObj(p.analytics) ? p.analytics : null, remoteConfig: isObj(p.remoteConfig) ? p.remoteConfig : null,
                  id: typeof p.id === "string" ? p.id : "", version: typeof p.version === "string" ? p.version : "" };
    return svcConfig;
  }
  function svcInTest() { return N.inTestRun(); }  // not cached: a frame may run before the tests start
  function analyticsCfg(what) {
    const a = svcSettings().analytics;
    if (!a || typeof a.endpoint !== "string" || !a.endpoint)
      throw new Error(`${what}: this game has no analytics. Add the section to factoria.json: "analytics": { "endpoint": "https://stats.example.com/events" } ` +
        `(and the endpoint's host to "network".hosts); see docs/ANALYTICS.md. Check analytics.configured before calling it from code shared with other games`);
    // factoria validate rejects a bad number; a game that runs anyway gets the default
    const num = (v, lo, hi, dflt) => (typeof v === "number" && v >= lo && v <= hi ? v : dflt);
    return { endpoint: a.endpoint, batch: Math.floor(num(a.batch, 1, AN_LIMITS.batch, AN_DEFAULTS.batch)), flushSeconds: num(a.flushSeconds, 1, 3600, AN_DEFAULTS.flushSeconds),
             timeoutSeconds: num(a.timeoutSeconds, 0.5, 120, AN_DEFAULTS.timeoutSeconds) };
  }
  function ownConsent() {
    const v = N.storageGet(SVC_KEY_CONSENT);
    return isObj(v) && (v.consent === "granted" || v.consent === "denied") ? v.consent : "unknown";
  }
  // The rule for a game that also shows ads and sets "consentFromAds": until the player answers the analytics question
  // themselves, analytics counts as granted exactly when the ads consent is (gdpr "granted" and tracking "authorized" or
  // "notRequired"). The player's own answer always wins, in both directions; a missing, unknown or refused ads consent never grants.
  function adsGrants() {
    const c = an.adsAnswer;
    return !!c && c.gdpr === "granted" && (c.tracking === "authorized" || c.tracking === "notRequired");
  }
  function analyticsConsent() {
    const own = ownConsent();
    if (own !== "unknown") return own;
    const a = svcSettings().analytics;
    return a && a.consentFromAds === true && adsGrants() ? "granted" : "unknown";
  }
  function analyticsAllowed() { return svcSettings().analytics !== null && analyticsConsent() === "granted"; }
  function askAds() {
    if (an.adsAsked) return;
    const a = svcSettings().analytics;
    if (!a || a.consentFromAds !== true || ownConsent() !== "unknown" || !N.platformInfo().services.includes("ads")) return;
    an.adsAsked = true;
    try { platformCall("ads.consent", "analytics: platform.ads.consent()", {}).then((c) => { an.adsAnswer = isObj(c) ? c : null; }, () => {}); }
    catch (e) { /* no ads here */ }
  }

  function checkEvent(name, props) {
    const L = AN_LIMITS;
    if (typeof name !== "string" || !AN_NAME.test(name))
      throw new Error(`analytics.event(name, props): name must be 1 to ${L.nameLength} characters, start with a letter and use only letters, digits, "_", "." and "-" (like "level_done"), but got ${inspect(name)}`);
    if (props === undefined || props === null) return {};
    if (!isObj(props) || Array.isArray(props))
      throw new Error(`analytics.event("${name}", props): props must be a flat object of strings, numbers and booleans like { level: 3, won: true }, but got ${inspect(props)}`);
    const keys = Object.keys(props);
    if (keys.length > L.props)
      throw new Error(`analytics.event("${name}", props): ${keys.length} props, at most ${L.props} are allowed. Send fewer, or split the event in two`);
    const out = {};
    for (const k of keys) {
      if (!AN_NAME.test(k) || k.length > L.keyLength)
        throw new Error(`analytics.event("${name}", props): the prop name ${inspect(k)} must be 1 to ${L.keyLength} characters, start with a letter and use only letters, digits, "_", "." and "-"`);
      const v = props[k];
      if (typeof v === "number") {
        if (!Number.isFinite(v)) throw new Error(`analytics.event("${name}", props): prop '${k}' is ${v}; numbers must be finite (JSON has no NaN or Infinity)`);
      } else if (typeof v === "string") {
        if (v.length > L.stringLength)
          throw new Error(`analytics.event("${name}", props): prop '${k}' is a text of ${v.length} characters, at most ${L.stringLength} are allowed. Send a short code, never what the player typed`);
      } else if (typeof v !== "boolean" && v !== null) {
        throw new Error(`analytics.event("${name}", props): prop '${k}' is ${inspect(v)}; a prop is a string, a number, a boolean or null (no objects, arrays or undefined). Flatten it into several props`);
      }
      out[k] = v;
    }
    const size = JSON.stringify(out).length;
    if (size > L.eventBytes)
      throw new Error(`analytics.event("${name}", props): the props take ${size} characters, at most ${L.eventBytes} are allowed. Send fewer or shorter props`);
    return out;
  }

  // The date the services keep with what they send or store, "YYYY-MM-DD" in UTC. game.today() refuses inside a step of a
  // match; this one never reaches the game's state.
  function svcToday() {
    const t = N.today(0);
    const pad = (n, w) => String(n).padStart(w, "0");
    return `${pad(t[8], 4)}-${pad(t[9], 2)}-${pad(t[10], 2)}`;
  }

  function analyticsFlush(why) {
    let cfg;
    try { cfg = analyticsCfg("analytics.flush()"); } catch (e) { return Promise.reject(e); }
    if (!analyticsAllowed() || an.queue.length === 0) return Promise.resolve({ sent: 0, ok: true });
    if (an.inflight) return an.inflight;
    const batch = an.queue.splice(0, AN_LIMITS.batch);
    const s = svcSettings();
    const body = { game: s.id, version: s.version, sentOn: svcToday(),
                   events: batch.map((e) => ({ name: e.name, props: e.props, t: e.t })) };
    const copy = () => body.events.map((e) => ({ name: e.name, props: Object.assign({}, e.props), t: e.t }));
    const gen = anGen;
    const settle = (ok, status, error) => {
      if (gen !== anGen) return { sent: 0, ok: false };  // the session was reset (a new test run) while the request was on its way
      an.inflight = null;
      if (svcInTest()) {  // a log for game.analytics.sent() / requests(); a shipped game keeps none
        an.requests.push({ endpoint: cfg.endpoint, reason: why, ok, status, error, events: copy() });
        if (an.requests.length > 200) an.requests.shift();
        if (ok) { an.sent.push(...copy()); if (an.sent.length > 1000) an.sent.splice(0, an.sent.length - 1000); }
      }
      if (ok) { an.failures = 0; return { sent: batch.length, ok: true }; }
      const retriable = status === undefined || status === 408 || status === 429 || status >= 500;
      if (!retriable) {  // the server refused the batch: sending it again cannot help
        console.warn(`analytics: ${cfg.endpoint} answered ${status}; the ${batch.length} events were dropped (a 4xx answer is a refusal). Check the endpoint in factoria.json`);
        an.dropped += batch.length;
        return { sent: 0, ok: false };
      }
      an.failures++;
      an.retryAt = svcClock + Math.min(cfg.flushSeconds * Math.pow(2, an.failures - 1), 600);
      const keep = [];
      for (const e of batch) { e.attempts++; if (e.attempts < AN_LIMITS.attempts) keep.push(e); else an.dropped++; }
      if (analyticsAllowed()) {  // a refusal while the request was on its way forgets the batch, it is not put back
        an.queue = keep.concat(an.queue);
        while (an.queue.length > AN_LIMITS.queue) { an.queue.shift(); an.dropped++; }
      }
      return { sent: 0, ok: false };
    };
    let p;
    try { p = http.fetch(cfg.endpoint, { method: "POST", body, timeout: cfg.timeoutSeconds }); }
    catch (e) { an.queue = batch.concat(an.queue); return Promise.reject(e); }
    an.inflight = p.then((r) => settle(r.ok, r.status), (e) => settle(false, undefined, e && e.message));
    return an.inflight;
  }
  function analyticsAuto(why) {
    analyticsFlush(why).catch((e) => { if (!an.warned) { an.warned = true; console.warn(`analytics: ${e.message}`); } });
  }
  function analyticsReset() {
    anGen++;
    Object.assign(an, { queue: [], inflight: null, failures: 0, retryAt: 0, dropped: 0, requests: [], sent: [], adsAnswer: null, adsAsked: false, warned: false });
  }

  const analytics = {
    // True when factoria.json has an "analytics" section with an endpoint. event(), flush() and setConsent() throw without it.
    get configured() { const a = svcSettings().analytics; return !!a && typeof a.endpoint === "string" && a.endpoint.length > 0; },
    // The player's answer: "granted", "denied" or "unknown" (never asked: nothing is queued or sent). Kept across runs.
    consent() { askAds(); return svcSettings().analytics ? analyticsConsent() : "unknown"; },
    // setConsent(true | false): the player's answer, kept across runs. false forgets everything waiting to be sent.
    setConsent(yes) {
      analyticsCfg("analytics.setConsent(yes)");
      if (typeof yes !== "boolean") throw new Error(`analytics.setConsent(yes) expects true or false, but got ${inspect(yes)}`);
      N.storageSet(SVC_KEY_CONSENT, { consent: yes ? "granted" : "denied", on: svcToday() });
      if (!yes) an.queue = [];
    },
    // event(name, props?): queues one event; true when queued, false when the player has not consented (nothing is kept).
    event(name, props) {
      const cfg = analyticsCfg("analytics.event(name, props)");
      const clean = checkEvent(name, props);
      askAds();
      if (!analyticsAllowed()) return false;
      an.queue.push({ name, props: clean, t: Math.round(svcClock * 1000) / 1000, attempts: 0 });
      while (an.queue.length > AN_LIMITS.queue) { an.queue.shift(); an.dropped++; }
      if (an.queue.length >= cfg.batch && svcClock >= an.retryAt && !an.inflight) analyticsAuto("batch");
      return true;
    },
    // flush(): sends what waits now (one request of at most 100 events). Resolves { sent, ok }; a network failure is ok: false.
    flush() { return analyticsFlush("flush"); },
    // status(): { configured, consent, queued, inFlight, dropped, failures, retryInSeconds, endpoint } for debugging.
    status() {
      const a = svcSettings().analytics;
      return { configured: analytics.configured, consent: analytics.consent(), queued: an.queue.length, inFlight: an.inflight !== null,
               dropped: an.dropped, failures: an.failures, retryInSeconds: Math.max(0, Math.ceil(an.retryAt - svcClock)), endpoint: a && a.endpoint ? a.endpoint : "" };
    },
    limits: AN_LIMITS,
  };

  // ---- remote config
  function rcCfg() {
    const c = svcSettings().remoteConfig;
    return c && typeof c.url === "string" && c.url
      ? { url: c.url, timeoutSeconds: typeof c.timeoutSeconds === "number" && c.timeoutSeconds >= 0.5 && c.timeoutSeconds <= 30 ? c.timeoutSeconds : 5 } : null;
  }
  function rcSettleWaiters() {
    const ws = rc.waiters; rc.waiters = [];
    for (const w of ws) w.resolve(rc.source);
  }
  const rcValid = (o) => isObj(o) && !Array.isArray(o) && Object.keys(o).length <= RC_LIMITS.keys;
  function rcFetch() {
    const cfg = rcCfg();
    if (!cfg || rc.loading) return;
    rc.loading = true;
    const gen = rcGen;
    let p;
    try { p = http.fetch(cfg.url, { timeout: cfg.timeoutSeconds }); }
    catch (e) { rc.loading = false; rc.fetched = true; console.warn(`remoteConfig: ${e.message}`); rcSettleWaiters(); return; }
    p.then((r) => {
      if (gen !== rcGen) return;  // a reset or a restart happened while the request was on its way
      rc.loading = false; rc.fetched = true;
      let obj = null;
      if (r.ok && r.text.length <= RC_LIMITS.bytes) { try { obj = r.json(); } catch (e) { obj = null; } }
      if (rcValid(obj)) {  // the whole answer or nothing: a bad answer never reaches the values
        rc.values = obj; rc.source = "remote";
        N.storageSet(SVC_KEY_CONFIG, { values: obj, on: svcToday() });
      } else {
        console.warn(`remoteConfig: ${cfg.url} ${r.ok ? `did not answer a JSON object of at most ${RC_LIMITS.keys} keys and ${RC_LIMITS.bytes} bytes` : `answered status ${r.status}`}: keeping the ${rc.source} values`);
      }
      rcSettleWaiters();
    }, () => { if (gen !== rcGen) return; rc.loading = false; rc.fetched = true; rcSettleWaiters(); });  // offline: the cache (or the defaults) stay
  }
  function rcStart() {
    if (rc.started) return;
    rc.started = true;
    if (!rcCfg()) return;
    const cached = N.storageGet(SVC_KEY_CONFIG);
    if (isObj(cached) && rcValid(cached.values)) { rc.values = cached.values; rc.source = "cache"; }
    rcFetch();
  }
  function rcReset() { rcGen++; Object.assign(rc, { started: false, values: {}, source: "default", loading: false, waiters: [], fetched: false }); }

  const remoteConfig = {
    // True when factoria.json has a "remoteConfig" section with a url.
    get configured() { return rcCfg() !== null; },
    // get(key, fallback): the server's value, else the cached one (offline), else fallback. A value whose type differs from the
    // fallback's (a number where you expect text) counts as missing, so a bad server file cannot break the game.
    get(key, fallback) {
      if (typeof key !== "string" || !key) throw new Error(`remoteConfig.get(key, fallback) expects the name of a value, e.g. remoteConfig.get("enemySpeed", 1), but got ${inspect(key)}`);
      rcStart();
      if (!Object.prototype.hasOwnProperty.call(rc.values, key)) return fallback;
      const v = rc.values[key];
      if (fallback !== undefined && fallback !== null && v !== null) {
        const kind = (x) => (Array.isArray(x) ? "array" : typeof x);
        if (kind(v) !== kind(fallback)) return fallback;
      }
      return v === undefined ? v : JSON.parse(JSON.stringify(v));
    },
    // source(): where the values come from now: "remote" (this run's fetch), "cache" (the last good answer, from an earlier run) or "default".
    source() { rcStart(); return rc.source; },
    // ready(timeoutSeconds = 3): a Promise of source() once the first fetch ended or the timeout (engine seconds) passed. Never rejects.
    ready(timeoutSeconds = 3) {
      if (typeof timeoutSeconds !== "number" || !(timeoutSeconds >= 0)) throw new Error(`remoteConfig.ready(timeoutSeconds) expects a number of seconds, 0 or more, but got ${inspect(timeoutSeconds)}`);
      rcStart();
      if (!rcCfg() || rc.fetched) return Promise.resolve(rc.source);
      return new Promise((resolve) => { rc.waiters.push({ resolve, deadline: svcClock + timeoutSeconds }); });
    },
    // refresh(): fetches again; resolves with source() when the answer (or the failure) arrived.
    refresh() {
      rcStart();
      if (!rcCfg()) return Promise.resolve(rc.source);
      rc.fetched = false;
      const p = new Promise((resolve) => { rc.waiters.push({ resolve, deadline: Infinity }); });
      rcFetch();
      return p;
    },
  };

  function serviceTick(dt) {
    svcClock += dt;
    wsTick(dt);
    if (!svcInTest()) { rcStart(); askAds(); }  // tests fetch on first use, so an unscripted answer never lands in the call log
    if (rc.waiters.length) {
      const due = rc.waiters.filter((w) => svcClock >= w.deadline);
      if (due.length) { rc.waiters = rc.waiters.filter((w) => svcClock < w.deadline); for (const w of due) w.resolve(rc.source); }
    }
    if (an.queue.length && !an.inflight && svcClock >= an.retryAt && analytics.configured && analyticsAllowed()) {
      if (svcClock - an.queue[0].t >= analyticsCfg("analytics").flushSeconds) analyticsAuto("timer");
    }
  }
  function serviceSuspend() { if (an.queue.length && !an.inflight && analytics.configured) analyticsAuto("suspend"); }
  // Called when the game is about to close: sends what waits and tells how many requests are in flight (the engine then waits
  // for them, 3 seconds at most).
  function serviceQuit() {
    if (an.queue.length && !an.inflight && analytics.configured) analyticsAuto("quit");
    return an.inflight ? 1 : 0;
  }
  function servicePending() { return an.inflight ? 1 : 0; }
  function servicesReset() { analyticsReset(); rcReset(); svcConfig = null; svcClock = 0; }

  // ======================================================================================================= i18n
  // Localization (docs/LOCALIZATION.md): the string tables are locales/<language>.json, the languages are listed in factoria.json
  // "localization". Without that section the game is not localized: t(key) returns the key, languages is [].
  const I18N_EVENTS = ["change"];
  const i18n = {
    // t(key, args?): the text of `key` in the current language (else its base language, else the default language). {name}
    // placeholders come from args; a plural entry is chosen by args.count. A key no table has: returns the key, warns once.
    t(key, args) {
      if (typeof key !== "string")
        throw new Error(`i18n.t(key, args): key must be a string like "menu.play", but got ${platformArg(key)}`);
      if (args !== undefined && (!isObj(args) || Array.isArray(args)))
        throw new Error(`i18n.t("${key}", args): args must be an object like { count: 3, name: "Ana" }, but got ${platformArg(args)}`);
      return N.i18nT(key, args === undefined ? {} : plain(args));
    },
    // number(value, { decimals? }): the number written the way the current language writes it ("1,234.5", "1.234,5", "١٬٢٣٤٫٥"):
    // `decimals` digits after the separator (0-9; default: as many as the number has).
    number(value, options) {
      if (typeof value !== "number")
        throw new Error(`i18n.number(value, { decimals }): value must be a number like 1234.5, but got ${platformArg(value)}`);
      if (options !== undefined && (!isObj(options) || Array.isArray(options)))
        throw new Error(`i18n.number(${value}, options): options must be an object like { decimals: 1 }, but got ${platformArg(options)}`);
      const decimals = options && options.decimals !== undefined ? options.decimals : -1;
      if (decimals !== -1 && (!Number.isInteger(decimals) || decimals < 0 || decimals > 9))
        throw new Error(`i18n.number(${value}, { decimals }): decimals must be a whole number from 0 to 9, but got ${platformArg(decimals)}`);
      return N.i18nNumber(value, decimals);
    },
    // duration(seconds, { decimals? }): seconds as a time, "1:23.4" ("h:mm:ss.d" from an hour), `decimals` 0-3 (default 1).
    duration(seconds, options) {
      if (typeof seconds !== "number")
        throw new Error(`i18n.duration(seconds, { decimals }): seconds must be a number like 83.4, but got ${platformArg(seconds)}`);
      if (options !== undefined && (!isObj(options) || Array.isArray(options)))
        throw new Error(`i18n.duration(${seconds}, options): options must be an object like { decimals: 0 }, but got ${platformArg(options)}`);
      const decimals = options && options.decimals !== undefined ? options.decimals : 1;
      if (!Number.isInteger(decimals) || decimals < 0 || decimals > 3)
        throw new Error(`i18n.duration(${seconds}, { decimals }): decimals must be a whole number from 0 to 3, but got ${platformArg(decimals)}`);
      return N.i18nDuration(seconds, decimals);
    },
    // Is `key` in some table of the current language's fallback chain? (t never throws; has tells a real string from the key.)
    has(key) { return N.i18nHas(String(key)); },
    // The grammatical gender of a string ("f", "m", "n"; "" when it has none): pass it as args.gender to a select entry.
    gender(key) {
      if (typeof key !== "string")
        throw new Error(`i18n.gender(key): key must be a string like "ship.light", but got ${platformArg(key)}`);
      return N.i18nGender(key);
    },
    // The current language: one of `languages` ("" when the game has no localization).
    get language() { return N.i18nInfo().language; },
    // Switches now: every Text and widget with a `key` is rewritten, and the "change" listeners run. Accepts the tag as written in
    // factoria.json or close to it ("pt_br", "es-MX" -> "es"); an unknown language throws with a "did you mean". Not saved: a game
    // keeps the choice with `storage` and calls this at start.
    setLanguage(language) {
      const err = N.i18nSet(String(language));
      if (err) throw new Error(`i18n.setLanguage(${platformArg(language)}): ${err}`);
    },
    // The game's languages, as in factoria.json localization.languages (a copy).
    get languages() { return N.i18nInfo().languages; },
    get defaultLanguage() { return N.i18nInfo().defaultLanguage; },
    // "rtl" when the current language is written right to left (Arabic, Hebrew, Persian, Urdu...), else "ltr".
    get direction() { return N.i18nInfo().direction; },
    // The player's system languages, best first (BCP 47). Empty in headless runs and tests.
    get systemLanguages() { return N.i18nInfo().systemLanguages; },
    // The language's own name for a menu ("Español"): "$name" of its table, else the tag.
    name(language) { const names = N.i18nInfo().names; return Object.prototype.hasOwnProperty.call(names, language) ? names[language] : String(language); },
    // on("change", fn): fn({ language, previous }) after every language switch. Returns the function that stops listening.
    // Listeners end with the scene, like ui.on: register in onStart.
    on(event, fn) {
      if (!I18N_EVENTS.includes(event)) {
        const sug = closest(String(event), I18N_EVENTS);
        throw new Error(`i18n.on(event, fn): unknown event ${platformArg(event)}${sug ? ` (did you mean "${sug}"?)` : ""}; use one of ${quotedList(I18N_EVENTS)}`);
      }
      if (typeof fn !== "function")
        throw new Error(`i18n.on("${event}", fn) expects a function, e.g. i18n.on("${event}", (e) => console.log(e.language)), but got ${platformArg(fn)}`);
      return addListener("i18n." + event, (data) => fn(data), null);
    },
  };

  // ---- render: pictures made at run time (docs/SCRIPTING.md, "Render") ----
  const RT_MAX_SIDE = 2048;
  class Texture {
    constructor(info) {
      Object.defineProperty(this, "id", { value: info[0], enumerable: true });
      Object.defineProperty(this, "width", { value: info[1], enumerable: true });
      Object.defineProperty(this, "height", { value: info[2], enumerable: true });
      Object.defineProperty(this, "placeholder", { value: info[3], enumerable: true });
      Object.defineProperty(this, "$alive", { value: true, writable: true });
    }
    get destroyed() { return !this.$alive; }
    toPNG() {
      if (!this.$alive) throw new Error(`texture.toPNG(): ${this.id} was destroyed with texture.destroy(); make the picture again`);
      return N.renderPng(this.id);
    }
    destroy() {
      if (!this.$alive) return;
      this.$alive = false;
      N.renderDestroy(this.id);
    }
    toString() { return `Texture(${this.id}, ${this.width}x${this.height}${this.$alive ? "" : ", destroyed"})`; }
  }
  // captureTexture({ entity | rect, space: "world", scale? }): the world drawn off-screen at a pixel scale (RenderAPI.captureTexture).
  const captureWorldTexture = (o) => {
    const label = "render.captureTexture({ entity | rect, space: \"world\", scale })";
    for (const k of Object.keys(o))
      if (!["entity", "rect", "space", "scale"].includes(k)) {
        const hint = k === "width" || k === "height" || k === "fit"
          ? ` The size of the picture is the area times scale, so drop ${k}; or drop entity/rect to capture the whole frame the player sees at a width and height.`
          : "";
        throw new Error(`${label}: unknown option '${k}'; the options are entity, rect, space and scale.${hint}`);
      }
    if (o.space !== undefined && o.space !== "world")
      throw new Error(`${label}: space must be "world" (the only space that can be photographed off-screen), but got ${inspect(o.space)}. Screen-space UI is drawn over the frame: capture the frame with render.captureTexture({ width, height }) to include it`);
    if ((o.entity === undefined || o.entity === null) === (o.rect === undefined || o.rect === null))
      throw new Error(`${label}: give exactly one of entity (photograph its subtree) or rect ([x, y, width, height] in world units), but got ${o.entity !== undefined && o.entity !== null ? "both" : "neither"}`);
    if (o.scale !== undefined && (typeof o.scale !== "number" || !(o.scale > 0) || !Number.isFinite(o.scale)))
      throw new Error(`${label}: scale must be a number above 0 (pixels per world unit, default 1), e.g. scale: 2 for a picture twice as wide as the area is in world units, but got ${inspect(o.scale)}`);
    const scale = o.scale === undefined ? 1 : o.scale;
    if (o.rect !== undefined && o.rect !== null) {
      const r = o.rect;
      if (!Array.isArray(r) || r.length !== 4 || !r.every((v) => typeof v === "number" && Number.isFinite(v)) || !(r[2] > 0) || !(r[3] > 0))
        throw new Error(`${label}: rect must be [x, y, width, height] in world units (x, y the bottom-left corner, +Y up; entity.bounds() gives one), with a positive width and height, but got ${inspect(r)}`);
      return new Texture(N.renderCaptureWorld(null, r[0], r[1], r[2], r[3], scale));
    }
    return new Texture(N.renderCaptureWorld(entityHandle(o.entity, label + " entity"), 0, 0, 0, 0, scale));
  };
  const render = {
    // captureTexture({ width, height, fit? }) or ({ entity | rect, space, scale? }): the picture the player sees now, as a texture; see RenderAPI.
    captureTexture(o) {
      if (o && typeof o === "object" && (o.entity !== undefined || o.rect !== undefined || o.space !== undefined || o.scale !== undefined))
        return captureWorldTexture(o);
      const label = "render.captureTexture({ width, height })";
      if (!o || typeof o !== "object")
        throw new Error(`${label}: expected an options object, e.g. render.captureTexture({ width: 320, height: 180 }) or render.captureTexture({ entity, scale: 2 }), but got ${inspect(o)}`);
      for (const k of ["width", "height"])
        if (!Number.isInteger(o[k]) || o[k] < 1 || o[k] > RT_MAX_SIDE)
          throw new Error(`${label}: ${k} must be a whole number from 1 to ${RT_MAX_SIDE}, e.g. render.captureTexture({ width: 320, height: 180 }), but got ${inspect(o[k])}`);
      if (o.fit !== undefined && o.fit !== "cover" && o.fit !== "stretch")
        throw new Error(`${label}: fit must be "cover" (default: crop to the aspect ratio) or "stretch" (squeeze the whole frame), but got ${inspect(o.fit)}`);
      return new Texture(N.renderCapture(o.width, o.height, o.fit === "stretch"));
    },
    // textureFromPNG(png): the text texture.toPNG() returned, as a texture again.
    textureFromPNG(png) {
      if (typeof png !== "string" || png === "")
        throw new Error(`render.textureFromPNG(png): expected the text texture.toPNG() returned (Base64), e.g. render.textureFromPNG(storage.get("slot1.png")), but got ${inspect(png)}`);
      return new Texture(N.renderFromPng(png));
    },
  };

  // ---- mesh: procedural meshes (docs/SCRIPTING.md, "Procedural meshes") ----
  // The arrays become a Float32Array (indices: Uint32Array) here, whatever the script gave, so the native side reads bytes.
  const MESH_FIELDS = ["positions", "normals", "uvs", "tangents", "colors", "indices", "submeshes"];
  const MESH_SIZES = { positions: [3, 3], normals: [3, 3], uvs: [2, 2], tangents: [3, 4], colors: [3, 4] };
  const meshRow = (e) => {
    if (Array.isArray(e) || ArrayBuffer.isView(e)) return Array.from(e);
    if (isObj(e)) {
      if (e.x !== undefined) return e.w !== undefined ? [e.x, e.y, e.z, e.w] : e.z !== undefined ? [e.x, e.y, e.z] : [e.x, e.y];
      if (e.r !== undefined) return e.a !== undefined ? [e.r, e.g, e.b, e.a] : [e.r, e.g, e.b];
    }
    return null;
  };
  function meshFloats(label, field, v) {
    if (v === undefined || v === null) return undefined;
    const [lo, hi] = MESH_SIZES[field];
    const example = field === "uvs" ? "[u, v, u, v, ...]" : "[x, y, z, x, y, z, ...] or [[x, y, z], [x, y, z], ...]";
    if (v instanceof Float32Array) return v;
    if (ArrayBuffer.isView(v) && !(v instanceof DataView)) return Float32Array.from(v);
    if (!Array.isArray(v))
      throw new Error(`${label}: ${field} must be an array or a Float32Array like ${example}, but got ${inspect(v)}`);
    if (v.length === 0) throw new Error(`${label}: ${field} is an empty array; leave it out to not give it`);
    if (typeof v[0] === "number") return Float32Array.from(v);
    const out = [];
    for (let i = 0; i < v.length; i++) {
      const row = meshRow(v[i]);
      if (!row || row.length < lo || row.length > hi)
        throw new Error(`${label}: ${field}[${i}] must be ${lo === hi ? lo : lo + " or " + hi} numbers (a [..] array or an object with ${field === "colors" ? "r, g, b" : field === "uvs" ? "x, y" : "x, y, z"}), but got ${inspect(v[i])}`);
      for (const n of row) out.push(n);
    }
    return Float32Array.from(out);
  }
  function meshIndices(label, v) {
    if (v === undefined || v === null) return undefined;
    if (v instanceof Uint32Array) return v;
    if (v instanceof Uint16Array || v instanceof Uint8Array) return Uint32Array.from(v);
    if (!Array.isArray(v) && !(ArrayBuffer.isView(v) && !(v instanceof DataView)))
      throw new Error(`${label}: indices must be an array or a Uint32Array of vertex numbers, three per triangle, e.g. [0, 1, 2, 0, 2, 3], but got ${inspect(v)}`);
    let flat = Array.isArray(v) && v.length && typeof v[0] !== "number" ? [] : v;
    if (flat !== v) for (let i = 0; i < v.length; i++) {
      const row = meshRow(v[i]);
      if (!row || row.length !== 3) throw new Error(`${label}: indices[${i}] must be a triangle [a, b, c] of three vertex numbers, but got ${inspect(v[i])}`);
      for (const n of row) flat.push(n);
    }
    for (let i = 0; i < flat.length; i++)
      if (!Number.isInteger(flat[i]) || flat[i] < 0 || flat[i] > 4294967295)
        throw new Error(`${label}: indices[${i}] is ${inspect(flat[i])}, but an index is a whole number from 0 up (the position of a vertex in positions)`);
    return Uint32Array.from(flat);
  }
  const MESH_MATERIAL_KEYS = ["name", "color", "texture", "metallic", "roughness", "emissive", "doubleSided", "blend", "alphaMode", "alphaCutoff"];
  function meshMaterial(label, m) {
    if (m === undefined || m === null) return {};
    if (typeof m === "string") return { name: m };
    if (!isObj(m) || Array.isArray(m))
      throw new Error(`${label}: material must be a name or an object { name, color, texture, metallic, roughness, emissive, doubleSided, blend, alphaMode, alphaCutoff }, but got ${inspect(m)}`);
    for (const k of Object.keys(m))
      if (!MESH_MATERIAL_KEYS.includes(k)) {
        const sug = closest(k, MESH_MATERIAL_KEYS);
        throw new Error(`${label}: material has no field '${k}'.${sug ? ` Did you mean '${sug}'?` : ""} Fields: ${MESH_MATERIAL_KEYS.join(", ")}`);
      }
    const out = { ...m };
    if (m.color !== undefined) out.color = color(m.color).toArray();
    if (m.emissive !== undefined) out.emissive = color(m.emissive).toArray();
    if (m.texture instanceof Texture) out.texture = m.texture.id;
    return out;
  }
  function meshArgs(label, o) {
    if (!isObj(o) || Array.isArray(o))
      throw new Error(`${label}: expected an options object, e.g. mesh.create({ positions: [0,0,0, 1,0,0, 0,1,0], indices: [0, 1, 2] }), but got ${inspect(o)}`);
    for (const k of Object.keys(o))
      if (!MESH_FIELDS.includes(k)) {
        const sug = closest(k, MESH_FIELDS);
        throw new Error(`${label}: unknown field '${k}'.${sug ? ` Did you mean '${sug}'?` : ""} Fields: ${MESH_FIELDS.join(", ")}`);
      }
    const arrays = {};
    for (const k of Object.keys(MESH_SIZES)) arrays[k] = meshFloats(label, k, o[k]);
    arrays.indices = meshIndices(label, o.indices);
    let subs;
    if (o.submeshes !== undefined && o.submeshes !== null) {
      if (!Array.isArray(o.submeshes) || o.submeshes.length === 0)
        throw new Error(`${label}: submeshes must be a non-empty array of { material, start, count }, but got ${inspect(o.submeshes)}`);
      subs = o.submeshes.map((sm, i) => {
        if (!isObj(sm)) throw new Error(`${label}: submeshes[${i}] must be an object { material, start, count }, but got ${inspect(sm)}`);
        return { material: meshMaterial(`${label}: submeshes[${i}]`, sm.material), start: sm.start, count: sm.count };
      });
    }
    return [arrays, subs];
  }
  const meshIdOf = (label, x) => {
    if (x instanceof Mesh) {
      if (!x.$alive) throw new Error(`${label}: mesh ${x.id} was destroyed with mesh.destroy(); make it again with mesh.create()`);
      return x.id;
    }
    if (typeof x !== "string")
      throw new Error(`${label}: expected a mesh (what mesh.create returned) or its id like "mesh:1", but got ${inspect(x)}`);
    return x;
  };
  class Mesh {
    constructor(info) {
      Object.defineProperty(this, "id", { value: info.id, enumerable: true });
      Object.defineProperty(this, "$info", { value: info, writable: true });
      Object.defineProperty(this, "$alive", { value: true, writable: true });
    }
    get vertexCount() { return this.$info.vertices; }
    get triangleCount() { return this.$info.triangles; }
    get bounds() { const b = this.$info.bounds; return { min: vec3(b.min), max: vec3(b.max) }; }
    get submeshes() { return this.$info.submeshes.map((s) => ({ material: s.material, start: s.start, count: s.count })); }
    get destroyed() { return !this.$alive; }
    // False after destroy() and also when the scene that made the mesh was unloaded.
    get alive() { return this.$alive && N.meshInfo(this.id) !== null; }
    update(o) { return mesh.update(this, o); }
    save(path) { return mesh.save(this, path); }
    destroy() { mesh.destroy(this); }
    toString() { return `Mesh(${this.id}, ${this.$info.vertices} vertices${this.$alive ? "" : ", destroyed"})`; }
  }
  const mesh = {
    // create({ positions, indices, ... }): a mesh the renderer, physics and the editor use as MeshRenderer.mesh = m.id; see MeshAPI.
    create(o) {
      const label = "mesh.create({ positions, indices })";
      const [arrays, subs] = meshArgs(label, o);
      return new Mesh(N.meshCreate(arrays, subs));
    },
    // update(mesh, { positions?, ... }): new data for a live mesh; arrays left out are kept (normals and tangents are computed again).
    update(m, o) {
      const label = "mesh.update(mesh, { positions })";
      const id = meshIdOf(label, m);
      const [arrays, subs] = meshArgs(label, o);
      const info = N.meshUpdate(id, arrays, subs);
      if (m instanceof Mesh) { m.$info = info; return m; }
      return info;
    },
    // destroy(mesh): frees the mesh; an entity that still names it draws the missing-mesh placeholder.
    destroy(m) {
      if (m instanceof Mesh && !m.$alive) return;  // twice is fine
      const id = meshIdOf("mesh.destroy(mesh)", m);
      if (m instanceof Mesh) {
        if (N.meshInfo(id) === null) { m.$alive = false; return; }  // its scene was unloaded: already released
        m.$alive = false;
      }
      N.meshDestroy(id);
    },
    // save(mesh, path): writes the mesh as a .glb that loads back as a normal model; returns the path written.
    save(m, path) {
      const id = meshIdOf("mesh.save(mesh, path)", m);
      if (typeof path !== "string" || path === "")
        throw new Error(`mesh.save(mesh, path): path must be a project-relative file name ending in .glb, e.g. mesh.save(m, "assets/models/tree.glb"), but got ${inspect(path)}`);
      return N.meshSave(id, path);
    },
    // exists(idOrMesh): true while the mesh is alive in the current scene.
    exists(m) {
      const id = m instanceof Mesh ? m.id : m;
      return typeof id === "string" && N.meshInfo(id) !== null;
    },
    list() { return N.meshList(); },
  };

  // ---- nav: path finding on the baked NavMesh3D (docs/NAVIGATION.md) ----
  // A grid kept natively (nav.createGrid) and flow fields over it (nav.flowField); docs/NAVIGATION.md, "Reusable grids and flow fields".
  const navCellArgs = (label, a, b) => {
    let c = a, r = b;
    if (b === undefined && a && typeof a === "object") { if (Array.isArray(a)) { c = a[0]; r = a[1]; } else { c = a.col; r = a.row; } }
    if (!Number.isFinite(c) || !Number.isFinite(r))
      throw new Error(`${label}: expected a cell (col, row) of two numbers, or { col, row }, but got ${inspect(a)}${b === undefined ? "" : ", " + inspect(b)}`);
    return [Math.floor(c), Math.floor(r)];
  };
  const navPathResult = (r) => {
    const out = { found: r.found, complete: r.complete, cells: r.cells.map((c) => ({ col: c[0], row: c[1] })),
                  points: r.points.map((p) => new Vec2(p[0], p[1])), cost: r.cost, length: r.length };
    if (!r.found) { out.reason = r.reason; out.message = r.message; out.hint = r.hint; }
    return out;
  };
  const navTileOpts = (o) => {
    const args = {};
    if (o) for (const k of ["diagonals", "maxNodes", "closest", "allowBlockedGoal"]) if (o[k] !== undefined) args[k] = o[k];
    return args;
  };
  class NavGrid {
    constructor(h, width, height) {
      Object.defineProperty(this, "$h", { value: h });
      Object.defineProperty(this, "width", { value: width, enumerable: true });
      Object.defineProperty(this, "height", { value: height, enumerable: true });
    }
    get version() { return N.navGridVersion(this.$h)[0]; }
    setCost(col, row, cost) {
      const [c, r] = navCellArgs("grid.setCost(col, row, cost)", col, row);
      if (c < 0 || r < 0 || c >= this.width || r >= this.height)
        throw new Error(`grid.setCost(col, row, cost): cell (${c}, ${r}) is outside the ${this.width} x ${this.height} grid (cells are 0-based, row 0 = top)`);
      if (cost !== null && typeof cost !== "number") throw new Error(`grid.setCost(col, row, cost): cost must be a number >= 0 (Infinity or null blocks the cell), but got ${inspect(cost)}`);
      N.navGridSet(this.$h, c, r, cost);
    }
    getCost(col, row) {
      const [c, r] = navCellArgs("grid.getCost(col, row)", col, row);
      if (c < 0 || r < 0 || c >= this.width || r >= this.height)
        throw new Error(`grid.getCost(col, row): cell (${c}, ${r}) is outside the ${this.width} x ${this.height} grid (cells are 0-based, row 0 = top)`);
      const v = N.navGridGet(this.$h, c, r);
      return v < 0 ? Infinity : v;
    }
    setCosts(cost) {
      if (!cost || cost.length !== this.width * this.height)
        throw new Error(`grid.setCosts(cost): expected ${this.width * this.height} numbers (${this.width} x ${this.height}, row-major), but got ${cost && cost.length !== undefined ? cost.length + " entries" : inspect(cost)}`);
      N.navGridFill(this.$h, cost);
    }
    findPath(from, to, o) { return nav.findTilePath(this, from, to, o); }
  }
  class NavFlowField {
    constructor(h, grid, goals, diagonals) {
      Object.defineProperty(this, "$h", { value: h });
      Object.defineProperty(this, "grid", { value: grid, enumerable: true });
      Object.defineProperty(this, "goals", { value: goals, enumerable: true });
      Object.defineProperty(this, "diagonals", { value: diagonals, enumerable: true });
    }
    get rebuilds() { return N.navGridVersion(this.$h)[1]; }
    distance(col, row) {
      const [c, r] = navCellArgs("field.distance(col, row)", col, row);
      return N.navFlowDist(this.$h, c, r);
    }
    stepToward(col, row) {
      const [c, r] = navCellArgs("field.stepToward(col, row)", col, row);
      const n = N.navFlowStep(this.$h, c, r);
      return n ? { col: n[0], row: n[1] } : null;
    }
    pathFrom(col, row) {
      const [c, r] = navCellArgs("field.pathFrom(col, row)", col, row);
      const flat = N.navFlowPath(this.$h, c, r);
      const out = new Array(flat.length >> 1);
      for (let i = 0; i < out.length; i++) out[i] = { col: flat[2 * i], row: flat[2 * i + 1] };
      return out;
    }
  }
  const nav = {
    // createGrid({ width, height, cost?, origin?, cellSize? }): the cost grid kept natively; see NavGrid.
    createGrid(o) {
      const label = "nav.createGrid({ width, height, cost })";
      if (!o || typeof o !== "object" || !Number.isInteger(o.width) || !Number.isInteger(o.height) || o.width < 1 || o.height < 1)
        throw new Error(`${label}: width and height must be whole numbers >= 1, but got ${inspect(o)}`);
      if (o.cost !== undefined && (!o.cost || typeof o.cost.length !== "number" || o.cost.length !== o.width * o.height))
        throw new Error(`${label}: cost must hold width * height = ${o.width * o.height} numbers (row-major, row 0 = top), but got ${o.cost && o.cost.length !== undefined ? o.cost.length + " entries" : inspect(o.cost)}`);
      const origin = o.origin !== undefined ? vecArr(o.origin, 2, `${label} origin`) : [0, 0];
      const cs = o.cellSize === undefined ? [1, 1] : typeof o.cellSize === "number" ? [o.cellSize, o.cellSize] : vecArr(o.cellSize, 2, `${label} cellSize`);
      return new NavGrid(N.navGridNew(o.width, o.height, o.cost, origin[0], origin[1], cs[0], cs[1]), o.width, o.height);
    },
    // flowField(grid, goals, { diagonals }): the cost to the nearest goal from every cell; see NavFlowField.
    flowField(grid, goals, o) {
      const label = "nav.flowField(grid, goals)";
      if (!(grid instanceof NavGrid)) throw new Error(`${label}: \`grid\` must come from nav.createGrid, but got ${inspect(grid)}`);
      if (Array.isArray(goals) && goals.length === 0) throw new Error(`${label}: pass at least one goal cell, e.g. nav.flowField(grid, [{ col: 3, row: 2 }])`);
      const list = Array.isArray(goals) && goals.length > 0 && (typeof goals[0] === "object") ? goals : [goals];
      const flat = [], cells = [];
      for (const g of list) {
        const [c, r] = navCellArgs(`${label} goal`, g);
        if (c < 0 || r < 0 || c >= grid.width || r >= grid.height)
          throw new Error(`${label}: goal (${c}, ${r}) is outside the ${grid.width} x ${grid.height} grid (cells are 0-based, row 0 = top)`);
        flat.push(c, r);
        cells.push({ col: c, row: r });
      }
      if (cells.length === 0) throw new Error(`${label}: pass at least one goal cell, e.g. nav.flowField(grid, [{ col: 3, row: 2 }])`);
      const diagonals = !!(o && o.diagonals);
      return new NavFlowField(N.navFlowNew(grid.$h, flat, diagonals), grid, cells, diagonals);
    },
    // findPath(from, to, { radius, snap, closest, mesh }): { found, points: Vec3[], length, complete, mesh } or
    // { found: false, reason, message, hint, nearest?, nearestDistance? }. Never throws for "no route".
    findPath(from, to, o) {
      const a = vecArr(from, 3, "nav.findPath(from, to) `from`"), b = vecArr(to, 3, "nav.findPath(from, to) `to`");
      const args = { from: [a[0], a[1], a[2] ?? 0], to: [b[0], b[1], b[2] ?? 0] };
      if (o) for (const k of ["radius", "snap", "closest", "mesh"]) if (o[k] !== undefined) args[k] = o[k];
      const r = N.navFindPath(args);
      const v = (p) => new Vec3(p[0], p[1], p[2]);
      const out = { found: r.found, points: r.found ? r.points.map(v) : [], length: r.length ?? 0,
                    complete: r.found ? r.complete : false, mesh: r.mesh };
      if (!r.found) {
        out.reason = r.reason; out.message = r.message; out.hint = r.hint;
        if (r.nearest) { out.nearest = v(r.nearest); out.nearestDistance = r.nearestDistance; }
      }
      return out;
    },
    // findPaths(queries, { radius, snap, closest, mesh }): many findPath queries in one call, searched in parallel on the job
    // threads. queries = [{ from, to, radius?, snap?, closest?, mesh? }]; the options are the defaults of every query. Returns
    // one result per query in the order you asked, each what findPath returns. Like findPath it never throws for "no route";
    // a query that cannot be answered (no navmesh, unknown mesh, radius too big) throws, naming its index.
    findPaths(queries, o) {
      const label = "nav.findPaths(queries)";
      if (!Array.isArray(queries)) throw new Error(`${label}: \`queries\` must be an array of { from, to }, but got ${inspect(queries)}`);
      const args = { queries: queries.map((q, i) => {
        if (!q || typeof q !== "object") throw new Error(`${label}: queries[${i}] must be { from, to }, but got ${inspect(q)}`);
        const a = vecArr(q.from, 3, `${label} queries[${i}].from`), b = vecArr(q.to, 3, `${label} queries[${i}].to`);
        const out = { from: [a[0], a[1], a[2] ?? 0], to: [b[0], b[1], b[2] ?? 0] };
        for (const k of ["radius", "snap", "closest", "mesh"]) if (q[k] !== undefined) out[k] = q[k];
        return out;
      }) };
      if (o) for (const k of ["radius", "snap", "closest", "mesh"]) if (o[k] !== undefined) args[k] = o[k];
      const v = (p) => new Vec3(p[0], p[1], p[2]);
      return N.navFindPaths(args).map((r) => {
        const out = { found: r.found, points: r.found ? r.points.map(v) : [], length: r.length ?? 0,
                      complete: r.found ? r.complete : false, mesh: r.mesh };
        if (!r.found) {
          out.reason = r.reason; out.message = r.message; out.hint = r.hint;
          if (r.nearest) { out.nearest = v(r.nearest); out.nearestDistance = r.nearestDistance; }
        }
        return out;
      });
    },
    // findTilePaths(map, queries, { costs, diagonals, maxNodes, closest, allowBlockedGoal }): many findTilePath queries on one
    // map in one call, searched in parallel on the job threads. queries = [{ from, to }] (cells { col, row } or [col, row]);
    // returns one result per query in the order you asked, each what findTilePath returns.
    findTilePaths(map, queries, o) {
      const label = "nav.findTilePaths(map, queries)";
      if (!Array.isArray(queries)) throw new Error(`${label}: \`queries\` must be an array of { from, to } cells, but got ${inspect(queries)}`);
      const cell = (c, what) => {
        const a = Array.isArray(c) ? c : (c && typeof c === "object" && "col" in c && "row" in c) ? [c.col, c.row] : null;
        if (!a || a.length !== 2 || !Number.isFinite(a[0]) || !Number.isFinite(a[1]))
          throw new Error(`${label}: \`${what}\` must be a cell { col, row } or [col, row] (0-based, row 0 = top), but got ${inspect(c)}`);
        return [a[0], a[1]];
      };
      const cells = queries.map((q, i) => {
        if (!q || typeof q !== "object") throw new Error(`${label}: queries[${i}] must be { from, to }, but got ${inspect(q)}`);
        return { from: cell(q.from, `queries[${i}].from`), to: cell(q.to, `queries[${i}].to`) };
      });
      if (map instanceof NavGrid) {
        const flat = [];
        for (const q of cells) flat.push(q.from[0], q.from[1], q.to[0], q.to[1]);
        return N.navGridPaths(map.$h, flat, navTileOpts(o)).map(navPathResult);
      }
      const args = { queries: cells };
      if (typeof map === "string") args.tilemap = map;
      else if (map instanceof Entity) args.tilemap = map.id;
      else if (map && typeof map === "object" && Array.isArray(map.cost)) {
        const cost = new Array(map.cost.length);
        for (let i = 0; i < cost.length; i++) { const c = map.cost[i]; cost[i] = (typeof c === "number" && c >= 0 && c !== Infinity) ? c : -1; }
        args.grid = { width: map.width, height: map.height, cost };
        if (map.origin !== undefined) args.grid.origin = vecArr(map.origin, 2, `${label} grid.origin`);
        if (map.cellSize !== undefined) args.grid.cellSize = typeof map.cellSize === "number" ? map.cellSize : vecArr(map.cellSize, 2, `${label} grid.cellSize`);
      } else throw new Error(`${label}: \`map\` must be an entity with a Tilemap (or its id), a grid made by nav.createGrid, or a grid { width, height, cost: number[] }, but got ${inspect(map)}`);
      if (o) {
        for (const k of ["diagonals", "maxNodes", "closest", "allowBlockedGoal"]) if (o[k] !== undefined) args[k] = o[k];
        if (o.costs !== undefined) {
          const costs = {};
          for (const k of Object.keys(o.costs)) { const c = o.costs[k]; costs[k] = (typeof c === "number" && c >= 0 && c !== Infinity) ? c : null; }
          args.costs = costs;
        }
      }
      return N.navFindTilePaths(args).map(navPathResult);
    },
    // findTilePath(map, from, to, { costs, diagonals, maxNodes, closest, allowBlockedGoal }): A* over the cells of a Tilemap
    // entity (or its id) or of a grid { width, height, cost, origin?, cellSize? } (docs/NAVIGATION.md, "Tile paths").
    // Cells are { col, row } or [col, row], row 0 = top. Result { found, complete, cells: {col,row}[], points: Vec2[], cost,
    // length } or { found: false, reason, message, hint }. Never throws for "no route".
    findTilePath(map, from, to, o) {
      const label = "nav.findTilePath(map, from, to)";
      const cell = (c, what) => {
        const a = Array.isArray(c) ? c : (c && typeof c === "object" && "col" in c && "row" in c) ? [c.col, c.row] : null;
        if (!a || a.length !== 2 || !Number.isFinite(a[0]) || !Number.isFinite(a[1]))
          throw new Error(`${label}: \`${what}\` must be a cell { col, row } or [col, row] (0-based, row 0 = top), but got ${inspect(c)}`);
        return [a[0], a[1]];
      };
      const args = { from: cell(from, "from"), to: cell(to, "to") };
      if (map instanceof NavGrid) return navPathResult(N.navGridPath(map.$h, args.from, args.to, navTileOpts(o)));
      if (typeof map === "string") args.tilemap = map;
      else if (map instanceof Entity) args.tilemap = map.id;
      else if (map && typeof map === "object" && Array.isArray(map.cost)) {
        const cost = new Array(map.cost.length);
        for (let i = 0; i < cost.length; i++) { const c = map.cost[i]; cost[i] = (typeof c === "number" && c >= 0 && c !== Infinity) ? c : -1; }
        args.grid = { width: map.width, height: map.height, cost };
        if (map.origin !== undefined) args.grid.origin = vecArr(map.origin, 2, `${label} grid.origin`);
        if (map.cellSize !== undefined) args.grid.cellSize = typeof map.cellSize === "number" ? map.cellSize : vecArr(map.cellSize, 2, `${label} grid.cellSize`);
      } else throw new Error(`${label}: \`map\` must be an entity with a Tilemap (or its id), a grid made by nav.createGrid, or a grid { width, height, cost: number[] }, but got ${inspect(map)}`);
      if (o) {
        for (const k of ["diagonals", "maxNodes", "closest", "allowBlockedGoal"]) if (o[k] !== undefined) args[k] = o[k];
        if (o.costs !== undefined) {
          const costs = {};
          for (const k of Object.keys(o.costs)) { const c = o.costs[k]; costs[k] = (typeof c === "number" && c >= 0 && c !== Infinity) ? c : null; }
          args.costs = costs;
        }
      }
      return navPathResult(N.navFindTilePath(args));
    },
    // tileVersion(tilemap): a counter that goes up whenever the Tilemap's tiles (or its width or height) change (setTile,
    // tilemap.set_tile or a write that changes `tiles`); compare it with the value you saw when you searched to know a path
    // is stale.
    tileVersion(tilemap) {
      const e = typeof tilemap === "string" ? world.find(tilemap) : tilemap;
      if (!(e instanceof Entity)) throw new Error(`nav.tileVersion(tilemap) expects an entity with a Tilemap or its id, but got ${inspect(tilemap)}`);
      return N.tileVersion(e.$h);
    },
    // bake(mesh?): bakes now (autoBake does it by itself) and returns the stats.
    bake(mesh) { return N.navBake(mesh === undefined ? "" : String(mesh)); },
  };

  // ================================================================================================================== bt
  // bt: a small behaviour tree in plain JS (docs/SCRIPTING.md, "AI: behaviour trees"). Deterministic: time only advances by
  // the dt the script passes to tick().
  const BT_SUCCESS = "success", BT_FAILURE = "failure", BT_RUNNING = "running";
  const btNode = (label, node) => node;
  function btChildren(label, list) {
    list.forEach((c, i) => {
      if (!c || typeof c.type !== "string") throw new Error(`bt.${label}: child ${i} is not a node (${inspect(c)}); build nodes with bt.sequence, bt.selector, bt.parallel, bt.condition, bt.action, bt.wait, bt.cooldown, bt.repeat, bt.inverter or bt.succeeder`);
    });
    return list;
  }
  // bt.parallel's optional first argument: { succeed: "all" | "any" }. Returns [options, children].
  function btParallelArgs(args) {
    let succeed = "all", children = args;
    const first = args[0];
    if (first !== undefined && first !== null && typeof first === "object" && typeof first.type !== "string") {
      for (const k of Object.keys(first))
        if (k !== "succeed") throw new Error(`bt.parallel: unknown option '${k}'; the only option is succeed ("all" or "any"), e.g. bt.parallel({ succeed: "any" }, childA, childB)`);
      if (first.succeed !== undefined) succeed = first.succeed;
      children = args.slice(1);
    }
    if (succeed !== "all" && succeed !== "any") throw new Error(`bt.parallel: option succeed must be "all" or "any", but got ${inspect(succeed)}; it fails as soon as one child fails either way`);
    return [{ succeed }, btChildren("parallel", children)];
  }
  function btTimes(times) {
    if (times !== undefined && !(Number.isInteger(times) && times >= 1))
      throw new Error(`bt.repeat(child, times): times must be a whole number >= 1 (or left out to repeat forever), but got ${inspect(times)}`);
    return times;
  }
  function btFn(label, fn) {
    if (typeof fn !== "function") throw new Error(`bt.${label} expects a function, e.g. bt.${label}((bb) => bb.ready), but got ${inspect(fn)}`);
    return bindUntrusted(fn);  // a tree a tool builds is ticked later by game code: its conditions and actions keep the tool's rule
  }
  function btHooks(hooks) {  // onEnter / onExit of an action: functions kept for later too
    if (hooks === null || typeof hooks !== "object" || !N.untrustedNow()) return hooks;
    const out = {};
    for (const k of Object.keys(hooks)) out[k] = bindUntrusted(hooks[k]);
    return out;
  }
  function btSeconds(label, s) {
    if (!(typeof s === "number" && s >= 0)) throw new Error(`bt.${label}(seconds): seconds must be a number >= 0, but got ${inspect(s)}`);
    return s;
  }
  class BtTree {
    // `blackboard` is the object every condition and action receives: the state of the thing the tree drives.
    constructor(root, blackboard = {}) {
      if (!root || typeof root.type !== "string") throw new Error(`new bt.Tree(root, blackboard): root must be a node built with bt.sequence, bt.selector, bt.action..., but got ${inspect(root)}`);
      this.root = root; this.blackboard = blackboard; this.clock = 0; this.count = 0; this.dt = 0;
      this.memory = new Map(); this.status = BT_FAILURE;
    }
    tick(dt) {
      if (!(typeof dt === "number" && dt >= 0)) throw new Error(`tree.tick(dt): dt must be a number of seconds >= 0 (pass the dt of onUpdate), but got ${inspect(dt)}`);
      this.clock += dt; this.count++; this.dt = dt;
      this.status = this.run(this.root);
      for (const [node, mem] of this.memory)
        if (node.type === "action" && mem.running && mem.seen !== this.count) { mem.running = false; node.hooks?.onExit?.(this.blackboard, "aborted"); }
      return this.status;
    }
    reset() {
      for (const [node, mem] of this.memory) if (node.type === "action" && mem.running) node.hooks?.onExit?.(this.blackboard, "aborted");
      this.memory.clear();
    }
    // Stops everything running under `node` (a child a bt.parallel ends while it still runs): running actions get
    // onExit(bb, "aborted") and every other node starts fresh the next time it is ticked (a cooldown keeps its timer).
    halt(node) {
      const m = this.memory.get(node);
      if (m) {
        if (node.type === "action") { if (m.running) { m.running = false; node.hooks?.onExit?.(this.blackboard, "aborted"); } }
        else m.seen = -10;
      }
      if (node.children) for (const c of node.children) this.halt(c);
    }
    mem(node) {
      let m = this.memory.get(node);
      if (!m) { m = { seen: -10 }; this.memory.set(node, m); }
      if (m.seen !== this.count - 1 && m.seen !== this.count) {
        const keep = node.type === "cooldown" ? m.until : undefined;
        for (const k of Object.keys(m)) if (k !== "seen" && k !== "running") delete m[k];
        if (keep !== undefined) m.until = keep;
      }
      m.seen = this.count;
      return m;
    }
    run(node) {
      const bb = this.blackboard;
      switch (node.type) {
        case "condition": this.mem(node); return node.fn(bb) ? BT_SUCCESS : BT_FAILURE;
        case "action": {
          const m = this.mem(node);
          if (!m.running) { m.running = true; node.hooks?.onEnter?.(bb); }
          const st = node.fn(bb, this.dt, this);
          if (st !== BT_SUCCESS && st !== BT_FAILURE && st !== BT_RUNNING)
            throw new Error(`bt.action: the function returned ${inspect(st)}; it must return bt.SUCCESS, bt.FAILURE or bt.RUNNING`);
          if (st !== BT_RUNNING) { m.running = false; node.hooks?.onExit?.(bb, st); }
          return st;
        }
        case "sequence": {
          const m = this.mem(node);
          for (let i = m.index ?? 0; i < node.children.length; i++) {
            const st = this.run(node.children[i]);
            if (st === BT_RUNNING) { m.index = i; return BT_RUNNING; }
            if (st === BT_FAILURE) { m.index = 0; return BT_FAILURE; }
          }
          m.index = 0; return BT_SUCCESS;
        }
        case "selector": {
          this.mem(node);
          for (const child of node.children) { const st = this.run(child); if (st !== BT_FAILURE) return st; }
          return BT_FAILURE;
        }
        case "parallel": {
          // Ticks the children in order every tick. A child that succeeded is not ticked again until the node finishes.
          // The first FAILURE fails the node; "all" succeeds when every child has succeeded, "any" at the first success.
          const m = this.mem(node);
          const done = m.done ?? (m.done = new Set());
          let result = BT_RUNNING;
          const running = [];
          for (let i = 0; i < node.children.length; i++) {
            if (done.has(i)) continue;
            const st = this.run(node.children[i]);
            if (st === BT_FAILURE) { result = BT_FAILURE; break; }
            if (st === BT_SUCCESS) { done.add(i); if (node.succeed === "any") { result = BT_SUCCESS; break; } }
            else running.push(i);
          }
          if (result === BT_RUNNING && node.succeed === "all" && done.size === node.children.length) result = BT_SUCCESS;
          if (result === BT_RUNNING && node.children.length === 0) result = node.succeed === "all" ? BT_SUCCESS : BT_FAILURE;
          if (result !== BT_RUNNING) { for (const i of running) this.halt(node.children[i]); m.done = undefined; }
          return result;
        }
        case "repeat": {
          // One run of the child per tick: after a SUCCESS the next run starts on the NEXT tick, so a child that succeeds
          // at once cannot loop forever inside one tick.
          const m = this.mem(node);
          const st = this.run(node.children[0]);
          if (st === BT_FAILURE) { m.count = 0; return BT_FAILURE; }
          if (st === BT_SUCCESS) {
            m.count = (m.count ?? 0) + 1;
            if (node.times !== undefined && m.count >= node.times) { m.count = 0; return BT_SUCCESS; }
          }
          return BT_RUNNING;
        }
        case "wait": {
          const m = this.mem(node);
          m.waited = (m.waited ?? 0) + this.dt;
          if (m.waited >= node.seconds) { m.waited = 0; return BT_SUCCESS; }
          return BT_RUNNING;
        }
        case "cooldown": {
          const m = this.mem(node);
          if (m.until !== undefined && this.clock < m.until) return BT_FAILURE;
          const st = this.run(node.children[0]);
          if (st !== BT_RUNNING) m.until = this.clock + node.seconds;
          return st;
        }
        case "inverter": {
          this.mem(node);
          const st = this.run(node.children[0]);
          return st === BT_SUCCESS ? BT_FAILURE : st === BT_FAILURE ? BT_SUCCESS : BT_RUNNING;
        }
        case "succeeder": {
          this.mem(node);
          const st = this.run(node.children[0]);
          return st === BT_RUNNING ? BT_RUNNING : BT_SUCCESS;
        }
      }
      throw new Error(`bt: unknown node type '${node.type}'; build nodes with bt.sequence, bt.selector, bt.parallel, bt.condition, bt.action, bt.wait, bt.cooldown, bt.repeat, bt.inverter or bt.succeeder`);
    }
  }
  const bt = {
    SUCCESS: BT_SUCCESS, FAILURE: BT_FAILURE, RUNNING: BT_RUNNING, Tree: BtTree,
    sequence: (...children) => btNode("sequence", { type: "sequence", children: btChildren("sequence", children) }),
    selector: (...children) => btNode("selector", { type: "selector", children: btChildren("selector", children) }),
    parallel: (...args) => { const [o, children] = btParallelArgs(args); return { type: "parallel", succeed: o.succeed, children }; },
    condition: (fn) => ({ type: "condition", fn: btFn("condition", fn) }),
    action: (fn, hooks = {}) => ({ type: "action", fn: btFn("action", fn), hooks: btHooks(hooks) }),
    wait: (seconds) => ({ type: "wait", seconds: btSeconds("wait", seconds) }),
    cooldown: (seconds, child) => ({ type: "cooldown", seconds: btSeconds("cooldown", seconds), children: btChildren("cooldown", [child]) }),
    repeat: (child, times) => ({ type: "repeat", times: btTimes(times), children: btChildren("repeat", [child]) }),
    inverter: (child) => ({ type: "inverter", children: btChildren("inverter", [child]) }),
    succeeder: (child) => ({ type: "succeeder", children: btChildren("succeeder", [child]) }),
  };

  // Game feel settings and the generic action entry point (docs/GAME_FEEL.md).
  const feelOpt = (v, what) => {
    if (v === null || v === undefined) return null;
    if (typeof v !== "boolean") throw new Error(`${what} must be true, false or null (follow the system) but got ${inspect(v)}`);
    return v;
  };
  const feel = {
    // Whether shake and squash are turned way down and hit-stop shortened: the game's own choice when it set one, else the
    // operating system's "reduce motion". Assign true / false to set the player's choice, null to follow the system again.
    get reduceMotion() { return N.feelInfo(null)[2]; },
    set reduceMotion(v) { N.feelSet("reduceMotion", feelOpt(v, "feel.reduceMotion")); },
    // Whether flashes are turned down (faint and always fading, never full-bright): the game's choice, else the system's reduce motion.
    get reducedEffects() { return N.feelInfo(null)[3]; },
    set reducedEffects(v) { N.feelSet("reducedEffects", feelOpt(v, "feel.reducedEffects")); },
    // Runs an action given as data: { action: "shake" | "hitStop" | "flash" | "knockback" | "squash", ...options }, on `target`
    // (an entity or its id; the camera to shake, default camera.main) - what clip events and the feel.* commands do.
    do(action, target) {
      if (!isObj(action) || Array.isArray(action)) throw new Error(`feel.do(action): expected an object like { action: "flash", color: "#fff" } but got ${inspect(action)}`);
      const { action: name, ...opts } = action;
      N.feelDo(target === undefined || target === null ? null : entityHandle(target, "feel.do(action, target)"), feelAction(name, opts, "feel.do(action)"));
    },
    // A pooled label that moves for a moment (damage numbers, "+50 gold"): feel.floatingText("-12", [x, y], { preset: "arc" }).
    floatingText(text, at, opts) {
      if (typeof text !== "string" && typeof text !== "number") throw new Error(`feel.floatingText(text, at, opts): text must be a string or a number but got ${inspect(text)}`);
      if (at === undefined || at === null) throw new Error("feel.floatingText(text, at, opts): `at` is required: a position such as [x, y] (world) or { x, y } with opts.space \"screen\"");
      const o = opts ?? {};
      if (!isObj(o) || Array.isArray(o)) throw new Error(`feel.floatingText(text, at, opts): opts must be an object such as { preset: "rise" } but got ${inspect(o)}`);
      N.feelDo(null, feelAction("floatingText", { ...o, text: String(text), at }, "feel.floatingText(text, at, opts)"));
    },
    // Ends the effects of `target` (flash, shake, squash, knockback) at once; no argument = every effect, hit-stops included.
    cancel(target) { N.feelCancel(target === undefined || target === null ? null : entityHandle(target, "feel.cancel(target)")); },
  };

  // ================================================================================================================== sight
  // tilemap.fov(options) / tilemap.lineOfSight(options): sight on the cells of a Tilemap (the commands tilemap.fov and
  // tilemap.line_of_sight; docs/ai-guide/AI_GUIDE_RECIPES_WORLD.md, "9.18.1 Fog of war"). Entities are passed as the entity or its id,
  // cells as [col, row] or { col, row }.
  {
    const sightCall = (label, command, options, cellKeys) => {
      if (options === null || typeof options !== "object" || Array.isArray(options) || options instanceof Entity) {
        throw new Error(`${label}(options) expects an object such as { tilemap: "ground", from: [3, 2], radius: 8 }, got ${inspect(options)}`);
      }
      const args = Object.assign({}, options);
      for (const key of ["tilemap", "memory"]) {
        if (args[key] instanceof Entity) args[key] = args[key].id;
      }
      for (const key of cellKeys) {
        const c = args[key];
        if (c && typeof c === "object" && !Array.isArray(c) && "col" in c && "row" in c) args[key] = [c.col, c.row];
      }
      const r = N.callCommand(command, plain(args));
      if (!r.ok) {
        const err = r.error || {};
        const e = new Error(`${label} failed: ${err.message || "unknown error"}` + (err.hint ? ` (hint: ${err.hint})` : ""));
        e.code = err.code; e.hint = err.hint;
        throw e;
      }
      return r.result;
    };
    // fov({ tilemap, from, radius?, metric?, blocking?, memory?, cells?, rows? }): the cells `from` sees. Returns { count, window,
    // rows?, cells?, memory? } (see the command tilemap.fov); throws on a bad argument.
    tilemapApi.fov = (options) => sightCall("tilemap.fov", "tilemap.fov", options, ["from"]);
    // lineOfSight({ tilemap, from, to, radius?, metric?, blocking? }): { visible, distance, cells, blocker }.
    tilemapApi.lineOfSight = (options) => sightCall("tilemap.lineOfSight", "tilemap.line_of_sight", options, ["from", "to"]);
  }
  // tilemap.rewrite(options): the rewrite rules of the command of the same name, run now (one call, no frames to wait for).
  // Returns the command's result ({ rows, legend, counts, rewrites, ruleRewrites, work, notes, warnings?, frames?, ... }); a problem throws
  // an Error with the command's message (it names the JSON pointer) and hint.
  tilemapApi.rewrite = function rewrite(options) {
    if (options === null || typeof options !== "object" || Array.isArray(options)) {
      throw new Error(`tilemap.rewrite(options) expects an object such as { rules: { rules: { grow: { from: ["water ."], to: ["water water"], rotate: true } }, program: [{ apply: "grow", times: 10 }] }, grid: ["......", "..~..."], legend: { "~": 1 }, seed: rng.int(0, 2147483647) } (or file: "rules/cave.rewrite.json" instead of rules), got ${inspect(options)}`);
    }
    const args = Object.assign({}, options);
    for (const key of ["from", "into"]) {
      if (args[key] instanceof Entity) args[key] = args[key].id;
    }
    const r = N.callCommand("tilemap.rewrite", plain(args));
    if (!r.ok) {
      const err = r.error || {};
      const e = new Error(`tilemap.rewrite failed: ${err.message || "unknown error"}` + (err.hint ? ` (hint: ${err.hint})` : ""));
      e.code = err.code; e.hint = err.hint;
      throw e;
    }
    return r.result;
  };

  const factoria = {
    Behaviour, Entity, feel, world, input, audio, physics, nav, time, camera, debug, scene, tilemap: tilemapApi, level: levelApi, game, screen, storage, rng, fa,
    vec2, vec3, color, Vec2, Vec3, Color, math, session, ToolError, didYouMean, particles, vfx, timeline, voxel, ragdoll, data, dialogue, ui, assets, plugins, platform, http, websocket, analytics, remoteConfig, i18n,
    window: windowApi, clipboard: clipboardApi, playable: playableApi, render, mesh, tween, ease, cancelTweens, bt, net,
  };
  // Read checks (development runs): every plain-object namespace; classes, functions and the plugins Proxy are left as they are.
  // `session` is the game's own bag of values (session.lives = 3): any key may be read before it is written.
  for (const k of Object.keys(factoria)) if (k !== "session") strictNamespace(k, factoria[k]);

  // ============================================================================================ eval serialization
  function summarize(v, depth, seen) {
    if (v === undefined) return null;
    if (v === null || typeof v === "boolean" || typeof v === "string") return v;
    if (typeof v === "number") return Number.isFinite(v) ? v : String(v);
    if (typeof v === "bigint") return String(v) + "n";
    if (typeof v === "symbol") return String(v);
    if (typeof v === "function") return `[Function ${v.name || "anonymous"}]`;
    if (v instanceof Entity) {
      if (!v.alive) return { entity: v.id, alive: false };
      return { entity: v.id, name: v.name, tags: v.tags, components: v.components() };
    }
    if (v instanceof Error) return { error: `${v.name}: ${v.message}` };
    if (seen.has(v)) return "[Circular]";
    if (depth > 8) return "[...]";
    seen.add(v);
    let out;
    if (v instanceof Map) out = Object.fromEntries([...v].map(([k, x]) => [String(k), summarize(x, depth + 1, seen)]));
    else if (v instanceof Set) out = [...v].map((x) => summarize(x, depth + 1, seen));
    else if (Array.isArray(v)) out = v.map((x) => summarize(x, depth + 1, seen));
    else if (typeof v.toJSON === "function") out = summarize(v.toJSON(), depth + 1, seen);
    else { out = {}; for (const k of Object.keys(v)) out[k] = summarize(v[k], depth + 1, seen); }
    seen.delete(v);
    return out;
  }
  const serialize = (v) => JSON.stringify(summarize(v, 0, new WeakSet()));

  // ================================================================================================ factoria:test
  class AssertionError extends Error {
    constructor(message) { super(message); this.name = "AssertionError"; }
  }
  const short = (v) => {
    let s = inspect(v);
    if (typeof v === "string") s = JSON.stringify(v);
    return s.length > 240 ? s.slice(0, 237) + "..." : s;
  };
  function normalizeForEq(v) {
    if (v instanceof Entity) return v;
    if (isObj(v) && typeof v.toJSON === "function") return v.toJSON();
    return v;
  }
  function deepEqual(a, b) {
    a = normalizeForEq(a); b = normalizeForEq(b);
    if (Object.is(a, b)) return true;
    if (typeof a === "number" && typeof b === "number") return Math.abs(a - b) < 1e-6 * Math.max(1, Math.abs(a), Math.abs(b));
    if (!isObj(a) || !isObj(b)) return false;
    if (a instanceof Entity || b instanceof Entity) return a === b;
    if (Array.isArray(a) !== Array.isArray(b)) return false;
    const ka = Object.keys(a).filter((k) => a[k] !== undefined), kb = Object.keys(b).filter((k) => b[k] !== undefined);
    if (ka.length !== kb.length) return false;
    for (const k of ka) if (!deepEqual(a[k], b[k])) return false;
    return true;
  }

  let currentFile = "";
  let testCurrentName = "";
  let netTestOpen = false;  // net.testSession: closed when its test ends
  let testIdx = 0;  // the running test's place in its file (the name of a failure's picture)
  let testSeq0 = 0;  // the log sequence number when the running test began: game.observe counts the errors after it
  function locate(err) {
    const stack = String((err && err.stack) || "");
    const lines = stack.split("\n");
    for (const l of lines) {
      if (currentFile && l.includes(currentFile)) {
        const m = l.match(/([^\s(]+:\d+(?::\d+)?)\)?\s*$/);
        if (m) return m[1].replace(/\?v=\d+/g, "");
      }
    }
    return "";
  }

  function makeMatchers(received, negate) {
    const fail = (matcher, expectedText, extra) => {
      const label = negate ? `expect(received).not.${matcher}(${expectedText})` : `expect(received).${matcher}(${expectedText})`;
      throw new AssertionError(`${label}\n  ${negate ? "expected NOT: " : "expected: "}${extra.expected}\n  received: ${extra.received === undefined ? short(received) : extra.received}`);
    };
    const check = (pass, matcher, expected, extra = {}) => {
      if (pass === negate) fail(matcher, expected === undefined ? "" : short(expected), { expected: extra.expectedText ?? short(expected), received: extra.received });
    };
    // expect(game.audioLog()).toContainPlayed(path, { times, bus, source }): `path` is a project-relative clip path, a
    // file name ("jump.wav" matches "assets/sfx/jump.wav") or a RegExp. Plays whose clip failed to load do not count.
    const played = (matcher, path, o = {}) => {
      if (!Array.isArray(received) || received.some((x) => !isObj(x) || typeof x.path !== "string")) {
        throw new AssertionError(`expect(log).${matcher}(path): the received value must be the array returned by game.audioLog(), ` +
          `e.g. expect(game.audioLog()).${matcher}("assets/sfx/jump.wav"), but got ${received === gameApi ? "the game object" : short(received)}`);
      }
      const want = path instanceof RegExp ? path : String(path).replace(/^\.\//, "");
      const pathOk = (p) => (want instanceof RegExp ? p.search(want) >= 0 : p === want || p.endsWith("/" + want));
      const source = o.source instanceof Entity ? o.source.id : o.source;
      const hits = received.filter((x) => x.kind !== "setVoiceVolume" && x.ok !== false && pathOk(x.path) && (o.bus === undefined || x.bus === o.bus) &&
        (source === undefined || x.source === source));
      const pass = o.times === undefined ? hits.length > 0 : hits.length === o.times;
      let expectedText = `a play of ${want instanceof RegExp ? want : JSON.stringify(want)}`;
      if (o.times !== undefined) expectedText += ` exactly ${o.times} time(s)`;
      if (o.bus !== undefined) expectedText += ` on bus "${o.bus}"`;
      if (source !== undefined) expectedText += ` from entity "${source}"`;
      const groups = new Map();
      for (const x of received) {
        if (x.kind === "setVoiceVolume") continue;
        const key = x.path + (x.ok === false ? " (FAILED TO LOAD: see the audio error in the log)" : ` [${x.bus}]`);
        if (!groups.has(key)) groups.set(key, []);
        groups.get(key).push(x.frame);
      }
      const parts = [...groups].slice(0, 12).map(([k, frames]) => `${k} x${frames.length} (frame${frames.length > 1 ? "s" : ""} ${frames.slice(0, 5).join(", ")}${frames.length > 5 ? ", ..." : ""})`);
      if (groups.size > 12) parts.push(`... ${groups.size - 12} more clips`);
      const got = received.length === 0
        ? "no sounds played (the log is cleared before each test: step the game after the action that plays the sound)"
        : parts.join("; ");
      check(pass, matcher, want instanceof RegExp ? String(want) : want, { expectedText, received: got });
    };
    const m = {
      toBe(e) { check(Object.is(received, e), "toBe", e); },
      toEqual(e) { check(deepEqual(received, e), "toEqual", e); },
      toBeCloseTo(e, digits = 2) {
        const pass = typeof received === "number" && Math.abs(received - e) < Math.pow(10, -digits) / 2;
        check(pass, "toBeCloseTo", e, { expectedText: `${short(e)} (within ${Math.pow(10, -digits) / 2})` });
      },
      toBeGreaterThan(e) { check(received > e, "toBeGreaterThan", e, { expectedText: `> ${short(e)}` }); },
      toBeGreaterThanOrEqual(e) { check(received >= e, "toBeGreaterThanOrEqual", e, { expectedText: `>= ${short(e)}` }); },
      toBeLessThan(e) { check(received < e, "toBeLessThan", e, { expectedText: `< ${short(e)}` }); },
      toBeLessThanOrEqual(e) { check(received <= e, "toBeLessThanOrEqual", e, { expectedText: `<= ${short(e)}` }); },
      toBeTruthy() { check(!!received, "toBeTruthy", undefined, { expectedText: "a truthy value" }); },
      toBeFalsy() { check(!received, "toBeFalsy", undefined, { expectedText: "a falsy value" }); },
      toBeNull() { check(received === null, "toBeNull", null); },
      toBeUndefined() { check(received === undefined, "toBeUndefined", undefined, { expectedText: "undefined" }); },
      toBeDefined() { check(received !== undefined, "toBeDefined", undefined, { expectedText: "a defined value" }); },
      toBeNaN() { check(Number.isNaN(received), "toBeNaN", undefined, { expectedText: "NaN" }); },
      toContain(e) {
        let pass = false;
        if (typeof received === "string") pass = received.includes(e);
        else if (received && typeof received[Symbol.iterator] === "function") pass = [...received].some((x) => x === e || deepEqual(x, e));
        check(pass, "toContain", e, { expectedText: `to contain ${short(e)}` });
      },
      toHaveLength(n) {
        const len = received == null ? undefined : received.length;
        check(len === n, "toHaveLength", n, { expectedText: `length ${n}`, received: `length ${len} (${short(received)})` });
      },
      toMatch(re) {
        const pass = typeof received === "string" && (re instanceof RegExp ? re.test(received) : received.includes(re));
        check(pass, "toMatch", re instanceof RegExp ? String(re) : re, { expectedText: `to match ${re}` });
      },
      // toMatchObject(subset): every field of `subset` is in the received object with an equal value, recursively (an
      // object may have more fields; arrays must have the same length and each element matches its subset).
      toMatchObject(subset) {
        if (!isObj(received) || !isObj(subset)) throw new AssertionError(`expect(x).toMatchObject(subset): both the received value and the subset must be objects, got ${short(received)} and ${short(subset)}`);
        const sub = (a, b) => {
          a = normalizeForEq(a); b = normalizeForEq(b);
          if (!isObj(a) || !isObj(b) || a instanceof Entity || b instanceof Entity) return deepEqual(a, b);
          if (Array.isArray(b)) return Array.isArray(a) && a.length === b.length && b.every((x, i) => sub(a[i], x));
          return Object.keys(b).every((k) => b[k] === undefined ? true : k in a && sub(a[k], b[k]));
        };
        check(sub(received, subset), "toMatchObject", subset, { expectedText: `an object containing ${short(subset)}` });
      },
      toBeInstanceOf(C) { check(received instanceof C, "toBeInstanceOf", C.name, { expectedText: `instance of ${C.name}` }); },
      toContainPlayed(path, o) { played("toContainPlayed", path, o); },
      toHavePlayed(path, o) { played("toHavePlayed", path, o); },
      toThrow(expected) {
        let threw = false, error;
        if (typeof received !== "function") throw new AssertionError("expect(fn).toThrow(): the received value is not a function. Wrap the code: expect(() => ...).toThrow()");
        try { received(); } catch (e) { threw = true; error = e; }
        let pass = threw;
        if (threw && expected !== undefined) {
          const msg = String((error && error.message) ?? error);
          pass = expected instanceof RegExp ? expected.test(msg) : typeof expected === "string" ? msg.includes(expected) : error instanceof expected;
        }
        check(pass, "toThrow", expected, {
          expectedText: expected === undefined ? "the function to throw" : `to throw ${expected instanceof RegExp ? expected : typeof expected === "string" ? JSON.stringify(expected) : expected.name}`,
          received: threw ? `threw ${short(String((error && error.message) ?? error))}` : "did not throw",
        });
      },
    };
    if (matcherProto) Object.setPrototypeOf(m, matcherProto);
    return m;
  }
  const matcherProto = STRICT ? strictProto("expect(...)", (o) => Object.keys(o)) : null;
  function expect(received) {
    const m = makeMatchers(received, false);
    m.not = makeMatchers(received, true);
    return m;
  }

  // Test registry
  let suiteStack = [];
  let tests = [];
  function currentHooks(kind) {
    const out = [];
    for (const s of suiteStack) out.push(...s[kind]);
    return out;
  }
  function describe(name, fn) {
    const suite = { name, beforeEach: [], afterEach: [], skip: false };
    suiteStack.push(suite);
    try { fn(); } finally { suiteStack.pop(); }
  }
  describe.skip = (name, fn) => {
    const suite = { name, beforeEach: [], afterEach: [], skip: true };
    suiteStack.push(suite);
    try { fn(); } finally { suiteStack.pop(); }
  };
  // The errors a test says it expects: RegExp or string (a part of the logged error's text). From test(name, fn, { expectErrors: [...] })
  // and game.expectErrors(...); testRun fails a test whose game logged an error that none of them matches, and one with a pattern
  // that matched nothing.
  function errorPatterns(list, where) {
    const out = [];
    for (const p of list.flat()) {
      if (!(p instanceof RegExp) && !(typeof p === "string" && p !== "")) {
        throw new Error(`${where} expects regular expressions or non-empty strings (a part of the error's text), e.g. /missing file/, but got ${inspect(p)}`);
      }
      out.push({ pattern: p, hit: false });
    }
    return out;
  }
  const errorMatches = (e, message) => (e.pattern instanceof RegExp ? new RegExp(e.pattern.source, e.pattern.flags.replace(/[gy]/g, "")).test(message) : message.includes(e.pattern));
  // Checks the arguments of test() and test.skip() (a mistake in a skipped test shows before the test is switched on) and returns the
  // test's expected errors.
  function testArgs(who, name, fn, options) {
    // A skipped test may be only a name ("pending"): there is nothing to run, so a missing body is fine there.
    if (typeof fn !== "function" && !(who === "test.skip" && fn === undefined && options === undefined)) throw new Error(`${who}('${name}', fn): the second argument must be a function`);
    let expected = [];
    let capabilities = [];
    if (options !== undefined) {
      if (!isObj(options)) throw new Error(`${who}('${name}', fn, options): options must be an object like { expectErrors: [/pattern/] }, but got ${inspect(options)}`);
      for (const k of Object.keys(options)) {
        if (k !== "expectErrors" && k !== "capabilities") {
          const sug = closest(k, ["expectErrors", "capabilities"]);
          throw new Error(`${who}('${name}', fn, options): unknown option '${k}'${sug ? `; did you mean '${sug}'?` : ""} The options are expectErrors and capabilities`);
        }
      }
      if (options.expectErrors !== undefined) {
        if (!Array.isArray(options.expectErrors)) throw new Error(`${who}('${name}', fn, options): expectErrors must be an array of RegExp or strings, but got ${inspect(options.expectErrors)}`);
        expected = errorPatterns(options.expectErrors, `${who}('${name}', fn, { expectErrors })`);
      }
      if (options.capabilities !== undefined) {
        const list = typeof options.capabilities === "string" ? [options.capabilities] : options.capabilities;
        if (!Array.isArray(list)) throw new Error(`${who}('${name}', fn, options): capabilities must be an array of capability names such as ["writeProject"], but got ${inspect(options.capabilities)}`);
        // The teaching error of CapabilitySet::parse: the unknown name, its JSON pointer inside the option and "did you mean".
        const bad = N.capabilitiesCheck(list, "/options/capabilities");
        if (bad) throw new Error(`${currentFile}: ${who}('${name}', fn, { capabilities }): ${bad}`);
        capabilities = list;
      }
    }
    return { expected, capabilities };
  }
  function test(name, fn, options) {
    const { expected, capabilities } = testArgs("test", name, fn, options);
    tests.push({
      name: [...suiteStack.map((s) => s.name), name].join(" > "),
      fn, skip: suiteStack.some((s) => s.skip), expected, capabilities,
      before: suiteStack.flatMap((s) => s.beforeEach), after: suiteStack.flatMap((s) => s.afterEach),
    });
  }
  test.skip = (name, fn, options) => {
    testArgs("test.skip", name, fn, options);
    tests.push({ name: [...suiteStack.map((s) => s.name), name].join(" > "), fn, skip: true, expected: [], capabilities: [], before: [], after: [] });
  };
  const beforeEach = (fn) => { if (suiteStack.length) suiteStack[suiteStack.length - 1].beforeEach.push(fn); else throw new Error("beforeEach must be called inside describe()"); };
  const afterEach = (fn) => { if (suiteStack.length) suiteStack[suiteStack.length - 1].afterEach.push(fn); else throw new Error("afterEach must be called inside describe()"); };

  // robust(check, { runs = 5, nudge = 0.005 }): runs `check(p)` `runs` times, each with its own small, repeatable offsets, and
  // fails when any run fails. Run 0 is not perturbed. `p.nudge(...targets)` moves entities (Entity or id) by up to `nudge`
  // metres on each axis; `p.nudgeBodies()` does it for every entity with a RigidBody2D/3D. The offsets come from a hash of
  // the run, the entity id and the axis (no RNG: the same test nudges the same way everywhere). The check loads its own
  // scene, so every run starts fresh.
  function robust(check, options = {}) {
    if (typeof check !== "function") throw new Error("robust(check, options): the first argument must be a function (p) => void");
    const known = ["runs", "nudge"];
    for (const k of Object.keys(options)) {
      if (!known.includes(k)) {
        const sug = closest(k, known);
        throw new Error(`robust(): unknown option '${k}'${sug ? `; did you mean '${sug}'?` : ""} Options: ${known.join(", ")}`);
      }
    }
    const runs = options.runs ?? 5, amount = options.nudge ?? 0.005;
    if (!Number.isInteger(runs) || runs < 1) throw new Error(`robust(): runs must be an integer >= 1 (got ${runs})`);
    if (!(amount >= 0)) throw new Error(`robust(): nudge must be a number of metres >= 0 (got ${amount})`);
    const unit = (run, id, axis) => {  // FNV-1a of "run:id:axis" -> [-1, 1]
      let h = 2166136261;
      const str = `${run}:${id}:${axis}`;
      for (let i = 0; i < str.length; i++) { h ^= str.charCodeAt(i); h = Math.imul(h, 16777619) >>> 0; }
      return (h / 4294967295) * 2 - 1;
    };
    for (let run = 0; run < runs; run++) {
      const p = {
        run, runs,
        nudge(...targets) {
          for (const t of targets.flat()) {
            const e = t instanceof Entity ? t : world.find(t);
            if (!e) throw new Error(`robust(): nudge target '${t}' was not found in the scene`);
            if (run === 0) continue;
            const q = e.position;
            e.position = { x: q.x + unit(run, e.id, "x") * amount, y: q.y + unit(run, e.id, "y") * amount, z: q.z + unit(run, e.id, "z") * amount };
          }
        },
        nudgeBodies() { this.nudge(world.entities().filter((e) => e.has("RigidBody3D") || e.has("RigidBody2D"))); },
      };
      try { check(p); } catch (err) {
        const msg = err && err.message !== undefined ? err.message : String(err);
        const wrapped = new Error(`robust(): run ${run} of ${runs} failed${run === 0 ? " (not perturbed)" : ` (positions nudged by up to ${amount} m)`}: ${msg}\n` +
          `  A check that fails only under nudges depends on rounding, so it can differ per platform: assert what holds for every run ` +
          `(reached / delivered / a range), not an exact frame count or position.`);
        if (err && err.stack) wrapped.stack = `${wrapped.message}\n${err.stack}`;
        throw wrapped;
      }
    }
  }

  const stepN = (n) => N.testStep(n);
  // A position, or a widget id / Entity (an Interactable too, also one in world space): the centre of its laid-out rectangle (the
  // safe area is included; a widget moves one game.step after game.setSafeArea). An Interactable that only a render target shown on a
  // mesh draws is aimed through the mesh: a point of the screen where the pointer reaches it.
  // A widget is laid out first (a panel opened since the last step has no rectangle yet) and one that cannot be clicked throws.
  const posArg = (p, what, check = true) => {
    if (typeof p === "string" || p instanceof Entity) {
      const h = entityHandle(p, what);
      N.uiLayout();
      const why = what === "game.mouseMove" || !check ? null : N.uiUnclickable(h);
      if (why) throw new Error(`${what}: ${inspect(p)} cannot be clicked: ${why}`);
      const aim = N.uiAim(h);  // an Interactable that only a render-target page shows: a point of the mesh that shows it
      if (typeof aim === "string") throw new Error(`${what}: ${inspect(p)} has no place on the screen: ${aim}`);
      if (aim !== null) return aim;
      const r = N.screenRect(h);
      if (r === null) throw new Error(`${what}: ${inspect(p)} has no screen rectangle: pass a UI widget or a screen-space Text, or a position {x, y}`);
      return [r[0] + r[2] / 2, r[1] + r[3] / 2];
    }
    if (Array.isArray(p)) return [p[0], p[1]];
    if (isObj(p) && typeof p.x === "number") return [p.x, p.y];
    throw new Error(`${what} expects a screen position {x, y} or [x, y], got ${inspect(p)}`);
  };
  // ---- game.settle / game.observe / game.expectSeen (docs/scripting/SCRIPTING_TESTS_TOOLS.md, "Waiting until the game is still")
  // What a player would see is the UI (ui.state), so a settled game is one where no widget field, no watched game.state key and no
  // running tween changed for quietMs of engine time (frames times the fixed step: never the wall clock).
  const SEEN_WIDGET_FIELDS = ["text", "value", "visible", "interactable"];
  const SEEN_TOP_KEYS = ["scene", "widgets", "state", "errors"];
  const roundJson = (v) => {  // numbers to 1/1000: a last digit that differs between CPUs never decides "still" or "equal"
    if (typeof v === "number") return Number.isFinite(v) ? Math.round(v * 1000) / 1000 : v;
    if (Array.isArray(v)) return v.map(roundJson);
    if (isObj(v)) { const o = {}; for (const k of Object.keys(v)) o[k] = roundJson(v[k]); return o; }
    return v;
  };
  const clip = (s) => (s.length > 120 ? s.slice(0, 117) + "..." : s);
  const brief = (v) => clip(v === undefined ? "undefined" : JSON.stringify(v));
  // Two texts for the error of settle, cut to a line. When the cut ones read the same (a text that grows at its end) the end is shown.
  const clipPair = (a, b) => {
    const ca = clip(a), cb = clip(b);
    if (ca !== cb || (a.length <= 120 && b.length <= 120)) return [ca, cb];
    const tail = (s) => (s.length > 120 ? "..." + s.slice(-117) : s);
    return [tail(a), tail(b)];
  };
  // Equality of the expected value `a` and the seen one `b`; numbers within 1e-5 (relative above 1), so a platform's last digit does not
  // fail a test. An object of `a` is compared as a subset (the fields it names; `b` may have more), a list element by element.
  function seenEqual(a, b) {
    if (typeof a === "number" && typeof b === "number") return a === b || Math.abs(a - b) <= 1e-5 * Math.max(1, Math.abs(a), Math.abs(b));
    if (Array.isArray(a) && Array.isArray(b)) return a.length === b.length && a.every((x, i) => seenEqual(x, b[i]));
    if (isObj(a) && isObj(b) && !Array.isArray(a) && !Array.isArray(b))
      return Object.keys(a).every((k) => a[k] === undefined || (Object.hasOwn(b, k) && seenEqual(a[k], b[k])));
    return a === b;
  }
  // The options of settle and observe: unknown names are refused with a "did you mean", keys is a list of non-empty strings.
  function watchOptions(what, options, allowed) {
    if (options === undefined) return {};
    if (!isObj(options) || Array.isArray(options)) throw new Error(`${what} expects an options object like { ${allowed.join(", ")} }, but got ${inspect(options)}`);
    for (const k of Object.keys(options)) {
      if (allowed.includes(k)) continue;
      const sug = closest(k, allowed);
      throw new Error(`${what}: unknown option '${k}'${sug ? `; did you mean '${sug}'?` : ""} Use ${allowed.join(", ")}.`);
    }
    const keys = options.keys === undefined ? [] : options.keys;
    if (!Array.isArray(keys) || keys.some((k) => typeof k !== "string" || k === ""))
      throw new Error(`${what}: keys must be a list of game.state keys such as ["score", "scene"] (a dotted path reaches inside: "physics.bodies"), but got ${inspect(options.keys)}`);
    if (options.within !== undefined && (typeof options.within !== "string" || options.within === ""))
      throw new Error(`${what}: within must be the id of a widget (only it and the widgets under it are watched), but got ${inspect(options.within)}`);
    return { keys: keys.slice(), within: options.within };
  }
  // The chosen keys of game.state: { values, missing: [key], complete }. A key is a top-level name of game.state ("score") or a dotted
  // path inside one ("input.mouse"). game.state lists at most 200 entities: without a key under "entities" none is asked for.
  function seenState(keys) {
    const values = {}, missing = [];
    let complete = true;
    if (keys.length === 0) return { values, missing, complete };
    const wantEntities = keys.some((k) => k === "entities" || k.startsWith("entities."));
    const s = fa.call("game.state", wantEntities ? {} : { maxEntities: 0 });
    if (wantEntities && (s.complete === false || s.truncated === true)) complete = false;
    for (const key of keys) {
      let cur = Object.hasOwn(s, key) ? s[key] : undefined, found = Object.hasOwn(s, key);
      if (!found) {
        cur = s; found = true;
        for (const part of key.split(".")) {
          if (cur === null || typeof cur !== "object" || !Object.hasOwn(cur, part)) { found = false; break; }
          cur = cur[part];
        }
      }
      if (found) values[key] = cur; else missing.push(key);
    }
    return { values, missing, complete };
  }
  function seenUi(within) {
    const r = fa.call("ui.state", within === undefined ? {} : { within });
    return { widgets: Array.isArray(r.widgets) ? r.widgets : [], complete: r.complete !== false, missing: r.missing, hint: r.hint };
  }
  function seenLayout() {  // a panel the test opened since the last step has no rectangle yet
    try { N.uiLayout(); } catch (e) { if (!/no UI system/.test(String(e && e.message))) throw e; }
  }
  // The errors the game logged since the running test began (what fails the test at its end, console.error not counted).
  function seenErrors() {
    const left = new Map(consoleErrorTexts);
    let n = 0;
    for (const r of N.logErrors(testSeq0)) {
      const l = r.category === "script" ? left.get(r.message) : 0;
      if (l > 0) { left.set(r.message, l - 1); continue; }
      n++;
    }
    return n;
  }
  // What a tween moves, for the error of settle: "'hero' Transform.position (y)", "a number tween", "a plain object (x)".
  function tweenLabel(t) {
    const target = t.target;
    if (typeof target === "number") return "a number tween (tween(from, to, { onUpdate }))";
    const props = Object.keys(t.props || {}).join(", ");
    let who = "a plain object";
    try {
      if (target && typeof target.$t === "number" && typeof target.$f === "number" && types[target.$t]) {
        const ty = types[target.$t];
        who = `'${N.idOf(target.$h)}' ${ty.name}.${ty.fields[target.$f] ? ty.fields[target.$f].name : "?"}`;
      } else if (target && typeof target.$type === "string") who = String(target);
    } catch (e) { who = "a destroyed entity"; }
    return `${who} (${props})`;
  }
  // The active tweens as game.settle sees them: the labels of the finite ones still running (the game is not still while one runs),
  // the labels of the endless ones, and how many tweens each label has. A game pause (time.scale 0) stops tween updates too (the
  // timers do not tick), so no tween is going to move then. settleSnapshot and the play.to_test tool ($tweenActivity) both use it.
  function tweenScan() {
    const running = !tweens.allPaused && tweens.timeScale > 0 && N.timeInfo()[4] > 0;
    const blocking = [], endless = [], counts = new Map();
    for (const t of tweens.list) {
      if (!t.active) continue;
      const label = tweenLabel(t);
      counts.set(label, (counts.get(label) || 0) + 1);
      if (!Number.isFinite(t.o.repeat)) endless.push(label);
      else if (running && !t.paused) blocking.push(label);
    }
    return { blocking, endless, counts };
  }
  // For a tool that waits for the game from outside (play.to_test's recording run): { blocking: finite tweens still running, counts:
  // { label: active tweens } }. Not enumerable and `$`-named: it is no part of the API a game uses.
  Object.defineProperty(fa, "$tweenActivity", {
    value() {
      const { blocking, counts } = tweenScan();
      return { blocking: blocking.length, counts: Object.fromEntries(counts) };
    },
  });
  // Everything settle watches, as name -> text (equal text = nothing moved), plus the finite tweens that are still running: those
  // are going to move something, so the game is not still while one runs. A tween that repeats forever is idle motion: it is
  // watched only through what it changes (the UI, a key) and named in the error when something keeps moving.
  function settleSnapshot(o) {
    const things = new Map();
    const st = seenState(o.keys);
    for (const k of o.keys) things.set(`game.state key '${k}'`, Object.hasOwn(st.values, k) ? JSON.stringify(roundJson(st.values[k])) ?? "undefined" : "(absent)");
    for (const w of seenUi(o.within).widgets) {
      const id = String(w.id);
      for (const f of ["rect", "text", "value", "visible", "interactable"]) things.set(`widget '${id}' ${f}`, JSON.stringify(roundJson(w[f])) ?? "undefined");
    }
    const { blocking, endless, counts } = tweenScan();
    for (const [label, n] of counts) things.set(`tween ${label}`, String(n));
    return { things, blocking, endless };
  }
  function settle(options) {
    const what = "game.settle";
    if (!isObj(options) || Array.isArray(options) || options.timeoutMs === undefined)
      throw new Error(`${what}({ timeoutMs }) needs timeoutMs, the engine time to wait at most: game.settle({ timeoutMs: 3000 }). Optional: quietMs (default 200, how long nothing may move), keys (game.state keys to watch), within (a widget id: watch only that branch of the UI). Got ${inspect(options)}`);
    const w = watchOptions(what, options, ["timeoutMs", "quietMs", "keys", "within"]);
    const timeoutMs = options.timeoutMs, quietMs = options.quietMs === undefined ? 200 : options.quietMs;
    if (typeof timeoutMs !== "number" || !Number.isFinite(timeoutMs) || timeoutMs <= 0) throw new Error(`${what}: timeoutMs must be a number of milliseconds above 0 (engine time), e.g. 3000, but got ${inspect(timeoutMs)}`);
    if (typeof quietMs !== "number" || !Number.isFinite(quietMs) || quietMs < 0) throw new Error(`${what}: quietMs must be a number of milliseconds, 0 or more (default 200), but got ${inspect(quietMs)}`);
    const dtMs = N.timeInfo()[1] * 1000;
    const maxFrames = Math.floor(timeoutMs / dtMs + 1e-9), quietFrames = Math.max(1, Math.ceil(quietMs / dtMs - 1e-9));
    if (quietFrames > maxFrames)
      throw new Error(`${what}: timeoutMs (${timeoutMs}) leaves ${maxFrames} frame(s) of ${Math.round(dtMs * 100) / 100} ms, fewer than the ${quietFrames} frame(s) that quietMs (${quietMs}) needs with nothing moving, so the game could never be still for that long. Raise timeoutMs to at least ${quietFrames * Math.round(dtMs * 100) / 100} or lower quietMs.`);
    const o = { keys: w.keys, within: w.within };
    let prev = settleSnapshot(o);
    const changed = new Map();  // name -> { from, to, frame } of its latest change
    let still = 0;
    for (let frame = 1; frame <= maxFrames; frame++) {
      stepN(1);
      const cur = settleSnapshot(o);
      let moved = cur.blocking.length > 0;
      for (const name of new Set([...prev.things.keys(), ...cur.things.keys()])) {
        const a = prev.things.has(name) ? prev.things.get(name) : "(absent)", b = cur.things.has(name) ? cur.things.get(name) : "(absent)";
        if (a !== b) { moved = true; changed.set(name, { from: a, to: b, frame }); }
      }
      still = moved ? 0 : still + 1;
      prev = cur;
      if (still >= quietFrames) return { frames: frame, ms: Math.round(frame * dtMs * 100) / 100 };
    }
    const recentAll = [...changed.entries()].filter(([, c]) => c.frame > maxFrames - quietFrames), recent = recentAll.slice(0, 6);
    const lines = recent.map(([name, c]) => { const [from, to] = clipPair(c.from, c.to); return `  - ${name}: ${from} -> ${to} (frame ${c.frame})`; });
    for (const label of [...new Set(prev.blocking)].slice(0, 4)) lines.push(`  - tween on ${label} is still running`);
    for (const label of [...new Set(prev.endless)].slice(0, 4)) lines.push(`  - tween on ${label} repeats forever (repeat: Infinity): it never ends, so what it moves never stops`);
    const more = recentAll.length > recent.length ? `\n  (and ${recentAll.length - recent.length} more: only the first six are listed)` : "";
    throw new Error(`${what}: the game was not still after ${timeoutMs} ms (${maxFrames} frames); it needs ${quietMs} ms in a row with nothing moving. Kept moving:\n` +
      (lines.length ? lines.join("\n") : `  - nothing changed in the last ${quietMs} ms, but timeoutMs leaves too little time after the last change: raise it`) + more +
      `\n  To fix it: raise timeoutMs if the animation is just long, watch fewer keys (keys: [...]), watch only the part of the UI that matters` +
      ` (within: "<widget id>"), or stop what never ends (tween.cancel() on an endless tween, a looping animation the test can pause).`);
  }
  // game.observe({ keys, within }) and the observation expectSeen compares: { scene, widgets, state, errors, complete, missing? }.
  // `parts.widgets` false leaves the UI out (expectSeen asks for it only when it compares a widget).
  function observeNow(keys, within, parts) {
    const obs = { scene: N.scenePath() };
    const missing = [];
    if (parts.widgets) {
      seenLayout();
      const ui = seenUi(within);
      obs.widgets = ui.widgets.map((w) => {
        const o = { id: String(w.id) };
        if (w.text !== undefined) o.text = w.text;
        if (w.value !== undefined) o.value = w.value;
        o.visible = w.visible !== false;
        o.interactable = w.interactable === true;
        return o;
      });
      if (!ui.complete) missing.push(`ui: ${ui.missing === undefined ? "some" : ui.missing} widget(s) could not be listed${ui.hint ? ` (${ui.hint})` : ""}`);
    }
    const st = seenState(keys);
    obs.state = st.values;
    for (const k of st.missing) missing.push(`game.state has no key '${k}'`);
    if (!st.complete) missing.push(`game.state cuts the list of entities (it lists at most 200), so a key under 'entities' is read from a part of them: check the entity with game.find(id) and its components instead, or watch a key that is not under 'entities'`);
    obs.errors = seenErrors();
    obs.complete = missing.length === 0;
    if (missing.length) obs.missing = missing;
    return obs;
  }
  // `.factoria/test-failures/<file stem>-<hash of the file's path>/<test index>-<test name>-<step number>.png`: two files with one name
  // (a/menu.test.js, b/menu.test.js), two tests of a file and two steps of a test never share a picture.
  function seenShotPath(file, idx, testName, label, calls) {
    const norm = String(file).replace(/\\/g, "/");
    let h = 0x811c9dc5;  // FNV-1a over the file's path
    for (let i = 0; i < norm.length; i++) h = Math.imul(h ^ norm.charCodeAt(i), 0x01000193) >>> 0;
    const clean = (x, n) => x.replace(/[^A-Za-z0-9._-]+/g, "_").replace(/^_+|_+$/g, "").slice(0, n);
    const stem = clean((norm.split("/").pop() || "test").replace(/\.js$/, "").replace(/\.test$/, ""), 40) || "test";
    const m = /^\s*(\d+)/.exec(label);
    return `.factoria/test-failures/${stem}-${h.toString(16).padStart(8, "0")}/${idx}-${clean(String(testName), 40) || "test"}-${m ? m[1] : calls}.png`;
  }
  let seenCalls = 0;  // expectSeen calls of the running test: the name of a failure's picture when its step label has no number
  function seenShot(label) {
    const path = seenShotPath(currentFile, testIdx, testCurrentName, label, seenCalls);
    try { gameApiBase.screenshot(path); return `screenshot: ${path}`; } catch (e) {
      return `screenshot: none (${String(e && e.message !== undefined ? e.message : e).split("\n")[0].replace(/^game\.screenshot\('[^']*'\) failed: /, "")})`;
    }
  }
  function expectSeen(expected, step, options) {
    const what = "game.expectSeen";
    if (!isObj(expected) || Array.isArray(expected))
      throw new Error(`${what}(expected, step) expects what the game shows as an object like { widgets: [{ id: "start", text: "Play" }], state: { score: 0 } }, but got ${inspect(expected)}`);
    for (const k of Object.keys(expected)) {
      if (SEEN_TOP_KEYS.includes(k)) continue;
      const sug = closest(k, SEEN_TOP_KEYS);
      throw new Error(`${what}: unknown field '${k}' in expected${sug ? `; did you mean '${sug}'?` : ""} Use ${SEEN_TOP_KEYS.join(", ")} (the fields of game.observe() you want compared).`);
    }
    if (expected.scene !== undefined && typeof expected.scene !== "string") throw new Error(`${what}: expected.scene must be a scene path such as "scenes/main.scene.json", but got ${inspect(expected.scene)}`);
    if (expected.errors !== undefined && !Number.isInteger(expected.errors)) throw new Error(`${what}: expected.errors must be a whole number of errors, but got ${inspect(expected.errors)}`);
    if (expected.state !== undefined && (!isObj(expected.state) || Array.isArray(expected.state))) throw new Error(`${what}: expected.state must be an object of game.state keys and values like { score: 10 }, but got ${inspect(expected.state)}`);
    if (expected.widgets !== undefined) {
      if (!Array.isArray(expected.widgets)) throw new Error(`${what}: expected.widgets must be a list like [{ id: "start", text: "Play", visible: true }], but got ${inspect(expected.widgets)}`);
      expected.widgets.forEach((w, i) => {
        if (!isObj(w) || typeof w.id !== "string" || w.id === "") throw new Error(`${what}: expected.widgets[${i}] needs the widget's id: { id: "start", text: "Play" }, but got ${inspect(w)}`);
        for (const k of Object.keys(w)) {
          if (k === "id" || SEEN_WIDGET_FIELDS.includes(k)) continue;
          const sug = closest(k, SEEN_WIDGET_FIELDS);
          throw new Error(`${what}: expected.widgets[${i}] ('${w.id}') has an unknown field '${k}'${sug ? `; did you mean '${sug}'?` : ""} Use id and ${SEEN_WIDGET_FIELDS.join(", ")}.`);
        }
      });
    }
    const opts = options === undefined ? {} : watchOptions(what, options, ["within"]);
    const n = ++seenCalls;
    const label = step === undefined ? `#${n}` : String(step);
    const keys = expected.state === undefined ? [] : Object.keys(expected.state);
    const obs = observeNow(keys, opts.within, { widgets: expected.widgets !== undefined });  // always fresh: never an earlier observation
    if (!obs.complete) {
      throw new AssertionError(`${what}: step '${label}' could not be checked, the observation is incomplete (an incomplete observation is never a pass):\n` +
        obs.missing.map((m) => `  - ${m}`).join("\n") +
        `\n  ${seenShot(label)}\n  To fix it: ask for keys game.state has (game.state() lists them), or watch a smaller part of the UI (within) so every widget can be listed.`);
    }
    const problems = [];
    if (expected.scene !== undefined && expected.scene !== obs.scene) problems.push(`scene: expected ${brief(expected.scene)}, seen ${brief(obs.scene)}`);
    if (expected.errors !== undefined && expected.errors !== obs.errors) problems.push(`errors: expected ${expected.errors}, seen ${obs.errors}`);
    for (const k of keys) if (!seenEqual(expected.state[k], obs.state[k])) problems.push(`state '${k}': expected ${brief(expected.state[k])}, seen ${brief(obs.state[k])}`);
    if (expected.widgets !== undefined) {
      const byId = new Map(obs.widgets.map((w) => [w.id, w]));
      for (const e of expected.widgets) {
        const seen = byId.get(e.id);
        if (seen === undefined) {
          const sug = closest(e.id, [...byId.keys()]);
          problems.push(`widget '${e.id}': expected on screen, not seen${sug ? ` (did you mean '${sug}'?)` : ""}${opts.within ? ` within '${opts.within}'` : ""}`);
          continue;
        }
        for (const f of SEEN_WIDGET_FIELDS) if (e[f] !== undefined && !seenEqual(e[f], seen[f])) problems.push(`widget '${e.id}' ${f}: expected ${brief(e[f])}, seen ${brief(seen[f])}`);
      }
    }
    if (problems.length === 0) return;
    throw new AssertionError(`${what}: step '${label}' saw something else than expected:\n${problems.map((p) => `  - ${p}`).join("\n")}\n  ${seenShot(label)}`);
  }

  function wsTestCall(op, ...args) {
    const r = N.wsTest(op, ...args);
    if (isObj(r) && !Array.isArray(r) && r.error) throw wsFail(`game.websocket.${op}()`, r.error);
    return r;
  }
  const gameApiBase = {
    get paused() { return game.paused; },
    set paused(v) { game.paused = v; },
    today(options) { return game.today(options); },
    get focused() { return game.focused; },
    // setDate("2026-10-23"): the date game.today() answers until the test ends (every test starts from the date of the run:
    // 2026-01-01, or --date). An impossible date (2026-02-29) or a wrong shape throws and says what is wrong.
    // The string may carry a time ("2026-10-23T23:59:30"; midnight otherwise) and options.utcOffsetMinutes sets the time zone. A move
    // to another local day sends the "dayChanged" event to game.on listeners once.
    // Test hooks of game.secure and the speed check: tamperSecure(s) damages the first masked copy of `s` as a memory editor would,
    // secureBits(s) reads its stored words (they change on every read and write), speedVerdict(suspected, ratio, voter) says what the
    // windowed player's clock comparison would (voter: "steady" or "platform", the clock the wall clock sided with, or "none": neither,
    // which is always the case on the web).
    tamperSecure(s) { const st = secureStates.get(s); if (!st) throw new Error(`game.tamperSecure(s) expects a value made by game.secure(), but got ${inspect(s)}`); st.a0 ^= 0x5a5a5a5a; },
    secureBits(s) { const st = secureStates.get(s); if (!st) throw new Error(`game.secureBits(s) expects a value made by game.secure(), but got ${inspect(s)}`); return [st.a0, st.a1, st.ac]; },
    speedVerdict(suspected, ratio = 2, voter = "") { N.testSpeedVerdict(!!suspected, ratio, String(voter)); },
    setDate(iso, options = {}) {
      if (typeof iso !== "string") throw new Error(`game.setDate(iso) expects a string like "2026-10-23" or "2026-10-23T23:59:30", but got ${inspect(iso)}`);
      const off = isObj(options) ? options.utcOffsetMinutes : undefined;
      if (off !== undefined && !Number.isInteger(off)) throw new Error(`game.setDate(iso, { utcOffsetMinutes }) expects a whole number of minutes east of UTC (60 = UTC+1), but got ${inspect(off)}`);
      const err = N.testSetDate(iso, off);
      if (err) throw new Error(err);
    },
    // advanceClock(seconds): real time passes on the invented device the guarded clock reads: its wall clock (the date game.today()
    // answers) and its monotonic clock move together. After game.setDate(), which moves only the wall clock (a player who sets the clock),
    // the "guarded" source says "wentBack" or "jumped" and keeps counting from the monotonic clock. rebootClock(): the device restarts (a
    // new boot, the monotonic clock from 0), so only "not before the last time seen" can be checked. Every test starts without them:
    // the "guarded" and "validator" sources answer the test's date with status "ok" until one is called; the "validator" source then
    // answers the time the device really has (what advanceClock made it), which game.setDate() does not change. It also ages the
    // Steam ticket that platform.wallet keeps (60 s of reuse).
    advanceClock(seconds) {
      if (typeof seconds !== "number") throw new Error(`game.advanceClock(seconds) expects a number of seconds, like 3600 for an hour, but got ${inspect(seconds)}`);
      const err = N.testAdvanceClock(seconds);
      if (err) throw new Error(err);
      steamClockSkewMs += seconds * 1000;  // the wallet's kept Steam ticket ages with it
    },
    rebootClock() { N.testRebootClock(); },
    // suspend() / resume(): the app goes to the background and comes back, as on a phone: sends the "suspend" / "resume" event to
    // game.on listeners at once and, with pauseOnSuspend (default), freezes the game and the music in between. focus() / blur():
    // the window gains or loses the focus (game.focused). Every test starts focused and running.
    // closeWindow(): the player clicks the window's close button (Cmd+Q, Alt+F4): sends the game.on("quit") event at once.
    // Returns true when the window would close (game.quitRequested is then true), false when a handler cancelled it.
    closeWindow() { return N.testCloseWindow(); },
    suspend() { N.testAppEvent(0); },
    resume() { N.testAppEvent(1); },
    focus() { N.testAppEvent(2); },
    blur() { N.testAppEvent(3); },
    load(path, props) {
      const err = N.testLoad(path, props);
      if (err) throw new Error(`game.load('${path}') failed: ${err}`);
    },
    setStorageText(text) { N.testStorageText(text === null || text === undefined ? null : String(text)); },
    step(frames = 1) { stepN(frames); },
    press(action) { N.inSetAction(action, true); },
    release(action) { N.inSetAction(action, false); },
    // Taps what a player would press for the action: its first key binding (a chord such as "Ctrl+Z" included), else its first
    // gamepad button, held over one step and let go over the next. The UI and every other action bound to the same key or button
    // see it too, so game.tap("ui_submit") presses the focused Button or Toggle and game.tap("interact") does what Space does when
    // Space is also ui_submit. An action with no key or button binding (a stick, the mouse, no binding at all) is held as the
    // action itself, which only that action's readers see.
    tap(action) {
      const list = N.inBindings(action);
      const key = list.find((b) => !/^(Mouse|Touch|Gamepad)/.test(b.split("+").pop()));
      if (key !== undefined) { gameApiBase.tapKey(key); return; }
      const pad = list.find((b) => /^Gamepad(?!.*(Stick|Trigger))/.test(b));
      if (pad !== undefined) {
        const button = pad.slice("Gamepad".length);
        let pressed = false;
        try { N.testPad(0, 0, button, 0); pressed = true; } catch (e) { /* not a button */ }
        if (pressed) { stepN(1); N.testPad(1, 0, button, 0); stepN(1); return; }
      }
      N.inSetAction(action, true); stepN(1); N.inSetAction(action, false); stepN(1);
    },
    // Presses a key and releases it over one frame, like tap does for an action (keyDown / keyUp hold it): game.tapKey("Enter")
    // submits the focused TextField. `key` is a key name such as "Enter", "Escape", "A", or a chord: tapKey("Ctrl+Z") holds Ctrl
    // while Z is tapped and lets go of it after. keyDown/keyUp take "Ctrl", "Shift", "Alt" and "Super" (the left key) too, so a
    // test holds a modifier over several steps: keyDown("Shift"); click(pos); keyUp("Shift").
    tapKey(key) {
      const parts = typeof key === "string" && key.includes("+") && key.trim() !== "+" ? key.split("+").map((p) => p.trim()) : [key];
      const main = parts.pop();
      for (const m of parts) N.inKeyEvent(m, true);
      N.inKeyEvent(main, true); stepN(1); N.inKeyEvent(main, false);
      for (const m of parts.reverse()) N.inKeyEvent(m, false);
      stepN(1);
    },
    // The layout problems of what is on screen now, panels a test opened included, without reloading the scene: the command
    // ui.check_layout with current: true. options (all optional): languages, textScales, uiScales, pseudo, settleFrames, as in the
    // command. It steps a few frames per case and puts the language, text size and interface scale back. Returns
    // { ok, issueCount, issues: [{ kind: "overflow" | "overlap" | "offscreen" | "tooltip", entity, path, key, text, rect, cases }] }:
    // expect(game.checkLayout().issues).toEqual([]) after opening a panel.
    checkLayout(options = {}) {
      if (!isObj(options)) throw new Error(`game.checkLayout(options) expects an object like { textScales: [1, 2] }, but got ${inspect(options)}`);
      return fa.call("ui.check_layout", { ...plain(options), current: true });
    },
    keyDown(key) { N.inKeyEvent(key, true); },
    keyUp(key) { N.inKeyEvent(key, false); },
    // Drags a Slider to `value` as a player would: clamped to [min, max], snapped to step, the slider takes focus and ui.change
    // {id, value} is sent when the number changed (to ui.on listeners at the next step). Writing Slider.value from a script
    // sends nothing; this does. Works on an Interactable of kind "slider" too. Throws when the entity is no slider, or is inactive or not interactable.
    setSlider(id, value) {
      if (typeof value !== "number" || !Number.isFinite(value)) throw new Error(`game.setSlider(id, value) expects a number, but got ${inspect(value)}`);
      fa.call("ui.set_slider", { id: typeof id === "string" ? id : (id && id.id) || String(id), value });
    },
    // Types text as a keyboard would: input.text shows it until the next step. Control characters are skipped, like the
    // real keyboard does; send Enter and Backspace with keyDown/keyUp.
    typeText(text) { for (const ch of String(text)) { const cp = ch.codePointAt(0); if (cp >= 32 && cp !== 127) N.testText(cp); } },
    // gamepad(index = 0): drives pad `index`. press/release/axis/connect/disconnect act now (like keyDown/keyUp); tap steps.
    // press, release and axis connect the pad if needed; disconnect releases what it held.
    gamepad(index = 0) {
      N.inPad(0, index, "");  // validates the index; press/axis/connect (not this call) connect the pad
      return {
        press(button) { N.testPad(0, index, button, 0); },
        release(button) { N.testPad(1, index, button, 0); },
        tap(button) { N.testPad(0, index, button, 0); stepN(1); N.testPad(1, index, button, 0); stepN(1); },
        axis(name, value) { N.testPad(2, index, name, value); },
        // connect(info?): info = { id?, name?, type?, vendor?, product?, canRumble? } says who the pad is (the "gamepadConnected"
        // event and input.gamepad(i).id carry it); one left out keeps what the slot had. Without an id one is made from vendor,
        // product and name. canRumble: true makes input.gamepad(i).canRumble true, for testing a game's rumble (default false).
        connect(info) {
          if (info !== undefined) {
            const keys = ["id", "name", "type", "vendor", "product", "canRumble"];
            if (!isObj(info)) throw new Error(`game.gamepad(${index}).connect(info) expects { id?, name?, type?, vendor?, product?, canRumble? }, but got ${inspect(info)}`);
            for (const k of Object.keys(info)) {
              if (keys.includes(k)) continue;
              const sug = closest(k, keys);
              throw new Error(`game.gamepad(${index}).connect: unknown field '${k}'${sug ? `; did you mean '${sug}'?` : ""} Use ${keys.join(", ")}.`);
            }
            for (const k of ["id", "name", "type"]) if (info[k] !== undefined && typeof info[k] !== "string") throw new Error(`game.gamepad(${index}).connect: ${k} must be a string, but got ${inspect(info[k])}`);
            for (const k of ["vendor", "product"]) if (info[k] !== undefined && !(Number.isInteger(info[k]) && info[k] >= 0 && info[k] <= 65535)) throw new Error(`game.gamepad(${index}).connect: ${k} must be an integer from 0 to 65535 (a USB id), but got ${inspect(info[k])}`);
            if (info.canRumble !== undefined && typeof info.canRumble !== "boolean") throw new Error(`game.gamepad(${index}).connect: canRumble must be true or false, but got ${inspect(info.canRumble)}`);
            if (info.type !== undefined) N.testPad(6, index, info.type, 0);  // validates the family
          }
          N.testPad(3, index, "", 0, info === undefined ? undefined : plain(info));
        },
        disconnect() { N.testPad(4, index, "", 0); },
        // Plugs the pad in as this family, for input.buttonName("jump") and input.gamepad(i).type: "xbox", "playstation",
        // "nintendo", "steamdeck" or "generic". Tests start with "generic" pads.
        setType(type) { N.testPad(5, index, type, 0); },
      };
    },
    // Presses the system Back button (Android). The input.onBack handlers run at the next step(); when none consumes it the
    // game asks to quit (game.quitRequested in game.state()).
    pressBack() { N.testBack(); },
    // True once the game asked to quit during this test (game.quit(), or Back that no input.onBack handler consumed). A test
    // run never stops because of it; the flag is cleared before each test.
    get quitRequested() { return N.testQuit(false); },
    // Pretends the device's languages are these (BCP 47 tags, best first): i18n.systemLanguages answers them, so the game's
    // first-run language choice can be tested. Empty list = no system language. Reset (empty) before every test.
    setSystemLanguages(list) {
      if (!Array.isArray(list) || list.some((t) => typeof t !== "string" || !t))
        throw new Error(`game.setSystemLanguages(list) expects an array of language tags like ["es-ES", "en"], but got ${inspect(list)}`);
      N.testSystemLanguages(list.slice());
    },
    // Resets what tests of one file share: { storage = true, platform = true, audio = true }. storage clears the save data (what
    // storage.get sees) and any game.setStorageText text; platform runs platform.reset (nothing bought, unlocked or scripted,
    // signed in, no leaderboard scores) and puts the test ad and consent answers back; audio stops the music (persist: true
    // included, at once, no fade) and every voice, so the next audio.music of the same track starts it again and shows in
    // game.audioLog(). The play log itself is cleared before each test, not here. Each test file already starts clean.
    resetState(options) {
      const o = options === undefined ? {} : options;
      if (!isObj(o)) throw new Error(`game.resetState(options) expects { storage?: boolean, platform?: boolean, audio?: boolean }, but got ${inspect(options)}`);
      for (const k of Object.keys(o)) {
        if (k === "storage" || k === "platform" || k === "audio") {
          if (typeof o[k] !== "boolean") throw new Error(`game.resetState: ${k} must be true or false, but got ${inspect(o[k])}`);
          continue;
        }
        const sug = closest(k, ["storage", "platform", "audio"]);
        throw new Error(`game.resetState: unknown option '${k}'${sug ? `; did you mean '${sug}'?` : ""} Use storage, platform and audio.`);
      }
      if (o.storage !== false) { N.testStorageText(null); N.storageClear(); }
      if (o.audio !== false) { voiceEnded.clear(); N.audioStopAll(); N.audioStopMusic(0); }
      if (o.platform !== false) {
        try { fa.call("platform.reset"); fa.call("platform.set_ad", { outcome: "watched", gdpr: "granted", tracking: "authorized" }); }
        catch (e) { /* a real backend: nothing to reset */ }
      }
    },
    // Pretends the player's system has these accessibility settings: game.accessibility follows. Keys left out keep their
    // default (textScale 1, the others false). textScale is clamped to 0.5 - 4. Reset to the defaults before every test.
    setAccessibility(settings) {
      if (!isObj(settings)) throw new Error(`game.setAccessibility(settings) expects { textScale?, reduceMotion?, highContrast?, screenReader? }, e.g. game.setAccessibility({ textScale: 1.5 }), but got ${inspect(settings)}`);
      const keys = ["textScale", "reduceMotion", "highContrast", "screenReader"];
      for (const k of Object.keys(settings)) {
        if (keys.includes(k)) continue;
        const sug = closest(k, keys);
        throw new Error(`game.setAccessibility: unknown setting '${k}'${sug ? `; did you mean '${sug}'?` : ""} Use ${keys.join(", ")}.`);
      }
      const scale = settings.textScale ?? 1;
      if (typeof scale !== "number" || !Number.isFinite(scale) || scale <= 0) throw new Error(`game.setAccessibility: textScale must be a number above 0 (1 = 100 %), but got ${inspect(scale)}`);
      for (const k of keys.slice(1)) if (settings[k] !== undefined && typeof settings[k] !== "boolean") throw new Error(`game.setAccessibility: ${k} must be true or false, but got ${inspect(settings[k])}`);
      N.testAccessibility(scale, !!settings.reduceMotion, !!settings.highContrast, !!settings.screenReader);
    },
    // Pretends to be a phone with a notch, rounded corners or system bars: screen.safeArea, screen.insets and the items with
    // safeArea follow. Takes insets in design pixels ({ left, top, right, bottom }, 0 for those left out) or a profile name:
    // "none", "phone-portrait", "phone-landscape". Reset to none before every test.
    setSafeArea(insets) {
      if (typeof insets === "string") {
        const err = N.testSafeProfile(insets);
        if (err) throw new Error(`game.setSafeArea('${insets}'): ${err}`);
        return;
      }
      if (!isObj(insets)) throw new Error(`game.setSafeArea(insets) expects { left, top, right, bottom } in design pixels or a profile name like "phone-portrait", but got ${inspect(insets)}`);
      const side = (k) => {
        const v = insets[k] ?? 0;
        if (typeof v !== "number" || !(v >= 0)) throw new Error(`game.setSafeArea: '${k}' must be a number of design pixels, 0 or more, but got ${inspect(v)}`);
        return v;
      };
      N.testSafeInsets(side("left"), side("top"), side("right"), side("bottom"));
    },
    // The requests input.rumble() and input.stopRumble() made since the test started (cleared before each test), oldest first:
    // { pad, low, high, seconds } with the strengths clamped to 0..1 and seconds 0 for a stop.
    rumbles() { return N.testRumbles(); },
    haptics() { return N.testHaptics(); },
    // What the motors of pad `pad` do now: { low, high, seconds } with seconds the time left, all 0 when the pad is not
    // connected or its rumble ended, was stopped, or was cut by pause, a scene change or focus loss.
    rumbleState(pad = 0) { return N.testRumbleState(pad); },
    // The pulses input.vibrate() asked for since the test started (cleared before each test), in seconds, oldest first.
    vibrations() { return N.testVibrations(); },
    // What playable.end() and playable.install() asked for since the test started (cleared before each test), oldest first:
    // { kind: "end", result: "won" | "lost" } or { kind: "install" }.
    playableEvents() { return N.testPlayableEvents(); },
    mouseMove(p) { const a = posArg(p, "game.mouseMove"); N.inMouseMove(a[0], a[1]); },
    // Holds a mouse button ("left", "right" or "middle") until mouseUp: input.mouse.down(button) follows.
    mouseDown(button = "left") { N.inMouseEvent(button, true); },
    mouseUp(button = "left") { N.inMouseEvent(button, false); },
    // Turns the wheel by dy for the next frame (input.mouse.wheel; positive = away from the player), like a real notch.
    wheel(dy) {
      if (typeof dy !== "number" || !Number.isFinite(dy)) throw new Error(`game.wheel(dy) expects a number of wheel notches, e.g. game.wheel(1), but got ${inspect(dy)}`);
      N.inWheel(dy);
    },
    click(p, button = "left") {
      const a = posArg(p, "game.click");
      N.inMouseMove(a[0], a[1]); N.inMouseEvent(button, true); stepN(1); N.inMouseEvent(button, false); stepN(1);
    },
    // Drags with the left mouse button from a position or widget (its centre) to another: presses, moves in four steps of one frame
    // (past the slop of a draggable widget, so dragStart and dragOver fire), then releases and steps once more. The target may be any
    // widget, such as a Panel, or a position over the world.
    drag(from, to) {
      const a = posArg(from, "game.drag"), b = posArg(to, "game.drag", false);
      N.inMouseMove(a[0], a[1]); N.inMouseEvent("left", true); stepN(1);
      for (let i = 1; i <= 4; i++) { N.inMouseMove(a[0] + (b[0] - a[0]) * i / 4, a[1] + (b[1] - a[1]) * i / 4); stepN(1); }
      N.inMouseEvent("left", false); stepN(1);
    },
    // Files the engine has read from disk since the run started (a file warmed by preload and read later does not count
    // again). Compare two values: expect(game.fileReads()).toBe(before) proves that a load read nothing.
    fileReads() { return N.testDiskReads(); },
    // Says that this test expects the game to log an error that matches (a RegExp, or a string that is part of the text): it does not
    // fail the test, and the test fails when no error matches. Any other error the game logs during a test fails it.
    expectErrors(...patterns) {
      if (testCurrentName === "") throw new Error("game.expectErrors() can only be called inside a test (or use test(name, fn, { expectErrors: [...] }))");
      if (patterns.length === 0) throw new Error("game.expectErrors(/pattern/) needs at least one RegExp or string");
      testExpected.push(...errorPatterns(patterns, "game.expectErrors()"));
    },
    loadJson(scene, props) {
      const err = N.testLoadJson(plain(scene), props === undefined ? undefined : plain(props));
      if (err) throw new Error(`game.loadJson failed: ${err}`);
    },
    touchStart(p, id = 1) { const a = posArg(p, "game.touchStart"); N.testTouch(0, id, a[0], a[1]); },
    touchMove(p, id = 1) { const a = posArg(p, "game.touchMove"); N.testTouch(1, id, a[0], a[1]); },
    touchEnd(id = 1) { N.testTouch(2, id, 0, 0); },
    touch(p, frames = 1) {
      const a = posArg(p, "game.touch");
      N.testTouch(0, 1, a[0], a[1]); stepN(frames); N.testTouch(2, 1, 0, 0); stepN(1);
    },
    find(idOrName) { return world.find(idOrName); },
    findAll(name) { return world.findAll(name); },
    findByTag(tag) { return world.findByTag(tag); },
    get world() { return world; },
    get time() { return time; },
    // Pretends to be another device: game.device follows (and window.supports for the window features). Takes any of
    // { formFactor, gpuBackend, memoryGB, tier, steamDeck, handheld }; one left out keeps the headless value (handheld follows a
    // phone, tablet or Steam Deck). Reset before every test.
    setDevice(overrides) {
      const keys = ["formFactor", "gpuBackend", "memoryGB", "tier", "steamDeck", "handheld"];
      if (!isObj(overrides)) throw new Error(`game.setDevice(overrides) expects { formFactor?, gpuBackend?, memoryGB?, tier?, steamDeck?, handheld? }, e.g. game.setDevice({ formFactor: "phone", tier: "low" }), but got ${inspect(overrides)}`);
      for (const k of Object.keys(overrides)) {
        if (keys.includes(k)) continue;
        const sug = closest(k, keys);
        throw new Error(`game.setDevice: unknown field '${k}'${sug ? `; did you mean '${sug}'?` : ""} Use ${keys.join(", ")}.`);
      }
      const forms = ["desktop", "phone", "tablet"], tiers = ["low", "medium", "high"];
      if (overrides.formFactor !== undefined && !forms.includes(overrides.formFactor)) throw new Error(`game.setDevice: formFactor must be one of ${forms.map((n) => `"${n}"`).join(", ")}, but got ${inspect(overrides.formFactor)}`);
      if (overrides.tier !== undefined && !tiers.includes(overrides.tier)) throw new Error(`game.setDevice: tier must be one of ${tiers.map((n) => `"${n}"`).join(", ")}, but got ${inspect(overrides.tier)}`);
      if (overrides.gpuBackend !== undefined && typeof overrides.gpuBackend !== "string") throw new Error(`game.setDevice: gpuBackend must be a string such as "metal", but got ${inspect(overrides.gpuBackend)}`);
      if (overrides.memoryGB !== undefined && (typeof overrides.memoryGB !== "number" || !(overrides.memoryGB >= 0))) throw new Error(`game.setDevice: memoryGB must be a number of gigabytes, but got ${inspect(overrides.memoryGB)}`);
      for (const k of ["steamDeck", "handheld"]) if (overrides[k] !== undefined && typeof overrides[k] !== "boolean") throw new Error(`game.setDevice: ${k} must be true or false, but got ${inspect(overrides[k])}`);
      const o = plain(overrides);
      // A Steam Deck is a handheld, and a phone or tablet is too, unless the test says otherwise.
      if (o.handheld === undefined && (o.steamDeck === true || (o.formFactor !== undefined && o.formFactor !== "desktop"))) o.handheld = true;
      N.testDevice(o);
    },
    // What the renderer drew in the picture now (draws a frame first when none was drawn yet, which a headless test may not
    // have done): an object of counters (drawCalls, sprites, meshes, triangles, lights, lights2d, sceneCopies, textureMB, width,
    // height, renderScale and more; docs/COMPONENTS.md lists every field under game.render_stats). lights are the 3D lights, lights2d
    // the Light2D ones (lights2dShadowed: those with a shadow); sceneCopies counts the copies of the picture drawn so far that
    // Water2D, DistortionZone2D and fa_scene_color() sprite materials made (at most 8 per camera, summed over the cameras). terrainTiles and
    // terrainTriangles count the Terrain tiles drawn in the main pass and their triangles (also in triangles; not in meshes).
    // lodCrossFades counts the meshes drawn in the main view as one level of a dithered LOD cross-fade, summed over the cameras
    // (a fading entity counts two; probe and GI captures do not count). hlodProxies counts the HLOD proxy meshes drawn (LodGroup.hlodProxy past
    // hlodThreshold, instead of the group's children; and the proxy of a streamed cell that is not loaded, StreamedWorld.hlodDistance). occluders, occlusionTests and meshesOccluded count the CPU occlusion culling;
    // portalsVisited and meshesCulledByArea the area and portal culling (0 with no enabled OcclusionArea). The other
    // impostors counts the cards of MeshRenderer.impostor drawn; foliageInstances the Foliage instances drawn in the main pass and
    // foliageInstancesCulled the ones left out of the picture (0 with no Foliage). crowdFull, crowdBaked and crowdImpostors count the
    // Crowd agents handed to the frame in each tier (Full and Baked also in meshes, the cards also in impostors), crowdDropped the agents
    // left out (past QualityLimits.maxCrowdAgents or of a Crowd that cannot be drawn) and crowdDrawCalls the crowd draw calls.
    // geometryCaches counts the entities that play a GeometryCache, geometryCacheVertices the vertices of the frames they hold
    // and geometryCacheBytes their GPU buffers plus the decoded frames waiting in memory. translucentShadowCasters counts the
    // instances and particles drawn into the maps of the coloured shadows made without ray tracing, translucentShadowBytes
    // their memory. Throws without graphics. The same numbers as the game.render_stats command and the perf.measure render fields.
    renderStats() {
      const s = N.renderStatsNow();
      if (s === null) throw new Error("game.renderStats(): this run has no renderer, so nothing is drawn. Run the tests with graphics (headless needs Mesa/EGL on Linux)");
      return s;
    },
    screenshot(path, options) {
      const err = N.testScreenshot(path, options && options.scale !== undefined ? options.scale : N.renderScaleGet(),
        options && options.simulate !== undefined ? String(options.simulate) : "");
      if (err) throw new Error(`game.screenshot('${path}') failed: ${err}`);
    },
    state() { return N.testState(); },
    // settle({ timeoutMs, quietMs = 200, keys, within }): steps until nothing moved for quietMs of engine time; returns { frames, ms }.
    // observe({ keys, within }): what the game shows now, { scene, widgets, state, errors, complete, missing? }.
    // expectSeen(expected, step, { within }): fails with the expected and seen values and a screenshot when the game shows something else.
    settle(options) { return settle(options); },
    observe(options) {
      const w = watchOptions("game.observe", options, ["keys", "within"]);
      return observeNow(w.keys || [], w.within, { widgets: true });
    },
    expectSeen(expected, step, options) { expectSeen(expected, step, options); },
    // Sounds played since the test started (cleared before each test): [{ seq, frame, time, path, volume, pitch, pan,
    // bus, loop, music, source, ok }], oldest first. Assert with expect(game.audioLog()).toContainPlayed(path).
    audioLog() { return N.audioLog(false); },
    clearAudioLog() { N.audioLog(true); },
    // What ui.speak was asked to say since the test started (cleared before each test): [{ text, language, interrupt }], oldest
    // first. Headless runs speak nothing, they only record. Assert with expect(game.spoken().map((l) => l.text)).toEqual([...]).
    spoken() { return N.spokenLog(false); },
    clearSpoken() { N.spokenLog(true); },
    // The captions on the list now (cleared before each test), oldest first: [{ text, speaker, key, source }]. `text` is in the
    // current language; `key` is "" for plain text; `source` is "audio:<clip path>" or "ui". The Captions component draws the
    // newest Captions.maxLines of them. Assert with expect(game.captions().map((c) => c.text)).toEqual([...]).
    captions() { return N.captionList(); },
    // The fake store, for tests (docs/platform/PLATFORM_API.md, "The fake store, and testing with it"): script its answers, send it events, look at what it holds.
    // They run the platform.* commands, so MCP clients and tests share one implementation.
    platform: {
      // respond(method, answer, times = 1): the next answer(s) to `method`: { error: "network", message?, hint? } rejects,
      // { result } resolves with exactly that, any other object is merged into the default result ({ status: "cancelled" }).
      respond(method, answer, times = 1) { fa.call("platform.respond", { method, answer: plain(answer), times }); },
      // emit(event, data): sends "purchase", "overlay" or "player" to platform.on listeners at the next game.step().
      emit(event, data = {}) { fa.call("platform.emit", { event, data: plain(data) }); },
      // revoke(productId): takes a purchase back like a refund: restore() no longer lists it and platform.on("purchase")
      // listeners get { status: "revoked", productId, transactionId, receipt } at the next game.step().
      revoke(productId) { fa.call("platform.revoke", { productId }); },
      // ad(outcome, options): how the fake's test ad ends from now on: "watched" (default), "closedEarly", "noFill" or
      // "consentRefused"; options { gdpr, tracking } are what platform.ads.consent() answers. reset() restores the defaults.
      ad(outcome, options = {}) { fa.call("platform.set_ad", { outcome, ...plain(options) }); },
      // remotePlayConnect(info?): a guest joins Remote Play Together: info { guestName?, guestId?, deviceName?, formFactor?, resolution? }
      // (what is left out is made up); remotePlay.sessions() lists the guest and platform.on("remotePlay") listeners get
      // { status: "connected", session } at the next game.step(). Returns the session, with its id.
      remotePlayConnect(info = {}) { return fa.call("platform.remote_play_connect", plain(info)); },
      // remotePlayDisconnect(id): the guest with that session id leaves; listeners get { status: "disconnected", session }.
      remotePlayDisconnect(id) { return fa.call("platform.remote_play_disconnect", { id }); },
      reset() { fa.call("platform.reset"); },
      // set({ signedIn, delayFrames, backend, cloudClock }): signedIn false rejects everything with notSignedIn; delayFrames holds each
      // answer; backend "none" behaves as a game without a store (platform.has false, calls reject unavailable) until reset().
      // An unknown option throws with a "did you mean".
      set(options) { fa.call("platform.set_fake", plain(options)); },
      state() { return fa.call("platform.state"); },
      // Every request the game made: [{ seq, frame, method, args, ok, result | error }], oldest first.
      calls() { const s = fa.call("platform.state"); return s.fake ? s.fake.calls : []; },
    },
    // The server side of the WebSocket connections of this test run (docs/NETWORKING.md, "Testing"): nothing touches the network,
    // the memory client makes a scripted server of every websocket.connect. i is the number of the connection in the order the
    // game made them (reconnects count); the events of an action reach the game at the next game.step().
    websocket: {
      // Every connection so far: [{ index, url, protocols, headers, open, closed, closedByGame, closeCode, closeReason, received }],
      // received = what the game sent (a string, or an ArrayBuffer for a binary message), oldest first.
      connections() { return wsTestCall("list"); },
      // accept(i, protocol = ""): completes the handshake (the game's "open" event). Needed only after autoAccept(false).
      accept(i, protocol = "") { wsTestCall("accept", i, protocol); },
      // refuse(i, message?, httpStatus = 0): the handshake fails: the game gets "error" and "close" 1006.
      refuse(i, message, httpStatus = 0) { wsTestCall("refuse", i, message, httpStatus); },
      // send(i, data): the server sends a message: a string, an ArrayBuffer or a typed array.
      send(i, data) {
        const binary = typeof data !== "string";
        if (binary && !(data instanceof ArrayBuffer) && !ArrayBuffer.isView(data))
          throw new Error(`game.websocket.send(i, data): data must be a string, an ArrayBuffer or a typed array, but got ${platformArg(data)}`);
        if (data instanceof DataView) data = wsViewBytes(data);
        wsTestCall("send", i, binary, data, binary ? data.byteLength : 0);
      },
      // close(i, code = 1000, reason = ""): the server closes cleanly: the game gets "close" with that code.
      close(i, code = 1000, reason = "") { wsTestCall("close", i, code, reason); },
      // drop(i, message?): the connection breaks with no close frame: "error" then "close" 1006.
      drop(i, message) { wsTestCall("drop", i, message); },
      // autoAccept(on): false = a connection waits for accept(i) or refuse(i). refuseNext(count = 1, message?): the next `count`
      // attempts fail like an unreachable server (what a reconnect test needs). autoCloseReply(i, on): false = the server
      // does not answer the game's close() until close(i) is called.
      autoAccept(on = true) { wsTestCall("autoAccept", on); },
      refuseNext(count = 1, message) { wsTestCall("refuseNext", count, message); },
      autoCloseReply(i, on = true) { wsTestCall("autoCloseReply", i, on); },
      // reset(): closes the game's connections without events, forgets every connection of the server and puts the defaults back
      // (autoAccept on, no refuseNext). A new test file starts with it done; call it at the start of a test that counts connections.
      reset() { wsReset(true); },
    },
    // What analytics (docs/ANALYTICS.md) did in this test run, without a network: the batches go through http.fetch, so script the
    // server with game.platform.respond("http.fetch", ...) (an unscripted request fails like an offline player and is retried).
    analytics: {
      // The events the server accepted (a 2xx answer), oldest first: [{ name, props, t }] (t = engine seconds since the run started).
      sent() { return an.sent.map((e) => ({ name: e.name, props: Object.assign({}, e.props), t: e.t })); },
      // Every request made: [{ endpoint, reason: "batch" | "timer" | "suspend" | "quit" | "flush", ok, status?, error?, events }].
      requests() { return an.requests.map((r) => Object.assign({}, r, { events: r.events.map((e) => Object.assign({}, e)) })); },
      // The events waiting for the next batch: [{ name, props, t }].
      queued() { return an.queue.map((e) => ({ name: e.name, props: Object.assign({}, e.props), t: e.t })); },
      // restart(): the next run of the game: the queue and the logs are forgotten, the player's consent stays (it is in storage).
      restart() { analyticsReset(); },
    },
    // The remote config of this test run (docs/ANALYTICS.md): script the server with game.platform.respond("http.fetch", { json: {...} }).
    remoteConfig: {
      // restart(): the next run of the game: what remoteConfig holds in memory is forgotten and it fetches again at its next use,
      // starting from the cache that earlier runs left in storage (an unscripted fetch fails: that is an offline player).
      restart() { rcReset(); },
    },
  };
  // An unknown member (game.pasued) throws with a "did you mean" instead of being undefined.
  const gameApi = new Proxy(gameApiBase, {
    get(t, k, recv) {
      if (typeof k !== "string" || k in t || k === "then" || k === "toJSON") return Reflect.get(t, k, recv);
      const sug = closest(k, Object.keys(t));
      throw new Error(`the test game object has no member '${k}'${sug ? `; did you mean '${sug}'?` : ""} Members: ${Object.keys(t).join(", ")}`);
    },
  });
  const testApi = { test, describe, expect, robust, game: gameApi, beforeEach, afterEach };

  let testExpected = [];  // the {pattern, hit} list of the running test (its option plus game.expectErrors calls)
  function testBegin(file) { currentFile = file; tests = []; suiteStack = []; testCurrentName = ""; testSeq0 = N.logSeq(); }
  function testCurrent() { return testCurrentName; }
  // The text that fails a test for the errors logged since `seq0`, or "". `expected` is the test's list of {pattern, hit}. An expected
  // pattern that matched nothing fails only a test that passed otherwise (one that threw may not have got as far as the error).
  function errorsOfTest(seq0, expected, testPassed) {
    const consoleLeft = new Map(consoleErrorTexts);
    const unexpected = [];
    for (const r of N.logErrors(seq0)) {
      const left = r.category === "script" ? consoleLeft.get(r.message) : 0;
      if (left > 0) { consoleLeft.set(r.message, left - 1); continue; }
      let matched = false;
      for (const e of expected) if (errorMatches(e, r.message)) { e.hit = true; matched = true; }
      if (!matched) unexpected.push(r);
    }
    const missing = testPassed ? expected.filter((e) => !e.hit) : [];
    const clip = (s) => (s.length > 1500 ? s.slice(0, 1500) + "..." : s);
    let out = "";
    if (unexpected.length > 0) {
      const first = unexpected[0];
      out = `the game logged an error while this test ran (${first.category}), so the test fails whatever it asserted:\n${clip(first.message)}`;
      if (unexpected.length > 1) out += `\n(and ${unexpected.length - 1} more error${unexpected.length > 2 ? "s" : ""})`;
      out += "\nFix the script or the file it names. If the test is about that error, say so with game.expectErrors(/part of the text/) or test(name, fn, { expectErrors: [/part of the text/] }). console.error is not an error.";
    }
    if (missing.length > 0) {
      out += (out ? "\n" : "") + `the test expected ${missing.length === 1 ? "an error" : "errors"} that the game never logged: ` +
        missing.map((e) => (e.pattern instanceof RegExp ? String(e.pattern) : JSON.stringify(e.pattern))).join(", ") +
        ". Remove the expectation or fix the test (the error is only logged when the code that causes it runs)";
    }
    return out;
  }
  function testRunBody(filter) {
    const f = (filter || "").toLowerCase();
    const results = [];
    for (const t of tests) {
      if (f && !t.name.toLowerCase().includes(f)) continue;
      if (t.skip) { results.push({ name: t.name, skipped: true, passed: true, ms: 0 }); continue; }
      // What the test asks for beyond {read, state}. A project nobody trusted does not run it (the test is reported skipped, not
      // failed); a trusted one runs it and the report lists what it was granted.
      const wide = N.testWideCapabilities(t.capabilities);
      if (wide.length && !N.projectTrusted()) {
        results.push({ name: t.name, trustSkipped: true, passed: false, wide, ms: 0,
          message: `skipped: the test asks for the capabilities [${wide.join(", ")}] (more than {read, state}) and this project is not trusted, so it did not run. ${N.trustHow()}` });
        continue;
      }
      testCurrentName = t.name;
      N.forgetLoggedErrors();  // a script error is logged once per place and text: this test must see again the ones it causes
      const seq0 = N.logSeq();  // before the resets below: an error they log counts for this test
      testSeq0 = seq0; seenCalls = 0; testIdx = tests.indexOf(t);
      N.resetInput();
      N.audioLog(true);
      N.audioFxReset();
      N.spokenLog(true);
      N.captionClear();
      N.testAccessibility();
      N.testQuit(true);
      N.clipboardReset();
      N.testSystemLanguages();
      N.testDevice();
      if (N.renderScaleGet() !== 1) N.renderScaleSet(1);
      N.setTimeScale(1); pausedScale = null; tweens.reset();
      N.feelCancel(null); N.feelSet("reduceMotion", null); N.feelSet("reducedEffects", null);  // no effect, hit-stop or accessibility choice carries over
      N.testAppReset();
      steamClockSkewMs = 0; steamProofKept = null; steamProofAsking = null;  // no ticket kept with a skewed time leaks into the next test
      // The fake's test ad ends "watched" and the consent sheets say granted again (the rest of the fake lasts the file).
      try { fa.call("platform.set_ad", { outcome: "watched", gdpr: "granted", tracking: "authorized" }); } catch (e) { /* a real backend: nothing to reset */ }
      const start = N.nowMs();
      consoleErrorTexts.clear();
      consoleErrorsOn = true;
      testExpected = t.expected.map((e) => ({ pattern: e.pattern, hit: false }));
      N.testCapabilities(t.capabilities);  // what fa.call in this test may do: read and state, plus what the test asked for
      const cuts0 = N.watchdogCuts();
      let passed = true, message = "", loggedError = false;
      N.guardBegin(`test '${t.name}'`, 60.0);
      try {
        for (const h of t.before) h();
        let r = t.fn();
        if (r && typeof r.then === "function") {
          let state = 0, err;
          r.then(() => { state = 1; }, (e) => { state = 2; err = e; });
          N.pumpJobs();
          if (state === 2) throw err;
          if (state === 0) throw new Error("the test returned a promise that never resolved. game.step() is synchronous: do not await timers or frames");
        }
        for (const h of t.after) h();
        // A promise the test left rejected (an async game function, an async world.on listener) is logged when the jobs run: do it
        // here, inside this test, so its error fails this test and not the next one (or none, at the end of the file).
        N.pumpJobs();
      } catch (e) {
        passed = false;
        const loc = locate(e);
        let caret = "";
        if (!(e instanceof AssertionError) && loc && /not a function/.test(String(e && e.message))) {
          const m = loc.match(/^(.*):(\d+):(\d+)$/);
          if (m) caret = N.sourceCaret(m[1], Number(m[2]), Number(m[3]));
        }
        if (e instanceof AssertionError) message = e.message + (loc ? `\n  at ${loc}` : "");
        else message = `${e && e.name ? e.name : "Error"}: ${e && e.message !== undefined ? e.message : String(e)}` + (loc ? `\n  at ${loc}` : "") + caret +
          "\n  (an exception was thrown inside the test; check the game scripts too: `factoria` logs script errors)";
      }
      N.guardEnd();
      if (netTestOpen) { netTestOpen = false; N.netRequest("test", { op: "close" }, null); }
      if (N.watchdogCuts() !== cuts0) {
        // A callback inside this test was cut by the watchdog: whatever the test saw depends on the machine's speed.
        const cutText = N.watchdogCuts(cuts0);
        passed = false;
        message = (message ? message + "\n" : "") + `${cutText}. The test ran while a script callback was cut short, so its result cannot be trusted: fix the loop (a script that spins)`;
      } else {
        // A game script threw (a callback, an event, a module's top level) or the engine logged an ERROR while the test ran: whatever
        // the test asserted, the game failed. console.error is the game's own message, not an error. An error the test expects
        // (game.expectErrors, the expectErrors option) is not one; an expected error that never came is.
        const problem = errorsOfTest(seq0, testExpected, passed);
        if (problem) {
          loggedError = true;
          message = problem + (message ? "\n(the test also failed:)\n" + message : "");
          passed = false;
        }
      }
      testExpected = [];
      consoleErrorsOn = false;
      consoleErrorTexts.clear();
      results.push({ name: t.name, passed, message, loggedError, ms: N.nowMs() - start, seq0, seq1: N.logSeq(), granted: wide });
    }
    N.resetInput();
    N.setTimeScale(1); pausedScale = null; tweens.reset();
    N.feelCancel(null); N.feelSet("reduceMotion", null); N.feelSet("reducedEffects", null);
    N.testCapabilities([]);
    testCurrentName = "";
    return results;
  }
  function testRun(filter) {
    try { return testRunBody(filter); } finally { consoleErrorsOn = false; consoleErrorTexts.clear(); testExpected = []; }  // also when the watchdog ended the run
  }

  // ---- the bot (game.autoplay): state kept between steps, and the call the play.auto driver makes every step
  let autoplayFn = null;
  let autoplayRng = null;
  let autoplayRngSeed = null;
  const AUTOPLAY_ANSWER_KEYS = ["actions", "end", "score", "note"];
  function autoplayStep(state) {
    if (autoplayFn === null) return null;
    if (autoplayRng === null || autoplayRngSeed !== state.seed) { autoplayRng = createRng(state.seed); autoplayRngSeed = state.seed; }
    const bot = Object.freeze({ ...state, actions: Object.freeze(state.actions.slice()), uiActions: Object.freeze(state.uiActions.slice()),
      held: Object.freeze(state.held.slice()), rng: autoplayRng });
    const out = autoplayFn(bot);
    const known = state.actions.concat(state.uiActions);
    const names = (list, where) => {
      if (!Array.isArray(list) || list.some((n) => typeof n !== "string")) {
        throw new Error(`${where} must be an array of action names, e.g. ["move_right", "jump"], but got ${inspect(list)}`);
      }
      const seen = [];
      for (const n of list) {
        if (!known.includes(n)) {
          const sug = closest(n, known);
          throw new Error(`"${n}" is not an input action${sug ? ` (did you mean "${sug}"?)` : ""}. The actions of this game: ${known.map((k) => `"${k}"`).join(", ") || "none declared"}; declare more in factoria.json "input": { "actions": {...} }`);
        }
        if (!seen.includes(n)) seen.push(n);
      }
      return seen;
    };
    if (out === undefined || out === null) return { actions: [], end: "", score: null, note: "" };
    if (typeof out === "object" && typeof out.then === "function") {
      throw new Error("the function must answer at once (an array of action names or an object), not a promise: it is called once per step");
    }
    if (Array.isArray(out)) return { actions: names(out, "the answer"), end: "", score: null, note: "" };
    if (typeof out !== "object") {
      throw new Error(`the function must return an array of action names or an object like { actions: ["jump"], end: "won", score: 10 }, but returned ${inspect(out)}`);
    }
    for (const key of Object.keys(out)) {
      if (!AUTOPLAY_ANSWER_KEYS.includes(key)) {
        const sug = closest(key, AUTOPLAY_ANSWER_KEYS);
        throw new Error(`unknown field "${key}" in the answer${sug ? ` (did you mean "${sug}"?)` : ""}; use ${AUTOPLAY_ANSWER_KEYS.join(", ")}`);
      }
    }
    if (out.end !== undefined && out.end !== "won" && out.end !== "lost") {
      throw new Error(`end must be "won" or "lost", but got ${inspect(out.end)}`);
    }
    if (out.score !== undefined && (typeof out.score !== "number" || !Number.isFinite(out.score))) {
      throw new Error(`score must be a finite number, but got ${inspect(out.score)}`);
    }
    return { actions: out.actions === undefined ? [] : names(out.actions, "actions"), end: out.end || "",
      score: out.score === undefined ? null : out.score, note: out.note === undefined ? "" : String(out.note) };
  }
  const autoplayHas = () => autoplayFn !== null;

  function resetScene() {
    generateReset();
    wsReset(false);  // the connections end with the scene: no event is delivered
    voiceEnded.clear(); timers.reset(); tweens.reset(); listeners.clear(); ownedListeners.clear(); targetedListeners.clear(); sceneNumber++; entityCache.clear(); backHandlers.length = 0; N.inCursor(4, false); pausedScale = null; // a scene load ends the pause bookkeeping: time.scale = v applies at once again
    timers.now = 0;
    tooltipFns.clear(); worldTooltipFn = null; dropFns.clear(); worldDropFn = null;
  }

  // Deprecated script API (docs/design/ARCHITECTURE_CORE.md, "Deprecations"): `targets` is [{ key, test, path }] from the engine (the "script" part of the
  // deprecated section of api_since.json, mapped to where each export or member lives); empty in nearly every run, so nothing is wrapped.
  // A function or class is wrapped in a Proxy that asks the engine for the warning on its first call (the engine logs it once per key
  // per process); a plain value gets an accessor that warns on its first read or write and then puts the data property back with the
  // value it holds and the attributes it had (a constant stays non-writable: its accessor has no setter). Nothing here runs in a hot
  // loop: a call to a deprecated function costs one flag test after the first.
  function applyDeprecations(targets) {
    for (const t of targets) {
      let owner = t.test ? testApi : factoria;
      const last = t.path[t.path.length - 1];
      try {
        for (let i = 0; i < t.path.length - 1 && owner !== undefined && owner !== null; i++) owner = owner[t.path[i]];
        if (owner === undefined || owner === null) continue;
        let holder = owner, desc;
        while (holder && !(desc = Object.getOwnPropertyDescriptor(holder, last))) holder = Object.getPrototypeOf(holder);
        if (!desc) continue;
        let warned = false;
        const warn = () => { if (!warned) { warned = true; N.deprecated(t.key); } };
        if (typeof desc.value === "function") {
          const orig = desc.value;
          Object.defineProperty(owner, last, { ...desc, value: new Proxy(orig, {
            apply(fn, self, args) { warn(); return Reflect.apply(fn, self, args); },
            construct(fn, args, nt) { warn(); return Reflect.construct(fn, args, nt); },
          }) });
        } else if ("value" in desc) {
          let v = desc.value;
          // After the first warning the property is a data property again (the same attributes, the current value), so a
          // deprecated value costs nothing afterwards and a constant never becomes writable.
          // A script may freeze the owner after this ran: putting the data property back then throws, and the accessor stays
          // (it still returns the value), so a read never throws because of it.
          const restore = () => {
            try {
              Object.defineProperty(owner, last,
                { value: v, writable: desc.writable, enumerable: desc.enumerable, configurable: desc.configurable });
            } catch (e) { /* frozen or sealed since: the accessor stays and warned once */ }
          };
          const accessor = { configurable: true, enumerable: desc.enumerable, get() { warn(); restore(); return v; } };
          if (desc.writable) accessor.set = (x) => { warn(); v = x; restore(); };
          Object.defineProperty(owner, last, accessor);
        }
      } catch (e) { /* frozen or exotic object: the typings and the reference still say it is deprecated */ }
    }
  }

  return {
    applyDeprecations,
    tooltipFor, worldTooltip, dropAccepts, worldDropAccepts,
    factoria, test: testApi, anchorsStore,
    isBehaviourClass, instantiate, assignField, netDeliver, netSpec, netCommandCall, checkProps, checkHooks, resetSession, makeInfo, serialize, platformDeliver, websocketDeliver, preloadDeliver, generateTick, storageDeliver, back: deliverBack,
    tick: (dt) => { timers.tick(dt); tickTweens(dt); tickVoices(); },
    // runtime.scriptClock "fixed": the same, split between the fixed step and the frame.
    clockTick: (dt) => { timers.tick(dt); tickTweens(dt); },
    voiceTick: tickVoices,
    serviceTick, serviceSuspend, serviceQuit, servicePending,
    resetScene, autoplayStep, autoplayHas,
    dropOwner, running,
    ending: (behaviour) => { endingBehaviours.add(behaviour); },
    entityDestroyed: (h) => { dropOwner(h); dropTarget(h); entityCache.delete(h); tooltipFns.delete(h); dropFns.delete(h); },
    entity: (h) => entityOf(h),
    emit: emitToListeners,
    testBegin, testRun, testCurrent,
  };
})
