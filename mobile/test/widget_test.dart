import 'package:barbergo/dev_preview/screen_registry.dart';
import 'package:barbergo/main.dart';
import 'package:barbergo/routing/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('BarberGo boots on Splash and renders UI Explorer on 360x800', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const BarberGoApp());
    await tester.pump();

    expect(find.text('BarberGo'), findsOneWidget);
    expect(find.text('معاينة الشاشات'), findsOneWidget);

    // الانتظار حتى ينتهي مؤقت شاشة البداية (1.8 ثانية)
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // فتح فهرس الشاشات من الزر العائم
    await tester.tap(find.text('معاينة الشاشات'));
    await tester.pumpAndSettle();
    expect(find.text('فهرس الشاشات (UI Explorer)'), findsOneWidget);
  });

  testWidgets('All 83 registered screens render without errors on 360x800', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    expect(kAllAppScreens.length, 83);

    for (final ScreenRegistryEntry entry in kAllAppScreens) {
      if (entry.route == AppRoutes.splash) continue;
      await tester.pumpWidget(
        BarberGoApp(key: ValueKey<String>(entry.route), initialRoute: entry.route),
      );
      await tester.pump(const Duration(milliseconds: 120));
      final Object? exception = tester.takeException();
      expect(
        exception,
        isNull,
        reason: 'Route ${entry.route} (${entry.filePath}) threw: $exception',
      );
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
