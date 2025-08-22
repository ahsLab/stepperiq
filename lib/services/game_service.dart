import '../models/game_level_model.dart';
import '../models/sudoku_puzzle_model.dart';

abstract class GameService {
  Future<List<GameLevel>> getLevels();
  Future<GameLevel?> getLevel(String levelId);
  Future<void> updateLevelProgress(String levelId, int stars, int score);
  Future<SudokuPuzzle?> getSudokuPuzzle(String levelId);
  Future<void> saveGameProgress(String levelId, Map<String, dynamic> progress);
  Future<Map<String, dynamic>> getGameProgress(String levelId);
  Future<void> unlockLevel(String levelId);
  Future<List<GameLevel>> getCompletedLevels();
  Future<int> getTotalScore();
  Future<int> getCompletedLevelsCount();
}
