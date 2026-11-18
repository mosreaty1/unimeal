import 'package:material_ui/material_ui.dart';

/// Current UI language ('en' or 'ar'); set by AppState.
String uiLang = 'en';
String loc(String en, String ar) => (uiLang == 'ar' && ar.isNotEmpty) ? ar : en;

class University {
  final String id, name, city, emailDomain;
  final double lat, lng, radius; // radius in meters
  final String nameAr, cityAr;
  final bool active;
  const University(this.id, this.name, this.city, this.emailDomain, this.lat,
      this.lng, this.radius,
      {this.nameAr = '', this.cityAr = '', this.active = true});
  String get title => loc(name, nameAr);
  String get cityTitle => loc(city, cityAr);

  Map<String, dynamic> toMap() => {
        'name': name,
        'city': city,
        'emailDomain': emailDomain,
        'lat': lat,
        'lng': lng,
        'radius': radius,
        'nameAr': nameAr,
        'cityAr': cityAr,
        'active': active,
      };
  factory University.fromMap(String id, Map<String, dynamic> m) => University(
      id,
      m['name'] ?? '',
      m['city'] ?? '',
      m['emailDomain'] ?? '',
      (m['lat'] ?? 0).toDouble(),
      (m['lng'] ?? 0).toDouble(),
      (m['radius'] ?? 1500).toDouble(),
      nameAr: m['nameAr'] ?? '',
      cityAr: m['cityAr'] ?? '',
      active: m['active'] ?? true);
}

class Cafeteria {
  final String id, uniId, name, building;
  final int opens, closes; // minutes from midnight
  final double rating;
  final int color;
  final String nameAr, buildingAr;
  final bool active;
  /// Optional cafeteria logo as a data URL (uploaded from the dashboard).
  final String logo;
  const Cafeteria(this.id, this.uniId, this.name, this.building, this.opens,
      this.closes, this.rating, this.color,
      {this.nameAr = '', this.buildingAr = '', this.active = true, this.logo = ''});
  String get title => loc(name, nameAr);
  String get buildingTitle => loc(building, buildingAr);

  bool get isOpen {
    final n = DateTime.now();
    return isOpenAt(n.hour * 60 + n.minute);
  }

  /// Handles overnight hours too (e.g. 8:00 AM – 6:00 AM, or open until midnight).
  bool isOpenAt(int m) {
    if (opens == closes) return true; // 24h
    if (opens < closes) return m >= opens && m < closes;
    return m >= opens || m < closes;
  }

  String get hours => uiLang == 'ar'
      ? 'من ${_fmt(opens)} إلى ${_fmt(closes)}'
      : '${_fmt(opens)} – ${_fmt(closes)}';
  static String _fmt(int m) {
    final h = m ~/ 60, mm = m % 60;
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final suffix = uiLang == 'ar' ? (h < 12 ? 'ص' : 'م') : (h < 12 ? 'AM' : 'PM');
    return '$h12:${mm.toString().padLeft(2, '0')} $suffix';
  }

  Map<String, dynamic> toMap() => {
        'universityId': uniId,
        'name': name,
        'building': building,
        'opens': opens,
        'closes': closes,
        'rating': rating,
        'color': color,
        'nameAr': nameAr,
        'buildingAr': buildingAr,
        'active': active,
        'logo': logo,
      };
  factory Cafeteria.fromMap(String id, Map<String, dynamic> m) => Cafeteria(
      id,
      m['universityId'] ?? '',
      m['name'] ?? '',
      m['building'] ?? '',
      m['opens'] ?? 420,
      m['closes'] ?? 1080,
      (m['rating'] ?? 4.5).toDouble(),
      m['color'] ?? 0xFFBFE6FF,
      nameAr: m['nameAr'] ?? '',
      buildingAr: m['buildingAr'] ?? '',
      active: m['active'] ?? true,
      logo: m['logo'] ?? '');
}

class MenuItem {
  final String id, cafeId, name, desc, category, kind, emoji;
  final double price, rating;
  final int color, kcal;
  final String nameAr, descAr;
  final bool available;
  /// Optional product photo as a data URL (uploaded from the dashboard).
  final String image;
  const MenuItem(this.id, this.cafeId, this.name, this.desc, this.category,
      this.kind, this.emoji, this.price, this.rating, this.color, this.kcal,
      {this.nameAr = '', this.descAr = '', this.available = true, this.image = ''});
  String get title => loc(name, nameAr);
  String get descTitle => loc(desc, descAr);

  bool get isDrink => kind == 'cup';
  Color get tint => Color(color);

