package com.it_nomads.fluttersecurestorage;

import android.app.ActivityManager;
import android.content.Context;
import android.content.SharedPreferences;
import android.os.Process;
import org.json.JSONObject;
import java.io.IOException;
import java.security.KeyStore;
import java.util.Enumeration;
import java.util.HashMap;
import java.util.Map;
import static com.it_nomads.fluttersecurestorage.PriorStorage.require;

/** One dispatcher for the app-owned namespace, shared by all Flutter engines in the default process. */
final class SuperoStorage {
    static final String PACKAGE = "com.tk_lck.supero";
    private static final String INVENTORY = "SuperoStorageInventoryV1";
    private static boolean needsColdOpen;
    private final Context context;
    private final KeyStore keys;
    private final GenerationMigration migration;
    private Map<String, Object> disk;
    private Map<String, String> plain;
    private PriorStorage cipher;
    private String pointer;

    static synchronized Object handle(Context context, FlutterSecureStorageConfig config,
                                      String method, Map<String, Object> args) throws Exception {
        require(!needsColdOpen, "Storage outcome unknown. Restart to retry.");
        ActivityManager manager = context.getSystemService(ActivityManager.class);
        boolean owner = false;
        if (manager != null && manager.getRunningAppProcesses() != null) {
            for (ActivityManager.RunningAppProcessInfo process : manager.getRunningAppProcesses()) {
                if (process.pid == Process.myPid()) {
                    owner = PACKAGE.equals(process.processName) && process.uid == Process.myUid();
                    break;
                }
            }
        }
        require(owner && PACKAGE.equals(context.getPackageName()), "Unexpected storage process");
        require(PriorStorage.DATA.equals(config.getEffectiveDataPrefsName()) && !config.hasStorageNamespace()
                && (config.getSharedPreferencesKeyPrefix() + "_").equals(PriorStorage.PREFIX)
                && !config.getEnforceBiometrics() && !config.getRequireBiometricsPerOperation()
                && "RSA_ECB_OAEPwithSHA_256andMGF1Padding".equals(config.getPrefOptionKeyCipherAlgorithm())
                && "AES_GCM_NoPadding".equals(config.getPrefOptionStorageCipherAlgorithm()),
                "Unexpected storage configuration");
        SuperoStorage store = new SuperoStorage(context);
        return store.dispatch(method, args);
    }

    private SuperoStorage(Context context) throws Exception {
        this.context = context;
        keys = KeyStore.getInstance("AndroidKeyStore");
        keys.load(null);
        migration = new GenerationMigration(context);
        PreferenceDisk data = PreferenceDisk.read(context, PriorStorage.DATA);
        PreferenceDisk wrapped = PreferenceDisk.read(context, PriorStorage.KEYS);
        PreferenceDisk config = PreferenceDisk.read(context, PriorStorage.CONFIG);
        require(!PreferenceDisk.read(context, PriorStorage.CONFIG + ":" + PriorStorage.DATA).present
                && !PreferenceDisk.read(context, PriorStorage.KEYS + ":" + PriorStorage.DATA).present,
                "Alternate storage state needs recovery");
        disk = new HashMap<>(data.values);
        Object committed = disk.get(GenerationMigration.POINTER);
        String existingGeneration = null;
        if (committed != null) {
            require(committed instanceof String, "Invalid storage pointer");
            pointer = (String) committed;
            JSONObject descriptor = new JSONObject(pointer);
            existingGeneration = GenerationMigration.alias(context, descriptor.getString("id"));
            cipher = GenerationMigration.cipher(context, keys, descriptor);
            Map<String, Object> records = new HashMap<>(disk);
            records.remove(GenerationMigration.POINTER);
            records.remove(INVENTORY);
            verifyInventory();
            plain = cipher.readAll(records);
            AccountGeneration.read(plain);
        } else if (data.present || wrapped.present || config.present) {
            require(data.present && wrapped.present, "Incomplete historical storage");
            Map<String, Object> records = new HashMap<>(disk);
            records.remove(INVENTORY);
            cipher = PriorStorage.open(context, records, wrapped.values, config.values, keys);
            if (disk.containsKey(INVENTORY) || disk.containsKey(PriorStorage.PREFIX + AccountGeneration.RECORD)) {
                verifyInventory();
            }
            plain = cipher.readAll(records);
            require(!plain.containsKey(AccountGeneration.RECORD) || cipher.usesGcm(),
                    "Unknown account metadata");
            AccountGeneration.read(plain);
        } else {
            plain = new HashMap<>();
        }

        // Unknown/discarded/biometric and alternate-generation material is never a clean install.
        String historical = PACKAGE + ".FlutterSecureStoragePluginKey";
        String owned = PACKAGE + ".SuperoStorage.";
        String stagedAlias = migration.pendingAlias(context);
        for (Enumeration<String> names = keys.aliases(); names.hasMoreElements();) {
            String name = names.nextElement();
            if (name.startsWith(owned)) {
                require(name.equals(existingGeneration) || name.equals(stagedAlias), "Unclaimed storage generation");
            } else if (name.startsWith(historical)) {
                require(wrapped.present && (name.equals(historical) || name.equals(historical + "OAEP")),
                        "Unclaimed historical alias");
            } else if (name.equals("_androidx_security_master_key_")) {
                require(data.present && disk.containsKey(PriorStorage.TINK_KEYS), "Unclaimed AndroidX key");
            }
        }
        if (pointer != null) migration.retireVerified(context, keys, pointer, plain, false);
        else migration.verifyPendingSource(context, keys, disk, plain, cipher == null || !cipher.usesGcm());
    }

