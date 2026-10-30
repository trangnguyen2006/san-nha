import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../models/booking.dart';
import '../../../services/api_client.dart';
import '../../../services/booking_service.dart';
import '../../../widgets/app_dialogs.dart';

// ---------------------------------------------------------------------------
// Module D (Công) – Duyệt / từ chối / hủy đơn qua BookingService.
// Mỗi lần đổi trạng thái thành công thì tăng adminBookingsRevision để
// Trang chủ admin, Đơn đặt, Chi tiết đơn tự tải lại.
// ---------------------------------------------------------------------------

final ValueNotifier<int> adminBookingsRevision = ValueNotifier<int>(0);

/// Số đơn đang chờ duyệt (số đỏ trên tab Đơn đặt của AdminShell).
final ValueNotifier<int> adminPendingCount = ValueNotifier<int>(0);

/// Gọi sau mỗi lần tải danh sách đơn để cập nhật [adminPendingCount].
List<Booking> trackPending(List<Booking> all) {
  adminPendingCount.value = all.where((b) => b.isPending).length;
  return all;
}

final _service = BookingService();

Future<Booking?> _run(BuildContext context, Future<Booking> Function() call, String done) async {
  try {
    final b = await call();
    adminBookingsRevision.value++;
    if (context.mounted) showAppToast(context, done);
    return b;
  } on ApiException catch (e) {
    if (context.mounted) showAppToast(context, e.message);
    return null;
  }
}

/// Trả về đơn sau khi duyệt, null nếu lỗi.
Future<Booking?> approveBooking(BuildContext context, Booking b) =>
    _run(context, () => _service.approve(b.id), 'Đã duyệt đơn ${b.code}');

Future<Booking?> rejectBooking(BuildContext context, Booking b) async {
  final ok = await showConfirmDialog(
    context,
    title: 'Từ chối đơn này?',
    message: 'Đơn ${b.code} của ${b.userName} chuyển sang Đã hủy. '
        '${b.isCourt ? 'Khung giờ' : 'Suất'} được mở lại cho khách khác.',
    confirmText: 'Từ chối',
  );
  if (!ok || !context.mounted) return null;
  return _run(context, () => _service.reject(b.id), 'Đã từ chối đơn ${b.code}');
}

Future<Booking?> markPaidBooking(BuildContext context, Booking b) async {
  final ok = await showConfirmDialog(
    context,
    title: 'Đã nhận đủ tiền?',
    message: 'Đơn ${b.code} sẽ được ghi nhận đã nhận đủ ${formatMoney(b.total)} và chuyển sang Đã duyệt. '
        'Chỉ bấm khi bạn đã kiểm tra tài khoản ngân hàng.',
    confirmText: 'Đã nhận, duyệt đơn',
    danger: false,
  );
  if (!ok || !context.mounted) return null;
  return _run(context, () => _service.markPaid(b.id), 'Đã nhận tiền và duyệt đơn ${b.code}');
}

Future<Booking?> cancelBooking(BuildContext context, Booking b) async {
  final ok = await showConfirmDialog(
    context,
    title: 'Hủy đơn đã duyệt?',
    message: 'Đơn ${b.code} của ${b.userName} sẽ bị hủy, ${b.isCourt ? 'khung giờ' : 'suất'} được mở lại. '
        'App không hoàn tiền tự động.',
    confirmText: 'Hủy đơn',
  );
  if (!ok || !context.mounted) return null;
  return _run(context, () => _service.cancel(b.id), 'Đã hủy đơn ${b.code}');
}
