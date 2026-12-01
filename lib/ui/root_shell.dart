import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../state/app_store.dart';
import 'glass_screen.dart';
import 'nav_bar.dart';
import 'pixel_kit.dart';
import 'settings_screen.dart';
import 'splash_screen.dart';
import 'stats_screen.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.store});

  final AppStore store;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RootShell(store: widget.store),
        if (!_splashDone)
          Positioned.fill(
            child: SplashScreen(
              onFinished: () {
                if (mounted) setState(() => _splashDone = true);
              },
            ),
          ),
      ],
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key, required this.store});

  final AppStore store;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.store.timer.syncNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != 0) {
          setState(() => _index = 0);
        }
      },
      child: Scaffold(
        backgroundColor: p.bg,
        resizeToAvoidBottomInset: false,
        body: PixelBackground(
          palette: p,
          child: Stack(
            fit: StackFit.expand,
            children: [
              IndexedStack(
                index: _index,
                children: [
                  GlassScreen(store: widget.store),
                  StatsScreen(store: widget.store),
                  SettingsScreen(store: widget.store),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: bottomInset + 12,
                child: Center(
                  child: PixelNavBar(
                    index: _index,
                    palette: p,
                    onChanged: (index) {
                      if (index != _index) setState(() => _index = index);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
