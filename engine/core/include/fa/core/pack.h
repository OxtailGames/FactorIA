// Game pack: ONE read-only archive that holds all the files of a game (a `--release` desktop export, docs/EXPORTING.md).
//
// A pack is read through `fa::fs` (fs::mount_pack, fa/core/fs.h): while one is mounted every project-relative path the
// engine reads ("scenes/main.scene.json", "assets/hero.png") is answered from it instead of from loose files.
//
// File format (version 2, what PackWriter writes while it is not asked to encrypt or sign; version 3 below), all integers
// little-endian:
//
//   offset 0    header, 16 bytes   "FAPACK\r\n" (8)  u32 format version (2)  u32 flags (PackFlags)
//   offset 16   the data: each file's blocks back to back, file after file in PACK ORDER (the order the game first read
//               them in, fa::PackWriter::set_order; the files no recorded session read come last, sorted by path), so a
//               scene's files lie next to each other and a load reads the drive mostly forward
//   index       u32 file count, u32 block size B (the most bytes one block holds once decoded: kPackBlockSize, 256 KiB),
//               u32 block count, then per file, sorted by path (byte order):
//                 u16 path length, the path, u8 codec (0 store, 1 lz4, 2 zstd, 3 gdeflate: fa/core/compress.h),
//                 u64 size (decoded bytes), u64 offset of the file's first block (from the start of the pack),
//                 u64 stored size (bytes of all its blocks in the pack), u32 index of its first block in the block table
//               then the block table, one entry per block, file after file in index order:
//                 u32 stored size of the block, bit 31 set when the block is stored as it is (the codec did not save
//                 enough: see below), u32 XXH32 (seed 0) of the block's stored bytes
//               then u32 XXH32 (seed 0) of every index byte before it
//   footer      24 bytes at the very end:  u64 index offset, u64 index size, "FAPKEND!" (8)
//
// Blocks. A file of `size` bytes has ceil(size / B) blocks (an empty file has none); block k decodes to bytes
// [k*B, min((k+1)*B, size)) of the file, and the blocks of one file are contiguous in the pack. Each block is compressed
// on its own with the file's codec, so a reader that wants part of a big file (a range of an audio stream, one mip of
// a texture) decodes only the blocks that hold it (a gdeflate block is one GDeflate stream of up to four 64 KiB tiles,
// which the DirectStorage reader can hand to the GPU as it is; codec 3 was added in 0.37 without a new format
// version, an older FactorIA reports a codec it does not know): a read's buffers are what it returns plus at most one block (and
// the zstd decoder's own working state per block, ~14 KiB plus up to 128 KiB of literals, fa/core/compress.h). A block
// keeps its compressed form only when that saves at least 1/32 of its bytes; else it is stored as it is (bit 31), and
// a file none of whose blocks kept a compressed form is recorded with codec store. Small files do NOT share blocks:
// every file starts its own block, so any file can be read without decoding a neighbour (the cost is a worse ratio on
// many tiny files, which are a small part of a game's bytes). Paths are normalized project-relative UTF-8 with '/'
// separators ("assets/hero.png"), case-sensitive, no duplicates.
//
// Checks. Every block's checksum is verified each time it is read, and the index's when the pack is opened, so a pack
// damaged on the drive or in a download is an error that names the file (and block) instead of wrong bytes in a game.
// Opening also checks every size in the index (blocks inside the file, stored sizes that add up, a compressed block
// smaller than what it decodes to and able to hold it), so a tampered index is refused before a read allocates.
//
// Format 3 (FactorIA 0.43; written ONLY when the writer encrypts (set_encryption) or signs (set_signer): a plain pack stays
// format 2 byte for byte, and the reader reads 1, 2 and 3). It is format 2 with these differences:
//
//   header, 40 bytes   "FAPACK\r\n" (8)  u32 format version (3)  u32 flags (kPackFlagEncrypted and/or kPackFlagSigned set,
//                      at least one; kPackFlagRelease as before)  salt (16 bytes: random per pack when encrypted, else
//                      zeros)  key check (8 bytes: when encrypted, the first 8 bytes of HKDF-SHA256(key, no salt, "FactorIA
//                      pack key check"), else zeros; it is the same for every pack of one key, so a wrong key is told
//                      from a damaged pack without trying to open the index: it reveals nothing the AEAD tag does not)
//   the data           begins at offset 40
//   encryption         (kPackFlagEncrypted) compress first, then seal each block with ChaCha20-Poly1305 (fa/core/crypto.h)
//                      under the pack key = HKDF-SHA256(the caller's 32-byte project key, salt = the header's salt, info =
//                      "FactorIA pack data key v3"). A sealed block is the compressed (or raw) bytes followed by the
//                      16-byte tag, so its stored size grows by 16; the raw bit means "not compressed" as before. The nonce is
//                      12 bytes: byte 0 = 0 for a block (1 for the index), bytes 4..11 = the u64 block-table index of the
//                      block (0 for the index), the others 0: unique per block and never random, and the index's differs
//                      from every block's. The AAD binds the 40 header bytes (version, flags, salt, key check), then
//                      'B', the block's u32 table index and its raw bit (so a block cannot be swapped with another, moved
//                      to another place or kept after the header changed); the index's AAD is the header and 'I'.
//   index              the same body as format 2 (counts, files, block table) WITHOUT the trailing XXH32, since the AEAD
//                      tag (encrypted) or the signature (signed) is what authenticates it. Encrypted: the index is sealed
//                      as one message (body + tag), so the file table, the paths included, is not readable in the file.
//                      The index size in the footer is the size as stored (sealed).
//   block table        per block: u32 stored size (bit 31 = raw) and, when the pack is NOT signed, u32 XXH32 of the stored
//                      bytes as in format 2; when it IS signed, the SHA-256 (32 bytes) of the block's stored bytes (after
//                      encryption) instead
//   signature          (kPackFlagSigned) between the index and the footer, 78 bytes: a detached FASG signature file
//                      (fa/core/crypto.h) over the message "FactorIA pack signature v3\n" + the 40 header bytes + u64 index
//                      offset + the index bytes as stored. Made by the callback of PackWriter::set_signer, so engine/core
//                      holds no signing code. The index covers every block's SHA-256, so one signature covers the whole pack.
//   footer             unchanged: u64 index offset, u64 index size (the stored index only, not the signature), "FAPKEND!"
//
// What the reader checks (PackOpenOptions). Encrypted: with no key the open fails (PackErrorKind::KeyMissing), with a key
// whose check differs from the header's it fails (WrongKey, unless the index still opens with this key once the check bytes
// are put right: then only the check bytes were changed, and it is Tampered), and an index or block that does not decrypt
// is "changed or damaged" (Tampered). Signed: the signature is verified at open against PackOpenOptions::trustedKeys (picked by key id);
// a signature that does not verify is always refused, a signer that is not trusted only with requireSignature
// (UntrustedSigner), an unsigned pack with requireSignature is refused (NotSigned); every block's SHA-256 is checked each
// time the block is read, before it is decrypted or decompressed. A v3 pack that says neither encrypted nor signed is
// refused. Cost: SHA-256 and ChaCha20-Poly1305 run at several hundred MB/s to GB/s on a desktop core (Counters::bytesHashed
// and bytesDecrypted count them), an encrypted block is decrypted into a buffer before it is decoded, and a file stored as
// it is of an encrypted pack is copied out (no zero-copy view). DirectStorage is NOT used for such a pack (below).
// An encrypted AND signed pack is hashed and opened: the AEAD tag only proves that someone holding the pack key sealed the
// block, and the key ships with the game, so the SHA-256 of the signed index is what ties the block to the publisher.
//
// Limits of the block check (signed packs). The check and the use of a block are two reads of the same bytes: when the pack
// is mapped (PackOpenOptions::map, the default on 64-bit desktops), the SHA-256 is computed over the mapping and the block is
// then decompressed, copied or handed out as a PackReader::view from the same mapping, so a process that can write to the
// pack file while the game runs can change the bytes in between (time of check to time of use), and a view's bytes are read
// again by its user long after the check. The window needs write access to the file the game has mapped; the pack is
// replaced by rename, never written in place (below), so nothing of FactorIA does it. A copy that must not have the window
// (a game that runs from a folder other users can write) opens with map = false (or FA_PACK_MAP=0): every block is then
// read into a buffer of the reader's own, hashed and used from that one copy, and a view is a copy. Not done for the
// default path: the hash would cost a copy of every block that is read.
//
// Format 1 (FactorIA 0.18 and before) is still read: the same header, footer and path order, with an index of u32 count
// then per file u16 path length, path, u64 offset, u64 size, and the files' bytes stored as they are, unchecked.
//
// Reading. The reader keeps only the index in memory. On 64-bit desktops it maps the whole pack into memory once
// (mmap / MapViewOfFile): a read is then a copy (or a decode) out of the mapping, the OS pages the data in, and a file
// stored as it is can be handed out with no copy at all (PackReader::view, fs::read_view). Where a mapping is not
// possible or not wanted (a 32-bit process, the web build whose pack lives in browser memory, a failed map, the
// FA_PACK_MAP=0 environment variable or PackOpenOptions::map false) it falls back to positional reads (pread /
// ReadFile with an offset). Both are safe from any number of threads at the same time.
//
// DirectStorage (64-bit Windows, docs/design/ARCHITECTURE_FILES.md, "DirectStorage"). The blocks of a gdeflate file are
// read by Microsoft's DirectStorage runtime when dstorage.dll and dstoragecore.dll lie next to the executable (a Windows
// export with export.pack.directStorage puts them there): it reads them from the pack and decompresses them into the
// reader's memory itself. A raw block it reads as it is, and its checksum is checked; a compressed block is not
// checksummed on this path (its stored bytes never reach the engine), a stream DirectStorage cannot decode is a failed
// request. Any failure (no DLLs, a runtime older than 1.1, a failed request) logs why once and that pack's reads go back
// to the CPU path above, which names a damaged block. FA_DIRECTSTORAGE=0 turns it off; other platforms never use it.
// An ENCRYPTED or SIGNED pack (format 3) never uses it: DirectStorage would hand bytes to the GPU without the engine
// seeing them (no decryption, no SHA-256 check), so direct_storage_possible() is false, range_layout() reports "not
// available" and every read takes the CPU path, which decrypts and verifies. The cost: no GPU decompression of gdeflate
// files for such a pack (a gdeflate file is decoded on the CPU like lz4 or zstd).
//
// A pack is immutable: the writer builds a new file next to the target and renames it over it when it is complete, so
// a game that has the old pack mapped keeps reading the old bytes on macOS and Linux (rename never touches the old
// file; changing a mapped pack IN PLACE, by truncating it, would make the reading process crash with SIGBUS, which is
// why nothing in FactorIA writes into an existing pack). On Windows an open file cannot be replaced at all, mapped or not:
// PackWriter::write over the pack of a running game fails with an error that says to close it, and the old pack stays as
// it was (a release export looks for open files in its whole output folder before it deletes anything, EXPORTING.md).
#pragma once

