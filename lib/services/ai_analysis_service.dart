abstract class AIAnalysisService {
  Future<Map<String, dynamic>> analyzeGamePerformance(
    Map<String, dynamic> gameData,
  );
  Future<List<String>> getRecommendations(
    Map<String, dynamic> performanceData,
  );
  Future<Map<String, double>> calculateMetrics(
    Map<String, dynamic> gameData,
  );
  Future<String> generateFeedback(
    Map<String, dynamic> performanceData,
  );
}
