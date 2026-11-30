/* TinySoundFont implementation (single C translation unit): the SoundFont (.sf2) synthesizer behind fa/audio/soundfont.h.
 *
 * Its libm calls (pow, exp, log, tan, log10) are redirected to the shims of audio_tsf_math.cpp, which use the synth's own
 * correctly-rounded-arithmetic versions, so a SoundFont renders the same samples on every platform like the rest of the audio code. */
#include <stdlib.h>
#include <string.h>

#define TSF_NO_STDIO
double fa_tsf_pow(double a, double b);
float fa_tsf_powf(float a, float b);
float fa_tsf_expf(float x);
double fa_tsf_log(double x);
double fa_tsf_tan(double x);
double fa_tsf_log10(double x);
float fa_tsf_sqrtf(float x);
#define TSF_POW fa_tsf_pow
#define TSF_POWF fa_tsf_powf
#define TSF_EXPF fa_tsf_expf
#define TSF_LOG fa_tsf_log
#define TSF_TAN fa_tsf_tan
#define TSF_LOG10 fa_tsf_log10
#define TSF_SQRT fa_tsf_sqrtf
#define TSF_SQRTF fa_tsf_sqrtf
#define TSF_IMPLEMENTATION
/* MSVC: no warnings from the vendored implementation compiled here (its flow-analysis warnings, such as C4701
 * and C4702, are reported in this file under /WX; external/ is not edited). */
#if defined(_MSC_VER)
#pragma warning(push, 0)
#endif
#include "tsf.h"
#if defined(_MSC_VER)
#pragma warning(pop)
#endif

/* The region of every preset cut to the sample data (the `sampleCount` 16-bit samples TinySoundFont loaded). TinySoundFont adds the
 * header's start/end and the address-offset generators of the zones (instrument and preset level, fine and coarse) in unsigned
 * arithmetic and plays the samples from `offset` while the position is below `end`, interpolating with the NEXT sample: a region
 * that ends at the last sample (or, when the sum wraps or is 0, at `sampleCount`) reads one float past the buffer. A region that
 * starts at or after its end plays nothing. So the end is cut to `sampleCount - 1`; nothing else of a region can leave the buffer
 * (the loop end is cut to `sampleCount` by TinySoundFont and a loop is used only when its start is below its end). */
void fa_tsf_limit_regions(tsf* f, unsigned int sampleCount) {
    int i, j;
    if (!f || sampleCount == 0) return;
    for (i = 0; i < f->presetNum; i++) {
        struct tsf_preset* p = &f->presets[i];
        for (j = 0; j < p->regionNum; j++) {
            struct tsf_region* r = &p->regions[j];
            if (r->end > sampleCount - 1) r->end = sampleCount - 1;
            if (r->loop_end > sampleCount) r->loop_end = sampleCount;
        }
    }
}
