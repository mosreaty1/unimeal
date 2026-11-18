import 'package:material_ui/material_ui.dart' hide Text;

import '../i18n.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'item.dart';

/// Selected bottom tab; lets any screen jump to Cart / Orders.
final tabIndex = ValueNotifier<int>(0);

/// Adds to cart. The cart holds a single cafeteria, so mixing asks first.
Future<bool> tryAdd(BuildContext context, CartLine l) async {
  if (app.cart.isNotEmpty && app.cartCafeId != l.item.cafeId) {
    final other = app.cafeById(app.cartCafeId!)?.title ?? tr('another cafeteria');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text('Start a new cart?'),
        content: Text(trf('Your cart has items from {0}. Orders go to one cafeteria at a time.', [other])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Start new')),
        ],
      ),
    );
    if (ok != true) return false;
    app.clearCart();
  }
  app.addToCart(l);
  if (context.mounted) toast(context, trf('{0} added to cart', [l.item.title]));
  return true;
}

class ItemCard extends StatelessWidget {
  final MenuItem item;
  final bool compact;
  const ItemCard(this.item, {super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final bg = pastel(item.tint);
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => ItemScreen(item: item))),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(30)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(item.title, style: h3.copyWith(fontSize: 16, height: 1.15))),
            ListenableBuilder(
              listenable: app,
              builder: (_, __) => GestureDetector(
                onTap: () => app.toggleFav(item.id),
                child: Icon(app.isFav(item.id) ? Icons.favorite : Icons.favorite_border,
                    size: 20, color: app.isFav(item.id) ? Colors.redAccent : C.ink),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          RatingChip(item.rating),
          Center(
              child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ItemArt(item, size: compact ? 70 : 84),
          )),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 3, 3, 3),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(30)),
            child: Row(children: [
              Expanded(
                  child: Text(money(item.price),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
              IconCircle(Icons.shopping_basket_outlined,
                  size: 38,
                  onTap: () => tryAdd(context,
                      CartLine(item, size: item.isDrink ? 'M' : 'L'))),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Two staggered columns like the "Explore" screen in the design.
class StaggeredItems extends StatelessWidget {
  final List<MenuItem> items;
  final Widget? header;
  const StaggeredItems(this.items, {super.key, this.header});
  @override
  Widget build(BuildContext context) {
    final left = <Widget>[], right = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      (i.isEven ? left : right)
          .add(Padding(padding: const EdgeInsets.only(bottom: 12), child: ItemCard(items[i])));
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(children: left)),
      const SizedBox(width: 12),
      Expanded(
          child: Column(children: [
        if (header != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: header),
        ...right,
      ])),
    ]);
  }
}
