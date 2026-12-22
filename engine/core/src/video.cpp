// This translation unit owns the pl_mpeg implementation for the whole engine. Other modules must not include pl_mpeg.h.
#define PL_MPEG_IMPLEMENTATION
#define PLM_NO_STDIO
#include <stddef.h>  // pl_mpeg.h only includes these itself when it uses stdio
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

// pl_mpeg's motion compensation (plm_video_process_macroblock) checks that a predicted block starts inside its plane, but
// a half-pixel motion vector also reads the row below and the column right of the block: with a corrupt vector it reads
// up to one row of the plane plus one byte past the end of the last plane of its frame allocation (found by the fuzz
// target `video`; upstream at c871f2b has no fix). Every pl_mpeg allocation therefore gets a zeroed tail of 1/64 of its
// size plus 64 bytes. That is more than a row of any plane: the frames are one allocation of at least 72 rows of the luma
// width (three frames of 16 luma rows and their two chroma planes), and a row of chroma is half a row of luma. Zeroes keep
// the pixels of a corrupt stream deterministic. Remove these wrappers when pl_mpeg bounds that read itself.
static size_t fa_plm_padded_size(size_t size) { return size + size / 64 + 64; }
static void* fa_plm_malloc(size_t size) {
    auto* bytes = static_cast<unsigned char*>(malloc(fa_plm_padded_size(size)));
    if (bytes) memset(bytes + size, 0, fa_plm_padded_size(size) - size);
    return bytes;
}
static void* fa_plm_realloc(void* old, size_t size) {
    auto* bytes = static_cast<unsigned char*>(realloc(old, fa_plm_padded_size(size)));
    if (bytes) memset(bytes + size, 0, fa_plm_padded_size(size) - size);
    return bytes;
}
#define PLM_MALLOC(sz) fa_plm_malloc(sz)
#define PLM_FREE(p) free(p)
#define PLM_REALLOC(p, sz) fa_plm_realloc(p, sz)

// MSVC: no warnings from the vendored implementation compiled here (its flow-analysis warnings, such as C4701
// and C4702, are reported in this file under /WX; external/ is not edited).
#if defined(_MSC_VER)
#pragma warning(push, 0)
#endif
#include <pl_mpeg_checked.h>  // pl_mpeg.h with one bound added (engine/core/CMakeLists.txt)
#if defined(_MSC_VER)
#pragma warning(pop)
#endif

#include "fa/core/features.h"
#include "fa/core/video.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <string>

