import 'material.dart';
import 'tokens.dart';

/// One tab of the bottom bar.
class NavItem {
  final IconData icon;
  final String label;
  final int badge; // > 0 shows a small counter bubble (e.g. cart count)
  const NavItem(this.icon, this.label, {this.badge = 0});
}

/// Black rounded bottom bar with a floating round centre button.
///
/// * [items] – tabs in order. The item at [centerIndex] (default: the middle
///   one) is drawn as the big floating button, all others as icon + label.
/// * Works in LTR and RTL, stays above the system navigation bar (SafeArea),
///   and shows badges.
///
/// ```dart
/// CurvedBottomNav(
///   currentIndex: i,
///   onTap: (v) => setState(() => i = v),
///   items: const [
///     NavItem(Icons.home_outlined, 'Home'),
///     NavItem(Icons.favorite_border, 'Favorite'),
///     NavItem(Icons.qr_code_2_rounded, 'Orders'),      // centre button
///     NavItem(Icons.shopping_bag_outlined, 'Cart', badge: 2),
///     NavItem(Icons.person_outline, 'Profile'),
///   ],
/// )
/// ```
class CurvedBottomNav extends StatelessWidget {
  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int? centerIndex;
  final Color background;
  final Color activeColor;
  final Color inactiveColor;
  final Color centerColor;
  final Color centerActiveColor;

  const CurvedBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.centerIndex,
    this.background = ProductUiTokens.ink,
    this.activeColor = ProductUiTokens.accent,
    this.inactiveColor = Colors.white,
    this.centerColor = const Color(0xFF14B8D4),
    this.centerActiveColor = ProductUiTokens.accent,
  });

  Widget _tab(int i) {
    final it = items[i];
    final on = currentIndex == i;
    final color = on ? activeColor : inactiveColor;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(i),
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              Icon(it.icon, color: color, size: 24),
              if (it.badge > 0)
                PositionedDirectional(
                  end: -8,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: activeColor, shape: BoxShape.circle),
                    child: Text('${it.badge}',
                        style: const TextStyle(
                            fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
            ]),
            const SizedBox(height: 4),
            Text(it.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontFamily: ProductUiTokens.fontFamily, fontSize: 11, color: color)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = centerIndex ?? items.length ~/ 2;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: SizedBox(
          height: 96,
          child: Stack(alignment: Alignment.bottomCenter, children: [
            Container(
              height: 72,
              decoration:
                  BoxDecoration(color: background, borderRadius: BorderRadius.circular(40)),
              child: Row(children: [
                const SizedBox(width: 8),
                for (var i = 0; i < items.length; i++)
                  if (i == c) const SizedBox(width: 84) else _tab(i),
                const SizedBox(width: 8),
              ]),
            ),
            Positioned(
              top: 0,
              child: GestureDetector(
                onTap: () => onTap(c),
                child: Container(
                  width: 74,
                  height: 74,
                  padding: const EdgeInsets.all(7),
                  decoration:
                      const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Container(
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: currentIndex == c ? centerActiveColor : centerColor),
                    child: Icon(items[c].icon, color: Colors.white, size: 30),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Ready-made shell: pages in an IndexedStack + [CurvedBottomNav].
/// Content scrolls *behind* the floating bar (add ~130 bottom padding to lists).
class NavShell extends StatefulWidget {
  final List<NavItem> items;
  final List<Widget> pages; // same length/order as items
  final int initialIndex;
  final ValueChanged<int>? onChanged;
  const NavShell(
      {super.key,
      required this.items,
      required this.pages,
      this.initialIndex = 0,
      this.onChanged})
      : assert(items.length == pages.length);
  @override
  State<NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<NavShell> {
  late int index = widget.initialIndex;
  @override
  Widget build(BuildContext context) => Scaffold(
        extendBody: true,
        backgroundColor: Colors.white,
        body: IndexedStack(index: index, children: widget.pages),
        bottomNavigationBar: CurvedBottomNav(
          items: widget.items,
          currentIndex: index,
          onTap: (i) {
            setState(() => index = i);
            widget.onChanged?.call(i);
          },
        ),
      );
}
