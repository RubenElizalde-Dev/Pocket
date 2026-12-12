import 'package:flutter_test/flutter_test.dart';

import 'package:pocket/core/widgets/pocket_logo.dart';
import 'package:pocket/features/home/home_screen.dart';
import 'package:pocket/features/splash/splash_screen.dart';
import 'package:pocket/main.dart';

void main() {
  testWidgets('Splash shows logo and name, then opens home', (tester) async {
    await tester.pumpWidget(const PocketApp());

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(PocketLogo), findsOneWidget);
    expect(find.text('Pocket'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.pump(SplashScreen.displayDuration);
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
