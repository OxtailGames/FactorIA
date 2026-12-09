#include "fa/ai/review_ab.h"

#include <cctype>
#include <string_view>

#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "review_util.h"
#include "util.h"

namespace fa::ai {

using namespace util;

namespace {

const char* kSystem = "You are the art director of a game and you judge two pictures of it against a reference. You "
                      "are given three images in this "
                      "order: the REFERENCE (what the game should look like: its colours, light, level of detail, "
                      "shapes and layout), then "
                      "\"Picture 1\" and \"Picture 2\", two pictures of the game. You do not know which is the older "
                      "one and it does not matter.\n"
                      "Say which of Picture 1 and Picture 2 is CLOSER to the reference in look and layout. Judge what "
                      "you see, not what the pictures "
                      "might have been meant to be; a picture that is broken, empty or has lost things the other one "
                      "shows is not closer. If you "
                      "really cannot tell them apart, answer \"same\": do not guess, and do not prefer a picture "
                      "because of its position.\n"
                      "Answer with ONE JSON object in a ```json fenced block and nothing else:\n"
                      "{\"closer\": 1 or 2 or \"same\", \"dimension\": \"what decided it: palette, value, saturation, "
                      "silhouette, detail, layout...\", "
                      "\"why\": \"one or two sentences\"}";

// The reply as {picked: 1 | 2 | 0 (same)}; false when it is not the JSON the judge needs.
bool parse_answer(const std::string& text, BlindAbAnswer& out) {
    const Json reply = parse(review::json_object_in(text));
    if (!reply.is_object()) return false;
    const Json* closer = child(reply, "closer");
    if (!closer) return false;
    int picked = -1;
    if (closer->is_number_integer()) {
        const long long n = closer->get<long long>();
        if (n == 1 || n == 2) picked = int(n);
    } else if (closer->is_string()) {
        const std::string s = to_lower(trim(closer->get<std::string>()));
        if (s == "1" || s == "picture 1")
            picked = 1;
        else if (s == "2" || s == "picture 2")
            picked = 2;
        else if (s == "same" || s == "tie" || s == "equal")
            picked = 0;
    }
    if (picked < 0) return false;
    out.picked = picked;
    out.dimension = str(reply, "dimension");
    out.why = str(reply, "why");
    return true;
}

std::string quote_text(const std::string& text) {
    std::string head = text.substr(0, 300);
    return "\"" + head + (text.size() > 300 ? "...\"" : "\"");
}

// The critic's words name the pictures by the place it saw them in ("Picture 1 has warmer light"), which means a different picture in
// each of the two questions. The sentence the caller reads names the pictures by what they are: "Picture 1" and "Picture 2" (any case,
// not followed by another digit) become "the earlier picture" or "the new picture" for the order of this answer.
std::string name_the_pictures(const std::string& text, bool beforeIsFirst) {
    std::string out;
    std::size_t i = 0;
    while (i < text.size()) {
        const bool atWord = i == 0 || !std::isalnum(static_cast<unsigned char>(text[i - 1]));
        if (atWord && i + 9 <= text.size() && to_lower(text.substr(i, 8)) == "picture " &&
            (text[i + 8] == '1' || text[i + 8] == '2') &&
            (i + 9 == text.size() || !std::isdigit(static_cast<unsigned char>(text[i + 9])))) {
            const bool isBefore = (text[i + 8] == '1') == beforeIsFirst;
            out += isBefore ? "the earlier picture" : "the new picture";
            i += 9;
            continue;
        }
        out += text[i++];
    }
    return out;
}

}  // namespace

Json BlindAbResult::to_json() const {
    Json list = Json::array();
    for (const BlindAbAnswer& a : answers)
        list.push_back(Json::object({{"order", a.order},
                                     {"picked", a.picked},
                                     {"closer", a.closer},
                                     {"dimension", a.dimension},
                                     {"why", a.why}}));
    return Json::object({{"winner", winner}, {"answers", list}, {"why", why}, {"costUsd", costUsd}});
}

Result<BlindAbResult> blind_ab(const AiConfig& cfg, const BlindAbInput& input, TextModelOptions options) {
    BlindAbResult result;
    options.role = kRoleArtCritic;
    // The cost is what the model reports for each call; the caller's own meter still gets every call.
    auto callerUsage = options.onUsage;
    options.onUsage = [&result, callerUsage](const Usage& usage, double costUsd) {
        result.costUsd += costUsd;
        if (callerUsage) callerUsage(usage, costUsd);
    };
    TextModelInfo modelInfo;
    auto model = make_vision_model(cfg, options, &modelInfo);
    if (!model.ok())
        return make_error("The blind A/B needs a vision model for the artCritic role, and " + model.error().message,
                          model.error().hint);

    ImageData pictures[3];
    const std::filesystem::path* files[3] = {&input.reference, &input.before, &input.after};
    const char* names[3] = {"reference", "the picture before", "the picture after"};
    for (int i = 0; i < 3; ++i) {
        auto img = review::picture_for_model(*files[i], nullptr, input.limits);
        if (!img.ok())
            return make_error(std::string("Cannot send ") + names[i] + " to the model: " + img.error().message,
                              img.error().hint.empty() ? "Pass PNG, JPEG, WebP or GIF pictures." : img.error().hint);
        pictures[i] = *img;
    }

    // Which picture goes first in the first question: the first hex digit of the hash of the three pictures. The second question
    // always has the other order.
    const std::string digest = sha256_hex(pictures[0].base64 + "|" + pictures[1].base64 + "|" + pictures[2].base64);
    const int digit = std::isdigit(static_cast<unsigned char>(digest[0])) ? digest[0] - '0' : digest[0] - 'a' + 10;
    const bool beforeFirst = (digit & 1) == 0;

    for (int round = 0; round < 2; ++round) {
        const bool before1 = (round == 0) == beforeFirst;  // before is Picture 1 in this question
        const ImageData& first = before1 ? pictures[1] : pictures[2];
        const ImageData& second = before1 ? pictures[2] : pictures[1];
        std::string user = "Images, in order: 1 the reference, 2 Picture 1, 3 Picture 2.\nWhich of Picture 1 and "
                           "Picture 2 is closer to the "
                           "reference?";
        if (!input.focus.empty())
            user += "\nLook at the " + input.focus +
                    " first; a picture that gets it closer but makes the rest clearly worse is not closer.";
        auto answer = (*model)(kSystem, user, {pictures[0], first, second});
        if (!answer.ok())
            return make_error("The " + modelInfo.role + " model (" + modelInfo.provider + "/" + modelInfo.model +
                                  ") did not answer the blind A/B: " + answer.error().message,
                              answer.error().hint.empty()
                                  ? "Check `factoria ai providers` for the role 'artCritic', and "
                                    "that its model accepts pictures."
                                  : answer.error().hint);
        BlindAbAnswer a;
        if (!parse_answer(*answer, a))
            return make_error(
                "The " + modelInfo.role +
                    " model did not answer the blind A/B with the JSON the judge needs "
                    "({closer: 1 | 2 | \"same\", dimension, why}); it said " +
                    quote_text(*answer) + ". No winner is chosen.",
                "Call it again, or point the \"artCritic\" role at a stronger vision model (docs/AI_PROVIDERS.md).");
        a.order = before1 ? "before-first" : "after-first";
        a.closer = a.picked == 0 ? "same" : ((a.picked == 1) == before1 ? "before" : "after");
        result.answers.push_back(std::move(a));
    }

    const BlindAbAnswer& x = result.answers[0];
    const BlindAbAnswer& y = result.answers[1];
    if (x.closer == y.closer && x.closer != "same") {
        result.winner = x.closer;
        // `answers` keep the critic's words as it said them; this sentence names the pictures by what they are.
        result.why = name_the_pictures(x.why, x.order == "before-first");
        const std::string yWhy = name_the_pictures(y.why, y.order == "before-first");
        if (!yWhy.empty() && yWhy != result.why) result.why += (result.why.empty() ? "" : " ") + yWhy;
    } else {
        result.winner = "tie";
        result.why = x.closer == y.closer ? "Both answers said the pictures are the same."
                     : (x.closer == "same" || y.closer == "same")
                         ? "One answer could not tell the pictures apart, so neither wins."
                         : "The two answers picked different pictures when their order was swapped (position bias), so "
                           "neither wins.";
    }
    return result;
}

}  // namespace fa::ai
