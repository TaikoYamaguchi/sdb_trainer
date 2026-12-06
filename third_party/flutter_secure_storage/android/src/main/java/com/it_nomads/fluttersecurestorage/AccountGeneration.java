package com.it_nomads.fluttersecurestorage;

import org.json.JSONObject;
import java.util.HashMap;
import java.util.Map;
import java.util.Objects;

/** Compatibility fields and the authority record are a single encrypted preferences write set. */
final class AccountGeneration {
    static final String EMAIL = "sdb_email";
    static final String TOKEN = "sdb_token";
    static final String RECORD = "_supero_account_v1";

    final long number;
    final String state;
    final String email;
    final String token;

    private AccountGeneration(long number, String state, String email, String token) {
        this.number = number;
        this.state = state;
        this.email = email;
        this.token = token;
    }

    private static boolean usable(String value) { return value != null && !value.isEmpty(); }

    static AccountGeneration read(Map<String, String> values) throws Exception {
        String email = values.get(EMAIL);
        String token = values.get(TOKEN);
        String raw = values.get(RECORD);
        if (raw == null) {
            String state = email == null && token == null ? "empty" :
                    usable(email) && usable(token) ? "legacy" : "incomplete";
            return new AccountGeneration(0, state, email, token);
        }
        JSONObject record = new JSONObject(raw);
        Object sequence = record.get("generation");
        PriorStorage.require(sequence instanceof Integer || sequence instanceof Long, "Invalid generation");
        long number = ((Number) sequence).longValue();
        PriorStorage.require(number > 0 && Integer.valueOf(1).equals(record.get("version")),
                "Unknown account record");
        String state = record.getString("state");
        if ("active".equals(state)) {
            PriorStorage.require(record.length() == 5 && usable(email) && usable(token)
                    && email.equals(record.get("email")) && token.equals(record.get("token")),
                    "Incomplete account generation");
        } else {
            PriorStorage.require("revoked".equals(state) && record.length() == 3
                    && email == null && token == null, "Invalid revocation record");
        }
        return new AccountGeneration(number, state, email, token);
    }

    AccountGeneration next(long expected, String email, String token) throws Exception {
        boolean active = email != null || token != null;
        PriorStorage.require(!active || (usable(email) && usable(token)), "Both account fields are required");
        String desired = active ? "active" : "revoked";
        PriorStorage.require(expected >= 0 && expected < Long.MAX_VALUE, "Invalid expected generation");
        if (number == expected + 1 && desired.equals(state)
                && Objects.equals(email, this.email) && Objects.equals(token, this.token)) return this;
        PriorStorage.require(number == expected, "Account generation changed");
        return new AccountGeneration(expected + 1, desired, email, token);
    }

    void stage(Map<String, String> values) throws Exception {
        JSONObject record = new JSONObject().put("version", 1).put("generation", number).put("state", state);
        if ("active".equals(state)) {
            record.put("email", email).put("token", token);
            values.put(EMAIL, email);
            values.put(TOKEN, token);
        } else {
            values.remove(EMAIL);
            values.remove(TOKEN);
        }
        values.put(RECORD, record.toString());
    }

    Map<String, Object> snapshot() {
        Map<String, Object> result = new HashMap<>();
        result.put("generation", number);
        result.put("state", state);
        if (state.equals("active") || state.equals("legacy")) {
            result.put("email", email);
            result.put("token", token);
        }
        return result;
    }

    static boolean reserved(String key) {
        return EMAIL.equals(key) || TOKEN.equals(key) || RECORD.equals(key);
    }
}
