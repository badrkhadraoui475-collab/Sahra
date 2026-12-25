import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';

/// Boîte de réception : notifications archivées par les Cloud Functions
/// dans `users/{uid}/notifications`.
class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  String? _uid;
  String? _requestedUid;
  bool _disposed = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  List<AppNotification> _items = const [];
  bool _loading = false;
  Object? _error;

  List<AppNotification> get items => _items;
  bool get loading => _loading;
  Object? get error => _error;
  int get unreadCount => _items.where((item) => !item.read).length;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  /// Appelé par le ProxyProvider pendant le build : changement reporté.
  void updateUser(String? uid) {
    if (uid == _requestedUid) return;
    _requestedUid = uid;
    Future.microtask(() => _switchUser(uid));
  }

  void _switchUser(String? uid) {
    if (_disposed || uid != _requestedUid || uid == _uid) return;
    _uid = uid;
    _subscription?.cancel();
    _subscription = null;
    _items = const [];
    _error = null;
    if (uid == null) {
      _loading = false;
      notifyListeners();
      return;
    }
    _loading = true;
    notifyListeners();
    _subscription = _collection(uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .listen(
          (snapshot) {
            _items = snapshot.docs.map(AppNotification.fromFirestore).toList();
            _loading = false;
            _error = null;
            notifyListeners();
          },
          onError: (Object error) {
            _loading = false;
            _error = error;
            notifyListeners();
          },
        );
  }

  Future<void> markRead(AppNotification notification) async {
    final uid = _uid;
    if (uid == null || notification.read) return;
    await _collection(uid).doc(notification.id).update({'read': true});
  }

  Future<void> markAllRead() async {
    final uid = _uid;
    if (uid == null) return;
    final unread = _items.where((item) => !item.read).toList();
    if (unread.isEmpty) return;
    final batch = _db.batch();
    for (final item in unread) {
      batch.update(_collection(uid).doc(item.id), {'read': true});
    }
    await batch.commit();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
