// The one place that lists what a validator server has: its store checkers and its routes. A new store or route adds its file
// and one line here.
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_integrity.h"
#include "fa/tooling/validator_routes.h"
#include "fa/tooling/validator_wallet.h"

namespace fa {

void register_builtin_validator_parts(ValidatorCheckers& checkers, ValidatorRoutes& routes) {
    register_fake_checker(checkers);
    register_google_checker(checkers);
    register_apple_checker(checkers);
    register_steam_checker(checkers);
    register_play_integrity_judge(checkers.judges());
    register_apple_judges(checkers.judges());
    register_steam_ticket_judge(checkers.judges());
    register_health_route(routes);
    register_purchase_route(routes);
    register_ownership_route(routes);
    register_steam_routes(routes);
    register_time_route(routes);
    register_score_route(routes);
    register_wallet_routes(routes);
}

}  // namespace fa
