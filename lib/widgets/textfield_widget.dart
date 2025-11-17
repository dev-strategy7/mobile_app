import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../helper/font_helper.dart';

class TextFieldWidget extends StatelessWidget {
  final FocusNode? focusNode;
  final Function(String)? onFieldSubmitted;
  final VoidCallback? onEditingComplete;
  final TextEditingController? controller;
  final TextCapitalization? textCapitalization;
  final bool? readOnly;
  final TextInputType? inputType;
  final Function(String)? onChange;
  final Function()? onTap;
  final String? Function(String?)? validate;
  final String labelText;
  final bool isTab;
  final String? hintText;
  final bool centerLabel;
  final String? initialValue;
  final TextAlign? textAlign;
  final int? maxLine;
  final int? minLine;
  final Widget? label;
  final TextStyle? labelStyle;
  final double? fontSize;
  final double? borderRadius;
  final double? borderSize;
  final Color? color;
  final Color? borderColor;
  final Color? enableColor;
  final FontWeight? fontWeight;
  final Color? fillColor;
  final Color? hoverColor;
  final bool? fill;
  final double? letterSpace;
  final bool? obscure;
  final bool isValid;
  final Color? textFontColor;
  final String? textFontFamily;
  final String? labelFontFamily;
  final double? textFontSize;
  final FontWeight? textFontWeight;
  final bool? enable;
  final Widget? prefix;
  final bool? alignWithHint;
  final Widget? suffix;
  final List<String>? autofillHints;
  final List<TextInputFormatter>? inputFormat;
  final FloatingLabelBehavior? floating;
  final EdgeInsets? contentPadding;
  final TextStyle? errorStyle;
  const TextFieldWidget(
      {super.key,
        this.isTab = false,
      this.focusNode,
      this.onFieldSubmitted,
      this.suffix,
      this.inputFormat,
      this.enableColor,
      this.centerLabel = false,
      this.isValid = true,
      this.letterSpace,
      this.enable,
      this.textFontColor,
      this.textFontFamily,
      this.textFontSize,
      this.initialValue,
      this.textFontWeight,
      this.borderRadius,
      this.borderSize,
      this.fontWeight,
      this.fontSize,
      this.labelText = "",
      this.controller,
      this.textCapitalization,
      this.readOnly,
      this.onChange,
      this.onTap,
      this.inputType,
      this.validate,
      this.maxLine,
      this.hintText = "",
      this.textAlign,
      this.color,
      this.borderColor,
      this.fill,
      this.fillColor,
      this.hoverColor,
      this.obscure,
      this.minLine = 1,
      this.prefix,
      this.labelFontFamily,
      this.label,
      this.labelStyle,
      this.alignWithHint,
      this.autofillHints,
      this.contentPadding,
      this.errorStyle,
      this.floating = FloatingLabelBehavior.auto, this.onEditingComplete});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      cursorColor: Theme.of(context).primaryColor,
      focusNode: focusNode,
      textCapitalization: textCapitalization ?? TextCapitalization.sentences,
      onFieldSubmitted: onFieldSubmitted,
      onEditingComplete: onEditingComplete,
      scrollPadding: EdgeInsets.zero,
      enabled: enable ?? true,
      initialValue: initialValue,
      keyboardType: inputType ?? TextInputType.name,
      maxLines: maxLine,
      minLines: minLine ?? 1,
      obscureText: obscure ?? false,
      controller: controller,
      readOnly: readOnly ?? false,
      validator: validate,
      onChanged: onChange,
      onTap: onTap,
      autofillHints: autofillHints,
      textAlign: textAlign ?? TextAlign.start,
      inputFormatters: inputFormat,
      style: getTextTheme(context)
          .bodyMedium
          ?.copyWith(fontSize: Responsive.fontSize(context, isTab ? 2.5:3)),
      decoration: InputDecoration(
        hoverColor: hoverColor,
        prefixIcon: prefix,
        suffixIcon: suffix,
        suffixIconColor: isValid ? Theme.of(context).primaryColor : Colors.red,
        contentPadding: contentPadding ??
            EdgeInsets.symmetric(
              vertical: Responsive.fontSize(context, isTab ?1.3: 2),
              horizontal: Responsive.boxW(context, 2),
            ),
        fillColor: fillColor,
        filled: fill,
        errorStyle: errorStyle ??
            TextStyle(
                color: Colors.red, fontSize: Responsive.fontSize(context, 2)),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
          borderRadius: BorderRadius.circular(borderRadius ?? 3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enableColor ?? Colors.red),
          borderRadius: BorderRadius.circular(borderRadius ?? 3),
        ),

