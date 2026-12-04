import 'dart:io';

class Tree {
  final int x;
  final int y;

  Tree(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tree &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y;
}

List<Tree> getTrees(List<String> lines) {
  List<Tree> trees = [];
  for (var i = 0; i < lines.length; i++) {
    for (var j = 0; j < lines[i].length; j++) {
      if (lines[i][j] == '#') {
        trees.add(Tree(j, i));
      }
    }
  }
  return trees;
}

Object? solveStar1(List<String> lines) {
  List<Tree> trees = getTrees(lines);
  Map<int, List<Tree>> treesInRow = {};
  for (Tree tree in trees) {
    treesInRow.putIfAbsent(tree.y, () => []).add(tree);
  }
  int squareCount = 0;
  for (Tree tree in trees) {
    List<Tree> rowTrees = treesInRow[tree.y]!;

    for (Tree rowTree in rowTrees) {
      if (rowTree.x <= tree.x) continue;
      int targetY = tree.y + (rowTree.x - tree.x);
      if (trees.contains(Tree(tree.x, targetY)) &&
          trees.contains(Tree(rowTree.x, targetY))) {
        squareCount++;
      }
    }
  }

  return squareCount;
}

Object? solveStar2(List<String> lines) {
  List<Tree> trees = getTrees(lines);
  int squareCount = 0;
  int treePos = 0;
  while (treePos < trees.length) {
    Tree tree = trees[treePos];

    for (Tree otherTree in trees.skip(treePos + 1)) {
      int dx = otherTree.x - tree.x;
      int dy = otherTree.y - tree.y;
      if (trees.contains(Tree(tree.x + dy, tree.y - dx)) &&
          trees.contains(Tree(otherTree.x + dy, otherTree.y - dx))) {
        squareCount++;
      }
    }
    treePos++;
  }
  // Each square is counted twice, so divide by 2
  return squareCount~/2;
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
