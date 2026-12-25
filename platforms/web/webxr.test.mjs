// platforms/web/webxr.js against a browser made here (no headset, no browser): a session from the button to its end, its
// frames, its inputs, and what a browser can do wrong. What one running frame and its status look like is kept in
// webxr_frame.fixture.json, which the engine's C++ side reads (engine/platform/tests/webxr_tests.cpp), so the two agree
// on the places of the numbers. `FA_WRITE_FIXTURE=1 node --test platforms/web/webxr.test.mjs` writes it again.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {test} from 'node:test';
import {fileURLToPath} from 'node:url';

const source = fs.readFileSync(fileURLToPath(new URL('./webxr.js', import.meta.url)), 'utf8');
const faWebXr = new Function(source + '; return faWebXr;')();
const fixturePath = fileURLToPath(new URL('./webxr_frame.fixture.json', import.meta.url));

const SIZE = 1139, VIEWS_AT = 19, VIEW = 28, SOURCES_AT = 75, SOURCE = 266;
const tick = () => new Promise((done) => setImmediate(done));

const transform = (x, y, z, q = [0, 0, 0, 1]) => ({
    position: {x, y, z, w: 1},
    orientation: {x: q[0], y: q[1], z: q[2], w: q[3]},
});

// A column-major projection from the tangents of the four half angles.
function projection(left, right, up, down) {
    const m = new Float32Array(16);
    m[0] = 2 / (right + left);
    m[5] = 2 / (up + down);
    m[8] = (right - left) / (right + left);
    m[9] = (up - down) / (up + down);
    m[10] = -1.0002;
    m[11] = -1;
    m[14] = -0.2;
    return m;
}

const emitter = () => {
    const listeners = {};
    return {
        listeners,
        addEventListener(type, fn) { (listeners[type] ||= []).push(fn); },
        dispatch(type, event = {}) { for (const fn of listeners[type] || []) fn(event); },
    };
};

function makeSession() {
    const session = Object.assign(emitter(), {
        inputSources: [],
        visibilityState: 'visible',
        environmentBlendMode: 'opaque',
        frameRate: 90,
        ended: 0,
        pending: null,
        layer: null,
        spaces: [],
        refuseSpaces: [],
        updateRenderState(state) { this.layer = state.baseLayer; },
        requestReferenceSpace(type) {
            this.spaces.push(type);
            if (this.refuseSpaces.includes(type)) return Promise.reject(new Error('no ' + type));
            const space = Object.assign(emitter(), {type});
            if (type === 'bounded-floor')
                space.boundsGeometry = [{x: -1, z: -1.5}, {x: 1, z: -1.5}, {x: 1, z: 1.5}, {x: -1, z: 1.5}];
            this.space = space;
            return Promise.resolve(space);
        },
        requestAnimationFrame(fn) { this.pending = fn; },
        run(frame, time = 1000) {
            const fn = this.pending;
            this.pending = null;
            if (fn) fn(time, frame);
            return !!fn;
        },
        end() {
            this.ended++;
            return Promise.resolve().then(() => this.dispatch('end'));
        },
    });
    // As a session without depth sensing: a browser throws on reading it, and does not answer ''.
    Object.defineProperty(session, 'depthUsage', {
        configurable: true,
        get() { throw Object.assign(new Error('depth sensing is not enabled'), {name: 'InvalidStateError'}); },
    });
    return session;
}

