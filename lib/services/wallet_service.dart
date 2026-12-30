import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:async/async.dart'; 

class WalletService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? currentUserId;
  Map<String, dynamic>? currentUser;

  /// Local cache of users
  Map<String, Map<String, dynamic>> users = {};

  /// -------------------------
  /// Login / Register
  /// -------------------------

  Future<bool> login(String phone, String password) async {
    try {
      final hashed = sha256.convert(utf8.encode(password)).toString();
      final query = await _db
          .collection('users')
          .where('phone', isEqualTo: phone)
          .where('password', isEqualTo: hashed)
          .get();

      if (query.docs.isNotEmpty) {
        currentUserId = query.docs.first.id;
        currentUser = query.docs.first.data();
        await fetchUsers(); // populate users
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Login error: $e");
    }
    return false;
  }

  Future<bool> register({
    required String phone,
    required String password,
    required String upiId,
    required String upiPin,
  }) async {
    try {
      final existing = await _db
          .collection('users')
          .where('phone', isEqualTo: phone)
          .get();

      if (existing.docs.isNotEmpty) return false;

      final hashedPassword = sha256.convert(utf8.encode(password)).toString();
      final hashedPin = sha256.convert(utf8.encode(upiPin)).toString();

      final docRef = await _db.collection('users').add({
        'phone': phone,
        'password': hashedPassword,
        'upiId': upiId,
        'upiPin': hashedPin,
        'balance': 1000.0,
        'name': phone,
      });

      currentUserId = docRef.id;
      currentUser = {
        'phone': phone,
        'upiId': upiId,
        'balance': 1000.0,
        'name': phone,
        'upiPin': hashedPin,
      };

      await fetchUsers();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Register error: $e");
      return false;
    }
  }

  /// Wrapper methods for LoginScreen
  Future<bool> loginUser(String phone, String password) async {
    return await login(phone, password);
  }

  Future<bool> registerUser(
      String phone, String password, String upiId, String upiPin) async {
    return await register(phone: phone, password: password, upiId: upiId, upiPin: upiPin);
  }

  /// -------------------------
  /// Users
  /// -------------------------

  Future<void> fetchUsers() async {
    try {
      final snapshot = await _db.collection('users').get();
      users = {for (var doc in snapshot.docs) doc.id: doc.data()};
      notifyListeners();
    } catch (e) {
      debugPrint("Fetch users error: $e");
    }
  }

  List<Map<String, dynamic>> otherUsers() {
    if (currentUserId == null) return [];
    return users.entries
        .where((e) => e.key != currentUserId)
        .map((e) => e.value)
        .toList();
  }

  double myBalance() {
    return currentUser?['balance']?.toDouble() ?? 0.0;
  }

  /// -------------------------
  /// Money Transfer
  /// -------------------------

  Future<bool> sendMoney({
    required String toUpiId,
    required double amount,
    required String upiPin,
  }) async {
    if (currentUser == null) return false;

    try {
      final hashedPin = sha256.convert(utf8.encode(upiPin)).toString();
      if (hashedPin != currentUser?['upiPin']) return false;
      if (myBalance() < amount) return false;

      // Find recipient
      final query =
          await _db.collection('users').where('upiId', isEqualTo: toUpiId).get();
      if (query.docs.isEmpty) return false;
      final toDoc = query.docs.first;

      final batch = _db.batch();

      // Deduct sender balance
      batch.update(_db.collection('users').doc(currentUserId),
          {'balance': myBalance() - amount});
      // Add receiver balance
      final toBalance = (toDoc.data()['balance'] ?? 0.0) + amount;
      batch.update(_db.collection('users').doc(toDoc.id), {'balance': toBalance});

      // Create transaction
      final txRef = _db.collection('transactions').doc();
      batch.set(txRef, {
        'from': currentUserId,
        'to': toDoc.id,
        'amount': amount,
        'timestamp': DateTime.now(),
      });

      await batch.commit();

      // Update local copy
      currentUser!['balance'] = myBalance() - amount;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Send money error: $e");
      return false;
    }
  }

  /// -------------------------
  /// Transactions
  /// -------------------------

  Stream<List<Map<String, dynamic>>> myTransactions() {
    if (currentUserId == null) return const Stream.empty();

    // Include both sent and received
    final sentStream = _db
        .collection('transactions')
        .where('from', isEqualTo: currentUserId)
        .snapshots();
    final receivedStream = _db
        .collection('transactions')
        .where('to', isEqualTo: currentUserId)
        .snapshots();

    return StreamZip([sentStream, receivedStream]).map((lists) {
      final allTxs = [...lists[0].docs.map((d) => d.data()), ...lists[1].docs.map((d) => d.data())];
      allTxs.sort((a, b) => (b['timestamp'] as Timestamp).compareTo(a['timestamp'] as Timestamp));
      return allTxs;
    });
  }

  /// -------------------------
  /// Helpers
  /// -------------------------

  void logout() {
    currentUserId = null;
    currentUser = null;
    notifyListeners();
  }

  String? findUserByUpiOrPhone(String code) {
    final entry = users.entries.firstWhere(
        (e) => e.value['upiId'] == code || e.value['phone'] == code,
        orElse: () => MapEntry('', {}));
    return entry.key.isEmpty ? null : entry.key;
  }
}

/// Helper to combine multiple streams (needs async package)
// add in pubspec.yaml: async: ^2.10.0
