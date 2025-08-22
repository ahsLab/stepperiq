import 'game_level_model.dart';

class SudokuCell {
  final int row;
  final int col;
  final int? value;
  final bool isFixed;
  final bool isValid;

  SudokuCell({
    required this.row,
    required this.col,
    this.value,
    this.isFixed = false,
    this.isValid = true,
  });

  SudokuCell copyWith({
    int? row,
    int? col,
    int? value,
    bool? isFixed,
    bool? isValid,
  }) {
    return SudokuCell(
      row: row ?? this.row,
      col: col ?? this.col,
      value: value ?? this.value,
      isFixed: isFixed ?? this.isFixed,
      isValid: isValid ?? this.isValid,
    );
  }
}

class SudokuPuzzle {
  final String id;
  final List<List<int?>> initialBoard;
  final List<List<int?>> solution;
  final Difficulty difficulty;
  final int emptyCells;
  final List<SudokuCell> cells;

  SudokuPuzzle({
    required this.id,
    required this.initialBoard,
    required this.solution,
    required this.difficulty,
    required this.emptyCells,
    required this.cells,
  });

  factory SudokuPuzzle.fromJson(Map<String, dynamic> json) {
    return SudokuPuzzle(
      id: json['id'] as String,
      initialBoard: _parseBoard(json['initialBoard'] as List),
      solution: _parseBoard(json['solution'] as List),
      difficulty: Difficulty.values.firstWhere(
        (e) => e.toString() == 'Difficulty.${json['difficulty']}',
      ),
      emptyCells: json['emptyCells'] as int,
      cells: (json['cells'] as List)
          .map((cell) => SudokuCell(
                row: cell['row'] as int,
                col: cell['col'] as int,
                value: cell['value'] as int?,
                isFixed: cell['isFixed'] as bool,
                isValid: cell['isValid'] as bool,
              ))
          .toList(),
    );
  }

  static List<List<int?>> _parseBoard(List board) {
    return board.map((row) {
      return (row as List).map((cell) {
        return cell == null ? null : cell as int;
      }).toList();
    }).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'initialBoard': initialBoard,
      'solution': solution,
      'difficulty': difficulty.toString().split('.').last,
      'emptyCells': emptyCells,
      'cells': cells.map((cell) => {
        'row': cell.row,
        'col': cell.col,
        'value': cell.value,
        'isFixed': cell.isFixed,
        'isValid': cell.isValid,
      }).toList(),
    };
  }

  bool isValidMove(int row, int col, int value) {
    // Check row
    for (int c = 0; c < 9; c++) {
      if (c != col && initialBoard[row][c] == value) {
        return false;
      }
    }

    // Check column
    for (int r = 0; r < 9; r++) {
      if (r != row && initialBoard[r][col] == value) {
        return false;
      }
    }

    // Check 3x3 box
    int boxRow = (row ~/ 3) * 3;
    int boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if ((r != row || c != col) && initialBoard[r][c] == value) {
          return false;
        }
      }
    }

    return true;
  }

  bool isComplete() {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (initialBoard[row][col] == null) {
          return false;
        }
      }
    }
    return true;
  }

  bool isCorrect() {
    if (!isComplete()) return false;
    
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (initialBoard[row][col] != solution[row][col]) {
          return false;
        }
      }
    }
    return true;
  }

  SudokuPuzzle copyWith({
    String? id,
    List<List<int?>>? initialBoard,
    List<List<int?>>? solution,
    Difficulty? difficulty,
    int? emptyCells,
    List<SudokuCell>? cells,
  }) {
    return SudokuPuzzle(
      id: id ?? this.id,
      initialBoard: initialBoard ?? this.initialBoard,
      solution: solution ?? this.solution,
      difficulty: difficulty ?? this.difficulty,
      emptyCells: emptyCells ?? this.emptyCells,
      cells: cells ?? this.cells,
    );
  }
}
