#!/usr/bin/env python3
"""Fails when something CI runs or the Android export ships is not pinned by content.

    python3 scripts/check-ci-pins.py [--root <repo>]

Offline, no dependency but Python 3 (it runs in the `lint` job before anything is installed). Three rules:

  1. Every `uses:` of .github/workflows/*.yml names its action by the full 40-hex commit and says the release in a
     comment: `uses: actions/checkout@<40 hex>  # v4.4.0`. A tag, a branch or a short SHA can be moved by whoever owns the
     action; a commit cannot. Local actions (`./...`) and `docker://` images are not checked.
  2. The Android export's Gradle (platforms/android/gradle/wrapper): `distributionSha256Sum` of the wrapper properties and
     the SHA-256 of gradle-wrapper.jar are the ones tools/ci/gradle-wrapper-pins.txt lists for the version and
     type (`-bin` or `-all`) of `distributionUrl` (the hashes Gradle publishes).
  3. A workflow that gets emsdk (the Emscripten SDK installer; any `git clone`, `fetch` or `pull` of it) fetches or
     checks out `EMSDK_COMMIT`, a full 40-hex commit named in its `env:` with the emsdk tag in a comment: a plain clone
     gives the tip of the repository, which anyone with push access to it can move.

The same rules are tested by tools/common/tests/ci_pins_test.cpp. docs/design/BUILDING_CI.md, "Pinned actions and downloads".
"""

import argparse
import hashlib
import re
import sys
from pathlib import Path

USES = re.compile(r"^\s*(?:-\s+)?uses:\s*(?P<ref>\S+)(?P<rest>.*)$")
PINNED = re.compile(r"^[A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+@[0-9a-f]{40}$")
VERSION_COMMENT = re.compile(r"^\s+#\s*v\d+(\.\d+)*\s*$")


def read_lines(path):
    # Text mode with universal newlines: a CRLF checkout reads the same as an LF one.
    with open(path, encoding="utf-8", newline=None) as f:
        return f.read().split("\n")


def check_uses(root):
    problems = []
    files = sorted((root / ".github" / "workflows").glob("*.y*ml"))
    if not files:
        problems.append(f"{root / '.github' / 'workflows'}: no workflow found")
    count = 0
    for path in files:
        for number, line in enumerate(read_lines(path), 1):
            if line.lstrip().startswith("#"):
                continue
            m = USES.match(line)
            if not m:
                continue
            ref = m.group("ref").strip("'\"")
            if ref.startswith("./") or ref.startswith("docker://"):
                continue
            count += 1
            where = f"{path.relative_to(root).as_posix()}:{number}"
            if not PINNED.match(ref):
                problems.append(
                    f"{where}: `uses: {ref}` is not pinned by commit. Write it as `<action>@<40-hex commit>  # v<release>`: "
                    "`gh api repos/<owner>/<repo>/git/ref/tags/<tag>` gives the commit (an annotated tag: "
                    "`gh api repos/<owner>/<repo>/git/tags/<sha>`, field object.sha)"
                )
            elif not VERSION_COMMENT.match(m.group("rest")):
                problems.append(f"{where}: `uses: {ref}` has no version comment: add `  # v<release>` after the commit")
    return problems, count


def check_gradle(root):
    problems = []
    pins_file = root / "tools" / "ci" / "gradle-wrapper-pins.txt"
    wrapper = root / "platforms" / "android" / "gradle" / "wrapper"
    props_file = wrapper / "gradle-wrapper.properties"
    jar_file = wrapper / "gradle-wrapper.jar"
    for f in (pins_file, props_file, jar_file):
        if not f.is_file():
            return [f"{f.relative_to(root).as_posix()}: missing"]
    pins = {}
    for line in read_lines(pins_file):
        line = line.strip()
        if line and not line.startswith("#"):
            parts = line.split()
            if len(parts) != 4 or parts[1] not in ("bin", "all"):
                problems.append(
                    f"{pins_file.relative_to(root).as_posix()}: `{line}` is not "
                    "`<version> <bin|all> <distribution zip sha256> <wrapper jar sha256>`"
                )
            else:
                pins[(parts[0], parts[1])] = parts[2:]
    props = {}
    for line in read_lines(props_file):
        if "=" in line and not line.lstrip().startswith("#"):
            key, value = line.split("=", 1)
            props[key.strip()] = value.strip().replace("\\:", ":")
    m = re.search(r"gradle-([0-9][0-9.]*)-(bin|all)\.zip$", props.get("distributionUrl", ""))
    if not m:
        return problems + [
            f"{props_file.relative_to(root).as_posix()}: distributionUrl names no gradle-<version>-bin.zip "
            "or gradle-<version>-all.zip"
        ]
    version, kind = m.group(1), m.group(2)
    if (version, kind) not in pins:
        return problems + [
            f"tools/ci/gradle-wrapper-pins.txt: no line for gradle-{version}-{kind}.zip (distributionUrl of the wrapper)"
        ]
    dist_sha, jar_sha = pins[(version, kind)]
    if props.get("distributionSha256Sum", "").lower() != dist_sha:
        problems.append(
            f"{props_file.relative_to(root).as_posix()}: distributionSha256Sum is not the published hash of "
            f"gradle-{version}-{kind}.zip ({dist_sha})"
        )
    actual = hashlib.sha256(jar_file.read_bytes()).hexdigest()
    if actual != jar_sha:
        problems.append(
            f"{jar_file.relative_to(root).as_posix()}: SHA-256 {actual} is not the published one of Gradle {version}'s "
            f"wrapper jar ({jar_sha}). Take the jar from the gradle/gradle repository at tag v{version}"
        )
    return problems


def check_emsdk(root):
    problems = []
    for path in sorted((root / ".github" / "workflows").glob("*.y*ml")):
        lines = [line for line in read_lines(path) if not line.lstrip().startswith("#")]
        # Any way to get emsdk: a clone or a fetch of emscripten-core/emsdk (the SDK installer is a git repository).
        gets = [n for n, line in enumerate(lines, 1)
                if re.search(r"\bgit\b.*\b(clone|fetch|pull)\b", line) and "emscripten-core/emsdk" in line]
        if not gets:
            continue
        where = path.relative_to(root).as_posix()
        if not any(re.match(r"^\s+EMSDK_COMMIT:\s*[0-9a-f]{40}\s*(#.*)?$", line) for line in lines):
            problems.append(
                f"{where}: it gets emsdk but has no `EMSDK_COMMIT: <40-hex commit>  # tag <version>` in an `env:`: "
                "`gh api repos/emscripten-core/emsdk/git/ref/tags/<EMSDK_VERSION>` gives the commit"
            )
        # The pinned commit is what is fetched (`fetch --depth 1 <url> "$EMSDK_COMMIT"`) or what is checked out.
        if not any(re.search(r"\b(fetch|checkout)\b.*\$\{?EMSDK_COMMIT\b", line) for line in lines):
            problems.append(
                f"{where}: it gets emsdk but never fetches or checks out the commit: "
                '`git -C ~/emsdk fetch --depth 1 https://github.com/emscripten-core/emsdk "$EMSDK_COMMIT"`'
            )
    return problems


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    root = Path(ap.parse_args().root)
    problems, count = check_uses(root)
    problems += check_gradle(root)
    problems += check_emsdk(root)
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1
    print(
        f"ok: {count} `uses:` pinned by commit with a version comment; "
        "the Gradle wrapper matches its published hashes; emsdk is fetched at its commit"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
