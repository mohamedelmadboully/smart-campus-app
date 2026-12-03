import '../../domain/entities/campus_entity.dart';

sealed class CampusState {
  const CampusState();
}

class CampusInitial extends CampusState {
  const CampusInitial();
}

class CampusLoading extends CampusState {
  const CampusLoading();
}

class CampusLoaded extends CampusState {
  final List<CampusEntity> campuses;
  const CampusLoaded(this.campuses);
}

class CampusError extends CampusState {
  final String message;
  const CampusError(this.message);
}
