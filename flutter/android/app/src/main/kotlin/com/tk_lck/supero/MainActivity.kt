package com.tk_lck.supero

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.plugin.common.MethodChannel
import android.view.LayoutInflater

class MainActivity: FlutterActivity() {
    private var storeChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        storeChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.tk_lck.supero/store").apply {
            setMethodCallHandler { call, result ->
                if (call.method != "openPlayStore") {
                    result.notImplemented()
                } else {
                    val intent = Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$packageName"))
                        .setPackage("com.android.vending")
                    try {
                        startActivity(intent)
                        result.success(true)
                    } catch (_: ActivityNotFoundException) {
                        result.success(false)
                    }
                }
            }
        }
        check(GoogleMobileAdsPlugin.registerNativeAdFactory(
            flutterEngine, "adFactoryExample", NativeAdFactoryExample(LayoutInflater.from(context))
        )) { "Native ad factory registration failed" }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        storeChannel?.setMethodCallHandler(null)
        storeChannel = null
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(flutterEngine, "adFactoryExample")
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
