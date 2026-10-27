// =====================================================================
// DỮ LIỆU GIẢ (MOCK) – dùng tạm khi chưa có API.
// Khi Trang làm xong service, từng người thay MockData.xxx bằng
// lời gọi service tương ứng (VenueService, BookingService, ...).
// File này KHÔNG nằm trong lib/models (của Trang) để tránh đụng code.
// =====================================================================
import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
// ---------------------------------------------------------------- Môn
enum Sport { badminton, pickleball, football, tennis }

extension SportInfo on Sport {
  String get label {
    switch (this) {
      case Sport.badminton:
        return 'Cầu lông';
      case Sport.pickleball:
        return 'Pickleball';
      case Sport.football:
        return 'Bóng đá';
      case Sport.tennis:
        return 'Tennis';
    }
  }

  String get tag {
    switch (this) {
      case Sport.badminton:
        return 'CL';
      case Sport.pickleball:
        return 'PB';
      case Sport.football:
        return 'BĐ';
      case Sport.tennis:
        return 'TN';
    }
  }

  Color get color {
    switch (this) {
      case Sport.badminton:
        return AppColors.badminton;
      case Sport.pickleball:
        return AppColors.pickleball;
      case Sport.football:
        return AppColors.football;
      case Sport.tennis:
        return AppColors.tennis;
    }
  }
}

// ---------------------------------------------------------------- Sân
class MockVenue {
  MockVenue({
    required this.id,
    required this.name,
    required this.sport,
    required this.street,
    required this.ward,
    required this.phone,
    required this.courts,
    required this.priceWeekday,
    required this.priceWeekend,
    required this.priceHoliday,
    required this.priceFixed,
    this.accepting = true,
    this.mapX = 195,
    this.mapY = 350,
  });

  final String id;
  String name;
  Sport sport;
  String street;
  String ward;
  String phone;
  int courts;
  int priceWeekday; // Ngày thường T2 – T6
  int priceWeekend; // Cuối tuần T7, CN
  int priceHoliday; // Ngày lễ
  int priceFixed; // Đặt cố định
  bool accepting; // false = Tạm ngưng nhận khách
  double mapX; // toạ độ trên bản đồ giả (0..390)
  double mapY; // (0..700)
  final String openTime = '05:00';
  final String closeTime = '22:00';

  String get address => '$street, $ward';
}

// ---------------------------------------------------------------- Giải
enum TourState { open, closed, full, past }

extension TourStateInfo on TourState {
  String get label {
    switch (this) {
      case TourState.open:
        return 'Đang mở đăng ký';
      case TourState.closed:
        return 'Đã đóng đăng ký';
      case TourState.full:
        return 'Hết suất';
      case TourState.past:
        return 'Đã diễn ra';
    }
  }
}

class MockTournament {
  MockTournament({
    required this.id,
    required this.sport,
    required this.name,
    required this.date,
    required this.venueId,
    required this.prize,
    required this.fee,
    required this.slots,
    required this.left,
    required this.deadline,
    required this.format,
  });

  final String id;
  Sport sport;
  String name;
  DateTime date;
  String venueId;
  String prize;
  int fee;
  int slots;
  int left;
  DateTime deadline;
  String format;

  MockVenue get venue => MockData.venueById(venueId);

  TourState get state {
    final t = today();
    if (date.isBefore(t)) return TourState.past;
    if (deadline.isBefore(t)) return TourState.closed;
    if (left <= 0) return TourState.full;
    return TourState.open;
  }
}

// ---------------------------------------------------------------- Đơn
enum OrderType { court, tournament }

enum OrderStatus { pending, approved, cancelled }

extension OrderStatusInfo on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Chờ duyệt';
      case OrderStatus.approved:
        return 'Đã duyệt';
      case OrderStatus.cancelled:
        return 'Đã hủy';
    }
  }
}

class MockOrder {
  MockOrder({
    required this.code,
    required this.type,
    required this.customerName,
    required this.phone,
    this.status = OrderStatus.pending,
    this.venueId,
    this.tournamentId,
    this.court = 1,
    this.isFixed = false,
    DateTime? start,
    this.weekdays = const [],
    this.slots = const [],
    this.payByTransfer = true,
    DateTime? created,
    this.total = 0,
    this.rejected = false,
  })  : start = start ?? today(),
        created = created ?? DateTime.now();

