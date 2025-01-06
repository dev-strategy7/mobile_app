import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/shared_preference_helper.dart';
import 'package:REPAE/service/connectivity_service.dart';

import '../helper/db_helper.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  late ConnectivityService _connectivityService;

  @override
  void initState() {
    getData(context);

    super.initState();
    _connectivityService = ConnectivityService();
  }
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  getData(context) async {
    String data = await SharedPreferenceHelper().getToken();
    if (data.isNotEmpty) {
      try {
        await getCtx()!.read<AuthCubit>().getUserData();
        await getCtx()!.read<SurveyCubit>().getGeoPolygons();

         getCtx()!.read<SurveyCubit>().getTemplateData(context);
      } catch (e) {
        rethrow;
      } finally {
        openScreen(homeScreen, requiresAsInitial: true);
         getCtx()!.read<SurveyCubit>().getCurrentLocation();
      }
    } else {
      openScreen(loginScreen, requiresAsInitial: true);
    }
  }
}
