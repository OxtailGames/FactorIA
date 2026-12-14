// anim2d.generate, the cycle kinds: idle, breath, blink, walk and run. STUBS from the scaffold (M106 P0): each kind is registered
// with its summary, loop and duration, and a make function that says it is not generated yet. The package that writes the
// generators fills in `params` and `make` here.
#include "anim2d_internal.h"

namespace fa::assets_detail {

namespace {
Anim2DKind stub(std::string id, std::string summary, bool loop, double duration) {
    Anim2DKind k;
    k.id = id;
    k.summary = std::move(summary);
    k.loop = loop;
    k.defaultDuration = duration;
    k.params = {anim2d_duration(duration)};
    k.make = [id](const Anim2DRequest&) -> Result<Json> {
        return make_error("anim2d kind '" + id + "' is not generated yet",
                          "It lands with the cycle generators of M106.");
    };
    return k;
}
}  // namespace

void add_anim2d_cycle_kinds(std::vector<Anim2DKind>& kinds) {
    kinds.push_back(stub("idle", "A standing pose that breathes and shifts its weight a little, looping.", true, 2.0));
    kinds.push_back(stub("breath", "Only the chest and shoulders rise and fall, looping.", true, 3.0));
    kinds.push_back(
        stub("blink", "The eyes close and open once (a Puppet2D eye parameter or the eye parts).", false, 0.25));
    kinds.push_back(
        stub("walk", "A walk cycle from the rig's proportions, the feet planted by IK2D, looping.", true, 0.8));
    kinds.push_back(stub("run", "A run cycle, like walk but with a flight phase and a lean, looping.", true, 0.55));
}

}  // namespace fa::assets_detail
