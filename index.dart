import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Required for LogicalKeyboardKey and Intent
import 'dart:math';
import 'dart:async'; // Required for Timer in Snake Game

// --- MAIN APPLICATION START ---

void main() {
  runApp(const MultiGameApp());
}

class MultiGameApp extends StatelessWidget {
  const MultiGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Using a vibrant Cyan color scheme for an attractive light arcade look
    return MaterialApp(
      title: 'FLUTTER ARCADE', // Updated App Title
      debugShowCheckedModeBanner: false, // Removed the debug banner
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan.shade600, // Vibrant light primary color
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan.shade600, 
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.grey[900],
      ),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

// --- GAME DATA MODEL ---

class Game {
  final String title;
  final IconData icon;
  final Widget gameWidget;
  final String description;

  Game({
    required this.title,
    required this.icon,
    required this.gameWidget,
    required this.description,
  });
}

// --- HOME PAGE (NAVIGATION) ---

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // List of all games available in the arcade
  List<Game> get games => [
        Game(
          title: 'Tic-Tac-Toe (XOX)',
          icon: Icons.grid_on_rounded,
          gameWidget: const TicTacToeGame(),
          description: 'Play solo against the computer or challenge a friend!',
        ),
        Game(
          title: 'Snake Game',
          icon: Icons.linear_scale_rounded, // Changed to a snake-like icon
          gameWidget: const SnakeGame(),
          description: 'Classic arcade game: guide the snake to eat the food!',
        ),
        Game(
          title: 'Rock Paper Scissors',
          icon: Icons.back_hand_rounded,
          gameWidget: const RockPaperScissorsGame(),
          description: 'Challenge the computer in a quick game of chance!',
        ),
        Game(
          title: 'Coin Flip',
          icon: Icons.monetization_on_rounded,
          gameWidget: const CoinFlipGame(),
          description: 'A simple coin toss simulator for chance.',
        ),
        Game(
          title: 'Higher or Lower',
          icon: Icons.casino_rounded,
          gameWidget: const HigherLowerGame(),
          description: 'Predict if the next dice roll will be higher or lower.',
        ),
        Game(
          title: 'Number Guess',
          icon: Icons.numbers_rounded,
          gameWidget: const NumberGuessingGame(),
          description: 'Guess the hidden number between 1 and 100.',
        ),
      ];

