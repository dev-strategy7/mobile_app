import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/view_model/auth_view_model.dart';
import 'package:survey_app/view_model/map_view_model.dart';

import 'helper/nav_helper.dart';
import 'helper/nav_observer.dart';
import 'helper/shared_preference_helper.dart';
import 'helper/theme_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  SharedPreferenceHelper.init();
  runApp(
    EasyLocalization(
        supportedLocales: const [Locale('en', 'US'),Locale('fr', 'FR'),],
        path: 'language', // <-- change the path of the translation files
        fallbackLocale: const Locale('en', 'US'),
        child: const MyApp()
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleThemeMode() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context)=>SurveyViewModel()),
        ChangeNotifierProvider(create: (context)=>AuthViewModel()),
      ],
      child: MaterialApp(
        navigatorObservers: [NavObserver.instance],
        initialRoute: landingScreen,
        onGenerateRoute: generateRoute,
        theme: lightTheme,       // Light theme
        darkTheme: darkTheme,    // Dark theme
        themeMode: _themeMode,
        navigatorKey: NavObserver.navKey,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
      ),
    );
  }
}

