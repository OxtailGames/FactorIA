// The game's side of "currency kept on the server" (docs/platform/PLATFORM_VALIDATOR.md, "Currency kept on the server"): the gate of
// PlatformServices that answers platform.wallet.balance() and platform.wallet.spend() with the developer's validator
// (POST /v1/wallet/balance and POST /v1/wallet/spend). The balance in the answer is the one the validator signed; the game keeps none.
//
// The request body (on top of v, gameId and nonce): ticket? and identity? (a Steam session ticket and the challenge it was made for,
// which the validator checks with Steam: the only proof of who the player is), playerId? (what an unverified wallet keeps the balance
// under), and for a spend currency, amount, key (the idempotency key) and reason?. The answer is a signed {kind: "walletBalance"} or
// {kind: "walletSpend"} payload, or a signed error ({code: "insufficient_funds", "idempotency_conflict", "player_not_verified"...}).
#pragma once

#include <memory>

#include "fa/runtime/validator_client.h"
#include "fa/services/platform.h"

namespace fa {

// The gate that asks the validator through `client`.
std::shared_ptr<WalletGate> make_validator_wallet_gate(std::shared_ptr<ValidatorClient> client);

}  // namespace fa
