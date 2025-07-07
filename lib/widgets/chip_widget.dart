// import 'package:flutter/material.dart';
//
// Widget buildFilterChips({
//   required String? selectedItems,
//   // required void Function(String key,  item) onRemove,
// }) {
//   return Wrap(
//     spacing: 8,
//     runSpacing: 8,
//     children: selectedItems.entries.map((entry) {
//       final key = entry.key;
//       final item = entry.value;
//
//       return Container(
//         padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 8.sp),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [ColorHelper.iceBlue, ColorHelper.lavenderBlue],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//           borderRadius: BorderRadius.circular(20.r),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(item.prefixIcon, size: 15.sp, color: ColorHelper.vividBlue),
//             Gap(10),
//             Flexible(
//               child: Text(
//                 item.name,
//                 maxLines: 3,
//                 overflow: TextOverflow.ellipsis,
//                 style: getTextTheme().bodyMedium?.copyWith(color: ColorHelper.black),
//               ),
//             ),
//             Gap(10),
//             GestureDetector(
//               onTap: () => onRemove(key, item),
//               child: Icon(Icons.close, size: 16.sp, color: Colors.black54),
//             ),
//           ],
//         ),
//       );
//     }).toList(),
//   );
// }