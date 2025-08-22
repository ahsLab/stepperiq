import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../viewmodels/challenge_viewmodel.dart';
import '../../models/game_level_model.dart';
import '../challenge/challenge_screen.dart';
import '../game/sudoku_game_screen.dart';
import '../game/iq_challenge_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load levels when home screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameViewModel>().loadLevels();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          LevelMapScreen(),
          ChallengeScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.map),
            label: 'game.level'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.emoji_events),
            label: 'challenge.title'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person),
            label: 'profile.title'.tr(),
          ),
        ],
      ),
    );
  }
}

class LevelMapScreen extends StatelessWidget {
  const LevelMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('app.title'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthViewModel>().signOut();
            },
          ),
        ],
      ),
      body: Consumer<GameViewModel>(
        builder: (context, gameViewModel, child) {
          if (gameViewModel.state == GameState.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (gameViewModel.state == GameState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${gameViewModel.errorMessage}'),
                  ElevatedButton(
                    onPressed: () => gameViewModel.loadLevels(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1,
            ),
            itemCount: gameViewModel.levels.length,
            itemBuilder: (context, index) {
              final level = gameViewModel.levels[index];
              return LevelCard(level: level);
            },
          );
        },
      ),
    );
  }
}

class LevelCard extends StatelessWidget {
  final GameLevel level;

  const LevelCard({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: level.isUnlocked ? () => _startLevel(context) : null,
      child: Container(
        decoration: BoxDecoration(
          color: _getLevelColor(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getLevelIcon(),
              size: 32,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(height: 8),
            Text(
              '${level.levelNumber}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            if (level.isCompleted) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  level.maxStars,
                  (index) => Icon(
                    index < level.starsEarned ? Icons.star : Icons.star_border,
                    size: 16,
                    color: Colors.amber,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getLevelColor(BuildContext context) {
    if (!level.isUnlocked) {
      return Theme.of(context).colorScheme.surfaceVariant;
    }
    if (level.isCompleted) {
      return Theme.of(context).colorScheme.primaryContainer;
    }
    return Theme.of(context).colorScheme.surface;
  }

  IconData _getLevelIcon() {
    if (!level.isUnlocked) {
      return Icons.lock;
    }
    switch (level.type) {
      case GameType.sudoku:
        return Icons.grid_on;
      case GameType.iqChallenge:
        return Icons.psychology;
    }
  }

  void _startLevel(BuildContext context) {
    context.read<GameViewModel>().startLevel(level.id);
    
    // Navigate to appropriate game screen based on level type
    Widget gameScreen;
    switch (level.type) {
      case GameType.sudoku:
        gameScreen = SudokuGameScreen(level: level);
        break;
      case GameType.iqChallenge:
        gameScreen = IQChallengeScreen(level: level);
        break;
    }
    
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => gameScreen),
    );
  }
}

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('challenge.title'.tr()),
      ),
      body: const Center(
        child: Text('Challenges coming soon...'),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('profile.title'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthViewModel>().signOut();
            },
          ),
        ],
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Header
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundImage: user.avatarUrl != null
                              ? NetworkImage(user.avatarUrl!)
                              : null,
                          child: user.avatarUrl == null
                              ? Text(
                                  user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                                  style: const TextStyle(fontSize: 32),
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          user.email,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Stats
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Statistics',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem(
                                context,
                                'Completed Levels',
                                '${user.completedLevels}',
                                Icons.check_circle,
                              ),
                              _buildStatItem(
                                context,
                                'Total Score',
                                '${user.totalScore}',
                                Icons.star,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Settings
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.settings),
                          title: Text('profile.settings'.tr()),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            // Navigate to settings
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.language),
                          title: Text('profile.language'.tr()),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            // Show language picker
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.info),
                          title: Text('profile.about'.tr()),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            // Show about dialog
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
