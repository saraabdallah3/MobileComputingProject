// One-command project setup. From the project folder run:
//   flutter pub get
//   dart tool/setup.dart                 (Android files + Firebase)
//   dart tool/setup.dart --no-firebase   (Android files only)
import 'dart:io';

const org = 'com.padelrental';
const projectName = 'padel_rental';
const manifestPath = 'android/app/src/main/AndroidManifest.xml';

Future<void> main(List<String> args) async {
  if (!File('pubspec.yaml').existsSync()) {
    fail('Run this from the project folder (where pubspec.yaml is).');
  }

  step('1/4  Android project files');
  if (File(manifestPath).existsSync()) {
    stdout.writeln('Already there.');
  } else {
    await run('flutter', [
      'create',
      '--platforms=android',
      '--org',
      org,
      '--project-name',
      projectName,
      '.',
    ]);
  }

  step('2/4  Camera and microphone permissions');
  final manifest = File(manifestPath);
  manifest.writeAsStringSync(patchManifest(manifest.readAsStringSync()));
  stdout.writeln('AndroidManifest.xml is ready.');

  step('3/4  Packages');
  await run('flutter', ['pub', 'get']);

  if (args.contains('--no-firebase')) return;

  step('4/4  Firebase');
  if (!await works('firebase', ['--version'])) {
    fail(
      'The Firebase CLI is missing. Install Node.js, then run:\n'
      '  npm install -g firebase-tools\n'
      'and run this script again.',
    );
  }
  await run('firebase', ['login']);

  final create = ask('Create a NEW Firebase project? (y/n)').toLowerCase();
  final projectId = ask(
    'Project ID (lowercase letters, digits and dashes, 6-30 characters, '
    'for example padel-rental-team7)',
  );
  if (!RegExp(r'^[a-z][a-z0-9-]{4,28}[a-z0-9]$').hasMatch(projectId)) {
    fail('That is not a valid project ID.');
  }
  if (create == 'y') {
    await run('firebase', [
      'projects:create',
      projectId,
      '--display-name',
      'PadelRental',
    ]);
  }

  await run('dart', ['pub', 'global', 'activate', 'flutterfire_cli']);
  await run('dart', [
    'pub',
    'global',
    'run',
    'flutterfire_cli:flutterfire',
    'configure',
    '--project=$projectId',
    '--platforms=android',
    '--android-package-name=$org.$projectName',
    '--out=lib/firebase_options.dart',
    '--yes',
  ]);

  // Creates the Firestore database, uploads the security rules and turns on
  // Email/Password sign-in, as described in firebase.json.
  await run('firebase', [
    'deploy',
    '--only',
    'auth,firestore',
    '--project',
    projectId,
  ]);

  stdout.writeln(
    '\nDone. Start the app with:  flutter run\n'
    'To make an owner account, see "Owner account" in README.md.',
  );
}

/// Adds what the camera, voice search and network need. Safe to run twice.
String patchManifest(String xml) {
  // Windows files use \r\n; work on \n and convert back at the end.
  final crlf = xml.contains('\r\n');
  var result = xml.replaceAll('\r\n', '\n');
  for (final name in ['INTERNET', 'CAMERA', 'RECORD_AUDIO']) {
    final line = '<uses-permission android:name="android.permission.$name"/>';
    if (!result.contains('android.permission.$name"')) {
      result = result.replaceFirst('<application', '$line\n    <application');
    }
  }
  const speech = 'android.speech.RecognitionService';
  if (!result.contains(speech)) {
    const intent =
        '        <intent>\n'
        '            <action android:name="$speech"/>\n'
        '        </intent>\n';
    result = result.contains('<queries>')
        ? result.replaceFirst('<queries>\n', '<queries>\n$intent')
        : result.replaceFirst(
            '</manifest>',
            '    <queries>\n$intent    </queries>\n</manifest>',
          );
  }
  result = result.replaceFirst(
    'android:label="$projectName"',
    'android:label="Padel Rental"',
  );
  return crlf ? result.replaceAll('\n', '\r\n') : result;
}

void step(String title) => stdout.writeln('\n=== $title ===');

String ask(String question) {
  stdout.write('$question: ');
  return stdin.readLineSync()?.trim() ?? '';
}

Never fail(String message) {
  stderr.writeln('\n$message');
  exit(1);
}

Future<bool> works(String command, List<String> args) async {
  try {
    final result = await Process.run(command, args, runInShell: true);
    return result.exitCode == 0;
  } on ProcessException {
    return false;
  }
}

/// Runs a command in this terminal and stops the script if it fails.
Future<void> run(String command, List<String> args) async {
  stdout.writeln('> $command ${args.join(' ')}');
  final process = await Process.start(
    command,
    args,
    runInShell: true, // Needed for .bat and .cmd files on Windows.
    mode: ProcessStartMode.inheritStdio,
  );
  final code = await process.exitCode;
  if (code != 0) {
    fail('"$command ${args.first}" failed. Fix the error above and rerun.');
  }
}
