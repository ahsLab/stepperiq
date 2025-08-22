import 'package:flutter/foundation.dart';
import '../models/game_level_model.dart';
import '../models/sudoku_puzzle_model.dart';
import '../services/game_service.dart';

enum GameState { initial, loading, playing, paused, completed, error }

class GameViewModel extends ChangeNotifier {
  final GameService _gameService;
  
  GameState _state = GameState.initial;
  List<GameLevel> _levels = [];
  GameLevel? _currentLevel;
  SudokuPuzzle? _currentPuzzle;
  int _score = 0;
  int _moves = 0;
  int _mistakes = 0;
  Duration _elapsedTime = Duration.zero;
  String? _errorMessage;

  GameViewModel(this._gameService);

  GameState get state => _state;
  List<GameLevel> get levels => _levels;
  GameLevel? get currentLevel => _currentLevel;
  SudokuPuzzle? get currentPuzzle => _currentPuzzle;
  int get score => _score;
  int get moves => _moves;
  int get mistakes => _mistakes;
  Duration get elapsedTime => _elapsedTime;
  String? get errorMessage => _errorMessage;

  Future<void> loadLevels() async {
    _setLoading();
    try {
      _levels = await _gameService.getLevels();
      _state = GameState.initial;
      _errorMessage = null;
    } catch (e) {
      _state = GameState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> startLevel(String levelId) async {
    _setLoading();
    try {
      final level = await _gameService.getLevel(levelId);
      if (level == null) {
        throw Exception('Level not found');
      }

      _currentLevel = level;
      _resetGameState();

      if (level.type == GameType.sudoku) {
        _currentPuzzle = await _gameService.getSudokuPuzzle(levelId);
        if (_currentPuzzle == null) {
          throw Exception('Puzzle not found');
        }
      }

      _state = GameState.playing;
      _errorMessage = null;
    } catch (e) {
      _state = GameState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  void pauseGame() {
    if (_state == GameState.playing) {
      _state = GameState.paused;
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_state == GameState.paused) {
      _state = GameState.playing;
      notifyListeners();
    }
  }

  void makeMove(int row, int col, int value) {
    if (_state != GameState.playing || _currentPuzzle == null) return;

    _moves++;
    
    if (_currentPuzzle!.isValidMove(row, col, value)) {
      // Update the puzzle board
      _currentPuzzle = _currentPuzzle!.copyWith(
        initialBoard: _updateBoard(_currentPuzzle!.initialBoard, row, col, value),
      );
      
      if (_currentPuzzle!.isComplete()) {
        _completeLevel();
      }
    } else {
      _mistakes++;
      _score = (_score - 10).clamp(0, double.infinity).toInt();
    }

    notifyListeners();
  }

  void updateTime(Duration time) {
    _elapsedTime = time;
    notifyListeners();
  }

  void addScore(int points) {
    _score += points;
    notifyListeners();
  }

  Future<void> _completeLevel() async {
    if (_currentLevel == null) return;

    _state = GameState.completed;
    
    // Calculate stars based on performance
    final stars = _calculateStars();
    final finalScore = _calculateFinalScore();

    try {
      await _gameService.updateLevelProgress(
        _currentLevel!.id,
        stars,
        finalScore,
      );

      // Update local level data
      final updatedLevel = _currentLevel!.copyWith(
        starsEarned: stars,
        isUnlocked: true,
      );
      
      final levelIndex = _levels.indexWhere((l) => l.id == _currentLevel!.id);
      if (levelIndex != -1) {
        _levels[levelIndex] = updatedLevel;
      }

      // Unlock next level if exists
      final nextLevelIndex = levelIndex + 1;
      if (nextLevelIndex < _levels.length) {
        await _gameService.unlockLevel(_levels[nextLevelIndex].id);
        _levels[nextLevelIndex] = _levels[nextLevelIndex].copyWith(
          isUnlocked: true,
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  int _calculateStars() {
    if (_currentLevel == null) return 0;
    
    final timeScore = _currentLevel!.timeLimit.inSeconds - _elapsedTime.inSeconds;
    final mistakePenalty = _mistakes * 10;
    final finalScore = _score + timeScore - mistakePenalty;
    
    if (finalScore >= _currentLevel!.targetScore * 1.5) return 3;
    if (finalScore >= _currentLevel!.targetScore * 1.2) return 2;
    if (finalScore >= _currentLevel!.targetScore) return 1;
    return 0;
  }

  int _calculateFinalScore() {
    final timeScore = _currentLevel!.timeLimit.inSeconds - _elapsedTime.inSeconds;
    final mistakePenalty = _mistakes * 10;
    return (_score + timeScore - mistakePenalty).clamp(0, double.infinity).toInt();
  }

  List<List<int?>> _updateBoard(List<List<int?>> board, int row, int col, int value) {
    final newBoard = List<List<int?>>.from(board);
    newBoard[row] = List<int?>.from(newBoard[row]);
    newBoard[row][col] = value;
    return newBoard;
  }

  void _resetGameState() {
    _score = 0;
    _moves = 0;
    _mistakes = 0;
    _elapsedTime = Duration.zero;
    _currentPuzzle = null;
  }

  void _setLoading() {
    _state = GameState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
