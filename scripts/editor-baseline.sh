#!/usr/bin/env bash
# Measures the editor's window (Linux, macOS; Windows: editor-baseline.ps1) and writes the numbers as JSON: the time
# from the start of the program to its first frame, the processor time of an idle editor over 30 s with an empty scene
# and with an example game open, frames a second and milliseconds a frame in that time (and why those frames ran),
# resident memory after a minute and the size of the editor's program. See docs/design/TOOLUI_BASELINE.md.
#
#   scripts/editor-baseline.sh [--factoria PATH] [--example NAME] [--out FILE] [--input [--entities N]]
#
# --input measures input latency instead: the editor gives its own window pointer and wheel events (the pointer over a
# panel, a splitter dragged, a tab moved, the Hierarchy scrolled) and times each to the submitted frame, with an empty
# scene, with the example game and with a scene of N entities (100000). Milliseconds as median, 99th percentile and worst.
#
# Without --factoria it builds factoria in Release into build/editor-baseline. It opens editor windows (about five
# minutes in all) with a HOME of its own, so no settings of the user are read or written. Without a display that draws
# (asleep, locked, no X server) the window numbers are null and only the program's size and start-up are measured.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
FACTORIA=""
EXAMPLE=sky-hopper
INPUT=0
ENTITIES=100000
OUT="$ROOT/build/editor-baseline.json"
while [ $# -gt 0 ]; do
    case "$1" in
        --factoria) FACTORIA=$2; shift 2 ;;
        --example) EXAMPLE=$2; shift 2 ;;
        --out) OUT=$2; shift 2 ;;
        --input) INPUT=1; shift ;;
        --entities) ENTITIES=$2; shift 2 ;;
        *) echo "usage: scripts/editor-baseline.sh [--factoria PATH] [--example NAME] [--out FILE]" \
               "[--input [--entities N]]" >&2; exit 2 ;;
    esac
done
[ -d "$ROOT/examples/$EXAMPLE" ] || { echo "editor-baseline: no examples/$EXAMPLE" >&2; exit 2; }

if [ -z "$FACTORIA" ]; then
    BUILD="$ROOT/build/editor-baseline"
    cmake -S "$ROOT" -B "$BUILD" -G Ninja -DCMAKE_BUILD_TYPE=Release -DFA_BUILD_TESTS=OFF
    cmake --build "$BUILD" --target factoria
    FACTORIA="$BUILD/tools/cli/factoria"
fi
[ -x "$FACTORIA" ] || { echo "editor-baseline: $FACTORIA is not a program" >&2; exit 2; }
mkdir -p "$(dirname "$OUT")"

exec python3 -I - "$FACTORIA" "$ROOT/examples/$EXAMPLE" "$OUT" "$INPUT" "$ENTITIES" <<'PY'
import json, os, platform, shutil, statistics, subprocess, sys, tempfile, time

factoria, example, out = os.path.abspath(sys.argv[1]), sys.argv[2], sys.argv[3]
input_only, entities = sys.argv[4] == "1", int(sys.argv[5])
work = tempfile.mkdtemp(prefix="fa-editor-baseline-")
home = os.path.join(work, "home")
os.makedirs(home)
env = dict(os.environ, HOME=home)
for name in ("FA_EDITOR_AUTOTEST", "XDG_CONFIG_HOME", "XDG_DATA_HOME", "XDG_CACHE_HOME"):
    env.pop(name, None)


def now_ms():
    return int(time.time() * 1000)


def cpu_seconds(pid):
    """Processor time the process has used so far."""
    if os.path.exists(f"/proc/{pid}/stat"):
        with open(f"/proc/{pid}/stat", "rb") as f:
            fields = f.read().rsplit(b")", 1)[1].split()
        return (int(fields[11]) + int(fields[12])) / os.sysconf("SC_CLK_TCK")
    text = subprocess.check_output(["ps", "-o", "cputime=", "-p", str(pid)], text=True).strip()
    days, _, text = text.rpartition("-")
    total = 0.0
    for part in text.split(":"):
        total = total * 60 + float(part)
    return total + 86400 * int(days or 0)


def resident_mb(pid):
    kb = int(subprocess.check_output(["ps", "-o", "rss=", "-p", str(pid)], text=True).strip())
    return round(kb / 1024.0, 1)


def footprint_mb(pid):
    """macOS: the memory charged to the process, its compressed pages included; ps counts only what is resident, which
    changes with the pressure on the machine. None elsewhere."""
    if platform.system() != "Darwin":
        return None
    text = subprocess.check_output(["top", "-l", "1", "-pid", str(pid), "-stats", "mem"], text=True).split()[-1]
    number = text.rstrip("+-")
    scale = {"B": 1.0 / (1024 * 1024), "K": 1.0 / 1024, "M": 1.0, "G": 1024.0}.get(number[-1:])
    return round(float(number[:-1]) * scale, 1) if scale else None


def snapshot(path):
    """The editor's probe file (FA_EDITOR_PROBE); None before the first frame. It is rewritten while we read."""
    for _ in range(20):
        try:
            with open(path, encoding="utf-8") as f:
                return json.load(f)
        except FileNotFoundError:
            return None
        except ValueError:
            time.sleep(0.01)
    return None


class Editor:
    def __init__(self, project, tag, **more):
        self.probe = os.path.join(work, tag + ".probe.json")
        self.log = open(os.path.join(work, tag + ".log"), "wb")
        self.launched = now_ms()
        self.process = subprocess.Popen([factoria, "editor", project],
                                        env=dict(env, FA_EDITOR_PROBE=self.probe, **more),
                                        stdout=self.log, stderr=subprocess.STDOUT, cwd=work)

    def first_frame(self, limit=60.0):
        end = time.time() + limit
        while time.time() < end and self.process.poll() is None:
            state = snapshot(self.probe)
            if state:
                return state
            time.sleep(0.05)
        return None

    def stop(self):
        if self.process.poll() is None:
            self.process.terminate()
            try:
                self.process.wait(10)
            except subprocess.TimeoutExpired:
                self.process.kill()
                self.process.wait()
        self.log.close()


