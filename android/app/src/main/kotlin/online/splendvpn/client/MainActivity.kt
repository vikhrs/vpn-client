package online.splendvpn.client

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.VpnService
import android.os.Build
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "splendvpn/vpn"
    private var pendingConfig: String? = null
    private var pendingSplitMode = "all"
    private var pendingSplitPackages = arrayListOf<String>()
    private var bridge: MethodChannel? = null

    private val permissionLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        val config = pendingConfig
        pendingConfig = null
        if (result.resultCode == Activity.RESULT_OK && config != null) {
            startTunnel(config, pendingSplitMode, pendingSplitPackages)
            bridge?.invokeMethod("vpnStarted", null)
        } else {
            SplendVpnService.state = "disconnected"
            bridge?.invokeMethod("vpnError", "VPN permission was not granted")
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        bridge = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        bridge?.setMethodCallHandler { call, result ->
            when (call.method) {
                "isSupported" -> result.success(true)
                "startVpn" -> {
                    val config = call.argument<String>("xrayJson")
                    if (config.isNullOrBlank()) {
                        result.error("INVALID_CONFIG", "Empty Xray config", null)
                    } else {
                        val mode = call.argument<String>("splitMode") ?: "all"
                        val packages = ArrayList(call.argument<List<String>>("splitPackages") ?: emptyList())
                        val permissionIntent = VpnService.prepare(this)
                        if (permissionIntent == null) {
                            startTunnel(config, mode, packages)
                            result.success(null)
                        } else {
                            SplendVpnService.state = "authorizing"
                            pendingConfig = config
                            pendingSplitMode = mode
                            pendingSplitPackages = packages
                            permissionLauncher.launch(permissionIntent)
                            result.success(null)
                        }
                    }
                }
                "stopVpn" -> {
                    startService(Intent(this, SplendVpnService::class.java)
                        .setAction(SplendVpnService.ACTION_STOP))
                    result.success(null)
                }
                "getVpnState" -> result.success(SplendVpnService.state)
                "pingNode" -> {
                    val config = call.argument<String>("xrayJson")
                    if (config.isNullOrBlank()) result.error("INVALID_CONFIG", "Empty Xray config", null)
                    else {
                        try { result.success(SplendVpnService.pingConfig(config)) }
                        catch (error: Throwable) { result.error("PING_FAILED", error.message, null) }
                    }
                }
                "getInstalledApps" -> result.success(installedApps())
                else -> result.notImplemented()
            }
        }
    }

    private fun installedApps(): List<Map<String, String>> {
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val resolved = if (Build.VERSION.SDK_INT >= 33) {
            packageManager.queryIntentActivities(
                launcher, PackageManager.ResolveInfoFlags.of(0L)
            )
        } else {
            @Suppress("DEPRECATION")
            packageManager.queryIntentActivities(launcher, 0)
        }
        return resolved
            .mapNotNull { info ->
                val activity = info.activityInfo ?: return@mapNotNull null
                val packageName = activity.packageName
                if (packageName == packageName) null else null
                mapOf(
                    "packageName" to packageName,
                    "label" to info.loadLabel(packageManager).toString()
                )
            }
            .distinctBy { it["packageName"] }
            .sortedBy { it["label"]?.lowercase() }
    }

    private fun startTunnel(config: String, mode: String, packages: ArrayList<String>) {
        SplendVpnService.state = "connecting"
        startForegroundService(Intent(this, SplendVpnService::class.java).apply {
            action = SplendVpnService.ACTION_START
            putExtra(SplendVpnService.EXTRA_CONFIG, config)
            putExtra(SplendVpnService.EXTRA_SPLIT_MODE, mode)
            putStringArrayListExtra(SplendVpnService.EXTRA_SPLIT_PACKAGES, packages)
        })
    }
}