#include <array>
#include <atomic>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/compress.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/types.h"

namespace fa {

inline constexpr std::uint32_t kPackFormatVersion = 2;   // what PackWriter writes without encryption or signing
inline constexpr std::uint32_t kPackFormatVersion3 = 3;  // encrypted and/or signed (see the format comment above)
inline constexpr std::uint64_t kPackHeaderSizeV3 = 40;

// The header's flags word, one bit each. The format version stays 2 for a plain pack: every pack written before the flags
// had a meaning carries 0, which reads as "a development pack" (what a pack without a flag always was). A reader that
// meets a bit it does not know refuses the pack (a newer FactorIA made it), so a bit never changes what an older player
// does silently. The two bits of format 3 are only valid in a format 3 pack (a format 2 pack with one is refused).
enum PackFlags : std::uint32_t {
    // Bit 0: exported with `--release` (also every web export): the desktop player runs ONLY this pack. It ignores a
    // loose game folder next to it, the current folder, a project or pack given as argument and --scene.
    kPackFlagRelease = 1u << 0,
    // Bit 1 (format 3): every block and the index are sealed with ChaCha20-Poly1305 under a key derived from the caller's.
    kPackFlagEncrypted = 1u << 1,
    // Bit 2 (format 3): the block table holds SHA-256 hashes and a detached Ed25519 signature covers header and index.
    kPackFlagSigned = 1u << 2,
};
inline constexpr std::uint32_t kPackKnownFlags = kPackFlagRelease | kPackFlagEncrypted | kPackFlagSigned;
inline constexpr std::uint32_t kPackBlockSize = 256 * 1024;  // the most bytes one block decodes to (format 2)
inline constexpr const char* kPackFileName =
    "game.pak";  // where an export puts it: next to the executable (see EXPORTING.md)

// The largest file (decoded) a pack of `packBytes` bytes may hold: 64 times the pack's size, and never less than 256 MiB.
// A reader refuses a bigger one as damaged when it opens the pack, so a hostile index cannot make a read allocate
// gigabytes from a small file; a writer refuses to write one (a file that compresses more than 64 times, in a pack under
// 4 MiB: store it, `export.pack.codecs`). Real game data is far below it: zstd packs text 3 to 10 times.
inline constexpr std::uint64_t kPackMinFileCap = 256ull << 20;
inline constexpr std::uint64_t kPackFileCapRatio = 64;
constexpr std::uint64_t pack_max_file_size(std::uint64_t packBytes) {
    if (packBytes > ~std::uint64_t(0) / kPackFileCapRatio) return ~std::uint64_t(0);
    return packBytes * kPackFileCapRatio > kPackMinFileCap ? packBytes * kPackFileCapRatio : kPackMinFileCap;
}

// The codec a file gets when nobody chose one (factoria.json export.pack.codecs overrides it per extension,
// docs/EXPORTING.md): data that is compressed already is stored (PNG, JPG, WebP, OGG, MP3, QOA, MP4, WebM, Basis, KTX2
// with supercompression, WOFF/WOFF2, archives); what a load reads on its hot path and decodes fast gets lz4 (JSON,
// scenes, scripts and script bytecode, meshes, raw images and sounds, KTX2 without supercompression); text that is
// mostly read once and compresses well gets zstd (fonts, .txt, .md, .csv, .xml, .svg, .html, shaders, localization
// files). `head` is the start of the file (at least 48 bytes for .ktx2, whose header says whether it is supercompressed;
// empty = treat a .ktx2 as supercompressed).
Codec pack_default_codec(std::string_view path, std::span<const std::uint8_t> head = {});

// The checksum of blocks and of the index in format 2: XXH32 with seed 0 (the xxHash algorithm; "" gives 0x02CC5D05).
std::uint32_t pack_checksum(std::span<const std::uint8_t> data);

// What PackWriter::write packed, for the export report.
struct PackCodecStats {
    std::uint64_t files = 0;
    std::uint64_t bytes = 0;        // the files' sizes
    std::uint64_t storedBytes = 0;  // what they take in the pack
};
struct PackStats {
    std::uint64_t files = 0, bytes = 0, storedBytes = 0;
    std::uint64_t packBytes = 0;  // the size of the pack file (data + index + header and footer)
    // By the codec each file ended up with (index = Codec value): a file whose codec saved nothing counts as store.
    std::array<PackCodecStats, 4> codecs{};
    std::uint64_t orderedFiles = 0;  // files placed by set_order (the rest came after them, by path)
    std::uint64_t blocksKeptRaw =
        0;  // blocks of lz4 / zstd files stored as they are, because the codec saved too little
    // Blocks a codec could not compress (an error from fa::compress): stored as they are, and the first error is kept
    // here so the export can say so. 0 in a working build.
    std::uint64_t compressErrors = 0;
    std::string firstCompressError;
    bool encrypted = false, isSigned = false;  // the pack is format 3 with kPackFlagEncrypted / kPackFlagSigned
};

// Why a pack did not open or a block did not read, for a player build that shows its own text. `pack_error_kind(error)`
// tells by the first words of the message (the constants below, stable: the tests pin them); anything else is Other (not a
// pack, cut short, a newer version, a read failure).
enum class PackErrorKind {
    Other,
    Tampered,         // the game's files were changed or damaged: a block, the index or the signature does not verify
    KeyMissing,       // the pack is encrypted and PackOpenOptions::key is empty
    WrongKey,         // the pack is encrypted with another key than PackOpenOptions::key
    NotSigned,        // requireSignature, and the pack is not signed
    UntrustedSigner,  // requireSignature, and the pack's signer is not among trustedKeys (or there are none)
};
inline constexpr const char* kPackTamperedText = "The game's files were changed or damaged";
inline constexpr const char* kPackKeyMissingText =
    "The game's files are encrypted and this copy of the game has no key";
inline constexpr const char* kPackWrongKeyText = "The game's files are encrypted with another key";
inline constexpr const char* kPackNotSignedText = "The game's files are not signed";
// requireEncryption on a pack that is not encrypted: classified as WrongKey (the pack does not belong to this program).
inline constexpr const char* kPackNotEncryptedText = "The game's files are not encrypted";
inline constexpr const char* kPackUntrustedText =
    "The game's files were signed by a key this copy of the game does not trust";
PackErrorKind pack_error_kind(const Error& error);

// Asks the signer of a pack for its signature: `message` is what must be signed (the header, the index offset and the
// index bytes as stored, see "Format 3"); the result is the 78 bytes of a detached signature file
// (crypto::encode_signature_file(key_id_of(publicKey), signature)). An Error stops the write. fa_core has no signing code:
// the tools pass fa/tooling/crypto_sign.h's signer here.
using PackSignFn = std::function<Result<std::vector<std::uint8_t>>(std::span<const std::uint8_t> message)>;

// Collects files and writes the pack. Paths are normalized project-relative (fs::normalize_checked leaves them as they
// are); anything else is an error that says how to write it.
class PackWriter {
public:
    // The bytes are kept in memory until write(): for generated content (compiled scripts) and small files. `codec`
    // empty = pack_default_codec(path, data).
    Result<void> add_bytes(std::string path, std::vector<std::uint8_t> data, std::optional<Codec> codec = std::nullopt);
    // `source` is streamed into the pack by write(), one block at a time, never held in memory: use it for the game's
    // own files. `codec` empty = pack_default_codec(path, <the file's first bytes>).
    Result<void> add_file(std::string path, std::filesystem::path source, std::optional<Codec> codec = std::nullopt);

