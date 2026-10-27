import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Mã QR GIẢ để làm giao diện. Khi có PaymentService thì thay bằng
/// ảnh QR thật (VietQR) do backend trả về.
class FakeQr extends StatelessWidget {
  const FakeQr({super.key, required this.seed, this.size = 210});

  final String seed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: CustomPaint(painter: _QrPainter(seed.hashCode)));
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.seed);
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final cell = size.width / n;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final dark = Paint()..color = AppColors.text;
    int s = seed.abs() % 2147483647 + 1;
    double rnd() {
      s = (s * 1103515245 + 12345) % 2147483648;
      return s / 2147483648;
    }

    bool? finder(int r, int c, int r0, int c0) {
      final y = r - r0, x = c - c0;
      if (y < 0 || x < 0 || y > 6 || x > 6) return null;
      return y == 0 || y == 6 || x == 0 || x == 6 || (y >= 2 && y <= 4 && x >= 2 && x <= 4);
    }

    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        final f = finder(r, c, 0, 0) ?? finder(r, c, 0, 18) ?? finder(r, c, 18, 0);
        bool on;
        if (f != null) {
          on = f;
        } else if ((r == 7 && (c < 8 || c >= 17)) || (c == 7 && (r < 8 || r >= 17)) || (c == 17 && r < 8) || (r == 17 && c < 8)) {
          on = false;
        } else {
          on = rnd() > 0.5;
        }
        if (on) canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell + 0.5, cell + 0.5), dark);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.seed != seed;
}