// Checks that this computer and this folder are ready to run the app.
// From the project folder run:   dart tool/check.dart
import 'dart:io';

var failures = 0;
var warnings = 0;

void pass(String text) => stdout.writeln('  [ OK ]  $text');

void fail(String text, String fix) {
  failures++;
  stdout.writeln('  [FAIL]  $text');
  stdout.writeln('          Fix: $fix');
}

void warn(String text, String fix) {
  warnings++;
  stdout.writeln('  [WARN]  $text');
  stdout.writeln('          Tip: $fix');
}

Future<String?> output(String command, List<String> args) async {
  try {
    final result = await Process.run(command, args, runInShell: true);
    if (result.exitCode != 0) return null;
    return '${result.stdout}${result.stderr}';
  } on ProcessException {
    return null;
  }
}

Future<void> main() async {
  stdout.writeln('\nPadel Rental: setup check\n');

  // 1. Right folder
  if (File('pubspec.yaml').existsSync() &&
      File('pubspec.yaml').readAsStringSync().contains('name: padel_rental')) {
    pass('Running inside the project folder');
  } else {
    fail(
      'This is not the project folder (no pubspec.yaml here)',
      'cd into the folder that contains pubspec.yaml, then run this again. '
          'After unzipping you may have a folder inside a folder.',
    );
    exit(1);
  }
  final path = Directory.current.path;
  if (path.contains('(') || path.contains(')')) {
    warn(
      'The folder path contains brackets: $path',
      'Move the project to a simple path such as C:\\padel_rental.',
    );
  }

  // 2. Flutter
  final flutter = await output('flutter', ['--version']);
  if (flutter == null) {
    fail(
      'Flutter is not installed or not on the PATH',
      'Install Flutter (docs.flutter.dev/get-started/install), then open a '
          'NEW terminal. In Android Studio use its Terminal tab.',
    );
  } else {
    final match = RegExp(r'Flutter (\d+)\.(\d+)').firstMatch(flutter);
    final major = int.tryParse(match?.group(1) ?? '') ?? 0;
    final minor = int.tryParse(match?.group(2) ?? '') ?? 0;
    if (major > 3 || (major == 3 && minor >= 44)) {
      pass('Flutter ${match!.group(0)!.substring(8)} found');
    } else {
      fail(
        'Flutter is older than 3.44 (${match?.group(0) ?? 'unknown version'})',
        'Run: flutter upgrade',
      );
    }
  }

  // 3. Android project and permissions
  final manifest = File('android/app/src/main/AndroidManifest.xml');
  var needsSetup = false;
  if (!manifest.existsSync()) {
    needsSetup = true;
    fail(
      'The android folder is missing',
      'Run: dart tool/setup.dart   (creates it and connects Firebase)',
    );
  } else {
    final xml = manifest.readAsStringSync();
    final missing = [
      for (final name in ['INTERNET', 'CAMERA', 'RECORD_AUDIO'])
        if (!xml.contains('android.permission.$name"')) name,
      if (!xml.contains('android.speech.RecognitionService')) 'speech query',
    ];
    if (missing.isEmpty) {
      pass('Android permissions (internet, camera, microphone) are set');
    } else {
      fail(
        'AndroidManifest.xml lacks: ${missing.join(', ')}',
        'Run: dart tool/setup.dart --no-firebase',
      );
    }
  }

  // 4. Firebase keys
  final options = File('lib/firebase_options.dart');
  final optionsText = options.existsSync() ? options.readAsStringSync() : '';
  if (optionsText.isEmpty || optionsText.contains('PLACEHOLDER')) {
    needsSetup = true;
    fail(
      'Firebase is not connected (firebase_options.dart is a placeholder)',
      'Ask the team for the project folder that already has it, or run: '
          'dart tool/setup.dart  (sign in as the Firebase project owner)',
    );
  } else if (optionsText.contains('projcomptmobile3')) {
    pass('Firebase keys found for project projcomptmobile3');
  } else {
    warn(
      'Firebase keys are for a different project than projcomptmobile3',
      'Fine if you use your own project, otherwise run: dart tool/setup.dart',
    );
  }

  // 5. Packages
  if (File('.dart_tool/package_config.json').existsSync()) {
    pass('Packages are downloaded');
  } else {
    fail('Packages are not downloaded yet', 'Run: flutter pub get');
  }

  // 6. A device or emulator
  final devices = await output('flutter', ['devices']);
  if (devices != null) {
    if (devices.contains('android')) {
      pass('An Android phone or emulator is available');
    } else {
      warn(
        'No Android phone or emulator is running',
        'Plug in a phone with USB debugging on, or start one in Android '
            'Studio > Device Manager.',
      );
    }
  }

  stdout.writeln('');
  if (failures == 0) {
    stdout.writeln(
      'All checks passed'
      '${warnings > 0 ? ' ($warnings warning(s) above)' : ''}.\n'
      'Run the app with:  flutter run\n'
      '(or press the green Run button in Android Studio)',
    );
  } else {
    stdout.writeln(
      '$failures problem(s) found. Fix them in the order shown, '
      'then run this check again.',
    );
    if (needsSetup) {
      stdout.writeln('Most of these are solved by:  dart tool/setup.dart');
    }
    exit(1);
  }
}
