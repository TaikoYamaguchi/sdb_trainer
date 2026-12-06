package com.tk_lck.supero

import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

class MainActivity : FlutterActivity() {
    private var second: FlutterEngine? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        if (intent.getBooleanExtra("u2_multi", false)) {
            val peer = FlutterEngine(applicationContext)
            second = peer
            val assets = FlutterInjector.instance().flutterLoader().findAppBundlePath()
            peer.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint(assets, "secondEngine"))
        }
    }

    override fun onDestroy() {
        second?.destroy()
        second = null
        super.onDestroy()
    }
}
