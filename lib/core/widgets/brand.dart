import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Marque Sahra : une porte en arc de Sidi Bou Saïd, avec le heurtoir en
/// laiton, suivie du nom de l'application.
class SahraLogo extends StatelessWidget {
  const SahraLogo({super.key, this.size = 40, this.showWordmark = true});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox(
      width: size * 0.78,
      height: size,
      child: CustomPaint(
        painter: _ArchDoorPainter(
          door: context.colors.primary,
          frame: context.colors.onPrimary,
          knocker: context.sahra.brass,
        ),
      ),
    );
    if (!showWordmark) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.28),
        Text(
          AppLocalizations.of(context).appName,
          style: context.text.headlineMedium?.copyWith(
            fontSize: size * 0.72,
            height: 1,
            color: context.colors.onSurface,
          ),
        ),
      ],
    );
  }
}

class _ArchDoorPainter extends CustomPainter {
  const _ArchDoorPainter({
    required this.door,
    required this.frame,
    required this.knocker,
  });

  final Color door;
  final Color frame;
  final Color knocker;

  Path _arch(Rect rect) {
    final radius = rect.width / 2;
    return Path()
      ..moveTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top + radius)
      ..arcTo(
        Rect.fromCircle(
          center: Offset(rect.center.dx, rect.top + radius),
          radius: radius,
        ),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(rect.right, rect.bottom)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Offset.zero & size;
    canvas.drawPath(_arch(outer), Paint()..color = door);

    final inset = size.width * 0.17;
    final inner = Rect.fromLTRB(
      inset,
      inset,
      size.width - inset,
      size.height - inset * 0.2,
    );
    canvas.drawPath(
      _arch(inner),
      Paint()
        ..color = frame.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.07,
    );
    canvas.drawCircle(
      Offset(size.width * 0.66, size.height * 0.62),
      size.width * 0.085,
      Paint()..color = knocker,
    );
  }

  @override
  bool shouldRepaint(_ArchDoorPainter old) =>
      old.door != door || old.frame != frame || old.knocker != knocker;
}

/// Logo « G » de Google pour le bouton de connexion.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _GooglePainter());
}

class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  static const _blue = Color(0xFF4285F4);
  static const _red = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    double rad(double degrees) => degrees * math.pi / 180;

    canvas.drawArc(rect, rad(-150), rad(105), false, arc(_red));
    canvas.drawArc(rect, rad(150), rad(60), false, arc(_yellow));
    canvas.drawArc(rect, rad(45), rad(105), false, arc(_green));
    canvas.drawArc(rect, rad(0), rad(45), false, arc(_blue));
    canvas.drawRect(
      Rect.fromLTWH(
        size.width / 2,
        size.height / 2 - stroke / 2,
        size.width / 2,
        stroke,
      ),
      Paint()..color = _blue,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
