import 'package:material_ui/material_ui.dart' hide Text;

import '../i18n.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'common.dart';

Color statusColor(String s) => switch (s) {
      'ready' => C.good,
      'picked_up' => C.muted,
      'preparing' => C.warn,
      _ => C.accent,
    };

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(children: [
        const PageHeader('My Orders', back: false),
        Expanded(
          child: StreamBuilder<List<AppOrder>>(
            stream: app.user == null ? null : app.repo.ordersForUser(app.user!.id),
            builder: (context, snap) {
              final list = snap.data ?? [];
              if (snap.connectionState == ConnectionState.waiting && list.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (list.isEmpty) {
                return const Center(
                    child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Text('No orders yet. Your pickup QR codes will appear here.',
                            textAlign: TextAlign.center, style: TextStyle(color: C.muted))));
              }
              return ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 130), children: [
                for (final o in list) _OrderTile(o),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final AppOrder o;
  const _OrderTile(this.o);
  @override
  Widget build(BuildContext context) {
    final active = o.status != 'picked_up';
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id, initial: o))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: active ? C.ink : C.surface, borderRadius: BorderRadius.circular(30)),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: QrImageView(data: o.qrData, size: 62, padding: EdgeInsets.zero),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(cafeLabel(o),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: active ? Colors.white : C.ink)),
              const SizedBox(height: 2),
              Text(trf('{0} items · {1}', [o.lines.fold<int>(0, (a, l) => a + l.qty), money(o.total)]),
                  style: TextStyle(fontSize: 12.5, color: active ? Colors.white70 : C.muted)),
              Text(trf('Pickup {0} {1}', [fmtDay(o.pickupAt), fmtTime(o.pickupAt)]),
                  style: TextStyle(fontSize: 12.5, color: active ? Colors.white70 : C.muted)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: statusColor(o.status).withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(20)),
                child: Text(statusText[o.status] ?? o.status,
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: active ? Colors.white : statusColor(o.status))),
              ),
            ]),
          ),
          Icon(Icons.chevron_right, color: active ? Colors.white : C.ink),
        ]),
      ),
    );
  }
}

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  final AppOrder initial;
  final bool celebrate;
  const OrderDetailScreen(
      {super.key, required this.orderId, required this.initial, this.celebrate = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: StreamBuilder<List<AppOrder>>(
            stream: app.repo.ordersForUser(app.user!.id),
            builder: (context, snap) {
              final o = (snap.data ?? []).where((x) => x.id == orderId).firstOrNull ?? initial;
              final step = statuses.indexOf(o.status);
              return Column(children: [
                PageHeader(celebrate ? 'Order placed' : 'Order details',
                    back: true),
                Expanded(
                  child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(36)),
                      child: Column(children: [
                        Text(cafeLabel(o), style: h2),
                        const SizedBox(height: 4),
                        Text(trf('Pickup {0} at {1}', [fmtDay(o.pickupAt), fmtTime(o.pickupAt)]), style: small),
                        const SizedBox(height: 18),
                        QrImageView(data: o.qrData, size: 200),
                        const SizedBox(height: 6),
                        Text(o.code, style: h1.copyWith(letterSpacing: 8, fontSize: 30)),
                        const SizedBox(height: 4),
                        const Text('Show this QR at the counter to collect your order', style: small, textAlign: TextAlign.center),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
                      child: Column(children: [
                        for (var i = 0; i < statuses.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(children: [
                              Container(
                                width: 26, height: 26,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: i <= step ? statusColor(statuses[step]) : C.surface),
                                child: Icon(i <= step ? Icons.check : null, size: 16, color: Colors.white),
                              ),
                              const SizedBox(width: 14),
                              Text(statusText[statuses[i]]!,
                                  style: TextStyle(
                                      fontWeight: i == step ? FontWeight.w800 : FontWeight.w500,
                                      color: i <= step ? C.ink : C.muted)),
                            ]),
                          ),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
                      child: Column(children: [
                        for (final l in o.lines)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(children: [
                              Expanded(child: Text('${l.qty} × ${l.title}  ·  ${l.sizeText}', style: body)),
                              Text(money(l.price * l.qty), style: const TextStyle(fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        const Divider(height: 22),
                        Row(children: [
                          Expanded(child: Text('${tr('Total')} · ${tr(o.payment)}', style: body)),
                          Text(money(o.total), style: h3),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    if (celebrate)
                      PillButton('Back to home', onTap: () {
                        tabIndex.value = 0;
                        Navigator.popUntil(context, (r) => r.isFirst);
                      })
                    else if (o.status == 'picked_up')
                      PillButton('Order again', onTap: () async {
                        final all = app.allItems;
                        for (final l in o.lines) {
                          final m = all.where((i) => i.cafeId == o.cafeId && i.name == l.name).firstOrNull;
                          if (m != null) {
                            final size = m.isDrink
                                ? sizeLabels.firstWhere((s) => l.sizeText.startsWith('$s,'), orElse: () => 'L')
                                : 'L';
                            await tryAdd(context, CartLine(m, size: size, qty: l.qty));
                          }
                        }
                        tabIndex.value = 3;
                        if (context.mounted) Navigator.popUntil(context, (r) => r.isFirst);
                      }),
                  ]),
                ),
              ]);
            },
          ),
        ),
      ),
    );
  }
}
