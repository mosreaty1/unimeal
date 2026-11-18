import 'package:material_ui/material_ui.dart' hide Text;

import '../i18n.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'orders.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (_, __) {
        final cafe = app.cartCafeId == null ? null : app.cafeById(app.cartCafeId!);
        return SafeArea(
          bottom: false,
          child: Column(children: [
            const PageHeader('Cart', back: false),
            Expanded(
              child: app.cart.isEmpty
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const CupArt(C.sky, size: 90, tilt: -.2),
                      const SizedBox(height: 16),
                      Text('Your cart is empty', style: h3),
                      const SizedBox(height: 4),
                      const Text('Pick something delicious from your campus cafés.', style: small),
                    ]))
                  : Container(
                      margin: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 120),
                      decoration: const BoxDecoration(
                          color: C.ink,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
                      child: ListView(padding: EdgeInsets.zero, children: [
                        if (cafe != null)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
                            child: Row(children: [
                              CafeLogo(cafe, size: 34),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text('${cafe.title} · ${cafe.buildingTitle}',
                                    style: const TextStyle(color: Colors.white60, fontSize: 13)),
                              ),
                            ]),
                          ),
                        for (final l in app.cart) _CartRow(l),
                        const SizedBox(height: 10),
                        _Summary(),
                        const SizedBox(height: 16),
                        SwipeButton(
                          label: 'Checkout',
                          onDone: () => Navigator.push(
                              context, MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                        ),
                      ]),
                    ),
            ),
          ]),
        );
      },
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartLine l;
  const _CartRow(this.l);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(children: [
          Container(
            width: 66, height: 66,
            decoration: BoxDecoration(shape: BoxShape.circle, color: pastel(l.item.tint)),
            child: itemImageBytes(l.item) != null
                ? ClipOval(child: Image.memory(itemImageBytes(l.item)!, fit: BoxFit.cover, width: 66, height: 66))
                : Center(child: l.item.isDrink
                    ? CupArt(l.item.tint, size: 34)
                    : Text(l.item.emoji, style: const TextStyle(fontSize: 32))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.item.title, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
              Text(l.note.isEmpty ? l.sizeText : '${l.sizeText} · ${l.note}',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60, fontSize: 12.5)),
              const SizedBox(height: 6),
              Row(children: [
                GestureDetector(
                    onTap: () => app.changeQty(l, 1),
                    child: const Icon(Icons.add_circle, color: Colors.white, size: 22)),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('${l.qty}', style: const TextStyle(color: Colors.white, fontSize: 15))),
                GestureDetector(
                    onTap: () => app.changeQty(l, -1),
                    child: const Icon(Icons.remove_circle, color: Colors.white54, size: 22)),
              ]),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Text(money(l.total), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ]),
      );
}

