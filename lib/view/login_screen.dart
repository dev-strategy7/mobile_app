import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/bloc/auth_cubit.dart';
import 'package:survey_app/helper/api_helper.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/view_model/auth_view_model.dart';
import 'package:survey_app/widgets/elevated_button.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final userName = TextEditingController();
  final password = TextEditingController();
  final GlobalKey<FormState> _key = GlobalKey();
  final passVisible = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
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
                // Text(
                //   "Survey App",
                //   style: getTextTheme(context).titleLarge?.copyWith(
                //       fontSize: Responsive.fontSize(context, 10),
                //       color: Colors.black),
                //   textAlign: TextAlign.center,
                // ),
                Image.asset(
                  'assets/images/logo.png', // Update the path to your image
                  fit: BoxFit.cover,
                  height: 40, // Set the height of the image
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
                              Align(
                                  alignment: Alignment.center,
                                  child: Text(
                                    tr("login"),
                                    style: getTextTheme(context)
                                        .titleLarge
                                        ?.copyWith(
                                            fontSize: Responsive.fontSize(
                                                context, 5)),
                                    textAlign: TextAlign.center,
                                  )),
                              // SizedBox(
                              //   height: Responsive.boxH(context, 2),
                              // ),
                              // Text(
                              //   tr("userName"),
                              //   style: getTextTheme(context).bodyLarge?.copyWith(
                              //       fontSize: Responsive.fontSize(context, 3)),
                              // ),
                              // SizedBox(
                              //   height: Responsive.boxH(context, 1),
                              // ),
                              // TextFieldWidget(
                              //   controller: userName,
                              //   labelText: tr("enterUserName"),
                              //   validate: (value) {
                              //     if (value!.isEmpty) {
                              //       return tr("nameError");
                              //     }
                              //     return null;
                              //   },
                              // ),
                              // SizedBox(
                              //   height: Responsive.boxH(context, 2),
                              // ),
                              // Text(
                              //   tr("password"),
                              //   style: getTextTheme(context).bodyLarge?.copyWith(
                              //       fontSize: Responsive.fontSize(context, 3)),
                              // ),
                              // SizedBox(
                              //   height: Responsive.boxH(context, 1),
                              // ),
                              // ValueListenableBuilder(
                              //     valueListenable: passVisible,
                              //     builder: (context, bool isVisible, _) {
                              //       return TextFieldWidget(
                              //         maxLine: 1,
                              //         obscure: isVisible,
                              //         controller: password,
                              //         labelText: tr("enterPassword"),
                              //         validate: (value) {
                              //           if (value!.isEmpty) {
                              //             return tr("passError");
                              //           }
                              //           return null;
                              //         },
                              //         suffix: IconButton(
                              //             onPressed: () {
                              //               passVisible.value = !passVisible.value;
                              //             },
                              //             icon: Icon(!isVisible
                              //                 ? Icons.visibility
                              //                 : Icons.visibility_off,size: Responsive.boxW(context, 7),)),
                              //       );
                              //     }),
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
                                                  color: Colors.white,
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
                              Row(
                                children: [
                                  Text(
                                    tr("donHaveAccount"),
                                    style: getTextTheme(context)
                                        .bodyLarge
                                        ?.copyWith(
                                            fontSize: Responsive.fontSize(
                                                context, 3)),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      openScreen(signupScreen);
                                    },
                                    child: Text(
                                      tr("signUp"),
                                      style: getTextTheme(context)
                                          .bodyLarge
                                          ?.copyWith(
                                              fontSize: Responsive.fontSize(
                                                  context, 3)),
                                    ),
                                  )
                                ],
                              )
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
      var loginData = await getCtx()!.read<AuthCubit>().login(body);
      if (loginData) {
        getCtx()!.read<AuthCubit>().getUserData();
        openScreen(homeScreen, requiresAsInitial: true);
      }
    }
  }
}
