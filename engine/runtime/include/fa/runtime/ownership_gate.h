// The game's side of verified ownership (docs/platform/PLATFORM_VALIDATOR.md, "Ownership: the game's side"): the gate of
// PlatformServices that judges the proof a store backend sent with its ownership.get answer, with the developer's validator
// (POST /v1/ownership {nonce, proof: {kind, token}}).
//
// What the gate checks before it believes the validator, on top of the checks every validator answer gets (the project's key signed
// it, for this game, kind "ownership", and the nonce is the one the game made for this call: validator_verify_answer):
//   - the verdict carries the server's UTC `time` and it is within kOwnershipMaxClockSkewMs of this device's clock (a verdict the
//     server signed long ago, or a device whose clock is far off: told apart by the message, not by guessing);
//   - the verdict says `owned` is true or false (the services normalise `ownershipKind` and `dlc`).
// A failure is an OwnershipGateVerdict with a code the game can show as validatorError: "network" (no answer), "not_configured",
// "bad_answer" (wrong key, game, nonce, kind or shape), "stale_answer" (the time window), or the server's own refusal code
// ("proof_refused", "rate_limited"...). The proof's token is sent once and never kept, logged or put in a message.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>

#include "fa/runtime/validator_client.h"
#include "fa/services/platform.h"

namespace fa {

// How far the server's `time` may be from the device's clock, in milliseconds. A nonce already makes an old answer useless; this
// only refuses a verdict the server itself signed long before (or a clock set more than an hour off).
inline constexpr std::int64_t kOwnershipMaxClockSkewMs = 60LL * 60 * 1000;

// The gate that asks the validator through `client`. `nowMs` is the device's UTC clock in milliseconds (default: the system clock).
std::shared_ptr<OwnershipGate> make_validator_ownership_gate(std::shared_ptr<ValidatorClient> client,
                                                             std::function<std::int64_t()> nowMs = {});

}  // namespace fa
