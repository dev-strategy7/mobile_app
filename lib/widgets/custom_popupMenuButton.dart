import 'package:REPAE/helper/font_helper.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/responsive_helper.dart'as res;
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../helper/color_helper.dart';

class CustomPopupMenuButton<T> extends StatefulWidget {
  final List<T> items;
  final Function(T?)? onChanged;
  final Function(T)? onSelected;
  final T? selectedItem;
  final String? hint;
  final Widget? child;
  final Widget? icon;
  final String? tooltip;
  final Color? color;
  final Color? iconColor;
  final double? iconSize;
  final EdgeInsetsGeometry? padding;
  final PopupMenuPosition position;
  final bool enabled;
  final Color? surfaceTintColor;
  final Color? buttonColor;
  final Color? shadowColor;
  final double? elevation;
  final ShapeBorder? shape;
  final Clip clipBehavior;
  final Offset offset;
  final String Function(T)? itemDisplayText;

  const CustomPopupMenuButton({
    super.key,
    required this.items,
    this.buttonColor,
    this.onChanged,
    this.onSelected,
    this.selectedItem,
    this.hint,
    this.child,
    this.icon,
    this.tooltip,
    this.color,
    this.iconColor,
    this.iconSize,
    this.padding,
    this.position = PopupMenuPosition.over,
    this.enabled = true,
    this.surfaceTintColor,
    this.shadowColor,
    this.elevation,
    this.shape,
    this.clipBehavior = Clip.none,
    this.offset = Offset.zero,
    this.itemDisplayText,
  });

  @override
  State<CustomPopupMenuButton<T>> createState() =>
      _CustomPopupMenuButtonState<T>();
}

class _CustomPopupMenuButtonState<T> extends State<CustomPopupMenuButton<T>> {
  String _getDisplayText(T item) {
    if (widget.itemDisplayText != null) {
      return widget.itemDisplayText!(item);
    }
    return item.toString();
  }

  @override
  Widget build(BuildContext context) {
    // If child is provided, use it directly
    if (widget.child != null) {
      return PopupMenuButton<T>(
        color: widget.surfaceTintColor,
        itemBuilder: (BuildContext context) {
          return widget.items.map((item) {
            return PopupMenuItem<T>(
              value: item,
              textStyle: FontHelper.bodyStyle(
                  color: ColorHelper.text, fontWeight: FontWeight.w400),
              child: Text(_getDisplayText(item)),
            );
          }).toList();
        },
        onSelected: (value) {
          widget.onSelected?.call(value);
          widget.onChanged?.call(value);
        },
        child: widget.child,
        icon: widget.icon,
        tooltip: widget.tooltip,
        iconColor: widget.iconColor,
        iconSize: widget.iconSize,
        padding: widget.padding ?? EdgeInsetsGeometry.infinity,
        position: widget.position,
        enabled: widget.enabled,
        surfaceTintColor: widget.surfaceTintColor,
        shadowColor: widget.shadowColor,
        elevation: widget.elevation,
        shape: widget.shape,
        clipBehavior: widget.clipBehavior,
        initialValue: widget.selectedItem,
        offset: widget.offset,
      );
    }

    // Otherwise, create a dropdown-like button
    return PopupMenuButton<T>(
      color: widget.surfaceTintColor,
      itemBuilder: (BuildContext context) {
        return widget.items.map((item) {
          return PopupMenuItem<T>(
            value: item,
            textStyle: FontHelper.bodyStyle(
                color: ColorHelper.text, fontWeight: FontWeight.w400),
            child: SizedBox(width:res.DeviceType.isTablet(context) ? 100 : null,child: Text(_getDisplayText(item), style:TextStyle(fontSize: res.DeviceType.isTablet(context) ? 22 : null, fontWeight: FontWeight.w400),)),
          );
        }).toList();
      },
      onSelected: (value) {
        widget.onSelected?.call(value);
        widget.onChanged?.call(value);
      },
      initialValue: widget.selectedItem,
      tooltip: widget.tooltip,
      position: widget.position,
      enabled: widget.enabled,
      surfaceTintColor: widget.surfaceTintColor,
      shadowColor: widget.shadowColor,
      elevation: widget.elevation,
      shape: widget.shape,
      clipBehavior: widget.clipBehavior,
      offset: widget.offset,
      child: Container(
        padding: widget.padding ??
            EdgeInsets.symmetric(horizontal: 8.sp, vertical: 2.sp),
        decoration: BoxDecoration(
          color:
              widget.selectedItem != null ? widget.buttonColor : Colors.white,
          border: Border.all(color: widget.color ?? Colors.black),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
                widget.selectedItem != null
                    ? _getDisplayText(widget.selectedItem as T)
                    : widget.hint ?? 'Select item',
                style: FontHelper.captionStyle(
                  isTab: res.DeviceType.isTablet(context),
                    color: ColorHelper.textTitle, fontWeight: FontWeight.w400)),
Spacer(),            Icon(
              Icons.arrow_drop_down,
              color: widget.iconColor ?? Colors.grey,
              size: widget.iconSize ?? 24,
            ),
          ],
        ),
      ),
    );
  }
}

class CustomPopupMenuItem<T> {
  final T value;
  final Widget child;
  final bool enabled;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final MouseCursor? mouseCursor;
  final Widget? leading;
  final Widget? trailing;

  const CustomPopupMenuItem({
    required this.value,
    required this.child,
    this.enabled = true,
    this.height,
    this.padding,
    this.mouseCursor,
    this.leading,
    this.trailing,
  });

  // Helper constructors for common use cases
  CustomPopupMenuItem.text({
    required this.value,
    required String text,
    this.enabled = true,
    this.height,
    this.padding,
    this.mouseCursor,
    this.leading,
    this.trailing,
    TextStyle? textStyle,
  }) : child = Text(text, style: textStyle);

  CustomPopupMenuItem.icon({
    required this.value,
    required IconData icon,
    required String text,
    this.enabled = true,
    this.height,
    this.padding,
    this.mouseCursor,
    this.trailing,
    Color? iconColor,
    double? iconSize,
    TextStyle? textStyle,
  })  : child = Text(text, style: textStyle),
        leading = Icon(icon, color: iconColor, size: iconSize);
}
