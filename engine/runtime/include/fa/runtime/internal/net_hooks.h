// What the game loop tells a replication session (fa/runtime/replication.h). An interface, so that the loop does not
// link the session into a game that never opens one.
#pragma once

#include "fa/core/types.h"

namespace fa {
class Input;
}

namespace fa::net {

class NetPlaySession;  // fa/runtime/net_play.h

class ReceiveHook {
public:
    virtual ~ReceiveHook() = default;
    virtual void receive() = 0;  // once per frame, before the fixed steps: what arrived
};

class SessionHooks : public ReceiveHook {
public:
    virtual void before_step() = 0;   // inside a fixed step, before the scripts: a client writes what it was told
    virtual void after_step() = 0;    // after a fixed step: a server sends what changed
    virtual void scene_loaded() = 0;  // a scene was just loaded, before its scripts start

    // Network play with peers' input (docs/design/NETWORK_PREDICTION.md).
    virtual Input& input_for(Entity e, Input& local) = 0;  // the devices what `e` runs reads
    virtual bool routes_input() const = 0;                 // false: every entity reads this machine's devices
    virtual void frame_starts(double dt, int steps) = 0;   // between two frames: corrections are applied here
    virtual int adjust_steps(int steps) = 0;               // the client's clock: a step more or less, rarely
    virtual void frame_ran(double dt) = 0;                 // the frame's poses are about to be drawn
    virtual void input_frame_ended() = 0;                  // what the frame's readers saw of other devices is over
    virtual bool replaying() const = 0;                    // past frames are being played again

    // A match that runs on every machine (rollback, lockstep; docs/design/NETWORK_MATCH.md).
    // In place of a frame's fixed steps: false when no match runs and the frame runs them as usual.
    virtual bool match_steps(double dt, int steps) = 0;
    virtual bool match_running() const = 0;       // the fixed steps are the match's, on its inputs
    virtual bool in_match() const = 0;            // a rollback or lockstep match: waiting, running or played back
    virtual bool holds_scene_change() const = 0;  // not applied until every input before it is known
    // For input read after an `await`, where nothing says whose code runs: null when this machine's devices are right.
    virtual Input* input_after_await(Input& local) = 0;
    virtual void spawned(Entity e, Entity by) = 0;  // a script of `by` made `e`
    // Around a physics query of `by`'s behaviour: a server judges it in the past (Networked.rewindHits).
    virtual void past_begin(Entity by) = 0;
    virtual void past_end() = 0;
};

}  // namespace fa::net
