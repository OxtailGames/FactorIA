// While steps already lived are played again (game.rewind, and the corrections of network prediction): whatever leaves
// the game is off. Private to fa_runtime.
#pragma once

#include "fa/runtime/internal/engine_impl.h"
#include "fa/core/log.h"
#include "fa/platform/speech.h"

namespace fa {

struct Resimulation {
    Engine::Impl& I;
    LogMute quiet;
    explicit Resimulation(Engine::Impl& impl) : I(impl) {
        I.resimulating = true;
        I.audio.set_replaying(true);
        I.self->speech().set_replaying(true);
    }
    ~Resimulation() {
        I.self->speech().set_replaying(false);
        I.audio.set_replaying(false);
        I.input.stop_all_rumble();
        I.resimulating = false;
    }
    Resimulation(const Resimulation&) = delete;
    Resimulation& operator=(const Resimulation&) = delete;
};

}  // namespace fa
