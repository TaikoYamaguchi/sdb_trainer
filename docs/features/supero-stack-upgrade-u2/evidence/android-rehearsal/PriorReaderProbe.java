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
        Map<String, ?> data = PreferenceDisk.read(context, PriorStorage.DATA).values;
        PriorStorage reader = PriorStorage.open(context, data,
                PreferenceDisk.read(context, PriorStorage.KEYS).values,
                PreferenceDisk.read(context, PriorStorage.CONFIG).values, store);
        if (!reader.readAll(data).equals(expected)) throw new IllegalStateException("Prior record comparison failed");
        if (!Arrays.equals(before, snapshot(context))) throw new IllegalStateException("Prior files changed");
        return (reader.usesGcm() ? "GCM" : "CBC") + ":" + expected.size();
    }

    private static String hex(byte[] bytes) throws Exception {
        return android.util.Base64.encodeToString(bytes, android.util.Base64.NO_WRAP);
    }

    /** Snapshot only known synthetic files inside app-private storage; return value-free evidence. */
    public static String format(Context ctx, String stage) throws Exception {
        if (!"com.tk_lck.supero".equals(ctx.getPackageName()) ||
                !Arrays.asList("old-cold","intermediate-before","intermediate-after").contains(stage))
            throw new IllegalStateException("Unexpected history fixture");
        File archive = new File(new File(ctx.getNoBackupFilesDir(),"u2-test-only-history"),stage);
        if (!archive.mkdirs()) throw new IllegalStateException("Use a new snapshot stage");
        org.json.JSONObject result = new org.json.JSONObject();
        result.put("stage",stage);
        File prefs = new File(ctx.getApplicationInfo().dataDir,"shared_prefs");
        for (String name : new String[]{PriorStorage.DATA,PriorStorage.KEYS,PriorStorage.CONFIG}) {
            for (String ext : new String[]{".xml",".xml.bak"}) {
                File f = new File(prefs,name+ext);
                if (!f.exists()) continue;
                MessageDigest digest = MessageDigest.getInstance("SHA-256");
                try (FileInputStream in = new FileInputStream(f);
                     java.io.FileOutputStream out = new java.io.FileOutputStream(new File(archive,name+ext))) {
                    byte[] buffer = new byte[4096];
                    int count;
                    while ((count = in.read(buffer)) != -1) {
                        out.write(buffer,0,count);
                        digest.update(buffer,0,count);
                    }
                    out.getFD().sync();
                }
                result.put(name+ext,hex(digest.digest()));
            }
        }
        Map<String,?> wrapped = PreferenceDisk.read(ctx,PriorStorage.KEYS).values;
        Map<String,?> data = PreferenceDisk.read(ctx,PriorStorage.DATA).values;
        Map<String,?> config = PreferenceDisk.read(ctx,PriorStorage.CONFIG).values;
        result.put("keyCount",wrapped.size()).put("cbcWrapped",wrapped.containsKey(PriorStorage.CBC_KEY))
              .put("gcmWrapped",wrapped.containsKey(PriorStorage.GCM_KEY)).put("dataCount",data.size())
              .put("configCount",config.size()).put("gcmConfig",
                    "AES_GCM_NoPadding".equals(config.get(PriorStorage.VALUE_MARKER)))
              .put("oaepConfig","RSA_ECB_OAEPwithSHA_256andMGF1Padding".equals(config.get(PriorStorage.KEY_MARKER)))
              .put("hasDataCipherMarkers",data.containsKey(PriorStorage.KEY_MARKER)||data.containsKey(PriorStorage.VALUE_MARKER));
        for (String algorithm : new String[]{PriorStorage.CBC_KEY,PriorStorage.GCM_KEY}) {
            if (wrapped.get(algorithm) instanceof String) result.put(
                algorithm.equals(PriorStorage.CBC_KEY)?"cbcWrappedSha":"gcmWrappedSha",
                hex(MessageDigest.getInstance("SHA-256").digest(PriorStorage.bytes((String) wrapped.get(algorithm)))));
        }
        KeyStore keys = KeyStore.getInstance("AndroidKeyStore"); keys.load(null);
        for (String suffix : new String[]{"","OAEP"}) {
            java.security.cert.Certificate cert = keys.getCertificate(ctx.getPackageName()+".FlutterSecureStoragePluginKey"+suffix);
            if (cert!=null) result.put(suffix.isEmpty()?"cbcCertSha":"gcmCertSha",
                    hex(MessageDigest.getInstance("SHA-256").digest(cert.getEncoded())));
        }
        return result.toString();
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
