import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../screens/home_screen.dart';
import '../main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _glowController;
  late AnimationController _particleController;
  
  late Animation<double> _logoScale;
  late Animation<double> _glowIntensity;
  late Animation<double> _particleAnimation;

  @override
  void initState() {
    super.initState();
    
    _logoController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _logoScale = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeInOut,
    ));

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _glowIntensity = Tween<double>(
      begin: 0.3,
      end: 0.8,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));

    _particleController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );
    _particleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_particleController);

    _logoController.repeat(reverse: true);
    _glowController.repeat(reverse: true);
    _particleController.repeat();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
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
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _glowController.dispose();
    _particleController.dispose();
    super.dispose();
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
              animation: _particleAnimation,
              builder: (context, child) {
                return CustomPaint(
                  painter: ParticlePainter(_particleAnimation.value),
                  size: Size.infinite,
                );
              },
            ),
            
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _glowIntensity,
                        builder: (context, child) {
                          return Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.glassOverlay(opacity: 0.1),
                              border: Border.all(
                                color: AppColors.glassOverlay(opacity: 0.2),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.xPrimary.withOpacity(_glowIntensity.value * 0.4),
                                  blurRadius: 40,
                                  spreadRadius: 8,
                                ),
                                BoxShadow(
                                  color: AppColors.oPrimary.withOpacity(_glowIntensity.value * 0.3),
                                  blurRadius: 50,
                                  spreadRadius: 12,
                                ),
                                BoxShadow(
                                  color: AppColors.xPrimary.withOpacity(_glowIntensity.value * 0.2),
                                  blurRadius: 60,
                                  spreadRadius: 15,
                                ),
                                BoxShadow(
                                  color: AppColors.oPrimary.withOpacity(_glowIntensity.value * 0.15),
                                  blurRadius: 80,
                                  spreadRadius: 20,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      
                      AnimatedBuilder(
                        animation: Listenable.merge([_logoScale, _glowIntensity]),
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _logoScale.value,
                            child: Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.xPrimary.withOpacity(_glowIntensity.value * 0.5),
                                    blurRadius: 25,
                                    spreadRadius: 3,
                                  ),
                                  BoxShadow(
                                    color: AppColors.oPrimary.withOpacity(_glowIntensity.value * 0.4),
                                    blurRadius: 35,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: CustomPaint(
                                painter: LogoPainter(_glowIntensity.value),
                                size: const Size(180, 180),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  AnimatedBuilder(
                    animation: _glowIntensity,
                    builder: (context, child) {
                      return Text(
                        'NEON XO',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                          color: AppColors.textPrimary,
                          shadows: [
                            Shadow(
                              color: AppColors.xPrimary.withOpacity(_glowIntensity.value),
                              blurRadius: 15,
                              offset: const Offset(0, 0),
                            ),
                            Shadow(
                              color: AppColors.oPrimary.withOpacity(_glowIntensity.value * 0.5),
                              blurRadius: 20,
                              offset: const Offset(0, 0),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Text(
                    'TIC TAC TOE',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 2,
                      color: AppColors.textSecondary.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LogoPainter extends CustomPainter {
  final double glowIntensity;
  
  LogoPainter(this.glowIntensity);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final gridSize = size.width * 0.7;
    final cellSize = gridSize / 3;
    final gridOffset = Offset(
      center.dx - gridSize / 2,
      center.dy - gridSize / 2,
    );

    paint.color = AppColors.textSecondary.withOpacity(0.6 + glowIntensity * 0.2);
    paint.strokeWidth = 2;
    
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(gridOffset.dx + i * cellSize, gridOffset.dy),
        Offset(gridOffset.dx + i * cellSize, gridOffset.dy + gridSize),
        paint,
      );
    }
    
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(gridOffset.dx, gridOffset.dy + i * cellSize),
        Offset(gridOffset.dx + gridSize, gridOffset.dy + i * cellSize),
        paint,
      );
    }

    final markSize = cellSize * 0.3;
    
    final xCell = Offset(
      gridOffset.dx + cellSize * 0.5,
      gridOffset.dy + cellSize * 0.5,
    );
    
    paint.color = AppColors.xPrimary.withOpacity(0.9 + glowIntensity * 0.1);
    paint.strokeWidth = 3.5;
    
    canvas.drawLine(
      Offset(xCell.dx - markSize, xCell.dy - markSize),
      Offset(xCell.dx + markSize, xCell.dy + markSize),
      paint,
    );
    canvas.drawLine(
      Offset(xCell.dx + markSize, xCell.dy - markSize),
      Offset(xCell.dx - markSize, xCell.dy + markSize),
      paint,
    );

    final oCell = Offset(
      gridOffset.dx + cellSize * 1.5,
      gridOffset.dy + cellSize * 1.5,
    );
    
    paint.color = AppColors.oPrimary.withOpacity(0.8 + glowIntensity * 0.2);
    paint.strokeWidth = 3.5;
    
    canvas.drawCircle(
      oCell,
      markSize * 0.85,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ParticlePainter extends CustomPainter {
  final double animationValue;
  
  ParticlePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final random = Random(42);
    
    for (int i = 0; i < 20; i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      
      final offsetX = sin(animationValue * 2 * pi + i) * 20;
      final offsetY = cos(animationValue * 2 * pi + i * 0.7) * 30;
      
      final x = baseX + offsetX;
      final y = baseY + offsetY;
      
      final opacity = (sin(animationValue * 2 * pi + i * 0.5) + 1) * 0.1 + 0.05;
      final particleSize = random.nextDouble() * 3 + 1;
      
      paint.color = (i % 2 == 0 ? AppColors.xPrimary : AppColors.oPrimary)
          .withOpacity(opacity);
      
      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}