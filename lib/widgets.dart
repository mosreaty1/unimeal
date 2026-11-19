import 'dart:math' as math;

import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' hide Text;
import 'package:material_ui/material_ui.dart' as m show Text;

import 'i18n.dart';

import 'models.dart';
import 'state.dart';
import 'theme.dart';

/// Soft sky-blue gradient used behind the welcome / auth screens.
class SkyBackground extends StatelessWidget {
  final Widget child;
  const SkyBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8CCBFF), Color(0xFFD9F1FF), Color(0xFFF4FBFF)],
          ),
        ),
        child: child,
      );
}

class RoundBack extends StatelessWidget {
  final VoidCallback? onTap;
  final IconData icon;
  const RoundBack({super.key, this.onTap, this.icon = Icons.arrow_back});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap ?? () => Navigator.maybePop(context),
        customBorder: const CircleBorder(),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: C.line)),
          child: Icon(icon, color: C.ink, size: 22),
        ),
      );
}

/// Page header: round back button + centered title (matches the design).
class PageHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final bool back;
  const PageHeader(this.title, {super.key, this.trailing, this.back = true});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(children: [
          back ? const RoundBack() : const SizedBox(width: 52),
          Expanded(child: Center(child: Text(title, style: h2.copyWith(fontSize: 22)))),
          SizedBox(width: 52, child: trailing),
        ]),
      );
}

/// Dark pill button with an arrow thumb – tap it or slide the thumb.
class SwipeButton extends StatefulWidget {
  final String label;
  final VoidCallback onDone;
  final IconData icon;
  final Color? bg;
  final bool busy;
  const SwipeButton(
      {super.key,
      required this.label,
      required this.onDone,
      this.icon = Icons.chevron_right,
      this.bg,
      this.busy = false});
  @override
  State<SwipeButton> createState() => _SwipeButtonState();
}

class _SwipeButtonState extends State<SwipeButton> {
  double dx = 0;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      const thumbW = 104.0;
      final maxDx = c.maxWidth - thumbW - 12;
      return Container(
        height: 68,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: widget.bg ?? Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: C.line),
        ),
        child: Stack(alignment: AlignmentDirectional.centerStart, children: [
          Positioned.fill(
            child: Row(children: [
              const SizedBox(width: thumbW),
              Expanded(
                  child: Center(
                      child: Text(widget.label,
                          style: body.copyWith(fontSize: 17, fontWeight: FontWeight.w600)))),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Text(isRtl(context) ? '‹‹‹' : '›››',
                    style: const TextStyle(fontSize: 22, color: C.muted, letterSpacing: -2)),
              ),
            ]),
          ),
          PositionedDirectional(
            start: dx,
            child: GestureDetector(
              onHorizontalDragUpdate: (d) => setState(() =>
                  dx = (dx + d.delta.dx * (isRtl(context) ? -1 : 1)).clamp(0.0, maxDx)),
              onHorizontalDragEnd: (_) {
                final done = dx > maxDx * .7;
                setState(() => dx = 0);
                if (done && !widget.busy) widget.onDone();
              },
              onTap: widget.busy ? null : widget.onDone,
              child: Container(
                width: thumbW,
                height: 56,
                decoration: BoxDecoration(
                    color: C.ink, borderRadius: BorderRadius.circular(34)),
                child: widget.busy
                    ? const Center(
                        child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)))
                    : Icon(widget.icon, color: Colors.white, size: 28),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool dark;
  const PillButton(this.label, {super.key, this.onTap, this.dark = true});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(40),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          decoration: BoxDecoration(
              color: dark ? (onTap == null ? C.muted : C.ink) : C.surface,
              borderRadius: BorderRadius.circular(40)),
          child: Text(label,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: dark ? Colors.white : C.ink)),
        ),
      );
}

class Tag extends StatelessWidget {
  final String text;
  final bool active;
  final VoidCallback? onTap;
  const Tag(this.text, {super.key, this.active = false, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
              color: active ? C.ink : C.surface,
              borderRadius: BorderRadius.circular(40)),
          child: Text(text,
              style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : C.ink)),
        ),
      );
}

class RatingChip extends StatelessWidget {
  final double rating;
  const RatingChip(this.rating, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .85),
            borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.star_rounded, size: 14, color: C.ink),
          const SizedBox(width: 3),
          Text(rating.toStringAsFixed(1),
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
        ]),
      );
}

class IconCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color bg, fg;
  const IconCircle(this.icon,
      {super.key,
      this.onTap,
      this.size = 46,
      this.bg = C.ink,
      this.fg = Colors.white});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, color: fg, size: size * .46),
        ),
      );
}

