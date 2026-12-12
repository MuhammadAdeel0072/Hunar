// android/app/src/main/kotlin/<your/package>/MainActivity.kt
// FLAG_SECURE for Admin screens (SRS FR-ADM-M8): no screenshots, hidden in recent apps.
package pk.hunarnearme.hunar_near_me

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hunar/secure").setMethodCallHandler { call, result ->
            when (call.method) {
                "enable" -> window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
                "disable" -> window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
            result.success(null)
        }
    }
}
