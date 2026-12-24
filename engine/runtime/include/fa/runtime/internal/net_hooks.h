// What the game loop tells a replication session (fa/runtime/replication.h). An interface, so that the loop does not
// link the session into a game that never opens one.
#pragma once

namespace fa::net {

class SessionHooks {
public:
    virtual ~SessionHooks() = default;
    virtual void receive() = 0;       // once per frame, before the fixed steps: what arrived
    virtual void before_step() = 0;   // inside a fixed step, before the scripts: a client writes what it was told
    virtual void after_step() = 0;    // after a fixed step: a server sends what changed
    virtual void scene_loaded() = 0;  // a scene was just loaded, before its scripts start
};

}  // namespace fa::net
