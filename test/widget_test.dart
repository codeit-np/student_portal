import 'package:codeit/utils/app_color.dart';
import 'package:codeit/utils/app_theme.dart';
import 'package:codeit/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App widgets and theme render smoke test', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: AppSurfaceCard(
            child: StatusPill(
              label: 'Approved',
              color: AppColor.successGreen,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Approved'), findsOneWidget);
    expect(AppColor.primaryOrange, const Color(0xFFDC4A2A));
  });
}
