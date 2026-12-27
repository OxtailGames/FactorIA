// The part of Assets that does texture streaming (docs/assets/ASSETS_STREAMING.md): which textures have their mip levels
// on the GPU only as far as something asks, the reads that bring a level and the swap of the image. TextureStreamer
// (texture_streaming.h) decides; this loads. Main thread only, the read and the unpacking of a level aside.
#pragma once

#include <deque>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/core/background_io.h"
#include "fa/core/ktx2_file.h"
#include "fa/core/virtual_texture_file.h"
#include "render_internal.h"
#include "texture_streaming.h"

namespace fa::render {

struct StreamedTexture : StreamEntry {
    TextureAsset* asset = nullptr;
    std::string file;                                   // the KTX2 the levels come from
    Ktx2Info info;                                      // its level index
    // Or a page file (a virtual texture where the device cannot page): the streamed picture is its level `base`.
    std::shared_ptr<const VtInfo> pages;
    int base = 0;
    bool srgb = false;  // how the mips under the pages are averaged
    gpu::PixelFormat format = gpu::PixelFormat::Rgba8;  // what the levels are transcoded to (Basis files)
    IoQueue::Ticket ticket = 0;                         // the read in flight (pending >= 0)
};

class AssetStreaming {
public:
    explicit AssetStreaming(Assets& assets);
    ~AssetStreaming();

    void set_budget(std::uint64_t bytes, std::uint64_t uploadPerFrame);
    // In a development run (one with a shader compiler: the editor, `factoria`), a picture with no exported twin streams
    // from a file with levels in the project's .factoria/cache/mips, made in the background the first time it is loaded.
    // `t` was loaded whole for want of that file: this makes it, and streams `t` once it is there.
    void derive(TextureAsset& t, const std::string& path);
    // Levels of `t` are being made in the background, and nothing has asked for all of it meanwhile.
    bool deriving(const TextureAsset& t) const;
    // Loads only the tail of the texture `path` into `t`. False, with `t` untouched, when the texture is not one that
    // streams (no file with its levels, too small, "streaming": "never", a file that cannot be read): load it whole.
    bool load(TextureAsset& t, const std::string& path);
    // `t` was uploaded with every level: it streams from here on, when its file allows it.
    void adopt_whole(TextureAsset& t, const std::string& path);
    // Whether the "streaming" setting of `path` lets it stream.
    bool may_stream(const std::string& path) {
        int priority = 0;
        return import_settings(path, priority);
    }
    // `t` holds the smallest levels of level `base` of the page file `file` (a virtual texture where the device cannot
    // page): the finer ones are read from its pages as they are asked for.
    bool adopt_pages(TextureAsset& t, const std::string& path, const std::string& file,
                     std::shared_ptr<const VtInfo> info, int base, bool srgb);
    void forget(TextureAsset& t);  // its image goes
    // `uvPerPixel`: how much of the texture's uv one pixel of the screen covers where it is drawn finest (<= 0: unknown,
    // so every level).
    void want(StreamedTexture& s, float uvPerPixel);
    // Something whose use of the texture is not measured draws it: every level is loaded now and stays.
    void pin(TextureAsset& t);
    // Once per drawn frame, before the gather: uploads what was read, closes the wants of the last frame, starts reads.
    void update();
    // Loads every level of everything asked for since the last update(), now (a picture that must be the whole textures').
    // Returns how many images changed.
    int complete();
    // Loads every streamed texture whole and forgets them all (streaming turned off).
    void release_all();
    TextureStreamingStats stats() const { return streamer_.stats(); }
    const StreamedTexture* find(const TextureAsset& t) const;
    // Files with levels still to be made.
    int deriving() const { return int(derives_.size()); }

private:
    // The levels from `first` of s.file, unpacked and transcoded. Any thread: nothing of `this` is touched.
    static Result<TranscodedTexture> read_levels(const Ktx2Reader& read, const Ktx2Info& info, int first,
                                                 gpu::PixelFormat format, const ImportLimits& limits,
                                                 const std::string& name);
    static Result<TranscodedTexture> read_pages(const Ktx2Reader& read, const VtInfo& info, int base, int first,
                                                bool srgb, const ImportLimits& limits, const std::string& name);
    // Streams `t` from `file`, whose note must be `note` (empty: any). `whole`: `t` already holds every level, else its
    // image is replaced by the tail. False, with `t` untouched, when the file is not one to stream from.
    // The file `path` streams from ("" none yet) and the note it must carry.
    std::string levels_file(const std::string& path, std::string& note);
    bool attach(TextureAsset& t, const std::string& path, const std::string& file, const std::string& note,
                int priority, bool whole);
    void update_derives();
    void start(StreamedTexture& s);
    void cancel(StreamedTexture& s);
    // Puts the image of `levels` in place of the texture's; false when the GPU rejects it (the old one stays).
    bool swap(TextureAsset& t, const TranscodedTexture& levels);
    bool load_now(StreamedTexture& s, int level);
    void failed(StreamedTexture& s, const std::string& message, const std::string& hint);
    // The "streaming" and "streamingPriority" import settings of `path`; false: never.
    bool import_settings(const std::string& path, int& priority);

    // A file with levels being made (ticket 0: waiting its turn).
    struct Derive {
        TextureAsset* asset = nullptr;  // null: forgotten while its job runs
        std::string path, file, note;
        IoQueue::Ticket ticket = 0;
        bool srgb = false, pinned = false;
    };

    Assets& assets_;
    TextureStreamer streamer_;
    std::deque<Derive> derives_;
    IoQueue io_;
    std::unordered_map<const TextureAsset*, std::unique_ptr<StreamedTexture>> entries_;
    std::vector<StreamedTexture*> loading_;  // with a read in flight, oldest first
    std::uint64_t uploadPerFrame_ = 0;
    std::uint64_t serial_ = 0;  // TextureAsset::streamSerial
    std::uint64_t manifestVersion_ = 0;
    std::string defaultMode_;
    int defaultPriority_ = 0;
    bool defaultsRead_ = false;
};

}  // namespace fa::render
