import 'models.dart';

const universities = <University>[
  University('cu', 'Cairo University', 'Giza', 'cu.edu.eg', 30.0262, 31.2101, 1800),
  University('asu', 'Ain Shams University', 'Cairo', 'asu.edu.eg', 30.0766, 31.2808, 1500),
  University('auc', 'American University in Cairo', 'New Cairo', 'aucegypt.edu', 30.0197, 31.5000, 1500),
  University('ksu', 'King Saud University', 'Riyadh', 'ksu.edu.sa', 24.7136, 46.6200, 2500),
];

int _m(int h, [int m = 0]) => h * 60 + m;

final cafeterias = <Cafeteria>[
  Cafeteria('cu-main', 'cu', 'Brew Nest', 'Main Library, Ground Floor', _m(7, 30), _m(20), 4.6, 0xFFBFE6FF),
  Cafeteria('cu-eng', 'cu', 'Steamy Bean', 'Engineering Faculty', _m(8), _m(19), 4.4, 0xFFFFD6DE),
  Cafeteria('cu-med', 'cu', 'Latte Loop', 'Medicine Campus', _m(7), _m(22), 4.8, 0xFFDAD6FF),
  Cafeteria('asu-main', 'asu', 'Java Joy', 'Central Plaza', _m(8), _m(21), 4.9, 0xFFFFEBB0),
  Cafeteria('asu-sci', 'asu', 'Bean Wave', 'Faculty of Science', _m(8), _m(18), 4.5, 0xFFD3F5DC),
  Cafeteria('auc-1', 'auc', 'Brew Nest', 'Student Union', _m(8), _m(23), 4.7, 0xFFBFE6FF),
  Cafeteria('auc-2', 'auc', 'Smiths Chips', 'Campus Courtyard', _m(9), _m(20), 4.6, 0xFFFFDDBB),
  Cafeteria('ksu-1', 'ksu', 'Latte Loop', 'Main Mall', _m(7), _m(22), 4.8, 0xFFDAD6FF),
  Cafeteria('ksu-2', 'ksu', 'Steamy Bean', 'College of Engineering', _m(7, 30), _m(19), 4.4, 0xFFFFD6DE),
];

// name, desc, category, kind, emoji, price, rating, color, kcal
const _tpl = [
  ['Latte', 'Smooth espresso with steamed foamed milk', 'Coffee', 'cup', '', 6.0, 4.8, 0xFF7B4FD6, 190],
  ['Cappuccino', 'Double shot, velvety milk foam', 'Coffee', 'cup', '', 5.5, 4.7, 0xFF8C4A2F, 120],
  ['Mocha', 'Espresso, chocolate and steamed milk', 'Coffee', 'cup', '', 6.5, 4.6, 0xFF5B2B2B, 290],
  ['Iced Latte', 'Cold milk over ice with a double shot', 'Cold', 'cup', '', 6.5, 4.9, 0xFF2E86DE, 160],
  ['Cold Brew', 'Steeped 18 hours, served over ice', 'Cold', 'cup', '', 7.0, 4.5, 0xFF1D3557, 10],
  ['Karak Tea', 'Spiced tea simmered with milk', 'Tea', 'cup', '', 3.5, 4.8, 0xFFE0952B, 140],
  ['Green Tea', 'Light, fresh and calming', 'Tea', 'cup', '', 3.0, 4.2, 0xFF3DA66B, 5],
  ['Croissant', 'Buttery, flaky and baked fresh daily', 'Bites', 'food', '🥐', 4.0, 4.7, 0xFFE8A33D, 270],
  ['Chicken Sandwich', 'Grilled chicken, lettuce, garlic mayo', 'Bites', 'food', '🥪', 8.5, 4.6, 0xFFD97B3D, 430],
  ['Falafel Wrap', 'Crispy falafel, tahini and pickles', 'Bites', 'food', '🌯', 5.0, 4.8, 0xFF8BC34A, 380],
  ['Fries', 'Golden and crispy, lightly salted', 'Bites', 'food', '🍟', 3.5, 4.4, 0xFFF4B400, 310],
  ['Brownie', 'Fudgy chocolate brownie', 'Sweet', 'food', '🍫', 4.5, 4.9, 0xFF6D4C41, 350],
  ['Cheesecake', 'Creamy slice with berry sauce', 'Sweet', 'food', '🍰', 6.0, 4.7, 0xFFE57399, 410],
  ['Orange Juice', 'Freshly squeezed, no sugar added', 'Cold', 'cup', '', 4.0, 4.6, 0xFFFB8C00, 110],
];

List<MenuItem> itemsFor(Cafeteria c) {
  final out = <MenuItem>[];
  for (var i = 0; i < _tpl.length; i++) {
    final t = _tpl[i];
    // slight per-cafeteria variety so menus are not identical
    if ((c.id.hashCode + i) % 7 == 0) continue;
    final bump = 1 + ((c.id.hashCode % 5) - 2) * 0.04;
    out.add(MenuItem(
        '${c.id}-$i',
        c.id,
        t[0] as String,
        t[1] as String,
        t[2] as String,
        t[3] as String,
        t[4] as String,
        ((t[5] as double) * bump * 2).round() / 2,
        t[6] as double,
        t[7] as int,
        t[8] as int));
  }
  return out;
}

const categories = ['All', 'Coffee', 'Cold', 'Tea', 'Bites', 'Sweet'];
