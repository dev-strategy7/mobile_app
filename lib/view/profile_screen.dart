import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/bloc/auth_cubit.dart';
import 'package:survey_app/helper/color_helper.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/user_model.dart';
import 'package:survey_app/view_model/auth_view_model.dart';
import 'package:survey_app/widgets/elevated_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorHelper.limeGreen,
      body: Padding(
        padding: EdgeInsets.all(Responsive.padding(context, 4)),
        child: SizedBox(
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              var data = state.userData?.data;
              return Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const CircleAvatar(
                      radius: 50,
                      backgroundImage: AssetImage(
                          'assets/images/profile_image.png'), // Add your profile picture here
                    ),
                    SizedBox(height: Responsive.boxH(context, 4)),
                    Text(
                      data?.fullName ?? "",
                      style: getTextTheme(context)
                          .bodyLarge
                          ?.copyWith(fontSize: Responsive.fontSize(context, 6)),
                    ),
                    SizedBox(height: Responsive.boxH(context, 1)),
                    Text(
                      data?.email ?? "",
                      style: getTextTheme(context)
                          .bodyLarge
                          ?.copyWith(fontSize: Responsive.fontSize(context, 4)),
                    ),
                    // const Spacer(),
                    SizedBox(
                     height: Responsive.boxH(context, 2),
                    ),
                    MyButton(

                      width: double.maxFinite,
                        borderRadius: BorderRadius.circular(Responsive.boxH(context, 1)),
                        onPressed: () {
                          logout(context);
                        },
                        child: Text(
                          tr("logout"),
                          style: getTextTheme(context)
                              .titleMedium
                              ?.copyWith(color: Colors.white),
                        )),
                    SizedBox(
                      height: Responsive.boxH(context, 35),
                    ),
                    Text(tr("Version 4.0"))
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
