import '../models/home_item_model.dart';

abstract class HomeRemoteDataSource {
  Future<HomeDataModel> fetchHomeData();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  @override
  Future<HomeDataModel> fetchHomeData() async {
    // Demo delay simulating async fetch (Hive + Realtime DB + REST API)
    await Future.delayed(const Duration(milliseconds: 300));

    return HomeDataModel(
      greeting: 'Good morning',
      dateLabel: 'Monday, March 24',
      userInitials: 'MY',
      termWeekLabel: 'WEEK 9 OF SPRING SEMESTER',
      heroTitle: 'Make today count.',
      heroSubtitle: 'You have 3 classes and one assignment due today.',
      classesTodayCount: 3,
      newUpdatesCount: 2,
      weather: const WeatherModel(
        temperature: 18,
        feelsLike: 17,
        condition: 'Partly cloudy',
        city: 'Alexandria, Egypt',
      ),
      upcomingClasses: const [
        ClassSessionModel(
          id: '1',
          day: 'Monday',
          startTime: '09:00',
          endTime: '10:30',
          title: 'Data Structures',
          courseCode: 'CS 204',
          location: 'Lecture Hall 2',
          accentColorHex: 0xFF0D9488,
        ),
        ClassSessionModel(
          id: '2',
          day: 'Monday',
          startTime: '11:00',
          endTime: '12:30',
          title: 'Database Systems',
          courseCode: 'IS 218',
          location: 'Lab 3',
          accentColorHex: 0xFFF97316,
        ),
        ClassSessionModel(
          id: '3',
          day: 'Monday',
          startTime: '14:00',
          endTime: '15:30',
          title: 'Probability & Statistics',
          courseCode: 'DS 221',
          location: 'Lecture Hall 4',
          accentColorHex: 0xFF6366F1,
        ),
      ],
      latestUpdates: [
        CampusUpdateModel(
          id: 'u1',
          badgeText: 'EX',
          title: 'Midterm examination schedule published',
          body:
              'The Spring 2026 midterm timetable is now live on the student portal. Please verify your assigned halls and bring your university ID to every exam.',
          timestamp: DateTime(2026, 3, 24, 8, 30),
          timeLabel: 'Today',
          department: 'Academic Affairs',
          isUnread: true,
        ),
        CampusUpdateModel(
          id: 'u2',
          badgeText: 'AC',
          title: 'ACM student chapter registration',
          body:
              'Registration for the Alexandria University ACM competitive programming track is open until Thursday. Weekly problem-solving sessions start next week in Lab 1.',
          timestamp: DateTime(2026, 3, 23, 15, 0),
          timeLabel: 'Yesterday',
          department: 'Student Activities',
          isUnread: true,
        ),
      ],
    );
  }
}
