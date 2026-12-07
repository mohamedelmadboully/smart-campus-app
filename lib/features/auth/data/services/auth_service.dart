import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../core/config/app_config.dart';
import 'auth_validators.dart';

class AuthUser {
  final String uid;
  final String email;
  final String displayName;
  final bool isDemo;
  final bool isAdmin;

  const AuthUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.isDemo = false,
    this.isAdmin = false,
  });
}

class AuthFailureException implements Exception {
  final String message;

  const AuthFailureException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final bool _useFirebase;
  final StreamController<AuthUser?> _demoController =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _demoUser;

  AuthService({bool? useFirebase})
    : _useFirebase = useFirebase ?? Firebase.apps.isNotEmpty;

  bool get isFirebaseEnabled => _useFirebase;

  AuthUser _mapFirebaseUser(User user) {
    final email = user.email ?? '';
    return AuthUser(
      uid: user.uid,
      email: email,
      displayName: user.displayName ?? '',
      isAdmin: AuthValidators.isAdminEmail(email),
    );
  }

  AuthUser? get currentUser {
    if (_useFirebase) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return null;
      return _mapFirebaseUser(user);
    }
    return _demoUser;
  }

  Stream<AuthUser?> authStateChanges() {
    if (_useFirebase) {
      return FirebaseAuth.instance.authStateChanges().map((user) {
        if (user == null) return null;
        return _mapFirebaseUser(user);
      });
    }
    return _demoController.stream;
  }

  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final emailError = AuthValidators.validateEmail(cleanEmail);
    if (emailError != null) {
      throw AuthFailureException(emailError);
    }
    final passwordError = AuthValidators.validatePassword(
      password,
      isRegister: false,
    );
    if (passwordError != null) {
      throw AuthFailureException(passwordError);
    }

    if (!_useFirebase) {
      final isAdmin = AuthValidators.isAdminEmail(cleanEmail);
      final user = AuthUser(
        uid: isAdmin ? 'demo_admin_0001' : 'demo_uid_1842',
        email: cleanEmail,
        displayName: isAdmin ? 'Campus Admin' : 'Mohamed Yahia',
        isDemo: true,
        isAdmin: isAdmin,
      );
      _demoUser = user;
      _demoController.add(user);
      return user;
    }

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailureException('Sign in failed. Please try again.');
      }

      // Check if Admin has disabled this student account in Firestore.
      if (!AuthValidators.isAdminEmail(cleanEmail)) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        final data = doc.data();
        if (data != null && data['isDisabled'] == true) {
          await FirebaseAuth.instance.signOut();
          throw const AuthFailureException(
            'Your account has been disabled by Admin. Please contact student affairs.',
          );
        }
      }

      return _mapFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_mapAuthError(e));
    } catch (_) {
      throw const AuthFailureException(
        'Unable to sign in right now. Check your internet connection and try again.',
      );
    }
  }

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
    String photoUrl = '',
  }) async {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim();
    final cleanPhotoUrl = photoUrl.trim();

    final emailError = AuthValidators.validateEmail(cleanEmail);
    if (emailError != null) {
      throw AuthFailureException(emailError);
    }
    final passwordError = AuthValidators.validatePassword(
      password,
      isRegister: true,
    );
    if (passwordError != null) {
      throw AuthFailureException(passwordError);
    }

    final isAdmin = AuthValidators.isAdminEmail(cleanEmail);

    if (!_useFirebase) {
      final user = AuthUser(
        uid: isAdmin ? 'demo_admin_0001' : 'demo_uid_1842',
        email: cleanEmail,
        displayName: cleanName,
        isDemo: true,
        isAdmin: isAdmin,
      );
      _demoUser = user;
      _demoController.add(user);
      return user;
    }

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: cleanEmail,
            password: password,
          );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailureException(
          'Registration failed. Please try again.',
        );
      }

      await user.updateDisplayName(cleanName);

      // Create user profile document in Firestore `users/{uid}`
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': cleanName,
        'email': cleanEmail,
        'photoUrl': cleanPhotoUrl,
        'role': isAdmin ? 'admin' : 'student',
        'student_id': AppConfig.studentIdForUid(user.uid),
        'faculty': AppConfig.facultyName,
        'status_label': 'Active student',
        'isDisabled': false,
        'current_gpa': 0.0,
        'credits_completed': 0,
        'total_credits': 140,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return AuthUser(
        uid: user.uid,
        email: user.email ?? cleanEmail,
        displayName: cleanName,
        isAdmin: isAdmin,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_mapAuthError(e));
    } on FirebaseException catch (e) {
      throw AuthFailureException(
        e.message ?? 'Account created, but saving profile failed.',
      );
    } catch (_) {
      throw const AuthFailureException(
        'Unable to create account right now. Check your connection and try again.',
      );
    }
  }

  Future<void> signOut() async {
    if (_useFirebase) {
      await FirebaseAuth.instance.signOut();
    } else {
      _demoUser = null;
      _demoController.add(null);
    }
  }

  void enterDemoMode({bool asAdmin = false}) {
    final user = AuthUser(
      uid: asAdmin ? 'demo_admin_0001' : 'demo_uid_1842',
      email: asAdmin ? AuthValidators.adminEmail : 'student@alexu.eg',
      displayName: asAdmin ? 'Campus Admin' : 'Mohamed Yahia',
      isDemo: true,
      isAdmin: asAdmin,
    );
    _demoUser = user;
    _demoController.add(user);
  }

  void dispose() {
    _demoController.close();
  }

  static String _mapAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'invalid-email' => 'The email address is not valid.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' => 'No account found with this email address.',
      'wrong-password' => 'Incorrect password. Please try again.',
      'invalid-credential' =>
        'Invalid email or password. Please check your credentials and try again.',
      'email-already-in-use' =>
        'An account already exists with this email address.',
      'weak-password' =>
        'Password is too weak. Use at least 8 characters with upper, lower, and a number.',
      'operation-not-allowed' =>
        'Email/password sign-in is not enabled in Firebase Console.',
      'too-many-requests' =>
        'Too many failed attempts. Please wait a moment and try again.',
      'network-request-failed' =>
        'No internet connection. Please check your network and try again.',
      _ => e.message ?? 'Authentication failed (${e.code}).',
    };
  }
}
