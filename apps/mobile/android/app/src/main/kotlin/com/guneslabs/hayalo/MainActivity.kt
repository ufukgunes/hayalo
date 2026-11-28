package com.guneslabs.hayalo

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Keeps the screen on while the child traces (trace mode); see
        // lib/src/data/screen_awake.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hayalo/screen")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "keepOn" -> {
                        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                        if (call.arguments == true) {
                            window.addFlags(flag)
                        } else {
                            window.clearFlags(flag)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // Writes the shareable clip; see lib/src/data/clip_writer.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hayalo/clip")
            .setMethodCallHandler(ClipWriter())
    }
}
