import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracker_provider.dart';

class StatistikPage extends StatefulWidget {
  const StatistikPage({super.key});

  @override
  State<StatistikPage> createState() => _StatistikPageState();
}

class _StatistikPageState extends State<StatistikPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TrackerProvider>(context, listen: false).loadWeeklyStats();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatDateToDay(String dateStr) {
    try {
      final parts = dateStr.split('-');
      if (parts.length < 3) return dateStr;
      final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      final weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
      return weekdays[date.weekday - 1];
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tracker = Provider.of<TrackerProvider>(context);
    final stats = tracker.weeklyStats;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Statistik Progres',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.tealAccent,
          labelColor: Colors.tealAccent,
          unselectedLabelColor: Colors.white70,
          isScrollable: true,
          tabs: const [
            Tab(text: "Langkah", icon: Icon(Icons.directions_run)),
            Tab(text: "Air Minum", icon: Icon(Icons.local_drink)),
            Tab(text: "Kalori", icon: Icon(Icons.restaurant)),
            Tab(text: "Target Laravel", icon: Icon(Icons.assignment)),
          ],
        ),
      ),
      body: tracker.isLoadingStats
          ? const Center(child: CircularProgressIndicator())
          : stats.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bar_chart_outlined, size: 64, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text(
                        "Belum ada data statistik minggu ini",
                        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => tracker.loadWeeklyStats(),
                        child: const Text("Muat Ulang"),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    // Steps tab
                    _buildChartTab(
                      title: "Grafik Langkah Mingguan",
                      subtitle: "Target rata-rata: 8000 langkah/hari",
                      color: Colors.green.shade600,
                      values: stats.map((s) => (s['steps'] as num).toDouble()).toList(),
                      targets: stats.map((s) => (s['stepsTarget'] as num).toDouble()).toList(),
                      days: stats.map((s) => _formatDateToDay(s['date'])).toList(),
                      unit: "langkah",
                    ),
                    // Water tab
                    _buildChartTab(
                      title: "Grafik Konsumsi Air",
                      subtitle: "Target hidrasi ideal: 2000 ml/hari",
                      color: Colors.cyan.shade600,
                      values: stats.map((s) => (s['water'] as num).toDouble()).toList(),
                      targets: stats.map((s) => (s['waterTarget'] as num).toDouble()).toList(),
                      days: stats.map((s) => _formatDateToDay(s['date'])).toList(),
                      unit: "ml",
                    ),
                    // Calories tab
                    _buildChartTab(
                      title: "Grafik Asupan Kalori",
                      subtitle: "Batas asupan ideal: 2000 kkal/hari",
                      color: Colors.orange.shade700,
                      values: stats.map((s) => (s['calories'] as num).toDouble()).toList(),
                      targets: stats.map((s) => (s['caloriesTarget'] as num).toDouble()).toList(),
                      days: stats.map((s) => _formatDateToDay(s['date'])).toList(),
                      unit: "kkal",
                    ),
                    // Laravel Tasks tab
                    _buildTasksChartTab(
                      title: "Statistik Penyelesaian Target Kesehatan",
                      subtitle: "Data tersinkronisasi dari Laravel",
                      stats: stats,
                    ),
                  ],
                ),
    );
  }

  Widget _buildChartTab({
    required String title,
    required String subtitle,
    required Color color,
    required List<double> values,
    required List<double> targets,
    required List<String> days,
    required String unit,
  }) {
    double maxVal = 100.0;
    for (var v in values) {
      if (v > maxVal) maxVal = v;
    }
    for (var t in targets) {
      if (t > maxVal) maxVal = t;
    }
    maxVal = (maxVal * 1.15).ceilToDouble(); // margin atas 15%

    double sum = values.fold(0, (prev, element) => prev + element);
    double average = values.isNotEmpty ? sum / values.length : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 24),

          // Custom Paint Graph Container
          Container(
            height: 250,
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: CustomPaint(
              painter: WeeklyChartPainter(
                values: values,
                targets: targets,
                days: days,
                maxVal: maxVal,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Resume metrics
          const Text("Ringkasan Minggu Ini", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  "Total Asupan",
                  "${sum.toInt()} $unit",
                  Icons.show_chart,
                  color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  "Rata-rata Harian",
                  "${average.toInt()} $unit",
                  Icons.trending_up,
                  color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTasksChartTab({
    required String title,
    required String subtitle,
    required List<dynamic> stats,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 24),

          // Tampilkan riwayat penyelesaian tugas per hari
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.length,
            itemBuilder: (context, index) {
              final stat = stats[index];
              final total = (stat['total_tasks'] ?? 0) as int;
              final completed = (stat['completed_tasks'] ?? 0) as int;
              double progress = total > 0 ? completed / total : 0.0;
              final dayName = _formatDateToDay(stat['date'] ?? '');

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.teal.shade50,
                        foregroundColor: Colors.teal.shade800,
                        child: Text(dayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stat['date'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      backgroundColor: Colors.grey.shade200,
                                      color: Colors.teal.shade600,
                                      minHeight: 8,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  "$completed/$total target",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            val,
            style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// Custom Painter untuk Menggambar Grafik Batang Premium
class WeeklyChartPainter extends CustomPainter {
  final List<double> values;
  final List<double> targets;
  final List<String> days;
  final double maxVal;
  final Color color;

  WeeklyChartPainter({
    required this.values,
    required this.targets,
    required this.days,
    required this.maxVal,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final paintTargetLine = Paint()
      ..color = Colors.indigo.withOpacity(0.4)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    double graphHeight = size.height - 30; // 30px untuk label hari
    double graphWidth = size.width - 40;  // 40px untuk label nilai di kanan
    int horizontalGridCount = 4;

    // 1. Gambar Grid Horizontal dan Nilai Y
    for (int i = 0; i <= horizontalGridCount; i++) {
      double y = graphHeight - (i * (graphHeight / horizontalGridCount));
      canvas.drawLine(Offset(0, y), Offset(graphWidth, y), paintLine);

      // Gambar label nilai Y
      double val = (i * (maxVal / horizontalGridCount));
      textPainter.text = TextSpan(
        text: val.toInt().toString(),
        style: TextStyle(color: Colors.grey.shade600, fontSize: 9),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(graphWidth + 6, y - textPainter.height / 2));
    }

    if (values.isEmpty) return;

    // 2. Gambar Grafik Batang (Values) dan Titik Target (Targets)
    double barSpacing = graphWidth / values.length;
    double barWidth = barSpacing * 0.45;

    for (int i = 0; i < values.length; i++) {
      double x = (i * barSpacing) + (barSpacing / 2);
      
      // Hitung tinggi batang
      double barHeight = (values[i] / maxVal) * graphHeight;
      double y = graphHeight - barHeight;

      // Draw Bar
      final barPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [color.withOpacity(0.5), color],
        ).createShader(Rect.fromLTRB(x - barWidth / 2, y, x + barWidth / 2, graphHeight))
        ..style = PaintingStyle.fill;

      // Gambar rounded rectangle bar
      RRect rrect = RRect.fromRectAndCorners(
        Rect.fromLTRB(x - barWidth / 2, y, x + barWidth / 2, graphHeight),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      );
      canvas.drawRRect(rrect, barPaint);

      // Draw Target (Garis target or dot)
      double targetY = graphHeight - ((targets[i] / maxVal) * graphHeight);
      canvas.drawLine(
        Offset(x - barSpacing * 0.25, targetY),
        Offset(x + barSpacing * 0.25, targetY),
        paintTargetLine,
      );

      // Draw Label Hari di sumbu X
      textPainter.text = TextSpan(
        text: days[i],
        style: const TextStyle(color: Colors.black87, fontSize: 10, fontWeight: FontWeight.bold),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - textPainter.width / 2, graphHeight + 10));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
