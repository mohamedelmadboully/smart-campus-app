class HomeDataEntity {
  final String greeting;
  final String dateLabel;
  final String userInitials;
  final String termWeekLabel;
  final String heroTitle;
  final String heroSubtitle;
  final int classesTodayCount;
  final int newUpdatesCount;
  final WeatherEntity weather;
  final List<ClassSessionEntity> upcomingClasses;
  final List<CampusUpdateEntity> latestUpdates;

  const HomeDataEntity({
    required this.greeting,
    required this.dateLabel,
    required this.userInitials,
    required this.termWeekLabel,
    required this.heroTitle,
    required this.heroSubtitle,
    required this.classesTodayCount,
    required this.newUpdatesCount,
    required this.weather,
    required this.upcomingClasses,
    required this.latestUpdates,
  });

  HomeDataEntity copyWith({
    String? greeting,
    String? dateLabel,
    String? userInitials,
    String? termWeekLabel,
    String? heroTitle,
    String? heroSubtitle,
    int? classesTodayCount,
    int? newUpdatesCount,
    WeatherEntity? weather,
    List<ClassSessionEntity>? upcomingClasses,
    List<CampusUpdateEntity>? latestUpdates,
  }) {
    return HomeDataEntity(
      greeting: greeting ?? this.greeting,
      dateLabel: dateLabel ?? this.dateLabel,
      userInitials: userInitials ?? this.userInitials,
      termWeekLabel: termWeekLabel ?? this.termWeekLabel,
      heroTitle: heroTitle ?? this.heroTitle,
      heroSubtitle: heroSubtitle ?? this.heroSubtitle,
      classesTodayCount: classesTodayCount ?? this.classesTodayCount,
      newUpdatesCount: newUpdatesCount ?? this.newUpdatesCount,
      weather: weather ?? this.weather,
      upcomingClasses: upcomingClasses ?? this.upcomingClasses,
      latestUpdates: latestUpdates ?? this.latestUpdates,
    );
  }
}

class ClassSessionEntity {
  final String id;
  final String day;
  final String startTime;
  final String endTime;
  final String title;
  final String courseCode;
  final String location;
  final int accentColorHex;

  const ClassSessionEntity({
    required this.id,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.title,
    required this.courseCode,
    required this.location,
    required this.accentColorHex,
  });
}

class WeatherEntity {
  final int temperature;
  final int feelsLike;
  final String condition;
  final String city;

  const WeatherEntity({
    required this.temperature,
    required this.feelsLike,
    required this.condition,
    required this.city,
  });
}

class CampusUpdateEntity {
  final String id;
  final String badgeText;
  final String title;
  final String body;
  final DateTime timestamp;
  final String timeLabel;
  final String department;
  final bool isUnread;

  const CampusUpdateEntity({
    required this.id,
    required this.badgeText,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.timeLabel,
    required this.department,
    required this.isUnread,
  });

  CampusUpdateEntity copyWith({
    bool? isUnread,
  }) {
    return CampusUpdateEntity(
      id: id,
      badgeText: badgeText,
      title: title,
      body: body,
      timestamp: timestamp,
      timeLabel: timeLabel,
      department: department,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}
