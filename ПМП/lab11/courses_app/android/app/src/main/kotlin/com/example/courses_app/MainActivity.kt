package com.example.courses_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "course_updates",
                "Уведомления CourseApp",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = "Новости и обновления учебных курсов"
            }
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
    }
}