  void _navigateToGame(BuildContext context, Widget gameWidget) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => gameWidget),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FLUTTER ARCADE', // Displaying the updated name here too
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: GridView.builder(
              itemCount: games.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (context, index) {
                final game = games[index];
                return GameCard(
                  game: game,
                  onTap: () => _navigateToGame(context, game.gameWidget),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class GameCard extends StatelessWidget {
  final Game game;
  final VoidCallback onTap;

  const GameCard({super.key, required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: colorScheme.surfaceVariant, // Use a subtle color variant
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                game.icon,
                size: 60,
                color: colorScheme.primary, // Use the primary color
              ),
              const SizedBox(height: 12),
              Text(
                game.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                game.description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- GAME 6: SNAKE GAME (KEYBOARD SUPPORT ADDED) ---

// Custom Intent class for handling directional inputs via keyboard
class DirectionIntent extends Intent {
  const DirectionIntent(this.direction);
  final SnakeDirection direction;
}

class SnakeGame extends StatefulWidget {
  const SnakeGame({super.key});

  @override
  State<SnakeGame> createState() => _SnakeGameState();
}

enum SnakeDirection { up, down, left, right }

class _SnakeGameState extends State<SnakeGame> {
  static const int rows = 15;
  static const int columns = 15;
  static const int totalCells = rows * columns;

  // Game state variables
  List<int> snakePosition = [];
  int foodPosition = 0;
  SnakeDirection direction = SnakeDirection.right;
  Timer? gameTimer;
  bool isRunning = false;
  int score = 0;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  void _initializeGame() {
    snakePosition = [45, 46, 47]; // Starting snake length 3
    direction = SnakeDirection.right;
    score = 0;
    isRunning = false;
    _generateFood();
  }

  void _generateFood() {
    // Generate food in a random spot not occupied by the snake
    Set<int> availableSpots = Set.from(List.generate(totalCells, (i) => i));
    availableSpots.removeAll(snakePosition);

    if (availableSpots.isNotEmpty) {
      foodPosition = availableSpots.elementAt(Random().nextInt(availableSpots.length));
    } else {
      // Game won if no space left for food (highly unlikely)
      _endGame(won: true);
    }
  }

  void _startGame() {
    if (isRunning) return;

    setState(() {
      _initializeGame();
      isRunning = true;
    });

    // Game speed (200 milliseconds per move)
    gameTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (isRunning) {
        _moveSnake();
      } else {
        timer.cancel();
      }
    });
  }

  void _moveSnake() {
    setState(() {
      int head = snakePosition.last;
      int newHead = 0;

      switch (direction) {
        case SnakeDirection.up:
          newHead = head - columns;
          if (head < columns) newHead += totalCells; // Wrap around top
          break;
        case SnakeDirection.down:
          newHead = head + columns;
          if (head >= totalCells - columns) newHead -= totalCells; // Wrap around bottom
          break;
        case SnakeDirection.left:
          newHead = head - 1;
          if (head % columns == 0) newHead += columns; // Wrap around left
          break;
        case SnakeDirection.right:
          newHead = head + 1;
          if (newHead % columns == 0) newHead -= columns; // Wrap around right
          break;
      }

      // 1. Check for self-collision
      if (snakePosition.contains(newHead)) {
        _endGame();
        return;
      }

      // Add new head
      snakePosition.add(newHead);

      // 2. Check for eating food
      if (newHead == foodPosition) {
        score++;
        _generateFood();
      } else {
        // Remove tail if not eating
        snakePosition.removeAt(0);
      }
    });
  }

  void _changeDirection(SnakeDirection newDirection) {
    if (!isRunning) return;
    
    // Prevent immediate 180-degree turns
    if ((direction == SnakeDirection.up && newDirection != SnakeDirection.down) ||
        (direction == SnakeDirection.down && newDirection != SnakeDirection.up) ||
        (direction == SnakeDirection.left && newDirection != SnakeDirection.right) ||
        (direction == SnakeDirection.right && newDirection != SnakeDirection.left)) {
      // Use the directional change instantly if possible
      direction = newDirection;
    }
  }

  void _endGame({bool won = false}) {
    gameTimer?.cancel();
    setState(() {
      isRunning = false;
      String message = won
          ? 'You WIN! Score: $score'
          : 'Game Over! Final Score: $score';

      // Use a custom dialog instead of alert()
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(won ? 'VICTORY!' : 'Game Over'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _initializeGame();
              },
              child: const Text('Play Again'),
            ),
          ],
        ),
      );
    });
  }

  Color _getCellColor(int index, ColorScheme colorScheme) {
    if (snakePosition.contains(index)) {
      // Head is the last element
      if (index == snakePosition.last) {
        return colorScheme.tertiary; // Highlight snake head
      }
      return colorScheme.primary; // Snake body
    } else if (index == foodPosition) {
      return Colors.red.shade700; // Food
    }
    return colorScheme.surface; // Empty space (Lighter background for better contrast)
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Define the key mappings for directional input and game start
    final Map<LogicalKeySet, Intent> shortcutMap = <LogicalKeySet, Intent>{
      LogicalKeySet(LogicalKeyboardKey.arrowUp): const DirectionIntent(SnakeDirection.up),
      LogicalKeySet(LogicalKeyboardKey.arrowDown): const DirectionIntent(SnakeDirection.down),
      LogicalKeySet(LogicalKeyboardKey.arrowLeft): const DirectionIntent(SnakeDirection.left),
      LogicalKeySet(LogicalKeyboardKey.arrowRight): const DirectionIntent(SnakeDirection.right),
      LogicalKeySet(LogicalKeyboardKey.enter): const ActivateIntent(), // Map Enter/Space to ActivateIntent
      LogicalKeySet(LogicalKeyboardKey.space): const ActivateIntent(),
    };

    // Define the actions triggered by the intents
    final Map<Type, Action<Intent>> actionMap = <Type, Action<Intent>>{
      DirectionIntent: CallbackAction<DirectionIntent>(
        onInvoke: (DirectionIntent intent) {
          _changeDirection(intent.direction);
          return null;
        },
      ),
      ActivateIntent: CallbackAction<ActivateIntent>(
        onInvoke: (ActivateIntent intent) {
          if (!isRunning) _startGame();
          return null;
        },
      ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Snake Game'),
        backgroundColor: colorScheme.primaryContainer,
      ),
      // Wrap the body in FocusableActionDetector to capture keyboard events
      body: FocusableActionDetector(
        autofocus: true, // Automatically focus to listen for keys
        shortcuts: shortcutMap,
        actions: actionMap,
        child: SingleChildScrollView( 
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // --- Score Display ---
                    Card(
                      color: colorScheme.secondaryContainer,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Score: $score',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- Game Board ---
                    AspectRatio(
                      aspectRatio: 1.0,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: colorScheme.background,
                          border: Border.all(color: colorScheme.primary, width: 4),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: totalCells,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 1.0,
                            mainAxisSpacing: 1.0,
                          ),
                          itemBuilder: (context, index) {
                            return Container(
                              decoration: BoxDecoration(
                                color: _getCellColor(index, colorScheme),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // --- Controls and Start Button ---
                    if (!isRunning)
                      ElevatedButton.icon(
                        onPressed: _startGame,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('START GAME (Use Arrow Keys)'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(200, 60),
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 8,
                        ),
                      ),
                    if (isRunning)
                      _buildControls(colorScheme),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(ColorScheme colorScheme) {
    // Directional control buttons (for mobile/touch users)
    return Column(
      children: [
        // UP Button
        _directionalButton(colorScheme, Icons.arrow_upward, SnakeDirection.up),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // LEFT Button
            _directionalButton(colorScheme, Icons.arrow_back, SnakeDirection.left),
            const SizedBox(width: 60), // Space for game board width
            // RIGHT Button
            _directionalButton(colorScheme, Icons.arrow_forward, SnakeDirection.right),
          ],
        ),
        // DOWN Button
        _directionalButton(colorScheme, Icons.arrow_downward, SnakeDirection.down),
      ],
    );
  }

  Widget _directionalButton(ColorScheme colorScheme, IconData icon, SnakeDirection direction) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: ElevatedButton(
        onPressed: () => _changeDirection(direction),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.all(16),
          shape: const CircleBorder(),
          backgroundColor: colorScheme.secondary,
          foregroundColor: colorScheme.onSecondary,
          elevation: 6,
        ),
        child: Icon(icon, size: 30),
      ),
    );
  }
}

// --- GAME 1: TIC-TAC-TOE (XOX) ---

enum GameMode { playerVsComputer, playerVsPlayer }

class TicTacToeGame extends StatefulWidget {
  const TicTacToeGame({super.key});

  @override
  State<TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<TicTacToeGame> {
  late List<String> board;
  late String currentPlayer;
  String? winner;
  bool gameOver = false;
  GameMode? _gameMode; // Mode is null until selection

  @override
  void initState() {
    super.initState();
    // Initialize without mode, will be set after selection
    _initializeGame(); 
  }

  void _initializeGame({GameMode? mode}) {
    board = List.filled(9, '');
    currentPlayer = 'X'; // Player 1 is 'X', Player 2/Computer is 'O'
    winner = null;
    gameOver = false;
    if (mode != null) {
      _gameMode = mode;
    }
  }

  void _handleTap(int index) {
    if (_gameMode == null || board[index] != '' || gameOver) return;

    setState(() {
      board[index] = currentPlayer;
      _checkWinner();

      if (!gameOver) {
        currentPlayer = (currentPlayer == 'X' ? 'O' : 'X');
        
        // If PvE mode and it's the computer's turn ('O'), trigger AI
        if (_gameMode == GameMode.playerVsComputer && currentPlayer == 'O') {
          _computerMove();
        }
      }
    });
  }

  void _computerMove() {
    List<int> emptySpots = [];
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        emptySpots.add(i);
      }
    }

    if (emptySpots.isNotEmpty) {
      // Small delay for better UX for the computer's turn
      Future.delayed(const Duration(milliseconds: 500), () {
        setState(() {
          final int moveIndex = emptySpots[Random().nextInt(emptySpots.length)];
          board[moveIndex] = currentPlayer;
          _checkWinner();
          if (!gameOver) {
            currentPlayer = 'X'; // Back to human player
          }
        });
      });
    }
  }

  void _checkWinner() {
    final List<List<int>> winCombos = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6], // Diagonals
    ];

    for (var combo in winCombos) {
      if (board[combo[0]] != '' &&
          board[combo[0]] == board[combo[1]] &&
          board[combo[0]] == board[combo[2]]) {
        winner = board[combo[0]];
        gameOver = true;
        return;
      }
    }

    if (!board.contains('')) {
      winner = 'Draw';
      gameOver = true;
    }
  }

  String _getStatusText() {
    if (winner == 'X') return 'X Wins!';
    if (winner == 'O' && _gameMode == GameMode.playerVsComputer) return 'Computer Wins!';
    if (winner == 'O' && _gameMode == GameMode.playerVsPlayer) return 'O Wins!';
    if (winner == 'Draw') return 'It\'s a Draw!';
    return 'Turn: $currentPlayer';
  }

  // --- UI Methods ---

  Widget _buildModeSelectionScreen(ColorScheme colorScheme) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Choose Game Mode',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                _modeButton(
                  colorScheme,
                  'Player vs. Computer',
                  Icons.computer_rounded,
                  () => setState(() => _initializeGame(mode: GameMode.playerVsComputer)),
                ),
                const SizedBox(height: 20),
                _modeButton(
                  colorScheme,
                  'Player vs. Player',
                  Icons.people_alt_rounded,
                  () => setState(() => _initializeGame(mode: GameMode.playerVsPlayer)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeButton(ColorScheme colorScheme, String text, IconData icon, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 24),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 60),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 8,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic-Tac-Toe'),
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: _gameMode == null 
        ? _buildModeSelectionScreen(colorScheme)
        : Padding(
            padding: const EdgeInsets.all(20.0),
            child: Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _getStatusText(),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: gameOver ? colorScheme.error : colorScheme.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),
                      AspectRatio(
                        aspectRatio: 1,
                        child: GridView.builder(
                          itemCount: 9,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10.0,
                            mainAxisSpacing: 10.0,
                          ),
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () => _handleTap(index),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceVariant,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: colorScheme.outline, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(2, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    board[index],
                                    style: TextStyle(
                                      fontSize: 72,
                                      fontWeight: FontWeight.w900,
                                      color: board[index] == 'X' ? colorScheme.primary : colorScheme.secondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 40),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            // Restart with the same mode
                            _initializeGame(mode: _gameMode); 
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('New Game'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          backgroundColor: colorScheme.secondary,
                          foregroundColor: colorScheme.onSecondary,
                          elevation: 6,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _gameMode = null; // Go back to mode selection
                            _initializeGame();
                          });
                        },
                        child: Text('Change Mode', style: TextStyle(color: colorScheme.tertiary)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }
}