// The browser and the page, with everything the glue touches, and a record of what it did.
function makeWorld(options = {}) {
    const log = {requests: [], frames: [], added: [], removed: [], layers: [], contexts: 0};
    const answers = {'immersive-vr': true, 'immersive-ar': false, ...options.support};
    const world = {log, session: null, refuse: null, deferred: null};
    const body = {
        children: [],
        appendChild(e) { this.children.push(e); e.parentNode = this; },
        removeChild(e) { this.children.splice(this.children.indexOf(e), 1); e.parentNode = null; },
    };
    const xr = Object.assign(emitter(), {
        isSessionSupported: (mode) => Promise.resolve(answers[mode]),
        requestSession(mode, init) {
            log.requests.push({mode, init});
            if (world.refuse) return Promise.reject(world.refuse);
            world.session = makeSession();
            if (options.defer) return new Promise((done) => { world.deferred = () => done(world.session); });
            return Promise.resolve(world.session);
        },
    });
    const canvas = Object.assign(emitter(), {
        getContext(type, attributes) {
            log.contexts++;
            return {type, attributes};
        },
    });
    const gl = {lost: false, isContextLost() { return this.lost; }, makeXRCompatible: () => Promise.resolve()};
    class XRWebGLLayer {
        constructor(session, context, init) {
            this.init = init;
            this.framebuffer = {};
            this.framebufferWidth = 2048;
            this.framebufferHeight = 1024;
            this.fixedFoveation = 0;
            log.layers.push(this);
        }
        getViewport(view) { return {x: view.eye === 'right' ? 1024 : 0, y: 0, width: 1024, height: 1024}; }
    }
    const env = {
        nav: {xr: options.noApi ? undefined : xr, userActivation: {isActive: !!options.gesture}},
        win: {isSecureContext: !options.insecure, XRWebGLLayer},
        doc: {
            body,
            featurePolicy: {allowsFeature: () => !options.blocked},
            createElement: () => Object.assign(emitter(), {style: {}, parentNode: null}),
        },
        canvas: () => canvas,
        gl: () => gl,
        addFramebuffer: (fb) => { log.added.push(fb); return 7; },
        removeFramebuffer: (id) => log.removed.push(id),
        frame: (release) => {
            const out = new Float64Array(SIZE);
            const written = release ? 0 : world.page.frame(out);
            log.frames.push({release, written, out});
        },
    };
    Object.assign(world, {env, body, xr, canvas, gl, answers});
    world.page = faWebXr(env);
    world.status = () => JSON.parse(world.page.status());
    world.button = () => body.children[0];
    world.request = async (more = {}) => {
        world.page.request(JSON.stringify({
            id: 1, mode: 'immersive-vr', required: [], optional: ['local-floor', 'hand-tracking'], scale: 1,
            foveation: -1, button: {text: 'Enter VR', color: '#fff', background: '#000', centre: false}, wait: false,
            ...more,
        }));
        await tick();
        await tick();
    };
    // Up to a running session, through the button.
    world.enter = async (more) => {
        await world.request(more);
        if (world.button()) world.button().dispatch('click');
        for (let i = 0; i < 6; i++) await tick();
    };
    return world;
}

const gamepad = (values, axes, extra = {}) => ({
    buttons: values.map(([value, pressed, touched]) => ({value, pressed: !!pressed, touched: !!touched})),
    axes,
    ...extra,
});

const controller = (handedness, more = {}) => ({
    handedness,
    targetRayMode: 'tracked-pointer',
    profiles: ['generic-trigger-squeeze-thumbstick'],
    gripSpace: {pose: transform(handedness === 'left' ? -0.25 : 0.25, 1.1, -0.3)},
    targetRaySpace: {pose: transform(handedness === 'left' ? -0.25 : 0.25, 1.15, -0.35)},
    gamepad: gamepad([[0.75, 1, 1], [0.5, 0, 0], [0, 0, 0], [0, 0, 1], [1, 1, 1], [0, 0, 0]], [0, 0, 0.5, -1]),
    ...more,
});

const JOINTS = ['wrist', 'thumb-metacarpal', 'thumb-phalanx-proximal', 'thumb-phalanx-distal', 'thumb-tip'];
for (const finger of ['index-finger', 'middle-finger', 'ring-finger', 'pinky-finger'])
    for (const bone of ['metacarpal', 'phalanx-proximal', 'phalanx-intermediate', 'phalanx-distal', 'tip'])
        JOINTS.push(finger + '-' + bone);

const bareHand = (handedness) => ({
    handedness,
    targetRayMode: 'tracked-pointer',
    profiles: ['generic-hand-select'],
    targetRaySpace: {pose: transform(0.2, 1.2, -0.4)},
    hand: new Map(JOINTS.map((name, i) => [name, {joint: transform(0.2, 1 + i / 128, -0.25), radius: 1 / 128}])),
});

function xrFrame() {
    const views = [
        {eye: 'left', transform: transform(-0.03125, 1.6, 0), projectionMatrix: projection(1, 0.9, 1.1, 1.2)},
        {eye: 'right', transform: transform(0.03125, 1.6, 0), projectionMatrix: projection(0.9, 1, 1.1, 1.2)},
    ];
    return {
        getViewerPose: () => ({transform: transform(0, 1.6, 0), emulatedPosition: false, views}),
        getPose: (space) => (space.pose ? {transform: space.pose, emulatedPosition: false} : null),
        getJointPose: (space) => ({transform: space.joint, radius: space.radius}),
    };
}

