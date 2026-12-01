import 'dart:io';

/// Sets up a year folder with Dart day files and empty input/test files.
///
/// Usage (from the repo root):
///   dart run generator.dart <year> [days]
///
/// `days` defaults to 12 (Advent of Code has 12 puzzles since 2025).
/// Existing files are never overwritten.
void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('dart run generator.dart <year> [days]');
    exit(2);
  }
  final year = args[0];
  final days = args.length > 1 ? int.parse(args[1]) : 12;

  final root = File.fromUri(Platform.script).parent.path;
  final base = File('$root/base.dart').readAsStringSync();

  for (final dir in ['', '/input_files', '/test_files']) {
    Directory('$root/$year$dir').createSync(recursive: true);
  }

  for (var i = 1; i <= days; i++) {
    final name = 'day_${i.toString().padLeft(2, '0')}';
    _createIfMissing('$root/$year/$name.dart', base);
    _createIfMissing('$root/$year/test_files/$name.in', '\n');
    _createIfMissing('$root/$year/input_files/$name.in', '\n');
  }
  print('Generated $days days in $year/');
}

void _createIfMissing(String path, String content) {
  final file = File(path);
  if (!file.existsSync()) file.writeAsStringSync(content);
}
