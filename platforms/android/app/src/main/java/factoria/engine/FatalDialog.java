// The message of a game that cannot go on (written by factoria export from platforms/android in the engine repo; do not edit
// it in an exported project, export again).
//
// A protected game ends its process when a block of its game.pak was changed (player/main.cpp, end_game_changed). A NativeActivity
// has no window of its own for text, so the player asks this class to show the message in a dialog first: a player who sees the
// game close with no word thinks it crashed. The dialog's button closes the game's task and ends the process, and so does a
// timer (AUTO_CLOSE_MS) when nobody presses it; the engine ends the process too a little later whatever happens here (a dialog
// that cannot be shown costs nothing but the message). The task is removed first: a process that just exits while its activity
// is still in the task is started again by Android, which would show the message once more.
package factoria.engine;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.os.Handler;
import android.os.Looper;
import android.os.Process;

public final class FatalDialog {
    private static final long AUTO_CLOSE_MS = 15000;
    private static final long EXIT_DELAY_MS = 300;  // the system gets the finish before the process goes

    private static boolean closing;  // the button and the timer both end here: the first one starts the exit, the other does nothing

    private FatalDialog() {}

    private static void close(final Activity activity) {
        synchronized (FatalDialog.class) {
            if (closing) return;
            closing = true;
        }
        try {
            activity.finishAndRemoveTask();
        } catch (RuntimeException e) {
            // the process ends below anyway
        }
        // Not on the main Looper: finishing the activity makes the UI thread wait in onDestroy for the engine's thread,
        // which may be sleeping in the player's own wait, so a message posted to the Looper would run only after that
        // wait. A thread of our own ends the process after EXIT_DELAY_MS whatever the UI thread is doing.
        Thread exit = new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    Thread.sleep(EXIT_DELAY_MS);
                } catch (InterruptedException e) {
                    // exit now
                }
                // Not System.exit: it runs the static destructors of the native libraries while the engine's threads are still
                // running. The process is killed as a crash would, with nothing running in it.
                Process.killProcess(Process.myPid());
            }
        }, "factoria-fatal-exit");
        exit.setDaemon(true);
        exit.start();
    }

    // Called from any thread of the engine. Returns at once; the dialog is built on the UI thread.
    public static void show(final Activity activity, final String message) {
        try {
            activity.runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    try {
                        final AlertDialog dialog = new AlertDialog.Builder(activity)
                            .setMessage(message)
                            .setCancelable(false)
                            .setPositiveButton(android.R.string.ok, new DialogInterface.OnClickListener() {
                                @Override
                                public void onClick(DialogInterface d, int which) {
                                    close(activity);
                                }
                            })
                            .create();
                        dialog.show();
                        new Handler(Looper.getMainLooper()).postDelayed(new Runnable() {
                            @Override
                            public void run() {
                                close(activity);
                            }
                        }, AUTO_CLOSE_MS);
                    } catch (RuntimeException e) {
                        close(activity);
                    }
                }
            });
        } catch (RuntimeException e) {
            // the engine ends the process by itself
        }
    }
}
