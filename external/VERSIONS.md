# Vendored third-party code

All dependencies are vendored (copied verbatim) so the engine builds offline on
every platform with nothing but CMake and a C/C++ compiler. Do not edit files in
`external/` — wrap or patch from engine code instead. To upgrade, replace the
files and update this table. A new library also goes in `third_party_components()`
(`tools/common/src/notices.cpp`): its license text then ships with the downloads and
every exported game, and a tooling test fails until it is there.

| Library | Version / commit | License | Used by | Purpose |
|---|---|---|---|---|
| [sokol](https://github.com/floooh/sokol) | `5e94d12` (2026-10-12) | zlib | platform, render, audio | Window/app loop on all platforms, GPU abstraction (Metal, D3D11, GL, GLES3, WebGPU), audio stream, timing |
| [QuickJS-ng](https://github.com/quickjs-ng/quickjs) | `v0.17.0` | MIT | script | Embedded JavaScript (ES2023) for gameplay scripts |
| [Box2D](https://github.com/erincatto/box2d) | `v3.1.1` | MIT | physics | 2D rigid-body physics |
| [Dear ImGui](https://github.com/ocornut/imgui) | `v1.92.9b-docking` | MIT | editor | Immediate-mode editor UI |
| [stb](https://github.com/nothings/stb) | `2c980bb` (2026-08-01) | MIT / Public domain | render, audio | PNG/JPG decode + PNG encode, TrueType fonts, rect packing, Ogg Vorbis |
| [cgltf](https://github.com/jkuhlmann/cgltf) | `85cd623` (2026-02-02) | MIT | render | glTF 2.0 model loading |
| [Basis Universal](https://github.com/BinomialLLC/basis_universal) | `v2.50` (`9bebe16`) | Apache-2.0 (encoder extras: BSD-3-Clause, MIT) | render (transcoder), tooling (encoder) | KTX2 textures: the transcoder turns them into ASTC, BC7 or ETC2 at load time; `factoria export` encodes them (UASTC, ETC1S) |
| [HarfBuzz](https://github.com/harfbuzz/harfbuzz) | `14.6.0` (2026-10-05) | MIT | render | Text shaping: ligatures, kerning, Arabic joining, Hebrew, Indic scripts and the other complex scripts |
| [SheenBidi](https://github.com/Tehreer/SheenBidi) | `v3.0.0` (2026-01-24) | Apache-2.0 | render | Unicode Bidirectional Algorithm: paragraph direction and embedding levels for right-to-left text |
| [Vulkan-Headers](https://github.com/KhronosGroup/Vulkan-Headers) | `v1.4.363` | Apache-2.0 OR MIT | render | Vulkan API declarations of the Vulkan backend (`engine/render/src/gpu/vulkan_*.cpp`), compiled with `VK_NO_PROTOTYPES`: the engine links no Vulkan library and loads the Vulkan loader at run time (`external/vulkan_headers/`: the C headers of `include/vulkan` and `include/vk_video` as released, without the C++ bindings `*.hpp` and `*.cppm`; `LICENSE.md` as released, the license texts in `LICENSES/`) |
| [dr_libs](https://github.com/mackron/dr_libs) | `dfe8377` (2026-09-01) | MIT-0 / Public domain | audio | WAV and MP3 decoding |
| [qoa](https://github.com/phoboslab/qoa) | `bc05897` (2026-09-27) | MIT | audio, tooling | QOA audio: decoding in the engine, WAV to QOA conversion in `factoria export` |
| [TinySoundFont](https://github.com/schellingb/TinySoundFont) | `790a219` (2025-06-05, v0.9) | MIT | audio | SoundFont (.sf2) synthesis: a song track can play a SoundFont the project brings (`fa/audio/soundfont.h`); `tsf.h` as released, its libm calls redirected to the synth's own math in `engine/audio/src/audio_tsf.c`. It is never given the file itself: `engine/audio/src/soundfont.cpp` checks the chunks and hands `tsf_load` the sample data and the nine tables only, since its own walk of a list can leave the chunk structure |
| [nanosvg](https://github.com/memononen/nanosvg) | `239e102` (2026-07-09) | zlib | tooling | SVG parsing and CPU rasterization: `assets.rasterize_svg` turns an SVG into a PNG (no text, filters or masks) |
| [Clipper2](https://github.com/AngusJohnson/Clipper2) | `Clipper2_2.0.1` (`21ebba0`, 2025-12-20) | BSL-1.0 | tooling | Polygon booleans (union, difference, intersection, xor) and offsetting for the `vector.*` commands: path booleans, offset and inset, stroke to path (`external/clipper2/`: `CPP/Clipper2Lib/include` and `src` as released, minus `clipper.export.h`, the DLL interface; the license is `external/clipper2/LICENSE`) |
| [Manifold](https://github.com/elalish/manifold) | `v3.5.4` | Apache-2.0 | scene (tooling at run time) | Robust union, difference and intersection of closed triangle meshes for the `boolean` modifier of model documents (`external/manifold/`: `src` and `include/manifold` as released, the core library only; built serial, `MANIFOLD_PAR=-1`, so no TBB and no threads, with no CrossSection, bindings or tests; the license is `external/manifold/LICENSE`) |
| [xatlas](https://github.com/jpcy/xatlas) | `f700c77` (2022-07-25) | MIT | scene (tooling at run time) | Automatic UV unwrapping and atlas packing for the `uv` section of model documents (`external/xatlas/`: `xatlas.cpp` and `xatlas.h` as released, built with `XA_MULTITHREADED=0` and its debug asserts off by `xatlas_fa.cpp`, which also replaces `sinf`, `cosf`, `acosf` and `atan2f` with the engine's own `fa::det` functions so the unwrap is the same on every platform; includes code of thekla_atlas and Fast-BVH, both MIT, noticed in `external/xatlas/LICENSE`) |
| [meshoptimizer](https://github.com/zeux/meshoptimizer) | `v1.3` (`9e1f07b`) | MIT | scene (tooling at run time, the encoders too; the decoders also in every game's runtime) | Mesh simplification (`meshopt_simplifyWithAttributes`) for the level-of-detail meshes of model documents and the hull reduction of their colliders, and the vertex and index decoders and the octahedral, quaternion, exponential and color filters that read `EXT_meshopt_compression` glTF files (`engine/scene/src/gltf_decode.cpp`), and the vertex and index encoders and the octahedral filter that `factoria export` writes `EXT_meshopt_compression` files with (`engine/scene/src/gltf_compress.cpp`, tooling only; also the tests) (`external/meshoptimizer/`: `src` as released, the license is `LICENSE.md`; built without threads, nothing else of the library is used) |
| [V-HACD](https://github.com/kmammou/v-hacd) | `v4.1.0` | BSD-3-Clause | scene (tooling at run time) | Approximate convex decomposition of a concave model into a few convex hulls for dynamic colliders (`external/vhacd/include/VHACD.h`, the single header as released; the engine only uses the synchronous `CreateVHACD()` with `m_asyncACD = false`, so it never starts a thread; the implementation is compiled in `engine/scene/src/vhacd_impl.cpp`) |
| [pl_mpeg](https://github.com/phoboslab/pl_mpeg) | `c871f2b` (2025-12-30) | MIT | core | Video: MPEG-1 video and MP2 audio decoding in an `.mpg` (the `Video` component, `fa/core/video.h`). Upstream ships no license file: `external/pl_mpeg/LICENSE` is the MIT text its header declares (`SPDX-License-Identifier: MIT`). CVE-2026-130833 (seek) is mitigated in `engine/core/src/video.cpp`: it seeks with its own bounds-checked copy (notes below the second table). An MP2 header with bitrate field 0 indexed the bitrate table with -1: `engine/core/CMakeLists.txt` writes a copy of the header that refuses it (`pl_mpeg_checked.h`), which `video.cpp` includes |
| [acorn](https://github.com/acornjs/acorn) | `8.15.0` | MIT | tooling | Parses project JS for the script debugger's instrumentation; developer binary only (`external/acorn/dist/acorn.js`, the npm package's file unmodified) |
| [nlohmann/json](https://github.com/nlohmann/json) | `v3.12.0` | MIT | everywhere | JSON (scenes, project files, MCP, AI APIs) |
| [doctest](https://github.com/doctest/doctest) | `v2.4.12` | MIT | tests | C++ unit tests |
| [SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB) (Linux lines only; data, not code) | `c1d5289` (2026-10-02) | zlib | platform | Gamepad mappings for Linux pads (`external/sdl_gamecontrollerdb/`, embedded in the binary) |

`external/basis_universal/` holds `transcoder/` and `encoder/` unmodified, minus what the engine cannot use: the
WebAssembly bindings (`encoder/basisu_wasm_*`) and `encoder/basisu_xbc7_encode.cpp` (XBC7, an experimental format; it
includes zstd unconditionally and zstd is not vendored). `external/CMakeLists.txt` builds the transcoder into every
player with only the output formats the engine asks for (ASTC 4x4, BC7, ETC2 RGBA8, RGBA8) and no Zstandard
supercompression, and the encoder into `fa_tooling` only, where it stubs the two XBC7 functions `basisu_comp.cpp` calls.

`external/harfbuzz/` holds the 14.6.0 release's `src/` reduced to the files `src/harfbuzz.cc` (its amalgamation) and
`src/harfbuzz-subset.cc` (the same plus the subsetter and the variable-font instancer) include, unmodified, plus `COPYING`: no tests,
no FreeType/ICU/GLib/CoreText/DirectWrite glue (those compile to nothing without their `HAVE_*` macros). `external/CMakeLists.txt`
builds `harfbuzz.cc` with `HB_LEAN` and `HB_NO_AAT` for the engine, and `harfbuzz-subset.cc` whole as `fa_ext_harfbuzz_subset`, which
only `fa_tooling` links (assets.subset_font) and which then defines every hb_* symbol instead of the lean library. `external/sheenbidi/`
holds `Headers/` and `Source/` of the v3.0.0 release, built through its unity file `Source/SheenBidi.c` (`SB_CONFIG_UNITY`).

`external/nanosvg/` holds `nanosvg.h` (parser) and `nanosvgrast.h` (rasterizer), the two header-only files of upstream master at the
commit above, unmodified, plus `LICENSE`. `external/CMakeLists.txt` exposes them as the interface library `fa_ext_nanosvg`;
`tools/common/src/assets_svg.cpp` is the one translation unit that defines `NANOSVG_IMPLEMENTATION` and `NANOSVGRAST_IMPLEMENTATION`,
and only `fa_tooling` links it (a game never contains it).

## Tools (not vendored)

`sokol-shdc` (shader cross-compiler) is fetched on demand by
`tools/shaders/fetch_shdc.sh` into `.cache/` (gitignored). Generated shader
headers are committed, so a normal build never needs it.

## Provenance and integrity

Where each folder of `external/` came from, and a fingerprint of it as committed. One row per folder; a test
(`tooling`, `vendored_versions_test.cpp`, "every folder of external/ has a row in external/VERSIONS.md and every row names a folder") keeps the table and the folders equal.

- **Upstream commit**: the full SHA of the commit of the release tag (or of the commit the first table names), resolved
  with `gh api repos/<owner>/<repo>/commits/<tag>`. A folder that holds only part of upstream (see the notes under the first
  table) is that commit minus the files left out, so its files compare with upstream's by path, never as a whole tree.
- **Tree id**: `git rev-parse HEAD:external/<folder>`, the git tree of the folder as committed. It depends only on file
  names, modes and contents (not on CRLF settings, dates or the checkout), so it changes on any edit of the vendored copy.
- **OSV package**: what `scripts/check-vendored.py` asks OSV (https://osv.dev) besides the upstream commit: `-` for none,
  `ecosystem:name@version` where a package registry names the library.

To update or patch a library: change the folder, then put its new version in the first table and its new upstream commit,
tree id and (if any) OSV package here, in the same commit. `python3 -I scripts/check-vendored.py` lists every row whose
tree id differs from the committed folder and asks OSV for the published vulnerabilities of each library; run it at every
version bump (docs/design/BUILDING_RELEASE.md, "Releasing").

| Folder | Upstream repository | Upstream commit | Tree id | OSV package |
|---|---|---|---|---|
| `acorn` | https://github.com/acornjs/acorn | `6dc537416ad628b3959b3ff963fbdcfdb380e0a3` | `79b1173a652036ab666c5f5cd696ae942ebceff2` | npm:acorn@8.15.0 |
| `basis_universal` | https://github.com/BinomialLLC/basis_universal | `9bebe16726b3a61c8c213eeee3b7cffb462ef34e` | `783aa4550a38491c8ded78a319673bc5ed3809d5` | - |
| `box2d` | https://github.com/erincatto/box2d | `8c661469c9507d3ad6fbd2fea3f1aa71669c2fe3` | `53872c30f196a9d95243545eaca11b06d38e92ab` | - |
| `cgltf` | https://github.com/jkuhlmann/cgltf | `85cd62382dfea638278962690cf515023f33ed00` | `71f379c49265cc8cf702961a6e39874903b9e795` | - |
| `clipper2` | https://github.com/AngusJohnson/Clipper2 | `21ebba05db8894f0c7217ad35ea518080f324946` | `de307523aa363892874f5d4767cbd3fc8130a10e` | - |
| `doctest` | https://github.com/doctest/doctest | `1da23a3e8119ec5cce4f9388e91b065e20bf06f5` | `e896334ade1f018f59c1725314f0e9e795fcb1d7` | - |
| `dr_libs` | https://github.com/mackron/dr_libs | `dfe8377631000664666519fdb83da193fd8037f4` | `4a0470dab821c2eed489086ed40223c83d3b9f3e` | - |
| `harfbuzz` | https://github.com/harfbuzz/harfbuzz | `c7a7457b7385f33178e8cf87615ca077a810bbe7` | `0273ceb3e3ccf57b180eca943019ba70dd2ea133` | - |
| `imgui` | https://github.com/ocornut/imgui | `b48d1afbe8ee8b238e2961dc363a949dd7304e23` | `14367264dd69e085d78c4a57ca1c5b6978d98b65` | - |
| `manifold` | https://github.com/elalish/manifold | `ce50d78021d64507f89e8c9fc2c2e51018117857` | `e71eb127099425e7c9e682af1baf67b23c092f6b` | - |
| `meshoptimizer` | https://github.com/zeux/meshoptimizer | `9e1f07b159d3cb777f1c67ed31fc11fd117986f4` | `f17e02fc93791ea0575ed793d8e7a32882e1d900` | - |
| `nanosvg` | https://github.com/memononen/nanosvg | `239e102ec2c691f2902e20ace2ed36ee4a35cfe6` | `ae5c1bbbd6110f50bcc048505d70c86e16cb1477` | - |
| `nlohmann_json` | https://github.com/nlohmann/json | `55f93686c01528224f448c19128836e7df245f72` | `57fdbb53917eb30d968ddbcb5842dd8f497f7e5b` | - |
| `pl_mpeg` | https://github.com/phoboslab/pl_mpeg | `c871f2be022ece7ef4f64230b4fb8e1fb9eb6023` | `7a93d9e62a392379eb36ae033a77d84a3658448a` | - |
| `qoa` | https://github.com/phoboslab/qoa | `bc0589710ff6aa2f50e08fb4d0a815d567bc0f3e` | `22da489b1b309ef0faba49bf8aca888e1fcf5736` | - |
| `quickjs` | https://github.com/quickjs-ng/quickjs | `6d46d07d04041b40f4f49eaa7fdebe44c314c699` | `4f4e670a40cc8f5908e6f9d3e6677b6b9a20f52d` | - |
| `sdl_gamecontrollerdb` | https://github.com/mdqinc/SDL_GameControllerDB | `c1d5289a1f713b30a2c121e9fe6529d39360be0f` | `7e365874069abf5272805cbcf7f67a436767f331` | - |
| `sheenbidi` | https://github.com/Tehreer/SheenBidi | `cfe430e7375a7845b679adae9d51dac6deaa8858` | `4afdab7e11ca5fdae2badada10073feaa9f0614a` | - |
| `sokol` | https://github.com/floooh/sokol | `5e94d1291fea504ed911090338cf35bd9ef49a06` | `42f33e535bd419d38839e4ba113df45d9c7205c2` | - |
| `stb` | https://github.com/nothings/stb | `2c980bb59875b0d32144a71867fbdebb2f77cd20` | `77a4f1fc4c36f63a87eaed720bd01e8b70ca2322` | - |
| `tinysoundfont` | https://github.com/schellingb/TinySoundFont | `790a219810cb0fca5defa8cdbd88e2487e5efc7a` | `cedc884a05e24a2781544916b4e852ac33ae4439` | - |
| `vhacd` | https://github.com/kmammou/v-hacd | `22ec20a7f8ea221ab600df869369b9c6a258cb10` | `76552d6c8a755fbe03443d9479411d7de7123ae7` | - |
| `vulkan_headers` | https://github.com/KhronosGroup/Vulkan-Headers | `6802bb4733b63ed5efd3adb308a6c885ef180ea1` | `e112637b088e5c6a2d69e1f2b70b9a2eb0098949` | - |
| `xatlas` | https://github.com/jpcy/xatlas | `f700c7790aaa030e794b52ba7791a05c085faf0c` | `8ac4c3e5d34fa5b580bb22727e9d72bc3713a19c` | - |

Notes: `acorn` is the npm package's `dist/acorn.js` (the registry's file, not a file of the repository), so its commit is the one of the 8.15.0 tag; the tree id of the folder covers the integrity of `dist/acorn.js`, and the OSV query on the package only lists published vulnerabilities (it does not compare the file). `imgui` is the `-docking` tag, which sits on the branch of the same name. `sdl_gamecontrollerdb` is the Linux lines only. Every folder the first table calls a subset (Basis Universal, HarfBuzz, Vulkan-Headers, Clipper2, Manifold, xatlas, meshoptimizer, SheenBidi) is the commit above minus the files left out. `pl_mpeg` has an unfixed vulnerability upstream (CVE-2026-130833, an out-of-bounds read in `plm_demux_seek` when a packet has a payload shorter than 6 bytes; OSV lists it for every commit up to `c871f2b`). It is mitigated in `engine/core/src/video.cpp`, which seeks with its own bounds-checked copies of `plm_demux_seek`, `plm_seek_frame` and `plm_seek` and never calls pl_mpeg's; the tests in `engine/core/tests/test_video.cpp` and the fuzz target `video` keep it closed. When pl_mpeg is updated to a version with the fix, the copies can go. Its motion compensation also reads up to a row past the end of its frame memory on a corrupt motion vector (`plm_video_process_macroblock` checks where a block starts, not the extra row and column of half-pixel motion; no fix upstream at `c871f2b`): `video.cpp` gives every pl_mpeg allocation a zeroed tail that covers it (`PLM_MALLOC`, `PLM_REALLOC`), and the fuzz corpus input `motion_past_plane_end.mpg` keeps it closed. Two other OSV matches do not reach the engine: `harfbuzz` (CVE-2026-113679 and CVE-2026-113680) are in the experimental WebAssembly shaper, whose files (`hb-wasm-*.cc`) compile to nothing without `HAVE_WASM`, which `external/CMakeLists.txt` never defines; `stb` (CVE-2026-102804) is in `stb_hexwave.h`, which is not in the subset.
