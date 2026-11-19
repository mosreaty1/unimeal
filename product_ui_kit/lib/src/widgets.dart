import 'material.dart';
import 'models.dart';
import 'tokens.dart';

bool isRtl(BuildContext c) => Directionality.of(c) == TextDirection.rtl;

class RoundBack extends StatelessWidget {
  final VoidCallback? onTap;
  const RoundBack({super.key, this.onTap});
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
              border: Border.all(color: ProductUiTokens.line)),
          child: Icon(isRtl(context) ? Icons.arrow_forward : Icons.arrow_back,
              color: ProductUiTokens.ink, size: 22),
        ),
      );
}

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
          Expanded(
              child: Center(
                  child: Text(title, style: ProductUiTokens.h2.copyWith(fontSize: 22)))),
          SizedBox(width: 52, child: trailing),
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
      this.bg = ProductUiTokens.ink,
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

class CategoryChip extends StatelessWidget {
  final String text;
  final bool active;
  final VoidCallback? onTap;
  const CategoryChip(this.text, {super.key, this.active = false, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
              color: active ? ProductUiTokens.ink : ProductUiTokens.surface,
              borderRadius: BorderRadius.circular(40)),
          child: Text(text,
              style: TextStyle(
                  fontFamily: ProductUiTokens.fontFamily,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : ProductUiTokens.ink)),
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
            color: Colors.white.withValues(alpha: .85), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.star_rounded, size: 14, color: ProductUiTokens.ink),
          const SizedBox(width: 3),
          Text(rating.toStringAsFixed(1),
              style: TextStyle(
                  fontFamily: ProductUiTokens.fontFamily,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600)),
        ]),
      );
}

/// Dark pill with an arrow thumb: tap it or slide the thumb. RTL-aware.
class SwipeButton extends StatefulWidget {
  final String label;
  final VoidCallback onDone;
  final IconData icon;
  final Color? bg;
  const SwipeButton(
      {super.key,
      required this.label,
      required this.onDone,
      this.icon = Icons.chevron_right,
      this.bg});
  @override
  State<SwipeButton> createState() => _SwipeButtonState();
}

class _SwipeButtonState extends State<SwipeButton> {
  double dx = 0;
  @override
  Widget build(BuildContext context) {
    final rtl = isRtl(context);
    return LayoutBuilder(builder: (context, c) {
      const thumbW = 104.0;
      final maxDx = c.maxWidth - thumbW - 12;
      return Container(
        height: 68,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: widget.bg ?? Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: ProductUiTokens.line),
        ),
        child: Stack(alignment: AlignmentDirectional.centerStart, children: [
          Positioned.fill(
            child: Row(children: [
              const SizedBox(width: thumbW),
              Expanded(
                  child: Center(
                      child: Text(widget.label,
                          style: ProductUiTokens.body
                              .copyWith(fontSize: 17, fontWeight: FontWeight.w600)))),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Text(rtl ? '‹‹‹' : '›››',
                    style: const TextStyle(
                        fontSize: 22, color: ProductUiTokens.muted, letterSpacing: -2)),
              ),
            ]),
          ),
          PositionedDirectional(
            start: dx,
            child: GestureDetector(
              onHorizontalDragUpdate: (d) => setState(() =>
                  dx = (dx + d.delta.dx * (rtl ? -1 : 1)).clamp(0.0, maxDx)),
              onHorizontalDragEnd: (_) {
                final done = dx > maxDx * .7;
                setState(() => dx = 0);
                if (done) widget.onDone();
              },
              onTap: widget.onDone,
              child: Container(
                width: thumbW,
                height: 56,
                decoration: BoxDecoration(
                    color: ProductUiTokens.ink, borderRadius: BorderRadius.circular(34)),
                child: Icon(widget.icon, color: Colors.white, size: 28),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

/// Reusable round "size" button (S / M / L / XL).
class SizeDot extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const SizeDot(this.label, {super.key, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.symmetric(vertical: 9),
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? ProductUiTokens.ink : ProductUiTokens.surface),
          child: Text(label,
              style: TextStyle(
                  fontFamily: ProductUiTokens.fontFamily,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : ProductUiTokens.ink)),
        ),
      );
}

double unitPriceFor(Product p, String size) =>
    p.isDrink ? p.price * (productSizeMultiplier[size] ?? 1) : p.price;
