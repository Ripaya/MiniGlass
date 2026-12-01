import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glass/main.dart';
import 'package:glass/state/app_store.dart';
import 'package:glass/ui/glass_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app opens on the glass screen without layout exceptions',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = await AppStore.create();
    addTearDown(store.dispose);

    await tester.pumpWidget(MiniGlassApp(store: store));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.byType(GlassScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
