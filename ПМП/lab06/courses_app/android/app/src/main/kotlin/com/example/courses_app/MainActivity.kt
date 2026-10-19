package com.example.courses_app

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.provider.AlarmClock
import androidx.annotation.RequiresApi

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    @RequiresApi(Build.VERSION_CODES.LOLLIPOP)
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(
            messenger,
            "com.example.courses/charging"
        ).setMethodCallHandler { call, result ->
            if (call.method == "isCharging") {
                getChargingState(result)
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            messenger,
            "com.example.courses/alarm"
        ).setMethodCallHandler { call, result ->
            if (call.method == "openAlarm") {
                openAlarm(call, result)
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            messenger,
            "com.example.courses/battery/android"
        ).setMethodCallHandler { call, result ->
            if (call.method == "getBatteryLevel") {
                getBatteryLevel(result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun getChargingState(result: MethodChannel.Result) {
        val batteryIntent = registerReceiver(
            null,
            IntentFilter(Intent.ACTION_BATTERY_CHANGED)
        )

        val status = batteryIntent?.getIntExtra(
            BatteryManager.EXTRA_STATUS,
            -1
        ) ?: -1

        if (
            status == -1 ||
            status == BatteryManager.BATTERY_STATUS_UNKNOWN
        ) {
            result.error(
                "UNAVAILABLE",
                "Состояние зарядки недоступно",
                null
            )
            return
        }

        val charging =
            status == BatteryManager.BATTERY_STATUS_CHARGING ||
                    status == BatteryManager.BATTERY_STATUS_FULL

        result.success(charging)
    }

    @RequiresApi(Build.VERSION_CODES.LOLLIPOP)
    private fun getBatteryLevel(result: MethodChannel.Result) {
        val batteryManager = getSystemService(
            Context.BATTERY_SERVICE
        ) as? BatteryManager

        val level = batteryManager?.getIntProperty(
            BatteryManager.BATTERY_PROPERTY_CAPACITY
        )

        if (level == null || level !in 0..100) {
            result.error(
                "UNAVAILABLE",
                "Уровень заряда недоступен",
                null
            )
            return
        }

        result.success(level)
    }

    @RequiresApi(Build.VERSION_CODES.GINGERBREAD)
    private fun openAlarm(
        call: MethodCall,
        result: MethodChannel.Result
    ) {
        val hour = call.argument<Int>("hour")
        val minute = call.argument<Int>("minute")
        val label = call.argument<String>("label") ?: ""

        if (
            hour == null ||
            minute == null ||
            hour !in 0..23 ||
            minute !in 0..59
        ) {
            result.error(
                "INVALID_ARGUMENTS",
                "Некорректное время будильника",
                null
            )
            return
        }

        val intent = Intent(AlarmClock.ACTION_SET_ALARM).apply {
            putExtra(AlarmClock.EXTRA_HOUR, hour)
            putExtra(AlarmClock.EXTRA_MINUTES, minute)
            putExtra(AlarmClock.EXTRA_MESSAGE, label)
            putExtra(AlarmClock.EXTRA_SKIP_UI, false)
        }

        try {
            startActivity(intent)

            result.success(null)
        } catch (e: ActivityNotFoundException) {
            result.error(
                "NO_ALARM_APP",
                "Не найдено приложение для установки будильника",
                null
            )
        } catch (e: SecurityException) {
            result.error(
                "PERMISSION_DENIED",
                "Нет разрешения на запуск установки будильника",
                null
            )
        }
    }
}
