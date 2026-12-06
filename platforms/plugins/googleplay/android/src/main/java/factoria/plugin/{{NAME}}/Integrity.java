package factoria.plugin.{{NAME}};

import com.google.android.gms.tasks.Task;
import com.google.android.play.core.integrity.IntegrityManagerFactory;
import com.google.android.play.core.integrity.IntegrityTokenRequest;
import com.google.android.play.core.integrity.IntegrityTokenResponse;

/**
 * Play Integrity, the classic request: the game's server makes a challenge, the device asks Google for a token that vouches for the
 * app and the device with that challenge inside, and the server sends the token to Google to decode (never trust it on the device).
 */
final class Integrity {
    private Integrity() {}

    /** The classic request for a token bound to {@code nonce} (URL-safe Base64, as the game's server or validator made it). Used by integrity.token and ownership.get. */
    static Task<IntegrityTokenResponse> request(String nonce) {
        IntegrityTokenRequest request = IntegrityTokenRequest.builder().setNonce(nonce).build();
        return IntegrityManagerFactory.create(Backend.activity.getApplicationContext()).requestIntegrityToken(request);
    }

    static void token(Request r) {
        Failure f = Errors.noPlayServices(Backend.activity, r.doing());
        if (f != null) {
            r.reject(f);
            return;
        }
        r.await(request(r.args.optString("challenge")), r.doing(), response -> r.resolve(Json.obj("token", response.token())));
    }
}
