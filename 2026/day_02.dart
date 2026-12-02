import 'dart:io';

const String order = "roygbvroygbv";

int _distance(String waypoint, int currentDistance) {
  return order.substring(currentDistance % 6 + 1).indexOf(waypoint) + 1;
}

Object? solveStar1(List<String> lines) {
  List<int> solution = [];
  for (final line in lines) {
    int currentDistance = 0;
    for (final waypoint in line.split('')) {
      currentDistance += _distance(waypoint, currentDistance);
    }
    solution.add(currentDistance);
  }
  return solution;
}

Object? solveStar2(List<String> lines) {
  const String order = "roygbvroygbv";
  List<int> solution = [];
  for (final line in lines) {
    Map<String, int> waypointCounts = {};
    for (final waypoint in line.split('')) {
      waypointCounts[waypoint] = (waypointCounts[waypoint] ?? 0) + 1;
    }

    int currentDistance = 0;
    while (waypointCounts.isNotEmpty) {
      List<String> sortedWaypoints = waypointCounts.keys.toList();
      sortedWaypoints.sort(
        (a, b) => _distance(
          a,
          currentDistance,
        ).compareTo(_distance(b, currentDistance)),
      );
      String nextWaypoint = sortedWaypoints.last;
      currentDistance += _distance(nextWaypoint, currentDistance);
      currentDistance += (waypointCounts[nextWaypoint]! - 1) * 6;

      waypointCounts.remove(nextWaypoint);
    }
    solution.add(currentDistance);
  }
  return solution;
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
