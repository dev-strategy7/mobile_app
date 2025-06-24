import 'package:flutter/material.dart';

IconData getSuffixIcon(FieldType fieldType) {
  switch (fieldType) {
    case FieldType.email:
      return Icons.email;
    case FieldType.password:
      return Icons.visibility_off; // Initially hidden for passwords
    case FieldType.phone:
      return Icons.phone;
    case FieldType.text:
    default:
      return Icons.text_fields;
  }
}

enum FieldType {
  email,
  password,
  phone,
  text,
  date,
  time,
  dropdown,
  tax,
  address
}
