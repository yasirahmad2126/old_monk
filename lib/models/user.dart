class User {
  final int? id;
  final String name;
  final String email;
  final double balance;
  final int totalGamesPlayed;
  final int totalWins;
  final double totalEarnings;

  User({
    this.id,
    required this.name,
    required this.email,
    this.balance = 0,
    this.totalGamesPlayed = 0,
    this.totalWins = 0,
    this.totalEarnings = 0,
  });

  // Convert User to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'balance': balance,
      'total_games_played': totalGamesPlayed,
      'total_wins': totalWins,
      'total_earnings': totalEarnings,
    };
  }

  // Create User from Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      balance: map['balance'],
      totalGamesPlayed: map['total_games_played'],
      totalWins: map['total_wins'],
      totalEarnings: map['total_earnings'],
    );
  }

  // Create copy of User with updated fields
  User copyWith({
    int? id,
    String? name,
    String? email,
    double? balance,
    int? totalGamesPlayed,
    int? totalWins,
    double? totalEarnings,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      balance: balance ?? this.balance,
      totalGamesPlayed: totalGamesPlayed ?? this.totalGamesPlayed,
      totalWins: totalWins ?? this.totalWins,
      totalEarnings: totalEarnings ?? this.totalEarnings,
    );
  }
}
