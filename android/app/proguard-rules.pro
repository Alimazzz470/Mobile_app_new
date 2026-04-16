# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Dio
-keep class dio.** { *; }
-keepclassmembers class dio.** { *; }

# Riverpod
-keep class riverpod.** { *; }
-keep class com.example.** { *; }

# EasyLocalization
-keep class easy_localization.** { *; }

# Socket.IO
-keep class io.socket.** { *; }
-keepclassmembers class io.socket.** { *; }

# Flutter Secure Storage
-keep class com.it_nomads.fluttersecurestorage.** { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep Flutter generated classes
-keep class io.flutter.embedding.engine.loader.FlutterLoader { *; }

# Keep model classes (fromJson/toJson via reflection)
-keep class com.spartrans.driver.** { *; }
-keep class **.Model { *; }
-keep class **.Model$Factory { *; }

# Suppress warnings from transitive dependencies
-dontwarn org.jetbrains.annotations.**
-dontwarn javax.annotation.**

# Google Play Core (Flutter deferrer components)
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**
-dontwarn com.google.android.gms.**
-dontwarn com.google.android.play.**
