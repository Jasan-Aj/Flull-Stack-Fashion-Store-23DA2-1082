import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

/// Provider for the current Firebase Auth user
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

/// Provider for auth state changes
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

/// Provider for the current user's UID
final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value?.uid;
});

/// Provider for fetching the current user's profile from Firestore
final userProvider = StreamProvider<UserModel?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const Stream.empty();

  final firestore = FirebaseFirestore.instance;
  return firestore.collection('users').doc(userId).snapshots().map((snapshot) {
    if (!snapshot.exists) return null;
    return UserModel.fromFirestore(snapshot);
  });
});

/// Provider for updating user profile
final userProfileNotifierProvider =
    FutureProvider.family<void, Map<String, dynamic>>((ref, data) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) throw Exception('Not authenticated');
  await FirestoreService().updateUserProfile(userId: userId, data: data);
});

/// Mutation methods for auth operations (sign in, sign up, sign out)
final authActionsProvider = Provider<AuthActions>((ref) {
  return AuthActions(FirebaseAuthService());
});

class AuthActions {
  final FirebaseAuthService _authService;

  AuthActions(this._authService);

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _authService.signInWithEmail(email: email, password: password);
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    await _authService.signUpWithEmail(
      email: email,
      password: password,
      fullName: fullName,
    );
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  Future<void> updateProfile({
    required String userId,
    String? name,
    String? phoneNumber,
    String? dateOfBirth,
    String? profileImageUrl,
  }) async {
    await _authService.updateUserProfile(
      userId: userId,
      name: name,
      phoneNumber: phoneNumber,
      dateOfBirth: dateOfBirth,
      profileImageUrl: profileImageUrl,
    );
  }
}
