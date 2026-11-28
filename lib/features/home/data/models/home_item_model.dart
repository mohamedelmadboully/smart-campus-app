import '../../domain/entities/home_item_entity.dart';

class HomeDataModel extends HomeDataEntity {
  const HomeDataModel({
    required super.greeting,
    required super.dateLabel,
    required super.userInitials,
    required super.termWeekLabel,
    required super.heroTitle,
    required super.heroSubtitle,
    required super.classesTodayCount,
    required super.newUpdatesCount,
    required super.weather,
    required super.upcomingClasses,
    required super.latestUpdates,
  });

  factory HomeDataModel.fromJson(Map<String, dynamic> json) {
    return HomeDataModel(
      greeting: json['greeting'] as String,
      dateLabel: json['date_label'] as String,
      userInitials: json['user_initials'] as String,
      termWeekLabel: json['term_week_label'] as String,
      heroTitle: json['hero_title'] as String,
      heroSubtitle: json['hero_subtitle'] as String,
      classesTodayCount: json['classes_today_count'] as int,
      newUpdatesCount: json['new_updates_count'] as int,
      weather: WeatherModel.fromJson(json['weather'] as Map<String, dynamic>),
      upcomingClasses: (json['upcoming_classes'] as List)
          .map((e) => ClassSessionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      latestUpdates: (json['latest_updates'] as List)
          .map((e) => CampusUpdateModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ClassSessionModel extends ClassSessionEntity {
  const ClassSessionModel({
    required super.id,
    required super.day,
    required super.startTime,
    required super.endTime,
    required super.title,
    required super.courseCode,
    required super.location,
    required super.accentColorHex,
  });

  factory ClassSessionModel.fromJson(Map<String, dynamic> json) {
    return ClassSessionModel(
      id: json['id'] as String,
      day: (json['day'] as String?) ?? 'Monday',
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      title: json['title'] as String,
      courseCode: json['course_code'] as String,
      location: json['location'] as String,
      accentColorHex: json['accent_color_hex'] as int,
    );
  }
}

class WeatherModel extends WeatherEntity {
  const WeatherModel({
    required super.temperature,
    required super.feelsLike,
    required super.condition,
    required super.city,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temperature: json['temperature'] as int,
      feelsLike: json['feels_like'] as int,
      condition: json['condition'] as String,
      city: json['city'] as String,
    );
  }
}

class CampusUpdateModel extends CampusUpdateEntity {
  const CampusUpdateModel({
    required super.id,
    required super.badgeText,
    required super.title,
    required super.body,
    required super.timestamp,
    required super.timeLabel,
    required super.department,
    required super.isUnread,
  });

  factory CampusUpdateModel.fromJson(Map<String, dynamic> json) {
    return CampusUpdateModel(
      id: json['id'] as String,
      badgeText: json['badge_text'] as String,
      title: json['title'] as String,
      body: (json['body'] as String?) ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int)
          : DateTime.now(),
      timeLabel: json['time_label'] as String,
      department: json['department'] as String,
      isUnread: json['is_unread'] as bool,
    );
  }
}