test('a session waits for the button, then runs and gives its frames', async () => {
    const world = makeWorld();
    await world.request();
    assert.equal(world.status().phase, 'armed');
    assert.equal(world.button().textContent, 'Enter VR');
    assert.equal(world.log.requests.length, 0);
    world.page.relabel('Entrar en RV');
    assert.equal(world.button().textContent, 'Entrar en RV');
    world.button().dispatch('click');
    assert.deepEqual(world.log.requests[0], {
        mode: 'immersive-vr',
        init: {requiredFeatures: [], optionalFeatures: ['local-floor', 'hand-tracking']},
    });
    assert.equal(world.button(), undefined);
    for (let i = 0; i < 6; i++) await tick();
    assert.equal(world.status().phase, 'running');
    assert.deepEqual(world.session.spaces, ['local-floor']);
    assert.deepEqual(world.log.layers[0].init, {
        antialias: false, depth: false, stencil: false, alpha: true, ignoreDepthValues: true,
        framebufferScaleFactor: 1,
    });
    assert.equal(world.log.layers[0].fixedFoveation, 0);  // the browser's own stays

    world.session.inputSources = [controller('left'), bareHand('right')];
    assert.ok(world.session.run(xrFrame()));
    const {written, out} = world.log.frames.at(-1);
    assert.equal(written, SIZE);
    assert.ok(world.session.pending, 'the next frame is asked for');
    assert.deepEqual([out[0], out[3], out[4], out[5], out[6], out[7]], [1, 7, 2048, 1024, 2, 2]);
    assert.equal(out[VIEWS_AT + VIEW + 24], 1024);  // the right eye's viewport
    assert.equal(world.page.frame(new Float64Array(SIZE)), 0, 'no frame outside the callback');

    const status = world.status();
    assert.equal(status.width, 1024);
    assert.deepEqual(status.profiles, ['generic-trigger-squeeze-thumbstick', 'generic-hand-select']);
    const fixture = {status, frame: []};
    out.forEach((v, i) => { if (v !== 0) fixture.frame.push([i, Math.round(v * 1e6) / 1e6]); });
    if (process.env.FA_WRITE_FIXTURE) fs.writeFileSync(fixturePath, JSON.stringify(fixture) + '\n');
    assert.deepEqual(fixture, JSON.parse(fs.readFileSync(fixturePath, 'utf8')));
});

test('inside a gesture it enters at once, unless it is asked to wait for the button', async () => {
    const eager = makeWorld({gesture: true});
    await eager.request({optional: ['local-floor', 'bounded-floor'], foveation: 0.5, scale: 0.8});
    for (let i = 0; i < 6; i++) await tick();
    assert.equal(eager.button(), undefined);
    assert.equal(eager.status().phase, 'running');
    assert.deepEqual(eager.session.spaces, ['bounded-floor']);
    assert.equal(eager.status().boundsWidth, 2);
    assert.equal(eager.status().boundsDepth, 3);
    assert.equal(eager.log.layers[0].fixedFoveation, 0.5);
    assert.equal(eager.log.layers[0].init.framebufferScaleFactor, 0.8);

    const waiting = makeWorld({gesture: true});
    await waiting.request({wait: true});
    assert.equal(waiting.status().phase, 'armed');
    assert.ok(waiting.button());
});

test('no button where nothing supports it, and the status says why', async () => {
    for (const [options, expected] of [
        [{noApi: true}, {api: false}],
        [{insecure: true}, {secure: false}],
        [{blocked: true}, {policy: false}],
        [{support: {'immersive-vr': false}}, {vr: 'no'}],
    ]) {
        const world = makeWorld(options);
        await world.request();
        const status = world.status();
        assert.equal(status.phase, 'unsupported', JSON.stringify(options));
        assert.equal(world.button(), undefined);
        for (const [key, value] of Object.entries(expected)) assert.equal(status[key], value, key);
    }
});

test('a refusal brings the button back with what went wrong', async () => {
    const world = makeWorld();
    world.refuse = Object.assign(new Error('denied by the player'), {name: 'SecurityError'});
    await world.enter();
    const status = world.status();
    assert.equal(status.phase, 'armed');
    assert.match(status.problem, /SecurityError: denied by the player/);
    assert.ok(status.hint);
    assert.ok(world.button());
    world.refuse = null;
    world.button().dispatch('click');
    for (let i = 0; i < 6; i++) await tick();
    assert.equal(world.status().phase, 'running');
    assert.equal(world.status().problem, '');
});

