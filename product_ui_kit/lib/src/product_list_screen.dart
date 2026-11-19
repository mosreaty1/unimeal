import 'material.dart';
import 'models.dart';
import 'product_card.dart';
import 'tokens.dart';
import 'widgets.dart';

/// Menu screen: header, search, category chips, staggered product grid.
class ProductListScreen extends StatefulWidget {
  final String title;
  final List<Product> products;
  final List<String> categories; // without "All" (added automatically)
  final Set<String> favoriteIds;
  final ProductUiStrings strings;
  final String Function(double) formatPrice;
  final bool showSearch;
  final bool showBack;
  final void Function(Product) onProductTap;
  final void Function(Product)? onQuickAdd;
  final void Function(Product)? onToggleFavorite;
  /// Translate a category name for display (value passed to filtering stays as-is).
  final String Function(String)? categoryLabel;

  const ProductListScreen({
    super.key,
    required this.title,
    required this.products,
    required this.categories,
    required this.onProductTap,
    this.onQuickAdd,
    this.onToggleFavorite,
    this.favoriteIds = const {},
    this.strings = const ProductUiStrings(),
    this.formatPrice = defaultPriceFormat,
    this.showSearch = true,
    this.showBack = true,
    this.categoryLabel,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  String? category; // null = All
  String query = '';

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final items = widget.products.where((p) {
      if (category != null && p.category != category) return false;
      if (query.isNotEmpty && !p.name.toLowerCase().contains(query.toLowerCase())) return false;
      return true;
    }).toList();
    String label(String c) => widget.categoryLabel?.call(c) ?? c;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(children: [
          PageHeader(widget.title, back: widget.showBack),
          if (widget.showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  hintText: s.search,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: ProductUiTokens.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 18),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                ),
              ),
            ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final c in [null, ...widget.categories])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: CategoryChip(c == null ? s.all : label(c),
                        active: category == c, onTap: () => setState(() => category = c)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 30), children: [
              StaggeredProducts(
                products: items,
                header: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  decoration: BoxDecoration(
                      color: ProductUiTokens.surface, borderRadius: BorderRadius.circular(24)),
                  child: Row(children: [
                    Expanded(child: Text('${items.length} ${s.items}', style: ProductUiTokens.body)),
                    const Icon(Icons.tune, size: 20),
                  ]),
                ),
                itemBuilder: (p) => ProductCard(
                  p,
                  isFavorite: widget.favoriteIds.contains(p.id),
                  formatPrice: widget.formatPrice,
                  onTap: () => widget.onProductTap(p),
                  onQuickAdd: widget.onQuickAdd == null ? null : () => widget.onQuickAdd!(p),
                  onToggleFavorite:
                      widget.onToggleFavorite == null ? null : () => widget.onToggleFavorite!(p),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
