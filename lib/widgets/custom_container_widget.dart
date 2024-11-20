import 'package:flutter/material.dart';
import 'package:survey_app/helper/responsive_helper.dart';

class CustomContainerWidget extends StatelessWidget {
  final String text;
  final Widget?child;

  const CustomContainerWidget({super.key, required this.text, this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: EdgeInsets.all(Responsive.padding(context, 3)),
        decoration: BoxDecoration(
          // border: Border.all(color: Colors.grey,),
          borderRadius: BorderRadius.circular(Responsive.padding(context, 2)),
          border:  Border.all(color: const Color.fromRGBO(60, 97, 47, 1)),
          color: Color.fromRGBO(130, 191, 68,1)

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
              color: Theme.of(context).colorScheme.primary,

            ),
          ],
        ),
      ),
    );
  }
}