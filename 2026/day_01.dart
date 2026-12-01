import 'dart:io';

Object? solveStar1(List<String> lines) {
  Map<String, int> counts = {};
  for (String line in lines) {
    counts[line] = (counts[line] ?? 0) + 1;
  }
  var sortedCounts = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sortedCounts.take(3)
      .map((e) => int.parse(e.key))
      .reduce((value, element) => value * element);
}

Object? solveStar2(List<String> lines) {
  Map<String, int> counts = {};
  for (String line in lines) {
    counts[line] = (counts[line] ?? 0) + 1;
  }
  var sortedCounts = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return sortedCounts.reversed
      .take(3)
      .map((e) => int.parse(e.key))
      .reduce((value, element) => value * element);
}

List<String> readFile(String fileDir, String inFile) {
  // Resolve relative to this script, so it works from any working directory.
  final file = File.fromUri(Platform.script.resolve('$fileDir/$inFile'));
  return file.readAsLinesSync().map((line) => line.trim()).toList();
}

void usage() {
  stderr.writeln('dart run day_<X>.dart [-1|-2] [-t] [-i <inputfile>]');
  exit(2);
}

void main(List<String> args) {
  var inFile = Platform.script.pathSegments.last.replaceAll('.dart', '.in');
  var fileDir = 'input_files';
  var star = 1;

  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '-1':
        star = 1;
      case '-2':
        star = 2;
      case '-t':
        fileDir = 'test_files';
      case '-i':
        if (++i >= args.length) usage();
        inFile = args[i];
      default:
        usage();
    }
  }

  final lines = readFile(fileDir, inFile);
  final stopwatch = Stopwatch()..start();
  final result = star == 1 ? solveStar1(lines) : solveStar2(lines);
  stopwatch.stop();

  print(result);
  stderr.writeln('(${stopwatch.elapsedMilliseconds} ms)');
}
