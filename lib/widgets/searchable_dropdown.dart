import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';

class SearchableDropdown extends StatefulWidget {
  final String? title;
  final String? hint;
  final String? selectedItem;
  final List<DropdownMenuItem<String>> items;
  final Function(String?) onChanged;

  const SearchableDropdown({
    super.key,
    this.title,
    required this.items,
    required this.onChanged,
    this.hint,
    this.selectedItem,
  });

  @override
  _SearchableDropdownState createState() => _SearchableDropdownState();
}

class _SearchableDropdownState extends State<SearchableDropdown> {
  String? selectedItem;
  List<DropdownMenuItem<String>> menuList = [];
  final TextEditingController _controller = TextEditingController();
  bool _isDropdownOpen = false;
  List<Map<String, String>> _filteredItems =
      []; // Store both 'value' and 'displayText'

  @override
  void initState() {
    super.initState();
    menuList = widget.items;
    selectedItem = widget.selectedItem;
    // Populate filteredItems with both value and displayText
    _filteredItems = widget.items.map((item) {
      return {
        "value": item.value ?? "", // Store the original value
        "displayText": (item.child as Padding).child is SizedBox &&
                ((item.child as Padding).child as SizedBox).child is Text
            ? (((item.child as Padding).child as SizedBox).child as Text)
                    .data ??
                ""
            : "", // Extracted text for display
      };
    }).toList();
  }

  void _clearTextField() {
    setState(() {
      _controller.clear();
      _filteredItems = widget.items.map((item) {
        return {
          "value": item.value ?? "",
          "displayText": (item.child as Padding).child is SizedBox &&
                  ((item.child as Padding).child as SizedBox).child is Text
              ? (((item.child as Padding).child as SizedBox).child as Text)
                      .data ??
                  ""
              : "",
        };
      }).toList();
      selectedItem = null;
    });
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _isDropdownOpen = !_isDropdownOpen;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.black),
              borderRadius:
                  BorderRadius.circular(Responsive.padding(context, 1.5)),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.padding(context, 2),
              vertical: Responsive.padding(context, 5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: selectedItem != null
                      ? _buildSelectedItem(context)
                      : Text(
                          widget.hint ?? 'Select an item',
                          style: getTextTheme(context).bodyLarge?.copyWith(
                                fontSize: Responsive.fontSize(context, 3),
                                color: Colors.grey,
                              ),
                        ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  size: Responsive.padding(context, 5),
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),
        if (_isDropdownOpen)
          Container(
            color: ColorHelper.white,
            height: Responsive.boxH(context, 50),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(Responsive.padding(context, 2)),
                  child: TextField(
                    controller: _controller,
                    onChanged: (search) {
                      setState(() {
                        _filteredItems = widget.items.where((item) {
                          if (item.child is Padding) {
                            Padding padding = item.child as Padding;
                            if (padding.child is SizedBox) {
                              SizedBox sizedBox = padding.child as SizedBox;
                              if (sizedBox.child is Text) {
                                Text textWidget = sizedBox.child as Text;
                                return textWidget.data!
                                    .toLowerCase()
                                    .contains(search.toLowerCase());
                              }
                            }
                          }
                          return false;
                        }).map((item) {
                          return {
                            "value": item.value ?? "",
                            "displayText": (item.child as Padding).child
                                        is SizedBox &&
                                    ((item.child as Padding).child as SizedBox)
                                        .child is Text
                                ? (((item.child as Padding).child as SizedBox)
                                            .child as Text)
                                        .data ??
                                    ""
                                : "",
                          };
                        }).toList();
                      });
                    },
                    decoration: InputDecoration(
                      labelText: tr("search"),
                      border: OutlineInputBorder(),
                      suffixIcon: _controller.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear),
                              onPressed: _clearTextField,
                            )
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(_filteredItems[index]["displayText"] ?? ""),
                        onTap: () {
                          setState(() {
                            selectedItem = _filteredItems[index]
                                ["value"]; // Pass only item.value on selection
                            // _controller.text = selectedItem ?? "";
                            _isDropdownOpen = false;
                          });
                          widget.onChanged(
                              selectedItem); // Send the original value
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// **Displays the selected item just like in `MyDropdown`**
  Widget _buildSelectedItem(BuildContext context) {
    DropdownMenuItem<String>? selectedMenuItem = menuList.firstWhere(
      (item) => item.value == selectedItem,
      orElse: () => DropdownMenuItem(value: "", child: Text("")),
    );

    if (selectedMenuItem.child is Padding) {
      Padding padding = selectedMenuItem.child as Padding;
      if (padding.child is SizedBox) {
        SizedBox sizedBox = padding.child as SizedBox;
        if (sizedBox.child is Text) {
          Text textWidget = sizedBox.child as Text;
          return Text(
            textWidget.data ?? '',
            overflow: TextOverflow.ellipsis,
            softWrap: true,
            maxLines: 1,
            style: getTextTheme(context).bodyLarge?.copyWith(
                  fontSize: Responsive.fontSize(context, 3),
                  color: Colors.black,
                ),
          );
        }
      }
    }

    return Text(
      selectedItem ?? "",
      overflow: TextOverflow.ellipsis,
      softWrap: true,
      maxLines: 1,
      style: getTextTheme(context).bodyLarge?.copyWith(
            fontSize: Responsive.fontSize(context, 3),
            color: Colors.black,
          ),
    );
  }
}