/// Illustrated takeaway cup, tinted per product (replaces photos).
class CupArt extends StatelessWidget {
  final Color color;
  final double size;
  final double tilt;
  const CupArt(this.color, {super.key, this.size = 120, this.tilt = 0});
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: tilt,
        child: SizedBox(
            width: size, height: size * 1.25, child: CustomPaint(painter: _CupPainter(color))),
      );
}

class _CupPainter extends CustomPainter {
  final Color color;
  _CupPainter(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final lidH = h * .13;
    // body
    final body = Path()
      ..moveTo(w * .10, lidH)
      ..lineTo(w * .90, lidH)
      ..lineTo(w * .78, h)
      ..quadraticBezierTo(w * .76, h * 1.0, w * .72, h)
      ..lineTo(w * .28, h)
      ..quadraticBezierTo(w * .24, h * 1.0, w * .22, h)
      ..close();
    canvas.drawShadow(body, Colors.black26, 6, false);
    canvas.drawPath(body, Paint()..color = Colors.white.withValues(alpha: .92));
    // coloured sleeve
    final sy = h * .34;
    final sleeve = Path()
      ..moveTo(w * .10 + (w * .12 * (sy - lidH) / (h - lidH)), sy)
      ..lineTo(w * .90 - (w * .12 * (sy - lidH) / (h - lidH)), sy)
      ..lineTo(w * .78 - 0.0, h)
      ..lineTo(w * .22, h)
      ..close();
    canvas.drawPath(
        sleeve,
        Paint()
          ..shader = LinearGradient(
            colors: [Color.lerp(color, Colors.white, .25)!, color, Color.lerp(color, Colors.black, .18)!],
          ).createShader(Rect.fromLTWH(0, sy, w, h - sy)));
    // lid
    final lid = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .04, 0, w * .92, lidH), Radius.circular(lidH / 2.2));
    canvas.drawRRect(lid, Paint()..color = Color.lerp(color, Colors.black, .35)!);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * .04, 0, w * .92, lidH * .45),
            Radius.circular(lidH / 2.2)),
        Paint()..color = Colors.white.withValues(alpha: .18));
    // emblem
    final cx = w / 2, cy = sy + (h - sy) * .48, r = w * .17;
    canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .022);
    final leaf = Path()
      ..moveTo(cx, cy - r * .62)
      ..quadraticBezierTo(cx + r * .62, cy - r * .1, cx, cy + r * .12)
      ..quadraticBezierTo(cx - r * .62, cy - r * .1, cx, cy - r * .62);
    canvas.drawPath(leaf, Paint()..color = Colors.white);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy + r * .42), width: r * 1.05, height: r * .38),
            Radius.circular(r * .2)),
        Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _CupPainter old) => old.color != color;
}

final _logoCache = <String, Uint8List?>{};
Uint8List? cafeLogoBytes(Cafeteria c) {
  if (c.logo.isEmpty) return null;
  return _logoCache.putIfAbsent('${c.id}:${c.logo.length}', () {
    try {
      return base64Decode(c.logo.substring(c.logo.indexOf(',') + 1));
    } catch (_) {
      return null;
    }
  });
}

/// Round cafeteria logo (falls back to a storefront icon).
class CafeLogo extends StatelessWidget {
  final Cafeteria cafe;
  final double size;
  /// Plain = show the whole logo as-is, with no circle or background.
  final bool plain;
  const CafeLogo(this.cafe, {super.key, this.size = 48, this.plain = false});
  @override
  Widget build(BuildContext context) {
    final b = cafeLogoBytes(cafe);
    if (plain && b != null) {
      return SizedBox(
          width: size,
          height: size,
          child: Image.memory(b, fit: BoxFit.contain, gaplessPlayback: true));
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: C.line)),
      clipBehavior: Clip.antiAlias,
      child: b != null
          ? Image.memory(b, fit: BoxFit.cover, gaplessPlayback: true)
          : Icon(Icons.storefront_outlined, color: C.ink, size: size * .5),
    );
  }
}

final _imgCache = <String, Uint8List?>{};
Uint8List? itemImageBytes(MenuItem item) {
  if (item.image.isEmpty) return null;
  return _imgCache.putIfAbsent('${item.id}:${item.image.length}', () {
    try {
      final i = item.image.indexOf(',');
      return base64Decode(i >= 0 ? item.image.substring(i + 1) : item.image);
    } catch (_) {
      return null;
    }
  });
}

/// Product art: uploaded photo if present, else cup for drinks / emoji for food.
class ItemArt extends StatelessWidget {
  final MenuItem item;
  final double size;
  final double tilt;
  const ItemArt(this.item, {super.key, this.size = 100, this.tilt = -0.12});
  @override
  Widget build(BuildContext context) {
    final bytes = itemImageBytes(item);
    if (bytes != null) {
      return SizedBox(
        width: size * 1.05,
        height: size * 1.05,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * .22),
          child: Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
        ),
      );
    }
    return item.isDrink
        ? CupArt(item.tint, size: size, tilt: tilt)
        : SizedBox(
            width: size,
            height: size * 1.1,
            child: Center(
                child: Transform.rotate(
                    angle: tilt,
                    child: Text(item.emoji, style: TextStyle(fontSize: size * .72)))));
  }
}

