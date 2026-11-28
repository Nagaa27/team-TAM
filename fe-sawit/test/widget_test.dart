import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_palm_oil/core/constants/app_constants.dart';
import 'package:smart_palm_oil/core/theme/app_theme.dart';
import 'package:smart_palm_oil/shared/widgets/demo_banner.dart';
import 'package:smart_palm_oil/shared/widgets/status_badge.dart';

void main() {
  testWidgets('demo banner and status badge render their text labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Column(
            children: [
              DemoBanner(),
              StatusBadge(label: 'Terputus', tone: StatusTone.warning),
            ],
          ),
        ),
      ),
    );

    expect(find.text(AppConstants.demoLabel), findsOneWidget);
    expect(find.text('Terputus'), findsOneWidget);
  });
}
