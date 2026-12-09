// A blind A/B between two pictures of the game, judged against a reference (review.fix_step uses it; the build loop of M84 too).
//
// The art critic (role artCritic, one vision call with no tools) sees the reference and the two pictures as "Picture 1" and "Picture 2"
// with nothing that says which is the earlier one, and says which is closer to the reference. Models favour the first or the second
// picture whatever it shows, so the question is asked twice with the two pictures swapped, and a picture wins only when both answers
// pick it. Which of the two goes first in the first question comes from a hash of the three pictures (no random number: the same
// pictures give the same order), and both orders are always asked.
#pragma once

#include <filesystem>
#include <string>
#include <vector>

#include "fa/ai/config.h"
#include "fa/ai/text_model.h"
#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::ai {

struct BlindAbInput {
    std::filesystem::path reference;  // the picture the game should look like
    std::filesystem::path before;     // the picture A: the game as it was
    std::filesystem::path after;      // the picture B: the game after the change
    // What the author cares most about ("palette", "silhouette"...): the critic looks at it first, but a change that makes the rest
    // clearly worse does not win. Empty = the overall look.
    std::string focus;
    // The project's importLimits for a picture too large to shrink (default limits otherwise).
    ImportLimits limits;
};

// One answer of the critic, with the pictures in the order it saw them.
struct BlindAbAnswer {
    std::string order;      // "before-first" or "after-first": which picture was shown as Picture 1
    int picked = 0;         // the number the critic gave: 1, 2, or 0 for "same"
    std::string closer;     // the same, unshuffled: "before", "after" or "same"
    std::string dimension;  // what decided it, in the critic's words (may be empty)
    std::string why;        // one or two sentences
};

struct BlindAbResult {
    std::string winner;                  // "before", "after" or "tie": a picture wins only when BOTH answers pick it
    std::vector<BlindAbAnswer> answers;  // always two: the first order, then the swapped one
    std::string
        why;  // the reasons of the two answers ("Picture 1/2" in them renamed to "the earlier/new picture"), or why they were a tie
    double costUsd = 0;  // what the two calls cost (as the model's usage reports it)
    Json to_json() const;
};

// Asks the artCritic model (options.role is forced to artCritic) twice. Error (with a hint): no vision model for the role, a picture
// that cannot be read, a failed call, or an answer that is not the JSON {closer, dimension, why}: the error quotes the answer, and
// no answer that does not parse ever counts as a winner. A cancelled call returns its error.
Result<BlindAbResult> blind_ab(const AiConfig& cfg, const BlindAbInput& input, TextModelOptions options = {});

}  // namespace fa::ai
