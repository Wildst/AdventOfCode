import 'dart:io';
import 'dart:math';

const List<String> colors = ['r', 'o', 'y', 'g', 'b', 'v'];

class Barcode {
  String text;

  Barcode(this.text);

  bool matches(String pattern) {
    for (var i = 0; i < text.length; i++) {
      if (text[i] == '?') continue;
      if (pattern[i % pattern.length] != text[i]) return false;
    }
    return true;
  }

  String findShortestPattern() {
    List<String> parts = colors.where((color) => text.contains(color)).toList();
    if (parts.isEmpty) {
      return "r";
    }
    List<String> options = [''];
    int counter = 0;
    while (options.isNotEmpty) {
      ++counter;
      String option = options.removeAt(0);
      for (String part in parts) {
        if (matches(option + part)) {
          print(option + part + "\t" + counter.toString());
          return option + part;
        }
        options.add(option + part);
      }
    }
    return "";
  }
}

bool isMatch(String pattern, String text) {
  for (var i = 0; i < text.length; i++) {
    if (text[i] == '?') continue;
    if (pattern[i % pattern.length] != text[i]) return false;
  }
  return true;
}

Object? solveStar1(List<String> lines) {
  int sum = 0;
  for (String line in lines) {
    print(line);
    String instructions = Barcode(line).findShortestPattern();
    print("");
    sum += instructions.length;
  }
  return sum;
}

List<int> getFreedoms(String pattern) => List.generate(
  pattern.length,
  (i) => i,
).where((i) => pattern[i] == "?").toList();

String? findMatch(String barcode, int patternSize) {
  String pattern = barcode.substring(0, patternSize);
  List<int> freedoms = getFreedoms(pattern);
  for (int i = 0; i < barcode.length; ++i) {
    String item = barcode[i];
    if (item == '?') {
      continue;
    }
    List<String> newPatterns = [];
    if (isMatch(pattern, barcode.substring(0, i + 1))) {
      newPatterns.add(pattern);
      continue;
    }
    bool patternFound = false;
    for (int freedom in freedoms) {
      String testPattern = pattern.replaceRange(freedom, freedom + 1, item);
      if (isMatch(testPattern, barcode.substring(0, i + 1))) {
        pattern = testPattern;
        patternFound = true;
        freedoms.remove(freedom);
        break;
      }
    }
    if (!patternFound) {
      return null;
    }
  }
  return pattern;
}

Object? solveStar2(List<String> lines) {
  String barcode = lines.join('');

  int i = 1;
  while (i > 0) {
    String? result = findMatch(barcode, i);
    if (result != null) {
      return result.length;
    }
    ++i;
  }

  return barcode;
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
