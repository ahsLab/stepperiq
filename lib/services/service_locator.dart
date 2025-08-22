import 'package:get_it/get_it.dart';
import 'auth_service.dart';
import 'firebase_auth_service.dart';
import 'game_service.dart';
import 'firebase_game_service.dart';
import 'challenge_service.dart';
import 'firebase_challenge_service.dart';
import 'ai_analysis_service.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/game_viewmodel.dart';
import '../viewmodels/challenge_viewmodel.dart';

final GetIt locator = GetIt.instance;

void setupServiceLocator() {
  // Services
  locator.registerLazySingleton<AuthService>(() => FirebaseAuthService());
  locator.registerLazySingleton<GameService>(() => FirebaseGameService());
  locator.registerLazySingleton<ChallengeService>(() => FirebaseChallengeService());
  
  // ViewModels
  locator.registerFactory<AuthViewModel>(() => AuthViewModel(locator<AuthService>()));
  locator.registerFactory<GameViewModel>(() => GameViewModel(locator<GameService>()));
  locator.registerFactory<ChallengeViewModel>(() => ChallengeViewModel(locator<ChallengeService>()));
}
