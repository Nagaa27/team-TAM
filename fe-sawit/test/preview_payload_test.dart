import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_palm_oil/core/constants/analysis_scenario.dart';
import 'package:smart_palm_oil/core/constants/app_constants.dart';
import 'package:smart_palm_oil/core/theme/app_theme.dart';
import 'package:smart_palm_oil/features/inspection/models/demo_analyze_request.dart';
import 'package:smart_palm_oil/features/inspection/presentation/preview_payload_view.dart';

DemoAnalyzeRequest buildRequest({
  AnalysisScenario scenario = AnalysisScenario.ganodermaRisk,
}) {
  return DemoAnalyzeRequest.create(
    deviceId: 'UNOQ-DEMO-001',
    blockId: 'BLK-A01',
    treeNumber: 142,
    scenario: scenario,
  );
}

Widget wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );
}

Widget preview({
  required DemoAnalyzeRequest request,
  String? errorMessage,
  bool isBusy = false,
  VoidCallback? onSend,
  VoidCallback? onEditData,
  VoidCallback? onLocalFallback,
}) {
  return wrap(
    PreviewPayloadView(
      request: request,
      errorMessage: errorMessage,
      isBusy: isBusy,
      onSend: onSend ?? () {},
      onEditData: onEditData ?? () {},
      onLocalFallback: onLocalFallback ?? () {},
    ),
  );
}

/// Tall surface so the whole scrollable screen is built: off-screen ListView
/// children are not built, and finders only see built widgets.
Future<void> pumpPreview(
  WidgetTester tester,
  Widget widget, {
  Size size = const Size(390, 2000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(widget);
}

void main() {
  testWidgets('shows brand, inspection data, and telemetry of the scenario', (
    tester,
  ) async {
    await pumpPreview(tester, preview(request: buildRequest()));

    expect(find.text(AppConstants.brandName), findsOneWidget);
    expect(find.text('Preview Payload'), findsOneWidget);
    expect(find.text(AppConstants.demoLabel), findsOneWidget);
    expect(find.text('BLK-A01'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);
    expect(find.text('NDVI'), findsOneWidget);
    expect(find.text('745.2'), findsOneWidget);
    expect(find.text('Humidity'), findsOneWidget);
    expect(
      find.text(
        'Nilai telemetry adalah data contoh demo, bukan pembacaan sensor aktual.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('telemetry values follow the selected scenario', (tester) async {
    await pumpPreview(
      tester,
      preview(request: buildRequest(scenario: AnalysisScenario.healthy)),
    );

    expect(find.text('0.72'), findsOneWidget);
    expect(find.text('120.5'), findsOneWidget);
    expect(find.text('745.2'), findsNothing);
  });

  testWidgets('sensor fault shows n/a, never zero', (tester) async {
    await pumpPreview(
      tester,
      preview(request: buildRequest(scenario: AnalysisScenario.sensorFault)),
    );

    expect(find.text('n/a'), findsNWidgets(7));
    expect(find.text('0'), findsNothing);
  });

  testWidgets('JSON accordion opens and closes', (tester) async {
    await pumpPreview(tester, preview(request: buildRequest()));

    expect(find.byType(SelectableText), findsNothing);

    await tester.tap(find.text('BUKA'));
    await tester.pump();

    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.text('TUTUP'), findsOneWidget);

    await tester.tap(find.text('TUTUP'));
    await tester.pump();

    expect(find.byType(SelectableText), findsNothing);
    expect(find.text('BUKA'), findsOneWidget);
  });

  testWidgets('SALIN copies the actual payload and shows feedback', (
    tester,
  ) async {
    final clipboardCalls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboardCalls.add(call);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await pumpPreview(tester, preview(request: buildRequest()));

    await tester.tap(find.text('SALIN'));
    await tester.pumpAndSettle();

    expect(clipboardCalls, hasLength(1));
    final copied = clipboardCalls.single.arguments as Map<Object?, Object?>;
    final copiedText = copied['text'] as String;
    expect(copiedText, contains('"simulation": true'));
    expect(copiedText, contains('"scenario": "GANODERMA_RISK"'));
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('busy state blocks send and edit', (tester) async {
    var sendCalled = false;

    await pumpPreview(
      tester,
      preview(
        request: buildRequest(),
        isBusy: true,
        onSend: () => sendCalled = true,
      ),
    );

    // While busy the button shows a spinner, so it is found by type not label.
    final sendButton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(sendButton.onPressed, isNull);
    expect(find.text('Kirim untuk simulasi'), findsNothing);

    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    expect(sendCalled, isFalse);
  });

  testWidgets('send and edit callbacks fire when idle', (tester) async {
    var sent = 0;
    var edited = 0;

    await pumpPreview(
      tester,
      preview(
        request: buildRequest(),
        onSend: () => sent++,
        onEditData: () => edited++,
      ),
    );

    await tester.tap(find.text('Kirim untuk simulasi'));
    await tester.tap(find.text('Ubah data'));

    expect(sent, 1);
    expect(edited, 1);
  });

  testWidgets('failure shows error and explicit fallback', (tester) async {
    var fallback = 0;

    await pumpPreview(
      tester,
      preview(
        request: buildRequest(),
        errorMessage: 'Tidak dapat menghubungi perangkat.',
        onLocalFallback: () => fallback++,
      ),
    );

    expect(find.text('Pengiriman gagal'), findsOneWidget);
    expect(fallback, 0, reason: 'fallback must never run automatically');

    await tester.tap(
      find.text('Lanjutkan dengan simulasi lokal (DEMO / SIMULATION)'),
    );
    expect(fallback, 1);
  });

  testWidgets('no overflow on a 320px wide screen', (tester) async {
    await pumpPreview(
      tester,
      preview(request: buildRequest()),
      size: const Size(320, 1400),
    );

    await tester.tap(find.text('BUKA'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
