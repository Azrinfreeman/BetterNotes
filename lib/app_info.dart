/// Must match `version:` in pubspec.yaml (a test checks this).
const appVersion = '1.1.5';
const appBuild = '12';
const appName = 'BetterNotes';
String get appVersionLabel => '$appVersion+$appBuild';
