# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# audio_service rules
-keep class com.ryanheise.audioservice.** { *; }

# just_audio rules
-keep class com.ryanheise.just_audio.** { *; }

# ExoPlayer rules (used by just_audio)
-keep class com.google.android.exoplayer2.** { *; }
-keep class androidx.media3.** { *; }

# general rules
-dontwarn io.flutter.**
-dontwarn com.ryanheise.**
