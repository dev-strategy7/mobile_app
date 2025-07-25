import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../helper/dependency.dart';

class RouteSummaryCard extends StatefulWidget {
  final String duration;
  final String distance;
  final String? profile;
  final ValueChanged<String> onChangeRoute;

  const RouteSummaryCard({
    super.key,
    required this.duration,
    required this.distance,
    required this.onChangeRoute,
    this.profile,
  });

  @override
  State<RouteSummaryCard> createState() => _RouteSummaryCardState();
}

class _RouteSummaryCardState extends State<RouteSummaryCard> {
  late List<bool> isSelected;

  @override
  void initState() {
    super.initState();
    isSelected = [
      widget.profile == "driving-car",
      widget.profile == "foot-walking"
    ];
  }

  @override
  void didUpdateWidget(covariant RouteSummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Re-sync when profile updates from parent
    if (oldWidget.profile != widget.profile) {
      isSelected = [
        widget.profile == "driving-car",
        widget.profile == "foot-walking"
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCarSelected = isSelected[0];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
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
                    Text(widget.duration,
                        style: getTextTheme(context).bodyLarge?.copyWith(
                            color: const Color(0xFF1EC38B),
                            fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Text(widget.distance,
                        style: getTextTheme(context).bodyLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      isCarSelected
                          ? Icons.directions_car
                          : Icons.directions_walk,
                      color: Colors.grey,
                    ),
                    Text(
                      isCarSelected
                          ? "Itinéraire le plus rapide"
                          : "Itinéraire à pied",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 12),
                    ToggleButtons(
                      borderRadius: BorderRadius.circular(8),
                      selectedColor: Colors.white,
                      fillColor: Colors.blue,
                      color: Colors.grey,
                      isSelected: isSelected,
                      onPressed: (int index) {
                        setState(() {
                          final newProfile =
                          index == 0 ? "driving-car" : "foot-walking";
                          widget.onChangeRoute(newProfile);
                          isSelected = [index == 0, index == 1];
                        });
                      },
                      children: const [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Icons.directions_car),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Icons.directions_walk),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
