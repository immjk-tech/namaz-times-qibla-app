import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A compass face that turns with the phone, with an arrow to the Kaaba.
class CompassDial extends StatelessWidget {
  const CompassDial({
    super.key,
    required this.heading,
    required this.qibla,
    required this.aligned,
  });

  final double heading;
  final double qibla;
  final bool aligned;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DialPainter(
        heading: heading,
        qibla: qibla,
        aligned: aligned,
        colors: Theme.of(context).colorScheme,
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.heading,
    required this.qibla,
    required this.aligned,
    required this.colors,
  });

  final double heading;
  final double qibla;
  final bool aligned;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2 - 4;
    final Color accent = aligned ? Colors.green : colors.primary;

    canvas.drawCircle(
      center,
      radius,
      Paint()..color = colors.surfaceContainerHighest,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = aligned ? 8 : 3,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-heading * math.pi / 180);

    final Paint tick = Paint()
      ..color = colors.onSurfaceVariant
      ..strokeWidth = 2;
    for (int degrees = 0; degrees < 360; degrees += 15) {
      canvas.save();
      canvas.rotate(degrees * math.pi / 180);
      final double length = degrees % 90 == 0 ? 16 : 8;
      canvas.drawLine(
        Offset(0, -radius + 6),
        Offset(0, -radius + 6 + length),
        tick,
      );
      canvas.restore();
    }

    const List<String> letters = <String>['N', 'E', 'S', 'W'];
    for (int i = 0; i < letters.length; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 2);
      _text(
        canvas,
        letters[i],
        Offset(0, -radius + 36),
        i == 0 ? colors.error : colors.onSurface,
      );
      canvas.restore();
    }

    // Qibla arrow with a small Kaaba at its tip.
    canvas.rotate(qibla * math.pi / 180);
    final Path arrow = Path()
      ..moveTo(0, -radius * 0.58)
      ..lineTo(radius * 0.11, -radius * 0.36)
      ..lineTo(radius * 0.035, -radius * 0.36)
      ..lineTo(radius * 0.035, 0)
      ..lineTo(-radius * 0.035, 0)
      ..lineTo(-radius * 0.035, -radius * 0.36)
      ..lineTo(-radius * 0.11, -radius * 0.36)
      ..close();
    canvas.drawPath(arrow, Paint()..color = accent);

    final Rect kaaba = Rect.fromCenter(
      center: Offset(0, -radius * 0.67),
      width: radius * 0.16,
      height: radius * 0.16,
    );
    canvas.drawRect(kaaba, Paint()..color = Colors.black);
    canvas.drawRect(
      Rect.fromLTWH(
        kaaba.left,
        kaaba.top + kaaba.height * 0.25,
        kaaba.width,
        kaaba.height * 0.15,
      ),
      Paint()..color = const Color(0xFFD4AF37),
    );
    canvas.restore();

    canvas.drawCircle(center, 8, Paint()..color = accent);

    // Fixed marker showing where the top of the phone points.
    final Path marker = Path()
      ..moveTo(center.dx, center.dy - radius + 14)
      ..lineTo(center.dx - 10, center.dy - radius - 4)
      ..lineTo(center.dx + 10, center.dy - radius - 4)
      ..close();
    canvas.drawPath(marker, Paint()..color = colors.onSurface);
  }

  void _text(Canvas canvas, String value, Offset at, Color color) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
    painter.dispose();
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.heading != heading ||
      old.qibla != qibla ||
      old.aligned != aligned ||
      old.colors != colors;
}
