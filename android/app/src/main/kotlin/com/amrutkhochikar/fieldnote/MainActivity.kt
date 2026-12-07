package com.amrutkhochikar.fieldnote

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

// FlutterFragmentActivity (not FlutterActivity) because local_auth needs a
// FragmentActivity to host the BiometricPrompt.
class MainActivity : FlutterFragmentActivity() {

    private var scopedStorage: ScopedStorageChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        scopedStorage = ScopedStorageChannel(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        scopedStorage?.dispose()
        scopedStorage = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
