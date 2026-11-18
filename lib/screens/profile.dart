import 'package:material_ui/material_ui.dart' hide Text;

import '../i18n.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'orders.dart' show statusColor;

void _pickAvatar(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Choose your avatar', style: h2),
          const SizedBox(height: 16),
          Wrap(spacing: 14, runSpacing: 14, alignment: WrapAlignment.center, children: [
            for (var i = 0; i < avatarStyles.length; i++)
              GestureDetector(
                onTap: () {
                  app.setAvatar(i);
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: app.avatarIndex == i ? C.accent : Colors.transparent, width: 3)),
                  child: UserAvatar(size: 64, index: i),
                ),
              ),
          ]),
          if ((app.user?.photoUrl ?? '').isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Your Google photo is used while you are signed in with Google.', style: small),
          ],
        ]),
      ),
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final u = app.user;
    if (u == null) return const SizedBox();
    return SafeArea(
      bottom: false,
      child: ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 130), children: [
        const PageHeader('Profile', back: false),
        const SizedBox(height: 6),
        Center(
          child: GestureDetector(
            onTap: () => _pickAvatar(context),
            child: Stack(children: [
              UserAvatar(size: 96, index: app.avatarIndex, photoUrl: u.photoUrl),
              PositionedDirectional(
                  end: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: C.ink, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    child: const Icon(Icons.edit, size: 14, color: Colors.white),
                  )),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Center(child: Text(u.name, style: h2)),
        Center(child: Text(app.uni?.title ?? '', style: small)),
        const SizedBox(height: 22),
        _Row(Icons.mail_outline, tr('Email'), u.email),
        _Row(Icons.phone_outlined, tr('Phone'), u.phone),
        _Row(Icons.school_outlined, tr('University'), app.uni?.title ?? ''),
        _Row(Icons.cloud_outlined, tr('Data source'), tr(app.repo.mode)),
        _Row(Icons.language, tr('Language'), app.isArabic ? 'العربية' : 'English'),
        const Align(alignment: AlignmentDirectional.centerStart, child: LangToggle()),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StaffScreen())),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(30)),
            child: Row(children: [
              const Icon(Icons.qr_code_scanner, color: Colors.white),
              const SizedBox(width: 14),
              const Expanded(
                  child: Text('Cafeteria staff mode\nScan pickup QR & manage orders',
                      style: TextStyle(color: Colors.white, height: 1.35, fontWeight: FontWeight.w600))),
              const Icon(Icons.chevron_right, color: Colors.white),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        PillButton('Sign out', dark: false, onTap: () async {
          await app.signOut();
        }),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String k, v;
  const _Row(this.icon, this.k, this.v);
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(24)),
        child: Row(children: [
          Container(
              width: 44, height: 44,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(icon, size: 21)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(k, style: small),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
          ])),
        ]),
      );
}

/// Staff view: live list of this university's orders, with QR scan to
/// find an order and advance its status (preparing → ready → picked up).
class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key});

  Future<void> _scan(BuildContext context, List<AppOrder> orders) async {
    final raw = await Navigator.push<String>(
        context, MaterialPageRoute(builder: (_) => const _ScanPage()));
    if (raw == null || !context.mounted) return;
    final parts = raw.split('|');
    final id = parts.length >= 3 && parts[0] == 'UNIMEAL' ? parts[2] : '';
    final o = orders.where((x) => x.id == id).firstOrNull;
    if (o == null) return toast(context, 'Order not found for this university');
    if (!context.mounted) return;
    showOrderSheet(context, o);
  }

  void showOrderSheet(BuildContext context, AppOrder o) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('#${o.code} · ${o.userName}', style: h2)),
            Text(money(o.total), style: h3),
          ]),
          Text('${cafeLabel(o)} · ${fmtTime(o.pickupAt)} · ${tr(o.payment)}', style: small),
          const Divider(height: 24),
          for (final l in o.lines) Text('${l.qty} × ${l.title} (${l.sizeText})', style: body),
          const SizedBox(height: 18),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final s in statuses.skip(1))
              Tag(statusText[s]!, active: o.status == s, onTap: () {
                app.repo.setStatus(o.id, s);
                Navigator.pop(context);
              }),
          ]),
          const SizedBox(height: 10),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<AppOrder>>(
          stream: app.repo.ordersForUniversity(app.user!.uniId),
          builder: (context, snap) {
            final orders = snap.data ?? [];
            return Column(children: [
              PageHeader('Staff · Orders',
                  trailing: IconCircle(Icons.qr_code_scanner, onTap: () => _scan(context, orders))),
              Expanded(
                child: orders.isEmpty
                    ? const Center(child: Text('No orders yet', style: TextStyle(color: C.muted)))
                    : ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 30), children: [
                        for (final o in orders)
                          GestureDetector(
                            onTap: () => showOrderSheet(context, o),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(26)),
                              child: Row(children: [
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text('#${o.code} · ${o.userName}', style: h3.copyWith(fontSize: 16)),
                                    Text('${cafeLabel(o)} · ${fmtTime(o.pickupAt)} · ${money(o.total)}', style: small),
                                  ]),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                      color: statusColor(o.status).withValues(alpha: .15),
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Text(statusText[o.status]!,
                                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: statusColor(o.status))),
                                ),
                              ]),
                            ),
                          ),
                      ]),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class _ScanPage extends StatefulWidget {
  const _ScanPage();
  @override
  State<_ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<_ScanPage> {
  bool done = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        MobileScanner(onDetect: (cap) {
          final v = cap.barcodes.firstOrNull?.rawValue;
          if (v != null && !done) {
            done = true;
            Navigator.pop(context, v);
          }
        }),
        SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: RoundBack())),
        Center(
            child: Container(
          width: 250, height: 250,
          decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3), borderRadius: BorderRadius.circular(32)),
        )),
        const Align(
            alignment: Alignment(0, .75),
            child: Text('Point the camera at the customer\'s QR code',
                style: TextStyle(color: Colors.white, fontSize: 15))),
      ]),
    );
  }
}
