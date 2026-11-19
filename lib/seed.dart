import 'models.dart';

const universities = <University>[
  University('cu', 'Cairo University', 'Giza', 'cu.edu.eg', 30.0262, 31.2101, 1800, nameAr: 'جامعة القاهرة', cityAr: 'الجيزة'),
  University('asu', 'Ain Shams University', 'Cairo', 'asu.edu.eg', 30.0766, 31.2808, 1500, nameAr: 'جامعة عين شمس', cityAr: 'القاهرة'),
  University('auc', 'American University in Cairo', 'New Cairo', 'aucegypt.edu', 30.0197, 31.5000, 1500, nameAr: 'الجامعة الأمريكية بالقاهرة', cityAr: 'القاهرة الجديدة'),
  University('ksu', 'King Saud University', 'Riyadh', 'ksu.edu.sa', 24.7136, 46.6200, 2500, nameAr: 'جامعة الملك سعود', cityAr: 'الرياض'),
];

int _m(int h, [int m = 0]) => h * 60 + m;

final cafeterias = <Cafeteria>[
  Cafeteria('cu-main', 'cu', 'Brew Nest', 'Main Library, Ground Floor', _m(7, 30), _m(20), 4.6, 0xFFBFE6FF, nameAr: 'عش القهوة', buildingAr: 'المكتبة المركزية، الدور الأرضي'),
  Cafeteria('cu-eng', 'cu', 'Steamy Bean', 'Engineering Faculty', _m(8), _m(19), 4.4, 0xFFFFD6DE, nameAr: 'حبة البخار', buildingAr: 'كلية الهندسة'),
  Cafeteria('cu-med', 'cu', 'Latte Loop', 'Medicine Campus', _m(7), _m(22), 4.8, 0xFFDAD6FF, nameAr: 'دورة اللاتيه', buildingAr: 'كلية الطب'),
  Cafeteria('asu-main', 'asu', 'Java Joy', 'Central Plaza', _m(8), _m(21), 4.9, 0xFFFFEBB0, nameAr: 'بهجة جافا', buildingAr: 'الساحة المركزية'),
  Cafeteria('asu-sci', 'asu', 'Bean Wave', 'Faculty of Science', _m(8), _m(18), 4.5, 0xFFD3F5DC, nameAr: 'موجة البن', buildingAr: 'كلية العلوم'),
  Cafeteria('auc-1', 'auc', 'Brew Nest', 'Student Union', _m(8), _m(23), 4.7, 0xFFBFE6FF, nameAr: 'عش القهوة', buildingAr: 'اتحاد الطلاب'),
  Cafeteria('auc-2', 'auc', 'Smiths Chips', 'Campus Courtyard', _m(9), _m(20), 4.6, 0xFFFFDDBB, nameAr: 'رقائق سميث', buildingAr: 'ساحة الحرم'),
  Cafeteria('ksu-1', 'ksu', 'Latte Loop', 'Main Mall', _m(7), _m(22), 4.8, 0xFFDAD6FF, nameAr: 'دورة اللاتيه', buildingAr: 'المول الرئيسي'),
  Cafeteria('ksu-2', 'ksu', 'Steamy Bean', 'College of Engineering', _m(7, 30), _m(19), 4.4, 0xFFFFD6DE, nameAr: 'حبة البخار', buildingAr: 'كلية الهندسة'),
];

// name, nameAr, descAr, desc, category, kind, emoji, price, rating, color, kcal
const _tpl = [
  ['Latte', 'لاتيه', 'إسبريسو ناعم مع حليب مبخّر ورغوة', 'Smooth espresso with steamed foamed milk', 'Coffee', 'cup', '', 6.0, 4.8, 0xFF7B4FD6, 190],
  ['Cappuccino', 'كابتشينو', 'شوت مزدوج برغوة حليب مخملية', 'Double shot, velvety milk foam', 'Coffee', 'cup', '', 5.5, 4.7, 0xFF8C4A2F, 120],
  ['Mocha', 'موكا', 'إسبريسو وشوكولاتة وحليب مبخّر', 'Espresso, chocolate and steamed milk', 'Coffee', 'cup', '', 6.5, 4.6, 0xFF5B2B2B, 290],
  ['Iced Latte', 'لاتيه مثلج', 'حليب بارد على الثلج مع شوت مزدوج', 'Cold milk over ice with a double shot', 'Cold', 'cup', '', 6.5, 4.9, 0xFF2E86DE, 160],
  ['Cold Brew', 'كولد برو', 'منقوع ١٨ ساعة ويُقدَّم على الثلج', 'Steeped 18 hours, served over ice', 'Cold', 'cup', '', 7.0, 4.5, 0xFF1D3557, 10],
  ['Karak Tea', 'شاي كرك', 'شاي متبّل مطبوخ مع الحليب', 'Spiced tea simmered with milk', 'Tea', 'cup', '', 3.5, 4.8, 0xFFE0952B, 140],
  ['Green Tea', 'شاي أخضر', 'خفيف ومنعش ومهدّئ', 'Light, fresh and calming', 'Tea', 'cup', '', 3.0, 4.2, 0xFF3DA66B, 5],
  ['Croissant', 'كرواسون', 'زبدة وطبقات هشّة، يُخبز طازجاً يومياً', 'Buttery, flaky and baked fresh daily', 'Bites', 'food', '🥐', 4.0, 4.7, 0xFFE8A33D, 270],
  ['Chicken Sandwich', 'ساندويتش دجاج', 'دجاج مشوي وخس ومايونيز بالثوم', 'Grilled chicken, lettuce, garlic mayo', 'Bites', 'food', '🥪', 8.5, 4.6, 0xFFD97B3D, 430],
  ['Falafel Wrap', 'رابط فلافل', 'فلافل مقرمشة مع طحينة ومخلل', 'Crispy falafel, tahini and pickles', 'Bites', 'food', '🌯', 5.0, 4.8, 0xFF8BC34A, 380],
  ['Fries', 'بطاطس مقلية', 'ذهبية ومقرمشة بملح خفيف', 'Golden and crispy, lightly salted', 'Bites', 'food', '🍟', 3.5, 4.4, 0xFFF4B400, 310],
  ['Brownie', 'براوني', 'براوني شوكولاتة غنيّ', 'Fudgy chocolate brownie', 'Sweet', 'food', '🍫', 4.5, 4.9, 0xFF6D4C41, 350],
  ['Cheesecake', 'تشيز كيك', 'شريحة كريمية مع صلصة التوت', 'Creamy slice with berry sauce', 'Sweet', 'food', '🍰', 6.0, 4.7, 0xFFE57399, 410],
  ['Orange Juice', 'عصير برتقال', 'عصير طازج بدون سكر مضاف', 'Freshly squeezed, no sugar added', 'Cold', 'cup', '', 4.0, 4.6, 0xFFFB8C00, 110],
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
        t[3] as String,
        t[4] as String,
        t[5] as String,
        t[6] as String,
        (((t[7] as double) * 10 * bump) / 5).round() * 5.0,
        t[8] as double,
        t[9] as int,
        t[10] as int,
        nameAr: t[1] as String,
        descAr: t[2] as String));
  }
  return out;
}

const categories = ['All', 'Coffee', 'Cold', 'Tea', 'Bites', 'Sweet'];
