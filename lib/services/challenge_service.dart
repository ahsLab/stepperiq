import '../models/challenge_request_model.dart';
import '../models/user_model.dart';

abstract class ChallengeService {
  Future<ChallengeRequest> sendChallenge(
    String receiverId,
    String gameId,
    String gameType,
  );
  Future<void> acceptChallenge(String challengeId);
  Future<void> declineChallenge(String challengeId);
  Future<void> completeChallenge(String challengeId, int score);
  Future<List<ChallengeRequest>> getReceivedChallenges();
  Future<List<ChallengeRequest>> getSentChallenges();
  Future<List<ChallengeRequest>> getActiveChallenges();
  Future<List<UserModel>> searchUsers(String query);
  Future<UserModel?> getUserById(String userId);
  Future<void> deleteChallenge(String challengeId);
}
