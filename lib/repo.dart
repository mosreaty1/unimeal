import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';
import 'seed.dart' as seed;

String _code() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final r = Random.secure();
  return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
}

abstract class Repo {
  String get mode;
  Future<List<University>> universities();
  Future<List<Cafeteria>> cafeterias(String uniId);
  Future<List<MenuItem>> items(String cafeId);
  Future<String> sendOtp(String email);
  Future<bool> verifyOtp(String email, String code);
  Future<void> saveUser(AppUser u);
  Future<AppUser?> getUser(String id);
  Future<AppOrder> placeOrder(AppOrder o);
  Stream<List<AppOrder>> ordersForUser(String userId);
  Stream<List<AppOrder>> ordersForUniversity(String uniId);
  Future<void> setStatus(String orderId, String status);
  /// Splash/welcome image (data URL) set from the admin dashboard.
  Future<({String splash, String logo})> branding();
}

/// In-memory backend: the app works end-to-end without any Firebase config.
class DemoRepo implements Repo {
  final _orders = <AppOrder>[];
  final _otps = <String, String>{};
  final _changes = StreamController<void>.broadcast();

  @override
  String get mode => 'Demo (offline data)';

  @override
  Future<List<University>> universities() async => seed.universities;
  @override
  Future<List<Cafeteria>> cafeterias(String uniId) async =>
      seed.cafeterias.where((c) => c.uniId == uniId).toList();
  @override
  Future<List<MenuItem>> items(String cafeId) async =>
      seed.itemsFor(seed.cafeterias.firstWhere((c) => c.id == cafeId));

  @override
  Future<String> sendOtp(String email) async {
    final c = (100000 + Random().nextInt(900000)).toString();
    _otps[email.toLowerCase()] = c;
    return c;
  }

  @override
  Future<bool> verifyOtp(String email, String code) async =>
      _otps[email.toLowerCase()] == code;

  final _users = <String, AppUser>{};
  @override
  Future<void> saveUser(AppUser u) async => _users[u.id] = u;
  @override
  Future<AppUser?> getUser(String id) async => _users[id];

  @override
  Future<AppOrder> placeOrder(AppOrder o) async {
    final saved = AppOrder(
        'o${_orders.length + 1}', _code(), o.userId, o.userName, o.uniId,
        o.cafeId, o.cafeName, o.payment, o.lines, o.total, o.pickupAt,
        o.createdAt, 'placed');
    _orders.add(saved);
    _changes.add(null);
    return saved;
  }

  Stream<List<AppOrder>> _live(bool Function(AppOrder) test) async* {
    List<AppOrder> snap() => _orders.where(test).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    yield snap();
    await for (final _ in _changes.stream) {
      yield snap();
    }
  }

  @override
  Stream<List<AppOrder>> ordersForUser(String userId) =>
      _live((o) => o.userId == userId);
  @override
  Stream<List<AppOrder>> ordersForUniversity(String uniId) =>
      _live((o) => o.uniId == uniId);

  @override
  Future<({String splash, String logo})> branding() async => (splash: '', logo: '');

  @override
  Future<void> setStatus(String orderId, String status) async {
    final i = _orders.indexWhere((o) => o.id == orderId);
    if (i >= 0) {
      _orders[i] = _orders[i].withStatus(status);
      _changes.add(null);
    }
  }
}

/// Cloud Firestore backend.
///
/// Collections: universities, cafeterias, items, users, orders, otps.
/// NOTE: OTP verification here is a test-grade flow (code stored in `otps`).
/// For production, send the code through a Cloud Function / Trigger Email
/// extension and verify it server-side, and lock down Firestore rules.
class FirestoreRepo implements Repo {
  final _db = FirebaseFirestore.instance;
  bool _seeded = false;

  @override
  String get mode => 'Cloud Firestore';

  Future<void> _seed() async {
    if (_seeded) return;
    _seeded = true;
    try {
      final probe = await _db.collection('universities').limit(1).get();
      if (probe.docs.isNotEmpty) return;
    } catch (_) {
      return;
    }
    final b = _db.batch();
    for (final u in seed.universities) {
      b.set(_db.collection('universities').doc(u.id), u.toMap());
    }
    for (final c in seed.cafeterias) {
      b.set(_db.collection('cafeterias').doc(c.id), c.toMap());
      for (final i in seed.itemsFor(c)) {
        b.set(_db.collection('items').doc(i.id), i.toMap());
      }
    }
    try {
      await b.commit();
    } catch (_) {
      // Catalog writes may be admin-only; the dashboard can load demo data.
    }
  }

  @override
  Future<List<University>> universities() async {
    await _seed();
    final s = await _db.collection('universities').get();
    return s.docs.map((d) => University.fromMap(d.id, d.data())).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<List<Cafeteria>> cafeterias(String uniId) async {
    final s = await _db
        .collection('cafeterias')
        .where('universityId', isEqualTo: uniId)
        .get();
    return s.docs.map((d) => Cafeteria.fromMap(d.id, d.data())).toList();
  }

  @override
  Future<List<MenuItem>> items(String cafeId) async {
    final s = await _db
        .collection('items')
        .where('cafeteriaId', isEqualTo: cafeId)
        .get();
    return s.docs.map((d) => MenuItem.fromMap(d.id, d.data())).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  @override
  Future<String> sendOtp(String email) async {
    final c = (100000 + Random().nextInt(900000)).toString();
    await _db.collection('otps').doc(email.toLowerCase()).set({
      'code': c,
      'expiresAt': DateTime.now().add(const Duration(minutes: 10)).millisecondsSinceEpoch,
    });
    return c;
  }

  @override
  Future<bool> verifyOtp(String email, String code) async {
    final d = await _db.collection('otps').doc(email.toLowerCase()).get();
    final m = d.data();
    if (m == null) return false;
    return m['code'] == code &&
        (m['expiresAt'] ?? 0) > DateTime.now().millisecondsSinceEpoch;
  }

  @override
  Future<void> saveUser(AppUser u) =>
      _db.collection('users').doc(u.id).set(u.toMap());

  @override
  Future<AppUser?> getUser(String id) async {
    final d = await _db.collection('users').doc(id).get();
    final m = d.data();
    return m == null ? null : AppUser.fromMap(d.id, m);
  }

  @override
  Future<AppOrder> placeOrder(AppOrder o) async {
    final ref = _db.collection('orders').doc();
    final saved = AppOrder(ref.id, _code(), o.userId, o.userName, o.uniId,
        o.cafeId, o.cafeName, o.payment, o.lines, o.total, o.pickupAt,
        o.createdAt, 'placed');
    await ref.set(saved.toMap());
    return saved;
  }

  Stream<List<AppOrder>> _q(String field, String v) => _db
      .collection('orders')
      .where(field, isEqualTo: v)
      .snapshots()
      .map((s) => s.docs.map((d) => AppOrder.fromMap(d.id, d.data())).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Stream<List<AppOrder>> ordersForUser(String userId) => _q('userId', userId);
  @override
  Stream<List<AppOrder>> ordersForUniversity(String uniId) =>
      _q('universityId', uniId);

  @override
  Future<({String splash, String logo})> branding() async {
    final d = await _db.collection('settings').doc('splash').get();
    final m = d.data();
    return (splash: (m?['image'] ?? '') as String, logo: (m?['logo'] ?? '') as String);
  }

  @override
  Future<void> setStatus(String orderId, String status) =>
      _db.collection('orders').doc(orderId).update({'status': status});
}
