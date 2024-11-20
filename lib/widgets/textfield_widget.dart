import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:survey_app/helper/color_helper.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/responsive_helper.dart';

class TextFieldWidget extends StatelessWidget {
  final FocusNode? focusNode;
  final Function(String)? onFieldSubmitted;
  final TextEditingController? controller;
  final TextCapitalization? textCapitalization;
  final bool? readOnly;
  final TextInputType? inputType;
  final Function(String)? onChange;
  final Function()? onTap;
  final String? Function(String?)? validate;
  final String labelText;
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
      this.floating = FloatingLabelBehavior.auto});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      cursorColor: Theme.of(context).primaryColor,
      focusNode: focusNode,
      textCapitalization: textCapitalization ?? TextCapitalization.sentences,
      onFieldSubmitted: onFieldSubmitted,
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
      style: getTextTheme(context).bodyMedium?.copyWith(fontSize: Responsive.fontSize(context, 3)),
      decoration: InputDecoration(
        hoverColor: hoverColor,
        prefixIcon: prefix,
        suffixIcon: suffix,
        suffixIconColor: isValid ? Theme.of(context).primaryColor :  Colors.red,
        contentPadding: contentPadding ??  EdgeInsets.symmetric(
          vertical: Responsive.fontSize(context, 3),
          horizontal: Responsive.boxW(context, 2),
        ),
        fillColor: fillColor,
        filled: fill,
        errorStyle: errorStyle ??  TextStyle(color: Colors.red,fontSize: Responsive.fontSize(context, 3)),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red),
          borderRadius: BorderRadius.circular(borderRadius ?? 10),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: enableColor ?? Colors.red),
          borderRadius: BorderRadius.circular(borderRadius ?? 10),
        ),
        // label: Padding(
        //     padding: const EdgeInsets.only(left: 5.0),
        //     child: centerLabel
        //         ? label
        //         : Text(
        //             labelText,
        //             maxLines: 1,
        //             overflow: TextOverflow.ellipsis,
        //             style: labelStyle ?? Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: Responsive.fontSize(context, 3),color: Colors.grey),
        //           )),
        labelText: labelText,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        labelStyle: TextStyle(
          letterSpacing: letterSpace,
          fontFamily: labelFontFamily ?? "openSans",
          color: color ?? Colors.grey,
          fontSize: fontSize ?? Responsive.fontSize(context, 3),
          fontWeight: fontWeight ?? FontWeight.w400,
        ),
        hintText: hintText,
        alignLabelWithHint: alignWithHint ?? true,
        hintStyle: TextStyle(
          fontFamily: textFontFamily ?? "openSans",
          color: color ?? Colors.grey,
          fontSize: fontSize ?? Responsive.fontSize(context, 3),
          fontWeight: fontWeight ?? FontWeight.w400,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: isValid ? (borderColor ??ColorHelper.paleGreen) : Colors.red, width: borderSize ?? 1),
          borderRadius: BorderRadius.circular(borderRadius ?? 10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide:
              BorderSide( color: ColorHelper.paleGreen, width: borderSize ?? 1),
          borderRadius: BorderRadius.circular(borderRadius ?? 10),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: ColorHelper.paleGreen, width: borderSize ?? 1),
          borderRadius: BorderRadius.circular(borderRadius ?? 10),
        ),
        floatingLabelStyle: getTextTheme(context).bodyMedium?.copyWith(color: Colors.red,fontSize: Responsive.fontSize(context, 3)),
        focusColor: Colors.red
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
  final Widget? suffix;
  final Widget? prefix;
  final Color?color;
  final Color? bgColor;
  final double?fontSize;
  final FontWeight? fontWeight;
  final Function()? onTap;
  final List<TextInputFormatter>? inputFormat;
  final FloatingLabelBehavior? floating;
  final FocusNode? focusNode;

  const TextFieldBox(
      {super.key,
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
        this.focusNode, this.color, this.fontWeight});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color:bgColor,
          borderRadius: BorderRadius.circular(10)),
      child: TextFormField(
        onTap: onTap,
        inputFormatters: inputFormat,
        controller: controller,
        focusNode: focusNode,
        onChanged: onChange,
        keyboardType: inputType,
        validator: validate,
        style: TextStyle(
          fontSize: fontSize ?? 16,
          fontFamily: "openSans",
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.w400,
        ),
        cursorColor: Colors.black,
        decoration: InputDecoration(
            suffixIcon: suffix,
            prefixIcon: prefix,
            contentPadding:
            const EdgeInsets.only(left: 12),
            border: InputBorder.none,
            labelText: labelText,
            labelStyle: TextStyle(
              fontFamily: "openSans",
              color: color ?? Theme.of(context).primaryColor,
              fontSize: fontSize ?? 14,
              fontWeight: fontWeight ?? FontWeight.w400,
            ),
            floatingLabelBehavior: floating),
      ),
    );
  }
/*red: 0.912, green: 0.934, blue: 0.942, alpha: 1*/
}
