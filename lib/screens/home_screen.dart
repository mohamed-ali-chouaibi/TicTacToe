import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../game/game_types.dart';
import '../providers/settings_provider.dart';
import '../main.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _streakController;
  late AnimationController _shimmerController;
  late AnimationController _buttonHoverController;
  
  late Animation<double> _streakAnimation;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _buttonHoverAnimation;

  String? _hoveredButton;
  SettingsProvider? _settingsProvider;

  @override
  void initState() {
    super.initState();
    
    _streakController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    _streakAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_streakController);

    _shimmerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));

    _buttonHoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _buttonHoverAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _buttonHoverController,
      curve: Curves.easeOut,
    ));

    _streakController.repeat();
    _shimmerController.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    _settingsProvider = SettingsProviderScope.of(context);
  }

  @override
  void dispose() {
    _streakController.dispose();
    _shimmerController.dispose();
    _buttonHoverController.dispose();
    super.dispose();
  }

  void _onButtonHover(String? buttonId) {
    setState(() {
      _hoveredButton = buttonId;
    });
    
    if (buttonId != null) {
      _settingsProvider?.triggerVibration();
      _buttonHoverController.forward();
    } else {
      _buttonHoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bgPrimary,
              Color(0xFF1E1B4B),
              Color(0xFF312E81),
            ],
          ),
        ),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _streakAnimation,
              builder: (context, child) {
                return CustomPaint(
                  painter: LightStreaksPainter(_streakAnimation.value),
                  size: Size.infinite,
                );
              },
            ),
            
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    
                    AnimatedBuilder(
                      animation: _shimmerAnimation,
                      builder: (context, child) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              margin: const EdgeInsets.only(right: 12),
                              child: CustomPaint(
                                painter: MiniGridPainter(_shimmerAnimation.value),
                              ),
                            ),
                            
                            ShaderMask(
                              shaderCallback: (bounds) {
                                return LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    AppColors.textPrimary,
                                    AppColors.xPrimary.withOpacity(0.8 + _shimmerAnimation.value * 0.2),
                                    AppColors.oPrimary.withOpacity(0.6 + _shimmerAnimation.value * 0.4),
                                    AppColors.textPrimary,
                                  ],
                                  stops: [
                                    0.0,
                                    _shimmerAnimation.value - 0.1,
                                    _shimmerAnimation.value + 0.1,
                                    1.0,
                                  ],
                                ).createShader(bounds);
                              },
                              child: const Text(
                                'TIC TAC TOE',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 3,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    
                    const SizedBox(height: 80),
                    
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildMainButton(
                            'single_player',
                            'Single Player',
                            Icons.smart_toy_outlined,
                            AppColors.xPrimary,
                            AppColors.xGlow,
                            () => _navigateToGame(false),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          _buildMainButton(
                            'two_players',
                            'Two Players',
                            Icons.people_outline,
                            AppColors.oPrimary,
                            AppColors.oGlow,
                            () => _navigateToGame(true),
                          ),
                          
                          const SizedBox(height: 60),
                          
                          Row(
                            children: [
                              Expanded(
                                child: _buildSecondaryButton(
                                  'settings',
                                  'Settings',
                                  Icons.settings_outlined,
                                  _navigateToSettings,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildSecondaryButton(
                                  'how_to_play',
                                  'How to Play',
                                  Icons.help_outline,
                                  () => _showComingSoon('How to Play'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainButton(
    String id,
    String text,
    IconData icon,
    Color primaryColor,
    Color glowColor,
    VoidCallback onPressed,
  ) {
    final isHovered = _hoveredButton == id;
    
    return AnimatedBuilder(
      animation: _buttonHoverAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: isHovered ? _buttonHoverAnimation.value : 1.0,
          child: GestureDetector(
            onTapDown: (_) => _onButtonHover(id),
            onTapUp: (_) => _onButtonHover(null),
            onTapCancel: () => _onButtonHover(null),
            child: Container(
              width: double.infinity,
              height: 70,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: primaryColor.withOpacity(0.6),
                  width: 2,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.glassOverlay(opacity: 0.1),
                    AppColors.glassOverlay(opacity: 0.05),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(isHovered ? 0.4 : 0.2),
                    blurRadius: isHovered ? 25 : 15,
                    spreadRadius: isHovered ? 3 : 1,
                  ),
                  BoxShadow(
                    color: glowColor.withOpacity(isHovered ? 0.3 : 0.1),
                    blurRadius: isHovered ? 35 : 20,
                    spreadRadius: isHovered ? 5 : 2,
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      color: primaryColor,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      text,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSecondaryButton(
    String id,
    String text,
    IconData icon,
    VoidCallback onPressed,
  ) {
    final isHovered = _hoveredButton == id;
    
    return AnimatedBuilder(
      animation: _buttonHoverAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: isHovered ? _buttonHoverAnimation.value : 1.0,
          child: GestureDetector(
            onTapDown: (_) => _onButtonHover(id),
            onTapUp: (_) => _onButtonHover(null),
            onTapCancel: () => _onButtonHover(null),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.textSecondary.withOpacity(isHovered ? 0.8 : 0.4),
                  width: 1.5,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.glassOverlay(opacity: isHovered ? 0.15 : 0.08),
                    AppColors.glassOverlay(opacity: isHovered ? 0.1 : 0.04),
                  ],
                ),
                boxShadow: isHovered ? [
                  BoxShadow(
                    color: AppColors.textSecondary.withOpacity(0.2),
                    blurRadius: 15,
                    spreadRadius: 1,
                  ),
                ] : null,
              ),
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      text,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _navigateToGame(bool isTwoPlayer) {
    _settingsProvider?.playSound();
    _settingsProvider?.triggerVibration();
    
    final settingsProvider = SettingsProviderScope.of(context);
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SettingsProviderScope(
              provider: settingsProvider,
              child: GameScreen(
                isSinglePlayer: !isTwoPlayer,
                humanPlayer: Player.x,
              ),
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  void _navigateToSettings() {
    _settingsProvider?.playSound();
    _settingsProvider?.triggerVibration();
    
    final settingsProvider = SettingsProviderScope.of(context);
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SettingsProviderScope(
              provider: settingsProvider,
              child: const SettingsScreen(),
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        backgroundColor: AppColors.bgSecondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

class LightStreaksPainter extends CustomPainter {
  final double animationValue;
  
  LightStreaksPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    final streakCount = 5;
    
    for (int i = 0; i < streakCount; i++) {
      final progress = (animationValue + i * 0.2) % 1.0;
      final opacity = sin(progress * pi) * 0.1;
      
      final startX = -100 + progress * (size.width + 200);
      final startY = i * (size.height / streakCount) - 50;
      
      paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          (i % 2 == 0 ? AppColors.xPrimary : AppColors.oPrimary)
              .withOpacity(opacity),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(startX, startY, 200, 100));
      
      final path = Path()
        ..moveTo(startX, startY)
        ..lineTo(startX + 150, startY)
        ..lineTo(startX + 200, startY + 100)
        ..lineTo(startX + 50, startY + 100)
        ..close();
      
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MiniGridPainter extends CustomPainter {
  final double shimmerValue;
  
  MiniGridPainter(this.shimmerValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final gridSize = size.width * 0.8;
    final cellSize = gridSize / 3;
    final offset = Offset(
      (size.width - gridSize) / 2,
      (size.height - gridSize) / 2,
    );

    final opacity = 0.6 + shimmerValue * 0.4;
    paint.color = AppColors.textSecondary.withOpacity(opacity);
    
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(offset.dx + i * cellSize, offset.dy),
        Offset(offset.dx + i * cellSize, offset.dy + gridSize),
        paint,
      );
      
      canvas.drawLine(
        Offset(offset.dx, offset.dy + i * cellSize),
        Offset(offset.dx + gridSize, offset.dy + i * cellSize),
        paint,
      );
    }

    paint.strokeWidth = 1.5;
    
    paint.color = AppColors.xPrimary.withOpacity(opacity);
    final xCenter = Offset(
      offset.dx + cellSize * 0.5,
      offset.dy + cellSize * 0.5,
    );
    final xSize = cellSize * 0.25;
    
    canvas.drawLine(
      Offset(xCenter.dx - xSize, xCenter.dy - xSize),
      Offset(xCenter.dx + xSize, xCenter.dy + xSize),
      paint,
    );
    canvas.drawLine(
      Offset(xCenter.dx + xSize, xCenter.dy - xSize),
      Offset(xCenter.dx - xSize, xCenter.dy + xSize),
      paint,
    );

    paint.color = AppColors.oPrimary.withOpacity(opacity);
    canvas.drawCircle(
      Offset(offset.dx + cellSize * 1.5, offset.dy + cellSize * 1.5),
      cellSize * 0.25,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}