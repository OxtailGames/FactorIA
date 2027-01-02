// Which mip levels of each streamed texture are on the GPU: the wants of what was drawn, the budget and the order of the
// changes. No GPU and no files here: Assets loads and swaps what next() asks for.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/render/texture_streaming_settings.h"

namespace fa::render {

inline constexpr int kStreamTailSide = 64;               // the levels of this side or less are always resident
inline constexpr int kStreamMaxLevels = 16;              // of a mip chain (mip_chain makes no more)
inline constexpr std::uint32_t kStreamDropFrames = 120;  // a level not wanted for this many frames may be dropped
inline constexpr int kStreamRetireFrames = 3;            // frames a replaced image may still be in flight

// The first level of the tail: the first whose larger side is kStreamTailSide or less.
int stream_tail_level(int width, int height, int levels);

// What the streamer knows of one texture. The owner fills the first group before add().
struct StreamEntry {
    std::string key;  // the texture's path: the order of ties
    int width = 0, height = 0, levels = 1;
    int priority = 0;
    // The bytes of the image that starts at level k, for k in 0..levels-1 (set_level_bytes).
    std::array<std::uint64_t, kStreamMaxLevels> from{};
    bool ready = true;  // false: the file with the levels is not there yet, so nothing can be loaded

    int tail = 0;
    int resident = 0;     // the first level on the GPU
    int wanted = 0;       // the first level what is drawn asks for, after the wait before a drop
    int target = 0;       // the one the budget allows
    int pending = -1;     // the level being loaded, -1 none
    bool pinned = false;  // something that is not measured draws it: whole
    bool failed = false;

    int seen = 0;    // the finest level asked in frame seenFrame
    int recent = 0;  // the finest asked since heldFrame that was coarser than `wanted`
    std::uint32_t seenFrame = 0, heldFrame = 0;
    bool raised = false, unsettled = false;
};
// `from` of a picture whose levels are RGBA8 (blockBytes 0) or 4x4 blocks of `blockBytes` where the first level of the
// image is a whole number of blocks (else RGBA8, as the transcoder makes it).
void set_level_bytes(StreamEntry& e, int blockBytes);

class TextureStreamer {
public:
    void set_budget(std::uint64_t bytes);
    std::uint64_t budget() const { return budget_; }
    // `e` with its `resident` level on the GPU (the tail, or 0 for a whole texture).
    void add(StreamEntry& e);
    void remove(StreamEntry& e);
    // What is drawn this frame needs level `level` or finer. O(1), no allocation once the lists have grown.
    void want(StreamEntry& e, int level);
    // Something whose use of the texture is not measured draws it: every level stays.
    void pin(StreamEntry& e);
    void set_priority(StreamEntry& e, int priority);
    // Closes the wants of the last frame and decides every target. Cost follows what was asked for and what is raised.
    void begin_frame();
    // The next change to make, the most urgent first (drops before additions), or null. `uploaded`: bytes of images
    // started this frame, of `uploadLimit` (the first one always starts).
    StreamEntry* next(std::uint64_t uploaded, std::uint64_t uploadLimit);
    void loading(StreamEntry& e, int level);
    void loaded(StreamEntry& e, int level);  // the image from `level` replaced the one from e.resident
    void fail(StreamEntry& e);
    void cancelled(StreamEntry& e);  // the load of loading() will not arrive
    // The entries asked for since the last begin_frame().
    const std::vector<StreamEntry*>& touched() const { return touched_; }
    // The owner put the image from `level` there outside next() (a picture that had to be whole).
    void force(StreamEntry& e, int level);

    int loading_count() const { return loading_; }
    std::uint32_t frame() const { return frame_; }
    TextureStreamingStats stats() const;

private:
    void set_resident(StreamEntry& e, int level);
    void list_raised(StreamEntry& e);
    void list_unsettled(StreamEntry& e);
    void plan();

    std::vector<StreamEntry*> touched_, raised_, unsettled_, order_;
    std::array<std::uint64_t, kStreamRetireFrames> retiring_{};
    std::uint64_t budget_ = 0, resident_ = 0, tails_ = 0, swaps_ = 0;
    std::uint32_t frame_ = 1;
    int count_ = 0, loading_ = 0, failed_ = 0;
    bool dirty_ = false;
};

}  // namespace fa::render
