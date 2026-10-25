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

  testWidgets('AutoForge digital cockpit smoke test', (WidgetTester tester) async {
    // Set widescreen automotive dimensions (1280x720)
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const AutoForgeApp());
    await tester.pumpAndSettle();

    // Verify key automotive labels and status elements are present
    expect(find.text('AutoForge Cockpit'), findsOneWidget);
    expect(find.text('P'), findsOneWidget);
    expect(find.text('km/h'), findsOneWidget);
    expect(find.text('READY'), findsOneWidget);
  });
}