test('the game ends the session; the browser ends it; either way the framebuffer goes and the window draws', async () => {
    const world = makeWorld();
    await world.enter();
    world.session.visibilityState = 'visible-blurred';
    assert.equal(world.status().visibility, 'visible-blurred');
    world.page.end();
    assert.equal(world.status().phase, 'ending');
    assert.equal(world.session.run(xrFrame()), true);  // a last callback of the browser's
    assert.equal(world.log.frames.length, 0, 'and it does not drive the game');
    await tick();
    assert.equal(world.status().phase, 'ended');
    assert.equal(world.status().closedByBrowser, false);
    assert.deepEqual(world.log.removed, [7]);
    assert.equal(world.log.frames.at(-1).release, 1);

    const other = makeWorld();
    await other.enter();
    other.session.dispatch('end');
    assert.equal(other.status().phase, 'ended');
    assert.equal(other.status().closedByBrowser, true);
});

test('a session that comes after the game gave up is ended at once', async () => {
    const world = makeWorld({defer: true});
    await world.enter();
    assert.equal(world.status().phase, 'requesting');
    world.page.end();
    world.deferred();
    for (let i = 0; i < 6; i++) await tick();
    assert.equal(world.session.ended, 1);
    assert.equal(world.status().phase, 'idle');
    assert.equal(world.log.added.length, 0);
});

test('a lost context and a browser with no reference space fail the session', async () => {
    const lost = makeWorld();
    lost.page.prepare(true);
    assert.deepEqual(lost.canvas.getContext('webgl2', {alpha: false}).attributes,
        {alpha: false, xrCompatible: true});
    lost.gl.lost = true;
    lost.canvas.dispatch('webglcontextlost');
    await lost.enter();
    assert.equal(lost.status().phase, 'failed');
    assert.equal(lost.status().contextLost, true);
    assert.match(lost.status().hint, /"start": "auto"/);
    assert.equal(lost.session.ended, 1);

    const spaceless = makeWorld();
    await spaceless.request();
    const request = spaceless.xr.requestSession;
    spaceless.xr.requestSession = (mode, init) => request(mode, init).then((session) => {
        session.refuseSpaces = ['local-floor', 'local'];
        return session;
    });
    spaceless.button().dispatch('click');
    for (let i = 0; i < 8; i++) await tick();
    assert.deepEqual(spaceless.session.spaces, ['local-floor', 'local']);
    assert.equal(spaceless.status().phase, 'failed');
});

test('inputs a browser gets wrong do not break the frame', async () => {
    const world = makeWorld();
    await world.enter();
    const gone = Object.defineProperty(controller('left'), 'gripSpace', {get() { throw new Error('gone'); }});
    const greedy = controller('right', {
        gamepad: gamepad(Array.from({length: 20}, () => [NaN, 0, 0]), [NaN, Infinity, 1, 1, 1, 1]),
    });
    const gaze = {handedness: 'none', targetRayMode: 'gaze', targetRaySpace: {pose: transform(0, 1.6, 0)}};
    world.session.inputSources = [gone, greedy, gaze, controller('none'), controller('none'), controller('none'),
        controller('none')];
    world.session.dispatch('selectstart', {inputSource: gaze});
    assert.ok(world.session.run(xrFrame()));
    const {out} = world.log.frames.at(-1);
    assert.equal(out[7], 4);  // never more than the frame has room for
    assert.equal(out[SOURCES_AT + 3], 8);
    assert.equal(out[SOURCES_AT + 4], 0);
    assert.equal(out[SOURCES_AT + 20], 4);
    assert.equal(out[SOURCES_AT + 21], 0);  // not a number; what is out of range is the engine's to clamp
    // The gaze that is being pinched has one button, pressed.
    assert.deepEqual([out[SOURCES_AT + SOURCE + 3], out[SOURCES_AT + SOURCE + 4], out[SOURCES_AT + SOURCE + 5]],
        [1, 1, 3]);
    world.session.dispatch('selectend', {inputSource: gaze});
    world.session.run(xrFrame());
    assert.equal(world.log.frames.at(-1).out[SOURCES_AT + SOURCE + 3], 0);
    // A frame without a viewer pose has no views and no head.
    world.session.run({...xrFrame(), getViewerPose: () => null});
    assert.equal(world.log.frames.at(-1).out[6], 0);
    assert.equal(world.log.frames.at(-1).out[11], 0);
});

