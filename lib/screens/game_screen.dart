import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/game_over_overlay.dart';
import '../screens/home_screen.dart';
import '../game/ai_player.dart';
import '../game/game_types.dart';
import '../providers/settings_provider.dart';
import '../main.dart';

class GameScreen extends StatefulWidget {
  final bool isSinglePlayer;
  final Player humanPlayer;
  
  const GameScreen({
    super.key,
    required this.isSinglePlayer,
    required this.humanPlayer,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin {
  late AnimationController _backgroundController;
  late AnimationController _statusController;
  late AnimationController _cellController;
  late AnimationController _particleController;
  
  late Animation<double> _backgroundAnimation;
  late Animation<double> _statusSlide;
  late Animation<double> _cellScale;
  late Animation<double> _particleAnimation;

  List<List<Player?>> board = List.generate(3, (_) => List.filled(3, null));
  Player currentPlayer = Player.x;
  GameState gameState = GameState.playing;
  int xScore = 0;
  int oScore = 0;
  int? lastTappedCell;
  bool isAIThinking = false;
  SettingsProvider? _settingsProvider;
  String currentAIStrategy = "Smart";
  bool hasGameStarted = false;
  
  Player get aiPlayer => widget.humanPlayer == Player.x ? Player.o : Player.x;
  bool get isAITurn => widget.isSinglePlayer && currentPlayer == aiPlayer;

  @override
  void initState() {
    super.initState();
    
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    );
    _backgroundAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_backgroundController);

    _statusController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _statusSlide = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _statusController,
      curve: Curves.easeInOut,
    ));

