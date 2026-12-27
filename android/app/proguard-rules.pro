# Flutter Local Notifications (scheduled receivers & notification payloads)
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class androidx.core.app.NotificationCompat** { *; }

# Keep Google Gson TypeToken/models if pulled in transitively by plugins
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn com.google.errorprone.annotations.**
