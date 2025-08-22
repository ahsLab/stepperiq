import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../models/challenge_request_model.dart';
import '../../models/game_level_model.dart';

class ChallengeDetailsScreen extends StatelessWidget {
  final ChallengeRequest challenge;

  const ChallengeDetailsScreen({super.key, required this.challenge});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Challenge Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Challenge Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _getGameTypeIcon(challenge.gameType),
                          size: 32,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${challenge.gameType.toString().split('.').last} Challenge',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              Text(
                                'Game ID: ${challenge.gameId}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildStatusChip(challenge.status),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Challenge Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Challenge Information',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('Created', _formatDate(challenge.createdAt)),
                    _buildInfoRow('Expires', _formatDate(challenge.expiresAt)),
                    if (challenge.acceptedAt != null)
                      _buildInfoRow('Accepted', _formatDate(challenge.acceptedAt!)),
                    if (challenge.completedAt != null)
                      _buildInfoRow('Completed', _formatDate(challenge.completedAt!)),
                    if (challenge.isExpired)
                      const Text(
                        '⚠️ This challenge has expired',
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Scores
            if (challenge.senderScore != null || challenge.receiverScore != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scores',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      if (challenge.senderScore != null)
                        _buildScoreRow('Sender', challenge.senderScore!),
                      if (challenge.receiverScore != null)
                        _buildScoreRow('Receiver', challenge.receiverScore!),
                      if (challenge.winnerId != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.emoji_events, color: Colors.amber),
                              const SizedBox(width: 8),
                              Text(
                                'Winner: ${challenge.winnerId == challenge.senderId ? 'Sender' : 'Receiver'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // Action Buttons
            if (challenge.status == ChallengeStatus.accepted && !challenge.isExpired)
              ElevatedButton(
                onPressed: () => _startChallenge(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Start Challenge'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(ChallengeStatus status) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case ChallengeStatus.pending:
        color = Colors.orange;
        text = 'Pending';
        icon = Icons.schedule;
        break;
      case ChallengeStatus.accepted:
        color = Colors.green;
        text = 'Accepted';
        icon = Icons.check;
        break;
      case ChallengeStatus.declined:
        color = Colors.red;
        text = 'Declined';
        icon = Icons.close;
        break;
      case ChallengeStatus.completed:
        color = Colors.blue;
        text = 'Completed';
        icon = Icons.emoji_events;
        break;
      case ChallengeStatus.expired:
        color = Colors.grey;
        text = 'Expired';
        icon = Icons.timer_off;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildScoreRow(String label, int score) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            score.toString(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getGameTypeIcon(GameType gameType) {
    switch (gameType) {
      case GameType.sudoku:
        return Icons.grid_on;
      case GameType.iqChallenge:
        return Icons.psychology;
    }
    return Icons.games; // Default fallback
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _startChallenge(BuildContext context) {
    // TODO: Navigate to game screen with challenge context
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Starting challenge...')),
    );
  }
}
