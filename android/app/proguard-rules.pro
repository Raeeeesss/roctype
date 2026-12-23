# ROC Type Release R8 / ProGuard Hardening Rules
# 1. Native Android Warm-Editorial InputMethodService & Bridge
-keep class com.roc.type.ime.** { *; }
-keep class com.roc.type.bridge.** { *; }
-keep class com.roc.type.MainActivity { *; }

# 2. SQLCipher / SQLite3MultipleCiphers FFI & Native Assets
-keep class net.zetetic.** { *; }
-dontwarn net.zetetic.**

# 3. Sherpa-ONNX Offline Speech Recognition & Silero VAD
-keep class com.k2fsa.sherpa.onnx.** { *; }
-keepclassmembers class com.k2fsa.sherpa.onnx.** { *; }
-dontwarn com.k2fsa.sherpa.onnx.**

# 4. Google AI Edge LiteRT-LM & JNI Bindings (defense-in-depth with consumer-rules.pro)
-keep class com.google.ai.edge.litertlm.** { *; }
-keepclassmembers class com.google.ai.edge.litertlm.** { *; }
-keepnames class com.google.ai.edge.litertlm.** { *; }
-keep class com.google.ai.edge.litertlm.**$* { *; }
-keepclassmembers class com.google.ai.edge.litertlm.**$* { *; }
-keep class kotlin.Metadata { *; }
-dontwarn com.google.ai.edge.**
-dontwarn org.tensorflow.lite.**

# 5. RevenueCat Play Billing
-keep class com.revenuecat.purchases.** { *; }
