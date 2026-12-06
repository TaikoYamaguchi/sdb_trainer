# Independent AGP 9.3.3 qualification

**Recommend proposing the 9.3.1 → 9.3.3 patch.** Session `/root/storage_patch_review` examined the exact isolated qualification at `992607498474673364287b77be7270140f5c8521`. The tracked product settings and reviewed U2 spec still select 9.3.1. The scratch preparation script checks for exactly one matching original plugin declaration and changes only its version for this matrix experiment. The workflow selects the hosted x64 JDK 17 through JAVA_HOME and PATH, and uses the usual release APK and appbundle commands. The checked Gradle configuration retains Java/Kotlin target 17, Gradle 9.5.0, compile SDK 37, target SDK 36 and min SDK 24. I found no added lint exclusions, `-x`, `abortOnError=false` or disabled release checks. The log lacks an independent Gradle daemon/JDK patch-level printout and a separate complete lint task report.

**Failure evidence and official fix.** At `5c213d417ae753e98ca5aa3ad6d2d3397c4e2598` the 9.3.1 build stopped in the Firebase Core release lint task with the JavaDocParser/List.removeLast linkage failure. Google's release notes put issue 522845800 under **9.3.2**. The official compatibility table lists JDK 17 and Gradle 9.5.0. Google Maven publishes `com.android.tools.build:gradle:9.3.3` and its POM declares lint-model 32.3.3. This supports selecting the subsequent 9.3.3 patch. The two CI commits also differ in application code and the lockfile, so they are not a controlled same-tree A/B pair. [Failed 9.3.1 job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47659180215/job/146112530806) [Official release notes](https://developer.android.com/build/releases/agp-9-3-0-release-notes?hl=en#fixed-issues-agp-9.3.2) [Published POM](https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle/9.3.3/gradle-9.3.3.pom)

**Compilation and identity.** The isolated 9.3.3 job resolved the enforced lock, passed 30 Flutter tests and completed both release compiles. Signing and manifest/resource/DEX checks on the APK confirmed `com.tk_lck.supero`, version 1.5.9+122, SDK 24/36, compile SDK 37, synthetic provider configuration and the expected exported callback and compiled classes. The job independently recorded the AAB digest but did not apply the APK identity verifier to the bundle. GitHub retained no downloadable Actions artifact for an independent binary rehash. [9.3.3 job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47660992523/job/146118250122)

**High remaining gate — API 24 app launch was not established.** The isolated guest booted and reported API 24. The on-disk APK passed its second checksum verification. The job then exited 137 without proof that the package installed and displayed the app. The log establishes neither the termination cause nor a link to AGP. The previous lint failure did not recur in the completed compile, but the entire 9.3.3 workflow failed. The original spec/plan still need an explicit reviewed matrix update and subsequent validation on the actual checked-in pin. Device, update, product, PlaySpec and release gates remain separate.

| Raw material | SHA-256 |
| --- | --- |
| Original U2 spec | c6ad8f9f88fbd12519a8485b21b0c9c17b4239c177ca0b51381837ba2763e753 |
| Original U2 plan | 277427593ef0d2d593b1a2a3ff837135639c197eb1d60e68b693f5fbe6312392 |
| Product settings.gradle (9.3.1) | b234ddef24a1249bdbeb304a805e254203ddb2e242ae8a35511fdeaec2c53aa9 |
| Scratch preparation script | 2214815db13f9fa6fa36c70bd05ec7df45bea81bf0701ca3ef5e5f3fcc1c385c |
| Product workflow | f57a420c745c9a39629db3d77eeae684d10ce27ff447717f72ccad458d949139 |
| APK verifier | 888f452493d40077d09a4adf39a63467a6150ec7c450d70825c4a5b7abee6ee9 |
| Prior failing job raw GitHub log | eae63b1fb91017054703072e0c6ada4b3067dcf300904eb7f7e0a9474c353599 |
| Candidate job raw GitHub log | 7b6ea942193c3ff4bd1d22c9fa572915fb3b324a2c248442b8cada837d3c18a9 |
| Official release-notes HTML fetched with hl=en | e00d9aa92ad6e8fcc9a697b573f65e7fec9db8a91850a40a7c016818d5baf827 |
| Google Maven POM | 27d27f8d7b4c47a2bbf5f1a28050416ab1c0675018c48ce135da3f8c4e2e8572 |
| APK from CI | 56641c91d4c7ee7b658b30d208c8a059cfa133bcd6b772a8fe237f39a61552c7 |
| AAB from CI | ab7a7876ef5c1b081dda8daea401c7e76cc72e0fbc64add0be0290732b25d842 |
| APK test signing certificate from CI | 073491cc9bc7b46770c435ce04cb7a56398fef5d9bf56f7908a0d1fc59e53c6f |
| pubspec.lock, checked-in and CI | bf31cd61257390eff1ddfad25f68dadf2800a73eee79e54675f4139849fd7d31 |

**Verdict — supported for proposal, 95/100 on this narrow qualification.** Deductions are 3 for the different application baselines and 2 for the absence of an independently rehashable retained APK/AAB and explicit Gradle JVM version report. This review advances no workflow gate and changes no repository source.
