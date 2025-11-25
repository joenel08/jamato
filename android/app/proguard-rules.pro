# TensorFlow Lite rules
-keep class org.pytorch.** { *; }
-keep class ai.fritz.** { *; } // if using Fritz
-keep class com.facebook.soloader.** { *; }
-keep class org.tensorflow.** { *; }
-keep class org.tensorflow.lite.** { *; }
-keep class org.tensorflow.lite.gpu.** { *; }
-keep class org.tensorflow.lite.support.** { *; }
-keep class com.google.** { *; }
-keep class kotlin.** { *; }
-keep class androidx.** { *; }

# Prevent R8 from stripping GPU delegate classes
-keep class org.tensorflow.lite.gpu.GpuDelegateFactory$Options { *; }
-keep class org.tensorflow.lite.gpu.GpuDelegate { *; }
-keep class org.tensorflow.lite.gpu.** { *; }  # Ensure all GPU classes are kept
-keepclassmembers class * {
    native <methods>;
}

# Ensure compatibility with R8 minification
-dontwarn org.tensorflow.lite.**
-dontwarn org.tensorflow.**
-dontwarn com.google.**
-dontwarn androidx.**
-dontwarn kotlin.**

# Keep serialization/deserialization classes
-keepnames class * implements java.io.Serializable
-keep class * implements java.io.Serializable { *; }