    // Authenticate the complete current write set, including key identities and
    // the format pointer. This detects loss of a whole otherwise valid ciphertext.
    private static String inventory(Map<String, Object> entries) throws Exception {
        java.security.MessageDigest hash = java.security.MessageDigest.getInstance("SHA-256");
        for (String key : new java.util.TreeSet<>(entries.keySet())) {
            if (key.equals(INVENTORY)) continue;
            Object value = entries.get(key);
            require(value instanceof String, "Unexpected data preference type");
            for (String field : new String[]{key, (String) value}) {
                byte[] bytes = field.getBytes(java.nio.charset.StandardCharsets.UTF_8);
                hash.update(java.nio.ByteBuffer.allocate(4).putInt(bytes.length).array());
                hash.update(bytes);
            }
        }
        return "supero-inventory-v1:" + android.util.Base64.encodeToString(hash.digest(), android.util.Base64.NO_WRAP);
    }

    private void verifyInventory() throws Exception {
        Object encrypted = disk.get(INVENTORY);
        require(encrypted instanceof String && inventory(disk).equals(cipher.decrypt((String) encrypted)),
                "Incomplete stored generation");
    }

    private void writable() throws Exception {
        if (cipher != null && cipher.usesGcm()) return;
        // All existing encrypted values and their application structures have been decoded.
        JSONObject stage = migration.stage(context, keys, disk, plain);
        JSONObject descriptor = stage.getJSONObject("descriptor");
        Map<String, Object> replacement = GenerationMigration.values(stage.getJSONObject("replacement"));
        replacement.put(GenerationMigration.POINTER, descriptor.toString());
        PriorStorage target = GenerationMigration.cipher(context, keys, descriptor);
        replacement.put(INVENTORY, target.seal(inventory(replacement)));
        commit(replacement);
        pointer = descriptor.toString();
        cipher = target;
        verifyInventory();
        Map<String, Object> records = new HashMap<>(disk);
        records.remove(GenerationMigration.POINTER);
        records.remove(INVENTORY);
        require(cipher.readAll(records).equals(plain), "Cold recovery required after migration");
    }

    private void commit(Map<String, Object> after) throws Exception {
        PreferenceDisk before = PreferenceDisk.read(context, PriorStorage.DATA);
        require(before.values.equals(disk), "Storage changed during operation");
        SharedPreferences prefs = context.getSharedPreferences(PriorStorage.DATA, Context.MODE_PRIVATE);
        if (!prefs.getAll().equals(disk)) {
            needsColdOpen = true;
            throw new IOException("Storage cache differs from disk. Restart to retry.");
        }
        SharedPreferences.Editor editor = prefs.edit();
        for (String name : disk.keySet()) {
            if (!after.containsKey(name)) editor.remove(name);
        }
        for (Map.Entry<String, Object> entry : after.entrySet()) {
            if (!entry.getValue().equals(disk.get(entry.getKey()))) {
                // Only newly prepared ciphertext and the migration selector are written.
                editor.putString(entry.getKey(), (String) entry.getValue());
            }
        }
        needsColdOpen = true;
        if (!editor.commit()) throw new IOException("Storage commit failed. Restart to retry.");
        PreferenceDisk.syncCommitted(context, PriorStorage.DATA);
        PreferenceDisk durable = PreferenceDisk.read(context, PriorStorage.DATA);
        require(!durable.backup, "Backup remains after commit");
        require(durable.values.keySet().equals(after.keySet()), "Record names changed during commit");
        if (!durable.values.equals(after)) {
            for (Map.Entry<String, Object> field : after.entrySet()) {
                Object saved = durable.values.get(field.getKey());
                if (field.getValue().equals(saved)) continue;
                require(field.getValue().getClass().isInstance(saved), "Record type changed during commit");
                if (saved instanceof String && field.getValue() instanceof String) {
                    String expected = (String) field.getValue();
                    String actual = (String) saved;
                    require(!actual.trim().equals(expected.trim()), "Record boundary whitespace changed during commit");
                    require(!actual.replaceAll("\\s", "").equals(expected.replaceAll("\\s", "")),
                            "Record wrapping changed during commit");
                }
                require(false, "Record bytes changed during commit");
            }
        }
        disk = new HashMap<>(durable.values);
        needsColdOpen = false;
    }

