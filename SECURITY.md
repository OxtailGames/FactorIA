# Security policy

## Report a vulnerability in private

Use GitHub's private vulnerability reporting: open the **Security** tab of the repository
(<https://github.com/OxtailGames/FactorIA/security>) and press **Report a vulnerability**. Only the maintainers see the
report. There is no e-mail address for reports.

Please do not open a public issue, pull request or discussion about a vulnerability, and do not post it in the feedback
server, until a fixed version is out.

A useful report says: the FactorIA version (`factoria --version`) and the operating system, what an attacker needs to
do (a project folder to open, a file to download, a command to call, a network position), what happens, and the
shortest steps that show it. A proof of concept helps; do not run it against computers or accounts that are not yours.

## What is in scope

- The engine and the exported players (desktop, Android, iOS, web), and the export pipeline that builds them.
- The editor, the `factoria` command line, the MCP server and the debug adapter, including the project trust gate
  (a project's plugins, tools, tests and text running or being followed without the user's trust) and the fence around
  text from a project that reaches an AI.
- The release packages, the signed checksums (`SHA256SUMS`), the editor's update check, the `factoria setup` downloads
  and the player downloads (a file installed that the signed list or the pinned hash does not cover).
- The release workflow and the repository's own build scripts, where a flaw could put altered files into a release.

## What is out of scope

- Games made with FactorIA: report those to their authors. A flaw in the engine that a game inherits is in scope.
- Third-party AI providers and the AI models themselves (what a model says, a provider's own service or keys).
- The vendored libraries of `external/`: a bug in one of them is reported upstream. A published vulnerability in a
  version we ship is not out of scope: tell us (or open an issue) so that we update it. `external/VERSIONS.md` lists
  each library with the upstream commit we ship, and `scripts/check-vendored.py` asks OSV about them.
- Anything that needs the attacker to already control the computer, the user's account or the user's own FactorIA
  signing keys, and a project the user chose to trust (`factoria trust`) doing what its code says.

## Which versions get fixes

Only the latest minor release (for example 0.41.x while 0.41 is the newest) gets security fixes. Older minor releases
get none: update to the newest one (the editor's **Check for Updates...** or `factoria setup`).

## What to expect

- We acknowledge a report within 7 days. This is a small team, so that is a promise about the first answer, not about
  the fix.
- We reproduce it, tell you whether we consider it a vulnerability and what we plan, and keep you informed through the
  private report until it is closed.
- The fix ships in a new release of the latest minor version. Its notes in `CHANGELOG.md` say what changed in terms of
  what you can do or what was refused; the advisory credits the reporter by the name they give, unless they ask not to
  be named.
- We ask for coordinated disclosure: please wait until the fixed release is published (or 90 days after the report,
  whichever is first) before you write about it publicly.
