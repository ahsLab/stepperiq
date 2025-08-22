import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/game_level_model.dart';
import '../models/sudoku_puzzle_model.dart';
import 'game_service.dart';

class FirebaseGameService implements GameService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<GameLevel>> getLevels() async {
    try {
      final querySnapshot = await _firestore
          .collection('levels')
          .orderBy('levelNumber')
          .get();

      return querySnapshot.docs
          .map((doc) => GameLevel.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } catch (e) {
      throw Exception('Failed to load levels: $e');
    }
  }

  @override
  Future<GameLevel?> getLevel(String levelId) async {
    try {
      final doc = await _firestore.collection('levels').doc(levelId).get();
      if (doc.exists) {
        return GameLevel.fromJson({
          'id': doc.id,
          ...doc.data()!,
        });
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load level: $e');
    }
  }

  @override
  Future<void> updateLevelProgress(String levelId, int stars, int score) async {
    try {
      await _firestore.collection('levels').doc(levelId).update({
        'starsEarned': stars,
        'isUnlocked': true,
        'lastCompletedAt': DateTime.now().toIso8601String(),
      });

      // Update user progress
      final user = _firestore.collection('users').doc('current_user_id');
      await user.update({
        'totalScore': FieldValue.increment(score),
        'completedLevels': FieldValue.increment(1),
        'progress.$levelId': {
          'stars': stars,
          'score': score,
          'completedAt': DateTime.now().toIso8601String(),
        },
      });
    } catch (e) {
      throw Exception('Failed to update level progress: $e');
    }
  }

  @override
  Future<SudokuPuzzle?> getSudokuPuzzle(String levelId) async {
    try {
      final doc = await _firestore
          .collection('puzzles')
          .doc(levelId)
          .get();

      if (doc.exists) {
        return SudokuPuzzle.fromJson({
          'id': doc.id,
          ...doc.data()!,
        });
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load puzzle: $e');
    }
  }

  @override
  Future<void> saveGameProgress(String levelId, Map<String, dynamic> progress) async {
    try {
      await _firestore
          .collection('users')
          .doc('current_user_id')
          .collection('gameProgress')
          .doc(levelId)
          .set({
        'levelId': levelId,
        'progress': progress,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to save game progress: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> getGameProgress(String levelId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc('current_user_id')
          .collection('gameProgress')
          .doc(levelId)
          .get();

      if (doc.exists) {
        return doc.data()!['progress'] as Map<String, dynamic>;
      }
      return {};
    } catch (e) {
      throw Exception('Failed to load game progress: $e');
    }
  }

  @override
  Future<void> unlockLevel(String levelId) async {
    try {
      await _firestore.collection('levels').doc(levelId).update({
        'isUnlocked': true,
      });
    } catch (e) {
      throw Exception('Failed to unlock level: $e');
    }
  }

  @override
  Future<List<GameLevel>> getCompletedLevels() async {
    try {
      final querySnapshot = await _firestore
          .collection('levels')
          .where('starsEarned', isGreaterThan: 0)
          .get();

      return querySnapshot.docs
          .map((doc) => GameLevel.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } catch (e) {
      throw Exception('Failed to load completed levels: $e');
    }
  }

  @override
  Future<int> getTotalScore() async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc('current_user_id')
          .get();

      if (doc.exists) {
        return doc.data()!['totalScore'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      throw Exception('Failed to get total score: $e');
    }
  }

  @override
  Future<int> getCompletedLevelsCount() async {
    try {
      final querySnapshot = await _firestore
          .collection('levels')
          .where('starsEarned', isGreaterThan: 0)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('Failed to get completed levels count: $e');
    }
  }
}
