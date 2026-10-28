import 'package:flutter/material.dart';

import '../../../core/api_config.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/court_image.dart';
import '../../../widgets/form_widgets.dart';
import 'venue_adapter.dart';

/// "/images/venues/v909-1.jpg" -> link đầy đủ trên server.
String venueImageUrl(String path) =>
    path.startsWith('http') ? path : '$apiBaseUrl$path';

/// Ảnh thứ [index] của sân. Không có ảnh hoặc tải lỗi thì vẽ hình sân như cũ.
class VenuePhoto extends StatelessWidget {
  const VenuePhoto({
    super.key,
    required this.venue,
    this.height = 150,
    this.index = 0,
  });

  final MockVenue venue;
  final double height;
  final int index;

  @override
  Widget build(BuildContext context) {
    final images = venueImagesById[venue.id] ?? const <String>[];
    final fallback = CourtImage(
      sport: venue.sport,
      height: height,
      variant: index,
    );
    if (index >= images.length) return fallback;

    return Image.network(
      venueImageUrl(images[index]),
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : Container(height: height, color: AppColors.border),
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

/// Thẻ sân có ảnh thật (Trang chủ, Bản đồ). Giao diện giống VenueCard.
class VenuePhotoCard extends StatelessWidget {
  const VenuePhotoCard({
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
  final Widget? statusBadge;
  final String? hoursText;
  final Widget? footer;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final badge =
        statusBadge ??
        (venue.accepting ? null : const AppBadge(text: 'Tạm ngưng nhận khách'));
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
                VenuePhoto(venue: venue, height: imageHeight),
                Positioned(
                  top: 10,
                  left: 10,
                  child: SportTag(sport: venue.sport, large: true),
                ),
                if (onClose != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: IconButton(
                        onPressed: onClose,
                        icon: const Icon(Icons.close, size: 18),
                        tooltip: 'Đóng',
                      ),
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
                        child: Text(
                          venue.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (badge != null) ...[const SizedBox(width: 8), badge],
                  ],
                ),
                const SizedBox(height: 2),
                MetaLine(icon: Icons.location_on_outlined, text: venue.address),
                MetaLine(
                  icon: Icons.schedule,
                  text:
                      hoursText ??
                      'Mở cửa ${venue.openTime} – ${venue.closeTime}, hằng ngày',
                ),
                const SizedBox(height: 10),
                footer ??
                    Row(
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(
                                text: 'Từ ',
                                style: TextStyle(fontSize: 12),
                              ),
                              TextSpan(
                                text: '${formatMoney(venue.priceWeekday)}/giờ',
                                style: AppStyles.price.copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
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
