import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:survey_app/helper/responsive_helper.dart';

class CustomTabWidget extends StatefulWidget {
  const CustomTabWidget({
    super.key,
    required this.onChange,
  });

  final Function(int) onChange;

  @override
  _CustomTabWidgetState createState() => _CustomTabWidgetState();
}

class _CustomTabWidgetState extends State<CustomTabWidget> {
  int _selectedTab = 0; // To track which tab is selected

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Responsive.padding(context, 5),
          vertical: Responsive.padding(context, 5)),
      child: Row(
        children: [
          Expanded(
            child: SegmentedButton(
              style: SegmentedButton.styleFrom(
                backgroundColor: Colors.grey[200],
                foregroundColor: Colors.black,
                selectedForegroundColor: Colors.white,
                selectedBackgroundColor: Colors.green,
              ),
              segments:  <ButtonSegment>[
                ButtonSegment(
                    value: 0,
                    label:    Text(tr("details"),
                        style: TextStyle(fontSize: Responsive.fontSize(context, 4))),
                   ),
                ButtonSegment(
                    value: 1,
                    label:    Text(tr("files"),
                        style: TextStyle(fontSize: Responsive.fontSize(context, 4))),
          ),
              ],
              onSelectionChanged: (Set newSelection) {
                setState(() {
                  // By default there is only a single segment that can be
                  // selected at one time, so its value is always the first
                  // item in the selected set.
                  _selectedTab = newSelection.first;
                  widget.onChange.call(newSelection.first);
                });
              },
              selected: {_selectedTab},
            ),
          ),
        ],
      ),
    );
    Container(
      margin: EdgeInsets.all(Responsive.padding(context, 6)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Responsive.padding(context, 12)),
        border: Border.all(color: Colors.black.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          _buildTab(context, "details", 0),
          const VerticalDivider(thickness: 2),
          _buildTab(context, "files", 1),
        ],
      ),
    );
  }

  // Build a tab with tap detection
  Expanded _buildTab(BuildContext context, String title, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
            widget.onChange(_selectedTab);
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: _selectedTab == index
                ? Color(0xff1ecbe1).withOpacity(0.7)
                : null,
            borderRadius: _getBorderRadius(index),
          ),
          padding: EdgeInsets.only(
              left: Responsive.padding(context, 3),
              top: Responsive.padding(context, 3),
              bottom: Responsive.padding(context, 3)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tr(title),
                  style: TextStyle(fontSize: Responsive.fontSize(context, 4))),
            ],
          ),
        ),
      ),
    );
  }

  // Set different border radius for left and right tabs
  BorderRadius _getBorderRadius(int index) {
    if (index == 0) {
      return BorderRadius.only(
        topLeft: Radius.circular(Responsive.padding(context, 6)),
        bottomLeft: Radius.circular(Responsive.padding(context, 6)),
      );
    } else {
      return BorderRadius.only(
        topRight: Radius.circular(Responsive.padding(context, 6)),
        bottomRight: Radius.circular(Responsive.padding(context, 6)),
      );
    }
  }
}
