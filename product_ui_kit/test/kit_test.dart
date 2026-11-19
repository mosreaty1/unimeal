import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:product_ui_kit/product_ui_kit.dart';

const items = [
  Product(id: '1', name: 'Iced Latte', description: 'Cold milk over ice with a double shot',
      category: 'Cold', price: 65, rating: 4.9, color: Color(0xFF2E86DE)),
  Product(id: '2', name: 'Latte', category: 'Coffee', price: 60, rating: 4.8, color: Color(0xFF7B4FD6)),
  Product(id: '3', name: 'Croissant', category: 'Bites', price: 40, color: Color(0xFFE8A33D),
      isDrink: false, emoji: '🥐', calories: 270),
  Product(id: '4', name: 'Karak Tea', category: 'Tea', price: 35, rating: 4.8, color: Color(0xFFE0952B)),
];

Future<void> loadFont() async {
  final f = File('../assets/fonts/thmanyahsans-Medium.otf');
  if (!f.existsSync()) return;
  final loader = FontLoader('Thmanyah')..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
  await loader.load();
  ProductUiTokens.fontFamily = 'Thmanyah';
}

void main() {
  setUpAll(loadFont);
  for (final rtl in [false, true]) {
    final tag = rtl ? 'ar' : 'en';
    testWidgets('list + details render ($tag)', (t) async {
      t.view.physicalSize = const Size(720, 1500);
      t.view.devicePixelRatio = 2;
      ProductSelection? added;
      await t.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (c, child) => Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr, child: child!),
        home: ProductListScreen(
          title: rtl ? 'استكشف' : 'Explore',
          strings: rtl ? ProductUiStrings.ar : const ProductUiStrings(),
          products: items,
          categories: const ['Coffee', 'Cold', 'Tea', 'Bites'],
          onProductTap: (_) {},
        ),
      ));
      await t.pump();
      expect(t.takeException(), isNull);

      await t.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (c, child) => Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr, child: child!),
        home: ProductDetailsScreen(
          product: items.first,
          subtitle: 'Brew Nest',
          strings: rtl ? ProductUiStrings.ar : const ProductUiStrings(),
          onAddToCart: (s) => added = s,
        ),
      ));
      await t.pump();
      expect(t.takeException(), isNull);
      await t.ensureVisible(find.byIcon(Icons.add));
      await t.pump();
      await t.tap(find.byIcon(Icons.add));
      await t.tap(find.byIcon(Icons.shopping_basket_outlined));
      await t.pump();
      expect(added?.quantity, 2);
      expect(added?.size, 'L');
      expect(added?.unitPrice, 65 * 1.25);
    });
  }
}
