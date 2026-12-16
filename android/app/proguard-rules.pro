# Keep ONNX Runtime JNI classes & enums used by flutter_onnxruntime
-keep class ai.onnxruntime.** { *; }
-dontwarn ai.onnxruntime.**

# Keep app classes (MethodChannel / EventChannel / MainActivity)
-keep class com.sehati.** { *; }

# Keep Flutter plugins & camera / ML Kit classes used by camera & mobile_scanner
-keep class io.flutter.plugins.** { *; }
-keep class androidx.camera.** { *; }
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**
