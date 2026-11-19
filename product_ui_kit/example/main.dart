// Copy this into a Flutter app (or run: flutter create demo && use this as lib/main.dart)
// to see the kit working. Add  product_ui_kit: { path: ../product_ui_kit }  to pubspec.
import 'package:flutter/material.dart';
import 'package:product_ui_kit/product_ui_kit.dart';

const demoProducts = [
  Product(id: '1', name: 'Iced Latte', description: 'Cold milk over ice with a double shot',
      category: 'Cold', price: 65, rating: 4.9, color: Color(0xFF2E86DE)),
  Product(id: '2', name: 'Latte', description: 'Smooth espresso with steamed milk',
      category: 'Coffee', price: 60, rating: 4.8, color: Color(0xFF7B4FD6)),
  Product(id: '3', name: 'Croissant', description: 'Buttery and flaky',
      category: 'Bites', price: 40, rating: 4.7, color: Color(0xFFE8A33D), isDrink: false, emoji: '🥐', calories: 270),
  Product(id: '4', name: 'Karak Tea', description: 'Spiced tea simmered with milk',
      category: 'Tea', price: 35, rating: 4.8, color: Color(0xFFE0952B)),
];

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => ProductListScreen(
            title: 'Explore',
            products: demoProducts,
            categories: const ['Coffee', 'Cold', 'Tea', 'Bites'],
            onProductTap: (p) => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(
                  product: p,
                  subtitle: 'Brew Nest',
                  onAddToCart: (sel) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${sel.quantity} × ${sel.product.name} (${sel.size})')));
                  },
                ),
              ),
            ),
          ),
        ),
      );
}
