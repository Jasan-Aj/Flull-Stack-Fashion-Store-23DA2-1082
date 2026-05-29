import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Sign up with email and password
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Update Firebase Auth display name
    await userCredential.user?.updateDisplayName(fullName);
    await userCredential.user?.reload();

    // Create user document in Firestore with initial fields
    final userModel = UserModel(
      id: userCredential.user!.uid,
      name: fullName,
      email: email,
      profileImageUrl: '',
    );

    await _firestore.collection('users').doc(userCredential.user!.uid).set({
      ...userModel.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
      'dob': null,
      'phoneNumber': null,
    });

    return userCredential;
  }

  /// Sign in with email and password
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get user profile from Firestore (returns UserModel)
  Future<UserModel?> getUserProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  /// Update user profile in Firestore
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    String? phoneNumber,
    String? dateOfBirth,
    String? profileImageUrl,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (phoneNumber != null) data['phoneNumber'] = phoneNumber;
    if (dateOfBirth != null) data['dateOfBirth'] = dateOfBirth;
    if (profileImageUrl != null) data['profileImageUrl'] = profileImageUrl;

    await _firestore.collection('users').doc(userId).update(data);
  }
}