namespace fa {

namespace {
constexpr double kAudioLeadTime = 0.1;    // seconds of audio pl_mpeg decodes ahead of the video
constexpr double kMaxPendingAudio = 2.0;  // seconds of decoded audio kept waiting for take_audio()
constexpr int kMaxDimension = 8192;

// The number of pictures in the video stream: a pass over the demuxed video packets counting picture start codes
// (00 00 01 00), no decoding. pl_mpeg's own duration is the time stamp of the last packet that has one, which for a file
// whose pictures are small is long before the end.
std::uint64_t count_pictures(std::uint8_t* data, std::size_t size) {
    plm_demux_t* demux = plm_demux_create(plm_buffer_create_with_memory(data, size, FALSE), TRUE);
    std::uint64_t count = 0;
    std::uint32_t window = 0xffffffffu;
    while (plm_packet_t* packet = plm_demux_decode(demux)) {
        if (packet->type != PLM_DEMUX_PACKET_VIDEO_1) continue;
        for (std::size_t i = 0; i < packet->length; ++i) {
            window = (window << 8) | packet->data[i];
            if (window == 0x00000100u) ++count;
        }
    }
    plm_demux_destroy(demux);
    return count;
}

// ---- seeking --------------------------------------------------------------------------------------------------------
// pl_mpeg's plm_seek -> plm_seek_frame -> plm_demux_seek is not safe on a hostile file (CVE-2026-130833, no fixed upstream
// version): while it looks for an intra picture it loops `for (size_t i = 0; i < packet->length - 6; ...)`, so a packet
// whose payload is shorter than 6 bytes (a stream can hold one anywhere, even inside the payload of another packet, since
// the scan looks for the start code bytes at any offset) wraps the bound to ~2^64 and reads `packet->data[i]` past the end
// of the file. external/ is not edited, so these three functions are copies of pl_mpeg's (same results on every file it
// handles, except files whose duration is unusable: they seek from the start) with the bound fixed and the casts of a
// double to an integer made total (an unusable duration or byte rate gave undefined behaviour there). Everything else the
// engine calls of pl_mpeg stays pl_mpeg's. When pl_mpeg is updated,
// compare them with the new plm_demux_seek, plm_seek_frame and plm_seek (external/VERSIONS.md says so).

// A double as a 64-bit byte count or offset: NaN is 0 and the rest is clamped (a file never has 10^15 bytes).
std::int64_t to_bytes(double v) {
    if (std::isnan(v)) return 0;
    return std::int64_t(std::clamp(v, -1.0e15, 1.0e15));
}

plm_packet_t* demux_seek(plm_demux_t* self, double seekTime, int type, int forceIntra) {
    if (!plm_demux_has_headers(self)) return nullptr;

    // Jump to a byte position that should have packets with time stamps within scanSpan seconds before seekTime (the file's
    // average byte rate, refined after each try), scan them for the last one that starts an intra picture and return it.
    // At most 32 tries, as in pl_mpeg: a file that needs more is broken.
    const double duration = plm_demux_get_duration(self, type);
    const double startTime = plm_demux_get_start_time(self, type);
    if (startTime == PLM_PACKET_INVALID_TS) return nullptr;
    const std::int64_t fileSize = std::int64_t(plm_buffer_get_size(self->buffer));
    const bool known = duration > 0 && std::isfinite(duration);
    std::int64_t byteRate = known ? to_bytes(double(fileSize) / duration) : 0;
    if (!known) plm_demux_buffer_seek(self, 0);  // no usable length: scan from the start

    double curTime = self->last_decoded_pts;
    double scanSpan = 1;
    // A byte rate over no time at all (two scans that end at the same time stamp, as at the end of a file): pl_mpeg's
    // conversion of that infinite rate to an integer overflows, and its next jump lands at the start of the file on
    // every platform, from where the search converges. This copy jumps there on purpose and keeps the last rate.
    bool fromStart = false;
    auto rate = [&](double bytes, double seconds) {
        const double r = bytes / seconds;
        if (std::isfinite(r)) return to_bytes(r);
        fromStart = true;
        return byteRate;
    };
    seekTime = std::clamp(std::isnan(seekTime) ? 0.0 : seekTime, 0.0, known ? duration : 0.0) + startTime;

    for (int retry = 0; retry < 32; ++retry) {
        bool foundPacketWithPts = false;
        bool foundPacketInRange = false;
        std::int64_t lastValidPacketStart = -1;
        double firstPacketTime = PLM_PACKET_INVALID_TS;
        const std::int64_t curPos = std::int64_t(plm_buffer_tell(self->buffer));

        // Estimate the byte offset and jump to it (inside the file, 256 bytes before its end at the latest).
        const std::int64_t offset = to_bytes((seekTime - curTime - scanSpan) * double(byteRate));
        std::int64_t seekPos = fromStart ? 0 : std::min(curPos + offset, fileSize - 256);
        seekPos = std::max<std::int64_t>(seekPos, 0);
        fromStart = false;
        plm_demux_buffer_seek(self, std::size_t(seekPos));

        while (plm_buffer_find_start_code(self->buffer, type) != -1) {
            const std::int64_t packetStart = std::int64_t(plm_buffer_tell(self->buffer));
            plm_packet_t* packet = plm_demux_decode_packet(self, type);
            if (!packet || packet->pts == PLM_PACKET_INVALID_TS) continue;

            // A packet outside [seekTime - scanSpan, seekTime] ends the scan and refines the estimate for the next try.
            if (packet->pts > seekTime || packet->pts < seekTime - scanSpan) {
                foundPacketWithPts = true;
                byteRate = rate(double(seekPos - curPos), packet->pts - curTime);
                curTime = packet->pts;
                break;
            }
            if (!foundPacketInRange) {
                foundPacketInRange = true;
                firstPacketTime = packet->pts;
            }

            // The packet that holds an intra picture (picture_coding_type 1 in the 3 bits after the temporal reference):
            // the loop stops 6 bytes before the end, and a packet shorter than that holds none (pl_mpeg wrapped here).
            if (forceIntra) {
                for (std::size_t i = 0; i + 6 < packet->length; ++i) {
                    if (packet->data[i] == 0x00 && packet->data[i + 1] == 0x00 && packet->data[i + 2] == 0x01 &&
                        packet->data[i + 3] == 0x00) {
                        if ((packet->data[i + 5] & 0x38) == 8) lastValidPacketStart = packetStart;
                        break;
                    }
                }
            } else {
                lastValidPacketStart = packetStart;
            }
        }

        // An intra picture in range: go back to its packet and decode it again.
        if (lastValidPacketStart != -1) {
            plm_demux_buffer_seek(self, std::size_t(lastValidPacketStart));
            return plm_demux_decode_packet(self, type);
        }
        // The range was right but held no intra picture: widen it (files with few intra pictures).
        if (foundPacketInRange) {
            scanSpan *= 2;
            seekTime = firstPacketTime;
        } else if (!foundPacketWithPts) {
            // No packet with a time stamp: the end of the file; estimate the byte rate for it.
            byteRate = rate(double(seekPos - curPos), duration - curTime);
            curTime = duration;
        }
    }
    return nullptr;
}

plm_frame_t* seek_frame(plm_t* self, double time, int seekExact) {
    if (!plm_init_decoders(self) || !self->video_packet_type) return nullptr;
    const int type = self->video_packet_type;

    const double startTime = plm_demux_get_start_time(self->demux, type);
    const double duration = plm_demux_get_duration(self->demux, type);
    time = std::isnan(time) ? 0.0 : std::clamp(time, 0.0, duration > 0 ? duration : 0.0);

    plm_packet_t* packet = demux_seek(self->demux, time, type, TRUE);
    if (!packet) return nullptr;

    // No audio is written while the video is decoded.
    const int previousAudioPacketType = self->audio_packet_type;
    self->audio_packet_type = 0;

    // Clear the video buffer and decode the packet found.
    plm_video_rewind(self->video_decoder);
    plm_video_set_time(self->video_decoder, packet->pts - startTime);
    plm_buffer_write(self->video_buffer, packet->data, packet->length);
    plm_frame_t* frame = plm_video_decode(self->video_decoder);

    // To land on an exact picture, decode on from the intra picture just jumped to.
    if (seekExact) {
        while (frame && frame->time < time) frame = plm_video_decode(self->video_decoder);
    }

    self->audio_packet_type = previousAudioPacketType;
    if (frame) self->time = frame->time;
    self->has_ended = FALSE;
    return frame;
}

bool seek_to(plm_t* self, double time, int seekExact) {
    plm_frame_t* frame = seek_frame(self, time, seekExact);
    if (!frame) return false;
    if (self->video_decode_callback) self->video_decode_callback(self, frame, self->video_decode_callback_user_data);
    if (!self->audio_packet_type) return true;  // no audio: done

    // Sync the audio: demux on until the first audio packet with a time stamp after the current time, then decode enough of
    // it for the audio lead time.
    const double startTime = plm_demux_get_start_time(self->demux, self->video_packet_type);
    plm_audio_rewind(self->audio_decoder);
    while (plm_packet_t* packet = plm_demux_decode(self->demux)) {
        if (packet->type == self->video_packet_type) {
            plm_buffer_write(self->video_buffer, packet->data, packet->length);
        } else if (packet->type == self->audio_packet_type && packet->pts - startTime > self->time) {
            plm_audio_set_time(self->audio_decoder, packet->pts - startTime);
            plm_buffer_write(self->audio_buffer, packet->data, packet->length);
            plm_decode(self, 0);
            break;
        }
    }
    return true;
}
}  // namespace

struct VideoDecoder::Impl {
    std::shared_ptr<const std::vector<std::uint8_t>> bytes;  // pl_mpeg reads these without copying them
    plm_t* plm = nullptr;
    plm_frame_t* frame = nullptr;  // the last decoded picture (YCrCb), converted on demand
    mutable std::vector<std::uint8_t> rgba;
    mutable bool dirty = false;
    ~Impl() {
        if (plm) plm_destroy(plm);
    }
};

VideoDecoder::~VideoDecoder() = default;

Result<std::unique_ptr<VideoDecoder>> VideoDecoder::open(std::shared_ptr<const std::vector<std::uint8_t>> bytes,
                                                         std::string_view name, const ImportLimits& limits) {
    const std::string label(name);
    if (!feature_on(player_features(), Feature::Video))
        return feature_unavailable_error("Video '" + label + "'", Feature::Video, "the Video component");
    const std::string convert = "the engine plays MPEG-1 video with MP2 audio in an .mpg; convert any other video with "
                                "`factoria call assets.import "
                                "'{\"source\":\"movie.mp4\"}'` (needs ffmpeg: `factoria setup ffmpeg`), or by hand: "
                                "`ffmpeg -i in.mp4 -c:v mpeg1video "
                                "-c:a mp2 -f mpeg out.mpg`";
    if (!bytes || bytes->size() < 16)
        return Error{"Video '" + label + "' is empty or too short to be a video file.", convert};

    std::unique_ptr<VideoDecoder> d(new VideoDecoder());
    d->impl_ = std::make_unique<Impl>();
    Impl& im = *d->impl_;
    im.bytes = std::move(bytes);
    im.plm = plm_create_with_memory(const_cast<std::uint8_t*>(im.bytes->data()), im.bytes->size(), FALSE);
    if (!im.plm) return Error{"Video '" + label + "': the decoder could not be created (out of memory).", ""};
    if (!plm_has_headers(im.plm) || plm_get_num_video_streams(im.plm) < 1)
        return Error{"Video '" + label +
                         "' is not an MPEG-1 video in an MPEG program stream (.mpg): no video header was found.",
                     convert};

    VideoInfo& in = d->info_;
    in.width = plm_get_width(im.plm);
    in.height = plm_get_height(im.plm);
    in.fps = plm_get_framerate(im.plm);
    if (in.width <= 0 || in.height <= 0 || in.width > kMaxDimension || in.height > kMaxDimension || !(in.fps > 0))
        return Error{"Video '" + label + "' has an unusable picture size or frame rate (" + std::to_string(in.width) +
                         "x" + std::to_string(in.height) + ", " + std::to_string(in.fps) + " fps).",
                     "keep videos between 1x1 and 8192x8192 pixels"};
    // The header decides the size of our RGBA picture and of every picture decoded from here on: refuse it against the
    // project's limits before either exists. (pl_mpeg allocated its own frames when it read the header; its sides are 12 bits.)
    if (auto fit = check_image_size(limits, in.width, in.height, label); !fit.ok()) return fit.error();
    const std::uint64_t pictures = count_pictures(const_cast<std::uint8_t*>(im.bytes->data()), im.bytes->size());
    if (pictures == 0) return Error{"Video '" + label + "' has no pictures in its video stream.", convert};
    in.duration = double(pictures) / in.fps;
    in.hasAudio = plm_get_num_audio_streams(im.plm) > 0 && plm_get_samplerate(im.plm) > 0;
    in.sampleRate = in.hasAudio ? plm_get_samplerate(im.plm) : 0;

    im.rgba.assign(std::size_t(in.width) * in.height * 4, 0);
    for (std::size_t i = 3; i < im.rgba.size(); i += 4) im.rgba[i] = 255;

    plm_set_loop(im.plm, FALSE);  // looping is done by advance(), which keeps the audio and the clock in step
    plm_set_audio_lead_time(im.plm, kAudioLeadTime);
    plm_set_video_decode_callback(
        im.plm,
        [](plm_t*, plm_frame_t* f, void* user) {
            auto* self = static_cast<VideoDecoder*>(user);
            self->impl_->frame = f;
            self->impl_->dirty = true;
            ++self->pictureSerial_;
        },
        d.get());
    if (in.hasAudio)
        plm_set_audio_decode_callback(
            im.plm,
            [](plm_t*, plm_samples_t* s, void* user) {
                static_cast<VideoDecoder*>(user)->on_audio(s->interleaved, s->count, s->time);
            },
            d.get());
    if (!d->seek(0))
        return Error{"Video '" + label + "': no picture could be decoded from it (corrupt or truncated file).",
                     convert};
    return d;
}

bool VideoDecoder::seek(double t) {
    Impl& im = *impl_;
    const double dur = info_.duration, frameLen = 1.0 / info_.fps;
    t = std::clamp(std::isfinite(t) ? t : 0.0, 0.0, dur);
    // plm_seek shows the first picture that starts at or after its target; the one that covers `t` starts up to one
    // picture earlier, so aim just under that (the pictures lie a whole frame apart).
    double target = t <= 0 ? 0.0 : std::max(0.0, t - 0.75 * frameLen);
    target = std::min(target, std::max(0.0, dur - frameLen));

    audio_.clear();
    audioProduced_ = audioSkip_ = 0;
    audioFresh_ = true;
    epochStart_ = t;
    played_ = 0;
    ++audioEpoch_;
    if (!seek_to(im.plm, target, TRUE)) return false;
    time_ = t;
    ended_ = t >= dur;
    return true;
}

void VideoDecoder::decode_to(double target) {
    const double pt = plm_get_time(impl_->plm);
    if (target > pt) plm_decode(impl_->plm, target - pt);
}

void VideoDecoder::advance(double dt) {
    if (!(dt > 0) || !impl_ || ended_) return;
    const double dur = info_.duration;
    double remaining = dt;
    for (int pass = 0; remaining > 0 && pass < 64; ++pass) {
        const double room = std::max(0.0, dur - time_);
        const double seg = std::min(remaining, room);
        decode_to(time_ + seg);
        time_ = seg >= room ? dur : time_ + seg;
        played_ += seg;
        remaining -= seg;
        const bool exhausted = plm_has_ended(impl_->plm) != 0;
        if (time_ < dur && !exhausted) break;
        if (time_ < dur) {  // the stream ended before the length its time stamps promised
            played_ += dur - time_;
            remaining = std::max(0.0, remaining - (dur - time_));
            time_ = dur;
        }
        if (!loop_) {
            ended_ = true;
            break;
        }
        // Wrap: the audio of the pass is made exactly as long as the video of the pass, so it cannot drift per loop.
        if (info_.hasAudio) pad_audio_to(std::uint64_t(std::llround(played_ * info_.sampleRate)));
        ++loops_;
        plm_rewind(impl_->plm);
        time_ = 0;
    }
}

void VideoDecoder::pad_audio_to(std::uint64_t frames) {
    if (audioProduced_ < frames) {
        audio_.resize(audio_.size() + 2 * std::size_t(frames - audioProduced_), 0.0f);
        audioProduced_ = frames;
    } else if (audioProduced_ > frames) {
        // The audio ran past the video. Cut what still waits; what was handed out already is made up for by dropping
        // as much from the head of the next pass (audioProduced_ keeps counting it, so the timeline stays true).
        std::uint64_t excess = audioProduced_ - frames;
        const std::uint64_t cut = std::min<std::uint64_t>(excess, audio_.size() / 2);
        audio_.resize(audio_.size() - 2 * std::size_t(cut));
        audioProduced_ -= cut;
        audioSkip_ = excess - cut;
    }
}

void VideoDecoder::on_audio(const float* interleaved, std::size_t frames, double blockTime) {
    if (audioFresh_) {
        audioFresh_ = false;
        // The first block of an epoch need not start exactly where the epoch does: pad a late start, drop an early one.
        const double offset = blockTime - epochStart_;
        const auto n = std::uint64_t(std::llround(std::fabs(offset) * info_.sampleRate));
        if (offset > 0)
            pad_audio_to(n);
        else
            audioSkip_ = n;
    }
    if (audioSkip_ > 0) {
        const std::uint64_t drop = std::min<std::uint64_t>(audioSkip_, frames);
        audioSkip_ -= drop;
        interleaved += 2 * drop;
        frames -= std::size_t(drop);
    }
    audio_.insert(audio_.end(), interleaved, interleaved + 2 * frames);
    audioProduced_ += frames;
    const auto cap = std::size_t(kMaxPendingAudio * info_.sampleRate);
    if (audio_.size() / 2 > cap) audio_.erase(audio_.begin(), audio_.begin() + 2 * (audio_.size() / 2 - cap));
}

std::size_t VideoDecoder::take_audio(double lead, std::vector<float>& out) {
    if (!info_.hasAudio || audio_.empty()) return 0;
    const std::uint64_t waiting = audio_.size() / 2;
    const std::uint64_t taken = audioProduced_ - waiting;  // timeline index of audio_[0]
    const auto limit = std::uint64_t(std::max(0.0, (played_ + lead) * info_.sampleRate));
    if (limit <= taken) return 0;
    const std::size_t n = std::size_t(std::min<std::uint64_t>(waiting, limit - taken));
    out.insert(out.end(), audio_.begin(), audio_.begin() + 2 * n);
    audio_.erase(audio_.begin(), audio_.begin() + 2 * n);
    return n;
}

const std::uint8_t* VideoDecoder::picture() const {
    Impl& im = *impl_;
    if (im.dirty && im.frame) {
        plm_frame_to_rgba(im.frame, im.rgba.data(), info_.width * 4);
        im.dirty = false;
    }
    return im.rgba.data();
}

}  // namespace fa
