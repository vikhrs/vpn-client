package online.splendvpn.client

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import androidx.core.app.NotificationCompat
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.lang.reflect.Proxy

class SplendVpnService : VpnService() {
    private var tun: ParcelFileDescriptor? = null
    private var binding: Class<*>? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START -> {
                val config = intent.getStringExtra(EXTRA_CONFIG) ?: return START_NOT_STICKY
                val mode = intent.getStringExtra(EXTRA_SPLIT_MODE) ?: "all"
                val packages = intent.getStringArrayListExtra(EXTRA_SPLIT_PACKAGES) ?: arrayListOf()
                createChannel()
                startForeground(NOTIFICATION_ID, notification())
                state = "connecting"
                Thread {
                    try {
                        startCore(config, mode, packages)
                        state = "connected"
                    } catch (_: Throwable) {
                        stopTunnel()
                        stopSelf()
                        state = "disconnected"
                    }
                }.start()
            }
            ACTION_STOP -> {
                stopTunnel()
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }

    private fun startCore(source: String, splitMode: String, splitPackages: List<String>) {
        val builder = Builder().setSession("SplendVPN").setMtu(1500)
            .addAddress("10.77.0.1", 30).addAddress("fd00:77::1", 126)
            .addRoute("0.0.0.0", 0).addRoute("::", 0)
            .addDnsServer("1.1.1.1")

        when (splitMode) {
            "onlySelected" -> {
                if (splitPackages.isEmpty()) error("Select at least one app for VPN routing")
                splitPackages.forEach { builder.addAllowedApplication(it) }
            }
            "excludeSelected" -> splitPackages.forEach { builder.addDisallowedApplication(it) }
            "all" -> Unit
            else -> error("Unknown split tunnel mode")
        }
        tun = builder.establish() ?: error("Android did not create the VPN interface")

        val config = JSONObject(source)
        val env = config.optJSONObject("env") ?: JSONObject().also { config.put("env", it) }
        env.put("xray.tun.fd", tun!!.fd)
        env.put("xray.location.asset", prepareGeoAssets().absolutePath)

        val klass = try { Class.forName("libXray.LibXray") }
        catch (_: ClassNotFoundException) {
            error("libXray.aar missing; run scripts/build_libxray_android.sh")
        }
        binding = klass
        registerProtectCallback(klass)
        invoke(klass, "runXray", JSONObject().put("xrayJson", config.toString()))
    }

    private fun prepareGeoAssets(): File {
        val directory = File(filesDir, "geo")
        if (!directory.exists() && !directory.mkdirs()) {
            error("Cannot create Xray geodata directory")
        }
        listOf("geoip.dat", "geosite.dat").forEach { name ->
            val target = File(directory, name)
            assets.open("geo/$name").use { input ->
                target.outputStream().use { output -> input.copyTo(output) }
            }
            if (!target.isFile || target.length() == 0L) {
                error("Xray geodata file is missing or empty: $name")
            }
        }
        return directory
    }

    private fun registerProtectCallback(klass: Class<*>) {
        val contract = Class.forName("libXray.DialerController")
        val proxy = Proxy.newProxyInstance(contract.classLoader, arrayOf(contract)) { _, method, args ->
            if (method.name == "protectFd") {
                val fd = (args?.firstOrNull() as? Number)?.toInt() ?: -1
                fd >= 0 && protect(fd)
            } else null
        }
        klass.getMethod("registerDialerController", contract).invoke(null, proxy)
        klass.getMethod("setDNS", contract, String::class.java)
            .invoke(null, proxy, "1.1.1.1:53")
    }

    private fun invoke(klass: Class<*>, method: String, payload: JSONObject) {
        val request = JSONObject().put("apiVersion", 3).put("method", method)
            .put("payload", payload).toString()
        val raw = klass.getMethod("invoke", String::class.java).invoke(null, request) as? String
            ?: error("libXray returned an empty response")
        val response = JSONObject(raw)
        if (!response.optBoolean("success", false)) {
            error(response.optString("error", "Xray error"))
        }
    }

    private fun stopTunnel() {
        try {
            val klass = binding ?: Class.forName("libXray.LibXray")
            invoke(klass, "stopXray", JSONObject())
            klass.getMethod("resetDNS").invoke(null)
        } catch (_: Throwable) { }
        tun?.close()
        tun = null
        binding = null
        state = "disconnected"
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "SplendVPN", NotificationManager.IMPORTANCE_LOW)
            )
        }
    }

    private fun notification(): Notification =
        NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("SplendVPN").setContentText("VPN-соединение активно")
            .setSmallIcon(android.R.drawable.stat_sys_warning).setOngoing(true).build()

    override fun onDestroy() { stopTunnel(); super.onDestroy() }

    companion object {
        const val ACTION_START = "online.splendvpn.START"
        const val ACTION_STOP = "online.splendvpn.STOP"
        const val EXTRA_CONFIG = "xray_config"
        const val EXTRA_SPLIT_MODE = "split_mode"
        const val EXTRA_SPLIT_PACKAGES = "split_packages"
        private const val CHANNEL_ID = "splendvpn_vpn"
        private const val NOTIFICATION_ID = 2401
        @Volatile var state = "disconnected"

        fun pingConfig(config: String): Int {
            val klass = Class.forName("libXray.LibXray")
            val payload = JSONObject()
                .put("configs", JSONArray().put(JSONObject().put("xrayJson", config)))
                .put("timeout", 5)
                .put("url", "https://cp.cloudflare.com/")
                .put("warm", true)
            val request = JSONObject().put("apiVersion", 3)
                .put("method", "pingBatch").put("payload", payload).toString()
            val raw = klass.getMethod("invoke", String::class.java).invoke(null, request) as? String
                ?: error("libXray ping returned no response")
            val response = JSONObject(raw)
            if (!response.optBoolean("success", false)) {
                error(response.optString("error", "Xray ping failed"))
            }
            val data = response.optJSONObject("data") ?: error("Missing ping result data")
            val results = data.optJSONArray("results") ?: error("Missing ping results")
            if (results.length() == 0) error("No ping result")
            return results.getJSONObject(0).optInt("delay", 10000)
        }
    }
}
