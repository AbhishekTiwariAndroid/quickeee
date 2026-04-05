import 'dart:math';
import 'package:flutter/material.dart';
import '../../domain/models/bid_point.dart';

class PriceChart extends StatelessWidget {
  final List<BidPoint> points;

  const PriceChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFC9A84C),
            strokeWidth: 1.5,
          ),
        ),
      );
    }
    return RepaintBoundary(
      child: CustomPaint(
        size: const Size(double.infinity, 200),
        painter: _ChartPainter(points: points),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<BidPoint> points;

  _ChartPainter({required this.points});

  static const _gold = Color(0xFFC9A84C);
  static const _pad = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final prices = points.map((p) => p.price).toList();
    final minP = prices.reduce(min);
    final maxP = prices.reduce(max);
    final range = maxP - minP;
    if (range == 0) return;

    final n = prices.length;

    double px(int i) => i / (n - 1) * size.width;
    double py(double p) =>
        size.height - _pad - ((p - minP) / range) * (size.height - _pad * 2);

    final path = Path()..moveTo(px(0), py(prices[0]));
    for (var i = 1; i < n; i++) {
      path.lineTo(px(i), py(prices[i]));
    }

    // Gradient fill under line
    final fill = Path.from(path)
      ..lineTo(px(n - 1), size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x40C9A84C), Color(0x00C9A84C)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Soft glow
    canvas.drawPath(
      path,
      Paint()
        ..color = _gold.withValues(alpha: 0.2)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Main line
    canvas.drawPath(
      path,
      Paint()
        ..color = _gold
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Live dot at last point
    final lx = px(n - 1);
    final ly = py(prices.last);
    canvas.drawCircle(
      Offset(lx, ly),
      9,
      Paint()..color = _gold.withValues(alpha: 0.25),
    );
    canvas.drawCircle(Offset(lx, ly), 4, Paint()..color = _gold);

    // Price labels (right side)
    _drawLabel(canvas, size, '\$${prices.last.toStringAsFixed(0)}', ly, true);
    _drawLabel(canvas, size, '\$${maxP.toStringAsFixed(0)}', py(maxP), false);
    _drawLabel(canvas, size, '\$${minP.toStringAsFixed(0)}', py(minP), false);
  }

  void _drawLabel(Canvas canvas, Size size, String text, double y, bool highlight) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: highlight ? _gold : Colors.white.withValues(alpha: 0.3),
          fontSize: 10,
          fontWeight: highlight ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(size.width - tp.width - 4, y - tp.height / 2));
  }

  @override
  bool shouldRepaint(_ChartPainter old) {
    if (old.points.length != points.length) return true;
    if (points.isEmpty) return false;
    return old.points.last.price != points.last.price;
  }
}
