import 'material.dart';
import 'art.dart';
import 'models.dart';
import 'tokens.dart';
import 'widgets.dart';

/// Product view: size picker, big art, quantity stepper, note, swipe-to-add.
class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  final String? subtitle; // e.g. cafeteria name
  final ProductUiStrings strings;
  final String Function(double) formatPrice;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;
  final void Function(ProductSelection) onAddToCart;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.onAddToCart,
    this.subtitle,
    this.strings = const ProductUiStrings(),
    this.formatPrice = defaultPriceFormat,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  String size = 'L';
  int qty = 1;
  late bool fav = widget.isFavorite;
  final note = TextEditingController();

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  ProductSelection get selection => ProductSelection(widget.product, size, qty,
      note.text.trim(), unitPriceFor(widget.product, size));

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final s = widget.strings;
    final t = ProductUiTokens.fontFamily;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(children: [
          PageHeader(s.details,
              trailing: IconCircle(fav ? Icons.favorite : Icons.favorite_border,
                  bg: Colors.white,
                  fg: fav ? Colors.redAccent : ProductUiTokens.ink,
                  onTap: () {
                    setState(() => fav = !fav);
                    widget.onToggleFavorite?.call();
                  })),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), children: [
              Text(p.name.replaceFirst(' ', '\n'), style: ProductUiTokens.h2.copyWith(fontSize: 28)),
              if (widget.subtitle != null) Text(widget.subtitle!, style: ProductUiTokens.small),
              const SizedBox(height: 10),
              SizedBox(
                height: 330,
                child: Row(children: [
                  if (p.isDrink)
                    Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (final z in productSizes)
                        SizeDot(z, selected: size == z, onTap: () => setState(() => size = z)),
                    ]),
                  Expanded(
                    child: Stack(alignment: Alignment.center, children: [
                      Container(
                        margin: const EdgeInsets.only(top: 40),
                        decoration: BoxDecoration(
                            color: pastel(p.color), borderRadius: BorderRadius.circular(40)),
                      ),
                      Align(
                          alignment: Alignment.topCenter,
                          child: AnimatedScale(
                              scale: p.isDrink ? .8 + productSizes.indexOf(size) * .1 : 1.1,
                              duration: const Duration(milliseconds: 200),
                              alignment: Alignment.bottomCenter,
                              child: ProductArt(p, size: 190, tilt: 0))),
                      PositionedDirectional(
                        bottom: 14,
                        start: 18,
                        end: 18,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .65),
                              borderRadius: BorderRadius.circular(22)),
                          child: Row(children: [
                            Expanded(
                                child: Text(p.category,
                                    style: ProductUiTokens.small.copyWith(color: ProductUiTokens.ink))),
                            Text(p.isDrink ? '${productSizeMl[size]}ml' : '${p.calories} ${s.kcal}',
                                style: ProductUiTokens.h2.copyWith(fontSize: 22)),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              if (p.description.isNotEmpty)
                Text(p.description,
                    style: ProductUiTokens.body.copyWith(color: ProductUiTokens.muted, height: 1.4)),
              const SizedBox(height: 14),
              TextField(
                controller: note,
                decoration: InputDecoration(
                  hintText: s.notePlaceholder,
                  prefixIcon: const Icon(Icons.edit_note),
                  filled: true,
                  fillColor: ProductUiTokens.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 18),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                IconCircle(Icons.remove,
                    bg: ProductUiTokens.surface,
                    fg: ProductUiTokens.ink,
                    size: 52,
                    onTap: () => setState(() => qty = qty > 1 ? qty - 1 : 1)),
                Flexible(
                  child: Column(children: [
                    Text(qty.toString().padLeft(2, '0'),
                        style: TextStyle(
                            fontFamily: t, fontSize: 44, fontWeight: FontWeight.w800, color: ProductUiTokens.ink)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                        decoration: BoxDecoration(
                            color: ProductUiTokens.ink, borderRadius: BorderRadius.circular(30)),
                        child: Text(widget.formatPrice(selection.total),
                            style: TextStyle(
                                fontFamily: t, color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ]),
                ),
                IconCircle(Icons.add,
                    bg: ProductUiTokens.surface,
                    fg: ProductUiTokens.ink,
                    size: 52,
                    onTap: () => setState(() => qty++)),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            child: SwipeButton(
              label: s.addToCart,
              icon: Icons.shopping_basket_outlined,
              bg: ProductUiTokens.surface,
              onDone: () => widget.onAddToCart(selection),
            ),
          ),
        ]),
      ),
    );
  }
}
