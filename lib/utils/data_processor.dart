class DataProcessor {
  Map<String, dynamic> calculateWeeklyStats(
      List<Map<String, dynamic>> dailyHistory) {
    int walkingKm = 0, cyclingKm = 0, busKm = 0;

    for (var entry in dailyHistory) {
      walkingKm += (entry['walking'] as num).toInt();
      cyclingKm += (entry['cycling'] as num).toInt();
      busKm += (entry['bus'] as num).toInt();
    }

    final totalKm = walkingKm + cyclingKm + busKm;
    final averageKm =
        dailyHistory.isEmpty ? 0.0 : totalKm / dailyHistory.length;

    return {
      'walkingKm': walkingKm,
      'cyclingKm': cyclingKm,
      'busKm': busKm,
      'totalKm': totalKm,
      'averageKm': averageKm
    };
  }

  double calculateCarbonSaved(Map<String, dynamic> stats) {
    return stats['totalKm'] * 0.21;
  }

  String getActivityRecommendation(double averageKm) {
    if (averageKm < 5) return 'Try walking more!';
    if (averageKm < 10) return 'Good job! Keep going!';
    return 'Excellent activity!';
  }
}
