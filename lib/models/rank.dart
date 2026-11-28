class Rank {
  final String name;
  final double walkingThreshold;
  final double cyclingThreshold;
  final double busThreshold;
  final String badgeImageName;

  Rank({
    required this.name,
    required this.walkingThreshold,
    required this.cyclingThreshold,
    required this.busThreshold,
    required this.badgeImageName,
  });
}

class UserRanking {
  final double totalDistance;
  final double walkingDistance;
  final double cyclingDistance;
  final double busDistance;

  UserRanking({
    required this.totalDistance,
    required this.walkingDistance,
    required this.cyclingDistance,
    required this.busDistance,
  });

  // Factory method untuk membuat UserRanking dari Firestore
  factory UserRanking.fromFirestore(Map<String, dynamic> data) {
    return UserRanking(
      totalDistance: (data['total_distance'] ?? 0).toDouble(),
      walkingDistance: (data['total_distance_walking'] ?? 0).toDouble(),
      cyclingDistance: (data['total_distance_cycling'] ?? 0).toDouble(),
      busDistance: (data['total_distance_bus'] ?? 0).toDouble(),
    );
  }

  Rank getRank(List<Rank> ranks) {
    // Menentukan rank berdasarkan threshold
    return ranks.firstWhere(
      (rank) =>
          walkingDistance >= rank.walkingThreshold &&
          cyclingDistance >= rank.cyclingThreshold &&
          busDistance >= rank.busThreshold,
      orElse: () =>
          ranks.last, // Fallback ke rank terakhir jika tidak ada yang cocok
    );
  }
}
