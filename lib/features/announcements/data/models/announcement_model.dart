class Announcement {
  final String id;
  final String title;
  final String body;
  final int timestamp;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
  });

  factory Announcement.fromMap(String id, Map<dynamic, dynamic> map) {
    return Announcement(
      id: id,
      title: (map['title'] ?? '').toString().trim(),
      body: (map['body'] ?? '').toString().trim(),
      timestamp: _parseTimestamp(map['timestamp']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'timestamp': timestamp,
    };
  }

  // Handles int, double, or string values if someone adds data from Firebase Console.
  static int _parseTimestamp(dynamic raw) {
    if (raw is int) {
      return raw < 1000000000000 ? raw * 1000 : raw;
    }
    if (raw is double) {
      final value = raw.toInt();
      return value < 1000000000000 ? value * 1000 : value;
    }
    if (raw is String) {
      final asInt = int.tryParse(raw);
      if (asInt != null) {
        return asInt < 1000000000000 ? asInt * 1000 : asInt;
      }
      final parsedDate = DateTime.tryParse(raw);
      if (parsedDate != null) {
        return parsedDate.millisecondsSinceEpoch;
      }
    }
    return 0;
  }

  String formattedDate() {
    if (timestamp <= 0) return 'Just now';

    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1 && !diff.isNegative) return 'Just now';
    if (diff.inHours < 1 && !diff.isNegative) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24 && date.day == now.day && !diff.isNegative) {
      return '${diff.inHours}h ago';
    }

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour12 = date.hour == 0
        ? 12
        : (date.hour > 12 ? date.hour - 12 : date.hour);
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${months[date.month - 1]} ${date.day}, ${date.year} · $hour12:$minute $period';
  }
}
