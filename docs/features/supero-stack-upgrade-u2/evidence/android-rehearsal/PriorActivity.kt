package com.tk_lck.supero

import com.it_nomads.fluttersecurestorage.PriorReaderProbe
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "supero.lab/prior-reader")
            .setMethodCallHandler { call, result ->
                if (call.method == "format") {
                    try {
                        result.success(PriorReaderProbe.format(applicationContext, call.arguments as String))
                    } catch (error: Exception) {
                        result.error("format_snapshot", error.javaClass.simpleName, null)
                    }
                } else if (call.method != "compare") {
                    result.notImplemented()
                } else {
                    try {
                        result.success(PriorReaderProbe.compare(applicationContext, call.arguments<Map<String, String>>() ?: emptyMap()))
                    } catch (error: Exception) {
                        result.error("prior_reader", error.javaClass.simpleName + ": " + error.message, null)
                    }
                }
            }
    }
}