// --- GAME 2: ROCK PAPER SCISSORS (UNCHANGED LOGIC) ---
// (Logic is retained but styling benefits from the new color scheme)

class RockPaperScissorsGame extends StatefulWidget {
  const RockPaperScissorsGame({super.key});

  @override
  State<RockPaperScissorsGame> createState() => _RockPaperScissorsGameState();
}

enum Choice { rock, paper, scissors }

class _RockPaperScissorsGameState extends State<RockPaperScissorsGame> {
  Choice? playerChoice;
  Choice? computerChoice;
  String? result; // 'Win', 'Lose', 'Draw'
  int playerScore = 0;
  int computerScore = 0;

  final Map<Choice, IconData> _iconMap = {
    Choice.rock: Icons.sports_baseball,
    Choice.paper: Icons.description_rounded,
    Choice.scissors: Icons.content_cut_rounded,
  };

  final Map<Choice, Color> _colorMap = {
    Choice.rock: Colors.orange.shade700,
    Choice.paper: Colors.blue.shade700,
    Choice.scissors: Colors.red.shade700,
  };

  void _playGame(Choice choice) {
    playerChoice = choice;
    final choices = Choice.values;
    computerChoice = choices[Random().nextInt(choices.length)];

    String newResult;
    if (playerChoice == computerChoice) {
      newResult = 'Draw';
    } else if ((playerChoice == Choice.rock && computerChoice == Choice.scissors) ||
        (playerChoice == Choice.paper && computerChoice == Choice.rock) ||
        (playerChoice == Choice.scissors && computerChoice == Choice.paper)) {
      newResult = 'Win';
      playerScore++;
    } else {
      newResult = 'Lose';
      computerScore++;
    }

    setState(() {
      result = newResult;
    });
  }

