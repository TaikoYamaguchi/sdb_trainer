package com.it_nomads.fluttersecurestorage;

import android.content.Context;
import android.util.Base64;

import android.util.JsonReader;
import android.util.JsonToken;
import java.io.StringReader;

import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.Key;
import java.security.KeyStore;
import java.security.PrivateKey;
import java.security.spec.AlgorithmParameterSpec;
import java.security.spec.MGF1ParameterSpec;
import java.util.HashMap;
import java.util.Map;

import javax.crypto.Cipher;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.OAEPParameterSpec;
import javax.crypto.spec.PSource;

/** Read-only portion of the two historical, default Android storage formats used by Supero. */
final class PriorStorage {
    static final String DATA = "FlutterSecureStorage";
    static final String KEYS = "FlutterSecureKeyStorage";
    static final String CONFIG = "FlutterSecureStorageConfiguration";
    static final String PREFIX = "VGhpcyBpcyB0aGUgcHJlZml4IGZvciBhIHNlY3VyZSBzdG9yYWdlCg_";
    static final String CBC_KEY = "VGhpcyBpcyB0aGUga2V5IGZvciBhIHNlY3VyZSBzdG9yYWdlIEFFUyBLZXkK";
    static final String GCM_KEY = "AES" + CBC_KEY;
    static final String KEY_MARKER = "FlutterSecureSAlgorithmKey";
    static final String VALUE_MARKER = "FlutterSecureSAlgorithmStorage";
    static final String TINK_KEYS = "__androidx_security_crypto_encrypted_prefs_key_keyset__";
    static final String TINK_VALUES = "__androidx_security_crypto_encrypted_prefs_value_keyset__";

    private final boolean gcm;
    private final Key valueKey;

    PriorStorage(boolean gcm, Key valueKey) {
        this.gcm = gcm;
        this.valueKey = valueKey;
    }

    static final class InvalidStore extends GeneralSecurityException {
        InvalidStore(String invariant) { super(invariant); }
    }

    static void require(boolean condition, String reason) throws GeneralSecurityException {
        if (!condition) throw new InvalidStore(reason);
    }

    static byte[] bytes(String encoded) throws Exception {
        require(encoded != null, "Missing encoded record");
        String compact = encoded.replace(" ", "").replace("\n", "").replace("\r", "").replace("\t", "");
        byte[] decoded = Base64.decode(compact, Base64.NO_WRAP);
        require(Base64.encodeToString(decoded, Base64.NO_WRAP).equals(compact),
                "Noncanonical storage record");
        return decoded;
    }

    // 9.2.2 used StorageCipher18Implementation / RSACipher18Implementation.
    // 10.0.0 used StorageCipherImplementationGCM / KeyCipherImplementationRSAOAEP.
    // Their constructors can create or replace keys. Only the open-existing
    // unwrap and IV-prefixed value formats are used here.
    static PriorStorage open(Context context, Map<String, ?> data, Map<String, ?> keys,
                             Map<String, ?> config, KeyStore keyStore) throws Exception {
        String baseAlias = context.getPackageName() + ".FlutterSecureStoragePluginKey";
        require(keys.size() == 1, "Incomplete or ambiguous wrapped keys");
        boolean gcm = keys.containsKey(GCM_KEY);
        require(gcm || keys.containsKey(CBC_KEY), "Unknown wrapped-key format");
        String alias = gcm ? baseAlias + "OAEP" : baseAlias;
        require(!keyStore.containsAlias(gcm ? baseAlias : baseAlias + "OAEP"), "Mixed key aliases");

        if (gcm) {
            require("RSA_ECB_OAEPwithSHA_256andMGF1Padding".equals(config.get(KEY_MARKER))
                    && "AES_GCM_NoPadding".equals(config.get(VALUE_MARKER)),
                    "Inconsistent authenticated storage metadata");
            for (String field : config.keySet()) {
                require(field.equals(KEY_MARKER) || field.equals(VALUE_MARKER)
                        || (field.equals("ENCRYPTED_PREFERENCES_MIGRATED")
                            && Boolean.TRUE.equals(config.get(field))), "Unresolved configuration");
            }
            require(!data.containsKey(KEY_MARKER) && !data.containsKey(VALUE_MARKER),
                    "Conflicting historical markers");
            require(data.containsKey(TINK_KEYS) == data.containsKey(TINK_VALUES),
                    "Incomplete AndroidX keysets");
        } else {
            require(config.isEmpty(), "Unexpected configuration on legacy storage");
            boolean unmarked = !data.containsKey(KEY_MARKER) && !data.containsKey(VALUE_MARKER);
            boolean marked = "RSA_ECB_PKCS1Padding".equals(data.get(KEY_MARKER))
                    && "AES_CBC_PKCS7Padding".equals(data.get(VALUE_MARKER));
            require(unmarked || marked, "Unsupported legacy algorithms");
            require(!data.containsKey(TINK_KEYS) && !data.containsKey(TINK_VALUES),
                    "Mixed legacy formats");
        }
        require(keyStore.getCertificate(alias) != null, "Missing prior certificate");
        Key privateKey = keyStore.getKey(alias, null);
        require(privateKey instanceof PrivateKey, "Missing prior private key");
        Cipher rsa = Cipher.getInstance(gcm ? "RSA/ECB/OAEPPadding" : "RSA/ECB/PKCS1Padding",
                "AndroidKeyStoreBCWorkaround");
        AlgorithmParameterSpec params = gcm ? oaepParameters() : null;
        rsa.init(Cipher.UNWRAP_MODE, privateKey, params);
        Object wrapped = keys.get(gcm ? GCM_KEY : CBC_KEY);
        require(wrapped instanceof String, "Invalid wrapped key");
        Key aes = rsa.unwrap(bytes((String) wrapped), "AES", Cipher.SECRET_KEY);
        require(aes != null && aes.getEncoded() != null && aes.getEncoded().length == 16,
                "Unexpected legacy AES key size");
        return new PriorStorage(gcm, aes);
    }

