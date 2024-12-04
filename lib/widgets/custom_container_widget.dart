import 'package:flutter/material.dart';
import 'package:survey_app/helper/color_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';

class CustomContainerWidget extends StatelessWidget {
  final String text;
  final Widget?child;
  final Color? color;

  const CustomContainerWidget({super.key, required this.text, this.child,this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Container(
        padding: EdgeInsets.all(Responsive.padding(context, 3)),
        decoration: BoxDecoration(
          // border: Border.all(color: Colors.grey,),
          borderRadius: BorderRadius.circular(Responsive.padding(context, 2)),
          border:  Border.all(color:  ColorHelper.cyan),
          color: color??ColorHelper.white

        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            child??const SizedBox(),
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: Responsive.fontSize(context, 3)),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: Responsive.padding(context, 5),
              color: Colors.blueGrey,

            ),
          ],
        ),
      ),
    );
  }
}