    // The order of the data: these paths first, in this order (paths that were not added are skipped, a repeat counts
    // once), then every other file sorted by path. Without it the data is sorted by path. The index is always sorted.
    void set_order(std::vector<std::string> paths);

    // The codec of the files added AFTER this call that get no codec of their own and that pack_default_codec would
    // compress (lz4 or zstd): `codec` takes their place. Files it would store (PNG, Ogg, archives: already compressed)
    // stay stored, and a codec given to add_bytes / add_file always wins. Empty (the default): pack_default_codec alone.
    // The export uses it for export.pack.codec (docs/exporting/EXPORTING_DESKTOP.md, "Release build").
    void set_default_codec(std::optional<Codec> codec) { defaultCodec_ = codec; }

    // The header's flags (PackFlags, or-ed): 0 = a development pack (the default), kPackFlagRelease for a release export.
    // kPackFlagEncrypted and kPackFlagSigned are not set here (an error at write()): set_encryption and set_signer do.
    void set_flags(std::uint32_t flags) { flags_ = flags; }

    // Encrypts the pack (format 3, kPackFlagEncrypted): every block and the index are sealed under a key derived from `key`
    // (the 32-byte project key) and a random salt drawn at write(), so two writes of the same files differ. The paths are
    // inside the sealed index. The key is copied and wiped when the writer goes away. A pack written this way opens only
    // with the same key (PackOpenOptions::key).
    void set_encryption(const crypto::Key& key);
    // Signs the pack (format 3, kPackFlagSigned): the block table gets a SHA-256 per block and `sign` is asked once, at the
    // end of write(), for a detached signature over the header and the index (PackSignFn). An empty function turns it off.
    // The signature is not verified here (the writer does not know the public key): check the finished pack with
    // PackReader::open and trustedKeys. Signing alone keeps the data readable; combine it with set_encryption for both.
    void set_signer(PackSignFn sign) { sign_ = std::move(sign); }
    // Turns encryption off again (wipes the copy of the key).
    void clear_encryption();
    bool encrypted() const { return key_.has_value(); }
    bool signs() const { return bool(sign_); }
    PackWriter() = default;
    PackWriter(const PackWriter&) = default;
    PackWriter(PackWriter&&) noexcept = default;
    PackWriter& operator=(const PackWriter&) = default;
    PackWriter& operator=(PackWriter&&) noexcept = default;
    ~PackWriter();

