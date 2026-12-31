// The small pictures on the nodes of the Graph panel. One atlas texture holds them; each is computed on the processor by
// GraphNodePreviews on a worker thread, at most one job at a time and one job started a frame, only for the nodes asked
// for and only when what feeds them changed.
#pragma once

#include <array>
#include <atomic>
#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/json.h"
#include "fa/tooling/material_graph_eval.h"
#include "image_picture.h"

namespace fa::editor {

inline constexpr int kGraphThumbSide = 96;     // pixels
inline constexpr int kGraphThumbColumns = 10;  // of the atlas, which is square: 100 pictures, the least used one goes
inline constexpr int kGraphThumbSlots = kGraphThumbColumns * kGraphThumbColumns;

class GraphThumbs {
public:
    // `store` outlives this. threaded = false: a job runs inside update() (tests).
    explicit GraphThumbs(PictureStore& store, bool threaded = true);
    ~GraphThumbs();
    GraphThumbs(const GraphThumbs&) = delete;
    GraphThumbs& operator=(const GraphThumbs&) = delete;

    // What the pictures are of. `document` is read (and copied) only when `revision` or `salt` (another number when
    // files changed) is not the one of the program held, and no job is running.
    void set_document(const std::string& projectDir, const std::string& material, const Json* document,
                      std::uint64_t revision, std::uint64_t salt);
    // Once a frame: takes what the worker finished and starts at most one job for `wanted` (nodes on screen).
    // True: a picture or a reason changed. Of more nodes than the atlas has room for, the first ones get a picture and
    // the rest a reason.
    bool update(const std::vector<std::string>& wanted);
    // A job is running, or a node of the last `wanted` has no current picture yet.
    bool busy() const { return running_ || stale_; }
    void clear();

    struct Picture {
        std::uint32_t view = 0;  // 0: nothing to draw (yet)
        std::array<float, 2> uv0{0, 0}, uv1{0, 0};
        std::string why;  // why there is none, "" while one is being made or when there is one
    };
    Picture picture(const std::string& node) const;

    int made() const { return made_; }  // pictures computed since the start (the tests count them)
    int jobs() const { return jobCount_; }

    // What a picture of each node of a material document depends on, as one number: its type, values, the param or
    // texture it reads and everything linked into it. Exposed for the tests.
    static std::map<std::string, std::uint64_t> node_hashes(const Json& document, std::uint64_t salt);

private:
    struct Program {
        std::shared_ptr<const GraphNodePreviews> previews;  // null: the material does not compile (error)
        std::string error;
        std::map<std::string, std::uint64_t> hashes;
    };
    struct Job {
        // in
        std::string projectDir, material;
        Json document;  // of a job that compiles
        std::uint64_t salt = 0, revision = 0;
        std::shared_ptr<const Program> program;  // of a job that renders
        std::string node;
        // out
        Image image;
        std::atomic<bool> done{false};
    };
    struct Entry {
        std::uint64_t hash = 0;
        int slot = -1;
        std::string why;
        std::uint64_t used = 0;
    };
    static void run(Job& job);
    void start(std::unique_ptr<Job> job);
    bool finish();
    void join();
    int take_slot();  // -1: every slot holds a picture the panel shows now
    void put(const std::string& node, std::uint64_t hash, const Image& image);

    PictureStore& store_;
    bool threaded_;
    std::string projectDir_, material_;
    const Json* document_ = nullptr;  // only between set_document and update
    std::uint64_t revision_ = 0, salt_ = 0;
    std::shared_ptr<const Program> program_;
    std::uint64_t programRevision_ = 0, programSalt_ = 0;
    std::unique_ptr<Job> job_;
    std::thread worker_;
    bool running_ = false, stale_ = false;
    std::map<std::string, Entry> entries_;
    std::vector<std::string> slots_;  // whose picture each slot holds, "": free
    std::uint64_t texture_ = 0, tick_ = 0;
    int made_ = 0, jobCount_ = 0;
};

}  // namespace fa::editor
