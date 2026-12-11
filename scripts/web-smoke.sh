#!/usr/bin/env bash
# Web export smoke test (the `web` job of ci.yml and ci-local.sh): makes a game from a template, exports it with
# `factoria export --platform web`, checks the zip as itch.io takes it (index.html at the root, at most 1000 files, 500 MB)
# and opens the export in headless Chrome until the player has rendered its first frames (platforms/web/smoke.mjs). The game
# gets a TextField and a script that logs what it holds; the smoke then types "hello" into the page with real key events and
# waits for that log line: the web player takes typed text from the keypress events of the window (docs/TEXT.md).
#
#   scripts/web-smoke.sh <factoria> <web player folder> [work dir (default build/web-smoke)]
#
# The game also opens a WebSocket to a local echo server (platforms/web/ws-echo.mjs, started here) and one to a port nobody
# listens on, and logs what the browser's WebSocket client did ("smoke ws: ..."); the smoke waits for those lines.
# The game also seals a save with a rollback counter ({encrypt: true, rollback: true}), which needs the browser's secret store
# (WebCrypto keys and counters in IndexedDB, engine/platform/src/secret_store_web.cpp): it logs "smoke secret: ok <n>" once the
# store has answered twice (the counter is made, then raised). A build whose Closure Compiler renamed the keys of the JSON the
# store's JavaScript and C++ exchange fails here with "smoke secret: failed ...".
# The game also runs tools/cli/tests/determinism_probe.js (M91.3); its "FA_DET_HASH ..." console line (Math, 2D and 3D physics, nav)
# must carry the hashes of tools/cli/tests/determinism_expected.txt, the committed values every desktop CI job compares with (scripts/det-hash-check.sh).
#
# Needs Node 22+, Chrome/Chromium (or CHROME_BIN) and python3. Exit code 0 = the game ran.
set -euo pipefail

factoria="${1:?usage: web-smoke.sh <factoria> <web player folder> [work dir]}"
player="${2:?usage: web-smoke.sh <factoria> <web player folder> [work dir]}"
work="${3:-build/web-smoke}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

rm -rf "$work"; mkdir -p "$work"
"$factoria" new "$work/game" --template 2d-platformer --name "Web Smoke"

# A name field with the focus, and a script that logs every edit: "smoke text: <what the field holds>".
cat > "$work/game/scripts/smoke_text.js" <<'JS'
import { Behaviour, ui } from "factoria";

export default class SmokeText extends Behaviour {
  onStart() {
    ui.on("change", "smoke_name", (e) => console.log("smoke text: " + e.value));
  }
}
JS
python3 - "$work/game/scenes/main.scene.json" <<'PY'
import json, sys
path = sys.argv[1]
scene = json.load(open(path))
scene["entities"].append({"id": "smoke_name", "components": {
    "TextField": {"size": [300, 48], "anchor": [0.5, 0.0], "pivot": [0.5, 0.0], "layer": 500, "autoFocus": True},
    "Script": {"path": "scripts/smoke_text.js"}}})
scene["entities"].append({"id": "detProbe", "name": "Determinism probe", "components": {"Script": {"path": "scripts/determinism_probe.js"}}})
json.dump(scene, open(path, "w"), indent=2)
PY

# The browser's WebSocket (engine/platform/src/websocket_web.cpp): a local echo server (platforms/web/ws-echo.mjs), and a script
# that connects with a subprotocol, sends a text and a binary message, reads both echoes and closes with 3001. It logs
# "smoke ws: ..." lines that the smoke waits for. A second connection goes to a port that nothing listens on: the page gets an
# error and then a close 1006 that is not clean ("smoke ws: closed port ...").
free_port() { python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])'; }
# Two different ports: the dead one must not be the echo server's.
wsport="$(free_port)"
deadport="$(free_port)"
while [ "$deadport" = "$wsport" ]; do deadport="$(free_port)"; done
cat > "$work/game/scripts/smoke_ws.js" <<JS
import { Behaviour, websocket } from "factoria";

export default class SmokeWs extends Behaviour {
  onStart() {
    const ws = websocket.connect("ws://127.0.0.1:$wsport/", { protocols: ["smoke.v1", "smoke.v2"] });
    ws.on("open", (e) => {
      console.log("smoke ws: open " + e.protocol);
      ws.send("hello");
      ws.send(new Uint8Array([1, 2, 3]));
    });
    ws.on("message", (e) => {
      if (!e.binary) { console.log("smoke ws: text " + e.data); return; }
      console.log("smoke ws: binary " + Array.from(new Uint8Array(e.data)).join(","));
      ws.close(3001, "done");
    });
    ws.on("error", (e) => console.log("smoke ws: error " + e.message));
    ws.on("close", (e) => console.log("smoke ws: close " + e.code + " " + e.wasClean));
    const dead = websocket.connect("ws://127.0.0.1:$deadport/");
    dead.on("error", () => console.log("smoke ws: closed port error"));
    dead.on("close", (e) => console.log("smoke ws: closed port close " + e.code + " " + e.wasClean));
  }
}
JS
# The secret store (engine/platform/src/secret_store_web.cpp): a save sealed with a rollback counter. The first write of a name
# answers "unavailable" while the browser makes the counter, so the script asks again every few frames. The second write raises
# the counter (a readwrite transaction of the store). It logs what storage.get returns, so a store that answers wrong is seen.
cat > "$work/game/scripts/smoke_secret.js" <<'JS'
import { Behaviour, storage } from "factoria";

