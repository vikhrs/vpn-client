package online.splendvpn.client

import android.app.Activity
import android.content.Intent
import android.net.VpnService
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "splendvpn/vpn"
    private var pendingConfig: String? = null
    private var bridge: MethodChannel? = null

    private val permissionLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        val config = pendingConfig
        pendingConfig = null
        if (result.resultCode == Activity.RESULT_OK && config != null) {
            startTunnel(config)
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
                        val permissionIntent = VpnService.prepare(this)
                        if (permissionIntent == null) {
                            startTunnel(config)
                            result.success(null)
                        } else {
                            SplendVpnService.state = "authorizing"
                            pendingConfig = config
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
                "getInstalledApps" -> result.success(emptyList<Map<String, String>>())
                else -> result.notImplemented()
            }
        }
    }

    private fun startTunnel(config: String) {
        SplendVpnService.state = "connecting"
        startForegroundService(Intent(this, SplendVpnService::class.java).apply {
            action = SplendVpnService.ACTION_START
            putExtra(SplendVpnService.EXTRA_CONFIG, config)
        })
    }
}
