import 'package:REPAE/helper/responsive_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';


class ReportingPieChart extends StatefulWidget {
  final List<MapEntry<String, dynamic>> data;

  const ReportingPieChart({super.key, required this.data});

  @override
  State<ReportingPieChart> createState() => _ReportingPieChartState();
}

class _ReportingPieChartState extends State<ReportingPieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final total = widget.data.fold<double>(
      0,
          (sum, item) => sum + (double.tryParse(item.value.toString()) ?? 0),
    );

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 260,
          child: PieChart(
            PieChartData(
              sectionsSpace: 1,
              centerSpaceRadius: 45,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  if (response != null && response.touchedSection != null) {
                    setState(() {
                      touchedIndex = response.touchedSection!.touchedSectionIndex;
                    });
                  } else {
                    setState(() => touchedIndex = -1);
                  }
                },
              ),
              sections: _generateSections(total),
            ),
          ),
        ),

        const SizedBox(height: 20),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(widget.data.length, (index) {
            final entry = widget.data[index];
            final value = double.tryParse(entry.value.toString()) ?? 0;
            final percent = total == 0 ? 0 : (value / total * 100);

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: _generateColor(index),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  "${tr(entry.key)} (${percent.toStringAsFixed(1)}%)",
                  style: TextStyle(
                      fontSize: DeviceType.isTablet(context) ? 20 : 14),
                )
              ],
            );
          }),
        ),

        if (touchedIndex != -1) ...[
          const SizedBox(height: 20),
          _buildSelectedValue(total),
        ],
      ],
    );
  }

  List<PieChartSectionData> _generateSections(double total) {
    return List.generate(widget.data.length, (index) {
      final entry = widget.data[index];
      final value = double.tryParse(entry.value.toString()) ?? 0;
      final percentage = total == 0 ? 0 : (value / total * 100);

      final isTouched = index == touchedIndex;

      return PieChartSectionData(
        color: _generateColor(index),
        radius: isTouched ? 70 : 55,
        title: "${percentage.toStringAsFixed(1)}%",
        titleStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: isTouched ? 18 : 14,
        ),
        value: value,
      );
    });
  }

  Widget _buildSelectedValue(double total) {
    final entry = widget.data[touchedIndex];
    final value = double.tryParse(entry.value.toString()) ?? 0;
    final percent = total == 0 ? 0 : (value / total * 100);

    return Column(
      children: [
        Text(
          tr(entry.key),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Value: $value",
          style: TextStyle(
            fontSize: 18,
            color: Colors.black54,
          ),
        ),
        Text(
          "Percentage: ${percent.toStringAsFixed(1)}%",
          style: TextStyle(
            fontSize: 18,
            color: Colors.black45,
          ),
        ),
      ],
    );
  }

  Color _generateColor(int index) {
    const colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.pink,
      Colors.indigo,
      Colors.teal,
      Colors.amber,
    ];

    return colors[index % colors.length];
  }
}


