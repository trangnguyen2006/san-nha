# Project Demo Sân Nhà – App đặt sân thể thao

<p align="center">
  <img src="assets/logo.png" alt="Logo Sân Nhà" width="220">
</p>

App Android (dự án Sinh viên) giúp người chơi tìm và đặt sân **cầu lông, pickleball, bóng đá, tennis**, đăng ký giải đấu và thanh toán chuyển khoản bằng mã VietQR. Chủ sân có app quản trị riêng để duyệt đơn, đối soát tiền và quản lý sân, giải đấu.

Vui lòng không thực hiện bất kỳ hình thức thanh toán QR nào vì đây là đồ án thử nghiệm. Nếu bạn muốn thử tính năng đặt sân thì hãy chọn Thanh toán trực tiếp.

**Video demo:** [Xem trên YouTube](https://youtu.be/dQxI_HcAa9o) · **Tải app (APK):** [Releases](https://github.com/trangnguyen2006/san-nha/releases)

## Ảnh màn hình

| Trang chủ | Chi tiết sân | Chọn lịch | Biên lai thanh toán |
| --- | --- | --- | --- |
| <img src="docs/screenshots/home.png" width="200"> | <img src="docs/screenshots/venue.png" width="200"> | <img src="docs/screenshots/booking.png" width="200"> | <img src="docs/screenshots/payment.png" width="200"> |

| Bản đồ | Giải đấu | Admin – Trang chủ | Admin – Đơn đặt |
| --- | --- | --- | --- |
| <img src="docs/screenshots/map.png" width="200"> | <img src="docs/screenshots/tournament.png" width="200"> | <img src="docs/screenshots/admin-home.png" width="200"> | <img src="docs/screenshots/admin-orders.png" width="200"> |

## Tính năng

### Người chơi
- Đăng ký, đăng nhập, quên mật khẩu (Firebase Authentication).
- Tìm sân theo tên, lọc theo môn; xem sân trên **bản đồ** và chỉ đường bằng Google Maps.
- **Đặt sân theo khung giờ** (05:00–22:00): hiện ô đã kín, tự tính tiền theo ngày thường / cuối tuần / ngày lễ, có **gói đặt cố định** theo tháng (tối thiểu 12 buổi).
- Thanh toán **chuyển khoản qua mã VietQR** (mã đơn làm nội dung chuyển khoản) hoặc trả trực tiếp tại sân.
- Giữ chỗ 5 phút khi chờ chuyển khoản; hết hạn thì tự hủy và mở lại khung giờ.
- Đăng ký tham gia giải đấu, theo dõi số suất còn lại.
- Xem lịch sử đơn và biên lai; nhận **thông báo đẩy** khi đơn được duyệt hoặc đã nhận tiền.

### Quản trị (chủ sân)
- Thống kê nhanh ở trang chủ, danh sách đơn có bộ lọc; duyệt, từ chối, hủy đơn.
- **Đối soát tiền tự động:**
  - Nhận giao dịch từ ngân hàng qua **webhook SePay**.
  - Hoặc **import file sao kê Excel**, tự nhận diện cột của nhiều ngân hàng.
  - Giao dịch khớp mã đơn và đúng số tiền thì đơn tự duyệt; lệch tiền thì chuyển cho admin xử lý tay.
- Quản lý sân: thêm, sửa, tạm ngưng nhận đơn, đặt giá theo loại ngày.
- Tạo và chỉnh sửa giải đấu.

## Công nghệ

| Phần | Công nghệ |
| --- | --- |
| App | Flutter (Dart), flutter_map + MapTiler, geolocator |
| Backend | Node.js, Express 5 (REST API), triển khai trên **Vercel** |
| Dữ liệu và xác thực | Firebase Firestore, Firebase Authentication (Admin SDK) |
| Thông báo đẩy | Firebase Cloud Messaging, flutter_local_notifications |
| Thanh toán | VietQR, webhook SePay, đọc sao kê .xlsx bằng ExcelJS |

**Một số điểm kỹ thuật:**
- Dùng **Firestore transaction** và bảng khóa khung giờ (`slotLocks`) để hai người không đặt trùng một sân cùng lúc.
- Toàn bộ quy tắc tính tiền và kiểm tra lịch nằm ở server ([backend/utils/booking-rules.js](backend/utils/booking-rules.js)), app không tự quyết số tiền.
- API phân quyền khách và admin bằng Firebase ID token ([backend/middleware/auth.js](backend/middleware/auth.js)).
- Server đặt múi giờ Việt Nam để các quy tắc theo ngày chạy đúng trên Vercel (Vercel mặc định chạy giờ UTC).

## Cấu trúc thư mục

```
lib/
  core/       cấu hình API, theme, quy tắc đặt sân, định dạng
  models/     Venue, Booking, Tournament, AppUser
  services/   gọi REST API (auth, venue, booking, payment, push...)
  screens/
    auth/     đăng nhập, đăng ký, quên mật khẩu
    user/     app khách: trang chủ, bản đồ, sân, đặt sân, thanh toán, giải đấu, tài khoản
    admin/    app quản trị: trang chủ, đơn, đối soát, sân, giải đấu
  widgets/    thành phần giao diện dùng chung
backend/
  app.js      Express app (chạy local hoặc trên Vercel)
  routes/     venues, users, bookings, payments, tournaments, push
  utils/      quy tắc đặt sân, giữ chỗ, đọc sao kê
  services/   gửi thông báo FCM
```

## Chạy dự án

### App (Android)
Yêu cầu: Flutter SDK 3.x, Android Studio hoặc một điện thoại Android.

```bash
flutter pub get
flutter run
```

App mặc định gọi server đã triển khai tại `https://san-nha-red.vercel.app`. Muốn dùng server chạy trên máy mình thì sửa `apiBaseUrl` trong [lib/core/api_config.dart](lib/core/api_config.dart).

Build file cài đặt:

```bash
flutter build apk --release
# File: build/app/outputs/flutter-apk/app-release.apk
```

### Backend
Yêu cầu: Node.js 18+, một project Firebase.

```bash
cd backend
npm install
cp .env.example .env    # điền thông tin SePay và tài khoản ngân hàng
# Đặt khóa service account của Firebase vào backend/serviceAccountKey.json
npm run dev             # http://localhost:3000/health
```

Khi triển khai lên Vercel, khóa Firebase được đặt trong biến môi trường `FIREBASE_SERVICE_ACCOUNT` (nội dung JSON) thay cho file.

## Nhóm phát triển

| Thành viên | Phụ trách |
| --- | --- |
| Xuân Trang | Backend (API, dữ liệu, triển khai Vercel), service Flutter, thông báo đẩy; màn trang chủ, bản đồ, chi tiết sân, giải đấu, thông báo |
| Diễm Trinh | UI và theme, điều hướng; tài khoản, quản lý sân (admin) |
| Văn Bảo | Đặt sân, thanh toán QR và webhook SePay, hoạt động và biên lai |
| Chí Công | Trang chủ admin, quản lý đơn, đối soát chuyển khoản |

Phân công chi tiết, tiến độ và quy trình làm việc nhóm: [docs/LAM-VIEC-NHOM.md](docs/LAM-VIEC-NHOM.md).