    private void write(Map<String, String> next) throws Exception {
        writable();
        Map<String, Object> encrypted = new HashMap<>(disk);
        for (String key : plain.keySet()) {
            if (!next.containsKey(key)) encrypted.remove(PriorStorage.PREFIX + key);
        }
        for (Map.Entry<String, String> entry : next.entrySet()) {
            if (!entry.getValue().equals(plain.get(entry.getKey()))) {
                encrypted.put(PriorStorage.PREFIX + entry.getKey(), cipher.seal(entry.getValue()));
            }
        }
        encrypted.put(INVENTORY, cipher.seal(inventory(encrypted)));
        commit(encrypted);
        needsColdOpen = true;
        Map<String, Object> records = new HashMap<>(disk);
        records.remove(GenerationMigration.POINTER);
        records.remove(INVENTORY);
        verifyInventory();
        plain = cipher.readAll(records);
        require(plain.equals(next), "Account readback failed. Restart to retry.");
        AccountGeneration.read(plain);
        needsColdOpen = false;
    }

    private Object dispatch(String method, Map<String, Object> args) throws Exception {
        AccountGeneration session = AccountGeneration.read(plain);
        if ("sessionSnapshot".equals(method)) return session.snapshot();
        if ("activateSession".equals(method) || "revokeSession".equals(method)) {
            boolean activate = method.equals("activateSession");
            Object version = args.get("generation");
            require(version instanceof Integer || version instanceof Long, "Expected session generation");
            if (activate)
                require(args.get("email") instanceof String && args.get("token") instanceof String,
                        "Missing account fields");
            AccountGeneration updated = session.next(((Number) version).longValue(),
                    activate ? (String) args.get("email") : null, activate ? (String) args.get("token") : null);
            if (updated != session) {
                Map<String, String> next = new HashMap<>(plain);
                updated.stage(next);
                write(next);
            }
            if (!activate && pointer != null) migration.retireVerified(context, keys, pointer, plain, true);
            return AccountGeneration.read(plain).snapshot();
        }
        if ("readAll".equals(method)) {
            Map<String, String> visible = new HashMap<>(plain);
            visible.remove(AccountGeneration.RECORD);
            if (!"active".equals(session.state)) {
                visible.remove(AccountGeneration.EMAIL);
                visible.remove(AccountGeneration.TOKEN);
            }
            return visible;
        }
        require(!"deleteAll".equals(method), "Use targeted account revocation");
        require(args.get("key") instanceof String, "Missing preference key");
        String key = (String) args.get("key");
        require(!key.isEmpty() && !key.equals(AccountGeneration.RECORD) && !key.endsWith("_BACKUP"),
                "Reserved preference key");
        boolean visible = !AccountGeneration.reserved(key) || "active".equals(session.state);
        switch (method) {
            case "read": return visible ? plain.get(key) : null;
            case "containsKey": return visible && plain.containsKey(key);
            case "write":
            case "delete":
                require(!AccountGeneration.reserved(key), "Use the atomic account operation");
                Map<String, String> next = new HashMap<>(plain);
                if ("delete".equals(method) || args.get("value") == null) next.remove(key);
                else {
                    String value = (String) args.get("value");
                    PriorStorage.validateAppRecord(key, value);
                    next.put(key, value);
                }
                if (!next.equals(plain)) write(next);
                return null;
            default: throw new IllegalArgumentException("Unsupported storage operation");
        }
    }
}
