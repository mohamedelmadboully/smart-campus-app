class ScheduleCourse {
  final String code;
  final String name;
  final int creditHours;
  final String year;
  final String semester;
  final List<String> prerequisites;

  const ScheduleCourse({
    required this.code,
    required this.name,
    required this.creditHours,
    required this.year,
    required this.semester,
    required this.prerequisites,
  });

  Map<String, dynamic> toMap() => {
    'code': code,
    'name': name,
    'creditHours': creditHours,
    'year': year,
    'semester': semester,
    'prerequisites': prerequisites,
  };

  factory ScheduleCourse.fromMap(Map<dynamic, dynamic> map) => ScheduleCourse(
    code: map['code'] as String,
    name: map['name'] as String,
    creditHours: map['creditHours'] as int,
    year: map['year'] as String,
    semester: map['semester'] as String,
    prerequisites: (map['prerequisites'] as List<dynamic>? ?? const [])
        .map((item) => item.toString())
        .toList(),
  );
}

class ScheduleSession {
  final String id;
  final String courseCode;
  final String courseName;
  final String type;
  final String day;
  final int period;
  final String location;
  final DateTime? changedDate;
  final String? originalDay;
  final int? originalPeriod;
  final DateTime? temporaryUntil;
  final DateTime? deadline;
  final String? taskTitle;

  const ScheduleSession({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.type,
    required this.day,
    required this.period,
    required this.location,
    this.changedDate,
    this.originalDay,
    this.originalPeriod,
    this.temporaryUntil,
    this.deadline,
    this.taskTitle,
  });

  ScheduleSession copyWith({
    String? day,
    int? period,
    String? location,
    DateTime? changedDate,
    String? originalDay,
    int? originalPeriod,
    DateTime? temporaryUntil,
    DateTime? deadline,
    String? taskTitle,
    bool clearTemporaryChange = false,
  }) {
    return ScheduleSession(
      id: id,
      courseCode: courseCode,
      courseName: courseName,
      type: type,
      day: day ?? this.day,
      period: period ?? this.period,
      location: location ?? this.location,
      changedDate: clearTemporaryChange ? null : changedDate ?? this.changedDate,
      originalDay: clearTemporaryChange ? null : originalDay ?? this.originalDay,
      originalPeriod: clearTemporaryChange
          ? null
          : originalPeriod ?? this.originalPeriod,
      temporaryUntil: clearTemporaryChange
          ? null
          : temporaryUntil ?? this.temporaryUntil,
      deadline: deadline ?? this.deadline,
      taskTitle: taskTitle ?? this.taskTitle,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'courseCode': courseCode,
    'courseName': courseName,
    'type': type,
    'day': day,
    'period': period,
    'location': location,
    'changedDate': changedDate?.millisecondsSinceEpoch,
    'originalDay': originalDay,
    'originalPeriod': originalPeriod,
    'temporaryUntil': temporaryUntil?.millisecondsSinceEpoch,
    'deadline': deadline?.millisecondsSinceEpoch,
    'taskTitle': taskTitle,
  };

  factory ScheduleSession.fromMap(Map<dynamic, dynamic> map) => ScheduleSession(
    id: map['id'] as String,
    courseCode: map['courseCode'] as String,
    courseName: map['courseName'] as String,
    type: map['type'] as String,
    day: map['day'] as String,
    period: map['period'] as int,
    location: map['location'] as String,
    changedDate: map['changedDate'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(map['changedDate'] as int),
    originalDay: map['originalDay'] as String?,
    originalPeriod: map['originalPeriod'] as int?,
    temporaryUntil: map['temporaryUntil'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(map['temporaryUntil'] as int),
    deadline: map['deadline'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(map['deadline'] as int),
    taskTitle: map['taskTitle'] as String?,
  );
}
