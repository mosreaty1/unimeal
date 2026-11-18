import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unimeal/models.dart';
import 'package:unimeal/screens/home.dart';
import 'package:unimeal/seed.dart' as seed;
import 'package:unimeal/state.dart';

void main() {
  for (final lang in ['ar', 'en']) {
    testWidgets('cafe cards lay out inside the screen ($lang)', (t) async {
      uiLang = lang;
      app.cafes = seed.cafeterias.take(3).toList();
      t.view.physicalSize = const Size(720, 1560);
      t.view.devicePixelRatio = 2;
      await t.pumpWidget(MaterialApp(
        builder: (c, child) => Directionality(
            textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr, child: child!),
        home: Scaffold(
          body: SizedBox(
            height: 250,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: LayoutBuilder(
                builder: (context, c) => ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: app.cafes.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => SizedBox(width: c.maxWidth * .88, child: CafeCard(app.cafes[i])),
                ),
              ),
            ),
          ),
        ),
      ));
      await t.pump();
      expect(t.takeException(), isNull);
      final first = t.getRect(find.byType(CafeCard).first);
      expect(first.left >= 0 && first.right <= 360, isTrue, reason: '$first');
    });
  }
}
