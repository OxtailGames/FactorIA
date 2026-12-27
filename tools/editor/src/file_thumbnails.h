// The pictures of the Files panel: decoded and scaled down on a thread of their own, uploaded a few at a time on the UI
// thread and kept within a budget of bytes. Only what is asked for is read. No ImGui and no GPU of its own: the caller
// says how a file is decoded and how a texture is made (tools/editor/tests/project_browser_tests.cpp).
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <functional>
#include <string>
#include <unordered_map>
#include <vector>

#include "background_job.h"
#include "fa/core/image.h"

namespace fa::editor {

struct ThumbnailPicture {
    std::uint32_t view = 0;     // the texture's view
    int width = 0, height = 0;  // of the file, in pixels (the texture may be smaller)
};

class FileThumbnails {
public:
    struct Textures {
        std::function<bool(const Image& image, std::uint32_t& texture, std::uint32_t& view)> make;
        std::function<void(std::uint32_t texture, std::uint32_t view)> drop;
    };
    // Runs on the thread: it owns copies of all it reads. An empty picture: the file cannot be shown.
    using Decode = std::function<Image(const std::string& path)>;

    static constexpr std::size_t kBudget = 48u * 1024u * 1024u;  // of texture bytes kept
    static constexpr int kTileSide = 256;                        // a larger one asked for is kept apart
    static constexpr std::size_t kPerRead = 8;                   // files the thread takes at a time
    static constexpr std::size_t kPerPump = 4;                   // textures made at a time

    void set_functions(Textures textures, Decode decode);
    // The picture of `path`, no longer than `side` on its longer side, or null while there is none: asking reads it.
    // `stamp` is of the file as the scan saw it: another one reads it again, and the old picture stays until then.
    const ThumbnailPicture* get(const std::string& path, std::uint64_t stamp, int side);
    // It is not looked at any more: if it was still waiting it is not read, and what was read may make room.
    void release(const std::string& path, bool large = false);
    // Once a build, after it asked for its tiles: the tiles not asked for since the last call are released, whatever
    // showed them (a grid, a list) and whether it was declared again or not.
    void end_build();
    // Takes what the thread finished and starts it on what is waiting. True: something to draw changed.
    bool pump();
    bool busy() const;  // something asked for is still to come
    bool failed(const std::string& path, bool large = false) const;
    void clear();
    std::size_t bytes() const { return bytes_; }
    std::size_t held() const;             // pictures with a texture
    int reads() const { return reads_; }  // files handed to the thread, ever

private:
    struct Entry {
        ThumbnailPicture picture;
        std::uint32_t texture = 0;
        std::size_t bytes = 0;
        std::uint64_t stamp = 0;  // of the file the picture (or the failure) is of
        std::uint64_t wanted = 0;
        std::uint64_t used = 0;
        int side = 0;
        bool shown = false;
        bool waiting = false;  // queued, being read, or read and not yet uploaded
        bool failed = false;
        bool listed = false;           // in listed_
        std::uint64_t askedIn = 0;     // the build that last asked for it
        std::uint64_t countedIn = 0;   // the end_build() that last kept it
    };
    struct Ask {
        std::string path;
        bool large = false;
        int side = 0;
        std::uint64_t stamp = 0;
    };
    struct Read {
        Ask ask;
        Image image;  // scaled
        int width = 0, height = 0;
    };

    void drop_texture(Entry& e);
    void make_room();

    Textures textures_;
    Decode decode_;
    std::unordered_map<std::string, Entry> entries_[2];  // tiles, large
    std::vector<Ask> queue_;                             // the last asked for is read first
    std::vector<std::string> listed_;                    // the tiles asked for and not released since
    std::uint64_t build_ = 1;
    std::deque<Read> arrived_;
    BackgroundJob<std::vector<Read>> job_;
    std::size_t bytes_ = 0;
    std::uint64_t clock_ = 0;
    int reads_ = 0;
};

}  // namespace fa::editor
