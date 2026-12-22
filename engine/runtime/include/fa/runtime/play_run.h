// The bot of play.auto as steps on a living engine (fa/runtime/play_auto.h): play_auto drives an engine of its own with
// it, and a development build linked to a computer drives the game that is open (docs/LIVE_EDITS.md, "Commands on a
// device"). The order is start(), then decide() before each frame and observe() after it until decide() says no,
// end_pictures(), close() and summary().
#pragma once

#include <cstdint>
#include <memory>
#include <set>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/runtime/play_auto.h"
#include "fa/runtime/play_session.h"

namespace fa {

// Where the pictures of a run go. Its file names are the session's: phase-1.png, mark-2.png, end.png and the close-ups.
class PlayPictures {
public:
    virtual ~PlayPictures() = default;
    // Makes ready before the first picture: the note that says why none will be kept, or "".
    virtual std::string open() { return {}; }
    // True when `file` does not fit in what is left: it is skipped, and `why` goes into the notes once.
    virtual bool full(const std::string& file, std::string& why) {
        (void)file;
        (void)why;
        return false;
    }
    // Keeps the picture of the game now as `file`. False with `error`: no more are tried.
    virtual bool take(const std::string& file, std::string& error) = 0;
    // Keeps `image` (a close-up) as `file`.
    virtual bool keep(const Image& image, const std::string& file, std::string& error) = 0;
};

class PlayRun {
public:
    // `engine` runs its scene already; `options` were validated (play_auto_options_error). `pictures` null: none are taken.
    PlayRun(Engine& engine, const PlayAutoOptions& options, PlayPictures* pictures);
    ~PlayRun();  // does not touch the engine
    PlayRun(const PlayRun&) = delete;
    PlayRun& operator=(const PlayRun&) = delete;

    // For a game that was already running, before start(): only what happens from now on belongs to the run.
    void count_from_now();
    void start();
    // False: the run is over. Else the bot's input for the coming frame is applied.
    bool decide();
    int next_steps() const;  // fixed steps the coming frame should run (options.speed, fewer at the very end)
    // The frame ran `stepsRun` fixed steps (0 while the game is paused) and took `ms` of CPU time.
    void observe(int stepsRun, double ms);
    // Ends a run that would go on; the first reason stays.
    void stop(const std::string& ended, const std::string& why);
    void note(const std::string& text);  // a thing the reader of the session must know
    // Releases the actions the bot holds: the input is the player's again.
    void release_input();

    void end_pictures();  // the ones still due, and the end one
    // Pictures that could not be kept leave the session, with a note.
    void drop_pictures(const std::set<std::string>& files);
    // Completes the session. `replay` is the command that plays the input again ("" = there is none).
    PlaySession& close(const std::string& name, const std::string& replay);
    // After close(): the result of play.auto, the session being `name` in the folder `dir`.
    Json summary(const std::string& name, const std::string& dir) const;

    std::int64_t frames_run() const;
    const std::vector<std::string>& pictures_kept() const;  // their file names

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

// What is wrong with `options` ("" hint and message = nothing): the checks play_auto makes before it starts.
Result<void> play_auto_options_error(const PlayAutoOptions& options);

}  // namespace fa
