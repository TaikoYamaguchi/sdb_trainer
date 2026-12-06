package com.it_nomads.fluttersecurestorage;

import android.content.Context;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.system.Os;
import android.system.OsConstants;
import android.util.AtomicFile;
import android.util.Base64;
import org.json.JSONObject;

import java.io.File;
import java.io.FileDescriptor;
import java.io.FileOutputStream;
import java.io.FileInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.Key;
import java.security.KeyPairGenerator;
import java.security.KeyStore;
import java.security.SecureRandom;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import java.util.UUID;
import javax.crypto.Cipher;
import javax.crypto.spec.SecretKeySpec;

/** Prepares a new OAEP/GCM generation without replacing any historical key or encrypted value. */
final class GenerationMigration {
    static final String POINTER = "SuperoStorageGenerationV1";
    private static final String STAGE = "supero-storage-migration-v1.json";
    private static final String PROCESS = UUID.randomUUID().toString();
    private final File directory;
    private final File journal;
    private final AtomicFile staging;

    GenerationMigration(Context context) {
        directory = context.getNoBackupFilesDir();
        journal = new File(directory, STAGE);
        staging = new AtomicFile(new File(directory, STAGE + ".tmp"));
    }

    boolean pending() throws Exception {
        return PreferenceDisk.exists(journal);
    }

    String pendingAlias(Context context) throws Exception {
        if (!pending()) return null;
        return alias(context, load().getString("id"));
    }

    private void syncDirectory() throws Exception {
        FileDescriptor fd = Os.open(directory.getPath(), OsConstants.O_RDONLY, 0);
        try {
            PriorStorage.require(OsConstants.S_ISDIR(Os.fstat(fd).st_mode), "Invalid migration directory");
            Os.fsync(fd);
        } finally { Os.close(fd); }
    }

    private static byte[] readFile(File file) throws IOException {
        try (FileInputStream in = new FileInputStream(file);
                ByteArrayOutputStream bytes = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[8192];
            int count;
            while ((count = in.read(buffer)) != -1) bytes.write(buffer, 0, count);
            return bytes.toByteArray();
        }
    }

    private JSONObject load() throws Exception {
        String raw = StandardCharsets.UTF_8.newDecoder()
                .decode(java.nio.ByteBuffer.wrap(readFile(journal))).toString();
        JSONObject state = new JSONObject(raw);
        // Every journal is produced by JSONObject.toString() in persist(). Android's
        // JSONTokener otherwise tolerates duplicate fields, trailing data and comments.
        PriorStorage.require(raw.equals(state.toString()), "Noncanonical migration journal");
        requireUuid(state.get("id"));
        state.getJSONObject("original");
        if (state.length() != 2) {
            PriorStorage.require(state.length() == 5, "Unknown migration journal format");
            requireUuid(state.get("writer"));
            state.getJSONObject("replacement");
            JSONObject descriptor = state.getJSONObject("descriptor");
            PriorStorage.require(descriptor.length() == 2 && descriptor.get("id").equals(state.get("id"))
                    && descriptor.get("wrapped") instanceof String, "Invalid descriptor");
        }
        return state;
    }

    private void persist(JSONObject object) throws Exception {
        // API 24 AtomicFile writes the initial file in place. Its private temp
        // can be partial after process death; only the renamed, synced journal is authoritative.
        byte[] bytes = object.toString().getBytes(StandardCharsets.UTF_8);
        FileOutputStream out = staging.startWrite();
        try {
            out.write(bytes);
            out.getFD().sync();
        } catch (Exception failure) {
            staging.failWrite(out);
            throw failure;
        }
        staging.finishWrite(out);
        File temp = staging.getBaseFile();
        PriorStorage.require(!PreferenceDisk.exists(new File(temp + ".bak"))
                && !PreferenceDisk.exists(new File(temp + ".new"))
                && java.util.Arrays.equals(bytes, readFile(temp)), "Incomplete migration stage");
        Os.rename(temp.getPath(), journal.getPath());
        syncDirectory();
        PriorStorage.require(java.util.Arrays.equals(bytes, readFile(journal)), "Incomplete migration journal");
    }

