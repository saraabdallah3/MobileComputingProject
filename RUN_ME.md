# How to run this project (from the zip file)

Follow the steps in order. Each step has a check, so you know it worked before
moving on. Do not skip the checks.

**Android only.** Run the app on an Android phone or Android emulator. The web
and Windows versions are not set up.

---

## Step 0. Install the tools (once per computer)

| Tool | Get it from | Check (run in a terminal) |
|---|---|---|
| Android Studio with the **Flutter** and **Dart** plugins | developer.android.com/studio | File > Settings > Plugins |
| Flutter 3.44 or newer | docs.flutter.dev/get-started/install | `flutter --version` |

You do **not** need to install the Dart SDK separately. Flutter includes it.

In Android Studio set File > Settings > Languages & Frameworks > Flutter >
**Flutter SDK path** to the **folder** that contains `bin` (for example
`C:\src\flutter`), never to `flutter.bat` itself.

Check: `flutter doctor` shows a tick next to "Flutter" and "Android toolchain".

## Step 1. Unzip into a short, simple folder

Unzip to something like `C:\padel_rental`.

- Not inside Downloads, not in a folder with brackets such as `padel_rental (1)`.
- After unzipping, open the folder until you see `pubspec.yaml`, `lib` and
  `README.md` side by side. **That** is the project folder.

Check: the folder contains `pubspec.yaml`.

## Step 2. Open the project in Android Studio

File > Open > select the project folder from Step 1 > OK > **Trust**.

Check: the title at the top-left shows the path of your folder, and the
Project tree on the left shows `lib` and `pubspec.yaml`.
(If the yellow banner "Dart SDK is not configured" appears, fix the Flutter SDK
path from Step 0, then reopen the project.)

## Step 3. Download the packages

Open the **Terminal** tab at the bottom of Android Studio and run:

```
flutter pub get
```

Check: it ends with "Got dependencies!" and no red text.

## Step 4. Run the automatic check

```
dart tool/check.dart
```

It prints `[ OK ]`, `[WARN]` or `[FAIL]` for each requirement, and what to do
for every failure. Fix the failures in the order shown and run it again until
it says **All checks passed**.

If it says the `android` folder is missing or Firebase is not connected, you
got a zip without the generated files. Ask the team for the full project folder,
or follow **If you must connect Firebase yourself** at the end of this file.

## Step 5. Start a device

- **Real phone (best for camera and voice):** Settings > About phone > tap
  "Build number" 7 times > Developer options > turn on **USB debugging** >
  plug in the cable > accept the prompt on the phone.
- **Emulator:** Android Studio > Tools > Device Manager > Create Device >
  choose an image with the **Play Store** icon > start it.

Check: `flutter devices` lists the phone or emulator.

## Step 6. Run

Select the device in the top bar and press the green **Run** button, or:

```
flutter run
```

The first build takes 5 to 10 minutes. Later runs are much faster.

Check: the **Login** screen of "Padel Rental" opens.

---

## Using the app for the first time

The database starts empty, so do this once:

1. Tap **Create an account** and sign up (this is your first, player account).
2. Open the Firebase console:
   <https://console.firebase.google.com/project/projcomptmobile3/firestore>
   Firestore Database > `users` > your document > change `role` from
   `player` to `owner` > Update. The app switches to the owner screens.
   (Only a member of the Firebase project can do this step.)
3. Owner > Categories > **Add starter categories**.
4. Owner > Equipment > tap the **Equipment** button to add equipment. Enter a
   name, category, rental price and total quantity. New equipment starts with
   all units available; edits preserve the units already rented out.
5. Log out and sign up a second account. It stays a player. Browse, search,
   add items to the cart, change quantities and days, check the total, submit.
6. Log back in as the owner: **Returns** > Mark returned, then **Report** >
   pick today's date.

---

## Common problems

| What you see | What to do |
|---|---|
| `pub` or `flutter` is not recognized | Open a NEW terminal, or use the Terminal tab inside Android Studio. Check Step 0. |
| "Dart SDK is not configured" | Set the Flutter SDK path (Step 0). It wants the folder, not `flutter.bat`. |
| "AndroidManifest.xml could not be found" | Android Studio opened the wrong folder, or the zip has no `android` folder. Open the folder that contains `android` (Step 1 and 2). |
| "Firebase is not configured yet" on the phone | `lib/firebase_options.dart` is still a placeholder. Run `dart tool/check.dart`. |
| "Could not load data" or "permission denied" | The database rules are not published. Ask the project owner to run `firebase deploy --only firestore --project projcomptmobile3`. |
| Gradle or SDK error on the first build | Android Studio > Settings > Languages & Frameworks > Android SDK > install the SDK platform and the Command-line Tools it asks for, then run again. |
| Emulator screen is black | Device Manager > the three dots > Cold Boot Now. |
| Voice search does not work | Use a real phone, or an emulator image with the Play Store, and allow the microphone. |
| Barcode scan does not work | Allow the camera permission. Emulators show a fake scene, so test on a phone. |

---

## If you must connect Firebase yourself

Only needed when `dart tool/check.dart` reports that Firebase is not connected.
The Firebase project owner (`saraprimrose884@gmail.com`) does this once and
shares the resulting project folder with the team, so everyone else can skip it.

```
npm install -g firebase-tools
dart tool/setup.dart
```

Sign in with the Google account that owns the project. When asked, enter the
project ID `projcomptmobile3` and answer `y` (it already exists). The script
creates `android/`, writes `lib/firebase_options.dart`, publishes the database
rules and turns on Email/Password sign-in.

## For the person who shares the project

Before zipping, make sure the folder contains the generated `android/` folder
and a real `lib/firebase_options.dart`. Delete the `build/` and `.dart_tool/`
folders to keep the zip small (they are re-created by `flutter pub get`). Then
teammates only need Steps 0 to 6.
