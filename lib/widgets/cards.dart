import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../mock/mock_data.dart';
import 'badges.dart';
import 'court_image.dart';
import 'form_widgets.dart';

/// Khung viền bo góc (biên lai, thông tin đơn...)
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.onTap, this.radius = 12});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(radius), child: box),
    );
  }
}

/// Dòng "Nhãn ........ Giá trị"
class KeyValueRow extends StatelessWidget {
  const KeyValueRow({super.key, required this.label, required this.value, this.valueStyle});

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: valueStyle ?? const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dòng có icon xanh + chữ, có đường kẻ dưới (thông tin sân, giải)
class IconInfoRow extends StatelessWidget {
  const IconInfoRow({super.key, required this.icon, required this.text, this.subtitle, this.onTap});

  final IconData icon;
  final String text;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.darkGreen),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: const TextStyle(fontSize: 13, color: AppColors.text)),
                  if (subtitle != null)
                    Text(subtitle!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.darkGreen)),
                ],
              ),
            ),
            if (onTap != null) const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

/// Dòng bảng giá: "Ngày thường / T2 – T6 ........ 80.000đ/giờ"
class PriceRow extends StatelessWidget {
  const PriceRow({super.key, required this.title, required this.subtitle, required this.price});

  final String title;
  final String subtitle;
  final int price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
              ],
            ),
          ),
          Text('${formatMoney(price)}/giờ', style: AppStyles.price.copyWith(fontSize: 13)),
        ],
      ),
    );
  }
}

/// Danh sách 4 dòng bảng giá của 1 sân
List<Widget> priceRowsOf(MockVenue v) => [
      PriceRow(title: 'Ngày thường', subtitle: 'T2 – T6', price: v.priceWeekday),
      PriceRow(title: 'Cuối tuần', subtitle: 'T7, CN', price: v.priceWeekend),
      PriceRow(title: 'Ngày lễ', subtitle: '1/1, 30/4, 1/5, 2/9', price: v.priceHoliday),
      PriceRow(title: 'Đặt cố định', subtitle: 'Gói 12 buổi/tháng', price: v.priceFixed),
    ];

enum NoteKind { info, warn, bad }

/// Ô ghi chú nền màu
class NoteBox extends StatelessWidget {
  const NoteBox({super.key, required this.text, this.kind = NoteKind.info});

  final String text;
  final NoteKind kind;

  @override
  Widget build(BuildContext context) {
    final bg = kind == NoteKind.warn ? AppColors.amberBg : kind == NoteKind.bad ? AppColors.redBg : AppColors.lightGreen;
    final fg = kind == NoteKind.warn ? AppColors.amber : kind == NoteKind.bad ? AppColors.red : AppColors.muted;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: TextStyle(fontSize: 12, color: fg, height: 1.45)),
    );
  }
}

/// Dòng nhỏ có icon xám (địa chỉ, giờ mở cửa trong thẻ sân)
class MetaLine extends StatelessWidget {
  const MetaLine({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, size: 14, color: AppColors.muted)),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.muted))),
        ],
      ),
    );
  }
}

/// Thẻ sân (Trang chủ, Bản đồ, Admin – Quản lý sân)
class VenueCard extends StatelessWidget {
  const VenueCard({
    super.key,
    required this.venue,
    required this.onTap,
    this.imageHeight = 150,
    this.statusBadge,
    this.hoursText,
    this.footer,
    this.onClose,
  });

  final MockVenue venue;
  final VoidCallback onTap;
  final double imageHeight;
  final Widget? statusBadge; // null = tự hiện "Tạm ngưng nhận khách" nếu sân tạm ngưng
  final String? hoursText;
  final Widget? footer; // null = "Từ 80.000đ/giờ  [Xem chi tiết]"
  final VoidCallback? onClose; // có = hiện nút X (popup trên bản đồ)

  @override
  Widget build(BuildContext context) {
    final badge = statusBadge ?? (venue.accepting ? null : const AppBadge(text: 'Tạm ngưng nhận khách'));
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Stack(
              children: [
                CourtImage(sport: venue.sport, height: imageHeight),
                Positioned(top: 10, left: 10, child: SportTag(sport: venue.sport, large: true)),
                if (onClose != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: IconButton(onPressed: onClose, icon: const Icon(Icons.close, size: 18), tooltip: 'Đóng'),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: onTap,
                        child: Text(venue.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    if (badge != null) ...[const SizedBox(width: 8), badge],
                  ],
                ),
                const SizedBox(height: 2),
                MetaLine(icon: Icons.location_on_outlined, text: venue.address),
                MetaLine(icon: Icons.schedule, text: hoursText ?? 'Mở cửa ${venue.openTime} – ${venue.closeTime}, hằng ngày'),
                const SizedBox(height: 10),
                footer ??
                    Row(
                      children: [
                        Text.rich(TextSpan(children: [
                          const TextSpan(text: 'Từ ', style: TextStyle(fontSize: 12)),
                          TextSpan(text: '${formatMoney(venue.priceWeekday)}/giờ', style: AppStyles.price.copyWith(fontSize: 12)),
                        ])),
                        const Spacer(),
                        SmallButton(label: 'Xem chi tiết', onPressed: onTap),
                      ],
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}