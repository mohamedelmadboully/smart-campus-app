import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_campuses_usecase.dart';
import 'campus_state.dart';

class CampusCubit extends Cubit<CampusState> {
  final GetCampusesUseCase getCampusesUseCase;

  CampusCubit(this.getCampusesUseCase) : super(const CampusInitial());

  Future<void> loadCampuses({bool showLoading = true}) async {
    if (showLoading) emit(const CampusLoading());
    try {
      final campuses = await getCampusesUseCase();
      emit(CampusLoaded(campuses));
    } catch (error) {
      emit(CampusError(error.toString()));
    }
  }
}
