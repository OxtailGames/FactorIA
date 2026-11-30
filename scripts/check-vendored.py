#!/usr/bin/env python3
"""Check the vendored libraries of external/ against external/VERSIONS.md and against OSV.

Usage:
    python3 -I scripts/check-vendored.py [--offline] [--fail-on-vulns] [--only NAME ...] [--json]

With --json, stdout holds only the JSON document; every other line (progress, findings, the summary) goes to stderr.

What it does, per row of the "Provenance and integrity" table of external/VERSIONS.md:

  1. Tree check (offline): `git rev-parse HEAD:external/<folder>` (the folder as committed; with --worktree the
     working tree's folder instead, `git write-tree` of a temporary index) against the recorded tree id. A difference
     means the vendored copy was edited or updated without its row: change both in the same commit.
  2. Vulnerabilities (network): asks https://api.osv.dev/v1/query for the upstream commit of the row (and, when the
     row names an OSV package such as `npm:acorn@8.15.0`, for that package too), and prints every published
     vulnerability with its id, summary, severity and the versions that fix it. Only library names, versions and
     commit hashes leave this machine; nothing of the repository does. OSV matches a commit against the version
     ranges of its records, so a library with no record gives an empty answer, which is not a proof of safety.

Exit status: 0 all trees match (and, with --fail-on-vulns, no vulnerability was found); 1 a tree differs or a row
and a folder do not match; 2 vulnerabilities found and --fail-on-vulns given; 3 the table could not be read or git
failed. No network (or OSV unreachable) is reported per library and is not a failure unless --fail-on-vulns is
given (then the library counts as unchecked and the exit status is 2). When a later page of an answer fails, the
vulnerabilities of the pages already read are kept, a line says the list may be incomplete, and `incomplete` of the JSON
names the library (--fail-on-vulns exits 2 for it too). --offline skips step 2 altogether.

Standard library only; run it at every version bump (docs/design/BUILDING_RELEASE.md, "Vendored libraries").
"""
import argparse
import json
import re
import subprocess
import sys
import tempfile
import os
import urllib.error
import urllib.request

OSV_URL = "https://api.osv.dev/v1/query"
MAX_PAGES = 20  # pages of one answer followed through next_page_token (a safety net far above any real answer)
SHA = re.compile(r"^[0-9a-f]{40}$")


def repo_root():
    here = os.path.dirname(os.path.abspath(__file__))
    return os.path.dirname(here)


def git(root, *args, env=None):
    r = subprocess.run(["git", "-C", root, *args], capture_output=True, text=True, env=env)
    if r.returncode != 0:
        raise RuntimeError("git %s failed: %s" % (" ".join(args), r.stderr.strip()))
    return r.stdout.strip()


def read_rows(root):
    path = os.path.join(root, "external", "VERSIONS.md")
    with open(path, encoding="utf-8", newline="") as f:
        text = f.read().replace("\r\n", "\n")
    head = text.find("## Provenance and integrity")
    if head < 0:
        raise RuntimeError(path + ': no "## Provenance and integrity" table')
    rows = []
    for line in text[head:].split("\n"):
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) < 5 or not cells[0].startswith("`"):
            continue
        rows.append({"folder": cells[0].strip("`"), "repo": cells[1], "commit": cells[2].strip("`"),
                     "tree": cells[3].strip("`"), "package": cells[4].strip("`")})
    if not rows:
        raise RuntimeError(path + ": the provenance table has no rows")
    return rows


def worktree_tree_id(root, folder):
    # The folder as it is on disk: add it to a throw-away index and write the tree (never touches the real index).
    with tempfile.TemporaryDirectory() as tmp:
        env = dict(os.environ, GIT_INDEX_FILE=os.path.join(tmp, "index"))
        git(root, "add", "-A", "--", "external/" + folder, env=env)
        whole = git(root, "write-tree", env=env)
        return git(root, "rev-parse", whole + ":external/" + folder)


def osv_query(body, log=None):
    """All vulnerabilities of one query, following next_page_token until there is none (at most MAX_PAGES pages).

    A request that fails after the first page keeps the vulnerabilities of the pages already read and says (through
    `log`) that the list may be incomplete; a failing first page raises, as the caller reports "no answer"."""
    vulns = []
    for _ in range(MAX_PAGES):
        req = urllib.request.Request(OSV_URL, data=json.dumps(body).encode(), method="POST",
                                     headers={"Content-Type": "application/json", "User-Agent": "factoria-check-vendored"})
        try:
            with urllib.request.urlopen(req, timeout=30) as resp:
                answer = json.loads(resp.read().decode())
        except (urllib.error.URLError, OSError, ValueError) as e:
            if "page_token" not in body:
                raise  # the first page: no answer at all
            if log:
                log("check-vendored: OSV did not answer a later page (%s); the list of vulnerabilities may be incomplete"
                    % getattr(e, "reason", e))
            return vulns
        vulns += answer.get("vulns", [])
        token = answer.get("next_page_token")
        if not token:
            return vulns
        body = dict(body, page_token=token)
    if log:
        log("check-vendored: OSV still had more pages after %d; the list is cut there" % MAX_PAGES)
    return vulns


def queries_for(row):
    qs = [{"commit": row["commit"]}]
    m = re.match(r"^([A-Za-z0-9.+-]+):(.+)@(.+)$", row["package"])
    if m:
        eco = {"npm": "npm", "pypi": "PyPI", "crates": "crates.io", "go": "Go", "nuget": "NuGet"}.get(m[1].lower(), m[1])
        qs.append({"package": {"name": m[2], "ecosystem": eco}, "version": m[3]})
    return qs