    // Compression level for every file (fa::CompressOptions::level; 0 = each codec's default).
    void set_level(int level) { level_ = level; }

    // Writes the pack to `out` (the folder must exist). The file appears complete or not at all: the bytes go to
    // `out` + ".tmp", which replaces `out` once it is complete (fs::replace_file, which waits about a second for a
    // reader to let go). The same files, codecs, order and level give the same bytes on every platform. When `out` is in
    // use (Windows: a running game has it open), the error says to close the game, and `out` stays as it was. A file over
    // pack_max_file_size of the finished pack is an error (nothing is written).
    Result<PackStats> write(const std::filesystem::path& out) const;

private:
    struct Item {
        std::string path;
        std::vector<std::uint8_t> bytes;  // add_bytes
        std::filesystem::path source;     // add_file (empty for add_bytes)
        std::uint64_t size = 0;
        Codec codec = Codec::Store;
    };
    Result<void> check_path(const std::string& path) const;
    std::vector<Item> items_;
    std::vector<std::string> order_;
    int level_ = 0;
    std::uint32_t flags_ = 0;
    std::optional<Codec> defaultCodec_;
    std::optional<crypto::Key> key_;
    PackSignFn sign_;
    Codec choose_codec(Codec chosenByType) const {
        return chosenByType != Codec::Store && defaultCodec_ ? *defaultCodec_ : chosenByType;
    }
};

struct PackOpenOptions {
    // Map the pack into memory when the platform allows it (64-bit, not the web). false = positional reads only, as the
    // FA_PACK_MAP=0 environment variable does for every pack the process opens (tests use both to cover each path).
    bool map = true;
    // The 32-byte project key an ENCRYPTED pack was written with (PackWriter::set_encryption). Without it an encrypted
    // pack does not open (PackErrorKind::KeyMissing); with another key it does not either (WrongKey). The reader derives
    // the pack key from it and keeps only that, wiped when the reader goes away; wipe your copy (crypto::secure_zero) when
    // you do not need it. The key is never logged or put into an error.
    std::optional<crypto::Key> key;
    // The Ed25519 public keys a SIGNED pack may be signed by (the player's compiled-in keys). With at least one, a signed
    // pack's signature is verified at open: a signature that does not verify is refused, a signer outside the list only
    // when `requireSignature` is set. With none the signature cannot be verified; the block hashes still catch damage.
    std::vector<crypto::Ed25519PublicKey> trustedKeys;
    // Refuse a pack that is not signed, whose signer is not in `trustedKeys` or whose signature does not verify.
    bool requireSignature = false;
    // Refuse a pack that is not encrypted (PackErrorKind::WrongKey), also when `key` is set: a player that holds a pack key
    // in its slot must not run a plain pack of another game, which `key` alone would accept (a plain pack ignores it).
    bool requireEncryption = false;
};

// An open pack. Safe to use from several threads at once.
class PackReader : public std::enable_shared_from_this<PackReader> {
public:
    ~PackReader();
    PackReader(const PackReader&) = delete;
    PackReader& operator=(const PackReader&) = delete;

