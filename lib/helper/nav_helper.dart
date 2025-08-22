import 'dart:collection';

import 'package:REPAE/view/absent_of_parcel_screen.dart';
import 'package:REPAE/view/common_selected_filter.dart';
import 'package:REPAE/view/full_screen_image_slider.dart';
import 'package:REPAE/view/identification_dataFormScreen.dart';
import 'package:REPAE/view/verified_enterprise.dart';
import 'package:REPAE/widgets/camera.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/view/add_survey_screen.dart';
import 'package:REPAE/view/cadastral_page.dart';
import 'package:REPAE/view/dashboard.dart';
import 'package:REPAE/view/data_form_screen.dart';
import 'package:REPAE/view/enterprise_detail_screen.dart';
import 'package:REPAE/view/landing_screem.dart';
import 'package:REPAE/view/login_screen.dart';
import 'package:REPAE/view/survey_detail_screen.dart';
import 'package:REPAE/view/web_view.dart';

import '../view/cadastral_properties.dart';
import 'dependency.dart';
import 'nav_observer.dart';

const String landingScreen = "/landingScreen";
const String loginScreen = "/loginScreen";
const String homeScreen = "/homeScreen";
const String newScreen = "/newScreen";
const String addSurvey = "/addSurvey";
const String enterpriseDetails = "/enterpriseDetailScreen";
const String webView = "/webViewScreen";
const String dataFormScreen = "/dataFormScreen";
const String identificationDataFormScreen = "/identificationDataFormScreen";
const String surveyDetailScreen = "/surveyDetailScreen";
const String cadastralPage = "/cadastralPage";
const String camera = '/camera';
const String properties = '/propertiesPage';
const String verifiedEnterprise = '/verifiedEnterprise';
const String commonSelectedFilter = '/commonSelectedFilter';
const String absentOfParcel = '/absentOfParcel';
const String fullScreenSlider = '/fullScreenSlider';

// Custom transition builder function
Route<Object?> _customPageRoute(Widget page, {required String name}) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    settings: RouteSettings(name: name),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0); // Slide in from right
      const end = Offset.zero;
      const curve = Curves.easeInOut;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      var offsetAnimation = animation.drive(tween);

      return SlideTransition(
        position: offsetAnimation,
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 300), // Animation duration
  );
}

Route<Object?>? generateRoute(RouteSettings settings) {
  return getRoute(settings.name);
}

Route<Object?>? getRoute(String? name,
    {LinkedHashMap? args, Function? result}) {
  switch (name) {
    case landingScreen:
      return _customPageRoute(const LandingScreen(), name: name!);
    case loginScreen:
      return _customPageRoute(LoginScreen(), name: name!);
    // case signupScreen:
    //   return _customPageRoute(SignUpScreen(), name: name!);
    case homeScreen:
      return _customPageRoute(DashboardScreen(), name: name!);
    case commonSelectedFilter:
      return _customPageRoute(CommonSelectedFilter(args), name: name!);
    case cadastralPage:
      return _customPageRoute(CadastralPage(args), name: name!);
    case verifiedEnterprise:
      return _customPageRoute(VerifiedEnterprise(args), name: name!);
    case addSurvey:
      return _customPageRoute(AddSurveyScreen(args), name: name!);
    case enterpriseDetails:
      return _customPageRoute(EnterpriseDetailScreen(args), name: name!);
    case webView:
      return _customPageRoute(WebViewScreen(args), name: name!);
    case dataFormScreen:
      return _customPageRoute(DataFormScreen(args), name: name!);
    case surveyDetailScreen:
      return _customPageRoute(SurveyDetailScreen(args), name: name!);
    case camera:
      return _customPageRoute(CameraScreen(args), name: name!);
    case properties:
      return _customPageRoute(CadastralProperties(args), name: name!);
    case identificationDataFormScreen:
      return _customPageRoute(IdentificationDataformscreen(args), name: name!);

    case absentOfParcel:
      return _customPageRoute( AbsentOfParcelScreen(args), name: name!);
      case fullScreenSlider:
      return _customPageRoute( FullScreenImageSlider(args), name: name!);
  }
  return null;
}

openScreen(String routeName,
    {bool forceNew = false,
    bool requiresAsInitial = false,
    LinkedHashMap? args,
    Function? result,
    BuildContext? ctx}) async {
  final route = getRoute(routeName, args: args, result: result);
  final context = ctx ?? NavObserver.navKey.currentContext;
  if (route != null && context != null) {
    if (requiresAsInitial) {
      // ignore: use_build_context_synchronously
      await Navigator.pushAndRemoveUntil(
          getCtx(context)!, route, (route) => false);
    } else if (forceNew || !NavObserver.instance.containsRoute(route)) {
      // ignore: use_build_context_synchronously
      return await Navigator.push(getCtx(context)!, route);
    } else {
      // ignore: use_build_context_synchronously
      Navigator.popUntil(getCtx(context)!, (route) {
        if (route.settings.name == routeName) {
          if (args != null) {
            (route.settings.arguments as Map)["result"] = args;
          }
          return true;
        }
        return false;
      });
    }
  }
}

void back([LinkedHashMap? args]) {
  if (NavObserver.navKey.currentContext != null) {
    Navigator.pop(NavObserver.navKey.currentContext!, args);
  }
}
