import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pocket/core/storage/app_preferences.dart';
import 'package:pocket/core/widgets/pocket_logo.dart';
import 'package:pocket/features/home/home_screen.dart';
import 'package:pocket/features/passwords/personal_passwords_screen.dart';
import 'package:pocket/features/privacy/privacy_intro_screen.dart';
import 'package:pocket/features/splash/splash_screen.dart';
import 'package:pocket/main.dart';

Future<AppPreferences> _preferences(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return AppPreferences.load();
}

Future<void> _finishSplash(WidgetTester tester) async {
  await tester.pump(SplashScreen.displayDuration);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Splash shows logo and name', (tester) async {
    await tester.pumpWidget(PocketApp(preferences: await _preferences({})));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(PocketLogo), findsOneWidget);
    expect(find.text('Pocket'), findsOneWidget);

    await _finishSplash(tester);
  });

  testWidgets('First launch shows privacy intro, then home', (tester) async {
    final preferences = await _preferences({});
    await tester.pumpWidget(PocketApp(preferences: preferences));
    await _finishSplash(tester);

    expect(find.byType(PrivacyIntroScreen), findsOneWidget);
    expect(find.text('Tus datos se quedan contigo'), findsOneWidget);
    expect(preferences.privacyIntroSeen, isFalse);

    await tester.tap(find.text('¡Entendido!'));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyIntroScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(preferences.privacyIntroSeen, isTrue);
  });

  testWidgets('Later launches skip privacy intro', (tester) async {
    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(PocketApp(preferences: preferences));
    await _finishSplash(tester);

    expect(find.byType(PrivacyIntroScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Home lists personal passwords and opens it', (tester) async {
    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(PocketApp(preferences: preferences));
    await _finishSplash(tester);

    expect(HomeScreen.features, hasLength(1));
    expect(find.text('Contraseñas personales'), findsOneWidget);

    await tester.tap(find.text('Contraseñas personales'));
    await tester.pumpAndSettle();

    expect(find.byType(PersonalPasswordsScreen), findsOneWidget);
    expect(find.text('Aún no tienes contraseñas'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Theme follows the system by default', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(PocketApp(preferences: preferences));
    await _finishSplash(tester);

    expect(preferences.themeMode, ThemeMode.system);
    expect(_brightness(tester), Brightness.dark);
  });

  testWidgets('Theme menu switches mode and remembers it', (tester) async {
    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(PocketApp(preferences: preferences));
    await _finishSplash(tester);

    expect(_brightness(tester), Brightness.light);

    await tester.tap(find.byTooltip('Tema'));
    await tester.pumpAndSettle();
    await tester.tap(_themeOption('Oscuro'));
    await tester.pumpAndSettle();

    expect(_brightness(tester), Brightness.dark);
    expect(preferences.themeMode, ThemeMode.dark);

    await tester.tap(find.byTooltip('Tema'));
    await tester.pumpAndSettle();
    await tester.tap(_themeOption('Claro'));
    await tester.pumpAndSettle();

    expect(_brightness(tester), Brightness.light);
    expect(preferences.themeMode, ThemeMode.light);
  });
}

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(HomeScreen))).brightness;

Finder _themeOption(String label) =>
    find.widgetWithText(CheckedPopupMenuItem<ThemeMode>, label);
