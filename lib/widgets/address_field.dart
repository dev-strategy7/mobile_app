import 'package:flutter/material.dart';

import '../helper/color_helper.dart';
import '../helper/font_helper.dart';
import '../helper/responsive_helper.dart';

buildAddressField(
  BuildContext context, {
  required String address,
  required String latitude,
  required String longitude,
  required VoidCallback onLocationTap,
}) {
  return Container(
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3EE), // light pinkish background
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 📍 Title Row
        Row(
          children: [
            Icon(Icons.store, color: Colors.black87),
            SizedBox(width: 8),
            Text("Localisation de l’entreprise",
                style: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: Colors.black)),
          ],
        ),

        SizedBox(height: 16),

        /// 🏢 Address Label
        Text.rich(
          TextSpan(
            text: "Adresse de l’entreprise ",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
              fontSize:DeviceType.isTablet(context) ?22 : null
                ),
            children: [
              // TextSpan(
              //   text: "*",
              //   style: TextStyle(color: Colors.red),
              // ),
            ],
          ),
        ),

        SizedBox(height: 8),

        /// 📬 Address Field (Box)
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black54),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  address,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                ),
              ),
              GestureDetector(
                onTap: onLocationTap,
                child: Icon(Icons.my_location, color: Colors.black54),
              ),
            ],
          ),
        ),

        SizedBox(height: 16),

        /// 🌐 Lat/Lng Fields
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Latitude", style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: DeviceType.isTablet(context)? 16:null)),
                SizedBox(height: 6),
                Container(
                  width: Responsive.boxW(context, 25),
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.padding(context, 2),
                    vertical: Responsive.padding(context, 2),
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black12),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                  child: Text(
                    latitude,
                    style: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
                  ),
                ),
              ],
            ),
            SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Longitude", style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: DeviceType.isTablet(context)? 16:null
                )),
                SizedBox(height: 6),
                Container(
                  width: Responsive.boxW(context, 25),
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.padding(context, 2),
                    vertical: Responsive.padding(context, 2),
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black12),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                  child: Text(
                    longitude,
                    style: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
