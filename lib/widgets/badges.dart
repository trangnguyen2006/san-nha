import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../mock/mock_data.dart';

enum BadgeKind { ok, wait, no, muted }

Color badgeBg(BadgeKind k) {
  switch (k) {
    case BadgeKind.ok:
      return AppColors.okBg;
    case BadgeKind.wait:
      return AppColors.amberBg;
    case BadgeKind.no:
      return AppColors.redBg;
    case BadgeKind.muted:
      return AppColors.grayBg;
  }
}

Color badgeFg(BadgeKind k) {
  switch (k) {
    case BadgeKind.ok:
      return AppColors.darkGreen;
    case BadgeKind.wait:
      return AppColors.amber;
    case BadgeKind.no:
      return AppColors.red;
    case BadgeKind.muted:
      return AppColors.muted;
  }
}

BadgeKind kindOfStatus(OrderStatus s) {
  switch (s) {
    case OrderStatus.pending:
      return BadgeKind.wait;
    case OrderStatus.approved:
      return BadgeKind.ok;
    case OrderStatus.cancelled:
      return BadgeKind.no;
  }
}

/// Nhãn nhỏ: "Chờ duyệt", "Đã duyệt", "Hết suất"...
class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.text, this.kind = BadgeKind.muted});

  final String text;
  final BadgeKind kind;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: badgeBg(kind), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: badgeFg(kind))),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) => AppBadge(text: status.label, kind: kindOfStatus(status));
}

class TourStateBadge extends StatelessWidget {
  const TourStateBadge({super.key, required this.state});
  final TourState state;

  @override
  Widget build(BuildContext context) =>
      AppBadge(text: state.label, kind: state == TourState.open ? BadgeKind.ok : BadgeKind.muted);
}

/// Nhãn môn có màu: "Cầu lông" (to) hoặc "CL" (nhỏ)
class SportTag extends StatelessWidget {
  const SportTag({super.key, required this.sport, this.short = false, this.large = false});

  final Sport sport;
  final bool short;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: large ? 9 : 6, vertical: large ? 4 : 2),
      decoration: BoxDecoration(color: sport.color, borderRadius: BorderRadius.circular(large ? 7 : 5)),
      child: Text(
        short ? sport.tag : sport.label,
        style: TextStyle(fontSize: large ? 11 : 10, fontWeight: FontWeight.w700, color: Colors.white),
      ),
    );
  }
}

/// Chấm tròn màu môn (dùng trong chip lọc)
class SportDot extends StatelessWidget {
  const SportDot({super.key, required this.color, this.size = 10});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// Vòng tròn trạng thái to (màn thành công, biên lai, chi tiết đơn)
class StatusCircle extends StatelessWidget {
  const StatusCircle({super.key, required this.kind, required this.icon, this.size = 64});

  final BadgeKind kind;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bg = kind == BadgeKind.ok ? AppColors.lightGreen : badgeBg(kind);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, color: badgeFg(kind), size: size * 0.52),
    );
  }
}

IconData iconOfStatus(OrderStatus s) {
  switch (s) {
    case OrderStatus.pending:
      return Icons.schedule;
    case OrderStatus.approved:
      return Icons.check_circle_outline;
    case OrderStatus.cancelled:
      return Icons.block;
  }
}