test('vibration goes to the controller of that hand, and stops', async () => {
    const world = makeWorld();
    await world.enter();
    const calls = [];
    const actuator = {
        pulse: (value, ms) => { calls.push(['pulse', value, ms]); return Promise.resolve(); },
        reset: () => { calls.push(['reset']); return Promise.reject(new Error('busy')); },
    };
    world.session.inputSources = [controller('left', {gamepad: gamepad([], [], {hapticActuators: [actuator]})}),
        controller('right', {gamepad: gamepad([], [])})];
    world.page.haptic(0, 0.5, 20);
    world.page.haptic(1, 0.5, 20);
    world.page.haptic(0, 0, 0);
    await tick();
    assert.deepEqual(calls, [['pulse', 0.5, 20], ['reset']]);
});

test('the planes and meshes of a frame are told as the engine\'s room, once per change', async () => {
    const world = makeWorld();
    await world.enter({optional: ['plane-detection', 'mesh-detection']});
    const table = {
        planeSpace: {pose: transform(0, 0.75, -1)}, lastChangedTime: 1, semanticLabel: 'desk',
        polygon: [{x: -0.6, y: 0, z: -0.4}, {x: 0.6, y: 0, z: -0.4}, {x: 0, y: 0, z: 0.4}],
    };
    const scanned = {
        meshSpace: {pose: transform(1, 0, 0)}, lastChangedTime: 1, semanticLabel: 'global mesh',
        vertices: new Float32Array([0, 0, 0, 1, 0, 0, 0, 0, 1]), indices: new Uint32Array([0, 2, 1]),
    };
    const told = [];
    const env = world.env;
    env['frame'] = (release) => { if (!release) told.push(world.page.room()); };
    const run = (time, planes, meshes) => {
        world.session.run({
            ...xrFrame(), detectedPlanes: planes, detectedMeshes: meshes,
            getPose: (space) => (space.pose ? {transform: space.pose} : null),
        }, time);
        return told.at(-1);
    };
    const first = JSON.parse(run(1000, new Set([table]), new Set([scanned])));
    assert.deepEqual(first.pieces.map((p) => [p.id, p.label]), [['plane-1', 'table'], ['mesh-2', 'mesh']]);
    assert.deepEqual(first.pieces[0].position, [0, 0.75, -1]);
    assert.deepEqual(first.pieces[0].polygon, [[-0.6, -0.4], [0.6, -0.4], [0, 0.4]]);
    assert.deepEqual(first.pieces[1].mesh, {vertices: [0, 0, 0, 1, 0, 0, 0, 0, 1], indices: [0, 2, 1]});
    assert.equal(run(2000, new Set([table]), new Set([scanned])), '');  // nothing changed
    table.lastChangedTime = 2;
    assert.equal(run(2100, new Set([table]), new Set([scanned])), '');  // looked at twice a second at most
    assert.equal(JSON.parse(run(3000, new Set([table]), new Set([scanned]))).pieces[0].id, 'plane-1');
    assert.deepEqual(JSON.parse(run(4000, new Set(), new Set())), {pieces: []});
    assert.equal(run(5000, undefined, undefined), '');  // a browser that was not granted either
});

