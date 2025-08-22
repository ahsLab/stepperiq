import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../models/game_level_model.dart';

class IQChallengeScreen extends StatefulWidget {
  final GameLevel level;

  const IQChallengeScreen({super.key, required this.level});

  @override
  State<IQChallengeScreen> createState() => _IQChallengeScreenState();
}

class _IQChallengeScreenState extends State<IQChallengeScreen>
    with TickerProviderStateMixin {
  late AnimationController _timerController;
  int _currentQuestionIndex = 0;
  int _correctAnswers = 0;
  int _totalQuestions = 10;
  List<IQQuestion> _questions = [];
  bool _isAnswered = false;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _generateQuestions();
    _startTimer();
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timerController.repeat();
    _timerController.addListener(() {
      final gameViewModel = context.read<GameViewModel>();
      gameViewModel.updateTime(Duration(
        seconds: gameViewModel.elapsedTime.inSeconds + 1,
      ));
    });
  }

  void _generateQuestions() {
    _questions = [
      IQQuestion(
        question: 'What comes next in the sequence: 2, 4, 8, 16, ?',
        options: ['24', '32', '30', '28'],
        correctAnswer: 1,
        explanation: 'Each number is multiplied by 2',
      ),
      IQQuestion(
        question: 'If all Bloops are Razzles and all Razzles are Lazzles, then all Bloops are definitely Lazzles.',
        options: ['True', 'False', 'Cannot determine', 'None of the above'],
        correctAnswer: 0,
        explanation: 'This is a logical syllogism',
      ),
      IQQuestion(
        question: 'Which number should replace the question mark?\n3, 6, 11, 18, 27, ?',
        options: ['36', '38', '40', '42'],
        correctAnswer: 1,
        explanation: 'Add 3, 5, 7, 9, 11 (increasing by 2)',
      ),
      IQQuestion(
        question: 'Complete the analogy: Book is to Reading as Fork is to:',
        options: ['Eating', 'Cooking', 'Kitchen', 'Food'],
        correctAnswer: 0,
        explanation: 'A book is used for reading, a fork is used for eating',
      ),
      IQQuestion(
        question: 'If 5 workers can build a house in 20 days, how many days will it take 10 workers?',
        options: ['10 days', '15 days', '20 days', '40 days'],
        correctAnswer: 0,
        explanation: 'More workers = less time (inverse proportion)',
      ),
      IQQuestion(
        question: 'Which figure comes next in the pattern?',
        options: ['Circle', 'Square', 'Triangle', 'Diamond'],
        correctAnswer: 2,
        explanation: 'Pattern: Circle, Square, Triangle, repeat',
      ),
      IQQuestion(
        question: 'What is the missing number?\n2, 6, 12, 20, 30, ?',
        options: ['40', '42', '44', '46'],
        correctAnswer: 1,
        explanation: 'Add 4, 6, 8, 10, 12 (increasing by 2)',
      ),
      IQQuestion(
        question: 'If RED = 27 and BLUE = 32, then GREEN = ?',
        options: ['55', '59', '63', '67'],
        correctAnswer: 1,
        explanation: 'Sum of letter positions: G(7)+R(18)+E(5)+E(5)+N(14) = 49',
      ),
      IQQuestion(
        question: 'Which word does not belong?\nApple, Banana, Carrot, Orange',
        options: ['Apple', 'Banana', 'Carrot', 'Orange'],
        correctAnswer: 2,
        explanation: 'Carrot is a vegetable, others are fruits',
      ),
      IQQuestion(
        question: 'If today is Monday, what day will it be in 100 days?',
        options: ['Tuesday', 'Wednesday', 'Thursday', 'Friday'],
        correctAnswer: 1,
        explanation: '100 ÷ 7 = 14 remainder 2, so Monday + 2 = Wednesday',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.level.title} - ${widget.level.levelNumber}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.pause),
            onPressed: () {
              context.read<GameViewModel>().pauseGame();
              _showPauseDialog();
            },
          ),
        ],
      ),
      body: Consumer<GameViewModel>(
        builder: (context, gameViewModel, child) {
          if (gameViewModel.state == GameState.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_currentQuestionIndex >= _totalQuestions) {
            return _buildResultsScreen(gameViewModel);
          }

          return Column(
            children: [
              // Progress and Stats
              _buildProgressBar(gameViewModel),
              
              // Question
              Expanded(
                child: _buildQuestionScreen(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProgressBar(GameViewModel gameViewModel) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_currentQuestionIndex + 1} of $_totalQuestions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'Score: ${gameViewModel.score}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Progress bar
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / _totalQuestions,
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'Correct',
                '$_correctAnswers',
                Icons.check_circle,
                Colors.green,
              ),
              _buildStatItem(
                'Time',
                _formatTime(gameViewModel.elapsedTime),
                Icons.timer,
                Theme.of(context).colorScheme.primary,
              ),
              _buildStatItem(
                'Mistakes',
                '${gameViewModel.mistakes}',
                Icons.error,
                Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildQuestionScreen() {
    final question = _questions[_currentQuestionIndex];
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Question
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              question.question,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Options
          Expanded(
            child: ListView.builder(
              itemCount: question.options.length,
              itemBuilder: (context, index) {
                return _buildOptionButton(question, index);
              },
            ),
          ),
          
          // Next button
          if (_isAnswered)
            ElevatedButton(
              onPressed: _nextQuestion,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                _currentQuestionIndex < _totalQuestions - 1 ? 'Next Question' : 'Finish',
                style: const TextStyle(fontSize: 16),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(IQQuestion question, int optionIndex) {
    final isSelected = _isAnswered && optionIndex == question.correctAnswer;
    final isWrong = _isAnswered && optionIndex != question.correctAnswer;
    
    Color backgroundColor = Theme.of(context).colorScheme.surface;
    Color borderColor = Theme.of(context).colorScheme.outline;
    
    if (_isAnswered) {
      if (isSelected) {
        backgroundColor = Colors.green.withOpacity(0.2);
        borderColor = Colors.green;
      } else if (isWrong) {
        backgroundColor = Colors.red.withOpacity(0.2);
        borderColor = Colors.red;
      }
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        onPressed: _isAnswered ? null : () => _selectAnswer(optionIndex),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          side: BorderSide(color: borderColor),
          padding: const EdgeInsets.all(16),
          alignment: Alignment.centerLeft,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + optionIndex), // A, B, C, D
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                question.options[optionIndex],
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (_isAnswered && isSelected)
              const Icon(Icons.check_circle, color: Colors.green),
            if (_isAnswered && isWrong)
              const Icon(Icons.cancel, color: Colors.red),
          ],
        ),
      ),
    );
  }

  void _selectAnswer(int selectedIndex) {
    setState(() {
      _isAnswered = true;
    });
    
    final question = _questions[_currentQuestionIndex];
    final gameViewModel = context.read<GameViewModel>();
    
    if (selectedIndex == question.correctAnswer) {
      _correctAnswers++;
      gameViewModel.addScore(10);
    } else {
      gameViewModel.addScore(-5);
    }
    
    // Show explanation
    _showExplanation(question);
  }

  void _showExplanation(IQQuestion question) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Explanation'),
        content: Text(question.explanation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _nextQuestion() {
    setState(() {
      _currentQuestionIndex++;
      _isAnswered = false;
    });
    
    if (_currentQuestionIndex >= _totalQuestions) {
      _completeChallenge();
    }
  }

  void _completeChallenge() {
    final gameViewModel = context.read<GameViewModel>();
    final accuracy = (_correctAnswers / _totalQuestions) * 100;
    final timeBonus = (widget.level.timeLimit.inSeconds - gameViewModel.elapsedTime.inSeconds) * 2;
    final finalScore = (_correctAnswers * 10) + timeBonus - (gameViewModel.mistakes * 5);
    
    gameViewModel.addScore(finalScore.toInt());
    
    // Show completion dialog
    _showCompletionDialog();
  }

  Widget _buildResultsScreen(GameViewModel gameViewModel) {
    final accuracy = (_correctAnswers / _totalQuestions) * 100;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.psychology,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 24),
            Text(
              'Challenge Complete!',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            // Results
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildResultItem('Correct Answers', '$_correctAnswers/$_totalQuestions'),
                    _buildResultItem('Accuracy', '${accuracy.toStringAsFixed(1)}%'),
                    _buildResultItem('Time', _formatTime(gameViewModel.elapsedTime)),
                    _buildResultItem('Final Score', '${gameViewModel.score}'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text('Back to Levels'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          )),
        ],
      ),
    );
  }

  void _showPauseDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('game.pause'.tr()),
        content: const Text('Challenge is paused'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<GameViewModel>().resumeGame();
            },
            child: Text('game.resume'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('game.quit'.tr()),
          ),
        ],
      ),
    );
  }

  void _showCompletionDialog() {
    final gameViewModel = context.read<GameViewModel>();
    final stars = _calculateStars(gameViewModel);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Challenge Completed!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (index) => Icon(
                  index < stars ? Icons.star : Icons.star_border,
                  size: 32,
                  color: Colors.amber,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Score: ${gameViewModel.score}'),
            Text('Accuracy: ${(_correctAnswers / _totalQuestions * 100).toStringAsFixed(1)}%'),
            Text('Time: ${_formatTime(gameViewModel.elapsedTime)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Next Level'),
          ),
        ],
      ),
    );
  }

  int _calculateStars(GameViewModel gameViewModel) {
    final accuracy = _correctAnswers / _totalQuestions;
    final timeScore = widget.level.timeLimit.inSeconds - gameViewModel.elapsedTime.inSeconds;
    final finalScore = (accuracy * 100) + (timeScore / 10);
    
    if (finalScore >= 90) return 3;
    if (finalScore >= 75) return 2;
    if (finalScore >= 60) return 1;
    return 0;
  }

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class IQQuestion {
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String explanation;

  IQQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });
}
