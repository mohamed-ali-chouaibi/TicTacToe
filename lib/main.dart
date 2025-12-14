import 'package:flutter/material.dart';
import 'providers/settings_provider.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final settingsProvider = SettingsProvider();
  await settingsProvider.init();
  
  runApp(TacTacTorApp(settingsProvider: settingsProvider));
}

class TacTacTorApp extends StatelessWidget {
  final SettingsProvider settingsProvider;
  
  const TacTacTorApp({super.key, required this.settingsProvider});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsProvider,
      builder: (context, child) {
        return MaterialApp(
          title: 'Neon XO',
          theme: settingsProvider.currentTheme,
          home: SettingsProviderScope(
            provider: settingsProvider,
            child: const SplashScreen(),
          ),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class SettingsProviderScope extends InheritedWidget {
  final SettingsProvider provider;

  const SettingsProviderScope({
    super.key,
    required this.provider,
    required super.child,
  });

  static SettingsProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsProviderScope>();
    assert(scope != null, 'No SettingsProviderScope found in context');
    return scope!.provider;
  }

  @override
  bool updateShouldNotify(SettingsProviderScope oldWidget) {
    return provider != oldWidget.provider;
  }
}


