import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/widgets/app_bottom_nav_bar.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'features/campus/presentation/pages/campus_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => InjectionContainer.createThemeCubit()),
        BlocProvider(create: (_) => InjectionContainer.createHomeCubit()),
        BlocProvider(create: (_) => InjectionContainer.createProfileCubit()),
        BlocProvider(create: (_) => InjectionContainer.createCampusCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Smart Campus App',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: const AppShell(),
          );
        },
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const int _homeNavIndex = 0;
  static const int _profileNavIndex = 4;
  static const int _campusNavIndex = 3;

  int _navIndex = _homeNavIndex;

  int get _stackIndex {
    if (_navIndex == _profileNavIndex) return 2;
    if (_navIndex == _campusNavIndex) return 1;
    return 0;
  }

  void _openTab(int index) {
    if (index == _homeNavIndex ||
        index == _campusNavIndex ||
        index == _profileNavIndex) {
      setState(() => _navIndex = index);
      return;
    }

    const labels = {1: 'Schedule', 2: 'Announcements', 3: 'Campus Info'};
    _notifyComingSoon(labels[index] ?? 'Screen');
  }

  void _openSection(String section) {
    const indices = {'Schedule': 1, 'Announcements': 2, 'Campus Info': 3};
    final index = indices[section];
    if (index == null) {
      _notifyComingSoon(section);
      return;
    }
    _openTab(index);
  }

  void _notifyComingSoon(String section) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$section screen will be connected here.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _stackIndex,
        children: [
          HomePage(
            onOpenProfile: () => _openTab(_profileNavIndex),
            onNavigateSection: _openSection,
          ),
          CampusPage(
            onOpenProfile: () => _openTab(_profileNavIndex),
            onOpenHome: () => _openTab(_homeNavIndex),
          ),
          ProfilePage(onOpenHome: () => _openTab(_homeNavIndex)),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _navIndex,
        onTap: _openTab,
      ),
    );
  }
}
