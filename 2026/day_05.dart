import 'dart:io';

int Function(int) replace(List<String> replaceOrder) {
  return (i) =>
      int.parse(i.toString().replaceAll(replaceOrder.first, replaceOrder.last));
}

int removeLast(i) {
  String s = i.toString();
  if (s.length == 1) {
    return 0;
  }
  return int.parse((s.split('')..removeLast()).join());
}

class Button {
  late int Function(int) action;

  Button(String description) {
    action = switch (description) {
      "bksp" => (i) => removeLast(i),
      "oct" => (i) => int.parse(i.toRadixString(8)),
      String s when s.startsWith("*") => (i) => i * int.parse(s.substring(1)),
      String s when s.startsWith("/") => (i) => i ~/ int.parse(s.substring(1)),
      String s when s.contains('->') => replace(s.split('->')),
      String s => (i) => int.parse(i.toString() + s),
    };
  }
}

Object? solveStar1(List<String> lines) {
  List<Button> buttons = lines.first
      .split(" ")
      .map((s) => Button(s.substring(1, s.length - 1)))
      .toList();

  Set<int> values = {0};
  for (int i = 0; i < 3; ++i) {
    Set<int> nextValues = Set<int>();
    for (Button button in buttons) {
      for (int value in values) {
        nextValues.add(button.action(value));
      }
    }
    values = nextValues;
  }

  return values.reduce((a, b) => a + b);
}

Object? solveStar2(List<String> lines) {
  List<Button> buttons = lines.first
      .split(" ")
      .map((s) => Button(s.substring(1, s.length - 1)))
      .toList();

  Set<int> values = {0};
  List<int> newValues = [0];
  while (newValues.isNotEmpty) {
    int value = newValues.removeLast();
    for (Button button in buttons) {
      int result = button.action(value);
      if (values.contains(result) || result.toString().length > 4) {
        continue;
      }
      newValues.add(result);
      values.add(result);
    }
  }

  return values.reduce((a, b) => a + b);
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