    _cellController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _cellScale = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _cellController,
      curve: Curves.elasticOut,
    ));

    _particleController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    _particleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_particleController);

    _backgroundController.repeat();
    _particleController.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    _settingsProvider = SettingsProviderScope.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isSinglePlayer && aiPlayer == Player.x) {
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted && gameState == GameState.playing) {
            _makeAIMove();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _statusController.dispose();
    _cellController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  void _onCellTapped(int row, int col) {
    if (board[row][col] != null || gameState != GameState.playing || isAIThinking) return;
    
    if (widget.isSinglePlayer && currentPlayer != widget.humanPlayer) return;

    _makeMove(row, col);
  }
  
  void _makeMove(int row, int col) {
    setState(() {
      board[row][col] = currentPlayer;
      lastTappedCell = row * 3 + col;
    });

    if (widget.isSinglePlayer && !hasGameStarted) {
      _setRandomAIStrategy();
      hasGameStarted = true;
    }

    _settingsProvider?.playSound();
    _settingsProvider?.triggerVibration();

    _cellController.reset();
    _cellController.forward();

    _checkGameState();

    if (gameState == GameState.playing) {
      setState(() {
        currentPlayer = currentPlayer == Player.x ? Player.o : Player.x;
      });
      _statusController.reset();
      _statusController.forward();
      
      if (widget.isSinglePlayer && currentPlayer == aiPlayer) {
        _makeAIMove();
      }
    }
  }
  
  void _makeAIMove() async {
    setState(() {
      isAIThinking = true;
    });
    
    if (!hasGameStarted) {
      _setRandomAIStrategy();
      hasGameStarted = true;
    }
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (gameState == GameState.playing) {
      List<List<Player?>> boardCopy = List.generate(3, (i) => 
        List.generate(3, (j) => board[i][j])
      );
      
      Move aiMove = AIPlayer.getBestMove(boardCopy, aiPlayer);
      
      setState(() {
        isAIThinking = false;
      });
      
      if (aiMove.row != -1 && aiMove.col != -1) {
        _makeMove(aiMove.row, aiMove.col);
      }
    } else {
      setState(() {
        isAIThinking = false;
      });
    }
  }

  void _setRandomAIStrategy() {
    final random = Random();
    int rand = random.nextInt(100);
    
    if (rand < 30) {
      currentAIStrategy = "Perfect";
    } else if (rand < 50) {
      currentAIStrategy = "Smart";
    } else if (rand < 70) {
      currentAIStrategy = "Aggressive";
    } else if (rand < 85) {
      currentAIStrategy = "Defensive";
    } else {
      currentAIStrategy = "Random";
    }
  }

  void _checkGameState() {
    for (int i = 0; i < 3; i++) {
      if (board[i][0] != null &&
          board[i][0] == board[i][1] &&
          board[i][1] == board[i][2]) {
        _setWinner(board[i][0]!);
        return;
      }
    }

    for (int i = 0; i < 3; i++) {
      if (board[0][i] != null &&
          board[0][i] == board[1][i] &&
          board[1][i] == board[2][i]) {
        _setWinner(board[0][i]!);
        return;
      }
    }

    if (board[0][0] != null &&
        board[0][0] == board[1][1] &&
        board[1][1] == board[2][2]) {
      _setWinner(board[0][0]!);
      return;
    }

    if (board[0][2] != null &&
        board[0][2] == board[1][1] &&
        board[1][1] == board[2][0]) {
      _setWinner(board[0][2]!);
      return;
    }

    bool isFull = true;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == null) {
          isFull = false;
          break;
        }
      }
    }

    if (isFull) {
      setState(() {
        gameState = GameState.draw;
      });
    }
  }

  void _setWinner(Player winner) {
    setState(() {
      gameState = winner == Player.x ? GameState.xWins : GameState.oWins;
      if (winner == Player.x) {
        xScore++;
      } else {
        oScore++;
      }
    });
    
    _settingsProvider?.triggerMediumVibration();
    _settingsProvider?.playSound();
  }

  void _restartGame() {
    setState(() {
      board = List.generate(3, (_) => List.filled(3, null));
      currentPlayer = Player.x;
      gameState = GameState.playing;
      lastTappedCell = null;
      isAIThinking = false;
      hasGameStarted = false;
    });
    _statusController.reset();
    if (widget.isSinglePlayer && aiPlayer == Player.x) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (gameState == GameState.playing) {
          _makeAIMove();
        }
      });
    }
  }

  void _navigateToMainMenu() {
    final settingsProvider = SettingsProviderScope.of(context);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SettingsProviderScope(
              provider: settingsProvider,
              child: const HomeScreen(),
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  Color _getCurrentPlayerColor() {
    return currentPlayer == Player.x ? AppColors.xPrimary : AppColors.oPrimary;
  }

  Color _getStrategyColor() {
    switch (currentAIStrategy) {
      case "Perfect":
        return AppColors.winAccent;
      case "Smart":
        return AppColors.xPrimary;
      case "Aggressive":
        return const Color(0xFFFF6B6B);
      case "Defensive":
        return const Color(0xFF4ECDC4);
      case "Random":
        return AppColors.oPrimary;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getStatusText() {
    if (isAIThinking) {
      return "AI ($currentAIStrategy) is thinking...";
    }
    
    switch (gameState) {
      case GameState.playing:
        if (widget.isSinglePlayer) {
          if (currentPlayer == widget.humanPlayer) {
            return "Your turn";
          } else {
            return "AI ($currentAIStrategy) turn";
          }
        } else {
          return "Player ${currentPlayer == Player.x ? 'X' : 'O'}'s turn";
        }
      case GameState.xWins:
        if (widget.isSinglePlayer) {
          return widget.humanPlayer == Player.x ? "You Win!" : "AI ($currentAIStrategy) Wins!";
        } else {
          return "Player X Wins!";
        }
      case GameState.oWins:
        if (widget.isSinglePlayer) {
          return widget.humanPlayer == Player.o ? "You Win!" : "AI ($currentAIStrategy) Wins!";
        } else {
          return "Player O Wins!";
        }
      case GameState.draw:
        return "It's a Draw!";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _backgroundAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.bgPrimary,
                  Color.lerp(const Color(0xFF1E1B4B), const Color(0xFF312E81), 
                      sin(_backgroundAnimation.value * 2 * pi) * 0.5 + 0.5)!,
                  const Color(0xFF312E81),
                ],
              ),
            ),
            child: Stack(
              children: [
                CustomPaint(
                  painter: BackgroundGridPainter(),
                  size: Size.infinite,
                ),
                
                AnimatedBuilder(
                  animation: _particleAnimation,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: AmbientParticlesPainter(_particleAnimation.value),
                      size: Size.infinite,
                    );
                  },
                ),
                
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: AppColors.glassOverlay(opacity: 0.1),
                                border: Border.all(
                                  color: AppColors.textSecondary.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                widget.isSinglePlayer ? 'vs AI' : 'vs Human',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            
                            if (widget.isSinglePlayer && hasGameStarted) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: _getStrategyColor().withOpacity(0.2),
                                  border: Border.all(
                                    color: _getStrategyColor().withOpacity(0.5),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  currentAIStrategy,
                                  style: TextStyle(
                                    color: _getStrategyColor(),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        AnimatedBuilder(
                          animation: _statusSlide,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(_statusSlide.value * 10 - 5, 0),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                  color: AppColors.glassOverlay(opacity: 0.1),
                                  border: Border.all(
                                    color: _getCurrentPlayerColor().withOpacity(0.6),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _getCurrentPlayerColor().withOpacity(0.4),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _getStatusText(),
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    shadows: [
                                      Shadow(
                                        color: _getCurrentPlayerColor().withOpacity(0.8),
                                        blurRadius: 8,
                                        offset: const Offset(0, 0),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        
                        const SizedBox(height: 40),
                        
                        Expanded(
                          child: Center(
                            child: Container(
                              width: 320,
                              height: 320,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: AppColors.glassOverlay(opacity: 0.05),
                                border: Border.all(
                                  color: AppColors.glassOverlay(opacity: 0.2),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _getCurrentPlayerColor().withOpacity(0.2),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemCount: 9,
                                itemBuilder: (context, index) {
                                  final row = index ~/ 3;
                                  final col = index % 3;
                                  final player = board[row][col];
                                  final isLastTapped = lastTappedCell == index;
                                  
                                  return _buildGameCell(row, col, player, isLastTapped);
                                },
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 40),
                        
                        Row(
                          children: [
                            Expanded(
                              child: _buildScoreCard('X', xScore, AppColors.xPrimary),
                            ),
                            
                            const SizedBox(width: 16),
                            
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: AppColors.primaryButtonGradient,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.xPrimary.withOpacity(0.3),
                                    blurRadius: 15,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: _restartGame,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'RESTART',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            
                            const SizedBox(width: 16),
                            
                            Expanded(
                              child: _buildScoreCard('O', oScore, AppColors.oPrimary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                if (gameState != GameState.playing)
                  GameOverOverlay(
                    gameState: gameState,
                    board: board,
                    onPlayAgain: _restartGame,
                    onMainMenu: _navigateToMainMenu,
                    isSinglePlayer: widget.isSinglePlayer,
                    humanPlayer: widget.humanPlayer,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameCell(int row, int col, Player? player, bool isLastTapped) {
    return Opacity(
      opacity: isAIThinking ? 0.7 : 1.0,
      child: GestureDetector(
        onTap: () => _onCellTapped(row, col),
        child: Container(
          decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppColors.glassOverlay(opacity: 0.1),
          border: Border.all(
            color: player == null 
                ? AppColors.glassOverlay(opacity: 0.3)
                : (player == Player.x ? AppColors.xPrimary : AppColors.oPrimary)
                    .withOpacity(0.8),
            width: 2,
          ),
          boxShadow: player != null ? [
            BoxShadow(
              color: (player == Player.x ? AppColors.xPrimary : AppColors.oPrimary)
                  .withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 1,
            ),
          ] : null,
        ),
        child: player != null
            ? AnimatedBuilder(
                animation: isLastTapped ? _cellScale : 
                    const AlwaysStoppedAnimation(1.0),
                builder: (context, child) {
                  return Transform.scale(
                    scale: isLastTapped ? _cellScale.value : 1.0,
                    child: CustomPaint(
                      painter: PlayerMarkPainter(
                        player,
                        isLastTapped ? _cellScale.value : 1.0,
                      ),
                      size: Size.infinite,
                    ),
                  );
                },
              )
            : null,
        ),
      ),
    );
  }

  Widget _buildScoreCard(String playerName, int score, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.glassOverlay(opacity: 0.1),
        border: Border.all(
          color: color.withOpacity(0.4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Player $playerName',
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$score',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: color.withOpacity(0.6),
                  blurRadius: 8,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BackgroundGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textDisabled.withOpacity(0.1)
      ..strokeWidth = 0.5;

    const spacing = 40.0;
    
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AmbientParticlesPainter extends CustomPainter {
  final double animationValue;
  
  AmbientParticlesPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final random = Random(123);
    
    for (int i = 0; i < 15; i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      
      final offsetX = sin(animationValue * 2 * pi + i * 0.5) * 30;
      final offsetY = cos(animationValue * 2 * pi + i * 0.3) * 20;
      
      final x = baseX + offsetX;
      final y = baseY + offsetY;
      
      final opacity = (sin(animationValue * 2 * pi + i) + 1) * 0.05 + 0.02;
      final particleSize = random.nextDouble() * 2 + 0.5;
      
      paint.color = (i % 3 == 0 
          ? AppColors.xPrimary 
          : i % 3 == 1 
              ? AppColors.oPrimary 
              : AppColors.winAccent)
          .withOpacity(opacity);
      
      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PlayerMarkPainter extends CustomPainter {
  final Player player;
  final double glowIntensity;
  
  PlayerMarkPainter(this.player, this.glowIntensity);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final markSize = size.width * 0.3;
    
    final paint = Paint()
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final color = player == Player.x ? AppColors.xPrimary : AppColors.oPrimary;
    final glowColor = player == Player.x ? AppColors.xGlow : AppColors.oGlow;
    
    paint.color = glowColor.withOpacity(0.3 * glowIntensity);
    paint.strokeWidth = 12;
    paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    
    if (player == Player.x) {
      _drawX(canvas, center, markSize, paint);
    } else {
      _drawO(canvas, center, markSize, paint);
    }
    
    paint.color = color;
    paint.strokeWidth = 6;
    paint.maskFilter = null;
    
    if (player == Player.x) {
      _drawX(canvas, center, markSize, paint);
    } else {
      _drawO(canvas, center, markSize, paint);
    }
    
    paint.color = color.withOpacity(0.8);
    paint.strokeWidth = 3;
    paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    
    if (player == Player.x) {
      _drawX(canvas, center, markSize, paint);
    } else {
      _drawO(canvas, center, markSize, paint);
    }
  }

  void _drawX(Canvas canvas, Offset center, double size, Paint paint) {
    canvas.drawLine(
      Offset(center.dx - size, center.dy - size),
      Offset(center.dx + size, center.dy + size),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx + size, center.dy - size),
      Offset(center.dx - size, center.dy + size),
      paint,
    );
  }

  void _drawO(Canvas canvas, Offset center, double size, Paint paint) {
    canvas.drawCircle(center, size, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}