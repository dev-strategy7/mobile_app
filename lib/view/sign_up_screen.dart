import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/bloc/auth_cubit.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/view_model/auth_view_model.dart';
import 'package:survey_app/widgets/elevated_button.dart';
import 'package:survey_app/widgets/textfield_widget.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});

  final userName = TextEditingController();
  final email = TextEditingController();
  final GlobalKey<FormState> _key = GlobalKey();
  final passVisible = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: Responsive.boxH(context, 15),
            ),
            Text(
              "Survey App",
              style: getTextTheme(context).titleLarge?.copyWith(
                  fontSize: Responsive.fontSize(context, 10),
                  color: Colors.black),
              textAlign: TextAlign.center,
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
                      padding: EdgeInsets.all(Responsive.padding(context, 4)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                              alignment: Alignment.center,
                              child: Text(
                                tr("signUp"),
                                style: getTextTheme(context)
                                    .titleLarge
                                    ?.copyWith(
                                        fontSize:
                                            Responsive.fontSize(context, 5)),
                                textAlign: TextAlign.center,
                              )),
                          SizedBox(
                            height: Responsive.boxH(context, 2),
                          ),
                          Text(
                            tr("userName"),
                            style: getTextTheme(context).bodyLarge?.copyWith(
                                fontSize: Responsive.fontSize(context, 3)),
                          ),
                          SizedBox(
                            height: Responsive.boxH(context, 1),
                          ),
                          TextFieldWidget(
                            controller: userName,
                            labelText: tr("enterUserName"),
                            validate: (value) {
                              if (value!.isEmpty) {
                                return tr("nameError");
                              }
                              return null;
                            },
                          ),
                          SizedBox(
                            height: Responsive.boxH(context, 2),
                          ),
                          Text(
                            tr("email"),
                            style: getTextTheme(context).bodyLarge?.copyWith(
                                fontSize: Responsive.fontSize(context, 3)),
                          ),
                          SizedBox(
                            height: Responsive.boxH(context, 1),
                          ),
                          TextFieldWidget(
                            controller: email,
                            labelText: tr("enterMailId"),
                            validate: (value) {
                              if (value!.isEmpty) {
                                return tr("emailError");
                              }
                              if (!isEmailValid(value)) {
                                return tr("emailValidError");
                              }
                              return null;
                            },
                          ),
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
                          //             icon: Icon(
                          //               !isVisible
                          //                   ? Icons.visibility
                          //                   : Icons.visibility_off,
                          //               size: Responsive.boxW(context, 7),
                          //             )),
                          //       );
                          //     }),
                          SizedBox(
                            height: Responsive.boxH(context, 3),
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: BlocListener<AuthCubit, AuthState>(
                              listenWhen: (oldState, latestState) =>
                                  oldState.authState != latestState.authState,
                              listener: (context, state) {
                                if (state.authState == Auth.loading) {
                                  showLoader(context);
                                } else if (state.authState == Auth.authenticated||state.authState == Auth.error) {
                                  hideLoading(context);
                                }
                              },
                              child: MyButton(
                                  borderRadius: BorderRadius.circular(
                                      Responsive.boxW(context, 2.5)),
                                  onPressed: () async {
                                    if (_key.currentState!.validate()) {
                                      var body = {
                                        "email": email.text,
                                        "full_name": userName.text,
                                        "redirect_to": ""
                                      };
                                      var res = await context
                                          .read<AuthCubit>()
                                          .signUp(body);
                                      if (res) {
                                        openScreen(loginScreen,
                                            requiresAsInitial: true);
                                      }
                                    }
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                        Responsive.padding(context, 2)),
                                    child: Text(
                                      tr("createAccount"),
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
                                tr("alreadyHaveAccount"),
                                style: getTextTheme(context)
                                    .bodyLarge
                                    ?.copyWith(
                                        fontSize:
                                            Responsive.fontSize(context, 3)),
                              ),
                              TextButton(
                                onPressed: () {
                                  back();
                                },
                                child: Text(
                                  tr("login"),
                                  style: getTextTheme(context)
                                      .bodyLarge
                                      ?.copyWith(
                                          fontSize:
                                              Responsive.fontSize(context, 3)),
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
    );
  }
}
