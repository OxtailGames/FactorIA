// Text to mouth shapes for the viseme analysis (visemes.h): grapheme-to-phoneme rules for Spanish and English, the phoneme to
// viseme table and the split of a text into syllables. Internal to engine/audio (the tests include it).
//
// The phoneme set is a small ARPAbet-like one (docs/animation/ANIMATION_FACES.md, "Making a visemes track"): the mouth only
// cares about what the lips, jaw and tongue tip show, so "good enough" rules are enough; English has an exception list of the
// most common words because its spelling is not phonemic. Deterministic: no tables built from locale or clock.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/scene/viseme.h"

namespace fa::audio_detail {

// Vowels first (the nuclei of syllables); the last five vowels are diphthongs (two mouth shapes).
enum class Ph : std::uint8_t {
    aa,
    ae,
    ah,
    ao,
    eh,
    er,
    ih,
    iy,
    uh,
    uw,
    ay,
    aw,
    oy,
    ow,
    ey,
    p,
    b,
    t,
    d,
    k,
    g,
    f,
    v,
    th,
    dh,
    s,
    z,
    sh,
    zh,
    hh,
    ch,
    jh,
    m,
    n,
    ng,
    l,
    r,
    rr,
    w,
    y,
    x,
    ny,
    Count
};
inline constexpr int kPhCount = int(Ph::Count);

inline bool ph_is_vowel(Ph p) { return int(p) <= int(Ph::ey); }

struct PhInfo {
    const char* name;  // "aa", "sh"...
    Viseme viseme;     // the shape
    float weight;      // how far the mouth goes into it
    Viseme viseme2;    // a diphthong's second shape (sil = none)
    float weight2;
    bool silent;  // true: no shape of its own (h): the mouth stays where it is
};
const PhInfo& ph_info(Ph p);
// "k eh s ao": the names of the phonemes separated by spaces.
std::string phonemes_text(const std::vector<Ph>& phonemes);

enum class G2pLanguage { en, es, generic };
// "en", "es" ("en-US", "es_MX", any case) -> true and the language; any other text -> false and `generic` (Latin letters read as
// Spanish does: near-phonemic).
bool g2p_language_from(std::string_view language, G2pLanguage& out);

// The phonemes of one word. `word` is UTF-8 letters (any case; accents allowed), no spaces or punctuation.
std::vector<Ph> word_phonemes(std::string_view word, G2pLanguage language);

struct TextSyllable {
    std::vector<Ph> onset;
    Ph nucleus = Ph::aa;
    std::vector<Ph> coda;
    int pauseAfter = 0;  // 0 none, 1 comma-like, 2 full stop-like (the text had punctuation or a line end right after)
};
struct TextPlan {
    std::vector<TextSyllable> syllables;
    std::size_t words = 0;
    std::size_t skipped = 0;  // characters with no sound rule (digits, other scripts) that were left out
};
// Splits `text` into words and punctuation, reads each word with the rules of `language` and cuts it into syllables.
TextPlan plan_text(std::string_view text, G2pLanguage language);
// The syllables of one word's phonemes (consonants before the first vowel are the onset of the first syllable, consonants after the
// last one the coda of the last). A word without vowels gives none.
std::vector<TextSyllable> syllabify(const std::vector<Ph>& phonemes);

}  // namespace fa::audio_detail
