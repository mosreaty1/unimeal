import 'material.dart';
import 'models.dart';

/// Illustrated takeaway cup, tinted per product (use when you have no photo).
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
    final body = Path()
      ..moveTo(w * .10, lidH)
      ..lineTo(w * .90, lidH)
      ..lineTo(w * .78, h)
      ..lineTo(w * .22, h)
      ..close();
    canvas.drawShadow(body, Colors.black26, 6, false);
    canvas.drawPath(body, Paint()..color = Colors.white.withValues(alpha: .92));
    final sy = h * .34;
    final inset = w * .12 * (sy - lidH) / (h - lidH);
    final sleeve = Path()
      ..moveTo(w * .10 + inset, sy)
      ..lineTo(w * .90 - inset, sy)
      ..lineTo(w * .78, h)
      ..lineTo(w * .22, h)
      ..close();
    canvas.drawPath(
        sleeve,
        Paint()
          ..shader = LinearGradient(colors: [
            Color.lerp(color, Colors.white, .25)!,
            color,
            Color.lerp(color, Colors.black, .18)!
          ]).createShader(Rect.fromLTWH(0, sy, w, h - sy)));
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
  }

  @override
  bool shouldRepaint(covariant _CupPainter old) => old.color != color;
}

/// Photo if the product has one, else cup (drinks) or emoji (food).
class ProductArt extends StatelessWidget {
  final Product product;
  final double size;
  final double tilt;
  const ProductArt(this.product, {super.key, this.size = 100, this.tilt = -0.12});
  @override
  Widget build(BuildContext context) {
    final img = product.image;
    if (img != null) {
      return SizedBox(
        width: size * 1.05,
        height: size * 1.05,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * .22),
          child: Image(image: img, fit: BoxFit.cover, gaplessPlayback: true),
        ),
      );
    }
    return product.isDrink
        ? CupArt(product.color, size: size, tilt: tilt)
        : SizedBox(
            width: size,
            height: size * 1.1,
            child: Center(
                child: Transform.rotate(
                    angle: tilt,
                    child: Text(product.emoji, style: TextStyle(fontSize: size * .72)))));
  }
}