  final String code; // mã đặt chỗ, bắt đầu bằng SN
  final OrderType type;
  final String customerName;
  final String phone;
  OrderStatus status;
  final String? venueId;
  final String? tournamentId;
  final int court;
  final bool isFixed; // true = lịch cố định
  final DateTime start;
  final List<int> weekdays; // 0 = T2 ... 6 = CN
  final List<int> slots; // phút bắt đầu, vd 780 = 13:00
  bool payByTransfer; // true = 'ck' (chuyển khoản), false = 'tt' (trực tiếp)
  final DateTime created;
  int total;
  bool rejected; // cancelType: true = 'rejected' (từ chối), false = 'cancelled' (hủy sau khi duyệt)

  bool get isCourt => type == OrderType.court;
  MockVenue? get venue => venueId == null ? null : MockData.venueById(venueId!);
  MockTournament? get tournament => tournamentId == null ? null : MockData.tournamentById(tournamentId!);
  Sport get sport => isCourt ? venue!.sport : tournament!.sport;
  String get title => isCourt ? venue!.name : tournament!.name;
  DateTime get end => isFixed ? fixedEndOf(start) : start;
  List<DateTime> get sessions => isFixed ? sessionsOf(start, weekdays) : [start];
  String get dateText => isFixed ? '${formatDayMonth(start)} – ${formatDate(end)}' : formatDate(start);
  String get timeText => timeRangesText(slots);
  String get weekdaysText => weekdays.map((i) => kWeekdayShort[i]).join(', ');
  String get modeText => isFixed ? 'Cố định' : 'Vãng lai';

  String get summary => isCourt
      ? '${venue!.name}, Sân $court, $dateText, $timeText'
      : '${tournament!.name}, ngày ${formatDate(tournament!.date)}';
}

// ---------------------------------------------------------------- Khác
class MockUser {
  MockUser({required this.name, required this.phone, required this.email, this.password = '123456'});
  String name;
  String phone;
  String email;
  String password; // chỉ dùng cho dữ liệu giả
}

class MockNotification {
  MockNotification({required this.title, required this.body, required this.time, this.orderCode, this.read = false});
  final String title;
  final String body;
  final DateTime time;
  final String? orderCode;
  bool read;
}

// =====================================================================
// KHO DỮ LIỆU GIẢ
// =====================================================================
class MockData {
  MockData._();

  static bool isLoggedIn = false;

  // ---------------- Tài khoản giả (TODO(Trinh): bỏ khi nối AuthService)
  /// Danh sách tài khoản khách. Phần tử đầu là tài khoản demo.
  static final List<MockUser> customers = [
    MockUser(name: 'Nguyễn Văn A', phone: '0901 234 567', email: 'nguyenvana@email.com', password: '123456'),
  ];

  /// Khách đang dùng app (đổi khi đăng nhập tài khoản khác).
  static MockUser user = customers.first;

  static final MockUser admin = MockUser(name: 'Quản Trị Viên Sân', phone: '0908 123 456', email: 'admin@sannha.vn', password: '123456');