  void _resetScore() {
    setState(() {
      playerScore = 0;
      computerScore = 0;
      playerChoice = null;
      computerChoice = null;
      result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rock Paper Scissors'),
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildScoreboard(colorScheme),
                const SizedBox(height: 30),
                _buildCurrentGameStatus(colorScheme),
                const SizedBox(height: 40),
                const Text(
                  'Make Your Choice',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                _buildChoiceButtons(),
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: _resetScore,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset Score'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    textStyle: const TextStyle(fontSize: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    backgroundColor: colorScheme.tertiary,
                    foregroundColor: colorScheme.onTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScoreboard(ColorScheme colorScheme) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _scoreTile('You', playerScore, Colors.green.shade600),
            _scoreTile('Computer', computerScore, Colors.red.shade600),
          ],
        ),
      ),
    );
  }

  Widget _scoreTile(String label, int score, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          '$score',
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentGameStatus(ColorScheme colorScheme) {
    String statusText = 'Tap an icon to start!';
    Color statusColor = colorScheme.primary;
    if (result == 'Win') {
      statusText = 'You Won!';
      statusColor = Colors.green.shade600;
    } else if (result == 'Lose') {
      statusText = 'You Lost!';
      statusColor = Colors.red.shade600;
    } else if (result == 'Draw') {
      statusText = 'It\'s a Draw!';
      statusColor = Colors.orange.shade600;
    }

    return Column(
      children: [
        Text(
          statusText,
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: statusColor),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _displayChoice(playerChoice, 'Your Choice'),
            _displayChoice(computerChoice, 'Computer'),
          ],
        )
      ],
    );
  }

  Widget _displayChoice(Choice? choice, String label) {
    return Column(
      children: [
        Icon(
          _iconMap[choice] ?? Icons.question_mark_rounded,
          size: 70,
          color: _colorMap[choice] ?? Colors.grey,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildChoiceButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: Choice.values.map((choice) {
        return ChoiceButton(
          choice: choice,
          icon: _iconMap[choice]!,
          color: _colorMap[choice]!,
          onTap: () => _playGame(choice),
        );
      }).toList(),
    );
  }
}

class ChoiceButton extends StatelessWidget {
  final Choice choice;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const ChoiceButton({
    super.key,
    required this.choice,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 3),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 5,
              offset: const Offset(0, 3),
            )
          ]
        ),
        child: Column(
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 4),
            Text(
              choice.toString().split('.').last.toUpperCase(),
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// --- NEW GAME 4: COIN FLIP SIMULATOR ---

class CoinFlipGame extends StatefulWidget {
  const CoinFlipGame({super.key});

  @override
  State<CoinFlipGame> createState() => _CoinFlipGameState();
}

class _CoinFlipGameState extends State<CoinFlipGame> {
  String _result = 'Tap to flip!';
  int _headsCount = 0;
  int _tailsCount = 0;

  void _flipCoin() {
    setState(() {
      if (Random().nextBool()) {
        _result = 'HEADS!';
        _headsCount++;
      } else {
        _result = 'TAILS!';
        _tailsCount++;
      }
    });
  }

  void _resetCounts() {
    setState(() {
      _headsCount = 0;
      _tailsCount = 0;
      _result = 'Counts reset! Tap to flip!';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coin Flip Simulator'),
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.monetization_on_rounded,
                  size: 100,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 40),
                Text(
                  _result,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: _result.contains('HEADS') ? Colors.amber.shade700 : colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 50),
                ElevatedButton.icon(
                  onPressed: _flipCoin,
                  icon: const Icon(Icons.touch_app_rounded),
                  label: const Text('FLIP THE COIN'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 65),
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 10,
                  ),
                ),
                const SizedBox(height: 50),
                Card(
                  elevation: 4,
                  color: colorScheme.surfaceVariant,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _countTile('HEADS', _headsCount, Colors.amber.shade700),
                        _countTile('TAILS', _tailsCount, colorScheme.primary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton.icon(
                  onPressed: _resetCounts,
                  icon: const Icon(Icons.history),
                  label: const Text('Reset Counts'),
                  style: TextButton.styleFrom(foregroundColor: colorScheme.tertiary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _countTile(String label, int count, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('$count', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: color)),
      ],
    );
  }
}

// --- NEW GAME 5: HIGHER OR LOWER (DICE ROLL) ---

class HigherLowerGame extends StatefulWidget {
  const HigherLowerGame({super.key});

  @override
  State<HigherLowerGame> createState() => _HigherLowerGameState();
}

class _HigherLowerGameState extends State<HigherLowerGame> {
  int _lastRoll = 0;
  int _currentRoll = 0;
  String _message = 'Roll the first dice to start!';
  int _score = 0;
  bool _canPlay = false;

  final Random _random = Random();

  void _initialRoll() {
    setState(() {
      _lastRoll = _random.nextInt(6) + 1; // 1 to 6
      _currentRoll = 0;
      _message = 'Last Roll: $_lastRoll. Guess if the next one is higher or lower!';
      _canPlay = true;
    });
  }

  void _guess(bool isHigher) {
    if (!_canPlay) return;

    final int nextRoll = _random.nextInt(6) + 1;
    String newMsg;
    bool correctGuess = false;

    if (nextRoll > _lastRoll && isHigher) {
      newMsg = 'Correct! $nextRoll is higher than $_lastRoll.';
      correctGuess = true;
    } else if (nextRoll < _lastRoll && !isHigher) {
      newMsg = 'Correct! $nextRoll is lower than $_lastRoll.';
      correctGuess = true;
    } else if (nextRoll == _lastRoll) {
       newMsg = 'Draw! $nextRoll is the same as $_lastRoll.';
       // No score change on a draw
    } else {
      newMsg = 'Wrong! The roll was $nextRoll.';
      _canPlay = false; // Game over on incorrect guess
    }

    setState(() {
      _currentRoll = nextRoll;
      _message = newMsg;
      if (correctGuess) {
        _score++;
        _lastRoll = nextRoll; // Set current roll as the new last roll
      }
    });
  }

  void _resetGame() {
    setState(() {
      _lastRoll = 0;
      _currentRoll = 0;
      _message = 'Roll the first dice to start!';
      _score = 0;
      _canPlay = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Higher or Lower'),
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildScoreDisplay(colorScheme),
                const SizedBox(height: 30),
                Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: _canPlay ? colorScheme.onSurface : colorScheme.error,
                  ),
                ),
                const SizedBox(height: 40),
                _buildDiceArea(colorScheme),
                const SizedBox(height: 40),
                if (!_canPlay && _lastRoll == 0)
                  _buildStartButton(colorScheme)
                else if (_canPlay)
                  _buildGuessButtons(colorScheme)
                else
                  _buildGameOverButtons(colorScheme),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildScoreDisplay(ColorScheme colorScheme) {
    return Card(
      elevation: 6,
      color: colorScheme.secondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events_rounded, size: 30, color: Colors.amber),
            const SizedBox(width: 10),
            Text(
              'Score: $_score',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiceArea(ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _diceTile('Last Roll', _lastRoll, Colors.grey.shade400),
        _diceTile('Current Roll', _currentRoll, Colors.lightGreen.shade400),
      ],
    );
  }

  Widget _diceTile(String label, int roll, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.black, width: 2),
            boxShadow: const [BoxShadow(blurRadius: 5, offset: Offset(2, 2))],
          ),
          child: Center(
            child: Text(
              roll > 0 ? '$roll' : '?',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStartButton(ColorScheme colorScheme) {
    return ElevatedButton.icon(
      onPressed: _initialRoll,
      icon: const Icon(Icons.play_arrow_rounded),
      label: const Text('ROLL FIRST DICE'),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 60),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 8,
      ),
    );
  }

  Widget _buildGuessButtons(ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _guessButton(colorScheme, 'LOWER', false, Icons.arrow_downward_rounded, Colors.red.shade600),
        _guessButton(colorScheme, 'HIGHER', true, Icons.arrow_upward_rounded, Colors.green.shade600),
      ],
    );
  }

  Widget _guessButton(ColorScheme colorScheme, String label, bool isHigher, IconData icon, Color buttonColor) {
    return ElevatedButton.icon(
      onPressed: () => _guess(isHigher),
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(150, 60),
        backgroundColor: buttonColor,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        elevation: 6,
      ),
    );
  }

  Widget _buildGameOverButtons(ColorScheme colorScheme) {
    return Column(
      children: [
        Text(
          'Game Over! Final Score: $_score',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorScheme.error),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _resetGame,
          icon: const Icon(Icons.refresh),
          label: const Text('Play Again'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
          ),
        ),
      ],
    );
  }
}