class _Summary extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
        child: Column(children: [
          Row(children: [
            const Expanded(child: Text('Pickup fee', style: TextStyle(fontSize: 13))),
            const Text('Free', style: TextStyle(fontWeight: FontWeight.w700)),
          ]),
          const Divider(height: 24),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total Amount', style: TextStyle(fontSize: 15)),
                const SizedBox(height: 4),
                Text(money(app.cartTotal), style: h1.copyWith(fontSize: 36)),
              ]),
            ),
            // Fixed width: a Stack of only positioned children has no intrinsic
            // size and broke the layout of this card inside the Row.
            SizedBox(
                width: 96,
                height: 72,
                child: Stack(children: [
                  PositionedDirectional(end: 36, bottom: 0, child: CupArt(const Color(0xFFD97B3D), size: 40, tilt: .3)),
                  PositionedDirectional(end: 0, bottom: 0, child: CupArt(const Color(0xFF2E86DE), size: 46, tilt: -.1)),
                ])),
          ]),
        ]),
      );
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int slot = 0; // 0 ASAP, 1 +30, 2 +60, 3 custom
  DateTime? custom;
  String pay = 'Pay at pickup';
  bool busy = false;

  DateTime get pickup {
    final n = DateTime.now();
    switch (slot) {
      case 0: return n.add(const Duration(minutes: 15));
      case 1: return n.add(const Duration(minutes: 30));
      case 2: return n.add(const Duration(minutes: 60));
      default: return custom ?? n.add(const Duration(minutes: 15));
    }
  }

  Future<void> _custom() async {
    final t = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(DateTime.now().add(const Duration(minutes: 30))));
    if (t == null) return;
    final n = DateTime.now();
    setState(() {
      custom = DateTime(n.year, n.month, n.day, t.hour, t.minute);
      slot = 3;
    });
  }

  Future<bool> _locationGate() async {
    while (true) {
      final r = await app.checkOnCampus();
      if (r.ok) return true;
      if (!mounted) return false;
      final choice = await showDialog<String>(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          icon: const Icon(Icons.location_off_outlined, size: 36, color: C.warn),
          title: const Text('You need to be on campus'),
          content: Text('${r.msg}\n\n${trf('Orders can only be placed while you are inside {0}.', [app.uni!.title])}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, 'cancel'), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(context, 'retry'), child: const Text('Try again')),
            if (kTestMode)
              TextButton(onPressed: () => Navigator.pop(context, 'bypass'), child: const Text('Test mode: skip')),
          ],
        ),
      );
      if (choice == 'bypass') return true;
      if (choice != 'retry') return false;
    }
  }

  Future<void> _place() async {
    final cafe = app.cafeById(app.cartCafeId!)!;
    final t = pickup;
    final mins = t.hour * 60 + t.minute;
    if (t.isBefore(DateTime.now().add(const Duration(minutes: 9)))) {
      return toast(context, 'Choose a pickup time at least 10 minutes from now');
    }
    if (!cafe.isOpenAt(mins)) {
      return toast(context, trf('{0} is open {1}', [cafe.title, cafe.hours]));
    }
    setState(() => busy = true);
    if (!await _locationGate()) {
      if (mounted) setState(() => busy = false);
      return;
    }
    try {
      final u = app.user!;
      final saved = await app.repo.placeOrder(AppOrder(
        '', '', u.id, u.name, u.uniId, cafe.id, cafe.name, pay,
        [for (final l in app.cart) OrderLine(l.item.name, l.sizeText, l.qty, l.unit, nameAr: l.item.nameAr)],
        app.cartTotal, t, DateTime.now(), 'placed',
      ));
      app.clearCart();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: saved.id, initial: saved, celebrate: true)));
    } catch (e) {
      if (mounted) {
        setState(() => busy = false);
        toast(context, 'Could not place the order. Try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cafe = app.cafeById(app.cartCafeId ?? '');
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const PageHeader('Checkout'),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(12, 6, 12, 12), children: [
              Text('Pickup location', style: h3),
              const SizedBox(height: 10),
              _Box(icon: Icons.storefront_outlined, title: cafe?.title ?? '', sub: cafe?.buildingTitle ?? ''),
              const SizedBox(height: 22),
              Text('Pickup time', style: h3),
              const SizedBox(height: 10),
              Wrap(spacing: 10, runSpacing: 10, children: [
                Tag('ASAP · 15 min', active: slot == 0, onTap: () => setState(() => slot = 0)),
                Tag('In 30 min', active: slot == 1, onTap: () => setState(() => slot = 1)),
                Tag('In 1 hour', active: slot == 2, onTap: () => setState(() => slot = 2)),
                Tag(slot == 3 && custom != null ? fmtTime(custom!) : 'Pick a time…',
                    active: slot == 3, onTap: _custom),
              ]),
              const SizedBox(height: 8),
              Text(trf("We'll have it ready around {0}.", [fmtTime(pickup)]), style: small),
              const SizedBox(height: 22),
              Text('Payment method', style: h3),
              const SizedBox(height: 10),
              for (final p in const [
                ['Pay at pickup', Icons.payments_outlined],
                ['Credit card', Icons.credit_card],
                ['Google Pay', Icons.account_balance_wallet_outlined],
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _Box(
                    icon: p[1] as IconData,
                    title: tr(p[0] as String),
                    onTap: () => setState(() => pay = p[0] as String),
                    trailing: Icon(pay == p[0] ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: pay == p[0] ? C.ink : C.muted),
                  ),
                ),
              const SizedBox(height: 10),
              Row(children: [
                const Expanded(child: Text('Total Amount', style: TextStyle(fontSize: 16))),
                Text(money(app.cartTotal), style: h1.copyWith(fontSize: 32)),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            child: SwipeButton(label: 'Place Order', bg: C.surface, busy: busy, onDone: _place),
          ),
        ]),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _Box({required this.icon, required this.title, this.sub, this.trailing, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(34)),
          child: Row(children: [
            Container(
                width: 50, height: 50,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(icon, color: C.ink)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                if (sub != null) Text(sub!, style: small),
              ]),
            ),
            if (trailing != null) Padding(padding: const EdgeInsets.only(right: 8), child: trailing),
          ]),
        ),
      );
}
