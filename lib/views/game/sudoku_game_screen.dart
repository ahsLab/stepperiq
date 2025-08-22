import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../models/sudoku_puzzle_model.dart';
import '../../models/game_level_model.dart';

class SudokuGameScreen extends StatefulWidget {
  final GameLevel level;

  const SudokuGameScreen({super.key, required this.level});

  @override
  State<SudokuGameScreen> createState() => _SudokuGameScreenState();
}

class _SudokuGameScreenState extends State<SudokuGameScreen>
    with TickerProviderStateMixin {
  late AnimationController _timerController;
  late AnimationController _pulseController;
  int _selectedRow = -1;
  int _selectedCol = -1;
  int _selectedNumber = 0;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _startTimer();
  }

  @override
  void dispose() {
    _timerController.dispose();
    _pulseController.dispose();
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

          if (gameViewModel.currentPuzzle == null) {
            return const Center(child: Text('Puzzle not found'));
          }

          return Column(
            children: [
              // Game Stats
              _buildGameStats(gameViewModel),
              
              // Sudoku Board
              Expanded(
                child: _buildSudokuBoard(gameViewModel),
              ),
              
              // Number Pad
              _buildNumberPad(gameViewModel),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGameStats(GameViewModel gameViewModel) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'game.time'.tr(),
            _formatTime(gameViewModel.elapsedTime),
            Icons.timer,
          ),
          _buildStatItem(
            'game.score'.tr(),
            '${gameViewModel.score}',
            Icons.star,
          ),
          _buildStatItem(
            'game.mistakes'.tr(),
            '${gameViewModel.mistakes}',
            Icons.error,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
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

  Widget _buildSudokuBoard(GameViewModel gameViewModel) {
    final puzzle = gameViewModel.currentPuzzle!;
    
    return Center(
      child: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 9,
            childAspectRatio: 1,
          ),
          itemCount: 81,
          itemBuilder: (context, index) {
            final row = index ~/ 9;
            final col = index % 9;
            final value = puzzle.initialBoard[row][col];
            final isSelected = row == _selectedRow && col == _selectedCol;
            final isFixed = puzzle.cells.any((cell) => 
              cell.row == row && cell.col == col && cell.isFixed
            );

            return GestureDetector(
              onTap: () => _selectCell(row, col),
              child: Container(
                decoration: BoxDecoration(
                  color: _getCellColor(row, col, isSelected),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                    width: 0.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    value?.toString() ?? '',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: isFixed ? FontWeight.bold : FontWeight.normal,
                      color: isFixed 
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getCellColor(int row, int col, bool isSelected) {
    if (isSelected) {
      return Theme.of(context).colorScheme.primaryContainer;
    }
    
    // 3x3 box highlighting
    final boxRow = row ~/ 3;
    final boxCol = col ~/ 3;
    if ((boxRow + boxCol) % 2 == 0) {
      return Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3);
    }
    
    return Theme.of(context).colorScheme.surface;
  }

  Widget _buildNumberPad(GameViewModel gameViewModel) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Selected number display
          if (_selectedNumber > 0)
            Container(
              padding: const EdgeInsets.all(8),
              child: Text(
                'Selected: $_selectedNumber',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          
          // Number buttons
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 9,
            itemBuilder: (context, index) {
              final number = index + 1;
              final isSelected = number == _selectedNumber;
              
              return ElevatedButton(
                onPressed: () => _selectNumber(number),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSelected 
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surface,
                  foregroundColor: isSelected 
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurface,
                ),
                child: Text(
                  number.toString(),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
          
          const SizedBox(height: 16),
          
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: _clearCell,
                icon: const Icon(Icons.clear),
                label: Text('Clear'),
              ),
              ElevatedButton.icon(
                onPressed: _hint,
                icon: const Icon(Icons.lightbulb),
                label: Text('Hint'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _selectCell(int row, int col) {
    setState(() {
      _selectedRow = row;
      _selectedCol = col;
    });
    
    if (_selectedNumber > 0) {
      _placeNumber(row, col, _selectedNumber);
    }
  }

  void _selectNumber(int number) {
    setState(() {
      _selectedNumber = number;
    });
    
    if (_selectedRow >= 0 && _selectedCol >= 0) {
      _placeNumber(_selectedRow, _selectedCol, number);
    }
  }

  void _placeNumber(int row, int col, int number) {
    final gameViewModel = context.read<GameViewModel>();
    gameViewModel.makeMove(row, col, number);
    
    // Check if game is completed
    if (gameViewModel.state == GameState.completed) {
      _showCompletionDialog();
    }
  }

  void _clearCell() {
    if (_selectedRow >= 0 && _selectedCol >= 0) {
      final gameViewModel = context.read<GameViewModel>();
      gameViewModel.makeMove(_selectedRow, _selectedCol, 0);
    }
  }

  void _hint() {
    // TODO: Implement hint system
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hint feature coming soon!')),
    );
  }

  void _showPauseDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('game.pause'.tr()),
        content: Text('Game is paused'),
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
        title: Text('Level Completed!'),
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
            Text('Time: ${_formatTime(gameViewModel.elapsedTime)}'),
            Text('Mistakes: ${gameViewModel.mistakes}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Next Level'),
          ),
        ],
      ),
    );
  }

  int _calculateStars(GameViewModel gameViewModel) {
    final timeScore = widget.level.timeLimit.inSeconds - gameViewModel.elapsedTime.inSeconds;
    final mistakePenalty = gameViewModel.mistakes * 10;
    final finalScore = gameViewModel.score + timeScore - mistakePenalty;
    
    if (finalScore >= widget.level.targetScore * 1.5) return 3;
    if (finalScore >= widget.level.targetScore * 1.2) return 2;
    if (finalScore >= widget.level.targetScore) return 1;
    return 0;
  }

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
