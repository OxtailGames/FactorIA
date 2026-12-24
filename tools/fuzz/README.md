# Fuzzing

Programs that feed random and mutated bytes to the parts of the engine that read files and messages other people wrote,
looking for crashes, hangs, runaway memory and undefined behaviour. Full instructions: [docs/design/BUILDING_TESTS.md](../../docs/design/BUILDING_TESTS.md),
"Fuzzing". This folder:

| Path | What |
|---|---|
| `targets/<name>.cpp` | one target: `extern "C" int LLVMFuzzerTestOneInput(const uint8_t*, size_t)` |
| `corpus/<name>/` | small seed files of the target, and every input that ever crashed it |
| `fuzz_support.h` | what the targets share: quiet logging, an empty project folder, `fail()` |
| `replay_main.cpp` | the `main()` of a target in a normal build: runs each corpus file once (and `--mutate N`) |
| `run.sh` | runs the libFuzzer programs of an `FA_FUZZ` build for N seconds each; CI uses it. Exit 0: nothing found; 1: an input crashed a target (left in `fuzz-crashes/`); 2: the run itself is broken |
| `CMakeLists.txt` | one `fa_add_fuzz_target(<name> DEPS <library>)` line per target |
| `readers.txt` | which target covers each reader: `import:<.ext>` for every extension of assets.import, `reader:<function>` for the rest |

