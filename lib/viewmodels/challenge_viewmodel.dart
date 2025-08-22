import 'package:flutter/foundation.dart';
import '../models/challenge_request_model.dart';
import '../models/user_model.dart';
import '../services/challenge_service.dart';

enum ChallengeState { initial, loading, loaded, error }

class ChallengeViewModel extends ChangeNotifier {
  final ChallengeService _challengeService;
  
  ChallengeState _state = ChallengeState.initial;
  List<ChallengeRequest> _receivedChallenges = [];
  List<ChallengeRequest> _sentChallenges = [];
  List<ChallengeRequest> _activeChallenges = [];
  List<UserModel> _searchResults = [];
  String? _errorMessage;
  bool _isSearching = false;

  ChallengeViewModel(this._challengeService);

  ChallengeState get state => _state;
  List<ChallengeRequest> get receivedChallenges => _receivedChallenges;
  List<ChallengeRequest> get sentChallenges => _sentChallenges;
  List<ChallengeRequest> get activeChallenges => _activeChallenges;
  List<UserModel> get searchResults => _searchResults;
  String? get errorMessage => _errorMessage;
  bool get isSearching => _isSearching;

  Future<void> loadChallenges() async {
    _setLoading();
    try {
      final futures = await Future.wait([
        _challengeService.getReceivedChallenges(),
        _challengeService.getSentChallenges(),
        _challengeService.getActiveChallenges(),
      ]);
      
      _receivedChallenges = futures[0];
      _sentChallenges = futures[1];
      _activeChallenges = futures[2];
      
      _state = ChallengeState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = ChallengeState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> searchUsers(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _challengeService.searchUsers(query);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isSearching = false;
    notifyListeners();
  }

  Future<void> sendChallenge(String receiverId, String gameId, String gameType) async {
    _setLoading();
    try {
      final challenge = await _challengeService.sendChallenge(
        receiverId,
        gameId,
        gameType,
      );
      
      _sentChallenges.add(challenge);
      _state = ChallengeState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = ChallengeState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> acceptChallenge(String challengeId) async {
    _setLoading();
    try {
      await _challengeService.acceptChallenge(challengeId);
      
      // Update local challenge
      final index = _receivedChallenges.indexWhere((c) => c.id == challengeId);
      if (index != -1) {
        _receivedChallenges[index] = _receivedChallenges[index].copyWith(
          status: ChallengeStatus.accepted,
          acceptedAt: DateTime.now(),
        );
      }
      
      _state = ChallengeState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = ChallengeState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> declineChallenge(String challengeId) async {
    _setLoading();
    try {
      await _challengeService.declineChallenge(challengeId);
      
      // Remove from received challenges
      _receivedChallenges.removeWhere((c) => c.id == challengeId);
      
      _state = ChallengeState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = ChallengeState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> completeChallenge(String challengeId, int score) async {
    _setLoading();
    try {
      await _challengeService.completeChallenge(challengeId, score);
      
      // Update local challenge
      final index = _activeChallenges.indexWhere((c) => c.id == challengeId);
      if (index != -1) {
        _activeChallenges[index] = _activeChallenges[index].copyWith(
          status: ChallengeStatus.completed,
          completedAt: DateTime.now(),
        );
      }
      
      _state = ChallengeState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = ChallengeState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> deleteChallenge(String challengeId) async {
    _setLoading();
    try {
      await _challengeService.deleteChallenge(challengeId);
      
      // Remove from all lists
      _receivedChallenges.removeWhere((c) => c.id == challengeId);
      _sentChallenges.removeWhere((c) => c.id == challengeId);
      _activeChallenges.removeWhere((c) => c.id == challengeId);
      
      _state = ChallengeState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = ChallengeState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading() {
    _state = ChallengeState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  // Helper methods
  List<ChallengeRequest> getPendingChallenges() {
    return _receivedChallenges.where((c) => c.status == ChallengeStatus.pending).toList();
  }

  List<ChallengeRequest> getCompletedChallenges() {
    return [..._sentChallenges, ..._receivedChallenges]
        .where((c) => c.status == ChallengeStatus.completed)
        .toList();
  }

  bool hasActiveChallenges() {
    return _activeChallenges.isNotEmpty;
  }

  int getPendingChallengesCount() {
    return _receivedChallenges.where((c) => c.status == ChallengeStatus.pending).length;
  }
}
