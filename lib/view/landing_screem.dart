import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:survey_app/bloc/auth_cubit.dart';
import 'package:survey_app/bloc/survey_cubit.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/shared_preference_helper.dart';
import 'package:survey_app/service/connectivity_service.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  late ConnectivityService _connectivityService;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _connectivityService = ConnectivityService();
  }
  @override
  Widget build(BuildContext context) {
    getData(context);
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  getData(context) async {
    String data = await SharedPreferenceHelper().getToken();
    if (data.isNotEmpty) {
      try {
        await getCtx()!.read<AuthCubit>().getUserData();
        await getCtx()!.read<SurveyCubit>().getTemplateData(context);
      } catch (e) {
        rethrow;
      } finally {
        openScreen(homeScreen, requiresAsInitial: true);
      }
    } else {
      openScreen(loginScreen, requiresAsInitial: true);
    }
  }
}
