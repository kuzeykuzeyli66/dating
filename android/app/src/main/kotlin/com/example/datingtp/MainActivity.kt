package com.example.datingtp

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannels()
    }
    
    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager = getSystemService(NotificationManager::class.java)
            
            // High Importance Channel - Mesajlar, eşleşmeler
            val highChannel = NotificationChannel(
                "high_importance_channel",
                "Önemli Bildirimler",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Mesaj, eşleşme ve arama bildirimleri"
                enableVibration(true)
                enableLights(true)
                setShowBadge(true)
            }
            notificationManager.createNotificationChannel(highChannel)
            
            // Default Channel - Genel bildirimler
            val defaultChannel = NotificationChannel(
                "default_channel",
                "Genel Bildirimler",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Genel uygulama bildirimleri"
            }
            notificationManager.createNotificationChannel(defaultChannel)
        }
    }
}
