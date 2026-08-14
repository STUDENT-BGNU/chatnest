import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email',
      'profile',
    ],
  );

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ============================================================
  // SIGN UP WITH EMAIL / PASSWORD
  // ============================================================

  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
    required String classOrSubject,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        return null;
      }

      await user.updateDisplayName(name.trim());

      final newUser = UserModel(
        uid: user.uid,
        name: name.trim(),
        email: user.email ?? email.trim(),
        classOrSubject: classOrSubject.trim(),
        createdAt: DateTime.now(),
      );

      await _db
          .child('users')
          .child(user.uid)
          .set(newUser.toMap());

      return newUser;
    } on FirebaseAuthException catch (e) {
      throw Exception(
        'Firebase Auth Error: ${e.code} - ${e.message}',
      );
    } catch (e) {
      throw Exception('Sign Up Error: $e');
    }
  }

  // ============================================================
  // LOGIN WITH EMAIL / PASSWORD
  // ============================================================

  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        return null;
      }

      final snapshot = await _db
          .child('users')
          .child(user.uid)
          .get();

      if (!snapshot.exists || snapshot.value == null) {
        return UserModel(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? email.trim(),
          classOrSubject: '',
          createdAt: DateTime.now(),
        );
      }

      final rawData = snapshot.value;

      if (rawData is! Map) {
        return UserModel(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? email.trim(),
          classOrSubject: '',
          createdAt: DateTime.now(),
        );
      }

      final data = Map<String, dynamic>.from(rawData);

      return UserModel.fromMap(
        data,
        user.uid,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(
        'Firebase Auth Error: ${e.code} - ${e.message}',
      );
    } catch (e) {
      throw Exception('Login Error: $e');
    }
  }

  // ============================================================
  // GOOGLE SIGN IN
  // CHROME + ANDROID
  // ============================================================

  Future<UserModel?> signInWithGoogle() async {
    try {
      UserCredential userCredential;

      // ========================================================
      // WEB / CHROME
      // ========================================================

      if (kIsWeb) {
        final GoogleAuthProvider googleProvider =
            GoogleAuthProvider();

        googleProvider.addScope('email');
        googleProvider.addScope('profile');

        googleProvider.setCustomParameters({
          'prompt': 'select_account',
        });

        userCredential = await _auth.signInWithPopup(
          googleProvider,
        );
      }

      // ========================================================
      // ANDROID
      // ========================================================

      else {
        final GoogleSignInAccount? googleUser =
            await _googleSignIn.signIn();

        if (googleUser == null) {
          return null;
        }

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        final OAuthCredential credential =
            GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCredential = await _auth.signInWithCredential(
          credential,
        );
      }

      // ========================================================
      // GET FIREBASE USER
      // ========================================================

      final User? user = userCredential.user;

      if (user == null) {
        return null;
      }

      // ========================================================
      // CHECK REALTIME DATABASE
      // ========================================================

      final snapshot = await _db
          .child('users')
          .child(user.uid)
          .get();

      // ========================================================
      // CREATE NEW USER
      // ========================================================

      if (!snapshot.exists || snapshot.value == null) {
        final newUser = UserModel(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
          photoUrl: user.photoURL ?? '',
          classOrSubject: '',
          createdAt: DateTime.now(),
        );

        await _db
            .child('users')
            .child(user.uid)
            .set(newUser.toMap());

        return newUser;
      }

      // ========================================================
      // EXISTING USER
      // ========================================================

      final rawData = snapshot.value;

      if (rawData is! Map) {
        final fallbackUser = UserModel(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
          photoUrl: user.photoURL ?? '',
          classOrSubject: '',
          createdAt: DateTime.now(),
        );

        return fallbackUser;
      }

      final data = Map<String, dynamic>.from(rawData);

      return UserModel.fromMap(
        data,
        user.uid,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(
        'Firebase Auth Error: ${e.code} - ${e.message}',
      );
    } catch (e) {
      throw Exception(
        'Google Sign-In Error: $e',
      );
    }
  }

  // ============================================================
  // SIGN OUT
  // ============================================================

  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }

      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign Out Error: $e');
    }
  }
}