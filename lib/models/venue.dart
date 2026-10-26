/// Bảng giá 4 mức của một sân (đơn vị: đồng / giờ).
class VenuePrices {
  final int weekday; // Ngày thường (T2 – T6)
  final int weekend; // Cuối tuần (T7, CN)
  final int holiday; // Ngày lễ (1/1, 30/4, 1/5, 2/9)
  final int fixed; // Đặt cố định (gói 12 buổi/tháng)

  const VenuePrices({
    required this.weekday,
    required this.weekend,
    required this.holiday,
    required this.fixed,
  });

  factory VenuePrices.fromJson(Map<String, dynamic> m) => VenuePrices(
        weekday: (m['weekday'] as num?)?.toInt() ?? 0,
        weekend: (m['weekend'] as num?)?.toInt() ?? 0,
        holiday: (m['holiday'] as num?)?.toInt() ?? 0,
        fixed: (m['fixed'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'weekday': weekday,
        'weekend': weekend,
        'holiday': holiday,
        'fixed': fixed,
      };
}

/// Một sân (cụm sân).
class Venue {
  final String id;
  final String name;
  final String sport; // cl | pb | bd | tn
  final String street;
  final String ward; // Tên phường mới sau sáp nhập
  final String phone;
  final int courts; // Số sân con, 1 – 5
  final VenuePrices prices;
  final bool accepting; // false = Tạm ngưng nhận khách
  final List<String> images;
  final double? lat;
  final double? lng;

  const Venue({
    required this.id,
    required this.name,
    required this.sport,
    required this.street,
    required this.ward,
    required this.phone,
    required this.courts,
    required this.prices,
    this.accepting = true,
    this.images = const [],
    this.lat,
    this.lng,
  });

  factory Venue.fromJson(Map<String, dynamic> d) => Venue(
        id: d['id'] ?? '',
        name: d['name'] ?? '',
        sport: d['sport'] ?? '',
        street: d['street'] ?? '',
        ward: d['ward'] ?? '',
        phone: d['phone'] ?? '',
        courts: (d['courts'] as num?)?.toInt() ?? 1,
        prices: VenuePrices.fromJson(
            Map<String, dynamic>.from(d['prices'] ?? const {})),
        accepting: d['accepting'] ?? true,
        images: List<String>.from(d['images'] ?? const []),
        lat: (d['lat'] as num?)?.toDouble(),
        lng: (d['lng'] as num?)?.toDouble(),
      );

  /// Dữ liệu gửi lên khi admin thêm / sửa sân.
  Map<String, dynamic> toJson() => {
        'name': name,
        'sport': sport,
        'street': street,
        'ward': ward,
        'phone': phone,
        'courts': courts,
        'prices': prices.toJson(),
        'images': images,
        'lat': lat,
        'lng': lng,
      };
}