        labelText: labelText,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        labelStyle: TextStyle(
          letterSpacing: letterSpace,
          fontFamily: labelFontFamily ?? "Roboto",
          color: color ?? Colors.grey,
          fontSize: fontSize ?? Responsive.fontSize(context, isTab ? 2.5: 3),
          fontWeight: fontWeight ?? FontWeight.w400,
        ),
        hintText: hintText,
        alignLabelWithHint: alignWithHint ?? true,
        hintStyle: TextStyle(
          fontFamily: textFontFamily ?? "Roboto",
          color: color ?? Colors.grey,
          fontSize: fontSize ?? Responsive.fontSize(context, 3),
          fontWeight: fontWeight ?? FontWeight.w400,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: isValid ? (borderColor ?? Colors.black) : Colors.red,
          ),
          borderRadius: BorderRadius.circular(borderRadius ?? 3),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: isValid ? Colors.black : Colors.red),
          borderRadius: BorderRadius.circular(borderRadius ?? 3),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
          borderRadius: BorderRadius.circular(borderRadius ?? 3),
        ),
        // floatingLabelStyle: getTextTheme(context).bodyMedium?.copyWith(color: Colors.red,fontSize: Responsive.fontSize(context, 3)),
      ),
    );
  }
}

class TextFieldBox extends StatelessWidget {
  final TextEditingController? controller;
  final TextInputType? inputType;
  final Function(String)? onChange;
  final String? Function(String?)? validate;
  final String labelText;
  final bool isTab;
  final Widget? suffix;
  final Widget? prefix;
  final Color? color;
  final Color? bgColor;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Function()? onTap;
  final List<TextInputFormatter>? inputFormat;
  final FloatingLabelBehavior? floating;
  final FocusNode? focusNode;
  final int? maxLines;
  final bool?isRequired;

  const TextFieldBox({
    super.key,
    this.isTab = false,
    this.prefix,
    this.suffix,
    this.inputFormat,
    this.labelText = "",
    this.controller,
    this.onChange,
    this.inputType,
    this.fontSize,
    this.bgColor,
    this.validate,
    this.onTap,
    this.floating = FloatingLabelBehavior.auto,
    this.focusNode,
    this.color,
    this.fontWeight,
    this.maxLines, this.isRequired,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText.isNotEmpty)
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  labelText,
                  style:  FontHelper.captionStyle(isTab:isTab,color: Colors.black)
                ),
              ),
              isRequired==true ?
              Padding(
                padding: EdgeInsets.only(
                    left: Responsive.padding(context, 1)),
                child: Text(
                  '*',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize:
                    Responsive.fontSize(context, 5),
                  ),
                ),
              ):SizedBox.shrink(),
            ],
          ),
        Container(
          decoration: BoxDecoration(
            color: bgColor ?? Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: TextFormField(
            onTap: onTap,
            inputFormatters: inputFormat,
            controller: controller,
            focusNode: focusNode,
            onChanged: onChange,
            keyboardType: inputType ?? TextInputType.multiline,
            validator: validate,
            maxLines: maxLines ?? 5,
            style: TextStyle(
              fontSize: fontSize ?? 16,
              fontFamily: "Roboto",
              color: Colors.black87,
              fontWeight: fontWeight ?? FontWeight.w400,
            ),
            cursorColor: Colors.black,
            decoration: InputDecoration(
              suffixIcon: suffix,
              prefixIcon: prefix,
              hintText: labelText,
              hintStyle: TextStyle(
                color: Colors.grey.shade700,
                fontSize: fontSize ?? (isTab ?  18 : 12),
              ),
              contentPadding: const EdgeInsets.all(12),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}