    // Opens `file` and reads its index. The errors say what is wrong with the file (not a pack, cut short, damaged,
    // written by a newer FactorIA) and how to fix it (export the game again with this FactorIA version).
    static Result<std::shared_ptr<const PackReader>> open(const std::filesystem::path& file,
                                                          const PackOpenOptions& options = {});
    // Opens a pack that is already in memory (a download, a test, a fuzz input): `bytes` is moved into the reader, which
    // answers every read from it. The same checks as open(): any byte string is either a pack or an error, never a
    // crash. `name` stands for the file in the error messages. Nothing is registered with the Windows file rules.
    static Result<std::shared_ptr<const PackReader>>
    open_memory(std::vector<std::uint8_t> bytes, std::string name = "(memory)", const PackOpenOptions& options = {});

    // Opens a pack that lies inside an open file: bytes [offset, offset + length) of `native`, a read-only POSIX file
    // descriptor (a HANDLE on Windows). The Android player passes the descriptor of the game.pak asset inside the APK
    // (AAsset_openFileDescriptor64) so a game of any size is mapped or read in place, never copied. The reader takes
    // ownership of `native` and closes it when the pack is closed, also when this fails. Reads are positional and
    // mapped like open() does; nothing is registered with the Windows file rules, and DirectStorage never reads it.
    // `name` stands for the pack in the error messages.
    static Result<std::shared_ptr<const PackReader>> open_descriptor(std::intptr_t native, std::uint64_t offset,
                                                                     std::uint64_t length, std::string name,
                                                                     const PackOpenOptions& options = {});

