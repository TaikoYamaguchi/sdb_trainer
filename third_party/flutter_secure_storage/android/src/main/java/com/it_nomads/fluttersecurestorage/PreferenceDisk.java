package com.it_nomads.fluttersecurestorage;

import android.content.Context;
import android.system.ErrnoException;
import android.system.Os;
import android.system.OsConstants;
import android.util.Xml;
import org.xmlpull.v1.XmlPullParser;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * SharedPreferences can translate unreadable XML to an empty map and can promote a .bak while
 * opening it. Inspect only this application's known preference files before opening a writer.
 */
final class PreferenceDisk {
    final boolean present;
    final boolean backup;
    final Map<String, Object> values;

    private PreferenceDisk(boolean present, boolean backup, Map<String, Object> values) {
        this.present = present;
        this.backup = backup;
        this.values = Collections.unmodifiableMap(values);
    }

    static boolean exists(File file) throws Exception {
        try {
            if (!OsConstants.S_ISREG(Os.lstat(file.getPath()).st_mode))
                throw new IOException("Unexpected storage file type");
            return true;
        } catch (ErrnoException error) {
            if (error.errno == OsConstants.ENOENT) return false;
            throw error;
        }
    }

    static void syncCommitted(Context context, String name) throws Exception {
        File directory = new File(context.getDataDir(), "shared_prefs");
        for (File target : new File[]{new File(directory, name + ".xml"), directory}) {
            java.io.FileDescriptor fd = Os.open(target.getPath(), OsConstants.O_RDONLY, 0);
            try { Os.fsync(fd); } finally { Os.close(fd); }
        }
    }

    static PreferenceDisk read(Context context, String name) throws Exception {
        File dir = new File(context.getDataDir(), "shared_prefs");
        File primary = new File(dir, name + ".xml");
        File rollback = new File(dir, name + ".xml.bak");
        boolean hasBackup = exists(rollback);
        boolean hasPrimary = exists(primary);
        Map<String, Object> result = new LinkedHashMap<>();
        if (!hasPrimary && !hasBackup) return new PreferenceDisk(false, false, result);
        try (FileInputStream input = new FileInputStream(hasBackup ? rollback : primary)) {
            XmlPullParser parser = Xml.newPullParser();
            parser.setInput(input, "UTF-8");
            if (parser.nextTag() != XmlPullParser.START_TAG || !"map".equals(parser.getName()))
                throw new IOException("Invalid storage document");
            while (parser.nextTag() == XmlPullParser.START_TAG) {
                String type = parser.getName();
                String key = parser.getAttributeValue(null, "name");
                if (key == null || result.containsKey(key)) throw new IOException("Invalid storage key");
                Object value;
                if ("string".equals(type)) {
                    value = parser.nextText();
                } else if ("boolean".equals(type)) {
                    String raw = parser.getAttributeValue(null, "value");
                    if (!"true".equals(raw) && !"false".equals(raw))
                        throw new IOException("Invalid storage boolean");
                    value = Boolean.valueOf(raw);
                    if (parser.nextTag() != XmlPullParser.END_TAG) throw new IOException("Invalid value");
                } else {
                    throw new IOException("Unknown storage value type");
                }
                result.put(key, value);
            }
            if (parser.getEventType() != XmlPullParser.END_TAG || !"map".equals(parser.getName()))
                throw new IOException("Incomplete storage document");
            while (parser.next() != XmlPullParser.END_DOCUMENT)
                if (parser.getEventType() != XmlPullParser.TEXT || !parser.isWhitespace())
                    throw new IOException("Unexpected storage content");
        }
        return new PreferenceDisk(true, hasBackup, result);
    }
}
