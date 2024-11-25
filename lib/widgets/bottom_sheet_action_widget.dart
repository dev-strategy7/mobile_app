import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:survey_app/helper/color_helper.dart';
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
          child: const Divider(
            color:  ColorHelper.paleGreen,
        ),),
        Padding(
          padding:
          EdgeInsets.symmetric(horizontal:Responsive.padding(context, 2), ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: MyButton(

                  borderRadius: BorderRadius.circular(Responsive.boxH(context, 1)),
                  gradient: const LinearGradient(colors: [Colors.white,Colors.white]),
                    borderColor: ColorHelper.orangeButton,
                    onPressed: onCancel,
                    child: Padding(
                      padding:  EdgeInsets.all(Responsive.fontSize(context, 2)),
                      child: Text(
                        tr("cancel"),
                        style: getTextTheme(context).bodyLarge?.copyWith(
                            color: Colors.black,
                            fontSize: Responsive.fontSize(context, 3)),
                      ),
                    )),
              ),
              SizedBox(width: Responsive.boxW(context, 4)),
              Expanded(
                child: MyButton(
                    borderRadius: BorderRadius.circular(Responsive.boxH(context, 1)),
                    gradient: const LinearGradient(colors: [ColorHelper.orangeButton,ColorHelper.orangeButton]),
                    borderColor: ColorHelper.orangeButton,
                    onPressed: onSave,
                    child: Padding(
                      padding:  EdgeInsets.all(Responsive.fontSize(context, 2)),
                      child: Text(
                        tr("save"),
                        style: getTextTheme(context).bodyLarge?.copyWith(
                              color: Colors.white,
                              fontSize: Responsive.fontSize(context, 3),
                            ),
                      ),
                    )),
              ),
            ],
          ),
        ),
        SizedBox(height: Responsive.boxW(context, 4),),

      ],
    );
  }
}
