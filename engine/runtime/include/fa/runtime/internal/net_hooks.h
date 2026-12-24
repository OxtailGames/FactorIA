// What the game loop tells a replication session (fa/runtime/replication.h). An interface, so that the loop does not
// link the session into a game that never opens one.
#pragma once

#include "fa/core/types.h"

namespace fa {
class Input;
}

namespace fa::net {

class SessionHooks {
public:
    virtual ~SessionHooks() = default;
    virtual void receive() = 0;       // once per frame, before the fixed steps: what arrived
    virtual void before_step() = 0;   // inside a fixed step, before the scripts: a client writes what it was told
    virtual void after_step() = 0;    // after a fixed step: a server sends what changed
    virtual void scene_loaded() = 0;  // a scene was just loaded, before its scripts start

    // Network play with peers' input (docs/design/NETWORK_PREDICTION.md).
    virtual Input& input_for(Entity e, Input& local) = 0;  // the devices what `e` runs reads
    virtual bool routes_input() const = 0;                 // false: every entity reads this machine's devices
    virtual void frame_starts(double dt, int steps) = 0;   // between two frames: corrections are applied here
    virtual int adjust_steps(int steps) = 0;               // the client's clock: a step more or less, rarely
    virtual void frame_ran(double dt) = 0;                 // the frame's poses are about to be drawn
    virtual void spawned(Entity e, Entity by) = 0;         // a script of `by` made `e`
    // Around a physics query of `by`'s behaviour: a server judges it in the past (Networked.rewindHits).
    virtual void past_begin(Entity by) = 0;
    virtual void past_end() = 0;
};

}  // namespace fa::net
