import 'dart:io';

import 'package:REPAE/model/absent_of_activity_model.dart';
import 'package:REPAE/model/marker_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemChrome, DeviceOrientation;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/enterprise_data_model.dart';
import 'package:REPAE/model/enterprise_legal_form_model.dart';
import 'package:REPAE/model/survey_entry_model.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/model/user_model.dart';
import 'package:REPAE/service/connectivity_service.dart';

import 'helper/color_helper.dart';
import 'helper/dependency.dart';
import 'helper/nav_helper.dart';
import 'helper/nav_observer.dart';
import 'helper/shared_preference_helper.dart';
import 'helper/theme_helper.dart';
import 'model/polygon_tile.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await FMTCObjectBoxBackend().initialise();
  await FMTCStore('mapStore').manage.create();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);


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
  Hive.registerAdapter(SurveyEntryModelAdapter());
  Hive.registerAdapter(EnterPriseAdapter());
  Hive.registerAdapter(RoleAdapter());
  Hive.registerAdapter(PolygonTileAdapter());
  Hive.registerAdapter(LatLngPointAdapter());
  Hive.registerAdapter(MapMarkerModelAdapter());
  Hive.registerAdapter(MarkerTileAdapter());
  Hive.registerAdapter(LabeledPolygonAdapter());
  Hive.registerAdapter(AbsentOfActivityAdapter());
  Hive.registerAdapter(ParcelDetailAdapter());
  Hive.registerAdapter(FileAttachmentAdapter());

  await Future.wait([
    Hive.openBox("surveyAppData"),
    Hive.openBox("surveyList"),
    Hive.openBox("userData"),
    Hive.openBox("saveSurveyData"),
    Hive.openBox('hiveCacheStore'),
    Hive.openBox("saveSurvey"),
    Hive.openBox("mapCadastral"),
    Hive.openBox("unsavedSurvey"),
    Hive.openBox("saveIdentitySurveyData"),
    Hive.openBox("polygon_tiles"),
    Hive.openBox('marker_tiles'),
    Hive.openBox("economicActivity"),
    Hive.openBox("splitParcels"),
  ]);

  isSyncInProgress = false;
  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('fr', 'FR'),
        Locale('en', 'US'),
      ],
      path: 'language', // <-- change the path of the translation files
      fallbackLocale: const Locale('fr', 'FR'),
      child: ScreenUtilInit(
        designSize: Size(390, 844), // Mobile-first size, scales up for tablets
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  bool _isLoading = true;
  int _progress = 0;
  int _total = 0;

  @override
  void initState() {
    loadData();

    print("All tiles loaded from assets");

    super.initState();
  }

  loadData() async {
    await initializeTileDatabase(onProgress: (processed, total) {
      setState(() {
        _progress = processed;
        _total = total;
      });
    });
    setState(() {
      _isLoading = false;
    });
    print("All tiles loaded from assets");
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      double progressPercent = (_total > 0) ? _progress / _total : 0;

      return MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Just a moment, getting your data...',
                    style: TextStyle(fontSize: 18)),
                SizedBox(height: 20),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progressPercent),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                  builder: (context, value, _) => Column(
                    children: [
                      Container(
                        width: 220,
                        height: 12,
                        decoration: BoxDecoration(
                          color: ColorHelper.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: value,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              ColorHelper.buttonBrown,
                            ),
                            minHeight: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Animated text for smoother % transition (optional)
                      TweenAnimationBuilder<double>(
                        tween:
                            Tween<double>(begin: 0, end: _progress.toDouble()),
                        duration: const Duration(milliseconds: 500),
                        builder: (context, animValue, _) {
                          final percent =
                              (animValue / _total * 100).clamp(0, 100);
                          return Text(
                            '${percent.toStringAsFixed(1)}% (${animValue.toInt()} / $_total)',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
      );
    }

    return MultiProvider(
      providers: [
        BlocProvider(create: (context) => SurveyCubit()),
        BlocProvider(create: (context) => AuthCubit())
      ],
      child: GestureDetector(
        onTap: () {
          if (Platform.isIOS) {
            hideKeyboard(context);
          }
        },
        child: MaterialApp(
          navigatorObservers: [NavObserver.instance],
          initialRoute: landingScreen,
          onGenerateRoute: generateRoute,
          theme: lightTheme,
          navigatorKey: NavObserver.navKey,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
        ),
      ),
    );
  }
}


void hideKeyboard(BuildContext buildContext) {
  FocusScopeNode currentFocus = FocusScope.of(buildContext);
  if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
    FocusManager.instance.primaryFocus?.unfocus();
  }
}
