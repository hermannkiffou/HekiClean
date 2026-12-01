package africa.heki.clean

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val soundUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            val audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Suivi des commandes",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = "Alertes sur l'avancement de vos commandes Heki Clean."
                enableVibration(true)
                // Pastille numérique sur l'icône de l'app (selon le lanceur).
                setShowBadge(true)
                setSound(soundUri, audioAttributes)
                // Affiche le contenu des notifications sur l'écran verrouillé.
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
            getSystemService(NotificationManager::class.java).also { manager ->
                // Ancien canal : Android conserve ses réglages définitivement.
                manager.deleteNotificationChannel(LEGACY_CHANNEL_ID)
                manager.createNotificationChannel(channel)
            }
        }
    }

    companion object {
        private const val CHANNEL_ID = "heki_clean_updates_v2"
        private const val LEGACY_CHANNEL_ID = "heki_clean_updates"
    }
}