    static OAEPParameterSpec oaepParameters() {
        return new OAEPParameterSpec("SHA-256", "MGF1", MGF1ParameterSpec.SHA1, PSource.PSpecified.DEFAULT);
    }

    // Same envelope as StorageCipherImplementationGCM.encrypt from the 11.2.0 archive.
    String seal(String plain) throws Exception {
        require(gcm, "Legacy storage is read-only");
        Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
        cipher.init(Cipher.ENCRYPT_MODE, valueKey);
        byte[] iv = cipher.getIV();
        require(iv.length == 12, "Unexpected authenticated IV");
        byte[] payload = cipher.doFinal(plain.getBytes(StandardCharsets.UTF_8));
        // AOSP's indented SharedPreferences XML serializer appends spaces after text
        // ending in LF. New envelopes need a stable byte representation on durable readback.
        return Base64.encodeToString(ByteBuffer.allocate(iv.length + payload.length)
                .put(iv).put(payload).array(), Base64.NO_WRAP);
    }

    boolean usesGcm() { return gcm; }

    Map<String, String> readAll(Map<String, ?> prefs) throws Exception {
        Map<String, String> result = new HashMap<>();
        for (Map.Entry<String, ?> entry : prefs.entrySet()) {
            String name = entry.getKey();
            if (gcm ? name.equals(TINK_KEYS) || name.equals(TINK_VALUES)
                    : name.equals(KEY_MARKER) || name.equals(VALUE_MARKER)) continue;
            require(name.startsWith(PREFIX) && name.length() > PREFIX.length()
                    && !name.endsWith("_BACKUP") && entry.getValue() instanceof String,
                    "Unrecognized or incomplete prior record");
            String key = name.substring(PREFIX.length());
            String value = decrypt((String) entry.getValue());
            validateAppRecord(key, value);
            result.put(key, value);
        }
        return result;
    }

    String decrypt(String encoded) throws Exception {
        byte[] value = bytes(encoded);
        int ivBytes = gcm ? 12 : 16;
        require(value.length >= ivBytes + 16 && (gcm || (value.length - ivBytes) % 16 == 0),
                "Incomplete prior ciphertext");
        Cipher cipher = Cipher.getInstance(gcm ? "AES/GCM/NoPadding" : "AES/CBC/PKCS7Padding");
        AlgorithmParameterSpec params = gcm ? new GCMParameterSpec(128, value, 0, ivBytes)
                : new IvParameterSpec(value, 0, ivBytes);
        cipher.init(Cipher.DECRYPT_MODE, valueKey, params);
        byte[] plain = cipher.doFinal(value, ivBytes, value.length - ivBytes);
        return StandardCharsets.UTF_8.newDecoder().decode(ByteBuffer.wrap(plain)).toString();
    }

    static void validateAppRecord(String key, String value) throws Exception {
        if (key.equals("sdb_HomeExList") || key.equals("sdb_NotiBanList")) {
            if (value.isEmpty()) return; // The app initializes an empty preference on first use.
            try (JsonReader reader = new JsonReader(new StringReader(value))) {
                reader.setLenient(false);
                reader.beginArray();
                while (reader.hasNext()) {
                    if (key.equals("sdb_HomeExList")) {
                        require(reader.peek() == JsonToken.STRING, "Invalid exercise name");
                        reader.nextString();
                    } else {
                        require(reader.peek() == JsonToken.NUMBER, "Invalid notification ID");
                        Long.parseLong(reader.nextString());
                    }
                }
                reader.endArray();
                require(reader.peek() == JsonToken.END_DOCUMENT, "Invalid list preference");
            }
        } else if (key.equals("sdb_fontSize") && !value.isEmpty()) {
            require(Double.isFinite(Double.parseDouble(value)), "Invalid font size");
        } else if (key.equals("sdb_isStart") && !value.isEmpty()) {
            require(value.equals("true") || value.equals("false"), "Invalid timer state");
        } else if (key.equals("sdb_startTime") && !value.isEmpty()) {
            require(value.matches("[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}\\.[0-9]{3}([0-9]{3})?Z?"),
                    "Invalid timer date");
            java.text.SimpleDateFormat date = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss", java.util.Locale.ROOT);
            date.setLenient(false);
            date.setTimeZone(java.util.TimeZone.getTimeZone("UTC"));
            date.parse(value.substring(0, 19));
        } else if (key.equals("sdb_initialRindex") && !value.isEmpty()) {
            Integer.parseInt(value);
        }
    }
}
