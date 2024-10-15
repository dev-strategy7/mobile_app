// import 'package:flutter/material.dart';
//
// class DynamicForm extends StatefulWidget {
//   @override
//   _DynamicFormState createState() => _DynamicFormState();
// }
//
// class _DynamicFormState extends State<DynamicForm> {
//   // Example form fields list
//   List<FormFieldModel> formFields = [
//     FormFieldModel(label: "Name", fieldType: FieldType.textField),
//     FormFieldModel(label: "Age", fieldType: FieldType.int),
//     FormFieldModel(label: "Phone", fieldType: FieldType.phone),
//     FormFieldModel(label: "Date of Birth", fieldType: FieldType.date),
//     FormFieldModel(label: "Country", fieldType: FieldType.dropdown, dropdownOptions: ["USA", "India", "Canada"]),
//     FormFieldModel(label: "Agree to Terms", fieldType: FieldType.check),
//     // Add more fields as necessary
//   ];
//
//   // To store the form values dynamically
//   Map<String, dynamic> formData = {};
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Dynamic Form'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: ListView(
//           children: formFields.map((field) => buildField(field)).toList(),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           // Submit the form and print the collected data
//           formFields.forEach((field) {
//             formData[field.label] = field.value;
//           });
//           print(formData);
//         },
//         child: Icon(Icons.save),
//       ),
//     );
//   }
//
//   Widget buildField(FormFieldModel field) {
//     switch (field.fieldType) {
//       case FieldType.textField:
//         return buildTextField(field);
//       case FieldType.int:
//         return buildTextField(field, isNumber: true);
//       case FieldType.phone:
//         return buildTextField(field, isPhone: true);
//       case FieldType.dropdown:
//         return buildDropdown(field);
//       case FieldType.check:
//         return buildCheckbox(field);
//       case FieldType.date:
//         return buildDatePicker(field);
//       case FieldType.attach:
//         return buildAttachField(field); // Placeholder for attachment logic
//       case FieldType.location:
//         return buildLocationField(field); // Placeholder for location logic
//       default:
//         return SizedBox.shrink();
//     }
//   }
//
//   Widget buildTextField(FormFieldModel field, {bool isNumber = false, bool isPhone = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextField(
//         keyboardType: isNumber ? TextInputType.number : (isPhone ? TextInputType.phone : TextInputType.text),
//         onChanged: (value) {
//           field.value = value;
//         },
//         decoration: InputDecoration(
//           labelText: field.label,
//           border: OutlineInputBorder(),
//         ),
//       ),
//     );
//   }
//
//   Widget buildDropdown(FormFieldModel field) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: DropdownButtonFormField<String>(
//         value: field.value,
//         onChanged: (value) {
//           setState(() {
//             field.value = value;
//           });
//         },
//         items: field.dropdownOptions?.map((option) {
//           return DropdownMenuItem(
//             value: option,
//             child: Text(option),
//           );
//         }).toList(),
//         decoration: InputDecoration(
//           labelText: field.label,
//           border: OutlineInputBorder(),
//         ),
//       ),
//     );
//   }
//
//   Widget buildCheckbox(FormFieldModel field) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: CheckboxListTile(
//         title: Text(field.label),
//         value: field.value ?? false,
//         onChanged: (bool? value) {
//           setState(() {
//             field.value = value;
//           });
//         },
//       ),
//     );
//   }
//
//   Widget buildDatePicker(FormFieldModel field) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: ListTile(
//         title: Text(field.label),
//         subtitle: Text(field.value != null ? field.value.toString() : "Select Date"),
//         trailing: Icon(Icons.calendar_today),
//         onTap: () async {
//           DateTime? pickedDate = await showDatePicker(
//             context: context,
//             initialDate: DateTime.now(),
//             firstDate: DateTime(1900),
//             lastDate: DateTime.now(),
//           );
//           if (pickedDate != null) {
//             setState(() {
//               field.value = pickedDate;
//             });
//           }
//         },
//       ),
//     );
//   }
//
//   Widget buildAttachField(FormFieldModel field) {
//     // Logic for attachment
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: ListTile(
//         title: Text(field.label),
//         trailing: Icon(Icons.attach_file),
//         onTap: () {
//           // Handle file attachment logic here
//         },
//       ),
//     );
//   }
//
//   Widget buildLocationField(FormFieldModel field) {
//     // Logic for location
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: ListTile(
//         title: Text(field.label),
//         trailing: Icon(Icons.location_on),
//         onTap: () {
//           // Handle location picker logic here
//         },
//       ),
//     );
//   }
// }
