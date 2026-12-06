package com.tk_lck.supero

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log

/** Local denial-only fixture for the generated disposable checkout. */
class ProductCancelActivity : Activity() {
    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        val request = intent.data ?: error("Missing offline request")
        val client = "00000000000000000000000000000007"
        val redirect = "kakao$client://oauth"
        check(packageName == "com.tk_lck.supero" && request.scheme == "https")
        check(request.host == "supero-u2-auth.invalid" && request.path == "/oauth/authorize")
        check(request.getQueryParameter("client_id") == client && request.getQueryParameter("redirect_uri") == redirect)
        val denied = Uri.parse(redirect).buildUpon().appendQueryParameter("error", "access_denied").build()
        val callback = Intent(Intent.ACTION_VIEW, denied).addCategory(Intent.CATEGORY_BROWSABLE).setPackage(packageName)
        val receiver = callback.resolveActivity(packageManager) ?: error("Missing test callback")
        check(receiver.className == "com.kakao.sdk.flutter.auth.AuthCodeHandlerActivity")
        Handler(Looper.getMainLooper()).postDelayed({
            Log.i("SuperoLab", "U2_KAKAO_TEST_DENIAL")
            startActivity(callback)
            finish()
        }, 400)
    }
}
