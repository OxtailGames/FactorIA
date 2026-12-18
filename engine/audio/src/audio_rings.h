// Lock-free structures between the game thread and the audio thread (private to fa_audio). They are deliberately the
// textbook versions: one producer, one consumer, fixed storage allocated up front, monotonic indexes. Nothing here
// blocks, allocates after construction or spins.
//
// The memory-ordering rule they all follow: whoever hands data to the other thread writes the data first and then
// publishes an index with a release store; the other thread reads that index with an acquire load before it reads the
// data. Handing a slot back (the consumer saying "I am done with it") is the same rule in the other direction.
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <vector>

namespace fa::audio_detail {

inline std::size_t round_up_pow2(std::size_t n) {
    std::size_t p = 1;
    while (p < n) p <<= 1;
    return p;
}

// A bounded single-producer single-consumer queue of trivially copyable values. The producer stages values with push()
// and makes them visible with commit(): a batch committed at once is seen by the consumer whole or not at all (the mixer
// applies the commands of one API call in the same block). The capacity is a power of two (rounded up).
template <class T>
class SpscRing {
public:
    explicit SpscRing(std::size_t capacity)
        : slots_(round_up_pow2(capacity < 2 ? 2 : capacity)), mask_(slots_.size() - 1) {}

    std::size_t capacity() const { return slots_.size(); }

    // ---- producer side
    // Room for this many more pushes. Acquire: the consumer's release of `read_` means it has finished copying the slots
    // before that index, so they may be overwritten.
    std::size_t free_space() const {
        return slots_.size() - std::size_t(staged_ - read_.load(std::memory_order_acquire));
    }
    bool push(const T& v) {
        if (free_space() == 0) return false;
        slots_[std::size_t(staged_ & mask_)] = v;
        ++staged_;
        return true;
    }
    // Publishes everything pushed so far. Release: the slot writes above happen-before the consumer's acquire of `write_`.
    void commit() { write_.store(staged_, std::memory_order_release); }

    // ---- consumer side
    // Acquire pairs with commit(): the values of every index below the loaded `write_` are visible.
    std::size_t size() const {
        return std::size_t(write_.load(std::memory_order_acquire) - read_.load(std::memory_order_relaxed));
    }
    bool empty() const { return size() == 0; }
    // The oldest value, or null. Valid until pop().
    const T* front() const {
        const std::uint64_t r = read_.load(std::memory_order_relaxed);  // only this thread writes read_
        if (r == write_.load(std::memory_order_acquire)) return nullptr;
        return &slots_[std::size_t(r & mask_)];
    }
    // Release: the copy out of the slot is finished before the producer may reuse it (see free_space()).
    void pop() { read_.store(read_.load(std::memory_order_relaxed) + 1, std::memory_order_release); }
    bool pop(T& out) {
        const T* f = front();
        if (!f) return false;
        out = *f;
        pop();
        return true;
    }

private:
    std::vector<T> slots_;
    std::size_t mask_;
    std::uint64_t staged_ = 0;             // producer only: pushed, maybe not committed
    std::atomic<std::uint64_t> write_{0};  // written by the producer (commit), read by both
    std::atomic<std::uint64_t> read_{0};   // written by the consumer (pop), read by both
};

// The latest value of something one thread writes and another reads, without either waiting: three slots, the writer
// owns one, the reader owns one, the third is "the middle" and the two trade theirs for it. The reader always gets a
// whole value (never one being written) and the newest one published.
template <class T>
class TripleBuffer {
public:
    // ---- writer
    T& back() { return slots_[back_]; }
    // Hands the slot just written over and takes the middle one back. acq_rel: release so the reader that takes this
    // slot sees what was written into it; acquire so the slot the writer gets back is one the reader released.
    void publish() {
        back_ = std::uint8_t(middle_.exchange(std::uint8_t(back_ | kFresh), std::memory_order_acq_rel) & kIndex);
    }

