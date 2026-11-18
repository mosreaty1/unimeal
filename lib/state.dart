import 'dart:convert';
import 'dart:typed_data';

import 'package:geolocator/geolocator.dart';
import 'google_auth.dart';
import 'i18n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'widgets.dart' show avatarStyles;
import 'repo.dart';
import 'seed.dart' as seed;

/// When true, a "Test mode" button lets you place orders from outside campus.
const kTestMode = true;

class AppState extends ChangeNotifier {
  late Repo repo;
  AppUser? user;
  University? uni;
  List<Cafeteria> cafes = [];
  final Map<String, List<MenuItem>> _items = {};
  final List<CartLine> cart = [];
  final Set<String> favorites = {};
  SharedPreferences? _p;
  int? _avatar;
  String splashImage = '';
  Uint8List? splashBytes;
  Uint8List? logoBytes;

  Future<void> init(Repo r) async {
    repo = r;
    _p = await SharedPreferences.getInstance();
    favorites.addAll(_p!.getStringList('fav') ?? []);
    uiLang = _p!.getString('lang') ?? 'ar';
    _setSplash(_p!.getString('splash') ?? '');
    _setLogo(_p!.getString('logo') ?? '');
    _avatar = _p!.getInt('avatar');
    // Refresh the splash image from the dashboard without blocking startup.
    repo.branding().timeout(const Duration(seconds: 6)).then((v) {
      _p?.setString('splash', v.splash);
      _p?.setString('logo', v.logo);
      _setSplash(v.splash);
      _setLogo(v.logo);
      notifyListeners();
    }).catchError((_) {});
    final u = _p!.getString('user');
    if (u != null) {
      final m = jsonDecode(u) as Map<String, dynamic>;
      user = AppUser.fromMap(m['id'], m);
      await loadUniversity(user!.uniId);
    }
  }

  void _setLogo(String v) {
    try {
      logoBytes = v.isEmpty ? null : base64Decode(v.substring(v.indexOf(',') + 1));
    } catch (_) {
      logoBytes = null;
    }
  }

  void _setSplash(String v) {
    splashImage = v;
    try {
      splashBytes = v.isEmpty ? null : base64Decode(v.substring(v.indexOf(',') + 1));
    } catch (_) {
      splashBytes = null;
    }
  }

  Future<void> loadUniversity(String id) async {
    final list = await repo.universities();
    uni = list.firstWhere((x) => x.id == id, orElse: () => seed.universities.first);
    cafes = (await repo.cafeterias(uni!.id)).where((c) => c.active).toList();
    _items.clear();
    for (final c in cafes) {
      _items[c.id] = (await repo.items(c.id)).where((i) => i.available).toList();
    }
    notifyListeners();
  }

  List<MenuItem> itemsOf(String cafeId) => _items[cafeId] ?? [];
  List<MenuItem> get allItems => _items.values.expand((e) => e).toList();
  Cafeteria? cafeById(String id) {
    for (final c in cafes) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> signIn(AppUser u) async {
    user = u;
    await repo.saveUser(u);
    await _p!.setString('user', jsonEncode({'id': u.id, ...u.toMap()}));
    await loadUniversity(u.uniId);
  }

  Future<void> signOut() async {
    user = null;
    uni = null;
    cart.clear();
    await _p!.remove('user');
    await GoogleAuth.signOut();
    notifyListeners();
  }

  // ---- avatar (drawn avatars; Google users also get their photo)
  int get avatarIndex => _avatar ?? ((user?.name ?? '').hashCode.abs() % avatarStyles.length);
  void setAvatar(int i) {
    _avatar = i;
    _p?.setInt('avatar', i);
    notifyListeners();
  }

  // ---- language
  bool get isArabic => uiLang == 'ar';
  Future<void> setLang(String code) async {
    uiLang = code;
    await _p?.setString('lang', code);
    notifyListeners();
  }

  // ---- favorites
  bool isFav(String id) => favorites.contains(id);
  void toggleFav(String id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    _p?.setStringList('fav', favorites.toList());
    notifyListeners();
  }

  // ---- cart (one cafeteria at a time)
  String? get cartCafeId => cart.isEmpty ? null : cart.first.item.cafeId;
  int get cartCount => cart.fold(0, (a, l) => a + l.qty);
  double get cartTotal => cart.fold(0.0, (a, l) => a + l.total);

  void addToCart(CartLine l) {
    final i = cart.indexWhere((x) =>
        x.item.id == l.item.id && x.size == l.size && x.note == l.note);
    if (i >= 0) {
      cart[i].qty += l.qty;
    } else {
      cart.add(l);
    }
    notifyListeners();
  }

  void changeQty(CartLine l, int d) {
    l.qty += d;
    if (l.qty <= 0) cart.remove(l);
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  // ---- location gate
  Future<({bool ok, String msg, double? meters})> checkOnCampus() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return (ok: false, msg: tr('Location permission is required to verify you are on campus.'), meters: null);
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        return (ok: false, msg: tr('Please turn on location services.'), meters: null);
      }
      final p = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      final d = Geolocator.distanceBetween(p.latitude, p.longitude, uni!.lat, uni!.lng);
      return d <= uni!.radius
          ? (ok: true, msg: tr('You are on campus.'), meters: d)
          : (ok: false, msg: trf('You are {0} km from {1}.', [(d / 1000).toStringAsFixed(1), uni!.title]), meters: d);
    } catch (e) {
      return (ok: false, msg: tr('Could not read your location.'), meters: null);
    }
  }
}

final app = AppState();

String cafeLabel(AppOrder o) => app.cafeById(o.cafeId)?.title ?? o.cafeName;
