// The classic methods of tilemap.generate (`method`: rooms, caves, walk, maze): the arguments that belong to them, the glyphs their four
// kinds of cell become, and the run that makes a level with fa::levelgen::LevelGenerator, judges it with judge_filled_grid (the
// constraints and the reachability check of the wfc method) and retries with the next derived seed when it is refused.
// wfc_commands.cpp owns the command and the job; it keeps a ClassicRun in its GenRun and calls these functions.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/scene/level_gen.h"
#include "level_gen_common.h"

namespace fa::level_gen_detail {

// The `method` argument: "wfc" when left out, else one of "wfc", "rooms", "caves", "walk", "maze" (a typo is refused with a suggestion).
std::string method_arg(const Json& a);
bool is_classic_method(const std::string& method);

// Refuses what belongs to the other kind of method, each with the JSON pointer and what to do instead: `model`, `n`, `symmetry`,
// `periodic`, `periodicInput` and `terrains` with a classic method; `rooms`, `caves`, `walk`, `maze` (other than the method's own) and
// `preview` with wfc.
void check_method_arguments(const Json& a, const std::string& method);

// What a classic generation needs from the command: the arguments it shares with the wfc method, already checked.
struct ClassicCommon {
    int width = 0;
    int height = 0;
    std::uint64_t seed = 0;
    int maxAttempts = 10;
    long long maxWork = 0;
    const Tilemap* into = nullptr;
    std::uint64_t heldBytes = 0;  // memory the other running generations hold
};

// The glyphs of the four kinds of cell (LevelCell order: wall, floor, corridor, door) from `a["legend"]`, with the errors of a classic
// method ('/legend/wall' is missing, a glyph that is not defined...): `sample` gets the glyphs (symbol i = sample.glyphs.glyphs[i]) and
// symbolOf[kind] the symbol of each kind. Used by level.generate_progression too. Throws CommandError("invalid_argument").
void classic_glyphs(Engine::Impl& I, const Json& a, SampleData& sample, int symbolOf[4]);

class ClassicRun {
public:
    ClassicRun(const ClassicRun&) = delete;
    ClassicRun& operator=(const ClassicRun&) = delete;

    // Checks everything (method options, legend, constraints, reachability, memory) and builds the glyphs: `sample` gets the glyphs the
    // grid of a classic level is made of (symbol i = sample.glyphs.glyphs[i]), `view`, `cons` and `reach` are filled in. The three
    // references are members of the caller's GenRun and must outlive the returned object. Throws CommandError("invalid_argument").
    static std::unique_ptr<ClassicRun> create(Engine::Impl& I, const Json& a, const std::string& method,
                                              const ClassicCommon& common, SampleData& sample, ModelView& view,
                                              Constraints& cons, ReachSpec& reach);

    // Does about `work` units of work (the units of LevelGenerator::step, plus the cost of judging a finished grid), starting the next
    // attempt when one is refused. True when a level was accepted. Throws CommandError("generation_failed") when every attempt was
    // refused; stops at `maxWork` (over_work()) instead of throwing, so the command can say how much it used.
    bool step(std::int64_t work);
    bool over_work() const { return overWork_; }

    double progress() const;  // 0..1, never goes down, 1 only when done
    int attempts() const;     // attempts started (1-based count)
    int rejected() const { return rejected_; }
    std::int64_t work_total() const { return banked_ + (gen_ ? gen_->work() : 0); }
    std::uint64_t memory_bytes() const { return memoryBytes_; }
    const std::string& method() const { return method_; }
    int cell_count() const { return width_ * height_; }

    // The rows of the level as the generator holds it now (the preview of a step), in the glyphs of the result.
    Json preview_rows() const;
    // The rows of a grid of symbols.
    Json rows_of(const std::vector<int>& symbols) const;

    // After the level is accepted:
    const std::vector<int>& cells() const {
        return cells_;
    }  // the symbols, with the markers of constraints.place written in
    const GridJudgement& judgement() const { return judgement_; }
    // {method, options, attempt, rooms, doors, links, deadEnds}: the extra fields of the result (cell coordinates of the level).
    Json layout_json() const;
    int attempt_used() const { return attempt_ + 1; }

private:
    ClassicRun() = default;
    void start_attempt();

    levelgen::LevelOptions options_;
    Json optionsJson_ = Json::object();  // the options as they apply (defaults filled in), echoed in the result
    std::string method_;
    int width_ = 0, height_ = 0;
    std::uint64_t seed_ = 0;
    int maxAttempts_ = 10;
    long long maxWork_ = 0;
    SampleData* sample_ = nullptr;
    const Constraints* cons_ = nullptr;
    const ReachSpec* reach_ = nullptr;
    int symbolOf_[4] = {0, 0, 0, 0};  // LevelCell -> symbol

    std::unique_ptr<levelgen::LevelGenerator> gen_;
    int attempt_ = 0;  // 0-based index of the attempt running (or of the one accepted)
    int rejected_ = 0;
    std::int64_t banked_ = 0;  // work of the attempts that ended
    bool overWork_ = false;
    bool finished_ = false;
    mutable double lastProgress_ = 0.0;  // progress() never goes down
    std::uint64_t memoryBytes_ = 0;
    std::string lastWhy_;

    std::vector<int> cells_;
    GridJudgement judgement_;
    levelgen::LevelLayout layout_;
};

}  // namespace fa::level_gen_detail
