import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../viewmodels/challenge_viewmodel.dart';
import '../../models/challenge_request_model.dart';
import 'send_challenge_screen.dart';
import 'challenge_details_screen.dart';

class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Load challenges when screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChallengeViewModel>().loadChallenges();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('challenge.title'.tr()),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Received'),
            Tab(text: 'Sent'),
            Tab(text: 'Active'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SendChallengeScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<ChallengeViewModel>(
        builder: (context, challengeViewModel, child) {
          if (challengeViewModel.state == ChallengeState.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (challengeViewModel.state == ChallengeState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${challengeViewModel.errorMessage}'),
                  ElevatedButton(
                    onPressed: () => challengeViewModel.loadChallenges(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildReceivedChallenges(challengeViewModel),
              _buildSentChallenges(challengeViewModel),
              _buildActiveChallenges(challengeViewModel),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReceivedChallenges(ChallengeViewModel challengeViewModel) {
    final challenges = challengeViewModel.receivedChallenges;
    
    if (challenges.isEmpty) {
      return const Center(
        child: Text('No received challenges'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: challenges.length,
      itemBuilder: (context, index) {
        final challenge = challenges[index];
        return _buildChallengeCard(challenge, challengeViewModel, isReceived: true);
      },
    );
  }

  Widget _buildSentChallenges(ChallengeViewModel challengeViewModel) {
    final challenges = challengeViewModel.sentChallenges;
    
    if (challenges.isEmpty) {
      return const Center(
        child: Text('No sent challenges'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: challenges.length,
      itemBuilder: (context, index) {
        final challenge = challenges[index];
        return _buildChallengeCard(challenge, challengeViewModel, isReceived: false);
      },
    );
  }

  Widget _buildActiveChallenges(ChallengeViewModel challengeViewModel) {
    final challenges = challengeViewModel.activeChallenges;
    
    if (challenges.isEmpty) {
      return const Center(
        child: Text('No active challenges'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: challenges.length,
      itemBuilder: (context, index) {
        final challenge = challenges[index];
        return _buildChallengeCard(challenge, challengeViewModel, isReceived: false);
      },
    );
  }

  Widget _buildChallengeCard(
    ChallengeRequest challenge,
    ChallengeViewModel challengeViewModel, {
    required bool isReceived,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(challenge.status),
          child: Icon(
            _getStatusIcon(challenge.status),
            color: Colors.white,
          ),
        ),
        title: Text(
          '${challenge.gameType.toString().split('.').last} Challenge',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${_getStatusText(challenge.status)}'),
            Text('Created: ${_formatDate(challenge.createdAt)}'),
            if (challenge.isExpired)
              const Text(
                'Expired',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        trailing: _buildTrailingWidget(challenge, challengeViewModel, isReceived),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChallengeDetailsScreen(challenge: challenge),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrailingWidget(
    ChallengeRequest challenge,
    ChallengeViewModel challengeViewModel,
    bool isReceived,
  ) {
    switch (challenge.status) {
      case ChallengeStatus.pending:
        if (isReceived) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: () => challengeViewModel.acceptChallenge(challenge.id),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: () => challengeViewModel.declineChallenge(challenge.id),
              ),
            ],
          );
        } else {
          return IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteDialog(challenge, challengeViewModel),
          );
        }
      case ChallengeStatus.accepted:
        return ElevatedButton(
          onPressed: () => _startChallenge(challenge),
          child: const Text('Play'),
        );
      case ChallengeStatus.completed:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (challenge.senderScore != null)
              Text('Sender: ${challenge.senderScore}'),
            if (challenge.receiverScore != null)
              Text('Receiver: ${challenge.receiverScore}'),
            if (challenge.winnerId != null)
              Text(
                'Winner: ${challenge.winnerId == challenge.senderId ? 'Sender' : 'Receiver'}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Color _getStatusColor(ChallengeStatus status) {
    switch (status) {
      case ChallengeStatus.pending:
        return Colors.orange;
      case ChallengeStatus.accepted:
        return Colors.green;
      case ChallengeStatus.declined:
        return Colors.red;
      case ChallengeStatus.completed:
        return Colors.blue;
      case ChallengeStatus.expired:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(ChallengeStatus status) {
    switch (status) {
      case ChallengeStatus.pending:
        return Icons.schedule;
      case ChallengeStatus.accepted:
        return Icons.check;
      case ChallengeStatus.declined:
        return Icons.close;
      case ChallengeStatus.completed:
        return Icons.emoji_events;
      case ChallengeStatus.expired:
        return Icons.timer_off;
    }
  }

  String _getStatusText(ChallengeStatus status) {
    switch (status) {
      case ChallengeStatus.pending:
        return 'Pending';
      case ChallengeStatus.accepted:
        return 'Accepted';
      case ChallengeStatus.declined:
        return 'Declined';
      case ChallengeStatus.completed:
        return 'Completed';
      case ChallengeStatus.expired:
        return 'Expired';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showDeleteDialog(ChallengeRequest challenge, ChallengeViewModel challengeViewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Challenge'),
        content: const Text('Are you sure you want to delete this challenge?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              challengeViewModel.deleteChallenge(challenge.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _startChallenge(ChallengeRequest challenge) {
    // TODO: Navigate to game screen with challenge context
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Starting challenge...')),
    );
  }
}
