import 'material.dart';
import 'art.dart';
import 'models.dart';
import 'tokens.dart';
import 'widgets.dart';

/// Pastel product card: name, favourite heart, rating, art, price + add button.
class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final String Function(double) formatPrice;
  final VoidCallback? onTap;
  final VoidCallback? onQuickAdd;
  final VoidCallback? onToggleFavorite;
  const ProductCard(
    this.product, {
    super.key,
    this.isFavorite = false,
    this.formatPrice = defaultPriceFormat,
    this.onTap,
    this.onQuickAdd,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 10, 10),
        decoration: BoxDecoration(
            color: pastel(product.color), borderRadius: BorderRadius.circular(30)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Text(product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: ProductUiTokens.h3.copyWith(fontSize: 16, height: 1.15))),
            GestureDetector(
              onTap: onToggleFavorite,
              child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                  size: 20, color: isFavorite ? Colors.redAccent : ProductUiTokens.ink),
            ),
          ]),
          const SizedBox(height: 6),
          RatingChip(product.rating),
          Center(
              child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: ProductArt(product, size: 84))),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 3, 3, 3),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(30)),
            child: Row(children: [
              Expanded(
                  child: Text(formatPrice(product.price),
                      style: TextStyle(
                          fontFamily: ProductUiTokens.fontFamily,
                          fontWeight: FontWeight.w700,
                          fontSize: 13))),
              IconCircle(Icons.shopping_basket_outlined, size: 38, onTap: onQuickAdd),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Two staggered columns (second column is shifted down by [header]).
class StaggeredProducts extends StatelessWidget {
  final List<Product> products;
  final Widget? header; // e.g. "245 items" pill, shown at the top of column 2
  final Widget Function(Product) itemBuilder;
  const StaggeredProducts(
      {super.key, required this.products, required this.itemBuilder, this.header});
  @override
  Widget build(BuildContext context) {
    final a = <Widget>[], b = <Widget>[];
    for (var i = 0; i < products.length; i++) {
      (i.isEven ? a : b).add(Padding(
          padding: const EdgeInsets.only(bottom: 12), child: itemBuilder(products[i])));
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(children: a)),
      const SizedBox(width: 12),
      Expanded(
          child: Column(children: [
        if (header != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: header),
        ...b,
      ])),
    ]);
  }
}
