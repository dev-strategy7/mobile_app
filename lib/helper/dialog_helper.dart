import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/widgets/elevated_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/loc_data.dart';

import 'dependency.dart';

Widget buildBottomSheet(BuildContext context, LocationData locationData) {
  return ListTile(
    title: Text(locationData.data.buildingName),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Street: ${locationData.data.street}"),
        Text("Survey: ${locationData.data.surveyDetails}"),
        Text("Latitude: ${locationData.latitude}"),
        Text("Longitude: ${locationData.longitude}"),
        Text("Status: ${locationData.status}"),
      ],
    ),
  );
}

showCustomSheet(context, LocationData locData) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) {
      return buildBottomSheet(context, locData);
    },
  );
}

void toast(BuildContext context, String text, {bool isError = false}) {
  SchedulerBinding.instance.addPostFrameCallback((_) {
    try {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: isError ? Colors.red : null,
        content: Text(
          ( text.contains("401 Unauthorized") && text.contains("Unexpected character")) ? "Le serveur est en panne. Veuillez réessayer plus tard.":text,
          style: getTextTheme(context).bodyLarge?.copyWith(
              color: isError ? Colors.white : Colors.white,
              fontSize: Responsive.fontSize(context, 3)),
        ),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(50.0)),
      ));
    } catch (e) {
      debugPrint(e.toString());
    }
  });
}

void showOverlayToast(BuildContext context, String message) {
  final overlay = Overlay.of(context);
  if (overlay == null) return;

  final entry = OverlayEntry(
    builder: (_) => Positioned(
      bottom: 40,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);
  Future.delayed(const Duration(seconds: 3), entry.remove);
}


void logout(BuildContext context) {
  // Implement your logout functionality here
  // For example, clear session or navigate to login screen
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: ColorHelper.biege,
        title: Text(tr("logout")),
        content: Text(tr("logout_confirm")),
        actions: <Widget>[
          MyButton(
            gradient: LinearGradient(
                colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
            child: Text(tr("cancel"),
                style: getTextTheme(context)
                    .bodySmall
                    ?.copyWith(color: Colors.white)),
          ),
          MyButton(
            gradient: LinearGradient(
                colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
            onPressed: () {
              // Add your logout logic here
              context.read<AuthCubit>().logout();
              context.read<SurveyCubit>().clearDataOnLogout();
              openScreen(loginScreen, requiresAsInitial: true);
            },
            child: Text(
              'Logout',
              style: getTextTheme(context)
                  .bodySmall
                  ?.copyWith(color: Colors.white),
            ),
          ),
        ],
      );
    },
  );
}

void showLoader(BuildContext context) {
  SchedulerBinding.instance.addPostFrameCallback((_) {
    showDialog(
      context: getCtx(context)!,
      barrierDismissible: false,
      // Prevent users from dismissing the dialog by tapping outside
      builder: (BuildContext context) {
        return Center(
          child: buildLoader(context),
        );
      },
    );
  });
}

hideLoading(BuildContext context) {
  Navigator.of(context).pop();
}

Widget buildLoader(BuildContext context) {
  return LoadingAnimationWidget.fourRotatingDots(
    color: ColorHelper.orangeButton,
    size: 80,
  );
}
