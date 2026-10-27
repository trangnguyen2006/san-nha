import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../mock/mock_data.dart';

/// Ảnh minh hoạ sân (vẽ bằng code), dùng khi sân chưa có ảnh thật.
/// variant 0..3 cho ra 4 kiểu ảnh khác nhau (ảnh trượt ở chi tiết sân).
class CourtImage extends StatelessWidget {
  const CourtImage({super.key, required this.sport, this.variant = 0, this.height});

  final Sport sport;
  final int variant;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ClipRect(child: CustomPaint(painter: _CourtPainter(sport, variant % 4))),
    );
  }
}

class _CourtPainter extends CustomPainter {
  _CourtPainter(this.sport, this.variant);

  final Sport sport;
  final int variant;

  static const Map<Sport, List<Color>> _colors = {
    Sport.badminton: [Color(0xFF2A6E4E), Color(0xFF3C9369)],
    Sport.pickleball: [Color(0xFF3F8C5C), Color(0xFF2E6FA8)],
    Sport.football: [Color(0xFF2F7A33), Color(0xFF46A046)],
    Sport.tennis: [Color(0xFF4F9465), Color(0xFF2F6A96)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final c = _colors[sport]!;
    canvas.drawRect(Offset.zero & size, Paint()..color = c[0]);

    final scale = math.max(size.width / 400, size.height / 240) * (variant == 2 ? 1.4 : 1.0);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    if (variant == 1) canvas.rotate(-0.12);
    if (variant == 3) canvas.rotate(math.pi / 2);
    canvas.translate(-200, -120);

    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    void l(double x1, double y1, double x2, double y2) => canvas.drawLine(Offset(x1, y1), Offset(x2, y2), line);

    if (sport == Sport.football) {
      for (int i = 0; i < 8; i++) {
        canvas.drawRect(
          Rect.fromLTWH(40.0 + i * 40, 30, 40, 180),
          Paint()..color = i.isOdd ? const Color(0xFF3F963F) : const Color(0xFF4BA34B),
        );
      }
      canvas.drawRect(const Rect.fromLTWH(40, 30, 320, 180), line);
      l(200, 30, 200, 210);
      canvas.drawCircle(const Offset(200, 120), 30, line);
      canvas.drawRect(const Rect.fromLTWH(40, 78, 52, 84), line);
      canvas.drawRect(const Rect.fromLTWH(308, 78, 52, 84), line);
      canvas.drawRect(const Rect.fromLTWH(40, 102, 18, 36), line);
      canvas.drawRect(const Rect.fromLTWH(342, 102, 18, 36), line);
    } else {
      const court = Rect.fromLTWH(70, 45, 260, 150);
      canvas.drawRect(court, Paint()..color = c[1]);
      canvas.drawRect(court, line);
      if (sport == Sport.badminton) {
        l(70, 57, 330, 57);
        l(70, 183, 330, 183);
        l(150, 45, 150, 195);
        l(250, 45, 250, 195);
        l(86, 45, 86, 195);
        l(314, 45, 314, 195);
        l(70, 120, 150, 120);
        l(250, 120, 330, 120);
      } else if (sport == Sport.pickleball) {
        l(155, 45, 155, 195);
        l(245, 45, 245, 195);
        l(70, 120, 155, 120);
        l(245, 120, 330, 120);
      } else {
        l(70, 63, 330, 63);
        l(70, 177, 330, 177);
        l(125, 63, 125, 177);
        l(275, 63, 275, 177);
        l(125, 120, 275, 120);
      }
      final net = Paint()
        ..color = const Color(0xFFF4F7F2)
        ..strokeWidth = 5;
      canvas.drawLine(const Offset(200, 35), const Offset(200, 205), net);
      final post = Paint()..color = const Color(0xFFE5EAE3);
      canvas.drawCircle(const Offset(200, 35), 5, post);
      canvas.drawCircle(const Offset(200, 205), 5, post);
    }
    canvas.restore();

    if (variant == 3) {
      canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0x4D0E2418));
    }
    if (variant == 1 || variant == 3) {
      for (final x in [0.18, 0.5, 0.82]) {
        final center = Offset(size.width * x, 0);
        final r = size.height * 0.32;
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..shader = const RadialGradient(colors: [Color(0xF2FFF6D1), Color(0x00FFF6D1)])
                .createShader(Rect.fromCircle(center: center, radius: r)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CourtPainter old) => old.sport != sport || old.variant != variant;
}