# ProGuard / R8 rules for Easy English

# WorkManager & Room (Prevents "Failed to create an instance of androidx.work.impl.WorkDatabase")
-keep class androidx.work.impl.WorkDatabase { *; }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class * extends androidx.room.RoomDatabase {
    void <init>();
    *;
}
-keepclassmembers class * extends androidx.room.RoomDatabase {
    <init>();
}
-keep @androidx.room.Entity class * { *; }
-keepclassmembers class * {
    @androidx.room.Dao <methods>;
}
-dontwarn androidx.work.impl.**

# Google Mobile Ads (AdMob)
-keep public class com.google.android.gms.ads.** { *; }
-keep public class com.google.ads.** { *; }
-dontwarn com.google.android.gms.ads.**

# Firebase
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