    bool contains(std::string_view path) const;         // a file; `path` is normalized, project-relative
    bool is_directory(std::string_view path) const;     // "" (the root) or a folder with at least one file below it
    std::int64_t size_of(std::string_view path) const;  // decoded bytes; -1 when the pack has no such file
    std::int64_t
    stored_size_of(std::string_view path) const;  // bytes the file takes in the pack; -1 when it is not there
    // The codec the file is stored with (store when the pack has no such file).
    Codec codec_of(std::string_view path) const;
    // The file's bytes, read (and decoded) now. A missing file is an error with a "did you mean" taken from the index; a
    // damaged block is an error that names the file and the block.
    Result<std::vector<std::uint8_t>> read(std::string_view path) const;
    // `size` bytes of the file from `offset` (clamped to the file's end): only the blocks that hold them are read and
    // decoded.
    Result<std::vector<std::uint8_t>> read_range(std::string_view path, std::uint64_t offset, std::uint64_t size) const;
    // The file's bytes without a copy when the pack is mapped and the file is stored as it is (the view keeps the pack
    // mapped while it lives); else the bytes of read() in a buffer the view owns. Checksums are verified either way.
    Result<fs::FileView> view(std::string_view path) const;
    // Files below `dir` ("" = all), sorted full paths; `recursive` false lists only the files directly in it.
    std::vector<std::string> list(std::string_view dir, bool recursive) const;
    std::size_t file_count() const { return entries_.size(); }
    // A fixed number (the pack file's modification time when it was opened) for every file: a pack never changes.
    std::int64_t modified_time() const { return mtime_; }
    std::uint32_t format_version() const { return version_; }
    // The header's flags (PackFlags; 0 for a format 1 pack and every pack written before the flags existed).
    std::uint32_t flags() const { return flags_; }
    bool is_release() const { return (flags_ & kPackFlagRelease) != 0; }
    bool is_encrypted() const { return (flags_ & kPackFlagEncrypted) != 0; }
    bool is_signed() const { return (flags_ & kPackFlagSigned) != 0; }
    // True when the pack is signed and its signature verified against PackOpenOptions::trustedKeys at open.
    bool signature_verified() const { return verified_; }
    // The key id of the signature of a signed pack (crypto::key_id_of of the signer), whether it verified or not.
    std::optional<crypto::KeyId> signer() const { return signer_; }
    // False for an encrypted or signed pack: DirectStorage would bypass decryption and hash checks (see "DirectStorage").
    bool direct_storage_possible() const { return !is_encrypted() && !is_signed(); }
    bool mapped() const {
        return map_ != nullptr;
    }  // reads come from memory: a mapping or open_memory (else positional reads)
    // The data region in pack order: each file's path, in the order its bytes lie in the pack (tests, `factoria` tools).
    std::vector<std::string> data_order() const;

