package com.it_nomads.fluttersecurestorage;

import android.content.Context;
import android.content.SharedPreferences;
import android.util.Log;
import java.io.*;
import java.util.Arrays;

/** Compiled solely into the isolated fault variant; all preferences belong to the synthetic package. */
final class LabFault {
    private static String point;
    static void arm(String site) {
        if (!Arrays.asList("before-stage","before-pointer","after-pointer","before-cleanup",
                "before-account","before-token","before-session-commit","after-session-commit",
                "precommit-error","commit-false-old","commit-false-new","sync-error").contains(site))
            throw new IllegalArgumentException("Unknown lab fault");
        point = site;
    }
    static void hit(String site) throws IOException {
        if (!site.equals(point)) return;
        point = null;
        Log.i("SuperoLab", "U2_LAB_HIT " + site);
        if (site.endsWith("-error")) throw new IOException("Injected laboratory write failure");
        Runtime.getRuntime().halt(75);
    }

    static boolean commit(Context context, SharedPreferences prefs, SharedPreferences.Editor editor) throws Exception {
        if (!"commit-false-old".equals(point) && !"commit-false-new".equals(point)) return editor.commit();
        String site = point;
        point = null;
        File file = new File(new File(context.getDataDir(), "shared_prefs"), PriorStorage.DATA + ".xml");
        ByteArrayOutputStream previous = new ByteArrayOutputStream();
        try (FileInputStream input = new FileInputStream(file)) {
            byte[] buffer = new byte[4096];
            int count;
            while ((count = input.read(buffer)) != -1) previous.write(buffer, 0, count);
        }
        if (!editor.commit()) throw new IOException("Framework write did not complete");
        if (site.equals("commit-false-old")) {
            // Preserve Android's updated memory cache, restore the original synthetic disk bytes,
            // and return a failed acknowledgement to the unchanged production dispatcher.
            try (FileOutputStream output = new FileOutputStream(file)) {
                previous.writeTo(output);
                output.getFD().sync();
            }
            if (prefs.getAll().equals(PreferenceDisk.read(context, PriorStorage.DATA).values))
                throw new IOException("Expected cache/disk disagreement was absent");
        }
        Log.i("SuperoLab", "U2_LAB_HIT " + site);
        return false;
    }
}
