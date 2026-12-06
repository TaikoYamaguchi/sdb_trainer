# Room 2.2.5 derives the implementation name from WorkDatabase and constructs
# it reflectively when the WorkManager content provider starts the process.
-keepnames class androidx.work.impl.WorkDatabase
-keep class androidx.work.impl.WorkDatabase_Impl {
    public <init>();
}
