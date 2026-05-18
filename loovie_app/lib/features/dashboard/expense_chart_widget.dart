import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class ExpenseChartWidget extends StatefulWidget {
  final String chartType; // 'daily', 'weekly', 'monthly'
  final Map<String, double> data; // date/week/month -> amount

  const ExpenseChartWidget({
    Key? key,
    required this.chartType,
    required this.data,
  }) : super(key: key);

  @override
  State<ExpenseChartWidget> createState() => _ExpenseChartWidgetState();
}

class _ExpenseChartWidgetState extends State<ExpenseChartWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.chartType == 'daily'
                ? 'Pengeluaran Harian'
                : widget.chartType == 'weekly'
                ? 'Pengeluaran Mingguan'
                : 'Pengeluaran Bulanan',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: widget.data.isEmpty
                ? Center(
                    child: Text(
                      'Tidak ada data',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: _getMaxValue(),
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              'Rp${NumberFormat('#,##0', 'id_ID').format(rod.toY.toInt())}',
                              const TextStyle(color: Colors.white),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 ||
                                  index >= widget.data.keys.length) {
                                return const Text('');
                              }
                              final label = widget.data.keys.elementAt(index);
                              // Shorten labels
                              final shortLabel = label.length > 5
                                  ? label.substring(0, 5)
                                  : label;
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  shortLabel,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(
                        widget.data.length,
                        (index) => BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: widget.data.values.elementAt(index),
                              color: const Color(0xFF6366F1),
                              width: 16,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  double _getMaxValue() {
    if (widget.data.isEmpty) return 1;
    final maxValue = widget.data.values.reduce((a, b) => a > b ? a : b);
    return maxValue * 1.2; // Add 20% padding
  }
}

class CategoryBreakdownChart extends StatelessWidget {
  final Map<String, double> categoryData; // category -> amount

  const CategoryBreakdownChart({Key? key, required this.categoryData})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengeluaran Berdasarkan Kategori',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (categoryData.isEmpty)
            Center(
              child: Text(
                'Tidak ada data',
                style: TextStyle(color: Colors.grey.shade500),
              ),
            )
          else
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: List.generate(categoryData.length, (index) {
                    final total = categoryData.values.reduce((a, b) => a + b);
                    final percentage =
                        (categoryData.values.elementAt(index) / total) * 100;
                    final colors = [
                      const Color(0xFF6366F1),
                      const Color(0xFF8B5CF6),
                      const Color(0xFFEC4899),
                      const Color(0xFFF97316),
                      const Color(0xFFFCD34D),
                    ];

                    return PieChartSectionData(
                      value: percentage,
                      color: colors[index % colors.length],
                      title: '${percentage.toStringAsFixed(1)}%',
                      radius: 50,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
          const SizedBox(height: 16),
          // Legend
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(categoryData.length, (index) {
              final category = categoryData.keys.elementAt(index);
              final amount = categoryData.values.elementAt(index);
              final colors = [
                const Color(0xFF6366F1),
                const Color(0xFF8B5CF6),
                const Color(0xFFEC4899),
                const Color(0xFFF97316),
                const Color(0xFFFCD34D),
              ];

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors[index % colors.length],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        category,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Text(
                      'Rp${NumberFormat('#,##0', 'id_ID').format(amount.toInt())}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
