// The audio documents of a project (*.song.json, *.sfx.json, *.audio.json): parse_song, parse_sfx, parse_audio_doc and
// parse_audio_step on the JSON of the input. Every problem is an issue with a JSON pointer, never a crash; a document that
// parses must have the lists its schema promises. Nothing is rendered.
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/audio/audio_doc.h"
#include "fa/audio/sfx.h"
#include "fa/audio/song.h"
#include "fa/core/json.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    auto json = fa::parse_json(fa::fuzz::as_text(data, size));
    if (!json) return 0;
    {
        std::vector<fa::SongIssue> issues;
        (void)fa::parse_song(*json, "fuzz.song.json", &issues);
    }
    {
        std::vector<fa::SfxIssue> issues;
        (void)fa::parse_sfx(*json, "fuzz.sfx.json", &issues);
    }
    {
        std::vector<fa::AudioDocIssue> issues;
        (void)fa::parse_audio_doc(*json, "fuzz.audio.json", &issues);
        (void)fa::parse_audio_step(*json, "/steps/0", &issues);
    }
    return 0;
}
