import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/di/injection_container.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/widgets/app_bottom_nav_bar.dart';
import 'features/admin/presentation/pages/admin_shell.dart';
import 'features/announcements/presentation/pages/announcements_page.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/campus/presentation/pages/campus_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/profile/presentation/cubit/profile_cubit.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'features/schedule/presentation/pages/schedule_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase when platform config (google-services.json / GoogleService-Info.plist) is present.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization skipped: $e');
  }

  // Initialize Hive for fully offline class schedule storage.
  await Hive.initFlutter();
  await Hive.openBox<Map>('registered_classes');
  await Hive.openBox<Map>('schedule_classes');
  await Hive.openBox<String>('schedule_settings');

  // Restore saved theme preference from SharedPreferences.
  final preferences = await SharedPreferences.getInstance();
  final savedTheme = preferences.getString('theme_mode');

  runApp(
    MyApp(
      initialThemeMode: savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light,
    ),
  );
}

class MyApp extends StatelessWidget {
  final ThemeMode initialThemeMode;
  final bool autoDemoIfNoFirebase;

  const MyApp({
    super.key,
    this.initialThemeMode = ThemeMode.light,
    this.autoDemoIfNoFirebase = false,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => InjectionContainer.createThemeCubit(
            initialMode: initialThemeMode,
          ),
        ),
        BlocProvider(
          create: (_) => InjectionContainer.createAuthCubit(
            autoDemoIfNoFirebase: autoDemoIfNoFirebase,
          ),
        ),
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
            routes: {
              AppRoutes.login: (_) => const LoginPage(),
              AppRoutes.home: (_) => const AppShell(),
            },
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}

/// Automatically restores the signed-in session across app restarts
/// and routes between [LoginPage] and [AppShell].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.read<ProfileCubit>().loadProfile(showLoading: false);
        }
      },
      builder: (context, state) {
        final Widget child;
        if (state is AuthInitial) {
          child = const Scaffold(
            key: ValueKey('auth_loading'),
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (state is AuthAuthenticated) {
          child = state.user.isAdmin
              ? const AdminShell(key: ValueKey('admin_shell'))
              : const AppShell(key: ValueKey('student_shell'));
        } else {
          child = const LoginPage(key: ValueKey('login_page'));
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (widget, animation) {
            return FadeTransition(opacity: animation, child: widget);
          },
          child: child,
        );
      },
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
  static const int _scheduleNavIndex = 1;
  static const int _announcementsNavIndex = 2;
  static const int _campusNavIndex = 3;
  static const int _profileNavIndex = 4;

  int _navIndex = _homeNavIndex;

  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().loadProfile();
  }

  void _openTab(int index) {
    if (index < 0 || index > _profileNavIndex) return;
    if (_navIndex == index) return;
    setState(() => _navIndex = index);
  }

  void _openSection(String section) {
    const indices = {
      'Home': _homeNavIndex,
      'Schedule': _scheduleNavIndex,
      'Announcements': _announcementsNavIndex,
      'Campus Info': _campusNavIndex,
      'Profile': _profileNavIndex,
    };
    final index = indices[section];
    if (index != null) {
      _openTab(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _navIndex,
        children: [
          HomePage(
            onOpenProfile: () => _openTab(_profileNavIndex),
            onNavigateSection: _openSection,
          ),
          const SchedulePage(),
          AnnouncementsPage(
            onOpenProfile: () => _openTab(_profileNavIndex),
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
