import 'package:material_ui/material_ui.dart' hide Text;

import '../i18n.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'common.dart';

class ItemScreen extends StatefulWidget {
  final MenuItem item;
  const ItemScreen({super.key, required this.item});
  @override
  State<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends State<ItemScreen> {
  String size = 'L';
  int qty = 1;
  final note = TextEditingController();

  CartLine get line => CartLine(widget.item, size: size, qty: qty, note: note.text.trim());

  @override
  Widget build(BuildContext context) {
    final it = widget.item;
    final cafe = app.cafeById(it.cafeId);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          PageHeader('Details',
              trailing: ListenableBuilder(
                listenable: app,
                builder: (_, __) => IconCircle(
                    app.isFav(it.id) ? Icons.favorite : Icons.favorite_border,
                    bg: Colors.white,
                    fg: app.isFav(it.id) ? Colors.redAccent : C.ink,
                    onTap: () => app.toggleFav(it.id)),
              )),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), children: [
              Text(it.title.replaceFirst(' ', '\n'), style: h2.copyWith(fontSize: 28)),
              if (cafe != null) Text('${cafe.title} · ${cafe.buildingTitle}', style: small),
              const SizedBox(height: 10),
              SizedBox(
                height: 330,
                child: Row(children: [
                  if (it.isDrink)
                    Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (final s in sizeLabels)
                        GestureDetector(
                          onTap: () => setState(() => size = s),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            margin: const EdgeInsets.symmetric(vertical: 9),
                            width: 52,
                            height: 52,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: size == s ? C.ink : C.surface),
                            child: Text(s,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: size == s ? Colors.white : C.ink)),
                          ),
                        ),
                    ]),
                  Expanded(
                    child: Stack(alignment: Alignment.center, children: [
                      Container(
                        margin: const EdgeInsets.only(top: 40),
                        decoration: BoxDecoration(
                            color: pastel(it.tint),
                            borderRadius: BorderRadius.circular(40)),
                      ),
                      Align(
                          alignment: Alignment.topCenter,
                          child: AnimatedScale(
                              scale: it.isDrink ? .8 + sizeLabels.indexOf(size) * .1 : 1.1,
                              duration: const Duration(milliseconds: 200),
                              alignment: Alignment.bottomCenter,
                              child: ItemArt(it, size: 190, tilt: 0))),
                      Positioned(
                        bottom: 14,
                        left: 18,
                        right: 18,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .65),
                              borderRadius: BorderRadius.circular(22)),
                          child: Row(children: [
                            Expanded(
                                child: Text(it.category == 'Coffee' ? 'Foamed\nMilk' : it.category,
                                    style: small.copyWith(color: C.ink))),
                            Text(it.isDrink ? '${sizeMl[size]}ml' : '${it.kcal} ${tr('kcal')}',
                                style: h2.copyWith(fontSize: 22)),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              Text(it.descTitle, style: body.copyWith(color: C.muted, height: 1.4)),
              const SizedBox(height: 14),
              TextField(
                controller: note,
                decoration: InputDecoration(
                    hintText: tr('Add a note (less sugar, extra shot…)'),
                    prefixIcon: Icon(Icons.edit_note)),
              ),
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                IconCircle(Icons.remove,
                    bg: C.surface, fg: C.ink, size: 52,
                    onTap: () => setState(() => qty = qty > 1 ? qty - 1 : 1)),
                Column(children: [
                  Text(qty.toString().padLeft(2, '0'), style: h1.copyWith(fontSize: 44)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                    decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(30)),
                    child: Text(money(line.total),
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                  ),
                ]),
                IconCircle(Icons.add,
                    bg: C.surface, fg: C.ink, size: 52,
                    onTap: () => setState(() => qty++)),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            child: SwipeButton(
              label: 'Add To Cart',
              icon: Icons.shopping_basket_outlined,
              bg: C.surface,
              onDone: () async {
                if (await tryAdd(context, line) && context.mounted) Navigator.pop(context);
              },
            ),
          ),
        ]),
      ),
    );
  }
}
