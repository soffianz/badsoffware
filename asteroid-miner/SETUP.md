# Phase 0 setup (Windows/Mac/Linux, you do this once)

## A. Godot
1. Go to godotengine.org > Download > **Godot Engine 4.x (Standard, NOT .NET)**. Unzip and run it.
2. Project Manager > **Import** > Browse > select `asteroid-miner/project.godot` > Import & Edit.
3. If it asks to convert/upgrade the project, accept.
4. Press **F5** (Play). You should see a pink screen saying "Phase 0 OK".
5. Editor menu > **Manage Export Templates** > **Download and Install**.

## B. Android toolchain
6. Install **OpenJDK 17** (Eclipse Temurin 17 from adoptium.net).
7. Install **Android Studio**, open it once, finish the first-run wizard.
8. Android Studio > More Actions > **SDK Manager** > SDK Tools tab, tick:
   Android SDK Platform-Tools, Build-Tools, Command-line Tools (latest), CMake, plus
   the SDK Platform version listed in Godot's "Exporting for Android" docs (docs.godotengine.org). Apply.
9. Godot > **Editor > Editor Settings > Export > Android**:
   - Java SDK Path: your JDK 17 folder
   - Android SDK Path: usually `~/Library/Android/sdk` (Mac), `%LOCALAPPDATA%\Android\Sdk` (Windows), `~/Android/Sdk` (Linux)
10. Debug keystore: Godot auto-generates one on first export if you let it, otherwise
    run `keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore debug.keystore -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999` and point Editor Settings > Export > Android > Debug Keystore at it (user `androiddebugkey`, password `android`).

## C. Phone
11. Settings > About phone > tap **Build number** 7 times.
12. Settings > System > Developer options > enable **USB debugging**.
13. Plug in via USB, accept the "Allow USB debugging" prompt.

## D. Export preset
14. Godot > **Project > Export...** > **Add...** > **Android**.
15. Right panel > Options:
    - **Package > Unique Name**: `com.soff.bswasteroidminer`
    - **Screen > Orientation**: Portrait (also tick "Immersive Mode" if you like)
16. Make sure **Use Gradle Build** is OFF for now.
17. Close the dialog. Top-right of the editor, click the **Android robot icon** (Remote Debug) > pick your phone. Or Project > Export > **Export Project** (tick Debug) to make an APK.

Done when the pink "Phase 0 OK" screen opens on your phone.
