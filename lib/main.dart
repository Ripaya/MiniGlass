import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/theme.dart';
import 'state/app_store.dart';
import 'state/models.dart';
import 'ui/root_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Draw the first Flutter frame immediately. Storage and platform chrome are
  // best-effort and must never leave the user staring at the black native
  // launch window while a plugin channel is still starting up.
  final store = AppStore.bootstrap();
  runApp(MiniGlassApp(store: store));

  unawaited(
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
  );
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
}

class MiniGlassApp extends StatelessWidget {
  const MiniGlassApp({super.key, required this.store});

  final AppStore store;

  ThemeMode _themeMode(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.system => ThemeMode.system,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final settings = store.settings;
        return MaterialApp(
          title: 'MiniGlass',
          debugShowCheckedModeBanner: false,
          themeMode: _themeMode(settings.themeMode),
          theme: AppTheme.build(
            PixelPalette.resolve(settings, Brightness.light),
          ),
          darkTheme: AppTheme.build(
            PixelPalette.resolve(settings, Brightness.dark),
          ),
          builder: (context, child) {
            final palette =
                Theme.of(context).extension<PixelPalette>() ?? _fallback;
            final overlay =
                (palette.isDark
                        ? SystemUiOverlayStyle.light
                        : SystemUiOverlayStyle.dark)
                    .copyWith(
                      statusBarColor: Colors.transparent,
                      statusBarIconBrightness: palette.isDark
                          ? Brightness.light
                          : Brightness.dark,
                      statusBarBrightness: palette.isDark
                          ? Brightness.dark
                          : Brightness.light,
                      systemNavigationBarColor: palette.bg,
                      systemNavigationBarIconBrightness: palette.isDark
                          ? Brightness.light
                          : Brightness.dark,
                      systemNavigationBarDividerColor: Colors.transparent,
                      systemNavigationBarContrastEnforced: false,
                      systemStatusBarContrastEnforced: false,
                    );
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlay,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: SplashGate(store: store),
        );
      },
    );
  }

  static final PixelPalette _fallback = PixelPalette.resolve(
    const AppSettings(),
    Brightness.dark,
  );
}
