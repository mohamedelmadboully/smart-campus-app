import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/services/auth_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService authService;
  StreamSubscription<AuthUser?>? _authSubscription;

  AuthCubit({
    required this.authService,
    bool autoDemoIfNoFirebase = false,
  }) : super(const AuthInitial()) {
    final existing = authService.currentUser;
    if (existing != null) {
      emit(AuthAuthenticated(existing));
    } else if (autoDemoIfNoFirebase && !authService.isFirebaseEnabled) {
      authService.enterDemoMode();
      emit(AuthAuthenticated(authService.currentUser!));
    } else {
      emit(const AuthUnauthenticated());
    }

    _authSubscription = authService.authStateChanges().listen((user) {
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthUnauthenticated());
      }
    });
  }

  bool get isFirebaseEnabled => authService.isFirebaseEnabled;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(const AuthUnauthenticated(isSubmitting: true));
    try {
      final user = await authService.signIn(email: email, password: password);
      emit(AuthAuthenticated(user));
    } on AuthFailureException catch (e) {
      emit(AuthUnauthenticated(errorMessage: e.message));
    } catch (_) {
      emit(
        const AuthUnauthenticated(
          errorMessage: 'Unexpected error while signing in. Please try again.',
        ),
      );
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String photoUrl = '',
  }) async {
    emit(const AuthUnauthenticated(isSubmitting: true));
    try {
      final user = await authService.register(
        fullName: fullName,
        email: email,
        password: password,
        photoUrl: photoUrl,
      );
      emit(AuthAuthenticated(user));
    } on AuthFailureException catch (e) {
      emit(AuthUnauthenticated(errorMessage: e.message));
    } catch (_) {
      emit(
        const AuthUnauthenticated(
          errorMessage:
              'Unexpected error while creating your account. Please try again.',
        ),
      );
    }
  }

  void continueInDemoMode({bool asAdmin = false}) {
    authService.enterDemoMode(asAdmin: asAdmin);
    final user = authService.currentUser;
    if (user != null) {
      emit(AuthAuthenticated(user));
    }
  }

  Future<void> signOut() async {
    await authService.signOut();
    emit(const AuthUnauthenticated());
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    authService.dispose();
    return super.close();
  }
}