// --- GAME 3: NUMBER GUESSING GAME (UNCHANGED LOGIC) ---
// (Logic is retained but styling benefits from the new color scheme)

class NumberGuessingGame extends StatefulWidget {
  const NumberGuessingGame({super.key});

  @override
  State<NumberGuessingGame> createState() => _NumberGuessingGameState();
}

class _NumberGuessingGameState extends State<NumberGuessingGame> {
  late int _targetNumber;
  String _message = 'Guess a number between 1 and 100!';
  final TextEditingController _controller = TextEditingController();
  int _guessCount = 0;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    setState(() {
      _targetNumber = Random().nextInt(100) + 1; // 1 to 100
      _message = 'Guess a number between 1 and 100!';
      _controller.clear();
      _guessCount = 0;
      _isGameOver = false;
    });
  }

  void _submitGuess() {
    final String text = _controller.text;
    final int? guess = int.tryParse(text);

    if (_isGameOver || guess == null || guess < 1 || guess > 100) {
      setState(() {
        _message = 'Please enter a valid number between 1 and 100.';
      });
      _controller.clear();
      return;
    }

    setState(() {
      _guessCount++;
      _controller.clear();

      if (guess == _targetNumber) {
        _message = 'Correct! You guessed it in $_guessCount tries!';
        _isGameOver = true;
      } else if (guess < _targetNumber) {
        _message = 'Too low! Try a higher number.';
      } else {
        _message = 'Too high! Try a lower number.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Number Guessing Game'),
        backgroundColor: colorScheme.primaryContainer,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.vpn_key_rounded,
                  size: 80,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 30),
                Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: _isGameOver ? Colors.green.shade700 : colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 40),
                if (!_isGameOver)
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Enter your guess (1-100)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      prefixIcon: const Icon(Icons.pin),
                    ),
                    onSubmitted: (_) => _submitGuess(),
                  ),
                const SizedBox(height: 20),
                if (!_isGameOver)
                  ElevatedButton.icon(
                    onPressed: _submitGuess,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Submit Guess'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      backgroundColor: colorScheme.secondary,
                      foregroundColor: colorScheme.onSecondary,
                    ),
                  ),
                const SizedBox(height: 30),
                Text(
                  'Guesses: $_guessCount',
                  style: TextStyle(fontSize: 18, color: colorScheme.onSurface.withOpacity(0.6)),
                ),
                const SizedBox(height: 40),
                if (_isGameOver)
                  ElevatedButton.icon(
                    onPressed: _startNewGame,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Play New Game'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.tertiary,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// --- END OF GAMES ---