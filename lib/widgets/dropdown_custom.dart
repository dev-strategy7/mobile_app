import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:survey_app/helper/color_helper.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/responsive_helper.dart';

class MyDropdown extends StatefulWidget {
  final String? title;
  final String? hint;
  final String? selectedItem;
  final List<DropdownMenuItem<String>> items;
  final Function(String?) onChanged;

  const MyDropdown({
    super.key,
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
  Widget build(BuildContext context) {
    return Container(

      // padding: EdgeInsets.all(Responsive.padding(context, 1)),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color:ColorHelper.cyan),
        borderRadius: BorderRadius.circular(Responsive.padding(context, 2)),
      ),
      
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(vertical: 2), // Adjust vertical padding if necessary

        child: DropdownButton<String>(
          padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 2),vertical: Responsive.padding(context,2),),
          isExpanded: true,
          iconSize: Responsive.padding(context, 5),
          underline: Container(), // Removing the underline
          value: selectedItem,
          isDense: true,
          style: getTextTheme(context).bodyLarge?.copyWith(
            fontSize: Responsive.fontSize(context, 3),
            color: selectedItem != null ? Colors.black : Colors.grey, // Selected text in black, hint in grey
          ),

          selectedItemBuilder: (BuildContext context) {
            return menuList.map((item) {
              if (item.child is Padding) {
                Padding padding = item.child as Padding;
                if (padding.child is SizedBox) {
                  SizedBox sizedBox = padding.child as SizedBox;
                  if (sizedBox.child is Text) {
                    Text data = sizedBox.child as Text;
                    return Text(
                      data.data ?? '', // Use `data.data` for the text string
                      overflow: TextOverflow.ellipsis, // Truncate the text with ellipsis
                      softWrap: true, // Allow soft wrapping
                      maxLines: 1, // Limit to a single line
                      style: getTextTheme(context).bodyLarge?.copyWith(
                        fontSize: Responsive.fontSize(context, 3),
                        color: Colors.black, // Text color for the selected item
                      ),
                    );
                  }
                }
              }
              // Fallback in case the structure doesn't match
              return Text(
                selectedItem??"", // Placeholder for unexpected cases
              );
            }).toList();
          },

          items: menuList,
          itemHeight: null,
          onChanged: (String? selectedItemData) {
            setState(() {
              selectedItem = selectedItemData;
            });
            widget.onChanged(selectedItem);
          },
          hint: Text(
            widget.hint ?? 'Select an item',
            style: getTextTheme(context).bodyLarge?.copyWith(
              fontSize: Responsive.fontSize(context, 3),
              color: Colors.grey, // Hint text in grey
            ),
          ),

        ),
      ),
    );

  }

}
