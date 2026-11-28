class UserProfileEntity {
  final String uid;
  final String fullName;
  final String email;
  final String photoUrl;
  final DateTime createdAt;
  final String statusLabel;
  final String studentId;
  final String faculty;
  final double currentGpa;
  final int creditsCompleted;
  final int totalCredits;

  const UserProfileEntity({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.photoUrl,
    required this.createdAt,
    required this.statusLabel,
    required this.studentId,
    required this.faculty,
    required this.currentGpa,
    required this.creditsCompleted,
    required this.totalCredits,
  });

  /// Derives 1–2 uppercase initials from [fullName] for avatar fallbacks.
  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfileEntity copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? photoUrl,
    DateTime? createdAt,
    String? statusLabel,
    String? studentId,
    String? faculty,
    double? currentGpa,
    int? creditsCompleted,
    int? totalCredits,
  }) {
    return UserProfileEntity(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      statusLabel: statusLabel ?? this.statusLabel,
      studentId: studentId ?? this.studentId,
      faculty: faculty ?? this.faculty,
      currentGpa: currentGpa ?? this.currentGpa,
      creditsCompleted: creditsCompleted ?? this.creditsCompleted,
      totalCredits: totalCredits ?? this.totalCredits,
    );
  }
}
