package com.voltvault.app

import android.annotation.SuppressLint
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.math.roundToInt

class BatteryPlugin(private val context: Context, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val methodChannel = MethodChannel(messenger, "voltvault/battery")
    private val eventChannel = EventChannel(messenger, "voltvault/battery_events")
    private var sink: EventChannel.EventSink? = null
    private var receiverRegistered = false

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(ctx: Context?, intent: Intent?) {
            val event = batteryInfo(intent)
            sink?.success(event)
        }
    }

    fun register() {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getBatteryInfo" -> result.success(batteryInfo(null))
            "startBatteryMonitoring" -> {
                registerReceiver()
                BatteryMonitorService.start(context)
                result.success(true)
            }
            "stopBatteryMonitoring" -> {
                unregisterReceiver()
                BatteryMonitorService.stop(context)
                result.success(true)
            }
            "requestIgnoreBatteryOptimizations" -> {
                openBatteryOptimizationSettings()
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        registerReceiver()
        sink?.success(batteryInfo(null))
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        unregisterReceiver()
    }

    private fun registerReceiver() {
        if (receiverRegistered) return
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_BATTERY_CHANGED)
            addAction(Intent.ACTION_POWER_CONNECTED)
            addAction(Intent.ACTION_POWER_DISCONNECTED)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            context.registerReceiver(receiver, filter)
        }
        receiverRegistered = true
    }

    private fun unregisterReceiver() {
        if (!receiverRegistered) return
        runCatching { context.unregisterReceiver(receiver) }
        receiverRegistered = false
    }

    @SuppressLint("BatteryLife")
    private fun openBatteryOptimizationSettings() {
        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val packageName = context.packageName
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !pm.isIgnoringBatteryOptimizations(packageName)) {
            Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:$packageName"))
        } else {
            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
        }
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        runCatching { context.startActivity(intent) }
    }

    private fun batteryInfo(intent: Intent?): Map<String, Any?> {
        val sticky = intent ?: context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val manager = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val level = sticky?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1)?.takeIf { it >= 0 }
        val scale = sticky?.getIntExtra(BatteryManager.EXTRA_SCALE, -1)?.takeIf { it > 0 }
        val percent = if (level != null && scale != null) ((level.toDouble() / scale) * 100).roundToInt() else null
        val statusCode = sticky?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
        val plugCode = sticky?.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1) ?: -1
        val healthCode = sticky?.getIntExtra(BatteryManager.EXTRA_HEALTH, -1) ?: -1
        val temp = sticky?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)?.takeIf { it != Int.MIN_VALUE }?.toDouble()?.div(10.0)
        val voltage = sticky?.getIntExtra(BatteryManager.EXTRA_VOLTAGE, Int.MIN_VALUE)?.takeIf { it != Int.MIN_VALUE }?.toDouble()?.div(1000.0)
        val currentNow = manager.longProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW)?.div(1000.0)
        val currentAverage = manager.longProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_AVERAGE)?.div(1000.0)
        val chargeCounterMah = manager.longProperty(BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER)?.div(1000.0)
        val capacityMah = if (chargeCounterMah != null && percent != null && percent > 0) chargeCounterMah * 100.0 / percent else null
        return mapOf(
            "level" to level,
            "scale" to scale,
            "percent" to percent,
            "status" to statusLabel(statusCode),
            "isCharging" to (statusCode == BatteryManager.BATTERY_STATUS_CHARGING || statusCode == BatteryManager.BATTERY_STATUS_FULL),
            "plugType" to plugLabel(plugCode),
            "health" to healthLabel(healthCode),
            "temperatureC" to temp,
            "voltageV" to voltage,
            "currentNowMa" to currentNow,
            "currentAverageMa" to currentAverage,
            "chargeCounterMah" to chargeCounterMah,
            "capacityMah" to capacityMah,
            "technology" to (sticky?.getStringExtra(BatteryManager.EXTRA_TECHNOLOGY) ?: "Not supported"),
            "deviceModel" to "${Build.MANUFACTURER} ${Build.MODEL}",
            "androidVersion" to Build.VERSION.RELEASE
        )
    }

    private fun BatteryManager.longProperty(id: Int): Double? {
        val value = getLongProperty(id)
        return if (value == Long.MIN_VALUE || value == 0L) null else value.toDouble()
    }

    private fun statusLabel(value: Int) = when (value) {
        BatteryManager.BATTERY_STATUS_CHARGING -> "Charging"
        BatteryManager.BATTERY_STATUS_DISCHARGING -> "Discharging"
        BatteryManager.BATTERY_STATUS_FULL -> "Full"
        BatteryManager.BATTERY_STATUS_NOT_CHARGING -> "Not charging"
        else -> "Unknown"
    }

    private fun plugLabel(value: Int) = when (value) {
        BatteryManager.BATTERY_PLUGGED_AC -> "Wall charger"
        BatteryManager.BATTERY_PLUGGED_USB -> "USB"
        BatteryManager.BATTERY_PLUGGED_WIRELESS -> "Wireless"
        BatteryManager.BATTERY_PLUGGED_DOCK -> "Dock"
        else -> "Unknown"
    }

    private fun healthLabel(value: Int) = when (value) {
        BatteryManager.BATTERY_HEALTH_COLD -> "Cold"
        BatteryManager.BATTERY_HEALTH_DEAD -> "Dead"
        BatteryManager.BATTERY_HEALTH_GOOD -> "Good"
        BatteryManager.BATTERY_HEALTH_OVERHEAT -> "Overheat"
        BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE -> "Over voltage"
        BatteryManager.BATTERY_HEALTH_UNSPECIFIED_FAILURE -> "Failure"
        else -> "Not supported"
    }
}
