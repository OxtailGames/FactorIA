[Back to the index](../README.md)

# Commands: crypto

## `crypto.keygen` (modifies state)

Not released yet (on main after 0.39.0).

Make an Ed25519 signing key pair: the private key goes to an owner-only file, the public key is returned.

Capabilities: read, writeProject

Writes the private key (64 hex characters, one line) to `out` with the permissions of the AI keys file (mode 0600 on macOS and Linux, an owner-only ACL on Windows) and REFUSES to overwrite a file that exists. Returns {out, publicKey, keyId, algorithm}: the public key as 64 hex characters, to compile into a game or publish, and its key id (16 hex characters) that a signature file carries. The private key is never returned or logged. Keep it outside the project and out of version control. Example: {"out":"/home/me/keys/release.key"}.

Relative paths are inside the project folder (the current folder at the time of the call when there is no project); an absolute path is for the command-line user. The key file is a text file with the seed of RFC 8032, so any Ed25519 tool that takes a 32-byte seed in hex reads the same. Sign with `crypto.sign_file`, check with `crypto.verify_file`; a program verifies with fa::crypto::verify_detached (docs/design/ARCHITECTURE_FILES.md, "Signatures").

| Argument | Type | Required | Description |
|---|---|---|---|
| `out` | string | yes | Where to write the private key file. A relative path stays inside the project; an absolute one, only from the command line, may name any folder. Under the project, .git and .factoria (except .factoria/tmp) are refused. Must not exist; missing folders are created. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `crypto.sign_file` (modifies state)

Not released yet (on main after 0.39.0).

Sign a file with an Ed25519 private key; writes the detached signature file <file>.sig.

Capabilities: read, writeProject

Reads `file` (up to 1 GiB) and writes the 78-byte signature file ("FASG": version, algorithm, the 8-byte key id and the signature) to `out`, default `<file>.sig`; an existing signature file is replaced. The private key comes from `key` (a key file `crypto.keygen` wrote) or from `keyEnv` (the NAME of an environment variable that holds its 64 hex characters; command line only), exactly one of them. Returns {file, out, keyId, publicKey, size}; the key itself is never returned. Example: {"file":"SHA256SUMS","key":"/home/me/keys/release.key"}.

The signature covers the bytes of the file and nothing else. Signing is deterministic (RFC 8032): the same file and key give the same 78 bytes. `out` may not be the file that is signed or the key file (an existing file with either identity is refused before the key is read), and an existing signature file at `out` is replaced. Relative paths are inside the project folder (the current folder at the time of the call when there is no project); an absolute path, and `keyEnv`, are for the command-line user.

| Argument | Type | Required | Description |
|---|---|---|---|
| `file` | string | yes | The file to sign. Path the command reads. |
| `key` | string | no | Private key file (from crypto.keygen). Give this or keyEnv. Path the command reads. |
| `keyEnv` | string | no | Name of an environment variable holding the private key as 64 hex characters (command line only). Give this or key. |
| `out` | string | no | Where to write the signature file (default <file>.sig). A relative path stays inside the project; an absolute one, only from the command line, may name any folder. Under the project, .git and .factoria (except .factoria/tmp) are refused. An existing file is replaced, except `file` itself and the `key` file, which are refused; missing folders are created. Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `crypto.verify_file`

Not released yet (on main after 0.39.0).

Check a file against its detached signature file and a public key.

Capabilities: read

Reads `file`, its signature file (`sig`, default `<file>.sig`) and checks them against `publicKey` (64 hex characters). Returns {ok:true, file, sig, keyId, publicKey}. When it fails the error says why and carries {keyId (the one the signature file names), expectedKeyId (the one of publicKey)}: the file is not a signature file, it names another key, the signature does not match (the file was changed or signed with another key), or the key or the signature is not a valid Ed25519 encoding. Example: {"file":"SHA256SUMS","publicKey":"d75a98...511a"}.

The rules are fa::crypto::ed25519_check's: S must be below the group order, R and the key must be canonical points of the curve and not of small order (docs/design/ARCHITECTURE_FILES.md, "Signatures"). Relative paths are inside the project folder (the current folder at the time of the call when there is no project); an absolute path is for the command-line user.

| Argument | Type | Required | Description |
|---|---|---|---|
| `file` | string | yes | The signed file. Path the command reads. |
| `sig` | string | no | The signature file (default <file>.sig). Path the command reads. |
| `publicKey` | string | yes | The signer's public key as 64 hex characters. |

