import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_home_data_usecase.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final GetHomeDataUseCase getHomeDataUseCase;

  HomeCubit(this.getHomeDataUseCase) : super(const HomeInitial());

  Future<void> loadHomeData({bool showLoading = true}) async {
    if (showLoading) {
      emit(const HomeLoading());
    }
    try {
      final data = await getHomeDataUseCase();
      emit(HomeLoaded(data));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  void markUpdateAsRead(String updateId) {
    final current = state;
    if (current is! HomeLoaded) return;

    final updatedList = current.data.latestUpdates
        .map((u) => u.id == updateId ? u.copyWith(isUnread: false) : u)
        .toList();
    final unreadCount = updatedList.where((u) => u.isUnread).length;

    emit(
      HomeLoaded(
        current.data.copyWith(
          latestUpdates: updatedList,
          newUpdatesCount: unreadCount,
        ),
      ),
    );
  }
}
