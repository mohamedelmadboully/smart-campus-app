import '../../domain/entities/home_item_entity.dart';

sealed class HomeState {
  const HomeState();
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final HomeDataEntity data;
  const HomeLoaded(this.data);
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
}