test('anchors are made, followed, kept and loaded through the browser', async () => {
    const world = makeWorld();
    world.env.win.XRRigidTransform = class { constructor(position, orientation) { Object.assign(this, {position, orientation}); } };
    await world.enter({optional: ['anchors']});
    const kept = new Map(), deleted = [];
    const handle = (at) => ({
        anchorSpace: {pose: at}, deleted: false, delete() { this.deleted = true; },
        requestPersistentHandle() { kept.set('uuid-' + (kept.size + 1), at); return Promise.resolve('uuid-' + kept.size); },
    });
    Object.assign(world.session, {
        enabledFeatures: ['anchors'],
        restorePersistentAnchor: (id) => (kept.has(id) ? Promise.resolve(handle(kept.get(id))) : Promise.reject(new Error('unknown'))),
        deletePersistentAnchor: (id) => { deleted.push(id); kept.delete(id); return Promise.resolve(); },
    });
    const tracked = new Set();
    let asks = '', said = '';
    world.env['frame'] = (release) => { if (!release) said = world.page.anchors(asks); asks = ''; };
    const run = async (ask) => {
        asks = ask ? JSON.stringify(ask) : '';
        world.session.run({
            ...xrFrame(), trackedAnchors: tracked, getPose: (space) => (space.pose ? {transform: space.pose} : null),
            createAnchor: (at) => {
                const made = handle(transform(at.position.x, at.position.y, at.position.z));
                tracked.add(made);
                return Promise.resolve(made);
            },
        });
        await tick();
        return said ? JSON.parse(said).anchors : null;
    };
    const ask = (verb, name, more) => ({do: verb, name, position: [0, 1, -2], rotation: [0, 0, 0, 1], id: '', ...more});
    assert.equal(await run(), null);  // nothing to tell
    assert.deepEqual((await run([ask('create', 'poster')])).map((a) => [a.name, a.state]), [['poster', 'pending']]);
    let now = await run();
    assert.deepEqual([now[0].state, now[0].position], ['tracked', [0, 1, -2]]);
    assert.equal(await run(), null);  // as before
    assert.equal(await run([ask('save', 'poster')]), null);  // told with the frame after the browser answered
    now = await run();
    assert.equal(now[0].saved, 'uuid-1');
    assert.equal(kept.size, 1);
    tracked.clear();
    now = await run();
    assert.deepEqual([now[0].state, now[0].position], ['lost', [0, 1, -2]]);

    // Loading: one it kept is found, one it did not is not, and removing forgets what it kept.
    await run([ask('load', 'poster', {id: 'uuid-1'}), ask('load', 'lamp', {id: 'uuid-9'})]);
    now = await run();
    assert.deepEqual(now.map((a) => [a.name, a.state]), [['poster', 'pending'], ['lamp', 'notFound']]);
    await run([ask('remove', 'poster', {id: 'uuid-1'}), ask('remove', 'lamp')]);
    assert.deepEqual(deleted, ['uuid-1']);
    assert.deepEqual(JSON.parse(said).anchors, []);

    // A session without the feature says why.
    world.session.enabledFeatures = [];
    now = await run([ask('create', 'other')]);
    assert.deepEqual([now[0].state, now[0].error], ['failed', 'this browser cannot make anchors']);
});

test('every anchor request is answered, also one that changes nothing', async () => {
    const world = makeWorld();
    world.env.win.XRRigidTransform = class { constructor(position, orientation) { Object.assign(this, {position, orientation}); } };
    await world.enter({optional: ['anchors']});
    const handle = (at) => ({
        anchorSpace: {pose: at}, delete() {},
        requestPersistentHandle: () => Promise.resolve('uuid-1'),
    });
    Object.assign(world.session, {
        enabledFeatures: ['anchors'],
        restorePersistentAnchor: () => Promise.reject(new Error('unknown')),
        deletePersistentAnchor: () => Promise.resolve(),
    });
    const tracked = new Set();
    let asks = '', last = {anchors: []};
    world.env['frame'] = (release) => {
        if (release) return;
        const said = world.page.anchors(asks);
        asks = '';
        if (said) last = JSON.parse(said);
    };
    const run = async (...ask) => {
        asks = ask.length ? JSON.stringify(ask) : '';
        for (let i = 0; i < 3; ++i) {
            world.session.run({
                ...xrFrame(), trackedAnchors: tracked, getPose: (space) => (space.pose ? {transform: space.pose} : null),
                createAnchor: (at) => {
                    const made = handle(transform(at.position.x, at.position.y, at.position.z));
                    tracked.add(made);
                    return Promise.resolve(made);
                },
            });
            await tick();
        }
        return last;
    };
    const ask = (verb, name, more) => ({do: verb, name, position: [0, 1, -2], rotation: [0, 0, 0, 1], id: '', ...more});
    const answers = (name) => last.anchors.find((a) => a.name === name).answers;

    await run(ask('create', 'door'));
    const made = answers('door').found;
    assert.ok(made > 0);
    await run(ask('create', 'door'));  // one that is tracked already
    assert.ok(answers('door').found > made);
    await run(ask('save', 'door'));
    const saved = answers('door').saved;
    await run(ask('save', 'door'));  // not moved since
    assert.ok(answers('door').saved > saved);

    await run(ask('load', 'lamp', {id: 'uuid-9'}));
    const missing = answers('lamp').notFound;
    await run(ask('load', 'lamp', {id: 'uuid-9'}));
    assert.ok(answers('lamp').notFound > missing);
    await run(ask('save', 'lamp'));
    const failed = answers('lamp').failed;
    await run(ask('save', 'lamp'));  // the same refusal again
    assert.ok(answers('lamp').failed > failed);

    await run(ask('remove', 'nothing'));
    assert.deepEqual(last.replies.map((r) => [r.name, r.removed]), [['nothing', true]]);

    for (let i = 2; i < 64; ++i) await run(ask('create', 'a' + i));
    assert.equal(last.anchors.length, 64);
    await run(ask('create', 'one more'));
    await run(ask('load', 'one more', {id: 'uuid-1'}));
    await run(ask('save', 'one more'));
    assert.equal(last.anchors.length, 64);
    assert.deepEqual(last.replies.slice(1).map((r) => [r.name, r.error]), [
        ['one more', 'there are already 64 anchors: remove one (game.xr.anchors.remove)'],
        ['one more', 'there are already 64 anchors: remove one (game.xr.anchors.remove)'],
        ['one more', 'only a tracked anchor can be saved'],
    ]);
    const numbers = last.replies.map((r) => r.number);
    assert.equal(new Set(numbers).size, numbers.length);
});

