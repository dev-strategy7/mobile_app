import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';

import '../helper/font_helper.dart';

class MyDropdown extends StatefulWidget {
  final String? title;
  final String? hint;
  final Color? color;
  final String? selectedItem;
  final List<DropdownMenuItem<String>> items;
  final Function(String?) onChanged;

  const MyDropdown({
    super.key,
    this.color,
    this.title,
    required this.items,
    required this.onChanged,
    this.hint,
    this.selectedItem,
  });

  @override
  MyDropdownState createState() => MyDropdownState();
}

class MyDropdownState extends State<MyDropdown> {
  String? selectedItem;
  List<DropdownMenuItem<String>> menuList = [];

  @override
  void initState() {
    menuList.clear();
    menuList = widget.items;
    selectedItem = widget.selectedItem;
    super.initState();
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: widget.color ?? ColorHelper.editIcon),
        borderRadius: BorderRadius.circular(Responsive.padding(
            context, DeviceType.isMobile(context) ? 3 : 1.5)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal:
            Responsive.padding(context, DeviceType.isMobile(context) ? 4 : 2),
        vertical: Responsive.padding(
            context,
            DeviceType.isMobile(context)
                ? 3
                : 1.2), // Adjusted to prevent clipping
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: ColorHelper.biege,
          isExpanded: true,
          value: selectedItem,
          iconSize: Responsive.padding(context, 5),
          itemHeight: kMinInteractiveDimension, // Ensures enough vertical space
          alignment: Alignment.centerLeft,

          style: FontHelper.captionStyle(
              color: Colors.black, fontWeight: FontWeight.w400),
          selectedItemBuilder: (BuildContext context) {
            return menuList.map((item) {
              if (item.child is Padding) {
                final padding = item.child as Padding;
                if (padding.child is SizedBox) {
                  final sizedBox = padding.child as SizedBox;
                  if (sizedBox.child is Text) {
                    final text = sizedBox.child as Text;
                    return Text(text.data ?? '',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: FontHelper.bodyStyle(color: Colors.black));
                  }
                }
              }

              return Text(selectedItem ?? "");
            }).toList();
          },

          items: menuList,
          onChanged: (String? selectedItemData) {
            setState(() {
              selectedItem = selectedItemData;
            });
            widget.onChanged(selectedItemData);
          },

          hint: Text(widget.hint ?? 'Select an item',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FontHelper.captionStyle(
                  color: Colors.black, fontWeight: FontWeight.w400)),
        ),
      ),
    );
  }
}
