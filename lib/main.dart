import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/bloc/auth_cubit.dart';
import 'package:survey_app/bloc/survey_cubit.dart';
import 'package:survey_app/helper/color_helper.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';
import 'package:survey_app/model/enterprise_data_model.dart';
import 'package:survey_app/model/enterprise_legal_form_model.dart';
import 'package:survey_app/model/survey_entry_model.dart';
import 'package:survey_app/model/template_model.dart';
import 'package:survey_app/model/user_model.dart';
import 'package:survey_app/service/connectivity_service.dart';

import 'helper/nav_helper.dart';
import 'helper/nav_observer.dart';
import 'helper/shared_preference_helper.dart';
import 'helper/theme_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  SharedPreferenceHelper.init();

  await Hive.initFlutter();
  // Open multiple boxes at once using Future.wait
  // Register the adapters before opening boxes
  Hive.registerAdapter(TemplateAdapter());
  Hive.registerAdapter(EnterPriseLegalFormAdapter());
  Hive.registerAdapter(EnterPriseLegalFormDataAdapter());
  Hive.registerAdapter(TemplateDataAdapter());
  Hive.registerAdapter(TemplateDocsAdapter());
  Hive.registerAdapter(CustomTemplateDataAdapter());
  Hive.registerAdapter(FieldsAdapter());
  Hive.registerAdapter(CadestralSurveyDataAdapter());
  Hive.registerAdapter(CadastralDataAdapter());
  Hive.registerAdapter(UserDataAdapter());
  Hive.registerAdapter(DataAdapter());
  // Hive.registerAdapter(EnterPriseDataAdapter());
  Hive.registerAdapter(SurveyEntryModelAdapter());
  Hive.registerAdapter(EnterPriseAdapter());

  await Future.wait([
    Hive.openBox("surveyAppData"),
    Hive.openBox("surveyList"),
    Hive.openBox("userData"),
    Hive.openBox("saveSurveyData"),
    Hive.openBox('hiveCacheStore'),
    Hive.openBox("saveSurvey"),
    Hive.openBox("mapCadastral")

  ]);

  isSyncInProgress = false;
  runApp(
    EasyLocalization(
        supportedLocales: const [
          Locale('en', 'US'),
          Locale('fr', 'FR'),
        ],
        path: 'language', // <-- change the path of the translation files
        fallbackLocale: const Locale('fr', 'FR'),
        child: const MyApp()),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();


}
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        BlocProvider(create: (context) => SurveyCubit()),
        BlocProvider(create: (context) => AuthCubit())
      ],
      child: MaterialApp(
        navigatorObservers: [NavObserver.instance],
        initialRoute: landingScreen,
        onGenerateRoute: generateRoute,
        theme: lightTheme,
        // theme: ColorHelper.paleOrange,


        // Light theme
        // darkTheme: darkTheme,
        // Dark theme
        // themeMode: _themeMode,
        navigatorKey: NavObserver.navKey,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
      ),
    );
  }
}
