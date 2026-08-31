class UserAccount {
  final int id;
  final String fullName;
  final String email;
  final String? bio;
  final String? contactNumber;
  final double? score;
  final List<String>? tags;
  final Map<String, dynamic>? settings;

  // Late final field for initialized summary header
  late final String accountHeader = _buildHeader();

  UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    this.bio,
    this.contactNumber,
    this.score,
    this.tags,
    this.settings,
  });

  /// Factory constructor demonstrating null-aware deserialization
  factory UserAccount.fromMap(Map<String, dynamic> map) {
    return UserAccount(
      id: map['id'] is int ? map['id'] as int : int.parse(map['id'].toString()),
      fullName: (map['name'] as String?) ?? 'Guest User',
      email: (map['email'] as String?) ?? 'unknown@domain.com',
      bio: map['bio'] as String?,
      contactNumber: map['contactNumber'] as String?,
      score: (map['score'] as num?)?.toDouble(),
      tags: (map['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      settings: map['settings'] as Map<String, dynamic>?,
    );
  }

  String _buildHeader() => 'User #$id: $fullName ($email)';

  void printSummary() {
    print('----------------------------------------------------');
    print('  Summary Header : $accountHeader');
    print('  User ID        : $id');
    print('  Full Name      : $fullName');
    print('  Email Address  : $email');
    print('  Biography      : ${bio ?? "[No bio available]"}');
    print('  Contact Number : ${contactNumber ?? "[Not provided]"}');

    // Null safety with formatting
    String scoreText = score != null ? score!.toStringAsFixed(1) : 'No Rating';
    print('  User Score     : $scoreText ⭐');

    // Null safe collection access
    int tagCount = tags?.length ?? 0;
    String tagString =
        (tags != null && tags!.isNotEmpty) ? tags!.join(', ') : '[No tags]';
    print('  Tags ($tagCount)        : $tagString');

    // Safe nested map navigation
    String theme = settings?['theme']?.toString() ?? 'Default Dark';
    bool alertEnabled = (settings?['alerts'] as bool?) ?? false;
    print('  Settings       : Theme: $theme | Alerts: $alertEnabled');
    print('----------------------------------------------------');
  }
}
