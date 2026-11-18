import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unimeal/models.dart';
import 'package:unimeal/screens/cart.dart';
import 'package:unimeal/seed.dart' as seed;
import 'package:unimeal/state.dart';

void main() {
  for (final lang in ['ar', 'en']) {
    testWidgets('cart renders without layout errors ($lang)', (t) async {
      uiLang = lang;
      final cafe = seed.cafeterias.first;
      final item = seed.itemsFor(cafe).first;
      app.cafes = [cafe];
      app.cart
        ..clear()
        ..add(CartLine(item, qty: 2));
      t.view.physicalSize = const Size(720, 1560);
      t.view.devicePixelRatio = 2;
      await t.pumpWidget(MaterialApp(
        builder: (c, child) => Directionality(
            textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr, child: child!),
        home: const Scaffold(body: CartScreen()),
      ));
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.byType(CartScreen), findsOneWidget);
    });
  }
}
