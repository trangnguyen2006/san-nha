import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../mock/mock_data.dart';

/// BẢN ĐỒ GIẢ vẽ bằng code (khung 390 x 700). Khi nhóm thêm google_maps_flutter
/// hoặc flutter_map thì Công thay widget này bằng bản đồ thật, dùng lat/lng
/// của sân từ VenueService.
class FakeMap extends StatelessWidget {
  const FakeMap({super.key, required this.venues, this.selectedId, this.onPinTap});

  final List<MockVenue> venues;
  final String? selectedId;
  final ValueChanged<MockVenue>? onPinTap;

  static const double mapWidth = 390;
  static const double mapHeight = 700;

  @override
  Widget build(BuildContext context) {
    final normal = venues.where((v) => v.id != selectedId).toList();
    final selected = venues.where((v) => v.id == selectedId).toList();
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: mapWidth,
          height: mapHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: _MapBasePainter())),
              for (final v in normal) _pin(v, false),
              for (final v in selected) _pin(v, true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pin(MockVenue v, bool sel) {
    final size = sel ? 40.0 : 30.0;
    return Positioned(
      left: v.mapX - 70,
      top: v.mapY - size,
      width: 140,
      child: GestureDetector(
        onTap: onPinTap == null ? null : () => onPinTap!(v),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on, size: size, color: v.sport.color, shadows: const [Shadow(color: Colors.white, blurRadius: 3)]),
            if (sel)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                child: Text(
                  v.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.text),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapBasePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.map);

    final river = Path()
      ..moveTo(330, -100)
      ..cubicTo(300, 120, 360, 190, 320, 280)
      ..cubicTo(280, 370, 270, 400, 340, 490)
      ..cubicTo(400, 580, 300, 640, 360, 800);
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFB5D5E6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 30,
    );

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 7;
    for (final r in const [
      [-100.0, 300.0, 490.0, 280.0],
      [-100.0, 500.0, 490.0, 545.0],
      [118.0, -100.0, 152.0, 800.0],
      [236.0, -100.0, 214.0, 800.0],
      [-100.0, 165.0, 320.0, 212.0],
    ]) {
      canvas.drawLine(Offset(r[0], r[1]), Offset(r[2], r[3]), road);
    }
    final main = Paint()
      ..color = const Color(0xFFF1DFA8)
      ..strokeWidth = 5;
    canvas.drawLine(const Offset(36, -100), const Offset(84, 800), main);
    canvas.drawLine(const Offset(-100, 410), const Offset(490, 422), main);

    final park = Paint()..color = const Color(0xFFCFE5C3);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(18, 590, 80, 56), const Radius.circular(10)), park);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(262, 140, 44, 64), const Radius.circular(10)), park);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(180, 610, 60, 44), const Radius.circular(10)), park);

    const labels = [
      ['P. Tây Thạnh', 62.0, 236.0],
      ['P. Đông Hưng Thuận', 196.0, 92.0],
      ['P. Tân Sơn Nhì', 128.0, 150.0],
      ['P. Tân Sơn Hòa', 236.0, 458.0],
      ['P. Phú Thạnh', 20.0, 378.0],
      ['P. Bình Hưng Hòa', 14.0, 496.0],
      ['P. Tân Phú', 120.0, 500.0],
      ['P. Bình Trị Đông', 262.0, 600.0],
      ['P. Phú Thọ Hòa', 158.0, 590.0],
    ];
    for (final l in labels) {
      final tp = TextPainter(
        text: TextSpan(
          text: l[0] as String,
          style: AppText.body(size: 9.5, color: AppColors.muted).copyWith(fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(l[1] as double, (l[2] as double) - 10));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}