def fixed_versions(vuln):
    out = []
    for aff in vuln.get("affected", []):
        for rng in aff.get("ranges", []):
            for ev in rng.get("events", []):
                if "fixed" in ev and ev["fixed"] not in out:
                    out.append(ev["fixed"])
    return out


def severity(vuln):
    sev = vuln.get("database_specific", {}).get("severity")
    if sev:
        return str(sev)
    for s in vuln.get("severity", []):
        return "%s %s" % (s.get("type", ""), s.get("score", ""))
    return "unknown"


def main():
    # A non-ASCII OSV summary must not raise UnicodeEncodeError on a cp1252 console.
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(errors="replace")
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--offline", action="store_true", help="only the tree check; no network")
    ap.add_argument("--fail-on-vulns", action="store_true", help="exit 2 when a vulnerability is found or a library could not be queried")
    ap.add_argument("--worktree", action="store_true", help="compare the folders on disk, not the committed ones")
    ap.add_argument("--only", nargs="+", metavar="FOLDER", help="check only these folders of external/")
    ap.add_argument("--json", action="store_true", help="print the result as JSON instead of text")
    args = ap.parse_args()
    out = sys.stderr if args.json else sys.stdout  # with --json stdout carries only the JSON document

    def say(*a):
        print(*a, file=out)

    root = repo_root()
    try:
        rows = read_rows(root)
        git(root, "rev-parse", "--git-dir")
    except (RuntimeError, OSError) as e:
        print("check-vendored: %s" % e, file=sys.stderr)
        return 3

    folders = sorted(d for d in os.listdir(os.path.join(root, "external")) if os.path.isdir(os.path.join(root, "external", d)))
    problems = 0
    report = {"trees": [], "vulnerabilities": {}, "unchecked": [], "incomplete": []}
    names = {r["folder"] for r in rows}
    for f in folders:
        if f not in names:
            say("MISSING ROW  external/%s/ has no row in external/VERSIONS.md (add one: docs/design/BUILDING_RELEASE.md, \"Vendored libraries\")" % f)
            problems += 1
    for r in rows:
        if r["folder"] not in folders:
            say("STALE ROW    external/VERSIONS.md names `%s`, but external/%s/ does not exist" % (r["folder"], r["folder"]))
            problems += 1

    selected = [r for r in rows if r["folder"] in folders and (not args.only or r["folder"] in args.only)]
    for r in selected:
        try:
            now = worktree_tree_id(root, r["folder"]) if args.worktree else git(root, "rev-parse", "HEAD:external/" + r["folder"])
        except RuntimeError as e:
            print("check-vendored: %s" % e, file=sys.stderr)
            return 3
        ok = now == r["tree"]
        report["trees"].append({"folder": r["folder"], "recorded": r["tree"], "current": now, "match": ok})
        if not ok:
            problems += 1
            say("TREE DIFFERS external/%s: recorded %s, now %s\n             the copy was edited or updated without its row: put the new tree id (and, for an update, the version, upstream commit and OSV package) in external/VERSIONS.md in the same commit" % (r["folder"], r["tree"], now))
        elif not args.json:
            say("tree ok      external/%s %s" % (r["folder"], now))

    vulns_found = 0
    if not args.offline:
        say("\nAsking %s (library names, versions and commit hashes only)..." % OSV_URL)
        for r in selected:
            if not SHA.match(r["commit"]):
                continue
            found = {}
            cut = []

            def say_cut(message, folder=r["folder"]):
                say(message)
                cut.append(folder)  # a page was missing: the list below may be incomplete

            try:
                for q in queries_for(r):
                    for v in osv_query(q, say_cut):
                        found[v["id"]] = v
            except (urllib.error.URLError, OSError, ValueError) as e:
                reason = getattr(e, "reason", e)
                say("no answer    %s: %s (no network? run again later, or --offline for the tree check only)" % (r["folder"], reason))
                report["unchecked"].append(r["folder"])
                continue
            report["vulnerabilities"][r["folder"]] = sorted(found)
            if cut:
                report["incomplete"].append(r["folder"])
            if not found:
                say("no records   %s (%s)" % (r["folder"], r["commit"][:12]))
                continue
            vulns_found += len(found)
            say("VULNERABLE   %s (%s): %d published" % (r["folder"], r["commit"][:12], len(found)))
            for vid in sorted(found):
                v = found[vid]
                fx = fixed_versions(v)
                aliases = [a for a in v.get("aliases", []) if a != vid][:3]
                say("    %s%s  [%s]" % (vid, " (%s)" % ", ".join(aliases) if aliases else "", severity(v)))
                say("        %s" % (v.get("summary") or (v.get("details") or "").split("\n")[0][:160]))
                say("        fixed in: %s" % (", ".join(fx) if fx else "no fixed version published"))
        say("\n%d vulnerabilit%s published for the vendored commits; %d librar%s not queried." % (
            vulns_found, "y" if vulns_found == 1 else "ies", len(report["unchecked"]), "y" if len(report["unchecked"]) == 1 else "ies"))
        say("OSV matches a commit against the version ranges of its records: no record is not a proof of safety.")

    if args.json:
        print(json.dumps(report, indent=2))
    if problems:
        say("\n%d problem%s with external/VERSIONS.md." % (problems, "" if problems == 1 else "s"))
        return 1
    if args.fail_on_vulns and (vulns_found or report["unchecked"] or report["incomplete"]):
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
