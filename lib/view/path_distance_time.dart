import 'package:REPAE/helper/dependency.dart';
import 'package:flutter/material.dart';

class RouteSummaryCard extends StatelessWidget {
  final String duration; // e.g. "8 min"
  final String distance; // e.g. "565 m"


  const RouteSummaryCard({
    required this.duration,
    required this.distance,


  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        children: [
          // Route Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Time and Distance
                Row(
                  children: [
                    Text(
                      "$duration min",
                      style: getTextTheme(context).bodyLarge?.copyWith(color:Color(0xFF1EC38B),fontWeight: FontWeight.bold)
                    ),
                    SizedBox(width: 8),
                    Text(
                      "$distance km",
                        style: getTextTheme(context).bodyLarge
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.directions_car, color: Colors.grey),
                    SizedBox(width: 6),
                    Text(
                      "Itinéraire le plus rapide",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Détails Button
          // TextButton.icon(
          //   onPressed: onDetailsTap,
          //   icon: Icon(Icons.remove_red_eye_outlined, size: 20),
          //   label: Text("Détails"),
          //   style: TextButton.styleFrom(
          //     foregroundColor: Color(0xFF1EC38B),
          //     shape: StadiumBorder(),
          //     side: BorderSide(color: Color(0xFF1EC38B)),
          //   ),
          // ),
          //
          // // Close Button
          // IconButton(
          //   onPressed: onClose,
          //   icon: Icon(Icons.close, color: Colors.grey),
          // ),
        ],
      ),
    );
  }
}
