// The web player's side of a browser headset (WebXR): player/CMakeLists.txt puts this file into the module's script, and
// engine/platform/src/xr/webxr_host_web.cpp makes the one object. It only asks the browser and copies what it says: the
// status as JSON and, in each frame of the headset, a flat array of numbers (engine/platform/include/fa/platform/webxr.h
// names the places), which C++ checks and understands. platforms/web/webxr.test.mjs runs it with a browser of its own.
//
// Closure Compiler: every name shared with C++ is quoted, and the browser's own names are in closure_externs.js.

var FA_XR_JOINTS = (() => {
    const names = ['wrist', 'thumb-metacarpal', 'thumb-phalanx-proximal', 'thumb-phalanx-distal', 'thumb-tip'];
    for (const finger of ['index-finger', 'middle-finger', 'ring-finger', 'pinky-finger'])
        for (const bone of ['metacarpal', 'phalanx-proximal', 'phalanx-intermediate', 'phalanx-distal', 'tip'])
            names.push(finger + '-' + bone);
    return names;
})();

// Returns the page object {prepare, request, end, status, frame, room, anchors, depth, light, haptic, relabel}. `env` is everything it touches:
// {nav, win, doc, canvas(), gl(), addFramebuffer(fb) -> name, removeFramebuffer(name), frame(release)}.
function faWebXr(env) {
    const nav = env['nav'];
    const win = env['win'];
    const doc = env['doc'];
    const MODES = ['gaze', 'tracked-pointer', 'screen', 'transient-pointer'];
    const POSE = 8, VIEW = POSE + 16 + 4, BUTTONS = 8, SOURCES = 4;
    const SOURCE = 4 + 2 * BUTTONS + 1 + 4 + 2 * POSE + FA_XR_JOINTS.length * (POSE + 1);
    const HEAD_AT = 11, VIEWS_AT = HEAD_AT + POSE, SOURCES_AT = VIEWS_AT + 2 * VIEW;
    const SIZE = SOURCES_AT + SOURCES * SOURCE;
    const MAX_ANCHORS = 64;
    const MAX_REPLIES = 64;
    const MAX_PIECES = 256, MAX_OUTLINE = 256, MAX_VERTICES = 65535, MAX_INDICES = 3 * 131072;
    const DEPTH_SIDE = 160, LIGHT = 13;

    const support = {'immersive-vr': 'unknown', 'immersive-ar': 'unknown'};
    let asked = false;
    let contextLost = false;
    let button = null;
    // The request being served; a new one is a new object, so that a late answer of the browser is known as late.
    let now = {id: 0, phase: 'idle'};

    const secure = () => win.isSecureContext !== false;
    const allowed = () => {
        const policy = doc.featurePolicy || doc.permissionsPolicy;
        try {
            return policy ? policy.allowsFeature('xr-spatial-tracking') : true;
        } catch (e) {
            return true;
        }
    };
    const text = (e) => String((e && (e.name ? e.name + ': ' + e.message : e.message)) || e);

    function ask() {
        if (asked || !nav.xr || !secure()) return;
        asked = true;
        const query = (mode) => {
            let promise;
            try {
                promise = nav.xr.isSessionSupported(mode);
            } catch (e) {
                promise = Promise.reject(e);
            }
            promise.then(
                (yes) => answered(mode, yes ? 'yes' : 'no'),
                () => answered(mode, 'no'));
        };
        query('immersive-vr');
        query('immersive-ar');
        if (nav.xr.addEventListener) {
            nav.xr.addEventListener('devicechange', () => {
                query('immersive-vr');
                query('immersive-ar');
            });
        }
    }

    function answered(mode, value) {
        support[mode] = value;
        if (now.phase !== 'armed' || now.mode !== mode) return;
        if (value === 'yes') {
            proceed();
        } else {
            now.phase = 'unsupported';
            hide();
        }
    }

    function hide() {
        if (button && button.parentNode) button.parentNode.removeChild(button);
        button = null;
    }

    function show() {
        hide();
        const look = now.button || {};
        button = doc.createElement('button');
        button.textContent = look['text'] || 'Enter VR';
        button.style.cssText = 'position:fixed;left:50%;transform:translateX(-50%);z-index:2147483647;' +
            'padding:14px 28px;font:600 18px system-ui,sans-serif;border:2px solid currentColor;border-radius:999px;' +
            'cursor:pointer;touch-action:manipulation;' + (look['centre'] ? 'top:calc(50% - 26px);' : 'bottom:24px;');
        button.style.color = look['color'] || '#ffffff';
        button.style.background = look['background'] || '#000000c0';
        const mine = now;
        button.addEventListener('click', () => {
            if (now === mine && mine.phase === 'armed') enter();
        });
        doc.body.appendChild(button);
    }

    // With the browser's support known: at once inside a gesture of the player, else behind the button.
    function proceed() {
        if (now.wait) {
            show();
            return;
        }
        const gesture = nav.userActivation && nav.userActivation.isActive;
        if (gesture) enter();
        else show();
    }

    // Must run inside a gesture: requestSession is called before anything is awaited.
    function enter() {
        const mine = now;
        mine.phase = 'requesting';
        mine.problem = mine.hint = '';
        hide();
        let promise;
        try {
            const init = {'requiredFeatures': mine.required, 'optionalFeatures': mine.optional};
            // The engine reads depth on the CPU, so nothing else is asked for: a browser that cannot hand it out that
            // way starts the session without the feature.
            if (mine.optional.includes('depth-sensing')) {
                init['depthSensing'] = {
                    'usagePreference': ['cpu-optimized'],
                    'dataFormatPreference': ['luminance-alpha', 'float32']
                };
            }
            promise = nav.xr.requestSession(mine.mode, init);
        } catch (e) {
            promise = Promise.reject(e);
        }
        promise.then(
            (session) => {
                if (now !== mine) {
                    session.end().catch(() => {});
                    return;
                }
                return setUp(mine, session).catch((e) => fail(mine, 'the headset session could not be set up: ' + text(e)));
            },
            (e) => {
                if (now !== mine) return;
                mine.phase = 'armed';
                mine.problem = 'the browser refused the headset session: ' + text(e);
                mine.hint = 'press the button again and allow the headset when the browser asks';
                show();
            });
    }

    function fail(mine, why) {
        if (now !== mine) return;
        mine.phase = 'failed';
        mine.problem = why;
        mine.hint = contextLost ? 'set factoria.json "xr": {"start": "auto"} so the picture is made for the headset ' +
                'from the start, and reload'
                                : 'reload the page and try again';
        release(mine);
        if (mine.session) mine.session.end().catch(() => {});
    }

    function release(mine) {
        if (mine.framebuffer) env['removeFramebuffer'](mine.framebuffer);
        mine.framebuffer = 0;
        mine.layer = null;
        mine.current = null;
    }

    // Another request, a stop() or the end of the session came while the browser was being waited for.
    const superseded = (mine) => now !== mine || mine.phase !== 'starting';

    async function setUp(mine, session) {
        mine.session = session;
        mine.phase = 'starting';
        mine.selecting = new Set();
        session.addEventListener('end', () => ended(mine));
        session.addEventListener('selectstart', (e) => mine.selecting.add(e.inputSource));
        session.addEventListener('selectend', (e) => mine.selecting.delete(e.inputSource));
        session.addEventListener('inputsourceschange', (e) => {
            for (const source of e.removed || []) mine.selecting.delete(source);
        });
        const gl = env['gl']();
        if (!gl) throw new Error('there is no WebGL context');
        if (gl.makeXRCompatible) await gl.makeXRCompatible();
        if (superseded(mine)) return;
        if (contextLost || (gl.isContextLost && gl.isContextLost()))
            throw new Error('the graphics context was lost moving to the headset\'s GPU');
        const layer = new win.XRWebGLLayer(session, gl, {
            'antialias': false,
            'depth': false,
            'stencil': false,
            'alpha': true,
            'ignoreDepthValues': true,
            'framebufferScaleFactor': mine.scale
        });
        if (mine.foveation >= 0 && 'fixedFoveation' in layer) layer.fixedFoveation = mine.foveation;
        session.updateRenderState({'baseLayer': layer});
        const wanted = [];
        if (mine.optional.includes('bounded-floor')) wanted.push('bounded-floor');
        if (mine.optional.includes('local-floor')) wanted.push('local-floor');
        wanted.push('local');
        let space = null;
        let why = null;
        for (const type of wanted) {
            try {
                space = await session.requestReferenceSpace(type);
                mine.space = type;
                break;
            } catch (e) {
                why = e;
            }
        }
        if (superseded(mine)) return;
        if (!space) throw why || new Error('the browser gave no reference space');
        if (space.addEventListener) space.addEventListener('reset', () => mine.recentred++);
        mine.spaces = mine.space === 'local' ? ['viewer', 'local'] : ['viewer', 'local', mine.space];
        mine.refSpace = space;
        mine.layer = layer;
        mine.framebuffer = env['addFramebuffer'](layer.framebuffer);
        mine.phase = 'running';
        const onFrame = (time, frame) => {
            if (now !== mine || mine.phase !== 'running') return;
            session.requestAnimationFrame(onFrame);
            mine.time = time;
            mine.current = frame;
            try {
                env['frame'](0);
            } finally {
                mine.current = null;
            }
        };
        session.requestAnimationFrame(onFrame);
    }

    function ended(mine) {
        release(mine);
        mine.session = null;
        if (now === mine && mine.phase !== 'failed') {
            mine.closedByBrowser = !mine.closing;
            mine.phase = 'ended';
        }
        env['frame'](1);  // the window's frames drive the game again, at once
    }

    function stop() {
        hide();
        const mine = now;
        if (mine.session && (mine.phase === 'running' || mine.phase === 'starting')) {
            mine.closing = true;
            mine.phase = 'ending';
            mine.session.end().catch(() => ended(mine));
        } else if (mine.phase !== 'ending') {
            now = {id: mine.id, phase: 'idle'};
        }
    }

    function request(json) {
        const r = JSON.parse(json);
        stop();
        now = {
            id: r['id'], phase: 'armed', mode: r['mode'], required: r['required'] || [], optional: r['optional'] || [],
            scale: r['scale'] || 1, foveation: typeof r['foveation'] === 'number' ? r['foveation'] : -1,
            button: r['button'], wait: !!r['wait'], problem: '', hint: '', recentred: 0, spaces: [], space: '', session: null,
            framebuffer: 0, closing: false, closedByBrowser: false, width: 0, height: 0, profiles: ['', '']
        };
        ask();
        if (!nav.xr || !secure() || !allowed() || support[now.mode] === 'no') {
            now.phase = 'unsupported';
        } else if (support[now.mode] === 'yes') {
            proceed();
        }
    }

    function status() {
        const s = now;
        const layer = s.layer;
        const bounds = s.refSpace && s.space === 'bounded-floor' ? s.refSpace.boundsGeometry : null;
        let width = 0, depth = 0;
        if (bounds && bounds.length > 2) {
            const xs = Array.from(bounds, (p) => p.x), zs = Array.from(bounds, (p) => p.z);
            width = Math.max(...xs) - Math.min(...xs);
            depth = Math.max(...zs) - Math.min(...zs);
        }
        const told = {
            'secure': secure(), 'api': !!nav.xr, 'policy': allowed(), 'vr': support['immersive-vr'],
            'ar': support['immersive-ar'], 'id': s.id, 'phase': s.phase,
            'visibility': (s.session && s.session.visibilityState) || 'visible',
            'closedByBrowser': !!s.closedByBrowser, 'contextLost': contextLost, 'problem': s.problem || '',
            'hint': s.hint || '', 'blendMode': (s.session && s.session.environmentBlendMode) || '',
            'space': s.space || '', 'spaces': s.spaces || [], 'recentred': s.recentred || 0,
            'profiles': s.profiles || ['', ''], 'width': s.width || 0, 'height': s.height || 0,
            'fbWidth': layer ? layer.framebufferWidth : 0, 'fbHeight': layer ? layer.framebufferHeight : 0,
            'boundsWidth': width, 'boundsDepth': depth,
            'features': s.session && s.session.enabledFeatures ? Array.from(s.session.enabledFeatures) : []
        };
        const usage = depthUsage(s.session);
        if (usage) told['depthUsage'] = usage;
        return JSON.stringify(told);
    }

    // {flags, position, orientation} of an XRPose (or XRView with `of` its transform), zeros without one.
    function pose(out, at, transform, emulated) {
        if (!transform || !transform.position || !transform.orientation) return;
        const p = transform.position, q = transform.orientation;
        out[at] = emulated ? 3 : 1;
        out[at + 1] = p.x;
        out[at + 2] = p.y;
        out[at + 3] = p.z;
        out[at + 4] = q.x;
        out[at + 5] = q.y;
        out[at + 6] = q.z;
        out[at + 7] = q.w;
    }

    function located(out, at, frame, space, base) {
        if (!space) return;
        const found = frame.getPose(space, base);
        if (found) pose(out, at, found.transform, found.emulatedPosition);
    }

    function writeSource(out, at, frame, base, source, mine) {
        const hand = source.handedness === 'left' ? 1 : source.handedness === 'right' ? 2 : 0;
        const mode = MODES.indexOf(source.targetRayMode);
        out[at] = hand;
        out[at + 1] = mode < 0 ? 1 : mode;
        out[at + 2] = source.hand ? 1 : 0;
        const pad = source.gamepad;
        const buttons = (pad && pad.buttons) || [];
        let count = Math.min(buttons.length, BUTTONS);
        for (let i = 0; i < count; i++) {
            const b = buttons[i] || {};
            out[at + 4 + 2 * i] = +b.value || 0;
            out[at + 5 + 2 * i] = (b.pressed ? 1 : 0) | (b.touched ? 2 : 0);
        }
        // A pointer with no buttons of its own says it is pressed with the select events.
        if (!pad && mine.selecting.has(source)) {
            count = 1;
            out[at + 4] = 1;
            out[at + 5] = 3;
        }
        out[at + 3] = count;
        const axisAt = at + 4 + 2 * BUTTONS;
        const axes = (pad && pad.axes) || [];
        out[axisAt] = Math.min(axes.length, 4);
        for (let i = 0; i < Math.min(axes.length, 4); i++) out[axisAt + 1 + i] = +axes[i] || 0;
        const poses = axisAt + 5;
        located(out, poses, frame, source.gripSpace, base);
        located(out, poses + POSE, frame, source.targetRaySpace, base);
        if (!source.hand || !frame.getJointPose) return;
        for (let i = 0; i < FA_XR_JOINTS.length; i++) {
            const space = source.hand.get(FA_XR_JOINTS[i]);
            const joint = space ? frame.getJointPose(space, base) : null;
            if (!joint) continue;
            const j = poses + 2 * POSE + i * (POSE + 1);
            pose(out, j, joint.transform, joint.emulatedPosition);
            out[j + POSE] = joint.radius || 0;
        }
    }

    // Writes the frame the browser is giving into `out` (a Float64Array); returns the numbers written, 0 outside a frame.
    function frame(out) {
        const mine = now;
        const f = mine.current;
        if (!f || mine.phase !== 'running' || out.length < SIZE) return 0;
        out.fill(0, 0, SIZE);
        const session = mine.session;
        out[0] = 1;
        out[1] = mine.time || 0;
        out[2] = session.frameRate || 0;
        out[3] = mine.framebuffer;
        out[4] = mine.layer.framebufferWidth;
        out[5] = mine.layer.framebufferHeight;
        const viewer = f.getViewerPose(mine.refSpace);
        if (viewer) {
            pose(out, HEAD_AT, viewer.transform, viewer.emulatedPosition);
            let views = 0;
            for (const view of viewer.views) {
                const eye = view.eye === 'right' ? 1 : 0;
                const at = VIEWS_AT + eye * VIEW;
                const port = mine.layer.getViewport(view);
                if (!port) continue;
                pose(out, at, view.transform, viewer.emulatedPosition);
                for (let i = 0; i < 16; i++) out[at + POSE + i] = view.projectionMatrix[i];
                out[at + POSE + 16] = port.x;
                out[at + POSE + 17] = port.y;
                out[at + POSE + 18] = port.width;
                out[at + POSE + 19] = port.height;
                mine.width = port.width;
                mine.height = port.height;
                views = Math.max(views, eye + 1);
            }
            out[6] = views;
        }
        let count = 0;
        mine.profiles = ['', ''];
        for (const source of session.inputSources || []) {
            if (count >= SOURCES) break;
            const at = SOURCES_AT + count * SOURCE;
            try {
                writeSource(out, at, f, mine.refSpace, source, mine);
            } catch (e) {
                out.fill(0, at, at + SOURCE);  // a source that went away while it was read
                continue;
            }
            const side = source.handedness === 'left' ? 0 : source.handedness === 'right' ? 1 : -1;
            if (side >= 0 && source.profiles && source.profiles[0]) mine.profiles[side] = String(source.profiles[0]);
            count++;
        }
        out[7] = count;
        return SIZE;
    }

    // What a browser calls the surfaces and things of the room, against the engine's labels.
    const LABELS = {
        'floor': 'floor', 'ceiling': 'ceiling', 'wall': 'wall', 'table': 'table', 'desk': 'table', 'couch': 'seat',
        'chair': 'seat', 'bed': 'bed', 'shelf': 'storage', 'storage': 'storage', 'door': 'door', 'door frame': 'door',
        'window': 'window', 'window frame': 'window', 'screen': 'screen', 'lamp': 'lamp', 'plant': 'plant',
        'wall art': 'art', 'global mesh': 'mesh'
    };

    // The room of the frame being given, as the engine's JSON ({"pieces": [...]}), when it changed; "" otherwise. Planes
    // and meshes have no names of their own, so each gets a number the first time it is seen.
    function room() {
        const mine = now;
        const f = mine.current;
        if (!f || mine.phase !== 'running' || (!f.detectedPlanes && !f.detectedMeshes)) return '';
        if (mine.roomAt !== undefined && mine.time - mine.roomAt < 500) return '';
        mine.roomAt = mine.time;
        mine.ids = mine.ids || new WeakMap();
        const found = [];
        let key = '';
        const look = (set, mesh) => {
            for (const thing of set || []) {
                if (found.length >= MAX_PIECES) break;
                const at = f.getPose(mesh ? thing.meshSpace : thing.planeSpace, mine.refSpace);
                if (!at) continue;
                if (!mine.ids.has(thing)) mine.ids.set(thing, (mesh ? 'mesh-' : 'plane-') + (mine.named = (mine.named || 0) + 1));
                const p = at.transform.position, q = at.transform.orientation;
                const piece = {
                    'id': mine.ids.get(thing),
                    'label': LABELS[thing.semanticLabel] || (mesh ? 'mesh' : 'unknown'),
                    'position': [p.x, p.y, p.z],
                    'orientation': [q.x, q.y, q.z, q.w]
                };
                key += piece['id'] + ' ' + thing.lastChangedTime + ' ' +
                    piece['position'].concat(piece['orientation']).map((n) => Math.round(n * 100)).join(',') + ';';
                found.push({piece, thing, mesh});
            }
        };
        look(f.detectedPlanes, false);
        look(f.detectedMeshes, true);
        if (key === mine.roomKey) return '';
        mine.roomKey = key;
        const pieces = [];
        for (const {piece, thing, mesh} of found) {
            if (mesh) {
                const count = thing.vertices.length / 3;
                if (count < 3 || count > MAX_VERTICES || thing.indices.length > MAX_INDICES) continue;
                piece['mesh'] = {'vertices': Array.from(thing.vertices), 'indices': Array.from(thing.indices)};
            } else {
                const outline = Array.from(thing.polygon || [], (v) => [v.x, v.z]);
                if (outline.length < 3 || outline.length > MAX_OUTLINE) continue;
                piece['polygon'] = outline;
            }
            pieces.push(piece);
        }
        return JSON.stringify({'pieces': pieces});
    }

    // Whether the session was given a feature the game asked for. A browser that does not list them is tried.
    const granted = (session, feature) => !session.enabledFeatures || session.enabledFeatures.includes(feature);

    // What a browser forgets when an anchor of the engine goes: the one of this session and the one it kept.
    function forget(mine, entry, kept) {
        if (entry && entry.handle && entry.handle.delete) entry.handle.delete();
        if (kept && mine.session.deletePersistentAnchor) mine.session.deletePersistentAnchor(kept).catch(() => {});
    }

    // Every request is answered with a number that only grows, on the anchor or, where there is none, as a reply: what
    // the engine reads then changes even when nothing else did.
    let lastAnswer = 0;
    const answer = (entry, what) => { entry.answers[what] = ++lastAnswer; };
    function reply(mine, said) {
        said['number'] = ++lastAnswer;
        if (mine.replies.length >= MAX_REPLIES) mine.replies.shift();
        mine.replies.push(said);
    }

    // One thing the game asked. An answer that comes late, for an anchor that was replaced since, is dropped.
    function askAnchor(mine, f, r) {
        const name = r['name'], old = mine.anchors.get(name), kept = r['id'] || (old && old.saved) || '';
        const verb = r['do'];
        if (verb === 'remove') {
            forget(mine, old, kept);
            mine.anchors.delete(name);
            reply(mine, {'name': name, 'removed': true});
            return;
        }
        const full = !old && mine.anchors.size >= MAX_ANCHORS;
        if (verb === 'save') {
            const unseen = 'only a tracked anchor can be saved';
            if (full) {
                reply(mine, {'name': name, 'error': unseen});
                return;
            }
            const entry = old || {state: 'failed', p: [0, 0, 0], q: [0, 0, 0, 1], saved: '', error: '', answers: {}};
            if (!old) mine.anchors.set(name, entry);
            const refuse = (why) => { entry.error = why; answer(entry, 'failed'); };
            if (entry.state !== 'tracked' || !entry.handle || !entry.handle.requestPersistentHandle) {
                refuse(entry.state === 'tracked' ? 'this browser cannot keep anchors for later' : unseen);
                return;
            }
            entry.handle.requestPersistentHandle().then(
                (uuid) => {
                    if (mine.anchors.get(name) !== entry) {
                        forget(mine, null, String(uuid));
                        return;
                    }
                    entry.saved = String(uuid);
                    entry.error = '';
                    answer(entry, 'saved');
                    if (kept && kept !== entry.saved) forget(mine, null, kept);
                },
                (e) => refuse('the browser did not keep the anchor: ' + text(e)));
            return;
        }
        if (full) {
            reply(mine, {'name': name,
                'error': 'there are already ' + MAX_ANCHORS + ' anchors: remove one (game.xr.anchors.remove)'});
            return;
        }
        if (old) forget(mine, old, '');
        const entry = {
            state: 'pending', p: r['position'], q: r['rotation'], saved: verb === 'load' ? r['id'] : '', error: '',
            answers: {},
        };
        mine.anchors.set(name, entry);
        const fail = (state, why) => {
            entry.state = state;
            entry.error = why;
            entry.saved = '';
            answer(entry, state);  // 'failed' or 'notFound'
        };
        const can = verb === 'load' ? !!mine.session.restorePersistentAnchor : !!f.createAnchor;
        if (!can || !granted(mine.session, 'anchors')) {
            fail('failed', verb === 'load' ? 'this browser cannot load anchors' : 'this browser cannot make anchors');
            return;
        }
        let promise;
        try {
            if (verb === 'load') {
                promise = mine.session.restorePersistentAnchor(r['id']);
            } else {
                const p = r['position'], q = r['rotation'];
                promise = f.createAnchor(new win.XRRigidTransform(
                    {'x': p[0], 'y': p[1], 'z': p[2]}, {'x': q[0], 'y': q[1], 'z': q[2], 'w': q[3]}), mine.refSpace);
            }
        } catch (e) {
            promise = Promise.reject(e);
        }
        promise.then(
            (handle) => {
                if (mine.anchors.get(name) === entry) entry.handle = handle;
                else if (handle && handle.delete) handle.delete();
            },
            (e) => {
                if (verb === 'load') fail('notFound', '');
                else fail('failed', 'the browser did not make the anchor: ' + text(e));
            });
    }

    // Inside a frame: does what `asks` (JSON, "" for nothing) says, and tells the anchors when they are not as last
    // told: {"anchors": [...], "replies"?: [...]}, else "".
    function anchors(asks) {
        const mine = now;
        const f = mine.current;
        if (!f || mine.phase !== 'running') return '';
        mine.anchors = mine.anchors || new Map();
        mine.replies = mine.replies || [];
        if (asks) for (const r of JSON.parse(asks)) askAnchor(mine, f, r);
        const round = (n) => Math.round(n * 10000) / 10000;
        const list = [];
        for (const [name, a] of mine.anchors) {
            if (a.handle) {
                const seen = f.trackedAnchors && f.trackedAnchors.has(a.handle);
                const at = seen ? f.getPose(a.handle.anchorSpace, mine.refSpace) : null;
                if (at) {
                    const p = at.transform.position, q = at.transform.orientation;
                    a.p = [round(p.x), round(p.y), round(p.z)];
                    a.q = [round(q.x), round(q.y), round(q.z), round(q.w)];
                    if (a.state !== 'tracked' && a.state !== 'lost') answer(a, 'found');
                    a.state = 'tracked';
                } else if (a.state === 'tracked') {
                    a.state = 'lost';
                }
            }
            const told = {'name': name, 'state': a.state, 'position': a.p, 'rotation': a.q};
            if (a.saved && a.state !== 'pending') told['saved'] = a.saved;
            if (a.error) told['error'] = a.error;
            if (Object.keys(a.answers).length) told['answers'] = a.answers;
            list.push(told);
        }
        const all = {'anchors': list};
        if (mine.replies.length) all['replies'] = mine.replies;
        const json = JSON.stringify(all);
        if (json === (mine.anchorsSaid || '{"anchors":[]}')) return '';
        mine.anchorsSaid = json;
        return json;
    }

    // How the session hands out depth ('cpu-optimized' or 'gpu-optimized'); '' without one. Reading depthUsage of a
    // session that has no depth sensing (every VR session) throws InvalidStateError.
    function depthUsage(session) {
        try {
            return (session && session.depthUsage) || '';
        } catch (e) {
            return '';
        }
    }

    // The depth of the frame being given, into `out` (a Float32Array): width, height, then each view's distances in
    // metres along the view, rows from the top (0: not measured). Sampled from the browser's picture, whatever its size
    // and orientation (getDepthInMeters takes a place of the view). Returns the numbers written.
    function depth(out) {
        const mine = now;
        const f = mine.current;
        if (!f || mine.phase !== 'running' || !f.getDepthInformation) return 0;
        if (!granted(mine.session, 'depth-sensing') || depthUsage(mine.session) === 'gpu-optimized') return 0;
        const viewer = f.getViewerPose(mine.refSpace);
        if (!viewer) return 0;
        const seen = [null, null];
        try {
            for (const view of viewer.views) {
                const info = f.getDepthInformation(view);
                if (info) seen[view.eye === 'right' ? 1 : 0] = info;
            }
            const first = seen[0] || seen[1];  // one view: both eyes have it
            if (!first) return 0;
            const width = Math.min(first.width | 0, DEPTH_SIDE), height = Math.min(first.height | 0, DEPTH_SIDE);
            if (width < 1 || height < 1 || out.length < 2 + 2 * width * height) return 0;
            out[0] = width;
            out[1] = height;
            let at = 2;
            for (let eye = 0; eye < 2; eye++) {
                const info = seen[eye] || first;
                if (eye === 1 && !(seen[0] && seen[1])) {  // one picture: read once, both eyes have it
                    out.copyWithin(at, 2, at);
                    return at + width * height;
                }
                for (let y = 0; y < height; y++) {
                    for (let x = 0; x < width; x++)
                        out[at++] = +info.getDepthInMeters((x + 0.5) / width, (y + 0.5) / height) || 0;
                }
            }
            return at;
        } catch (e) {
            return 0;  // no picture in this frame
        }
    }

    // The light estimate of the frame being given, into `out`: the first spherical harmonic, the direction and
    // intensity of the main light, and the orientation of the probe's space. The probe is asked for the first time.
    function light(out) {
        const mine = now;
        const f = mine.current;
        if (!f || mine.phase !== 'running' || !f.getLightEstimate || out.length < LIGHT) return 0;
        if (mine.probe === undefined) {
            mine.probe = null;
            if (mine.session.requestLightProbe && granted(mine.session, 'light-estimation')) {
                mine.session.requestLightProbe().then((probe) => { mine.probe = probe; }, () => {});
            }
        }
        if (!mine.probe) return 0;
        let found;
        try {
            found = f.getLightEstimate(mine.probe);
        } catch (e) {
            return 0;
        }
        const sh = found && found.sphericalHarmonicsCoefficients;
        if (!sh || sh.length < 3) return 0;
        const to = found.primaryLightDirection, strength = found.primaryLightIntensity;
        const at = mine.probe.probeSpace ? f.getPose(mine.probe.probeSpace, mine.refSpace) : null;
        const q = at ? at.transform.orientation : null;
        out.set([
            sh[0], sh[1], sh[2],
            to ? to.x : 0, to ? to.y : 0, to ? to.z : 0,
            strength ? strength.x : 0, strength ? strength.y : 0, strength ? strength.z : 0,
            q ? q.x : 0, q ? q.y : 0, q ? q.z : 0, q ? q.w : 1
        ]);
        return LIGHT;
    }

    function haptic(hand, amplitude, ms) {
        const session = now.session;
        if (!session) return;
        const side = hand === 0 ? 'left' : 'right';
        for (const source of session.inputSources || []) {
            const pad = source.gamepad;
            if (source.handedness !== side || !pad) continue;
            const actuator = (pad.hapticActuators && pad.hapticActuators[0]) || pad.vibrationActuator;
            if (!actuator) continue;
            try {
                let done;
                if (amplitude <= 0 && actuator.reset) done = actuator.reset();
                else if (actuator.pulse) done = actuator.pulse(amplitude, Math.max(ms, 1));
                else if (actuator.playEffect)
                    done = actuator.playEffect('dual-rumble',
                        {'duration': ms, 'strongMagnitude': amplitude, 'weakMagnitude': amplitude});
                if (done && done.catch) done.catch(() => {});
            } catch (e) {
                // a controller without vibration after all
            }
        }
    }

    function prepare(xrContext) {
        ask();
        const canvas = env['canvas']();
        if (!canvas || !nav.xr) return;
        if (canvas.addEventListener) canvas.addEventListener('webglcontextlost', () => { contextLost = true; });
        if (!xrContext) return;
        const original = canvas.getContext.bind(canvas);
        canvas.getContext = (type, attributes) => original(type, Object.assign({}, attributes, {'xrCompatible': true}));
    }

    function relabel(label) {
        if (now.button) now.button['text'] = label;
        if (button) button.textContent = label;
    }

    ask();
    return {
        'prepare': prepare, 'request': request, 'end': stop, 'status': status, 'frame': frame, 'haptic': haptic,
        'relabel': relabel, 'room': room, 'anchors': anchors, 'depth': depth, 'light': light
    };
}
