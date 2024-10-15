import 'package:flutter/material.dart';
import 'package:survey_app/helper/responsive_helper.dart';

class MyDropdown extends StatefulWidget {
  final String? title;
  final String? hint;
  final String? selectedItem;
  final List<DropdownMenuItem<String>> items;
  final Function(String?) onChanged;

  const MyDropdown({super.key,  this.title, required this.items, required this.onChanged,this.hint,this.selectedItem});

  @override
  MyDropdownState createState() => MyDropdownState();
}

class MyDropdownState extends State<MyDropdown> {
   String? selectedItem='0';
   List<DropdownMenuItem<String>> menuList = [];

   @override
  void initState() {
     menuList.clear();
     menuList = widget.items;
     if(widget.hint!=null ){
       menuList.insert(0,DropdownMenuItem(value: widget.hint??"0",child: Text(widget.hint??"0"),));
     }
    selectedItem = widget.selectedItem??widget.items[0].value;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Responsive.padding(context, 1)),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).primaryColor),
        borderRadius: BorderRadius.circular(Responsive.padding(context, 2)),
      ),
      child: DropdownButton<String>(
        padding: EdgeInsets.symmetric(horizontal: 6),
        isExpanded: true,
        underline: Container(),
        value: selectedItem,
        items: menuList,
        onChanged: (String? selectedItemData) {
          setState(() {
            selectedItem = selectedItemData;
          });
          widget.onChanged(selectedItem);
        },
        hint: Text(widget.hint??'Select an item'),
      ),
    );
  }
}
