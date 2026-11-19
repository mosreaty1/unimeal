# product_ui_kit

Pure-UI Flutter package from the Unimeal app: **product list (menu)** and **product view (details)**.
No Firebase, no state management, no routing – you pass data in and get callbacks out.

## Add to your app
```yaml
# pubspec.yaml
dependencies:
  product_ui_kit:
    path: ../product_ui_kit      # or copy lib/ into your project
```
Flutter 3.47+ (Material moved to `material_ui`): change the one line in `lib/src/material.dart`
to `export 'package:material_ui/material_ui.dart';`.

## Use
```dart
ProductUiTokens.fontFamily = 'Thmanyah'; // optional: your font

ProductListScreen(
  title: 'Explore',
  products: products,                       // List<Product>
  categories: const ['Coffee', 'Cold', 'Tea', 'Bites'],
  favoriteIds: favorites,
  strings: ProductUiStrings.ar,             // or const ProductUiStrings() for English
  formatPrice: (v) => '${v.toStringAsFixed(0)} ج.م',
  onProductTap: (p) => Navigator.push(context, MaterialPageRoute(
    builder: (_) => ProductDetailsScreen(
      product: p,
      subtitle: 'Brew Nest',
      onAddToCart: (sel) { /* sel.product, sel.size, sel.quantity, sel.note, sel.total */ },
    ),
  )),
  onQuickAdd: (p) {},
  onToggleFavorite: (p) {},
);
```
Product photos: set `Product.image` (`NetworkImage`, `MemoryImage`, `AssetImage`…). Without it a tinted
cup (drinks) or the emoji (food) is drawn.

RTL/Arabic works automatically from the ambient `Directionality`.

## Files
- `src/product_list_screen.dart` – header, search, category chips, staggered grid
- `src/product_card.dart` – `ProductCard`, `StaggeredProducts`
- `src/product_details_screen.dart` – sizes, art, quantity, note, swipe-to-add
- `src/widgets.dart` – SwipeButton, chips, round buttons, size dots
- `src/art.dart` – CupArt / ProductArt · `src/tokens.dart` – colours & text styles · `src/models.dart`
- `example/main.dart` – runnable demo
