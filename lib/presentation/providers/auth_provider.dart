// lib/presentation/providers/auth_provider.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? user;
  String? error;
  String? customId; // ← store user’s chosen ID
  String? registeredId; // ← the custom ID persisted

  AuthProvider() {
    _auth.authStateChanges().listen((u) async {
      user = u;
      if (u != null) {
        // Load registered custom ID from Firestore
        final doc = await _firestore.collection('users').doc(u.uid).get();
        registeredId = doc.data()?['customId'];
      } else {
        registeredId = null;
      }
      notifyListeners();
    });
  }

  String? get userId => registeredId;

  Future<void> signUp(String email, String password, String customId) async {
    error = null;
    try {
      final creds = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      // Save custom ID in Firestore under users collection
      await _firestore.collection('users').doc(creds.user!.uid).set({
        'customId': customId,
      });
      registeredId = customId;
    } catch (e) {
      error = e.toString();
    }
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    error = null;
    try {
      final creds = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      final doc =
          await _firestore.collection('users').doc(creds.user!.uid).get();
      registeredId = doc.data()?['customId'];
    } catch (e) {
      error = e.toString();
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    await _auth.signOut();
    user = null;
    registeredId = null;
    notifyListeners();
  }
}
