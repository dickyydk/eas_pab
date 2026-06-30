import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/notification_service.dart';
import '../../tasks/models/task_model.dart';
import '../models/tracker_model.dart';

class TrackerProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final NotificationService _notificationService = NotificationService();

  List<Task> _tasks = [];
  bool _isLoading = false;
  String _errorMessage = '';
  bool _isOffline = false;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isOffline => _isOffline;

  // Trackers Harian
  DailyLog? _todayLog;
  DailyLog get todayLog => _todayLog ?? DailyLog(date: _getTodayDateString());

  // Statistik Mingguan
  List<dynamic> _weeklyStats = [];
  bool _isLoadingStats = false;
  List<dynamic> get weeklyStats => _weeklyStats;
  bool get isLoadingStats => _isLoadingStats;

  // Profil
  String _profileImagePath = '';
  String get profileImagePath => _profileImagePath;

  // Inisialisasi awal
  Future<void> initTracker() async {
    await loadDailyLog();
    await loadProfileImage();
    await loadTasks();
    await loadWeeklyStats();
  }

  String _getTodayDateString() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  // ----------------------------------------------------
  // LOGIKA TRACKER HARIAN (Local Storage & Notifications)
  // ----------------------------------------------------
  Future<void> loadDailyLog() async {
    final dateStr = _getTodayDateString();
    final prefs = await SharedPreferences.getInstance();
    final logJson = prefs.getString('daily_log_$dateStr');

    if (logJson != null) {
      try {
        _todayLog = DailyLog.fromJson(json.decode(logJson));
      } catch (e) {
        _todayLog = DailyLog(date: dateStr);
      }
    } else {
      _todayLog = DailyLog(date: dateStr);
    }
    notifyListeners();
  }

  Future<void> saveDailyLog() async {
    if (_todayLog == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'daily_log_${_todayLog!.date}',
      json.encode(_todayLog!.toJson()),
    );
    notifyListeners();
  }

  Future<void> addWater(int amount) async {
    final log = todayLog;
    final previousIntake = log.waterIntake;
    log.waterIntake += amount;
    
    // Kirim notifikasi jika target tercapai
    if (previousIntake < log.waterTarget && log.waterIntake >= log.waterTarget) {
      await _notificationService.showInstantNotification(
        id: 1,
        title: 'Target Hidrasi Tercapai! 💧',
        body: 'Hebat! Anda telah memenuhi target minum air sebesar ${log.waterTarget} ml hari ini.',
      );
    }
    await saveDailyLog();
    await _updateWeeklyStatsLocally();
  }

  Future<void> addSteps(int steps) async {
    final log = todayLog;
    final previousSteps = log.stepsWalked;
    log.stepsWalked += steps;

    // Kirim notifikasi jika target tercapai
    if (previousSteps < log.stepsTarget && log.stepsWalked >= log.stepsTarget) {
      await _notificationService.showInstantNotification(
        id: 2,
        title: 'Target Langkah Tercapai! 🚶‍♂️',
        body: 'Luar biasa! Anda telah mencapai target ${log.stepsTarget} langkah hari ini. Tetap aktif!',
      );
    }
    await saveDailyLog();
    await _updateWeeklyStatsLocally();
  }

  Future<void> addCalories(int calories) async {
    final log = todayLog;
    final previousCalories = log.caloriesConsumed;
    log.caloriesConsumed += calories;

    // Kirim notifikasi jika target tercapai
    if (previousCalories < log.caloriesTarget && log.caloriesConsumed >= log.caloriesTarget) {
      await _notificationService.showInstantNotification(
        id: 3,
        title: 'Target Kalori Tercapai! 🍎',
        body: 'Anda telah mencapai target asupan kalori sebesar ${log.caloriesTarget} kkal hari ini.',
      );
    }
    await saveDailyLog();
    await _updateWeeklyStatsLocally();
  }

  Future<void> updateGoals(int waterGoal, int stepsGoal, int caloriesGoal) async {
    final log = todayLog;
    log.waterTarget = waterGoal;
    log.stepsTarget = stepsGoal;
    log.caloriesTarget = caloriesGoal;
    await saveDailyLog();
    await _updateWeeklyStatsLocally();
  }

  // ----------------------------------------------------
  // LOGIKA TASKS / HEALTH TARGETS (Laravel API & Cache)
  // ----------------------------------------------------
  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    try {
      final rawData = await _apiService.getTargets();
      _tasks = rawData.map((t) => Task.fromJson(t)).toList();
      _isOffline = false;

      // Caching data ke lokal
      final tasksJson = json.encode(_tasks.map((t) => t.toJson()).toList());
      await prefs.setString('cached_tasks', tasksJson);
    } catch (e) {
      _isOffline = true;
      debugPrint('Koneksi API Gagal: $e. Memuat data cache lokal...');
      
      // Ambil data dari cache lokal jika offline
      final cachedJson = prefs.getString('cached_tasks');
      if (cachedJson != null) {
        final List decodedList = json.decode(cachedJson);
        _tasks = decodedList.map((t) => Task.fromJson(t)).toList();
      } else {
        _tasks = [];
        _errorMessage = 'Gagal memuat target dari server dan cache kosong.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(String title, String deadline) async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final newTaskMap = await _apiService.createTarget(title, deadline);
      final newTask = Task.fromJson(newTaskMap);
      _tasks.add(newTask);
      _isOffline = false;
      
      // Update cache
      final tasksJson = json.encode(_tasks.map((t) => t.toJson()).toList());
      await prefs.setString('cached_tasks', tasksJson);
      notifyListeners();
    } catch (e) {
      _isOffline = true;
      debugPrint('Menambahkan aktivitas offline: $e');

      // Offline mode: Tambahkan tugas ke list lokal dengan id sementara
      final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
      final offlineTask = Task(
        id: tempId,
        title: title,
        deadline: deadline,
        isCompleted: false,
      );
      _tasks.add(offlineTask);

      // Simpan ke cache lokal
      final tasksJson = json.encode(_tasks.map((t) => t.toJson()).toList());
      await prefs.setString('cached_tasks', tasksJson);
      notifyListeners();
    }
  }

  Future<void> toggleTaskStatus(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final task = _tasks[index];
    final newStatus = !task.isCompleted;

    // Optimistic UI update
    task.isCompleted = newStatus;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    try {
      if (id.startsWith('temp_')) {
        // Jika tugas dibuat saat offline, simpan saja di lokal dulu
        final tasksJson = json.encode(_tasks.map((t) => t.toJson()).toList());
        await prefs.setString('cached_tasks', tasksJson);
        return;
      }
      
      await _apiService.updateTargetStatus(id, newStatus);
      _isOffline = false;
      
      // Simpan ke cache
      final tasksJson = json.encode(_tasks.map((t) => t.toJson()).toList());
      await prefs.setString('cached_tasks', tasksJson);
    } catch (e) {
      _isOffline = true;
      debugPrint('Gagal sinkron status target: $e. Perubahan disimpan di lokal.');
      
      // Tetap update cache lokal untuk mode offline
      final tasksJson = json.encode(_tasks.map((t) => t.toJson()).toList());
      await prefs.setString('cached_tasks', tasksJson);
    }
  }

  // ----------------------------------------------------
  // LOGIKA GRAFIK STATISTIK (API + Local Storage Fallback)
  // ----------------------------------------------------
  Future<void> loadWeeklyStats() async {
    _isLoadingStats = true;
    notifyListeners();

    try {
      final data = await _apiService.getWeeklyStats();
      _weeklyStats = data;
      _isOffline = false;
    } catch (e) {
      _isOffline = true;
      debugPrint('Gagal memuat statistik online: $e. Membuat statistik lokal...');
      await _generateLocalWeeklyStats();
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  // Membuat statistik lokal jika server offline
  Future<void> _generateLocalWeeklyStats() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> localStats = [];
    final now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      
      // Ambil data log harian
      final logJson = prefs.getString('daily_log_$dateStr');
      int waterVal = 0;
      int stepsVal = 0;
      int calVal = 0;
      int waterTargetVal = 2000;
      int stepsTargetVal = 8000;
      int calTargetVal = 2000;

      if (logJson != null) {
        final Map<String, dynamic> parsed = json.decode(logJson);
        waterVal = parsed['waterIntake'] ?? 0;
        stepsVal = parsed['stepsWalked'] ?? 0;
        calVal = parsed['caloriesConsumed'] ?? 0;
        waterTargetVal = parsed['waterTarget'] ?? 2000;
        stepsTargetVal = parsed['stepsTarget'] ?? 8000;
        calTargetVal = parsed['caloriesTarget'] ?? 2000;
      }

      localStats.add({
        'date': dateStr,
        'water': waterVal,
        'waterTarget': waterTargetVal,
        'steps': stepsVal,
        'stepsTarget': stepsTargetVal,
        'calories': calVal,
        'caloriesTarget': calTargetVal,
        // Dihubungkan ke target Laravel (hitung dari target hari tersebut)
        'total_tasks': _tasks.where((t) => t.deadline.contains(dateStr) || t.deadline == "Hari ini" && i == 0).length,
        'completed_tasks': _tasks.where((t) => (t.deadline.contains(dateStr) || t.deadline == "Hari ini" && i == 0) && t.isCompleted).length,
      });
    }

    _weeklyStats = localStats;
  }

  // Update statistik lokal saat ada log baru diinput
  Future<void> _updateWeeklyStatsLocally() async {
    if (_isOffline) {
      await _generateLocalWeeklyStats();
    }
  }

  // ----------------------------------------------------
  // NATIVE CAMERA / PROFILE IMAGE STORAGE
  // ----------------------------------------------------
  Future<void> loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    _profileImagePath = prefs.getString('profile_image_path') ?? '';
    notifyListeners();
  }

  Future<void> saveProfileImage(String path) async {
    _profileImagePath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path', path);
    notifyListeners();
  }
}