Color pastel(Color c) => Color.lerp(c, Colors.white, .78)!;

/// Curved black bottom bar with a floating centre button (QR / orders).
class UniNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final int cartCount;
  const UniNavBar(
      {super.key, required this.index, required this.onTap, required this.cartCount});

  Widget _item(int i, IconData icon, String label, {int badge = 0}) {
    final on = index == i;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(i),
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              Icon(icon, color: on ? C.accent : Colors.white, size: 24),
              if (badge > 0)
                Positioned(
                  right: -8,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: C.accent, shape: BoxShape.circle),
                    child: Text('$badge',
                        style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
            ]),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontSize: 11, color: on ? C.accent : Colors.white)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: SizedBox(
          height: 96,
          child: Stack(alignment: Alignment.bottomCenter, children: [
            Container(
              height: 72,
              decoration: BoxDecoration(
                  color: C.ink, borderRadius: BorderRadius.circular(40)),
              child: Row(children: [
                const SizedBox(width: 8),
                _item(0, Icons.home_outlined, 'Home'),
                _item(1, Icons.favorite_border, 'Favorite'),
                const SizedBox(width: 84),
                _item(3, Icons.shopping_bag_outlined, 'Cart', badge: cartCount),
                _item(4, Icons.person_outline, 'Profile'),
                const SizedBox(width: 8),
              ]),
            ),
            Positioned(
              top: 0,
              child: GestureDetector(
                onTap: () => onTap(2),
                child: Container(
                  width: 74,
                  height: 74,
                  padding: const EdgeInsets.all(7),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Container(
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index == 2 ? C.accent : C.teal),
                    child: const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 30),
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

/// Egyptian pound: "60 ج.م" in Arabic, "EGP 60" in English.
String money(double v) {
  final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  return uiLang == 'ar' ? '$s ج.م' : 'EGP $s';
}

String fmtTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final sfx = uiLang == 'ar' ? (t.hour < 12 ? 'ص' : 'م') : (t.hour < 12 ? 'AM' : 'PM');
  return '$h:${t.minute.toString().padLeft(2, '0')} $sfx';
}

String fmtDay(DateTime t) {
  final n = DateTime.now();
  if (t.year == n.year && t.month == n.month && t.day == n.day) return tr('Today');
  return '${t.day}/${t.month}';
}

void toast(BuildContext c, String msg) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ));
}

double deg(double d) => d * math.pi / 180;

/// Two-option language switch (العربية / English).
class LangToggle extends StatelessWidget {
  const LangToggle({super.key});
  @override
  Widget build(BuildContext context) {
    Widget opt(String code, String label) {
      final on = uiLang == code;
      return GestureDetector(
        onTap: () => app.setLang(code),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
              color: on ? C.ink : Colors.white.withValues(alpha: .7),
              borderRadius: BorderRadius.circular(30)),
          child: m.Text(label,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: on ? Colors.white : C.ink)),
        ),
      );
    }

    return Row(mainAxisSize: MainAxisSize.min, children: [
      opt('ar', 'العربية'),
      const SizedBox(width: 6),
      opt('en', 'English'),
    ]);
  }
}

bool isRtl(BuildContext c) => Directionality.of(c) == TextDirection.rtl;

/// ---- Avatars -------------------------------------------------------------
class AvatarStyle {
  final Color bg, skin, hair, shirt;
  final int hairStyle; // 0 short, 1 long, 2 bun, 3 flat top, 4 hijab
  final bool glasses;
  const AvatarStyle(this.bg, this.skin, this.hair, this.shirt, this.hairStyle,
      {this.glasses = false});
}

const avatarStyles = <AvatarStyle>[
  AvatarStyle(Color(0xFFBFE6FF), Color(0xFFE0AC84), Color(0xFF1B1B1F), Color(0xFF0B1220), 0),
  AvatarStyle(Color(0xFFFFD6DE), Color(0xFFF6D3B8), Color(0xFF6B3E26), Color(0xFF7B4FD6), 1),
  AvatarStyle(Color(0xFFFFEBB0), Color(0xFFD59A6F), Color(0xFF1B1B1F), Color(0xFF14B8D4), 2),
  AvatarStyle(Color(0xFFD3F5DC), Color(0xFF8D5A3B), Color(0xFF14110F), Color(0xFFE0952B), 0),
  AvatarStyle(Color(0xFFDAD6FF), Color(0xFFF6D3B8), Color(0xFF14B8D4), Color(0xFFFFFFFF), 4),
  AvatarStyle(Color(0xFFFFDDBB), Color(0xFFD59A6F), Color(0xFF1B1B1F), Color(0xFFE57399), 4),
  AvatarStyle(Color(0xFFCFF5EC), Color(0xFFE0AC84), Color(0xFF4A2E1C), Color(0xFF2E86DE), 3, glasses: true),
  AvatarStyle(Color(0xFFC9DCFF), Color(0xFFF6D3B8), Color(0xFFE2B563), Color(0xFF3DA66B), 1),
];

