import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../mock/mock_data.dart';
import 'badges.dart';

/// Chip bo tròn, chọn thì nền xanh
class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, required this.selected, required this.onTap, this.dotColor, this.dimmed = false});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Material(
        color: selected ? AppColors.darkGreen : Colors.white,
        shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.darkGreen : AppColors.border)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (dotColor != null) ...[SportDot(color: dotColor!), const SizedBox(width: 6)],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.white : AppColors.text,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hàng chip lọc môn: Tất cả | Cầu lông | Pickleball | Bóng đá | Tennis
/// selected = null nghĩa là "Tất cả". counts (tuỳ chọn) để hiện số lượng.
class SportFilterChips extends StatelessWidget {
  const SportFilterChips({super.key, required this.selected, required this.onChanged, this.counts, this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 4)});

  final Sport? selected;
  final ValueChanged<Sport?> onChanged;
  final int Function(Sport? sport)? counts;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    String withCount(String s, Sport? sp) => counts == null ? s : '$s (${counts!(sp)})';
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          AppChip(label: withCount('Tất cả', null), selected: selected == null, onTap: () => onChanged(null)),
          for (final sp in Sport.values) ...[
            const SizedBox(width: 8),
            AppChip(label: withCount(sp.label, sp), selected: selected == sp, dotColor: sp.color, onTap: () => onChanged(sp)),
          ],
        ],
      ),
    );
  }
}

/// Hàng chip tuỳ ý (lọc trạng thái đơn...)
class ChipRow extends StatelessWidget {
  const ChipRow({super.key, required this.labels, required this.index, required this.onChanged, this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 4)});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            AppChip(label: labels[i], selected: i == index, onTap: () => onChanged(i)),
          ],
        ],
      ),
    );
  }
}