Targets: `json` (parse_json), `json_schema` (validate_json and the schema helpers), `scene` (load_scene), `prefab`
(entity_from_json), `pak` (PackReader::open_memory, formats 1 to 3: the encrypted and signed seeds open with a fixed test key and public key), `gdeflate` (decompress of Codec::GDeflate; the first three bytes
are the size to decode to), `zlib` (zlib_decompress; the first three bytes pick the output cap and the size hint),
`mcp_jsonrpc` (McpServer::handle_message, read-only capabilities, an empty project), `mcp_http` (the MCP endpoint's
request head: parse_mcp_request_head, Origin/Host refusal, the token compare), `serve_web_http` (project.serve_web's
request head, cookie and access decision), `translations` (read_csv, read_xliff), `table` (parse_table, table_from_csv; the first byte picks the document or the CSV), and the decoders of project files:
`image` (decode_image, image_size), `hdr` (decode_hdr, encode_hdr), `exr` (exr_info, decode_exr, encode_exr), `gif` (decode_gif with the default and a tight set of limits, encode_gif of what decodes), `ktx2` (ktx2_size, decode_ktx2), `gltf`
(parse_skeleton, read_gltf_mesh_bytes), `font` (rasterize_text with a font in memory), `audio` (decode_audio; the first
byte picks the format: 0 .wav, 1 .ogg, 2 .mp3, 3 .qoa), `midi` (parse_midi, write_midi) and `soundfont`
(Soundfont::from_memory, one rendered note), `video` (VideoDecoder: open, seek, play, picture and audio of an .mpg), `avi` (AviReader: headers, index, scan, frames and audio of a Motion-JPEG recording), and
the importers of tools/common: `psd` (read_psd_layers, decode_image), `aseprite` (import_aseprite_bytes), `vox` (import_vox_bytes), `fbx` (import_fbx_bytes), `vrm` (import_vrm_bytes), `pmx` (import_pmx_bytes), `pmd`
(import_pmd_bytes), `vmd` (import_vmd_bytes on a fixed model), `obj`
(import_obj_text; the input is the OBJ, a NUL byte, then the .mtl), `abc` (import_abc_bytes), `geocache` (GeoCache::open_bytes, read_frame and sample), `svg` (SvgDoc::parse and write, rasterize_svg_text),
`zip` (zip_entries, zip_entry_names, zip_each_entry on a file the target writes to its own temporary folder), plus
`ies_lut` (parse_ies, parse_cube_lut; the first byte picks 0 .ies or 1 .cube), `terrain` (decode_terrain_heightmap;
first byte 0 .r16, else .png) `probes` (decode_probe_set and a re-encode), `websocket` (Session::feed as client and
server, the input cut into chunks it picks, plus the handshake parsers), `sealed_blob` (open_blob, the key readers, a
seal and open round trip), `der_x509` (the DER reader, PEM and base64, X.509, public keys, chains, ECDSA and RSA checks;
byte 0 picks the reader), `jws` (jws_parse, jws_verify, jws_verify_x5c), `cbor` (cbor_decode with the default limits and a tight set, byte 0 picks; an accepted item is walked), `script_storage` (storage_files::decode, plain, zlib and sealed, and an encode/decode round
trip), `blob_cache` (BlobCache::load of a .facache, encode then load), `gamepad_mapping` (parse_gamepad_mapping(s),
GamepadMappingDb, GamepadMapper), `hid_reports` (the DualShock 4, DualSense and Switch Pro report decoders),
`audio_docs` (parse_song, parse_sfx, parse_audio_doc, parse_audio_step), `text_formats` (parse_world_index,
parse_rig_doc, parse_string_table, parse_calendar_date, parse_iso_utc_ms; byte 0 picks the reader), `dialogue`
(parse_dialogue, check_dialogue, print_dialogue, assign_dialogue_ids), `signature`
(parse_signature_file, ed25519_check, verify_detached) and `live` (the live link: both sides of the handshake, a sealed
frame with and without a valid MAC, parse_pairing and apply_scene_patch; byte 0 picks the reader). `udp_transport`
(the handshake and the frames of the real-time transport), `relay_protocol` (relay::decode and a re-encode), `relay` (a
relay server fed by a stranger and by peers that shake hands, and a peer's link fed by a hostile relay) and `lan` (the
questions and answers of LAN discovery); of the WebRTC data channel, `stun` (parse_stun and the ICE agent, a stranger's
datagrams and a peer's signed ones), `dtls_record` (records and handshake fragments), `dtls_handshake` (the message
parsers, strangers' datagrams and a real handshake with bytes changed on the way), `sctp` (an association waiting or up)
and `signalling` (parse_signal). `ubsan_ignorelist.txt` keeps UBSan quiet inside `external/`
(ASan is not); `.github/workflows/fuzz-weekly.yml` is the long run.

Two builds, one source:

- **Normal build** (every compiler and platform): each target is a ctest named `fuzz_<name>` with the label `fuzz`, which
  runs every file of its corpus once. The corpus is a regression suite: `ctest -L fuzz`.
- **`-DFA_FUZZ=ON`** (Clang with libFuzzer, Linux; the CI job `linux-fuzz`): the engine and the targets are built with
  AddressSanitizer, UndefinedBehaviorSanitizer and coverage instrumentation, and each target is a libFuzzer program.

## Every reader brings a fuzz target

A reader of a file or a message that somebody else wrote (a new asset format such as tile maps, voxels, FBX, USD, EXR or
Alembic; a network parser; a save format) is not finished until it has a target here. Add, in one change with the reader:

1. `tools/fuzz/targets/<name>.cpp` and a few small valid seeds and truncated ones in `tools/fuzz/corpus/<name>/`. A reader
   that only takes a path needs a function that takes the bytes (as `import_obj_text` and `import_aseprite_bytes` do), so
   the importer and the target run the same code; a target never writes outside its own temporary folder.
2. one `fa_add_fuzz_target(<name> DEPS ...)` line in `tools/fuzz/CMakeLists.txt` and the name in the matrix of
   `.github/workflows/fuzz-weekly.yml`.
3. one line in `tools/fuzz/readers.txt`: `import:<.ext>  <name>` for an extension of assets.import (the importer list is
   `asset_importers()`, so the test knows it), otherwise `reader:<entry point>  <name>`.

The test "fuzz coverage: every reader of the engine has a fuzz target" (`tools/common/tests/fuzz_coverage_test.cpp`, ctest
`tooling`) fails and says which of these is missing: an importer extension with no line, a line whose target file or CMake
line does not exist, a target file no line names. `none` instead of a target is for a format that an outside program
converts (ffmpeg); it needs a reason after it.
