package com.it_nomads.fluttersecurestorage;

import android.content.Context;
import java.io.File;
import java.io.FileInputStream;
import java.security.KeyStore;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.Map;

/** Included solely in the isolated prior app. Returns a count and format, never preference contents. */
public final class PriorReaderProbe {
    public static String compare(Context context, Map<String, String> expected) throws Exception {
        if (!"com.tk_lck.supero".equals(context.getPackageName()) || expected.size() != 5
                || !"prior7@example.invalid".equals(expected.get("sdb_email")))
            throw new IllegalStateException("Unexpected lab identity");
        byte[] before = snapshot(context);
        KeyStore store = KeyStore.getInstance("AndroidKeyStore");
        store.load(null);
        Map<String, ?> data = context.getSharedPreferences(PriorStorage.DATA, 0).getAll();
        PriorStorage reader = PriorStorage.open(context, data,
                context.getSharedPreferences(PriorStorage.KEYS, 0).getAll(),
                context.getSharedPreferences(PriorStorage.CONFIG, 0).getAll(), store);
        if (!reader.readAll(data).equals(expected)) throw new IllegalStateException("Prior record comparison failed");
        if (!Arrays.equals(before, snapshot(context))) throw new IllegalStateException("Prior files changed");
        return (reader.usesGcm() ? "GCM" : "CBC") + ":" + expected.size();
    }

    private static byte[] snapshot(Context context) throws Exception {
        MessageDigest digest = MessageDigest.getInstance("SHA-256");
        File dir = new File(context.getApplicationInfo().dataDir, "shared_prefs");
        for (String name : new String[] {PriorStorage.DATA, PriorStorage.KEYS, PriorStorage.CONFIG}) {
            for (String suffix : new String[] {".xml", ".xml.bak"}) {
                File file = new File(dir, name + suffix);
                digest.update((byte) (file.exists() ? 1 : 0));
                if (!file.exists()) continue;
                try (FileInputStream input = new FileInputStream(file)) {
                    byte[] buffer = new byte[4096];
                    int count;
                    while ((count = input.read(buffer)) != -1) digest.update(buffer, 0, count);
                }
            }
        }
        KeyStore keyStore = KeyStore.getInstance("AndroidKeyStore");
        keyStore.load(null);
        for (String suffix : new String[] {"", "OAEP"}) {
            java.security.cert.Certificate cert = keyStore.getCertificate(
                    context.getPackageName() + ".FlutterSecureStoragePluginKey" + suffix);
            if (cert != null) digest.update(cert.getEncoded());
        }
        return digest.digest();
    }
}
