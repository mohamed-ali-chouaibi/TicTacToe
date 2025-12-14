import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../providers/settings_provider.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _backgroundController;
  late AnimationController _shimmerController;
  late AnimationController _cardHoverController;
  
  late Animation<double> _backgroundAnimation;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _cardHoverAnimation;

  SettingsProvider? _settingsProvider;
  String? _hoveredCard;

  @override
  void initState() {
    super.initState();
    
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    _backgroundAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_backgroundController);

    _shimmerController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));

    _cardHoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _cardHoverAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _cardHoverController,
      curve: Curves.easeOut,
    ));

    _backgroundController.repeat();
    _shimmerController.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    _settingsProvider = SettingsProviderScope.of(context);
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _shimmerController.dispose();
    _cardHoverController.dispose();
    super.dispose();
  }

  void _onCardHover(String? cardId) {
    setState(() {
      _hoveredCard = cardId;
    });
    
    if (cardId != null) {
      _cardHoverController.forward();
    } else {
      _cardHoverController.reverse();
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
              animation: _backgroundAnimation,
              builder: (context, child) {
                return CustomPaint(
                  painter: BackgroundWavesPainter(_backgroundAnimation.value),
                  size: Size.infinite,
                );
              },
            ),
            
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.glassOverlay(opacity: 0.1),
                              border: Border.all(
                                color: AppColors.xPrimary.withOpacity(0.3),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.xPrimary.withOpacity(0.2),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              color: AppColors.xPrimary,
                              size: 20,
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 16),
                        
                        Expanded(
                          child: AnimatedBuilder(
                            animation: _shimmerAnimation,
                            builder: (context, child) {
                              return ShaderMask(
                                shaderCallback: (bounds) {
                                  return LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      AppColors.textPrimary,
                                      AppColors.xPrimary.withOpacity(0.7 + _shimmerAnimation.value * 0.3),
                                      AppColors.oPrimary.withOpacity(0.5 + _shimmerAnimation.value * 0.5),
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
                                  'Settings',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          
                          _settingsProvider != null ? ListenableBuilder(
                            listenable: _settingsProvider!,
                            builder: (context, child) {
                              return _buildSettingCard(
                                'theme',
                                Icons.palette_outlined,
                                'Theme',
                                _settingsProvider!.isDarkTheme ? 'Dark' : 'Light',
                                _settingsProvider!.isDarkTheme,
                                (value) async {
                                  _settingsProvider?.triggerVibration();
                                  _settingsProvider?.playSound();
                                  await _settingsProvider?.setDarkTheme(value);
                                },
                                AppColors.xPrimary,
                              );
                            },
                          ) : const SizedBox(),
                          
                          const SizedBox(height: 16),
                          
                          _settingsProvider != null ? ListenableBuilder(
                            listenable: _settingsProvider!,
                            builder: (context, child) {
                              return _buildSettingCard(
                                'sound',
                                Icons.volume_up_outlined,
                                'Sound Effects',
                                _settingsProvider!.soundEffects ? 'On' : 'Off',
                                _settingsProvider!.soundEffects,
                                (value) async {
                                  _settingsProvider?.triggerVibration();
                                  await _settingsProvider?.setSoundEffects(value);
                                  if (value) _settingsProvider?.playSound();
                                },
                                AppColors.oPrimary,
                              );
                            },
                          ) : const SizedBox(),
                          
                          const SizedBox(height: 16),
                          
                          _settingsProvider != null ? ListenableBuilder(
                            listenable: _settingsProvider!,
                            builder: (context, child) {
                              return _buildSettingCard(
                                'vibration',
                                Icons.vibration_outlined,
                                'Vibration',
                                _settingsProvider!.vibration ? 'On' : 'Off',
                                _settingsProvider!.vibration,
                                (value) async {
                                  if (value) _settingsProvider?.triggerVibration();
                                  await _settingsProvider?.setVibration(value);
                                },
                                AppColors.winAccent,
                              );
                            },
                          ) : const SizedBox(),
                        ],
                      ),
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

  Widget _buildSettingCard(
    String id,
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    Color accentColor,
  ) {
    final isHovered = _hoveredCard == id;
    
    return AnimatedBuilder(
      animation: _cardHoverAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: isHovered ? _cardHoverAnimation.value : 1.0,
          child: GestureDetector(
            onTapDown: (_) => _onCardHover(id),
            onTapUp: (_) => _onCardHover(null),
            onTapCancel: () => _onCardHover(null),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppColors.glassOverlay(opacity: 0.1),
                border: Border.all(
                  color: AppColors.glassOverlay(opacity: isHovered ? 0.4 : 0.2),
                  width: 1,
                ),
                boxShadow: [
                  if (isHovered)
                    BoxShadow(
                      color: accentColor.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withOpacity(0.15),
                      border: Border.all(
                        color: accentColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: accentColor,
                      size: 24,
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  NeonToggleSwitch(
                    value: value,
                    onChanged: onChanged,
                    activeColor: accentColor,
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

class NeonToggleSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  const NeonToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.activeColor,
  });

  @override
  State<NeonToggleSwitch> createState() => _NeonToggleSwitchState();
}

class _NeonToggleSwitchState extends State<NeonToggleSwitch>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _thumbPosition;
  late Animation<Color?> _trackColor;
  late Animation<double> _glowIntensity;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _thumbPosition = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _trackColor = ColorTween(
      begin: AppColors.textDisabled,
      end: widget.activeColor,
    ).animate(_controller);

    _glowIntensity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    if (widget.value) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(NeonToggleSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      if (widget.value) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onChanged(!widget.value),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: 56,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: _trackColor.value?.withOpacity(0.3) ?? 
                     AppColors.textDisabled.withOpacity(0.3),
              border: Border.all(
                color: _trackColor.value?.withOpacity(0.6) ?? 
                       AppColors.textDisabled.withOpacity(0.6),
                width: 1,
              ),
              boxShadow: widget.value ? [
                BoxShadow(
                  color: widget.activeColor.withOpacity(0.3 * _glowIntensity.value),
                  blurRadius: 10 * _glowIntensity.value,
                  spreadRadius: 1,
                ),
              ] : null,
            ),
            child: Stack(
              children: [
                if (widget.value)
                  Positioned(
                    left: 4 + (_thumbPosition.value * 20),
                    top: 4,
                    child: Container(
                      width: 24 - (_thumbPosition.value * 8),
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.activeColor.withOpacity(0.2 * _glowIntensity.value),
                        boxShadow: [
                          BoxShadow(
                            color: widget.activeColor.withOpacity(0.4 * _glowIntensity.value),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  left: 4 + (_thumbPosition.value * 20),
                  top: 4,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.value ? widget.activeColor : AppColors.textSecondary,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                        if (widget.value)
                          BoxShadow(
                            color: widget.activeColor.withOpacity(0.6 * _glowIntensity.value),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class BackgroundWavesPainter extends CustomPainter {
  final double animationValue;
  
  BackgroundWavesPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    for (int i = 0; i < 3; i++) {
      final waveOffset = animationValue * 2 * pi + i * pi / 3;
      final amplitude = 30.0;
      final frequency = 0.02;
      
      final path = Path();
      path.moveTo(0, size.height / 2);
      
      for (double x = 0; x <= size.width; x += 5) {
        final y = size.height / 2 + 
                  amplitude * sin(frequency * x + waveOffset) +
                  amplitude * 0.5 * sin(frequency * x * 2 + waveOffset * 1.5);
        path.lineTo(x, y);
      }
      
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
      
      paint.color = (i % 2 == 0 ? AppColors.xPrimary : AppColors.oPrimary)
          .withOpacity(0.03);
      
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}