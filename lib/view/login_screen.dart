import 'dart:collection';

import 'package:REPAE/helper/color_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/api_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/widgets/elevated_button.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final userName = TextEditingController();
  final password = TextEditingController();
  final GlobalKey<FormState> _key = GlobalKey();
  final passVisible = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Theme.of(context).primaryColor,
      backgroundColor: Color(0xffCBBD93),
      body: Stack(
        alignment: Alignment.center,
        children: [
          SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  height: Responsive.boxH(context, 15),
                ),
                Image.asset(
                  'assets/images/logo.png', // Update the path to your image
                  fit: BoxFit.cover,
                  height: DeviceType.isTablet(context) ? 100 : 40,
                ),
                SizedBox(
                  height: Responsive.boxH(context, 6),
                ),
                Form(
                  key: _key,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: Responsive.padding(context, 5)),
                    child: Center(
                      child: Card(
                        child: Padding(
                          padding:
                              EdgeInsets.all(Responsive.padding(context, 4)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: Responsive.boxH(context, 3),
                              ),
                              Align(
                                alignment: Alignment.center,
                                child: BlocListener<AuthCubit, AuthState>(
                                  listenWhen: (oldState, latestState) =>
                                      oldState.authState !=
                                      latestState.authState,
                                  listener: (context, state) {
                                    if (state.authState == Auth.loading) {
                                      // showLoader(context);
                                    } else if (state.authState ==
                                            Auth.authenticated ||
                                        state.authState == Auth.error) {
                                      // hideLoading(context);
                                    }
                                  },
                                  child: MyButton(
                                      gradient: LinearGradient(colors: [
                                        ColorHelper.buttonBrown,
                                        ColorHelper.buttonBrown
                                      ]),
                                      borderRadius: BorderRadius.circular(
                                          Responsive.boxW(context, 2.5)),
                                      onPressed: () {
                                        login(context);
                                        // _key.currentState!.validate();
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.all(
                                            Responsive.padding(context, 2)),
                                        child: Text(
                                          tr("login_with"),
                                          style: getTextTheme(context)
                                              .bodyLarge
                                              ?.copyWith(
                                                  color: ColorHelper.white,
                                                  fontSize: Responsive.fontSize(
                                                      context, 3)),
                                          textAlign: TextAlign.center,
                                        ),
                                      )),
                                ),
                              ),
                              SizedBox(
                                height: Responsive.boxH(context, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> login(context) async {
    LinkedHashMap? result = await openScreen(
      webView,
    );
    if (result != null) {
      Uri data = result["uri"];
      // Listen for the redirect (deep link) with the authorization code
      var body = {
        "grant_type": "authorization_code",
        "code": data.queryParameters["code"],
        "redirect_uri": environment.redirectUrl,
        "client_id": environment.clientId
      };
      showLoader(getCtx()!);

      var loginData = await getCtx()!.read<AuthCubit>().login(body);
      if (loginData) {
        await getCtx()!.read<AuthCubit>().getUserData();
        // await getCtx()!.read<SurveyCubit>().getCurrentLocation();
        getCtx()!.read<SurveyCubit>().getTemplateData(context);
        getCtx()!.read<SurveyCubit>().state.mapEnterpriseData?.message?.clear();
        getCtx()!.read<SurveyCubit>().state.mapCadastralParcel?.data?.clear();
        hideLoading(getCtx()!);
        openScreen(homeScreen, requiresAsInitial: true);
      } else {
        hideLoading(getCtx()!);
      }
    }
  }
}
