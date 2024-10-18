
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/get_all_form_data.dart';
import 'package:survey_app/model/loc_data.dart';
import 'package:survey_app/view/survey_detail_screen.dart';
import 'package:survey_app/view_model/auth_view_model.dart';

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

showCustomSheet(context,LocationData locData){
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
          text,
          style: getTextTheme(context).bodyLarge?.copyWith(color: isError ? Colors.white : Colors.white,
            fontSize: Responsive.fontSize(context, 3)
        ),),
        behavior: SnackBarBehavior.floating,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(50.0)),
      ));
    } catch (e) {
      debugPrint(e.toString());
    }
  });
}

void logout(BuildContext context) {
  // Implement your logout functionality here
  // For example, clear session or navigate to login screen
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title:  Text(tr("logout")),
        content:Text(tr("logout_confirm")),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
            child: Text(tr("cancel")),
          ),
          TextButton(
            onPressed: () {
              // Add your logout logic here
              context.read<AuthViewModel>().logout();
           openScreen(loginScreen,requiresAsInitial: true);

            },
            child: const Text('Logout'),
          ),
        ],
      );
    },
  );
}

void showLoader(BuildContext context) {
  SchedulerBinding.instance.addPostFrameCallback((_) {
    showDialog(
      context: context,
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
  return Center(
    child: LoadingAnimationWidget.fourRotatingDots(
      color: Colors.purple,
      size: 80,
    ),
  );
}

