import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ComplaintPieChart extends StatefulWidget {
  final Map<String, int> data;

  const ComplaintPieChart({
    super.key,
    required this.data,
  });

  @override
  State<ComplaintPieChart> createState() =>
      _ComplaintPieChartState();
}

class _ComplaintPieChartState
    extends State<ComplaintPieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.purple,
      Colors.teal,
      Colors.brown,
    ];

    final entries = widget.data.entries.toList();
    final int total = entries.fold(
      0,
          (sum, item) => sum + item.value,
    );

    final List<PieChartSectionData> sections =
    List.generate(entries.length, (index) {
      final item = entries[index];

      return PieChartSectionData(
        color: colors[index % colors.length],
        value: item.value.toDouble(),
        title: item.value.toString(),

        radius: touchedIndex == index ? 110 : 95,

        titleStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: touchedIndex == index ? 24 : 20,
        ),
      );
    });

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "🥧 Complaint Categories",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 280,
              child: Stack(
                alignment: Alignment.center,
                children: [

                  PieChart(
                    PieChartData(
                      centerSpaceRadius: 55,
                      sectionsSpace: 3,
                      borderData: FlBorderData(show: false),

                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                response == null ||
                                response.touchedSection == null) {
                              touchedIndex = -1;
                              return;
                            }

                            touchedIndex =
                                response.touchedSection!.touchedSectionIndex;
                          });
                        },
                      ),

                      sections: sections,
                    ),
                  ),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Text(
                        touchedIndex == -1
                            ? "Total"
                            : entries[touchedIndex].key,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        touchedIndex == -1
                            ? total.toString()
                            : entries[touchedIndex].value.toString(),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Wrap(
              spacing: 18,
              runSpacing: 12,
              children: List.generate(entries.length, (index) {
                final item = entries[index];

                final percent =
                ((item.value / total) * 100).toStringAsFixed(0);

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      "${item.key} ($percent%)",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}