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

  for (final rtl in [false, true]) {
    testWidgets('bottom nav works (${rtl ? 'rtl' : 'ltr'})', (t) async {
      t.view.physicalSize = const Size(720, 1500);
      t.view.devicePixelRatio = 2;
      final taps = <int>[];
      await t.pumpWidget(MaterialApp(
        builder: (c, child) => Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr, child: child!),
        home: NavShell(
          onChanged: taps.add,
          items: const [
            NavItem(Icons.home_outlined, 'Home'),
            NavItem(Icons.favorite_border, 'Favorite'),
            NavItem(Icons.qr_code_2_rounded, 'Orders'),
            NavItem(Icons.shopping_bag_outlined, 'Cart', badge: 3),
            NavItem(Icons.person_outline, 'Profile'),
          ],
          pages: [for (var i = 0; i < 5; i++) Center(child: Text('page $i'))],
        ),
      ));
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.text('3'), findsOneWidget); // badge
      expect(find.text('page 0'), findsOneWidget);
      await t.tap(find.byIcon(Icons.qr_code_2_rounded)); // centre button
      await t.pump();
      expect(taps, [2]);
      expect(find.text('page 2'), findsOneWidget);
      await t.tap(find.text('Profile'));
      await t.pump();
      expect(taps, [2, 4]);
    });
  }
}
