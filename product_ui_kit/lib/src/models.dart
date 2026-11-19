import 'material.dart';

/// Minimal product model. Map your own backend model to this.
class Product {
  final String id;
  final String name;
  final String description;
  final String category; // matches one of the categories you pass to the list
  final double price;
  final double rating;
  final int calories;
  final Color color; // tint for card background / cup colour
  final bool isDrink; // true: sizes S/M/L/XL + cup art. false: single size
  final String emoji; // used for food when there is no image
  final ImageProvider? image; // optional photo (NetworkImage, MemoryImage, AssetImage…)

  const Product({
    required this.id,
    required this.name,
    this.description = '',
    this.category = '',
    required this.price,
    this.rating = 4.5,
    this.calories = 0,
    this.color = const Color(0xFF2E86DE),
    this.isDrink = true,
    this.emoji = '',
    this.image,
  });
}

/// What the user picked on the details screen.
class ProductSelection {
  final Product product;
  final String size; // S, M, L, XL (drinks) – 'Regular' for food
  final int quantity;
  final String note;
  final double unitPrice;
  const ProductSelection(this.product, this.size, this.quantity, this.note, this.unitPrice);
  double get total => unitPrice * quantity;
}

const productSizes = ['S', 'M', 'L', 'XL'];
const productSizeMl = {'S': 237, 'M': 355, 'L': 473, 'XL': 591};
const productSizeMultiplier = {'S': 0.8, 'M': 1.0, 'L': 1.25, 'XL': 1.5};

/// All user-facing text, so you can localise (see [ProductUiStrings.ar]).
class ProductUiStrings {
  final String search, all, items, details, addToCart, addNote, notePlaceholder, kcal;
  const ProductUiStrings({
    this.search = 'Search…',
    this.all = 'All',
    this.items = 'items',
    this.details = 'Details',
    this.addToCart = 'Add To Cart',
    this.addNote = 'Add a note',
    this.notePlaceholder = 'Add a note (less sugar, extra shot…)',
    this.kcal = 'kcal',
  });
  static const ar = ProductUiStrings(
    search: 'ابحث…',
    all: 'الكل',
    items: 'صنف',
    details: 'التفاصيل',
    addToCart: 'أضف إلى السلة',
    addNote: 'أضف ملاحظة',
    notePlaceholder: 'أضف ملاحظة (سكر أقل، شوت إضافي…)',
    kcal: 'سعرة',
  );
}

String defaultPriceFormat(double v) =>
    'EGP ${v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2)}';
