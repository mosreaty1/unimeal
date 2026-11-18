import 'package:material_ui/material_ui.dart' hide Text;

import '../i18n.dart';

import '../models.dart';
import '../seed.dart' as seed;
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cart.dart';
import 'common.dart';
import 'orders.dart';
import 'profile.dart';

class Shell extends StatelessWidget {
  const Shell({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tabIndex,
      builder: (_, i, __) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => Scaffold(
          extendBody: true,
          body: IndexedStack(index: i, children: [
            HomeScreen(),
            FavoritesScreen(),
            OrdersScreen(),
            CartScreen(),
            ProfileScreen(),
          ]),
          bottomNavigationBar: UniNavBar(
              index: i, cartCount: app.cartCount, onTap: (v) => tabIndex.value = v),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String cat = 'All';
  String q = '';
  bool? onCampus;

  @override
  void initState() {
    super.initState();
    app.checkOnCampus().then((r) => mounted ? setState(() => onCampus = r.ok) : null);
  }

  @override
  Widget build(BuildContext context) {
    final u = app.user!;
    final items = app.allItems.where((i) {
      if (cat != 'All' && i.category != cat) return false;
      if (q.isNotEmpty && !(i.name + i.nameAr).toLowerCase().contains(q.toLowerCase())) return false;
      return true;
    }).toList();
    // Show every distinct product once on the home grid (cheapest cafeteria first).
    final seen = <String>{};
    final unique = (items..sort((a, b) => a.price.compareTo(b.price)))
        .where((i) => seen.add(i.name))
        .toList();

    return SafeArea(
      bottom: false,
      child: ListView(padding: const EdgeInsets.fromLTRB(12, 14, 12, 130), children: [
        Row(children: [
          Expanded(
              child: Text('${tr('Hello,')}\n${u.name}', style: h2.copyWith(fontWeight: FontWeight.w500, fontSize: 25))),
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.line)),
            child: const Icon(Icons.notifications_none, color: C.ink),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
              radius: 26,
              backgroundColor: C.sky,
              child: Text(u.name.isEmpty ? '?' : u.name[0].toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w800, color: C.ink, fontSize: 20))),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.school_outlined, size: 17, color: C.muted),
          const SizedBox(width: 6),
          Flexible(child: Text(app.uni?.title ?? '', style: small.copyWith(fontSize: 13.5), overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: (onCampus == true ? C.good : C.warn).withValues(alpha: .13),
                borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.location_on, size: 13, color: onCampus == true ? C.good : C.warn),
              const SizedBox(width: 3),
              Text(onCampus == null ? 'Checking…' : onCampus! ? 'On campus' : 'Off campus',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: onCampus == true ? C.good : C.warn)),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        TextField(
          onChanged: (v) => setState(() => q = v),
          decoration: InputDecoration(hintText: tr('Search drinks & food…'), prefixIcon: Icon(Icons.search)),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 50,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final c in seed.categories)
              Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Tag(c, active: cat == c, onTap: () => setState(() => cat = c))),
          ]),
        ),
        const SizedBox(height: 18),
        Text('Cafeterias at your university', style: h3),
        const SizedBox(height: 12),
        // Horizontal card list: each card is a fixed share of the screen width,
        // and cards may slide out to the very screen edge (no clipping).
        SizedBox(
          height: 250,
          child: LayoutBuilder(
            builder: (context, c) => ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: app.cafes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => SizedBox(
                width: c.maxWidth * .88,
                child: CafeCard(app.cafes[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(children: [
          Expanded(child: Text('Popular on campus', style: h3)),
          Text(trf('{0} items', [unique.length]), style: small),
        ]),
        const SizedBox(height: 12),
        if (unique.isEmpty)
          const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('Nothing found')))
        else
          StaggeredItems(unique),
      ]),
    );
  }
}

class CafeCard extends StatelessWidget {
  final Cafeteria c;
  const CafeCard(this.c, {super.key});
  @override
  Widget build(BuildContext context) {
    final bg = Color(c.color);
    final sample = app.itemsOf(c.id).where((i) => i.isDrink).toList();
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CafeMenuScreen(c))),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(36)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Text takes the space left of the logo, so they never overlap.
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: h2.copyWith(fontSize: 24, height: 1.15)),
                const SizedBox(height: 8),
                RatingChip(c.rating),
                const SizedBox(height: 10),
                Row(children: [
                  const Icon(Icons.place_outlined, size: 15),
                  const SizedBox(width: 4),
                  Expanded(child: Text(c.buildingTitle, style: const TextStyle(fontSize: 12.5), maxLines: 2, overflow: TextOverflow.ellipsis)),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.schedule, size: 15),
                  const SizedBox(width: 4),
                  Expanded(child: Text(c.hours, style: const TextStyle(fontSize: 12.5), maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
              ]),
            ),
            const SizedBox(width: 10),
            cafeLogoBytes(c) != null
                ? CafeLogo(c, size: 92, plain: true)
                : CupArt(sample.isNotEmpty ? sample.first.tint : C.accent, size: 84, tilt: .22),
          ]),
          const Spacer(),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .6), borderRadius: BorderRadius.circular(30)),
            child: Row(children: [
              Container(
                width: 8, height: 8,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.isOpen ? C.good : Colors.redAccent),
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(c.isOpen ? 'Open now' : 'Closed',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
              IconCircle(isRtl(context) ? Icons.arrow_back : Icons.arrow_forward, size: 42),
            ]),
          ),
        ]),
      ),
    );
  }
}

class CafeMenuScreen extends StatefulWidget {
  final Cafeteria cafe;
  const CafeMenuScreen(this.cafe, {super.key});
  @override
  State<CafeMenuScreen> createState() => _CafeMenuScreenState();
}

class _CafeMenuScreenState extends State<CafeMenuScreen> {
  String cat = 'All';
  @override
  Widget build(BuildContext context) {
    final all = app.itemsOf(widget.cafe.id);
    final items = all.where((i) => cat == 'All' || i.category == cat).toList();
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          PageHeader(widget.cafe.title),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              if (cafeLogoBytes(widget.cafe) != null) ...[
                CafeLogo(widget.cafe, size: 40, plain: true),
                const SizedBox(width: 10),
              ],
              const Icon(Icons.place_outlined, size: 16, color: C.muted),
              const SizedBox(width: 4),
              Expanded(child: Text('${widget.cafe.buildingTitle} · ${widget.cafe.hours}', style: small)),
              Text(widget.cafe.isOpen ? 'Open' : 'Closed',
                  style: TextStyle(fontWeight: FontWeight.w700, color: widget.cafe.isOpen ? C.good : Colors.redAccent)),
            ]),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              for (final c in seed.categories)
                Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Tag(c, active: cat == c, onTap: () => setState(() => cat = c))),
            ]),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 30), children: [
              StaggeredItems(items,
                  header: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(24)),
                    child: Row(children: [
                      Expanded(child: Text(trf('{0} items', [items.length]), style: body)),
                      const Icon(Icons.tune, size: 20),
                    ]),
                  )),
            ]),
          ),
        ]),
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final favs = app.allItems.where((i) => app.isFav(i.id)).toList();
    return SafeArea(
      bottom: false,
      child: Column(children: [
        const PageHeader('Favorites', back: false),
        Expanded(
          child: favs.isEmpty
              ? const Center(
                  child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text('Tap the heart on any drink or snack to save it here.',
                          textAlign: TextAlign.center, style: TextStyle(color: C.muted))))
              : ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 130), children: [StaggeredItems(favs)]),
        ),
      ]),
    );
  }
}