def project(name):
    path = os.path.join(work, name)
    if name == "empty":
        subprocess.run([factoria, "new", path, "--template", "2d-empty"], env=env, check=True,
                       stdout=subprocess.DEVNULL)
    else:
        shutil.copytree(example, path)
    return path


def measure(name, path):
    editor = Editor(path, name)
    try:
        if not editor.first_frame():
            return {"name": name, "note": "no frame in 60 s (the display is asleep or locked, or there is none)"}
        time.sleep(30)  # the project opens, imports and thumbnails finish
        cpu0, wall0, state0 = cpu_seconds(editor.process.pid), time.time(), snapshot(editor.probe)
        time.sleep(30)
        cpu1, wall1, state1 = cpu_seconds(editor.process.pid), time.time(), snapshot(editor.probe)
        rss = resident_mb(editor.process.pid)  # a minute after the first frame
        footprint = footprint_mb(editor.process.pid)
        frames = state1["frames"] - state0["frames"]
        spent = state1["frameMsTotal"] - state0["frameMsTotal"]
        def more(key):  # what was counted during the measured time, by who
            before = state0.get(key, {})
            return {k: v - before.get(k, 0) for k, v in state1.get(key, {}).items() if v > before.get(k, 0)}

        return {
            "name": name,
            "cpuPercent": round((cpu1 - cpu0) / (wall1 - wall0) * 100, 1),
            "framesPerSecond": round(frames / (wall1 - wall0), 1),
            "frameMs": round(spent / frames, 2) if frames else None,
            "causes": more("causes"),
            "wakes": more("wakes"),
            "residentMB": rss,
            "footprintMB": footprint,
            "onDemand": state1["onDemand"],
            "hidden": state0["hidden"] or state1["hidden"],
            "width": state1["width"],
            "height": state1["height"],
            "dpiScale": state1["dpiScale"],
        }
    finally:
        editor.stop()


def large_project():
    path = os.path.join(work, "large")
    subprocess.run([factoria, "new", path, "--template", "2d-empty"], env=env, check=True, stdout=subprocess.DEVNULL)
    scene = os.path.join(path, "scenes", "main.scene.json")
    with open(scene, encoding="utf-8") as f:
        data = json.load(f)
    data["entities"] += [{"id": f"e{i}", "name": f"Entity {i}",
                          "components": {"Transform": {"position": [i % 500, i // 500, 0]}}}
                         for i in range(entities)]
    with open(scene, "w", encoding="utf-8") as f:
        json.dump(data, f)
    return path


def measure_input(name, path):
    """The editor feeds itself the events; we wait until it says it is done."""
    editor = Editor(path, name, FA_EDITOR_PROBE_INPUT="15")
    try:
        if not editor.first_frame(180.0):
            return {"name": name, "note": "no frame in 180 s (the display is asleep or locked, or there is none)"}
        end = time.time() + 1800
        state = None
        while time.time() < end and editor.process.poll() is None:
            time.sleep(1)
            state = snapshot(editor.probe) or state
            if state and state.get("input", {}).get("done"):
                return {"name": name, "scenarios": state["input"]["scenarios"], "hidden": state["hidden"],
                        "width": state["width"], "height": state["height"], "dpiScale": state["dpiScale"]}
        return {"name": name, "note": "the events were not all drawn (the editor ended, or no frame for half an hour)"}
    finally:
        editor.stop()


def program_size():
    size = {"bytes": os.path.getsize(factoria)}
    copy = os.path.join(work, "stripped")
    if subprocess.run(["strip", "-o", copy, factoria], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0:
        size["strippedBytes"] = os.path.getsize(copy)
    return size


result = {
    "date": time.strftime("%Y-%m-%d %H:%M"),
    "system": f"{platform.system()} {platform.release()} {platform.machine()}",
    "cpus": os.cpu_count(),
    "program": program_size(),
}
try:
    subprocess.check_output([factoria, "version"], env=env)  # a just built program is checked by the system once
    started = time.time()
    result["version"] = subprocess.check_output([factoria, "version"], env=env, text=True).strip()[:200]
    result["programStartMs"] = round((time.time() - started) * 1000)
    empty = project("empty")
    if input_only:
        result["entities"] = entities
        result["input"] = [measure_input("empty", empty), measure_input("example", project("example")),
                           measure_input("large", large_project())]
        result["example"] = os.path.basename(example)
    starts = []
    for i in range(0 if input_only else 4):  # the first one warms the system's caches and is not counted
        editor = Editor(empty, f"start{i}")
        try:
            state = editor.first_frame()
        finally:
            editor.stop()
        if not state:
            break
        if i:
            starts.append(state["firstFrameUnixMs"] - editor.launched)
    if not input_only:
        result["firstFrameMs"] = {"runs": starts, "median": statistics.median(starts)} if starts else None
    if input_only:
        pass
    elif starts:
        result["scenes"] = [measure("empty", empty), measure("example", project("example"))]
        result["example"] = os.path.basename(example)
    else:
        result["scenes"] = None
        result["note"] = "no window drew a frame: the display is asleep or locked, or there is none"
finally:
    with open(out, "w", encoding="utf-8") as f:
        json.dump(result, f, indent=2)
        f.write("\n")
    shutil.rmtree(work, ignore_errors=True)
print(json.dumps(result, indent=2))
print(f"editor-baseline: written to {out}")
PY
