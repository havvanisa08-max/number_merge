# Number Merge - R8 kuralları (release).

# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**
# Flutter deferred components (kullanılmıyor) için Play Core uyarıları
-dontwarn com.google.android.play.core.**

# Google Mobile Ads / UMP (eklentinin kendi kuralları da var, emniyet için)
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.ump.** { *; }
-keep class io.flutter.plugins.googlemobileads.** { *; }
-dontwarn com.google.android.gms.**

# audioplayers
-keep class xyz.luan.audioplayers.** { *; }

# shared_preferences
-keep class io.flutter.plugins.sharedpreferences.** { *; }

# WorkManager / Room (reklam SDK'sı üzerinden gelir). Room, veritabanı sınıfını
# "<Ad>_Impl" adıyla yansıma ile açar; R8 bunu silince uygulama açılışta çöker.
-keep class * extends androidx.room.RoomDatabase { <init>(...); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class androidx.work.impl.** extends androidx.room.RoomDatabase { *; }