    // Reads served since the pack was opened (read, read_range and view calls that succeeded) and the bytes they
    // returned and took from the pack (stored, before decoding). For the loading section of a play report.
    // `directBlocks`: blocks of gdeflate files DirectStorage read and decompressed (Windows x64, see "DirectStorage"
    // below); 0 everywhere else and whenever it is not used.
    // `bytesDecrypted`: bytes opened with ChaCha20-Poly1305 (encrypted packs); `bytesHashed`: stored bytes checked with
    // SHA-256 (signed packs; the XXH32 of the other packs is not counted). Both 0 for a plain pack.
    struct Counters {
        std::uint64_t reads = 0, bytes = 0, storedBytes = 0;
        std::uint64_t directBlocks = 0;
        std::uint64_t bytesDecrypted = 0, bytesHashed = 0;
    };
    Counters counters() const;

    // Where bytes [offset, offset + size) of a file (clamped to its end) lie in the pack: its codec and the blocks that
    // hold them. The D3D12 backend reads them with DirectStorage straight into GPU resources (docs/design/
    // ARCHITECTURE_FILES.md, "DirectStorage"). `packFile` is empty for a pack opened from memory; `blocks` is empty for a
    // file of a format 1 pack (no blocks). An encrypted or signed pack answers with an error ("not available": its bytes
    // must not reach the GPU unchecked, see direct_storage_possible()); take the CPU path (read, read_range).
    struct RangeLayout {
        std::filesystem::path packFile;
        Codec codec = Codec::Store;
        std::uint64_t fileSize = 0;          // the file's decoded bytes
        std::uint64_t offset = 0, size = 0;  // the range, clamped
        std::uint32_t blockSize = kPackBlockSize;
        std::uint64_t firstBlock =
            0;  // the index within the file of blocks[0] (it decodes from firstBlock * blockSize)
        struct Block {
            std::uint64_t offset = 0;  // its stored bytes, from the start of the pack
            std::uint32_t stored = 0, checksum = 0;
            bool raw = false;
        };
        std::vector<Block> blocks;
    };
    Result<RangeLayout> range_layout(std::string_view path, std::uint64_t offset, std::uint64_t size) const;
    // Reads the stored bytes of the blocks that hold bytes [offset, offset + size) of the file and checks them against
    // their checksums (what a read on the CPU checks; a DirectStorage read checks them with FA_DIRECTSTORAGE_VERIFY=1).
    Result<void> check_stored(std::string_view path, std::uint64_t offset, std::uint64_t size) const;
    // Counts a read that another reader of the pack's bytes served (the D3D12 backend's DirectStorage reads), so the
    // counters above stay whole. `directBlocks`: the blocks DirectStorage decompressed.
    void count_external(std::uint64_t bytes, std::uint64_t stored, std::uint64_t directBlocks) const;

