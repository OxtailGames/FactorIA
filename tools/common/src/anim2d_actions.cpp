// anim2d.generate, the action kinds: jump, attack, hit and death. STUBS from the scaffold (M106 P0): registered with their
// summary, loop and duration, and a make function that says it is not generated yet. The package that writes the actions fills in
// `params` and `make` here.
#include "anim2d_internal.h"

namespace fa::assets_detail {

namespace {
Anim2DKind stub(std::string id, std::string summary, double duration) {
    Anim2DKind k;
    k.id = id;
    k.summary = std::move(summary);
    k.loop = false;
    k.defaultDuration = duration;
    k.params = {anim2d_duration(duration)};
    k.make = [id](const Anim2DRequest&) -> Result<Json> {
        return make_error("anim2d kind '" + id + "' is not generated yet",
                          "It lands with the action generators of M106.");
    };
    return k;
}
}  // namespace

void add_anim2d_action_kinds(std::vector<Anim2DKind>& kinds) {
    kinds.push_back(stub("jump", "Crouch, take off, hang in the air and land, once.", 0.8));
    kinds.push_back(
        stub("attack", "Wind up, strike and recover with the arm (or the head of a quadruped), once.", 0.5));
    kinds.push_back(stub("hit", "A short recoil from a blow and back to the pose, once.", 0.35));
    kinds.push_back(stub("death", "Fall and lie still, once.", 1.2));
}

}  // namespace fa::assets_detail
