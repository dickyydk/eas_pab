class DailyLog {
  final String date; // Format: YYYY-MM-DD
  int waterIntake;   // ml
  int waterTarget;   // ml
  int stepsWalked;   // steps
  int stepsTarget;   // steps
  int caloriesConsumed; // kcal
  int caloriesTarget;   // kcal

  DailyLog({
    required this.date,
    this.waterIntake = 0,
    this.waterTarget = 2000,
    this.stepsWalked = 0,
    this.stepsTarget = 8000,
    this.caloriesConsumed = 0,
    this.caloriesTarget = 2000,
  });

  factory DailyLog.fromJson(Map<String, dynamic> json) {
    return DailyLog(
      date: json['date'],
      waterIntake: json['waterIntake'] ?? 0,
      waterTarget: json['waterTarget'] ?? 2000,
      stepsWalked: json['stepsWalked'] ?? 0,
      stepsTarget: json['stepsTarget'] ?? 8000,
      caloriesConsumed: json['caloriesConsumed'] ?? 0,
      caloriesTarget: json['caloriesTarget'] ?? 2000,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'waterIntake': waterIntake,
      'waterTarget': waterTarget,
      'stepsWalked': stepsWalked,
      'stepsTarget': stepsTarget,
      'caloriesConsumed': caloriesConsumed,
      'caloriesTarget': caloriesTarget,
    };
  }
}
