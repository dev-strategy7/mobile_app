import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/widgets/elevated_button.dart';

class BottomSheetActionWidget extends StatelessWidget {
  const BottomSheetActionWidget(
      {super.key,
      required this.onCancel,
      required this.onSave,
      required this.areAllFieldsFilled});

  final Function() onCancel;
  final Function() onSave;
  final bool areAllFieldsFilled;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Padding(
            padding:
                EdgeInsets.symmetric(vertical: Responsive.padding(context, 2))),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.padding(context, 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: MyButton(
                    borderRadius:
                        BorderRadius.circular(Responsive.boxH(context, 1)),
                    gradient: const LinearGradient(
                        colors: [Colors.white, Colors.white]),
                    borderColor: ColorHelper.borderButton,
                    onPressed: onCancel,
                    child: Padding(
                      padding: EdgeInsets.all(Responsive.fontSize(context, 2)),
                      child: Text(
                        tr("cancel"),
                        style: getTextTheme(context).bodySmall?.copyWith(
                            color: ColorHelper.buttonBrown,
                            fontSize: Responsive.fontSize(context,
                                DeviceType.isMobile(context) ? 4 : 2.5)),
                      ),
                    )),
              ),
              SizedBox(width: Responsive.boxW(context, 4)),
              Expanded(
                child: MyButton(
                  borderRadius:
                      BorderRadius.circular(Responsive.boxH(context, 1)),
                  gradient: const LinearGradient(colors: [
                    ColorHelper.buttonBrown,
                    ColorHelper.buttonBrown
                  ]),
                  borderColor: ColorHelper.borderButton,
                  onPressed:
                      onSave, // Disable button when fields are not filled
                  child: Padding(
                    padding: EdgeInsets.all(Responsive.fontSize(context, 2)),
                    child: Text(
                      tr("validate"),
                      style: getTextTheme(context).bodySmall?.copyWith(
                            color: Colors.white.withValues(
                                alpha: areAllFieldsFilled
                                    ? 1
                                    : 0.5), // Reduce opacity when disabled
                            fontSize: Responsive.fontSize(context,
                                DeviceType.isMobile(context) ? 4 : 2.5),
                          ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: Responsive.boxW(context, 4),
        ),
      ],
    );
  }
}
