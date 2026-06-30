import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracker_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TrackerProvider>(context, listen: false).initTracker();
    });
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final deadlineController = TextEditingController(text: "Hari ini");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.add_task, color: Colors.teal),
            SizedBox(width: 10),
            Text("Tambah Target Baru"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Nama Target / Kebiasaan",
                hintText: "Contoh: Jalan pagi 15 menit",
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: deadlineController,
              decoration: const InputDecoration(
                labelText: "Deadline / Waktu",
                hintText: "Contoh: Hari ini, Besok, 19:00",
                prefixIcon: Icon(Icons.alarm),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                final trackerProvider = Provider.of<TrackerProvider>(context, listen: false);
                trackerProvider.addTask(
                  titleController.text.trim(),
                  deadlineController.text.trim(),
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  void _showSetGoalsDialog(BuildContext context) {
    final tracker = Provider.of<TrackerProvider>(context, listen: false);
    final waterController = TextEditingController(text: tracker.todayLog.waterTarget.toString());
    final stepsController = TextEditingController(text: tracker.todayLog.stepsTarget.toString());
    final caloriesController = TextEditingController(text: tracker.todayLog.caloriesTarget.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.edit_road, color: Colors.indigo),
            SizedBox(width: 10),
            Text("Sesuaikan Target Harian"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: waterController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Target Air (ml)",
                prefixIcon: Icon(Icons.local_drink),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: stepsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Target Langkah (Langkah)",
                prefixIcon: Icon(Icons.directions_run),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: caloriesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Target Kalori (kkal)",
                prefixIcon: Icon(Icons.restaurant),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final w = int.tryParse(waterController.text) ?? 2000;
              final s = int.tryParse(stepsController.text) ?? 8000;
              final c = int.tryParse(caloriesController.text) ?? 2000;
              tracker.updateGoals(w, s, c);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  void _showAddCaloriesDialog(BuildContext context) {
    final caloriesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.restaurant, color: Colors.orange),
            SizedBox(width: 10),
            Text("Tambah Asupan Kalori"),
          ],
        ),
        content: TextField(
          controller: caloriesController,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: "Jumlah Kalori (kkal)",
            hintText: "Contoh: 350",
            prefixIcon: Icon(Icons.add_box_outlined),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(caloriesController.text) ?? 0;
              if (val > 0) {
                Provider.of<TrackerProvider>(context, listen: false).addCalories(val);
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Tambah"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tracker = Provider.of<TrackerProvider>(context);
    final log = tracker.todayLog;

    // Hitung progress
    double waterProgress = log.waterTarget > 0 ? log.waterIntake / log.waterTarget : 0.0;
    double stepsProgress = log.stepsTarget > 0 ? log.stepsWalked / log.stepsTarget : 0.0;
    double caloriesProgress = log.caloriesTarget > 0 ? log.caloriesConsumed / log.caloriesTarget : 0.0;

    if (waterProgress > 1.0) waterProgress = 1.0;
    if (stepsProgress > 1.0) stepsProgress = 1.0;
    if (caloriesProgress > 1.0) caloriesProgress = 1.0;

    double overallProgress = (waterProgress + stepsProgress + caloriesProgress) / 3.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SehatKu',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
        ),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: "Atur Target Harian",
            icon: const Icon(Icons.settings_suggest),
            onPressed: () => _showSetGoalsDialog(context),
          ),
          IconButton(
            tooltip: "Refresh Data",
            icon: const Icon(Icons.refresh),
            onPressed: () {
              tracker.loadTasks();
              tracker.loadWeeklyStats();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        tooltip: "Tambah Target Aktivitas",
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await tracker.loadTasks();
          await tracker.loadWeeklyStats();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Offline Banner
              if (tracker.isOffline)
                Container(
                  width: double.infinity,
                  color: Colors.orange.shade800,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi_off, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text(
                        "Mode Offline: Menggunakan Data Cache",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.teal.shade700, Colors.teal.shade500],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Progres Kesehatan Hari Ini",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Circular Progress
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 100,
                              height: 100,
                              child: CircularProgressIndicator(
                                value: overallProgress,
                                strokeWidth: 10,
                                backgroundColor: Colors.white24,
                                color: Colors.tealAccent,
                              ),
                            ),
                            Text(
                              "${(overallProgress * 100).toInt()}%",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 30),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildMiniMetric(
                              Icons.local_drink,
                              Colors.cyanAccent,
                              "${log.waterIntake}/${log.waterTarget} ml",
                            ),
                            const SizedBox(height: 8),
                            _buildMiniMetric(
                              Icons.directions_walk,
                              Colors.greenAccent,
                              "${log.stepsWalked}/${log.stepsTarget} langkah",
                            ),
                            const SizedBox(height: 8),
                            _buildMiniMetric(
                              Icons.restaurant,
                              Colors.orangeAccent,
                              "${log.caloriesConsumed}/${log.caloriesTarget} kkal",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Tracker Section
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Pencatatan Harian",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),

                    // Grid-like trackers
                    Row(
                      children: [
                        // Water Card
                        Expanded(
                          child: _buildTrackerCard(
                            title: "Air Minum",
                            value: "${log.waterIntake} ml",
                            goal: "Target: ${log.waterTarget} ml",
                            color: Colors.cyan.shade50,
                            iconColor: Colors.cyan.shade700,
                            icon: Icons.local_drink,
                            progress: waterProgress,
                            buttonText: "+250 ml",
                            onTap: () => tracker.addWater(250),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Steps Card
                        Expanded(
                          child: _buildTrackerCard(
                            title: "Langkah Kaki",
                            value: "${log.stepsWalked}",
                            goal: "Target: ${log.stepsTarget}",
                            color: Colors.green.shade50,
                            iconColor: Colors.green.shade700,
                            icon: Icons.directions_walk,
                            progress: stepsProgress,
                            buttonText: "+1K Langkah",
                            onTap: () => tracker.addSteps(1000),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Calories Card (Full width)
                    _buildTrackerCard(
                      title: "Asupan Kalori Makanan",
                      value: "${log.caloriesConsumed} kkal",
                      goal: "Target harian: ${log.caloriesTarget} kkal",
                      color: Colors.orange.shade50,
                      iconColor: Colors.orange.shade800,
                      icon: Icons.restaurant,
                      progress: caloriesProgress,
                      buttonText: "+ Input Kalori Makanan",
                      onTap: () => _showAddCaloriesDialog(context),
                      isFullWidth: true,
                    ),

                    const SizedBox(height: 24),

                    // Tasks Section
                    const Text(
                      "Target Kebiasaan & Target Kesehatan",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    // Tasks list view
                    if (tracker.isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (tracker.tasks.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.assignment_turned_in_outlined, size: 48, color: Colors.grey),
                            SizedBox(height: 10),
                            Text(
                              "Belum ada target khusus hari ini.",
                              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              "Tap tombol '+' untuk menambahkan target baru.",
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: tracker.tasks.length,
                        itemBuilder: (context, index) {
                          final task = tracker.tasks[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              onTap: () => tracker.toggleTaskStatus(task.id),
                              leading: IconButton(
                                icon: Icon(
                                  task.isCompleted
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank,
                                  color: task.isCompleted ? Colors.teal.shade700 : Colors.grey,
                                  size: 26,
                                ),
                                onPressed: () => tracker.toggleTaskStatus(task.id),
                              ),
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  fontWeight: FontWeight.bold,
                                  color: task.isCompleted ? Colors.grey : Colors.black87,
                                ),
                              ),
                              subtitle: Row(
                                children: [
                                  const Icon(Icons.alarm, size: 14, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text(
                                    task.deadline,
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                  if (task.id.startsWith('temp_'))
                                    Container(
                                      margin: const EdgeInsets.only(left: 10),
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.shade100,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        "Lokal",
                                        style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold),
                                      ),
                                    )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniMetric(IconData icon, Color color, String label) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildTrackerCard({
    required String title,
    required String value,
    required String goal,
    required Color color,
    required Color iconColor,
    required IconData icon,
    required double progress,
    required String buttonText,
    required VoidCallback onTap,
    bool isFullWidth = false,
  }) {
    final cardContent = Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black54),
                    ),
                    Text(
                      value,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.shade200,
            color: iconColor,
            minHeight: 6,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 6),
          Text(
            goal,
            style: const TextStyle(fontSize: 11, color: Colors.black45),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: iconColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: iconColor.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: cardContent,
    );
  }
}