    void verifyPendingSource(Context context, KeyStore keys, Map<String, Object> source,
                             Map<String, String> clear, boolean needsMigration) throws Exception {
        if (!pending()) return;
        JSONObject state = load();
        PriorStorage.require(needsMigration && source.equals(values(state.getJSONObject("original"))),
                "Migration source changed");
        String generation = alias(context, state.getString("id"));
        if (state.length() == 2) return; // Durable intent can precede creation of its own key.
        PriorStorage.require(state.length() == 5 && state.has("writer")
                && keys.containsAlias(generation), "Incomplete migration journal");
        JSONObject descriptor = state.getJSONObject("descriptor");
        PriorStorage.require(state.getString("id").equals(descriptor.getString("id"))
                && cipher(context, keys, descriptor).readAll(values(state.getJSONObject("replacement"))).equals(clear),
                "Unverified staged values");
    }

    private static void requireUuid(Object value) throws Exception {
        PriorStorage.require(value instanceof String && UUID.fromString((String) value).toString().equals(value),
                "Invalid storage generation");
    }

    static String alias(Context context, String id) throws Exception {
        requireUuid(id);
        return context.getPackageName() + ".SuperoStorage." + id;
    }

    static PriorStorage cipher(Context context, KeyStore store, JSONObject descriptor) throws Exception {
        String name = alias(context, descriptor.getString("id"));
        PriorStorage.require(descriptor.length() == 2 && store.getCertificate(name) != null,
                "Missing generation certificate");
        Key rsaKey = store.getKey(name, null);
        PriorStorage.require(rsaKey instanceof java.security.PrivateKey, "Missing generation private key");
        Cipher rsa = Cipher.getInstance("RSA/ECB/OAEPPadding", "AndroidKeyStoreBCWorkaround");
        rsa.init(Cipher.UNWRAP_MODE, rsaKey, PriorStorage.oaepParameters());
        Key aes = rsa.unwrap(PriorStorage.bytes(descriptor.getString("wrapped")), "AES", Cipher.SECRET_KEY);
        PriorStorage.require(aes.getEncoded().length == 16, "Invalid generation key");
        return new PriorStorage(true, aes);
    }

