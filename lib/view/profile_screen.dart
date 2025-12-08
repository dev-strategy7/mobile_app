import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/widgets/elevated_button.dart';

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
                          ?.copyWith(fontSize: Responsive.fontSize(context,DeviceType.isTablet(context)? 4 : 6)),
                    ),
                    SizedBox(height: Responsive.boxH(context, 1)),
                    Text(
                      data?.email ?? "",
                      style: getTextTheme(context)
                          .bodyLarge
                          ?.copyWith(fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ? 3.5 : 4)),
                    ),
                    // const Spacer(),
                    SizedBox(
                      height: Responsive.boxH(context, 1.5),
                    ),
                    if((state.userRole?? '' ).isNotEmpty)...[
                      Text(
                        tr(state.userRole!),
                        style: getTextTheme(context)
                            .bodyLarge
                            ?.copyWith(fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ? 3.5 : 4),fontWeight: FontWeight.bold),
                      ),
                      SizedBox(
                        height: Responsive.boxH(context, 2),
                      ),
                    ],

                    MyButton(
                        width: double.maxFinite,
                        borderRadius:
                            BorderRadius.circular(Responsive.boxH(context, 1)),
                        onPressed: () {
                          logout(context);
                        },
                        gradient: LinearGradient(colors: [
                          ColorHelper.buttonBrown,
                          ColorHelper.buttonBrown
                        ]),
                        child: Text(
                          tr("logout"),
                          style: getTextTheme(context)
                              .titleMedium
                              ?.copyWith(fontSize: DeviceType.isTablet(context) ? 30: null,color: Colors.white),
                        )),
                    // SizedBox(
                    //   height: Responsive.boxH(context, 35),
                    // ),
                    Expanded(child: Container()),
                    Text(tr("Version 14.1"), style: TextStyle(
                        fontSize: DeviceType.isTablet(context) ? 20: null,),)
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
