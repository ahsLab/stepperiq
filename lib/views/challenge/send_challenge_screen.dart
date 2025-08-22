import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../viewmodels/challenge_viewmodel.dart';
import '../../models/user_model.dart';
import '../../models/game_level_model.dart';

class SendChallengeScreen extends StatefulWidget {
  const SendChallengeScreen({super.key});

  @override
  State<SendChallengeScreen> createState() => _SendChallengeScreenState();
}

class _SendChallengeScreenState extends State<SendChallengeScreen> {
  final _searchController = TextEditingController();
  UserModel? _selectedUser;
  GameLevel? _selectedLevel;
  List<GameLevel> _levels = [];

  @override
  void initState() {
    super.initState();
    _loadLevels();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadLevels() {
    // TODO: Load levels from GameViewModel
    _levels = [
      GameLevel(
        id: 'level_1',
        title: 'Easy Sudoku',
        type: GameType.sudoku,
        difficulty: Difficulty.easy,
        levelNumber: 1,
        isUnlocked: true,
      ),
      GameLevel(
        id: 'level_3',
        title: 'IQ Challenge 1',
        type: GameType.iqChallenge,
        difficulty: Difficulty.easy,
        levelNumber: 3,
        isUnlocked: true,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Send Challenge'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search User
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search User',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _selectedUser = null;
                    });
                  },
                ),
              ),
              onChanged: (query) {
                if (query.isNotEmpty) {
                  context.read<ChallengeViewModel>().searchUsers(query);
                }
              },
            ),
            
            const SizedBox(height: 16),
            
            // Search Results
            Consumer<ChallengeViewModel>(
              builder: (context, challengeViewModel, child) {
                if (challengeViewModel.isSearching) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (challengeViewModel.searchResults.isNotEmpty) {
                  return Container(
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView.builder(
                      itemCount: challengeViewModel.searchResults.length,
                      itemBuilder: (context, index) {
                        final user = challengeViewModel.searchResults[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: user.avatarUrl != null
                                ? NetworkImage(user.avatarUrl!)
                                : null,
                            child: user.avatarUrl == null
                                ? Text(user.name[0].toUpperCase())
                                : null,
                          ),
                          title: Text(user.name),
                          subtitle: Text(user.email),
                          onTap: () {
                            setState(() {
                              _selectedUser = user;
                            });
                          },
                        );
                      },
                    ),
                  );
                }
                
                return const SizedBox.shrink();
              },
            ),
            
            const SizedBox(height: 24),
            
            // Selected User
            if (_selectedUser != null) ...[
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: _selectedUser!.avatarUrl != null
                        ? NetworkImage(_selectedUser!.avatarUrl!)
                        : null,
                    child: _selectedUser!.avatarUrl == null
                        ? Text(_selectedUser!.name[0].toUpperCase())
                        : null,
                  ),
                  title: Text(_selectedUser!.name),
                  subtitle: Text('Selected User'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _selectedUser = null;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // Select Level
            DropdownButtonFormField<GameLevel>(
              value: _selectedLevel,
              decoration: const InputDecoration(
                labelText: 'Select Level',
                border: OutlineInputBorder(),
              ),
              items: _levels.map((level) {
                return DropdownMenuItem(
                  value: level,
                  child: Text('${level.title} - Level ${level.levelNumber}'),
                );
              }).toList(),
              onChanged: (level) {
                setState(() {
                  _selectedLevel = level;
                });
              },
            ),
            
            const SizedBox(height: 32),
            
            // Send Challenge Button
            Consumer<ChallengeViewModel>(
              builder: (context, challengeViewModel, child) {
                return ElevatedButton(
                  onPressed: (_selectedUser != null && _selectedLevel != null)
                      ? () => _sendChallenge(challengeViewModel)
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: challengeViewModel.state == ChallengeState.loading
                      ? const CircularProgressIndicator()
                      : const Text('Send Challenge'),
                );
              },
            ),
            
            // Error Message
            Consumer<ChallengeViewModel>(
              builder: (context, challengeViewModel, child) {
                if (challengeViewModel.errorMessage != null) {
                  return Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      challengeViewModel.errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _sendChallenge(ChallengeViewModel challengeViewModel) {
    if (_selectedUser == null || _selectedLevel == null) return;
    
    challengeViewModel.sendChallenge(
      _selectedUser!.id,
      _selectedLevel!.id,
      _selectedLevel!.type.toString().split('.').last,
    ).then((_) {
      if (challengeViewModel.state == ChallengeState.loaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Challenge sent successfully!')),
        );
        Navigator.pop(context);
      }
    });
  }
}