export default class SmokeSecret extends Behaviour {
  onStart() {
    this.frame = 0;
    this.step = 0;
    this.last = "";
  }
  onUpdate() {
    this.frame++;
    if (this.step >= 2 || this.frame % 10 !== 0) return;
    if (this.frame > 1500) {
      this.step = 2;
      console.log("smoke secret: failed " + this.last);
      return;
    }
    try {
      storage.set("smoke_sealed", { n: this.step + 7 }, { encrypt: true, rollback: true });
    } catch (e) {
      this.last = String(e && e.message ? e.message : e);
      return;
    }
    const got = storage.get("smoke_sealed");
    if (!got || got.n !== this.step + 7) {
      this.step = 2;
      console.log("smoke secret: failed read back " + JSON.stringify(got));
      return;
    }
    console.log("smoke secret: step " + this.step + " ok " + got.n);
    this.step++;
    if (this.step === 2) console.log("smoke secret: ok " + got.n);
  }
}
JS
python3 - "$work/game" <<'PY'
import json, sys
game = sys.argv[1]
project = json.load(open(game + "/factoria.json"))
project["network"] = {"hosts": ["127.0.0.1"], "purpose": "The web smoke test talks to a local echo server."}
project["storage"] = {"encryptionSecret": "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"}
json.dump(project, open(game + "/factoria.json", "w"), indent=2)
scene_path = game + "/scenes/main.scene.json"
scene = json.load(open(scene_path))
scene["entities"].append({"id": "smokeWs", "components": {"Script": {"path": "scripts/smoke_ws.js"}}})
scene["entities"].append({"id": "smokeSecret", "components": {"Script": {"path": "scripts/smoke_secret.js"}}})
json.dump(scene, open(scene_path, "w"), indent=2)
PY
node "$here/platforms/web/ws-echo.mjs" "$wsport" > "$work/ws-echo.log" 2>&1 &
echo_pid=$!
trap 'kill "$echo_pid" 2>/dev/null || true' EXIT
# The echo server must be listening before the game runs: a server that did not start (no Node, the port taken) says why here
# and not as a missing "smoke ws:" line a minute later.
for _ in $(seq 1 100); do
    grep -q "ws-echo listening" "$work/ws-echo.log" && break
    kill -0 "$echo_pid" 2>/dev/null || break
    sleep 0.1
done
if ! grep -q "ws-echo listening" "$work/ws-echo.log"; then
    echo "FAIL: the WebSocket echo server did not start:"
    cat "$work/ws-echo.log"
    exit 1
fi
cp "$here/tools/cli/tests/determinism_probe.js" "$work/game/scripts/determinism_probe.js"
"$factoria" export "$work/game" --platform web --player "$player" --out "$work/export"

dir="$(find "$work/export" -maxdepth 1 -type d -name '*-web' | head -n 1)"
zip="$(find "$work/export" -maxdepth 1 -type f -name '*-web.zip' | head -n 1)"
test -n "$dir" && test -n "$zip" || { echo "FAIL: the export has no <slug>-web folder and zip"; exit 1; }

python3 - "$zip" <<'PY'
import sys, zipfile
z = zipfile.ZipFile(sys.argv[1])
names = z.namelist()
size = sum(i.file_size for i in z.infolist())
print(f"zip: {len(names)} files, {size / 1e6:.1f} MB unpacked")
assert "index.html" in names, "index.html is not at the root of the zip"
assert len(names) <= 1000, "itch.io takes at most 1000 files"
assert size <= 500 * 1000 * 1000, "itch.io takes at most 500 MB"
assert z.testzip() is None, "the zip is corrupt"
PY

# --also: the run only passes once the probe's line was in the console too (it comes after 60 fixed steps). The console is kept in a
# log so the hashes can be compared.
set +e
node "$here/platforms/web/smoke.mjs" "$dir" --timeout 90 --screenshot "$work/web-smoke.png" \
    --type hello --expect "smoke text: " --also "FA_DET_HASH " --also "smoke ws: open smoke.v1" --also "smoke ws: text hello" \
    --also "smoke ws: binary 1,2,3" --also "smoke ws: close 3001 true" \
    --also "smoke secret: ok 8" --also "smoke ws: closed port error" --also "smoke ws: closed port close 1006 false" \
    --allow-log "WebSocket connection to 'ws://127.0.0.1:$deadport/' failed" 2>&1 | tee "$work/console.log"
smoke_status="${PIPESTATUS[0]}"
set -e
"$here/scripts/det-hash-check.sh" "$work/console.log" || smoke_status=1
exit "$smoke_status"
