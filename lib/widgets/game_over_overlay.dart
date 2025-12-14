import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../game/game_types.dart';

class GameOverOverlay extends StatefulWidget {
  final GameState gameState;
  final List<List<Player?>> board;
  final VoidCallback onPlayAgain;
  final VoidCallback onMainMenu;
  final bool isSinglePlayer;
  final Player humanPlayer;

  const GameOverOverlay({
    super.key,
    required this.gameState,
    required this.board,
    required this.onPlayAgain,
    required this.onMainMenu,
    required this.isSinglePlayer,
    required this.humanPlayer,
  });

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay>
    with TickerProviderStateMixin {
  late AnimationController _overlayController;
  late AnimationController _popupController;
  late AnimationController _celebrationController;
  late AnimationController _buttonGlowController;
  
  late Animation<double> _overlayOpacity;
  late Animation<double> _popupScale;
  late Animation<double> _popupOpacity;
  late Animation<double> _celebrationAnimation;
  late Animation<double> _buttonGlow;

  @override
  void initState() {
    super.initState();
    
    _overlayController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _overlayOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _overlayController,
      curve: Curves.easeOut,
    ));

    _popupController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _popupScale = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _popupController,
      curve: Curves.elasticOut,
    ));
    _popupOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _popupController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    ));

    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _celebrationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.easeOut,
    ));

    _buttonGlowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _buttonGlow = Tween<double>(
      begin: 0.6,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _buttonGlowController,
      curve: Curves.easeInOut,
    ));
    _overlayController.forward();
    Future.delayed(const Duration(milliseconds: 100), () {
      _popupController.forward();
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      _celebrationController.forward();
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      _buttonGlowController.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _overlayController.dispose();
    _popupController.dispose();
    _celebrationController.dispose();
    _buttonGlowController.dispose();
    super.dispose();
  }

  String _getResultText() {
    switch (widget.gameState) {
      case GameState.xWins:
        if (widget.isSinglePlayer) {
          return widget.humanPlayer == Player.x ? "You Win!" : "AI Wins!";
        } else {
          return "Player X Wins!";
        }
      case GameState.oWins:
        if (widget.isSinglePlayer) {
          return widget.humanPlayer == Player.o ? "You Win!" : "AI Wins!";
        } else {
          return "Player O Wins!";
        }
      case GameState.draw:
        return "It's a Draw!";
      case GameState.playing:
        return "";
    }
  }

  IconData _getResultIcon() {
    switch (widget.gameState) {
      case GameState.xWins:
      case GameState.oWins:
        return Icons.emoji_events_outlined;
      case GameState.draw:
        return Icons.handshake_outlined;
      case GameState.playing:
        return Icons.help_outline;
    }
  }

  Color _getResultColor() {
    switch (widget.gameState) {
      case GameState.xWins:
        return AppColors.xPrimary;
      case GameState.oWins:
        return AppColors.oPrimary;
      case GameState.draw:
        return AppColors.drawAccent;
      case GameState.playing:
        return AppColors.textPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _overlayOpacity,
        _popupScale,
        _popupOpacity,
        _celebrationAnimation,
        _buttonGlow,
      ]),
      builder: (context, child) {
        return Opacity(
          opacity: _overlayOpacity.value,
          child: Container(
            color: Colors.black.withOpacity(0.7),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 5.0 * _overlayOpacity.value,
                sigmaY: 5.0 * _overlayOpacity.value,
              ),
              child: Stack(
                children: [
                  if (widget.gameState != GameState.draw)
                    CustomPaint(
                      painter: CelebrationParticlesPainter(
                        _celebrationAnimation.value,
                        _getResultColor(),
                      ),
                      size: Size.infinite,
                    ),
                  
                  Center(
                    child: Transform.scale(
                      scale: _popupScale.value,
                      child: Opacity(
                        opacity: _popupOpacity.value,
                        child: Container(
                          width: 320,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: AppColors.glassOverlay(opacity: 0.15),
                            border: Border.all(
                              color: _getResultColor().withOpacity(0.6),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _getResultColor().withOpacity(0.4),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _getResultColor().withOpacity(0.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _getResultColor().withOpacity(0.4),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _getResultIcon(),
                                  size: 40,
                                  color: _getResultColor(),
                                ),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              Text(
                                _getResultText(),
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                  shadows: [
                                    Shadow(
                                      color: _getResultColor().withOpacity(0.8),
                                      blurRadius: 15,
                                      offset: const Offset(0, 0),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              
                              const SizedBox(height: 24),
                              
                              Align(
                                alignment: Alignment.center,
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: AppColors.glassOverlay(opacity: 0.1),
                                    border: Border.all(
                                      color: AppColors.glassOverlay(opacity: 0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: GridView.builder(
                                    physics: const NeverScrollableScrollPhysics(),
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 2,
                                      mainAxisSpacing: 2,
                                    ),
                                    itemCount: 9,
                                    itemBuilder: (context, index) {
                                      final row = index ~/ 3;
                                      final col = index % 3;
                                      final player = widget.board[row][col];
                                      
                                      return Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(4),
                                          color: AppColors.glassOverlay(opacity: 0.05),
                                          border: Border.all(
                                            color: player == null 
                                                ? AppColors.glassOverlay(opacity: 0.2)
                                                : (player == Player.x ? AppColors.xPrimary : AppColors.oPrimary)
                                                    .withOpacity(0.6),
                                            width: 1,
                                          ),
                                        ),
                                        child: player != null
                                            ? CustomPaint(
                                                painter: MiniPlayerMarkPainter(player),
                                                size: Size.infinite,
                                              )
                                            : null,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: 32),
                              
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 130,
                                    child: Container(
                                      height: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            _getResultColor(),
                                            _getResultColor().withOpacity(0.8),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _getResultColor().withOpacity(
                                              0.3 * _buttonGlow.value,
                                            ),
                                            blurRadius: 15 * _buttonGlow.value,
                                            spreadRadius: 2 * _buttonGlow.value,
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton(
                                        onPressed: widget.onPlayAgain,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: const Text(
                                          'PLAY AGAIN',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  
                                  const SizedBox(width: 12),
                                  
                                  SizedBox(
                                    width: 130,
                                    child: Container(
                                      height: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.textSecondary.withOpacity(
                                            0.6 * _buttonGlow.value,
                                          ),
                                          width: 2,
                                        ),
                                        color: AppColors.glassOverlay(opacity: 0.1),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.textSecondary.withOpacity(
                                              0.2 * _buttonGlow.value,
                                            ),
                                            blurRadius: 10 * _buttonGlow.value,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton(
                                        onPressed: widget.onMainMenu,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: Text(
                                          'MENU',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class CelebrationParticlesPainter extends CustomPainter {
  final double animationValue;
  final Color color;
  
  CelebrationParticlesPainter(this.animationValue, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final random = Random(456);
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    
    for (int i = 0; i < 30; i++) {
      final angle = (i / 30) * 2 * pi;
      final distance = animationValue * 200 * (0.5 + random.nextDouble() * 0.5);
      final x = centerX + cos(angle) * distance;
      final y = centerY + sin(angle) * distance - animationValue * 100;
      
      final opacity = (1 - animationValue) * (0.3 + random.nextDouble() * 0.4);
      final particleSize = (1 - animationValue) * (2 + random.nextDouble() * 4);
      
      if (opacity > 0 && particleSize > 0) {
        paint.color = color.withOpacity(opacity);
        canvas.drawCircle(Offset(x, y), particleSize, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MiniPlayerMarkPainter extends CustomPainter {
  final Player player;
  
  MiniPlayerMarkPainter(this.player);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final markSize = size.width * 0.25;
    
    final paint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final color = player == Player.x ? AppColors.xPrimary : AppColors.oPrimary;
    paint.color = color.withOpacity(0.8);
    
    if (player == Player.x) {
      canvas.drawLine(
        Offset(center.dx - markSize, center.dy - markSize),
        Offset(center.dx + markSize, center.dy + markSize),
        paint,
      );
      canvas.drawLine(
        Offset(center.dx + markSize, center.dy - markSize),
        Offset(center.dx - markSize, center.dy + markSize),
        paint,
      );
    } else {
      canvas.drawCircle(center, markSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}