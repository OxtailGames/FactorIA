package factoria.plugin.{{NAME}};

import android.app.Activity;

import com.google.android.gms.tasks.Task;
import com.google.android.play.core.integrity.IntegrityTokenResponse;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;

/**
 * ownership.get: what this device can say about the player's licence. The device cannot know a licence for sure, so the local answer
 * is only a hint (the installer of the app); the proof is what counts. With a nonce from the game's validator the answer carries a
 * Play Integrity token bound to that nonce (the same request integrity.token makes, Integrity.request), and the validator decodes it
 * with Google and reads the verdict's appLicensingVerdict. Without a nonce, or when Google cannot make a token, the answer is the
 * local one without a proof (the engine then reports it unverified); that is logged once.
 */
final class Ownership {
    private Ownership() {}

    private static final String PLAY_STORE = "com.android.vending";
    /** How long a token may take before the answer goes out without it (shorter than the 30 s of the request's watchdog). */
    private static final int TOKEN_SECONDS = 20;
    private static final AtomicBoolean loggedNoProof = new AtomicBoolean();

    static void get(Request r) {
        Activity a = Backend.activity;
        String nonce = r.args.optString("nonce");
        if (nonce.isEmpty()) {
            r.resolve(answer(installedByPlay(a), null));
            return;
        }
        Failure f = Errors.noPlayServices(a, r.doing());
        if (f != null) {
            withoutProof(r, f.getMessage());
            return;
        }
        // Whichever of the token, a failure and the timer comes first answers; Request ignores the others. The timer is cancelled by the
        // first two, so a good token never leaves a late "no proof" warning behind.
        ScheduledFuture<?> timeout = Backend.timer().schedule(
                () -> withoutProof(r, "Google gave no token within " + TOKEN_SECONDS + " seconds"), TOKEN_SECONDS, TimeUnit.SECONDS);
        try {
            Task<IntegrityTokenResponse> task = Integrity.request(nonce);
            task.addOnSuccessListener(response -> {
                timeout.cancel(false);
                String token = response.token();
                if (token == null || token.isEmpty()) withoutProof(r, "Google answered an empty token");
                else r.resolve(answer(installedByPlay(a), token));
            });
            task.addOnFailureListener(e -> {
                timeout.cancel(false);
                withoutProof(r, e.toString());
            });
        } catch (Throwable t) {
            timeout.cancel(false);
            withoutProof(r, t.toString());
        }
    }

    private static boolean installedByPlay(Activity a) {
        try {
            return PLAY_STORE.equals(Status.installer(a.getPackageManager(), a.getPackageName()));
        } catch (Throwable t) {
            return false;
        }
    }

    /**
     * The local answer, with the proof when there is a token. An app that Play installed is owned true: the device cannot tell if the
     * licence was bought, free or borrowed, so the kind is always "unknown" (only the validator, reading the verdict, can say more). A
     * sideloaded app has owned null.
     */
    private static JSONObject answer(boolean playInstalled, String token) {
        return Json.obj(
                "owned", playInstalled ? Boolean.TRUE : null,
                "kind", "unknown",
                "dlc", new JSONArray(),
                "source", "googleplay",
                "proof", token == null ? null : Json.obj("kind", "playIntegrity", "token", token));
    }

    private static void withoutProof(Request r, String why) {
        // Only the answer that goes out says so (a timer that lost the race to the token stays silent).
        boolean sent = r.resolve(answer(installedByPlay(Backend.activity), null));
        if (sent && loggedNoProof.compareAndSet(false, true)) {
            Backend.warn("ownership.get answers without a Play Integrity proof (" + why + "): the game's validator cannot verify the licence, so "
                    + "platform.ownership() reports verified false. Play Integrity needs a device with Google Play services and the Play Store, an "
                    + "app that Play installed and a Google Cloud project linked in Play Console. This is logged once.");
        }
    }
}