class _AvatarPainter extends CustomPainter {
  final AvatarStyle a;
  _AvatarPainter(this.a);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width;
    Paint p(Color col) => Paint()..color = col;
    c.drawRect(Offset.zero & s, p(a.bg));
    final cx = w / 2, headY = w * .42, r = w * .22;
    // shoulders
    c.drawOval(Rect.fromCenter(center: Offset(cx, w * 1.02), width: w * .86, height: w * .62), p(a.shirt));
    // neck
    c.drawRect(Rect.fromCenter(center: Offset(cx, w * .66), width: w * .13, height: w * .14), p(a.skin));
    if (a.hairStyle == 4) {
      // hijab drape behind and around the face
      c.drawOval(Rect.fromCenter(center: Offset(cx, headY + w * .02), width: r * 2.7, height: r * 2.9), p(a.hair));
      c.drawOval(Rect.fromCenter(center: Offset(cx, w * .86), width: w * .62, height: w * .46), p(a.hair));
    } else if (a.hairStyle == 1) {
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(cx, headY + r * .55), width: r * 2.5, height: r * 3.1),
              Radius.circular(r)),
          p(a.hair));
    } else if (a.hairStyle == 2) {
      c.drawCircle(Offset(cx, headY - r * 1.05), r * .5, p(a.hair));
    }
    // face
    c.drawCircle(Offset(cx, headY), r, p(a.skin));
    // front hair
    if (a.hairStyle == 0 || a.hairStyle == 2 || a.hairStyle == 1) {
      final path = Path()
        ..moveTo(cx - r, headY - r * .05)
        ..arcToPoint(Offset(cx + r, headY - r * .05), radius: Radius.circular(r), clockwise: true)
        ..quadraticBezierTo(cx + r * .2, headY - r * .62, cx - r * .3, headY - r * .48)
        ..quadraticBezierTo(cx - r * .85, headY - r * .38, cx - r, headY - r * .05)
        ..close();
      c.drawPath(path, p(a.hair));
    } else if (a.hairStyle == 3) {
      c.drawArc(Rect.fromCircle(center: Offset(cx, headY), radius: r), 3.14159, 3.14159, true, p(a.hair));
    } else {
      // hijab opening: face oval re-drawn over the cloth, with a thin band on top
      c.drawArc(Rect.fromCircle(center: Offset(cx, headY), radius: r * 1.02), 3.3, 2.6, false,
          Paint()..color = a.hair..style = PaintingStyle.stroke..strokeWidth = r * .22);
    }
    // eyes + smile
    final eye = p(const Color(0xFF1B1B1F));
    c.drawCircle(Offset(cx - r * .38, headY + r * .08), r * .09, eye);
    c.drawCircle(Offset(cx + r * .38, headY + r * .08), r * .09, eye);
    c.drawArc(Rect.fromCenter(center: Offset(cx, headY + r * .38), width: r * .62, height: r * .42),
        .25, 2.65, false,
        Paint()..color = const Color(0xFF8A3B2E)..style = PaintingStyle.stroke..strokeWidth = r * .08..strokeCap = StrokeCap.round);
    if (a.glasses) {
      final g = Paint()..color = const Color(0xFF1B1B1F)..style = PaintingStyle.stroke..strokeWidth = r * .07;
      c.drawCircle(Offset(cx - r * .38, headY + r * .08), r * .26, g);
      c.drawCircle(Offset(cx + r * .38, headY + r * .08), r * .26, g);
      c.drawLine(Offset(cx - r * .12, headY + r * .08), Offset(cx + r * .12, headY + r * .08), g);
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter old) => old.a != a;
}

/// Round user avatar: Google photo if signed in with Google, else the chosen drawn avatar.
class UserAvatar extends StatelessWidget {
  final double size;
  final int? index;
  final String? photoUrl;
  const UserAvatar({super.key, this.size = 52, this.index, this.photoUrl});
  @override
  Widget build(BuildContext context) {
    final drawn = CustomPaint(
        size: Size.square(size),
        painter: _AvatarPainter(avatarStyles[(index ?? 0) % avatarStyles.length]));
    final url = photoUrl ?? '';
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url.isEmpty
            ? drawn
            : Image.network(url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => drawn,
                loadingBuilder: (_, child, p) => p == null ? child : drawn),
      ),
    );
  }
}