    // ---- reader
    // Takes the newest published value if there is one since the last call (true), else keeps the current one.
    // The relaxed peek is only a shortcut; the exchange is what synchronizes (acq_rel, the mirror of publish()).
    bool update() {
        if (!(middle_.load(std::memory_order_relaxed) & kFresh)) return false;
        front_ = std::uint8_t(middle_.exchange(front_, std::memory_order_acq_rel) & kIndex);
        return true;
    }
    const T& front() const { return slots_[front_]; }

private:
    static constexpr std::uint8_t kIndex = 3, kFresh = 4;
    T slots_[3]{};
    std::uint8_t back_ = 0, front_ = 2;    // owned by the writer / the reader
    std::atomic<std::uint8_t> middle_{1};  // the slot neither owns, plus kFresh when the writer published into it
};

// The latest samples of one voice, for an analysis on the game thread (Audio::set_voice_tap / read_voice_tap: the live lip
// sync). Unlike the rings above the writer (the mixer) never waits for the reader: it overwrites the oldest samples, and the
// reader copies the newest ones and then checks that the writer did not reach what it copied meanwhile (a seqlock). Each
// owner of the tap (a voice) has a generation, packed with the sample count into one 64-bit index, so a reader never takes
// the samples of the voice before or after its own.
//
// Orders: the writer announces the samples it is about to write (`claim_`, relaxed) and then stores each sample with release,
// so a reader that loads (acquire) a sample written after the announcement also sees the announcement; the reader loads
// `claim_` after copying and refuses the copy when the announced writes reach the oldest sample it took. Every sample is an
// atomic float (a plain store on every target): nothing is a data race, ThreadSanitizer included.
inline constexpr std::size_t kVoiceTapFrames = 8192;   // samples a tap keeps (a power of two; 170 ms at 48 kHz)
inline constexpr std::size_t kVoiceTapMaxRead = 2048;  // the most read_voice_tap returns at once
inline constexpr std::uint32_t kVoiceTapGenMask =
    0xFFFFFu;  // 20 bits of generation, 44 of samples (11 years at 48 kHz)

class VoiceTap {
public:
    static constexpr int kCountBits = 44;
    static constexpr std::uint64_t kCountMask = (std::uint64_t(1) << kCountBits) - 1;

    // ---- writer (the thread that mixes)
    // A new owner: the samples written so far are no longer anybody's. `gen` is in 1..kVoiceTapGenMask.
    void attach(std::uint32_t gen) {
        genBits_ = std::uint64_t(gen & kVoiceTapGenMask) << kCountBits;
        count_ = 0;
        claim_.store(genBits_, std::memory_order_relaxed);
        write_.store(genBits_, std::memory_order_release);  // release: the claim above is seen with it
    }
    // The next `frames` samples (at most kVoiceTapFrames) are about to be written: they start as silence (a voice that waits,
    // underruns or ends inside the block leaves zeros), put() replaces the ones the voice makes, end() publishes them.
    void begin(std::size_t frames) {
        claim_.store(genBits_ | ((count_ + frames) & kCountMask), std::memory_order_relaxed);
        for (std::size_t i = 0; i < frames; ++i)
            buf_[std::size_t((count_ + i) & kMask)].store(0.0f, std::memory_order_release);
    }
    void put(std::size_t i, float sample) {
        buf_[std::size_t((count_ + i) & kMask)].store(sample, std::memory_order_release);
    }
    void end(std::size_t frames) {
        count_ = (count_ + frames) & kCountMask;
        write_.store(genBits_ | count_, std::memory_order_release);
    }

    // ---- reader (one thread: the game's)
    // Copies the newest min(n, written) samples of owner `gen` into `out`, oldest first; 0 when the tap belongs to another
    // generation, has nothing yet, or the writer kept overwriting what was being copied (four tries). `total` (when given and
    // the copy succeeds) is how many samples the owner has had published since it attached: it stays the same while the writer
    // does not run, which tells a reader that the samples it gets are old.
    std::size_t read(std::uint32_t gen, float* out, std::size_t n, std::uint64_t* total = nullptr) const {
        const std::uint64_t g = std::uint64_t(gen & kVoiceTapGenMask) << kCountBits;
        if (n > kVoiceTapFrames) n = kVoiceTapFrames;
        for (int attempt = 0; attempt < 4; ++attempt) {
            const std::uint64_t w = write_.load(std::memory_order_acquire);  // the samples below it are written
            if ((w & ~kCountMask) != g) return 0;
            const std::uint64_t count = w & kCountMask;
            const std::size_t k = count < n ? std::size_t(count) : n;
            if (k == 0) return 0;
            const std::uint64_t first = count - k;
            for (std::size_t i = 0; i < k; ++i)
                out[i] = buf_[std::size_t((first + i) & kMask)].load(std::memory_order_acquire);
            const std::uint64_t c = claim_.load(std::memory_order_relaxed);  // after the acquires above
            if ((c & ~kCountMask) != g) return 0;                            // the tap changed owner meanwhile
            if ((c & kCountMask) <= first + kVoiceTapFrames) {               // nothing copied was overwritten
                if (total) *total = count;
                return k;
            }
        }
        return 0;
    }

private:
    static constexpr std::uint64_t kMask = kVoiceTapFrames - 1;
    std::atomic<std::uint64_t> write_{0};      // generation << 44 | samples published (writer stores, release)
    std::atomic<std::uint64_t> claim_{0};      // generation << 44 | samples announced (written or being written)
    std::uint64_t genBits_ = 0, count_ = 0;    // the writer's own
    std::atomic<float> buf_[kVoiceTapFrames];  // zeros (C++20 value-initializes an atomic)
};
// The ring is lock-free only if its atomics are: a lock behind them would make the mixer wait for the game thread.
static_assert(std::atomic<float>::is_always_lock_free && std::atomic<std::uint64_t>::is_always_lock_free,
              "the voice tap needs lock-free atomics: the audio callback never waits");

}  // namespace fa::audio_detail
