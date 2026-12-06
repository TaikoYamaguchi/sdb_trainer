package com.it_nomads.fluttersecurestorage;

import android.content.Context;
import java.io.*;
import java.security.KeyStore;
import java.security.MessageDigest;
import java.util.*;
import java.nio.charset.StandardCharsets;

/** Fixed, test-owned invalid fixtures. The application package never contains this class. */
final class LabStore {
    private static final String JOURNAL = "supero-storage-migration-v1.json";
    private static String hash(byte[] bytes) throws Exception {
        byte[] digest = MessageDigest.getInstance("SHA-256").digest(bytes);
        StringBuilder hex = new StringBuilder();
        for (byte value : digest) hex.append(String.format(Locale.ROOT,"%02x", value & 255));
        return hex.toString();
    }
    private static byte[] read(File file) throws IOException {
        try (FileInputStream in = new FileInputStream(file); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[4096];
            int count;
            while ((count = in.read(buffer)) != -1) out.write(buffer, 0, count);
            return out.toByteArray();
        }
    }
    static String fingerprint(Context context) throws Exception {
        SortedMap<String,String> values = new TreeMap<>();
        File prefs = new File(context.getDataDir(),"shared_prefs");
        for (String name : new String[]{PriorStorage.DATA,PriorStorage.KEYS,PriorStorage.CONFIG}) {
            for (String suffix : new String[]{".xml",".xml.bak"}) {
                File file = new File(prefs,name+suffix);
                values.put(name+suffix,file.exists()?hash(read(file)):"absent");
            }
        }
        for (String suffix : new String[]{"",".tmp",".tmp.bak",".tmp.new"}) {
            File file = new File(context.getNoBackupFilesDir(),JOURNAL+suffix);
            values.put(JOURNAL+suffix,file.exists()?hash(read(file)):"absent");
        }
        KeyStore keys = KeyStore.getInstance("AndroidKeyStore");
        keys.load(null);
        for (String alias : Collections.list(keys.aliases())) {
            java.security.cert.Certificate cert = keys.getCertificate(alias);
            values.put("key:"+alias,cert != null ? hash(cert.getEncoded()) : String.valueOf(keys.getCreationDate(alias)));
        }
        return hash(values.toString().getBytes(StandardCharsets.UTF_8));
    }
    static void fixture(Context context, String kind, boolean add) throws Exception {
        File file;
        byte[] marker;
        if ("backup".equals(kind)) {
            file = new File(new File(context.getDataDir(),"shared_prefs"),PriorStorage.DATA+".xml.bak");
            marker = "<map><string".getBytes(StandardCharsets.UTF_8);
        } else if ("stage".equals(kind)) {
            file = new File(context.getNoBackupFilesDir(),JOURNAL);
            marker = "{\"version\":".getBytes(StandardCharsets.UTF_8);
        } else throw new IllegalArgumentException("Unexpected test fixture");
        if (add) {
            if (!file.createNewFile()) throw new IOException("An original exists at the lab fixture path");
            try (FileOutputStream output = new FileOutputStream(file)) {
                output.write(marker); output.getFD().sync();
            }
        } else if (!Arrays.equals(marker,read(file)) || !file.delete()) {
            throw new IOException("Expected the exact lab fixture");
        }
    }
}
