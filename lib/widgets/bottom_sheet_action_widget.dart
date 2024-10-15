import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/widgets/elevated_button.dart';

class BottomSheetActionWidget extends StatelessWidget {
  const BottomSheetActionWidget(
      {super.key, required this.onCancel, required this.onSave});

  final Function() onCancel;
  final Function() onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Padding(
          padding:
              EdgeInsets.symmetric(vertical: Responsive.padding(context, 2)),
          child: Divider(
            color:Theme.of(context).primaryColor,
        ),),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: MyButton(

                borderRadius: BorderRadius.circular(Responsive.padding(context, 10)),
                gradient: LinearGradient(colors: [Colors.white,Colors.white]),
                  borderColor: Theme.of(context).primaryColor,
                  onPressed: onCancel,
                  child: Text(
                    tr("cancel"),
                    style: getTextTheme(context).bodyLarge?.copyWith(
                        color: Colors.black,
                        fontSize: Responsive.fontSize(context, 4)),
                  )),
            ),
            SizedBox(width: Responsive.boxW(context, 4),),
            Expanded(
              child: MyButton(
                  borderRadius: BorderRadius.circular(Responsive.padding(context, 10)),
                  // gradient: LinearGradient(colors: [Colors.green,Colors.green]),
                  onPressed: onSave,
                  child: Text(
                    tr("save"),
                    style: getTextTheme(context).bodyLarge?.copyWith(
                          color: Colors.white,
                          fontSize: Responsive.fontSize(context, 4),
                        ),
                  )),
            ),
          ],
        ),
        SizedBox(height: Responsive.boxW(context, 4),),

      ],
    );
  }
}
