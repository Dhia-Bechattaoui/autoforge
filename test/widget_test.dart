import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appforge/appforge.dart';
import 'package:autoforge/core/services/telemetry_controller.dart';
import 'package:autoforge/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await AppStorage.init(container: 'default');
    await AppStorage.init(container: 'autoforge_car');
    AppLocator.instance.reset(clearPermanent: true);
    AppLocator.instance.put(TelemetryController(), permanent: true);
  });

  testWidgets('AutoForge left rail & dashboard launcher smoke test', (WidgetTester tester) async {
    // Set widescreen automotive dimensions (1280x720)
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const AutoForgeApp());
    await tester.pumpAndSettle();

    // 1. Verify Left System Rail elements
    expect(find.text('5G'), findsOneWidget);
    expect(find.text('READY'), findsOneWidget);
    expect(find.text('km/h'), findsAtLeast(1));

    // 2. Verify Multi-App Dashboard View
    expect(find.text('AutoForge • Multi-App Dashboard'), findsOneWidget);

    // 3. Tap Layout Switcher (bottom left rail) to toggle into Legacy App Grid
    await tester.tap(find.byIcon(Icons.apps_rounded));
    await tester.pumpAndSettle();

    // Verify Legacy App Grid is now active with all car apps
    expect(find.text('AutoForge • Application Drawer'), findsOneWidget);
    expect(find.text('Navigation'), findsOneWidget);
    expect(find.text('Media Player'), findsOneWidget);
    expect(find.text('Digital Cluster'), findsOneWidget);
    expect(find.text('Vehicle Body'), findsOneWidget);
    expect(find.text('OBD-II Telemetry'), findsOneWidget);
    expect(find.text('Radio & Tuner'), findsOneWidget);
    expect(find.text('Theater'), findsOneWidget);
    expect(find.text('Web Browser'), findsOneWidget);
    expect(find.text('USB Drive'), findsOneWidget);

    // 4. Tap Radio & Tuner app
    await tester.tap(find.text('Radio & Tuner'));
    await tester.pumpAndSettle();
    expect(find.text('AutoForge • FM & DAB+ Radio Tuner'), findsOneWidget);
    expect(find.text('BBC World Service'), findsAtLeast(1));

    // 5. Tap Map icon on the left rail to return directly to Dashboard
    await tester.tap(find.byIcon(Icons.map_rounded));
    await tester.pumpAndSettle();
    expect(find.text('AutoForge • Multi-App Dashboard'), findsOneWidget);
  });
}
