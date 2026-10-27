import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';

/// Ô nhập có nhãn phía trên
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.prefixIcon,
    this.prefix,
    this.helper,
    this.errorText,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final Widget? prefix;
  final String? helper;
  final String? errorText;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  OutlineInputBorder _b(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c, width: w));

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          obscureText: obscure,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 14, color: AppColors.text),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.disabledText),
            prefixIcon: prefix ?? (prefixIcon == null ? null : Icon(prefixIcon, size: 18, color: AppColors.darkGreen)),
            isDense: true,
            filled: true,
            fillColor: readOnly ? AppColors.lightGreen : Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: _b(AppColors.border),
            enabledBorder: _b(AppColors.border),
            focusedBorder: _b(AppColors.primary, 1.5),
            errorBorder: _b(AppColors.red),
            focusedErrorBorder: _b(AppColors.red, 1.5),
            errorText: errorText,
            helperText: errorText == null ? helper : null,
            helperMaxLines: 2,
            helperStyle: const TextStyle(fontSize: 11.5, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

/// Ô tìm kiếm bo góc có kính lúp
class AppSearchField extends StatelessWidget {
  const AppSearchField({super.key, required this.hint, this.controller, this.onChanged, this.onSubmitted, this.focusNode, this.leading, this.trailing});

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          leading ?? const Icon(Icons.search, size: 18, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Nút xanh nhỏ ("Xem chi tiết")
class SmallButton extends StatelessWidget {
  const SmallButton({super.key, required this.label, required this.onPressed, this.outlined = false, this.danger = false});

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    const size = Size(0, 38);
    const pad = EdgeInsets.symmetric(horizontal: 14);
    final ts = AppText.button(size: 12);
    if (outlined || danger) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          padding: pad,
          textStyle: ts,
          foregroundColor: danger ? AppColors.red : AppColors.text,
          side: BorderSide(color: danger ? AppColors.redBorder : AppColors.border),
        ),
        child: Text(label),
      );
    }
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(minimumSize: size, padding: pad, textStyle: ts),
      child: Text(label),
    );
  }
}

/// Nút đỏ nền đặc (Xóa, Từ chối trong hộp thoại)
ButtonStyle dangerFilledStyle() => ElevatedButton.styleFrom(backgroundColor: AppColors.red, foregroundColor: Colors.white);

/// Nút viền đỏ (Từ chối, Hủy đơn)
ButtonStyle dangerOutlinedStyle() =>
    OutlinedButton.styleFrom(foregroundColor: AppColors.red, side: const BorderSide(color: AppColors.redBorder));

/// Thanh dưới cùng màn hình (chứa nút chính)
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
      child: child,
    );
  }
}

/// Thanh dưới: "Giá từ / 80.000đ/giờ   [Đặt lịch]"
class PriceFooter extends StatelessWidget {
  const PriceFooter({super.key, required this.label, required this.amount, required this.buttonText, required this.onPressed, this.suffix = ''});

  final String label;
  final int amount;
  final String suffix;
  final String buttonText;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return BottomBar(
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppStyles.muted),
                Text('${formatMoney(amount)}$suffix', style: AppStyles.price.copyWith(fontSize: 16)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }
}

/// 2 tab gạch chân: "Thông tin | Bảng giá"
class TwoTabs extends StatelessWidget {
  const TwoTabs({super.key, required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                child: Container(
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: i == index ? AppColors.darkGreen : Colors.transparent, width: 2)),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      color: i == index ? AppColors.darkGreen : AppColors.muted,
                      fontWeight: i == index ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tab dạng khối nền xanh nhạt: "Sân (8) | Giải đấu (3)"
class SegmentTabs extends StatelessWidget {
  const SegmentTabs({super.key, required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? AppColors.darkGreen : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      color: i == index ? Colors.white : AppColors.text,
                      fontWeight: i == index ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tiêu đề nhỏ của một nhóm ("Chọn sân", "Khung giờ")
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(top: 4, bottom: 8), child: Text(text, style: AppStyles.section));
}