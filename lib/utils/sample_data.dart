import '../models/game_level_model.dart';
import '../models/sudoku_puzzle_model.dart';

class SampleData {
  static List<GameLevel> getSampleLevels() {
    return [
      GameLevel(
        id: 'level_1',
        title: 'Easy Sudoku',
        type: GameType.sudoku,
        difficulty: Difficulty.easy,
        levelNumber: 1,
        isUnlocked: true,
        targetScore: 100,
        timeLimit: const Duration(minutes: 5),
      ),
      GameLevel(
        id: 'level_2',
        title: 'Medium Sudoku',
        type: GameType.sudoku,
        difficulty: Difficulty.medium,
        levelNumber: 2,
        isUnlocked: false,
        targetScore: 150,
        timeLimit: const Duration(minutes: 7),
      ),
      GameLevel(
        id: 'level_3',
        title: 'IQ Challenge 1',
        type: GameType.iqChallenge,
        difficulty: Difficulty.easy,
        levelNumber: 3,
        isUnlocked: false,
        targetScore: 200,
        timeLimit: const Duration(minutes: 3),
      ),
      GameLevel(
        id: 'level_4',
        title: 'Hard Sudoku',
        type: GameType.sudoku,
        difficulty: Difficulty.hard,
        levelNumber: 4,
        isUnlocked: false,
        targetScore: 250,
        timeLimit: const Duration(minutes: 10),
      ),
      GameLevel(
        id: 'level_5',
        title: 'IQ Challenge 2',
        type: GameType.iqChallenge,
        difficulty: Difficulty.medium,
        levelNumber: 5,
        isUnlocked: false,
        targetScore: 300,
        timeLimit: const Duration(minutes: 5),
      ),
    ];
  }

  static SudokuPuzzle getSampleSudokuPuzzle() {
    // Easy 9x9 Sudoku puzzle
    final initialBoard = [
      [5, 3, null, null, 7, null, null, null, null],
      [6, null, null, 1, 9, 5, null, null, null],
      [null, 9, 8, null, null, null, null, 6, null],
      [8, null, null, null, 6, null, null, null, 3],
      [4, null, null, 8, null, 3, null, null, 1],
      [7, null, null, null, 2, null, null, null, 6],
      [null, 6, null, null, null, null, 2, 8, null],
      [null, null, null, 4, 1, 9, null, null, 5],
      [null, null, null, null, 8, null, null, 7, 9],
    ];

    final solution = [
      [5, 3, 4, 6, 7, 8, 9, 1, 2],
      [6, 7, 2, 1, 9, 5, 3, 4, 8],
      [1, 9, 8, 3, 4, 2, 5, 6, 7],
      [8, 5, 9, 7, 6, 1, 4, 2, 3],
      [4, 2, 6, 8, 5, 3, 7, 9, 1],
      [7, 1, 3, 9, 2, 4, 8, 5, 6],
      [9, 6, 1, 5, 3, 7, 2, 8, 4],
      [2, 8, 7, 4, 1, 9, 6, 3, 5],
      [3, 4, 5, 2, 8, 6, 1, 7, 9],
    ];

    return SudokuPuzzle(
      id: 'puzzle_1',
      initialBoard: initialBoard,
      solution: solution,
      difficulty: Difficulty.easy,
      emptyCells: 53, // Count of null values in initialBoard
      cells: _generateCells(initialBoard),
    );
  }

  static List<SudokuCell> _generateCells(List<List<int?>> board) {
    final cells = <SudokuCell>[];
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        cells.add(SudokuCell(
          row: row,
          col: col,
          value: board[row][col],
          isFixed: board[row][col] != null,
        ));
      }
    }
    return cells;
  }
}
