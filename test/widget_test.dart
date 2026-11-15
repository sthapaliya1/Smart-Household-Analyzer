// Layout tests: render every screen at common phone sizes (and with a larger
// accessibility text scale) and fail on any RenderFlex overflow or other
// layout exception.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_household_analyzer/controller/prediction_api.dart';
import 'package:smart_household_analyzer/view/createaccount_screen.dart';
import 'package:smart_household_analyzer/view/dashboardscreen.dart';
import 'package:smart_household_analyzer/view/energybreakdownscreen.dart';
import 'package:smart_household_analyzer/view/predictionscreen.dart';
import 'package:smart_household_analyzer/view/signin_screen.dart';
import 'package:smart_household_analyzer/view/usagehistoryscreen.dart';
import 'package:smart_household_analyzer/view/welcomescreen.dart';

import 'fake_prediction_api.dart';

const _sizes = <String, Size>{
  'small phone 320x568': Size(320, 568),
  'phone 360x640': Size(360, 640),
  'phone 393x852': Size(393, 852),
  'tablet 820x1180': Size(820, 1180),
  'phone landscape 852x393': Size(852, 393),
};

const _textScales = [1.0, 1.3];

final _screens = <String, Widget Function()>{
  'SignInScreen': () => const SignInScreen(),
  'CreateAccountScreen': () => const CreateAccountScreen(),
  'WelcomeScreen': () => const WelcomeScreen(),
  'DashboardScreen': () => const DashboardScreen(),
  'EnergyBreakdownScreen': () => const Energybreakdownscreen(),
  'UsageHistoryScreen': () => const UsageHistoryScreen(),
  // The Predictions screen talks to the backend; use an in-memory fake.
  'PredictionScreen': () => PredictionScreen(api: FakePredictionApi()),
  'PredictionScreen (backend down)': () => PredictionScreen(
    api: FakePredictionApi(
      error: const PredictionApiException(
        'Could not reach the forecast server at http://localhost:8000.',
        unreachable: true,
      ),
    ),
  ),
};

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget screen,
  Size size,
  double textScale,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: screen,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapIfPresent(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) return;
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

void main() {
  for (final screen in _screens.entries) {
    for (final size in _sizes.entries) {
      for (final scale in _textScales) {
        testWidgets('${screen.key} lays out on ${size.key} @ ${scale}x text', (
          tester,
        ) async {
          await _pumpScreen(tester, screen.value(), size.value, scale);

          // Reveal sections that are hidden until the user interacts.
          await _tapIfPresent(tester, find.text('Run Forecast'));
          await _tapIfPresent(tester, find.text('1 Hour'));
          await _tapIfPresent(tester, find.text('30 Days'));

          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
