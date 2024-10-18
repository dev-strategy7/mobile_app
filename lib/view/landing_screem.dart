import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/shared_preference_helper.dart';
import 'package:survey_app/view_model/auth_view_model.dart';
import 'package:survey_app/view_model/map_view_model.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    getData();
    return Scaffold();
  }

  getData() async {
    String data = await SharedPreferenceHelper().getToken();
    if (data.isNotEmpty) {
      getCtx()!.read<AuthViewModel>().getUserData();


      openScreen(homeScreen,requiresAsInitial: true);
    } else {
      openScreen(loginScreen,requiresAsInitial: true);
    }
  }
}