    // The error for a path the pack does not hold: the "did you mean" comes from the files in the same folder, else from
    // every path in the pack. `requested` is what the caller asked for, `normalized` the same, normalized.
    Error not_found(std::string_view requested, std::string_view normalized) const;

private:
    PackReader() = default;
    // What open() and open_memory() share: checks the header, the footer and the index of the `fileSize` bytes read_at()
    // serves, then (a file only: `file` is not null) maps the pack and registers it.
    static Result<std::shared_ptr<const PackReader>> finish_open(std::shared_ptr<PackReader> pack,
                                                                 const std::string& name, std::uint64_t fileSize,
                                                                 const std::filesystem::path* file,
                                                                 const PackOpenOptions& options);
    struct Entry {
        std::string path;
        Codec codec = Codec::Store;
        std::uint64_t offset = 0, size = 0, stored = 0;
        std::uint32_t firstBlock = 0, blockCount = 0;  // format 1: no blocks
    };
    struct Block {
        std::uint64_t offset = 0;  // from the start of the pack
        std::uint32_t stored = 0;
        std::uint32_t checksum = 0;
        bool raw = false;
    };
    const Entry* find(std::string_view path) const;
    Result<const Entry*> find_file(std::string_view path) const;
    bool read_at(std::uint64_t offset, void* dst, std::uint64_t size) const;
    // Decodes bytes [from, from + out.size()) of `e` into `out`.
    Result<void> decode_range(const Entry& e, std::uint64_t from, std::span<std::uint8_t> out) const;
    Error damaged(const Entry& e, std::uint32_t block, const std::string& what) const;
    Result<RangeLayout> make_layout(std::string_view path, std::uint64_t offset, std::uint64_t size) const;
    // The stored bytes of table block `blockIndex` against its checksum (XXH32) or its SHA-256 (signed pack).
    bool stored_ok(std::size_t blockIndex, const Block& b, const std::uint8_t* bytes) const;
    // Decrypts one block of an encrypted pack (the stored bytes were checked already).
    Result<std::vector<std::uint8_t>> open_block(std::size_t blockIndex, const Block& b,
                                                 const std::uint8_t* bytes) const;
    // The DirectStorage path of decode_range for a gdeflate file (pack.cpp): true when `out` holds the bytes, false when
    // the CPU path must read them (DirectStorage is not there, or a request failed: it says why once in the log).
    bool direct_range(const Entry& e, std::uint64_t from, std::span<std::uint8_t> out) const;
    void count(std::uint64_t bytes, std::uint64_t stored) const;

    std::filesystem::path file_;
    std::vector<Entry> entries_;  // sorted by path
    std::vector<Block> blocks_;
    std::uint32_t version_ = 0;
    std::uint32_t flags_ = 0;
    std::uint32_t blockSize_ = kPackBlockSize;
    std::uint64_t headerSize_ = 16;          // 16 (formats 1 and 2) or 40 (format 3)
    std::array<std::uint8_t, 40> header_{};  // format 3: the header bytes, the AAD of every sealed block
    crypto::Key dataKey_{};                  // encrypted pack: the key derived from the project key (wiped)
    std::vector<crypto::Digest> hashes_;     // signed pack: SHA-256 of each block's stored bytes
    std::optional<crypto::KeyId> signer_;
    bool verified_ = false;
    std::int64_t mtime_ = 0;
    std::intptr_t native_ = -1;                 // the open file (HANDLE or descriptor), shared by every reader thread
    std::uint64_t base_ = 0;                    // open_descriptor: where the pack starts in the open file (else 0)
    std::uint64_t length_ = ~std::uint64_t(0);  // open_descriptor: the pack's bytes, which no read may pass
    bool region_ = false;                // open_descriptor: the pack is a part of a file that is not on disk by itself
    std::intptr_t mapping_ = 0;          // Windows: the file mapping object
    const std::uint8_t* map_ = nullptr;  // the whole pack, when mapped (or held in memory_)
    std::vector<std::uint8_t> memory_;   // open_memory: the pack's bytes, which map_ points into
    bool inMemory_ = false;              // open_memory: map_ points into memory_ and is not a file mapping to unmap
    std::uint64_t mapSize_ = 0;
    std::string registered_;  // the Windows rules registry key while open (fs.h, "Windows file rules")
    mutable std::atomic<std::uint64_t> reads_{0}, bytesRead_{0}, storedRead_{0}, directExternal_{0};
    mutable std::atomic<std::uint64_t> decrypted_{0}, hashed_{0};
    struct Direct;  // DirectStorage state (pack.cpp): only for a pack file with gdeflate files, on Win64
    std::shared_ptr<Direct> direct_;  // shared_ptr: its type stays incomplete here
};

}  // namespace fa
