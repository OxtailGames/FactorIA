#!/usr/bin/env python3
"""scripts/check-vendored.py, OSV paging, offline: page 2 of an answer fails, page 1 is kept and the run says so.

usage: check_vendored_test.py   (no arguments, no network: urllib's urlopen, the table and git are replaced)

Checks that the vulnerabilities of page 1 stay in the report, that `incomplete` of the --json output names the library,
and that --fail-on-vulns exits 2 for it.
"""
import contextlib
import importlib.util
import io
import json
import os
import sys
import tempfile
import urllib.error

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "..", "..", "..", "scripts", "check-vendored.py")
COMMIT = "a" * 40
TREE = "b" * 40


class Response:
    def __init__(self, document):
        self.data = json.dumps(document).encode()

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False

    def read(self):
        return self.data


def load():
    spec = importlib.util.spec_from_file_location("check_vendored", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def run(module, root, answers, argv):
    calls = []

    def fake_urlopen(req, timeout=None):
        calls.append(json.loads(req.data.decode()))
        answer = answers[len(calls) - 1]
        if isinstance(answer, Exception):
            raise answer
        return Response(answer)

    module.urllib.request.urlopen = fake_urlopen
    module.repo_root = lambda: root
    module.read_rows = lambda _root: [{"folder": "libx", "repo": "r", "commit": COMMIT, "tree": TREE, "package": ""}]
    module.git = lambda *_a, **_k: TREE
    old_argv, sys.argv = sys.argv, ["check-vendored.py"] + argv
    out, err = io.StringIO(), io.StringIO()
    try:
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            status = module.main()
    finally:
        sys.argv = old_argv
    return status, out.getvalue(), err.getvalue(), calls


def main():
    module = load()
    with tempfile.TemporaryDirectory() as root:
        os.makedirs(os.path.join(root, "external", "libx"))
        page1 = {"vulns": [{"id": "OSV-1", "summary": "one"}], "next_page_token": "t2"}
        failing = [page1, urllib.error.URLError("connection reset")]

        status, out, err, calls = run(module, root, failing, ["--json", "--fail-on-vulns"])
        assert len(calls) == 2 and calls[1].get("page_token") == "t2", calls
        report = json.loads(out)
        assert report["vulnerabilities"] == {"libx": ["OSV-1"]}, report
        assert report["incomplete"] == ["libx"], report
        assert report["unchecked"] == [], report
        assert "may be incomplete" in err, err
        assert status == 2, status

        # Without --fail-on-vulns the same answer is reported and is not a failure.
        status, out, err, _ = run(module, root, failing, ["--json"])
        assert status == 0 and json.loads(out)["incomplete"] == ["libx"], (status, out)

        # A complete answer without vulnerabilities: nothing incomplete, exit 0 even with --fail-on-vulns.
        status, out, err, _ = run(module, root, [{"vulns": []}], ["--json", "--fail-on-vulns"])
        report = json.loads(out)
        assert status == 0 and report["incomplete"] == [], (status, report)
        assert report["vulnerabilities"] == {"libx": []}, (status, report)

        # A failing first page is "no answer", not a partial list.
        status, out, err, _ = run(module, root, [urllib.error.URLError("down")], ["--json", "--fail-on-vulns"])
        report = json.loads(out)
        assert report["unchecked"] == ["libx"] and report["incomplete"] == [] and status == 2, (status, report)
    print("check-vendored paging: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