test('the depth and the light of a frame, where the browser gives them to the CPU', async () => {
    const world = makeWorld();
    await world.enter({optional: ['depth-sensing', 'light-estimation']});
    assert.deepEqual(world.log.requests[0].init.depthSensing, {
        usagePreference: ['cpu-optimized'],
        dataFormatPreference: ['luminance-alpha', 'float32'],
    });
    let probes = 0;
    Object.defineProperty(world.session, 'depthUsage', {value: 'cpu-optimized', writable: true, configurable: true});
    Object.assign(world.session, {
        enabledFeatures: ['depth-sensing', 'light-estimation'],
        requestLightProbe: () => { probes++; return Promise.resolve({probeSpace: {pose: transform(0, 0, 0)}}); },
    });
    // A picture bigger than what is sampled, whose distance tells where it was asked.
    const picture = (near) => ({width: 320, height: 2, getDepthInMeters: (x, y) => near + x + 10 * y});
    let got;
    world.env['frame'] = (release) => {
        if (release) return;
        const out = new Float32Array(2 + 2 * 160 * 160);
        const light = new Float64Array(13);
        got = {depth: world.page.depth(out), out, light: world.page.light(light), numbers: light};
    };
    const frame = {
        ...xrFrame(),
        getDepthInformation: (view) => picture(view.eye === 'right' ? 100 : 1),
        getLightEstimate: () => ({
            sphericalHarmonicsCoefficients: new Float32Array([1, 2, 3]),
            primaryLightDirection: {x: 0, y: 1, z: 0},
            primaryLightIntensity: {x: 4, y: 5, z: 6},
        }),
    };
    world.session.run(frame);
    assert.equal(got.depth, 2 + 2 * 160 * 2);
    assert.deepEqual([got.out[0], got.out[1]], [160, 2]);
    const near = (at, value) => assert.ok(Math.abs(got.out[at] - value) < 1e-4, `${got.out[at]} != ${value}`);
    near(2, 1 + 0.5 / 160 + 2.5);  // the left eye, first row
    near(2 + 160, 1 + 0.5 / 160 + 7.5);
    near(2 + 320, 100 + 0.5 / 160 + 2.5);  // the right eye
    assert.equal(got.light, 0, 'the probe is asked for first');
    await tick();
    world.session.run(frame);
    assert.equal(got.light, 13);
    assert.deepEqual(Array.from(got.numbers), [1, 2, 3, 0, 1, 0, 4, 5, 6, 0, 0, 0, 1]);
    assert.equal(probes, 1);

    // One picture for both views: read once, and both eyes have it.
    let asked = 0;
    world.session.run({...frame, getDepthInformation: (view) => (view.eye === 'right' ? null : {
        width: 320, height: 2, getDepthInMeters: (x, y) => { asked++; return 1 + x + 10 * y; },
    })});
    assert.equal(got.depth, 2 + 2 * 160 * 2);
    assert.equal(asked, 160 * 2);
    assert.deepEqual(Array.from(got.out.slice(2, 2 + 320)), Array.from(got.out.slice(2 + 320, 2 + 640)));

    world.session.depthUsage = 'gpu-optimized';
    world.session.run(frame);
    assert.equal(got.depth, 0);
    assert.equal(world.status().depthUsage, 'gpu-optimized');
});
