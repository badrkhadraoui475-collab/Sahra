import 'package:flutter/material.dart';

/// Silhouette de billet : rectangle arrondi avec deux encoches
/// semi-circulaires sur les côtés, au niveau de la ligne de découpe.
///
/// Utilisée avec `Material(shape: …)`, `ShapeDecoration` ou
/// `ShapeBorderClipper`. Symétrique, elle reste correcte en RTL.
class TicketShapeBorder extends ShapeBorder {
  const TicketShapeBorder({
    this.radius = 24,
    this.notchRadius = 12,
    this.notchTop,
    this.notchFraction = 0.6,
    this.axis = Axis.vertical,
    this.side = BorderSide.none,
  });

  final double radius;
  final double notchRadius;

  /// Position de la découpe : distance depuis le haut ([Axis.vertical],
  /// encoches à gauche et à droite) ou depuis le début de la ligne
  /// ([Axis.horizontal], encoches en haut et en bas, inversée en RTL).
  final double? notchTop;

  /// Position relative si [notchTop] est absent.
  final double notchFraction;
  final Axis axis;
  final BorderSide side;

  Path _path(Rect rect, TextDirection? textDirection) {
    final card = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final notches = Path();
    if (axis == Axis.vertical) {
      final y = (rect.top + (notchTop ?? rect.height * notchFraction)).clamp(
        rect.top + radius,
        rect.bottom - radius,
      );
      notches
        ..addOval(
          Rect.fromCircle(center: Offset(rect.left, y), radius: notchRadius),
        )
        ..addOval(
          Rect.fromCircle(center: Offset(rect.right, y), radius: notchRadius),
        );
    } else {
      final offset = notchTop ?? rect.width * notchFraction;
      final x =
          (textDirection == TextDirection.rtl
                  ? rect.right - offset
                  : rect.left + offset)
              .clamp(rect.left + radius, rect.right - radius);
      notches
        ..addOval(
          Rect.fromCircle(center: Offset(x, rect.top), radius: notchRadius),
        )
        ..addOval(
          Rect.fromCircle(center: Offset(x, rect.bottom), radius: notchRadius),
        );
    }
    return Path.combine(PathOperation.difference, card, notches);
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.width), textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(_path(rect, textDirection), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => TicketShapeBorder(
    radius: radius * t,
    notchRadius: notchRadius * t,
    notchTop: notchTop == null ? null : notchTop! * t,
    notchFraction: notchFraction,
    axis: axis,
    side: side.scale(t),
  );

  @override
  bool operator ==(Object other) =>
      other is TicketShapeBorder &&
      other.radius == radius &&
      other.notchRadius == notchRadius &&
      other.notchTop == notchTop &&
      other.notchFraction == notchFraction &&
      other.axis == axis &&
      other.side == side;

  @override
  int get hashCode =>
      Object.hash(radius, notchRadius, notchTop, notchFraction, axis, side);
}

/// Pointillés de découpe entre les deux parties du billet.
class DashedDivider extends StatelessWidget {
  const DashedDivider({
    super.key,
    required this.color,
    this.dash = 6,
    this.gap = 5,
    this.thickness = 1.4,
    this.indent = 18,
    this.axis = Axis.horizontal,
  });

  final Color color;
  final double dash;
  final double gap;
  final double thickness;
  final double indent;

  /// [Axis.vertical] pour un billet horizontal (découpe verticale).
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final horizontal = axis == Axis.horizontal;
    return Padding(
      padding: horizontal
          ? EdgeInsets.symmetric(horizontal: indent)
          : EdgeInsets.symmetric(vertical: indent),
      child: CustomPaint(
        size: horizontal
            ? Size(double.infinity, thickness)
            : Size(thickness, double.infinity),
        painter: _DashPainter(color, dash, gap, thickness, axis),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(
    this.color,
    this.dash,
    this.gap,
    this.thickness,
    this.axis,
  );

  final Color color;
  final double dash;
  final double gap;
  final double thickness;
  final Axis axis;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    final horizontal = axis == Axis.horizontal;
    final length = horizontal ? size.width : size.height;
    final cross = (horizontal ? size.height : size.width) / 2;
    var position = 0.0;
    while (position < length) {
      final end = (position + dash).clamp(0.0, length);
      canvas.drawLine(
        horizontal ? Offset(position, cross) : Offset(cross, position),
        horizontal ? Offset(end, cross) : Offset(cross, end),
        paint,
      );
      position += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) =>
      old.color != color ||
      old.dash != dash ||
      old.gap != gap ||
      old.axis != axis;
}