  /// Chuẩn hoá số điện thoại: bỏ khoảng trắng / dấu, đổi +84 thành 0.
  static String normalizePhone(String s) {
    var d = s.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('84') && d.length == 11) d = '0${d.substring(2)}';
    return d;
  }

  /// Tìm khách theo email hoặc số điện thoại.
  static MockUser? findCustomer(String id) {
    final input = id.trim().toLowerCase();
    final phone = normalizePhone(input);
    for (final u in customers) {
      if (input.isNotEmpty && input == u.email.toLowerCase()) return u;
      if (phone.length >= 9 && phone == normalizePhone(u.phone)) return u;
    }
    return null;
  }

  static bool isPhoneTaken(String phone) => findCustomer(phone) != null;
  static bool isEmailTaken(String email) => email.trim().isNotEmpty && findCustomer(email) != null;

  /// Khách: đúng email HOẶC số điện thoại, và đúng mật khẩu.
  /// Đúng thì tài khoản đó trở thành MockData.user.
  static bool checkUserLogin(String id, String password) {
    final u = findCustomer(id);
    if (u == null || u.password != password) return false;
    user = u;
    return true;
  }

  /// Admin: đúng email HOẶC số điện thoại, và đúng mật khẩu.
  static bool checkAdminLogin(String id, String password) {
    final input = id.trim().toLowerCase();
    final phone = normalizePhone(input);
    final okId = (input.isNotEmpty && input == admin.email.toLowerCase()) || (phone.length >= 9 && phone == normalizePhone(admin.phone));
    return okId && password == admin.password;
  }

  /// Đăng ký khách mới (gọi sau khi xác nhận OTP).
  static MockUser registerCustomer({required String name, required String phone, required String email, required String password}) {
    final u = MockUser(name: name, phone: phone, email: email, password: password);
    customers.add(u);
    return u;
  }

  /// Admin đổi dữ liệu (duyệt đơn, sửa sân...) thì gọi notifyAdmin()
  /// để các màn admin đang mở tự vẽ lại.
  static final ValueNotifier<int> adminRevision = ValueNotifier<int>(0);
  static void notifyAdmin() => adminRevision.value++;

  static final List<MockVenue> venues = [
    MockVenue(id: 'v909', name: 'CLB Cầu Lông Trường Chinh 909', sport: Sport.badminton, street: '909/6 Trường Chinh', ward: 'Phường Tây Thạnh', phone: '0833 242 333', courts: 4, priceWeekday: 80000, priceWeekend: 130000, priceHoliday: 150000, priceFixed: 70000, mapX: 112, mapY: 262),
    MockVenue(id: 'pam', name: 'PAM Badminton', sport: Sport.badminton, street: '1/42 Nguyễn Văn Quá', ward: 'Phường Đông Hưng Thuận', phone: '0900 000 002', courts: 5, priceWeekday: 90000, priceWeekend: 140000, priceHoliday: 160000, priceFixed: 80000, mapX: 252, mapY: 118),
    MockVenue(id: 'sky', name: 'Pickleball Sky Court', sport: Sport.pickleball, street: 'Đường số 1', ward: 'Phường Tân Sơn Nhì', phone: '0900 000 003', courts: 4, priceWeekday: 120000, priceWeekend: 180000, priceHoliday: 200000, priceFixed: 100000, mapX: 205, mapY: 330),
    MockVenue(id: 'chaolua', name: 'Sân bóng Chảo Lửa', sport: Sport.football, street: '30 Phan Thúc Duyện', ward: 'Phường Tân Sơn Hòa', phone: '0900 000 004', courts: 3, priceWeekday: 300000, priceWeekend: 500000, priceHoliday: 550000, priceFixed: 270000, mapX: 262, mapY: 425),
    MockVenue(id: 'tnpt', name: 'Sân Tennis Phú Thạnh', sport: Sport.tennis, street: 'Đường số 2', ward: 'Phường Phú Thạnh', phone: '0900 000 005', courts: 2, priceWeekday: 150000, priceWeekend: 220000, priceHoliday: 250000, priceFixed: 130000, mapX: 88, mapY: 402),
    MockVenue(id: 'pbbhh', name: 'Pickleball Bình Hưng Hòa', sport: Sport.pickleball, street: 'Đường số 3', ward: 'Phường Bình Hưng Hòa', phone: '0900 000 006', courts: 3, priceWeekday: 100000, priceWeekend: 160000, priceHoliday: 180000, priceFixed: 90000, mapX: 62, mapY: 520),
    MockVenue(id: 'cltsn', name: 'Cầu Lông Tân Sơn Nhì', sport: Sport.badminton, street: 'Đường số 4', ward: 'Phường Tân Sơn Nhì', phone: '0900 000 007', courts: 5, priceWeekday: 70000, priceWeekend: 120000, priceHoliday: 140000, priceFixed: 60000, mapX: 172, mapY: 178),
    MockVenue(id: 'tntp', name: 'Tennis Tân Phú', sport: Sport.tennis, street: 'Đường số 5', ward: 'Phường Tân Phú', phone: '0900 000 008', courts: 2, priceWeekday: 140000, priceWeekend: 210000, priceHoliday: 240000, priceFixed: 120000, mapX: 150, mapY: 470),
    MockVenue(id: 'bdbtd', name: 'Sân bóng Bình Trị Đông', sport: Sport.football, street: 'Đường số 6', ward: 'Phường Bình Trị Đông', phone: '0900 000 009', courts: 2, priceWeekday: 280000, priceWeekend: 480000, priceHoliday: 520000, priceFixed: 250000, accepting: false, mapX: 310, mapY: 565),
    MockVenue(id: 'pbtt', name: 'Pickleball Tây Thạnh', sport: Sport.pickleball, street: 'Đường số 7', ward: 'Phường Tây Thạnh', phone: '0900 000 010', courts: 4, priceWeekday: 110000, priceWeekend: 150000, priceHoliday: 170000, priceFixed: 95000, mapX: 58, mapY: 292),
    MockVenue(id: 'clpth', name: 'Cầu Lông Phú Thọ Hòa', sport: Sport.badminton, street: 'Đường số 8', ward: 'Phường Phú Thọ Hòa', phone: '0900 000 011', courts: 5, priceWeekday: 75000, priceWeekend: 125000, priceHoliday: 145000, priceFixed: 65000, mapX: 196, mapY: 540),
    MockVenue(id: 'tnbhh', name: 'Tennis Bình Hưng Hòa', sport: Sport.tennis, street: 'Đường số 9', ward: 'Phường Bình Hưng Hòa', phone: '0900 000 012', courts: 2, priceWeekday: 150000, priceWeekend: 210000, priceHoliday: 240000, priceFixed: 125000, mapX: 96, mapY: 566),
  ];

  // Ngày giải tính theo hôm nay để lúc demo luôn còn "Đang mở đăng ký".
  static final List<MockTournament> tournaments = [
    MockTournament(id: 't1', sport: Sport.badminton, name: 'Giải cầu lông phong trào mở rộng', date: addDays(7), venueId: 'v909', prize: '10 triệu', fee: 200000, slots: 32, left: 6, deadline: addDays(4), format: 'Đôi nam nữ, loại trực tiếp'),
    MockTournament(id: 't2', sport: Sport.pickleball, name: 'Pickleball doubles cup', date: addDays(13), venueId: 'sky', prize: '15 triệu', fee: 300000, slots: 16, left: 3, deadline: addDays(10), format: 'Đánh đôi'),
    MockTournament(id: 't3', sport: Sport.football, name: 'Giải bóng đá mini 7 người', date: addDays(20), venueId: 'chaolua', prize: '20 triệu', fee: 1500000, slots: 12, left: 2, deadline: addDays(17), format: 'Bóng đá 7 người'),
  ];

  static const List<List<String>> faq = [
    ['Làm sao để huỷ lịch đã đặt?', 'Gọi số điện thoại của sân trong trang chi tiết sân hoặc tổng đài 1900 0000, kèm mã đặt chỗ để được hỗ trợ huỷ.'],
    ['Thanh toán QR không thành công?', 'Kiểm tra lại số tiền và nội dung chuyển khoản. Nếu tài khoản đã bị trừ tiền mà đơn chưa ghi nhận, gọi 1900 0000 kèm mã đặt chỗ.'],
    ['Lịch cố định hoạt động thế nào?', 'Bạn chọn ngày bắt đầu, hệ thống tự tính đủ 1 tháng. Chọn các thứ trong tuần và khung giờ; gói cố định cần tối thiểu 12 buổi/tháng.'],
    ['Khi nào đơn đặt sân được duyệt?', 'Khi chủ sân xác nhận, bạn nhận thông báo ngay và xem lại biên lai trong Hoạt động của tôi.'],
    ['Đăng ký giải xong có huỷ được không?', 'Gọi số điện thoại của sân tổ chức giải kèm mã đăng ký. App hiện chưa hỗ trợ hoàn lệ phí trực tuyến.'],
  ];

  static final List<String> recentSearches = ['CLB Cầu Lông Trường Chinh 909', 'Phường Tây Thạnh', 'Pickleball'];

  // ---------------- đơn + thông báo RIÊNG của từng khách
  static final Map<MockUser, List<MockOrder>> _ordersOf = {};
  static final Map<MockUser, List<MockNotification>> _notificationsOf = {};

  /// Đơn của khách đang dùng app (màn Hoạt động của tôi)
  static List<MockOrder> get myOrders => _ordersOfUser(user);

  /// Thông báo của khách đang dùng app (cái chuông)
  static List<MockNotification> get notifications => _notificationsOfUser(user);

  static List<MockOrder> _ordersOfUser(MockUser u) =>
      _ordersOf.putIfAbsent(u, () => identical(u, customers.first) ? _seedMyOrders() : <MockOrder>[]);

  static List<MockNotification> _notificationsOfUser(MockUser u) => _notificationsOf.putIfAbsent(
        u,
        () => identical(u, customers.first)
            ? _seedNotifications()
            : [MockNotification(title: 'Chào mừng bạn đến với Sân Nhà', body: 'Đơn đặt sân và giải đấu sẽ được thông báo tại đây khi được duyệt.', time: DateTime.now(), read: true)],
      );

  /// Gửi thông báo cho đúng khách đã đặt đơn [o] (admin duyệt / từ chối / hủy).
  static void notifyOrderOwner(MockOrder o, String title, String body) {
    _ordersOf.forEach((u, list) {
      if (list.contains(o)) {
        _notificationsOfUser(u).insert(0, MockNotification(title: title, body: body, time: DateTime.now(), orderCode: o.code));
      }
    });
  }

  static List<MockOrder> _seedMyOrders() {
    final o1 = MockOrder(code: 'SN2610274', type: OrderType.court, customerName: customers.first.name, phone: customers.first.phone, status: OrderStatus.approved, venueId: 'v909', court: 1, start: addDays(3), slots: const [780, 840], payByTransfer: true);
    o1.total = courtTotal(o1);
    final o2 = MockOrder(code: 'SN2610188', type: OrderType.court, customerName: customers.first.name, phone: customers.first.phone, status: OrderStatus.cancelled, rejected: true, venueId: 'sky', court: 2, start: addDays(1), slots: const [1080], payByTransfer: false, created: DateTime.now().subtract(const Duration(hours: 5)));
    o2.total = courtTotal(o2);
    return [o1, o2];
  }

  static List<MockNotification> _seedNotifications() => [
        MockNotification(title: 'Đơn đặt sân bị từ chối', body: 'Pickleball Sky Court, Sân 2, ngày mai, 18:00–19:00', time: DateTime.now().subtract(const Duration(hours: 2)), orderCode: 'SN2610188'),
        MockNotification(title: 'Đơn đặt sân đã được duyệt', body: 'CLB Cầu Lông Trường Chinh 909, Sân 1, 13:00–15:00', time: DateTime.now().subtract(const Duration(hours: 1)), orderCode: 'SN2610274'),
        MockNotification(title: 'Chào mừng bạn đến với Sân Nhà', body: 'Đơn đặt sân và giải đấu sẽ được thông báo tại đây khi được duyệt.', time: DateTime.now(), read: true),
      ];

  // ---------------- tất cả đơn (màn Admin)
  static final List<MockOrder> adminOrders = _seedAdminOrders();

  static List<MockOrder> _seedAdminOrders() {
    MockOrder s(OrderStatus st, String venueId, String name, String phone, int court, int dayOffset, List<int> slots, bool ck, int hoursAgo, [List<int>? fixedDays]) {
      final o = MockOrder(
        code: newCode(),
        type: OrderType.court,
        status: st,
        venueId: venueId,
        customerName: name,
        phone: phone,
        court: court,
        start: addDays(dayOffset),
        slots: slots,
        isFixed: fixedDays != null,
        weekdays: fixedDays ?? const [],
        payByTransfer: ck,
        created: DateTime.now().subtract(Duration(hours: hoursAgo)),
      );
      o.total = courtTotal(o);
      return o;
    }

    MockOrder g(OrderStatus st, String tourId, String name, String phone, bool ck, int hoursAgo) {
      return MockOrder(
        code: newCode(),
        type: OrderType.tournament,
        status: st,
        tournamentId: tourId,
        customerName: name,
        phone: phone,
        payByTransfer: ck,
        created: DateTime.now().subtract(Duration(hours: hoursAgo)),
        total: tournamentById(tourId).fee,
      );
    }

    return [
      s(OrderStatus.pending, 'v909', 'Nguyễn Minh Anh', '0901 234 567', 2, 0, [1080], true, 1),
      g(OrderStatus.pending, 't1', 'Hoàng Long', '0977 123 456', true, 2),
      s(OrderStatus.pending, 'sky', 'Trần Quốc Bảo', '0938 112 334', 1, 0, [1140], true, 3),
      s(OrderStatus.pending, 'cltsn', 'Phạm Thu Hà', '0977 450 128', 4, 2, [1140, 1200], false, 5, [0, 2, 4]),
      g(OrderStatus.pending, 't2', 'Thu Hà', '0912 778 901', false, 6),
      s(OrderStatus.approved, 'chaolua', 'Lê Hoàng Nam', '0909 556 781', 3, 1, [1200, 1260], true, 8),
      s(OrderStatus.approved, 'pam', 'Đặng Gia Huy', '0912 300 845', 1, 2, [1080, 1140], false, 10),
      s(OrderStatus.approved, 'tnpt', 'Võ Thanh Tâm', '0965 228 019', 2, 0, [420], true, 20),
      g(OrderStatus.approved, 't3', 'Bảo Long', '0908 441 552', true, 26),
      s(OrderStatus.cancelled, 'pbbhh', 'Ngô Bảo Châu', '0933 670 212', 1, 1, [960], true, 30)..rejected = true,
    ];
  }

  // ================================================================ helpers
  static MockVenue venueById(String id) => venues.firstWhere((v) => v.id == id);
  static MockTournament tournamentById(String id) => tournaments.firstWhere((t) => t.id == id);

  static MockOrder? myOrderByCode(String code) {
    for (final o in myOrders) {
      if (o.code == code) return o;
    }
    return null;
  }

  static final Set<String> _usedCodes = {};
  static int _seed = DateTime.now().millisecondsSinceEpoch % 9000000;
  static String newCode() {
    String c;
    do {
      _seed = (_seed * 7919 + 104729) % 9000000;
      c = 'SN${1000000 + _seed}';
    } while (_usedCodes.contains(c));
    _usedCodes.add(c);
    return c;
  }

  static bool isHoliday(DateTime d) =>
      (d.day == 1 && d.month == 1) || (d.day == 30 && d.month == 4) || (d.day == 1 && d.month == 5) || (d.day == 2 && d.month == 9);

  /// Giá 1 giờ của sân theo ngày
  static int slotPrice(MockVenue v, DateTime d) {
    if (isHoliday(d)) return v.priceHoliday;
    if (d.weekday == DateTime.saturday || d.weekday == DateTime.sunday) return v.priceWeekend;
    return v.priceWeekday;
  }

  static int courtTotal(MockOrder o) {
    final v = o.venue!;
    if (o.isFixed) return sessionsOf(o.start, o.weekdays).length * o.slots.length * v.priceFixed;
    return o.slots.length * slotPrice(v, o.start);
  }

  /// Ô giờ đã có người đặt? (giả lập: công thức cố định + đơn của mọi khách)
  static bool isSlotBooked(MockVenue v, DateTime d, int hour, int court) {
    final fake = ((d.day * 31 + d.month * 17 + hour * 7 + court * 13 + v.id.length * 3) % 7) == 0;
    if (fake) return true;
    _ordersOfUser(customers.first); // đảm bảo đơn mẫu của tài khoản demo đã được tạo
    final all = _ordersOf.values.expand((list) => list);
    for (final o in all) {
      if (!o.isCourt || o.status == OrderStatus.cancelled) continue;
      if (o.venueId != v.id || o.court != court) continue;
      if (!o.slots.any((m) => m ~/ 60 == hour)) continue;
      if (o.sessions.any((s) => sameDay(s, d))) return true;
    }
    return false;
  }

  /// Tìm sân theo tên / đường / phường / môn, không phân biệt dấu.
  static List<MockVenue> searchVenues(String query) {
    const stop = {'tp', 'hcm', 'tphcm', 'ho', 'chi', 'minh'};
    final tokens = normalizeVi(query).split(RegExp(r'[\s,./\-]+')).where((t) => t.isNotEmpty && !stop.contains(t)).toList();
    if (tokens.isEmpty) return List.of(venues);
    return venues.where((v) {
      final words = normalizeVi('${v.name} ${v.street} ${v.ward} ${v.sport.label}').split(RegExp(r'[\s,./\-]+'));
      return tokens.every((t) => words.any((w) => w.startsWith(t)));
    }).toList();
  }

  /// Người dùng gõ "quận 1", "huyện..." -> nhắc dùng phường mới
  static bool isDistrictQuery(String q) {
    final n = normalizeVi(q).trim();
    return RegExp(r'(^|\s)(quan|huyen)(\s|$|\d)').hasMatch(n) || RegExp(r'(^|\s)q\.?\s?\d+').hasMatch(n);
  }
}