    private static JSONObject prepareKey(Context context, KeyStore store, String id) throws Exception {
        String name = alias(context, id);
        // A retry can encounter the alias allocated for this journal before the wrapped DEK was staged.
        if (!store.containsAlias(name)) {
            KeyPairGenerator generator = KeyPairGenerator.getInstance("RSA", "AndroidKeyStore");
            generator.initialize(new KeyGenParameterSpec.Builder(name,
                    KeyProperties.PURPOSE_DECRYPT | KeyProperties.PURPOSE_ENCRYPT)
                    .setKeySize(2048).setDigests(KeyProperties.DIGEST_SHA256)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_RSA_OAEP).build());
            generator.generateKeyPair();
        }
        PriorStorage.require(store.getCertificate(name) != null, "Unusable generation key");
        Cipher rsa = Cipher.getInstance("RSA/ECB/OAEPPadding", "AndroidKeyStoreBCWorkaround");
        rsa.init(Cipher.WRAP_MODE, store.getCertificate(name).getPublicKey(), PriorStorage.oaepParameters());
        byte[] aes = new byte[16];
        new SecureRandom().nextBytes(aes);
        byte[] wrapped = rsa.wrap(new SecretKeySpec(aes, "AES"));
        java.util.Arrays.fill(aes, (byte) 0);
        return new JSONObject().put("id", id).put("wrapped", Base64.encodeToString(wrapped, Base64.DEFAULT));
    }

    static Map<String, Object> values(JSONObject object) throws Exception {
        Map<String, Object> values = new HashMap<>();
        for (Iterator<String> it = object.keys(); it.hasNext();) {
            String name = it.next();
            values.put(name, object.get(name));
        }
        return values;
    }

    JSONObject stage(Context context, KeyStore store, Map<String, Object> original,
                     Map<String, String> clear) throws Exception {
        JSONObject state;
        if (pending()) {
            state = load();
            PriorStorage.require(original.equals(values(state.getJSONObject("original"))),
                    "Migration source changed");
        } else {
            String id = UUID.randomUUID().toString();
            PriorStorage.require(!store.containsAlias(alias(context, id)), "Generation already exists");
            state = new JSONObject().put("id", id).put("original", new JSONObject(original));
            persist(state);
        }
        if (!state.has("replacement")) {
            JSONObject descriptor = prepareKey(context, store, state.getString("id"));
            PriorStorage target = cipher(context, store, descriptor);
            JSONObject replacement = new JSONObject();
            for (Map.Entry<String, String> entry : clear.entrySet())
                replacement.put(PriorStorage.PREFIX + entry.getKey(), target.seal(entry.getValue()));
            state.put("descriptor", descriptor).put("replacement", replacement).put("writer", PROCESS);
            persist(state);
        }
        JSONObject staged = load();
        JSONObject descriptor = staged.getJSONObject("descriptor");
        PriorStorage.require(descriptor.getString("id").equals(staged.getString("id"))
                && original.equals(values(staged.getJSONObject("original"))), "Incorrect migration source");
        PriorStorage target = cipher(context, store, descriptor);
        Map<String, Object> encrypted = values(staged.getJSONObject("replacement"));
        PriorStorage.require(target.readAll(encrypted).equals(clear), "Migration comparison failed");
        // Use the actual cutover process for the later cold verification, including on retry.
        if (!PROCESS.equals(staged.getString("writer"))) {
            staged.put("writer", PROCESS);
            persist(staged);
        }
        return staged;
    }

    void retireVerified(Context context, KeyStore store, String pointer, Map<String, String> current,
                        boolean removingAccount) throws Exception {
        if (!pending()) return;
        JSONObject state = load();
        JSONObject descriptor = state.getJSONObject("descriptor");
        PriorStorage.require(descriptor.toString().equals(pointer)
                && descriptor.getString("id").equals(state.getString("id")), "Unrelated migration journal");
        PriorStorage target = cipher(context, store, descriptor);
        Map<String, Object> staged = values(state.getJSONObject("replacement"));
        Map<String, String> saved = target.readAll(staged);
        Map<String, Object> original = values(state.getJSONObject("original"));
        if (original.isEmpty()) {
            PriorStorage.require(saved.isEmpty(), "Unexpected fresh-store stage");
        } else {
            PriorStorage historical = PriorStorage.open(context, original,
                    PreferenceDisk.read(context, PriorStorage.KEYS).values,
                    PreferenceDisk.read(context, PriorStorage.CONFIG).values, store);
            PriorStorage.require(historical.readAll(original).equals(saved), "Original comparison failed");
        }
        // Keep the encrypted original until a cold process has verified the live store.
        // On immediate logout strip just its account fields before acknowledging the revocation.
        if (PROCESS.equals(state.getString("writer"))) {
            if (removingAccount) {
                JSONObject backup = state.getJSONObject("original");
                JSONObject replacement = state.getJSONObject("replacement");
                for (String key : new String[]{AccountGeneration.EMAIL, AccountGeneration.TOKEN, AccountGeneration.RECORD}) {
                    backup.remove(PriorStorage.PREFIX + key);
                    replacement.remove(PriorStorage.PREFIX + key);
                }
                persist(state);
            }
            return;
        }
        // At this point the caller has read every live encrypted value and checked the session.
        AccountGeneration.read(current);
        if (!journal.delete()) throw new IOException("Could not retire verified migration journal");
        syncDirectory();
        if (pending()) throw new IOException("Migration cleanup is incomplete");
    }
}
