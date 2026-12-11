#!/usr/bin/env bash
# Playable ad smoke test (the `web-playable` job of ci.yml): makes a game from a template (2D, so it fits the playable profile),
# exports it with `factoria export --platform playable --player <the small web player>` and opens the page in headless Chrome
# until the player has rendered its first frames (platforms/web/smoke.mjs). The small player (preset web-playable, built with
# FA_PLAYER_PROFILE=playable) is what a playable ad carries; a `--platform web` export refuses it on purpose, so this is the
# check that it starts, which scripts/web-smoke.sh cannot make with it.
#
#   scripts/web-playable-smoke.sh <factoria> <small web player folder> [work dir (default build/web-playable-smoke)]
#
# What it checks:
#   - the export report: platform playable, one html page, `playable.player` is "playable" (the export took the small player and
#     not a full one), no script of another site (`externalScripts` empty) and the page is under the 64 MB default of
#     singleFileMaxMb (the real limits of the networks are the export's own checks, docs/exporting/EXPORTING_PLAYABLE.md);
#   - the page, served alone as index.html with no other file next to it (a request for anything else is a 404, which the smoke
#     reports as an error: the page fetches nothing), runs in headless Chrome without a console error or a page error until
#     "60 frames rendered" (the page starts the game by itself when there is no MRAID, and the engine's JavaScript, which the
#     Closure Compiler shrinks, runs);
#   - a script of the game ran (it logs "smoke playable: started"), and its call of playable.end("won") made the page show the end
#     card (#fa-end), which is the player's window.faPlayable call into the page's JavaScript.
#
# Needs Node 22+, Chrome/Chromium (or CHROME_BIN) and python3. Exit code 0 = the ad ran.
set -euo pipefail

factoria="${1:?usage: web-playable-smoke.sh <factoria> <small web player folder> [work dir]}"
player="${2:?usage: web-playable-smoke.sh <factoria> <small web player folder> [work dir]}"
work="${3:-build/web-playable-smoke}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

rm -rf "$work"; mkdir -p "$work"
"$factoria" new "$work/game" --template 2d-platformer --name "Playable Smoke"

# A script that logs when the game starts and ends the ad (the page then shows the end card) a few frames later.
cat > "$work/game/scripts/smoke_playable.js" <<'JS'
import { Behaviour, playable } from "factoria";

export default class SmokePlayable extends Behaviour {
  onStart() {
    this.frame = 0;
    console.log("smoke playable: started");
  }
  onUpdate() {
    this.frame++;
    if (this.frame !== 30) return;
    playable.end("won");
    console.log("smoke playable: ended");
  }
}
JS
python3 - "$work/game/scenes/main.scene.json" <<'PY'
import json, sys
path = sys.argv[1]
scene = json.load(open(path))
scene["entities"].append({"id": "smokePlayable", "components": {"Script": {"path": "scripts/smoke_playable.js"}}})
json.dump(scene, open(path, "w"), indent=2)
PY

"$factoria" export "$work/game" --platform playable --player "$player" --out "$work/export" --json > "$work/export-report.json"

# The report says which player the page carries; the page goes alone into its own folder as index.html.
mkdir -p "$work/page"
python3 - "$work/export-report.json" "$work/page/index.html" <<'PY'
import json, os, shutil, sys
report = json.load(open(sys.argv[1]))
assert report.get("platform") == "playable", f"the report's platform is {report.get('platform')!r}, not 'playable'"
ad = report["playable"]
assert ad["player"] == "playable", f"the page carries the {ad['player']!r} player: the export did not take the small one"
assert ad["package"] == "html", f"the package is {ad['package']!r}, not one html page"
assert ad["externalScripts"] == [], f"the page loads scripts from outside: {ad['externalScripts']}"
page = report["artifact"]
size = os.path.getsize(page)
assert size <= 64 * 1024 * 1024, f"the page is {size} bytes, over the 64 MB default of singleFileMaxMb"
print(f"playable: {os.path.basename(page)} {size / 1e6:.1f} MB, player {ad['player']}")
shutil.copyfile(page, sys.argv[2])
PY

# The determinism probe of web-smoke.sh uses 3D physics, which the small player does not have: it is not in this game.
node "$here/platforms/web/smoke.mjs" "$work/page" --timeout 90 --screenshot "$work/web-smoke.png" \
    --also "smoke playable: started" --also "smoke playable: ended" --visible fa-end 2>&1 | tee "$work/console.log"
exit "${PIPESTATUS[0]}"