  Map<String, dynamic> toMap() => {
        'cafeteriaId': cafeId,
        'name': name,
        'desc': desc,
        'category': category,
        'kind': kind,
        'emoji': emoji,
        'price': price,
        'rating': rating,
        'color': color,
        'kcal': kcal,
        'nameAr': nameAr,
        'descAr': descAr,
        'available': available,
        'image': image,
      };
  factory MenuItem.fromMap(String id, Map<String, dynamic> m) => MenuItem(
      id,
      m['cafeteriaId'] ?? '',
      m['name'] ?? '',
      m['desc'] ?? '',
      m['category'] ?? 'Coffee',
      m['kind'] ?? 'cup',
      m['emoji'] ?? '',
      (m['price'] ?? 0).toDouble(),
      (m['rating'] ?? 4.5).toDouble(),
      m['color'] ?? 0xFF2E86DE,
      m['kcal'] ?? 0,
      nameAr: m['nameAr'] ?? '',
      descAr: m['descAr'] ?? '',
      available: m['available'] ?? true,
      image: m['image'] ?? '');
}

const sizeLabels = ['S', 'M', 'L', 'XL'];
const sizeMl = {'S': 237, 'M': 355, 'L': 473, 'XL': 591};
const sizeMul = {'S': 0.8, 'M': 1.0, 'L': 1.25, 'XL': 1.5};

class CartLine {
  final MenuItem item;
  String size;
  int qty;
  String note;
  CartLine(this.item, {this.size = 'L', this.qty = 1, this.note = ''});

  double get unit => item.isDrink ? item.price * sizeMul[size]! : item.price;
  double get total => unit * qty;
  String get sizeText => item.isDrink ? '$size, ${sizeMl[size]}ml' : loc('Regular', 'عادي');
}

class OrderLine {
  final String name, sizeText, nameAr;
  final int qty;
  final double price;
  const OrderLine(this.name, this.sizeText, this.qty, this.price, {this.nameAr = ''});
  String get title => loc(name, nameAr);
  Map<String, dynamic> toMap() => {
        'name': name,
        'nameAr': nameAr,
        'size': sizeText,
        'qty': qty,
        'price': price
      };
  factory OrderLine.fromMap(Map<String, dynamic> m) => OrderLine(
      m['name'] ?? '', m['size'] ?? '', m['qty'] ?? 1, (m['price'] ?? 0).toDouble(),
      nameAr: m['nameAr'] ?? '');
}

const statuses = ['placed', 'preparing', 'ready', 'picked_up'];
const statusText = {
  'placed': 'Order placed',
  'preparing': 'Preparing',
  'ready': 'Ready for pickup',
  'picked_up': 'Picked up',
};

class AppOrder {
  final String id, code, userId, userName, uniId, cafeId, cafeName, payment;
  final List<OrderLine> lines;
  final double total;
  final DateTime pickupAt, createdAt;
  final String status;
  const AppOrder(
      this.id,
      this.code,
      this.userId,
      this.userName,
      this.uniId,
      this.cafeId,
      this.cafeName,
      this.payment,
      this.lines,
      this.total,
      this.pickupAt,
      this.createdAt,
      this.status);

  AppOrder withStatus(String s) => AppOrder(id, code, userId, userName, uniId,
      cafeId, cafeName, payment, lines, total, pickupAt, createdAt, s);

  String get qrData => 'UNIMEAL|$code|$id';

  Map<String, dynamic> toMap() => {
        'code': code,
        'userId': userId,
        'userName': userName,
        'universityId': uniId,
        'cafeteriaId': cafeId,
        'cafeteriaName': cafeName,
        'payment': payment,
        'lines': lines.map((e) => e.toMap()).toList(),
        'total': total,
        'pickupAt': pickupAt.millisecondsSinceEpoch,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'status': status,
      };
  factory AppOrder.fromMap(String id, Map<String, dynamic> m) => AppOrder(
      id,
      m['code'] ?? '',
      m['userId'] ?? '',
      m['userName'] ?? '',
      m['universityId'] ?? '',
      m['cafeteriaId'] ?? '',
      m['cafeteriaName'] ?? '',
      m['payment'] ?? 'Cash',
      ((m['lines'] ?? []) as List)
          .map((e) => OrderLine.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      (m['total'] ?? 0).toDouble(),
      DateTime.fromMillisecondsSinceEpoch(m['pickupAt'] ?? 0),
      DateTime.fromMillisecondsSinceEpoch(m['createdAt'] ?? 0),
      m['status'] ?? 'placed');
}

class AppUser {
  final String id, name, phone, email, uniId;
  /// Google profile photo URL (empty for email sign-ups).
  final String photoUrl;
  const AppUser(this.id, this.name, this.phone, this.email, this.uniId,
      {this.photoUrl = ''});
  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'email': email,
        'universityId': uniId,
        'photoUrl': photoUrl,
      };
  factory AppUser.fromMap(String id, Map<String, dynamic> m) => AppUser(
      id, m['name'] ?? '', m['phone'] ?? '', m['email'] ?? '', m['universityId'] ?? '',
      photoUrl: m['photoUrl'] ?? '');
}
