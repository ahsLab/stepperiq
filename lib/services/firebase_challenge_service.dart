import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/challenge_request_model.dart';
import '../models/user_model.dart';
import '../models/game_level_model.dart';
import 'challenge_service.dart';

class FirebaseChallengeService implements ChallengeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _currentUserId => _auth.currentUser?.uid ?? '';

  @override
  Future<ChallengeRequest> sendChallenge(
    String receiverId,
    String gameId,
    String gameType,
  ) async {
    try {
      final challenge = ChallengeRequest(
        id: '', // Will be set by Firestore
        senderId: _currentUserId,
        receiverId: receiverId,
        gameId: gameId,
        gameType: GameType.values.firstWhere(
          (e) => e.toString().split('.').last == gameType,
        ),
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(days: 7)),
      );

      final docRef = await _firestore.collection('challenges').add(challenge.toJson());
      
      return challenge.copyWith(id: docRef.id);
    } catch (e) {
      throw Exception('Failed to send challenge: $e');
    }
  }

  @override
  Future<void> acceptChallenge(String challengeId) async {
    try {
      await _firestore.collection('challenges').doc(challengeId).update({
        'status': ChallengeStatus.accepted.toString().split('.').last,
        'acceptedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to accept challenge: $e');
    }
  }

  @override
  Future<void> declineChallenge(String challengeId) async {
    try {
      await _firestore.collection('challenges').doc(challengeId).update({
        'status': ChallengeStatus.declined.toString().split('.').last,
      });
    } catch (e) {
      throw Exception('Failed to decline challenge: $e');
    }
  }

  @override
  Future<void> completeChallenge(String challengeId, int score) async {
    try {
      final challengeDoc = await _firestore.collection('challenges').doc(challengeId).get();
      final challenge = ChallengeRequest.fromJson({
        'id': challengeDoc.id,
        ...challengeDoc.data()!,
      });

      final isSender = challenge.senderId == _currentUserId;
      final updateData = {
        'status': ChallengeStatus.completed.toString().split('.').last,
        'completedAt': DateTime.now().toIso8601String(),
      };

      if (isSender) {
        updateData['senderScore'] = score.toString();
      } else {
        updateData['receiverScore'] = score.toString();
      }

      // Determine winner
      if (challenge.senderScore != null && challenge.receiverScore != null) {
        final senderScore = isSender ? score : challenge.senderScore!;
        final receiverScore = isSender ? challenge.receiverScore! : score;
        
        if (senderScore > receiverScore) {
          updateData['winnerId'] = challenge.senderId;
        } else if (receiverScore > senderScore) {
          updateData['winnerId'] = challenge.receiverId;
        }
        // If equal, no winner (tie)
      }

      await _firestore.collection('challenges').doc(challengeId).update(updateData);
    } catch (e) {
      throw Exception('Failed to complete challenge: $e');
    }
  }

  @override
  Future<List<ChallengeRequest>> getReceivedChallenges() async {
    try {
      final querySnapshot = await _firestore
          .collection('challenges')
          .where('receiverId', isEqualTo: _currentUserId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ChallengeRequest.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } catch (e) {
      throw Exception('Failed to get received challenges: $e');
    }
  }

  @override
  Future<List<ChallengeRequest>> getSentChallenges() async {
    try {
      final querySnapshot = await _firestore
          .collection('challenges')
          .where('senderId', isEqualTo: _currentUserId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ChallengeRequest.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } catch (e) {
      throw Exception('Failed to get sent challenges: $e');
    }
  }

  @override
  Future<List<ChallengeRequest>> getActiveChallenges() async {
    try {
      final querySnapshot = await _firestore
          .collection('challenges')
          .where('status', isEqualTo: ChallengeStatus.accepted.toString().split('.').last)
          .where('senderId', isEqualTo: _currentUserId)
          .orderBy('acceptedAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ChallengeRequest.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .where((challenge) => !challenge.isExpired)
          .toList();
    } catch (e) {
      throw Exception('Failed to get active challenges: $e');
    }
  }

  @override
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      // Search by name (case-insensitive)
      final querySnapshot = await _firestore
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: query + '\uf8ff')
          .limit(10)
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .where((user) => user.id != _currentUserId) // Exclude current user
          .toList();
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  @override
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromJson({
          'id': doc.id,
          ...doc.data()!,
        });
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  @override
  Future<void> deleteChallenge(String challengeId) async {
    try {
      await _firestore.collection('challenges').doc(challengeId).delete();
    } catch (e) {
      throw Exception('Failed to delete challenge: $e');
    }
  }
}
