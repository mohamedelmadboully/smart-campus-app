import 'package:flutter/material.dart';

import '../../features/announcements/data/services/announcements_service.dart';
import '../../features/auth/data/services/auth_service.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/campus/data/datasources/campus_remote_datasource.dart';
import '../../features/campus/data/repositories/campus_repository_impl.dart';
import '../../features/campus/domain/usecases/get_campuses_usecase.dart';
import '../../features/campus/presentation/cubit/campus_cubit.dart';
import '../../features/home/data/datasources/home_remote_datasource.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/usecases/get_home_data_usecase.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/usecases/get_profile_usecase.dart';
import '../../features/profile/domain/usecases/update_profile_usecase.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../theme/theme_cubit.dart';

/// Centralized dependency factories for the app's feature cubits and services.
class InjectionContainer {
  InjectionContainer._();

  static ThemeCubit createThemeCubit({
    ThemeMode initialMode = ThemeMode.light,
  }) => ThemeCubit(initialMode: initialMode);

  static AuthCubit createAuthCubit({bool autoDemoIfNoFirebase = false}) {
    final service = AuthService();
    return AuthCubit(
      authService: service,
      autoDemoIfNoFirebase: autoDemoIfNoFirebase,
    );
  }

  static AnnouncementsService createAnnouncementsService() =>
      AnnouncementsService();

  static HomeCubit createHomeCubit() {
    final dataSource = HomeRemoteDataSourceImpl();
    final repository = HomeRepositoryImpl(dataSource);
    return HomeCubit(GetHomeDataUseCase(repository));
  }

  static ProfileCubit createProfileCubit() {
    final dataSource = ProfileRemoteDataSourceImpl();
    final repository = ProfileRepositoryImpl(dataSource);
    return ProfileCubit(
      getProfileUseCase: GetProfileUseCase(repository),
      updateProfileUseCase: UpdateProfileUseCase(repository),
    );
  }

  static CampusCubit createCampusCubit() {
    final dataSource = CampusRemoteDataSourceImpl();
    final repository = CampusRepositoryImpl(dataSource);
    return CampusCubit(GetCampusesUseCase(repository));
  }
}
