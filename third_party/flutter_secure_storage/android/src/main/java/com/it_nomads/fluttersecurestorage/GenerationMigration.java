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
    private final AtomicFile journal;

    GenerationMigration(Context context) {
        directory = context.getNoBackupFilesDir();
        journal = new AtomicFile(new File(directory, STAGE));
    }

    boolean pending() throws Exception {
        File path = journal.getBaseFile();
        // An isolated .new precedes the first durable intent. No key can have
        // been allocated for it. A later startWrite can replace it after reinspection.
        return PreferenceDisk.exists(path) || PreferenceDisk.exists(new File(path + ".bak"));
    }

    String pendingAlias(Context context) throws Exception {
        if (!pending()) return null;
        return alias(context, load().getString("id"));
    }

    private void syncDirectory() throws Exception {
        FileDescriptor fd = Os.open(directory.getPath(), OsConstants.O_RDONLY | OsConstants.O_DIRECTORY, 0);
        try { Os.fsync(fd); } finally { Os.close(fd); }
    }

    private JSONObject load() throws Exception {
        return new JSONObject(StandardCharsets.UTF_8.newDecoder()
                .decode(java.nio.ByteBuffer.wrap(journal.readFully())).toString());
    }

    private void persist(JSONObject object) throws Exception {
        byte[] bytes = object.toString().getBytes(StandardCharsets.UTF_8);
        FileOutputStream out = journal.startWrite();
        try {
            out.write(bytes);
            out.getFD().sync();
        } catch (Exception failure) {
            journal.failWrite(out);
            throw failure;
        }
        journal.finishWrite(out);
        syncDirectory();
        PriorStorage.require(java.util.Arrays.equals(bytes, journal.readFully()), "Incomplete migration journal");
    }

    static String alias(Context context, String id) throws Exception {
        PriorStorage.require(UUID.fromString(id).toString().equals(id), "Invalid storage generation");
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
        target.readAll(staged);
        // Keep the encrypted original until a cold process has verified the live store.
        // On immediate logout strip just its account fields before acknowledging the revocation.
        if (PROCESS.equals(state.getString("writer"))) {
            if (removingAccount) {
                JSONObject original = state.getJSONObject("original");
                JSONObject replacement = state.getJSONObject("replacement");
                for (String key : new String[]{AccountGeneration.EMAIL, AccountGeneration.TOKEN, AccountGeneration.RECORD}) {
                    original.remove(PriorStorage.PREFIX + key);
                    replacement.remove(PriorStorage.PREFIX + key);
                }
                persist(state);
            }
            return;
        }
        // At this point the caller has read every live encrypted value and checked the session.
        AccountGeneration.read(current);
        journal.delete();
        syncDirectory();
        if (pending()) throw new IOException("Migration cleanup is incomplete");
    }
}
