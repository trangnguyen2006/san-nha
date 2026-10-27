# san_nha
# Sân Nhà – Hướng dẫn làm việc nhóm & tiến độ

Hạn chót: **Thứ Bảy 31/10/2026**.
Server chung: `https://san-nha-red.vercel.app` · Cách cài đặt và chạy: xem `README.md`.
Lưu ý: cần chốt chức năng duyệt đơn: Tự duyệt đơn khi khớp đúng tiền: thêm một dòng trong routes/payments.js.

## 1. Phân công

| Vai trò | Người | Thư mục / file phụ trách |
| --- | --- | --- |
| Backend + dữ liệu | Xuân Trang | `backend/`, `lib/services/`, `lib/models/`, `lib/core/api_config.dart`, `lib/core/booking_rules.dart`, `lib/core/dates.dart` |
| UI mẫu + theme | Trinh | `lib/core/theme.dart`, `lib/widgets/`, `lib/main.dart`, `pubspec.yaml`; điều hướng: `lib/core/app_routes.dart`, `lib/screens/user/user_shell.dart`, `lib/screens/admin/admin_shell.dart`; `lib/core/formatters.dart`; `lib/mock/mock_data.dart` (xoá dần khi nối service) |
| Module A – Tài khoản | Trinh | `lib/screens/auth/`, `lib/screens/user/account/` |
| Module B – Sân, giải & thông báo | Công | `lib/screens/user/home/` (gồm màn Thông báo), `map/`, `venue/`, `tournament/` |
| Module C – Đặt sân & thanh toán | Bảo | `lib/screens/user/booking/`, `payment/`, `activity/` |
| Module D – Admin | Xuân Trang | `lib/screens/admin/` (gồm `admin/widgets/`), trừ `admin_shell.dart` |

> Tên thư mục chỉnh theo code UI thật. Nguyên tắc: **mỗi người chỉ sửa thư mục của mình**.
> File dùng chung (theme.dart, widgets/, formatters.dart, app_routes.dart, mock_data.dart, main.dart, pubspec.yaml): chỉ dùng, không tự sửa. Cần đổi thì nhắn Trinh.
> Mỗi màn có ghi TODO(tên): mở tab Problems trong VS Code để thấy chỗ cần nối service.

Phòng hờ:
| Vai trò | Người | Thư mục / file phụ trách |
| --- | --- | --- |
| Backend + dữ liệu | Xuân Trang | `backend/`, `lib/services/`, `lib/models/`, `lib/core/api_config.dart`, `lib/core/booking_rules.dart`, `lib/core/dates.dart`, `lib/widgets/payment_badge.dart` |
| UI mẫu + theme | Trinh | `lib/core/theme.dart`, `lib/widgets/` (trừ `payment_badge.dart`), `lib/main.dart`, `pubspec.yaml`; điều hướng: `lib/core/app_routes.dart`, `lib/screens/user/user_shell.dart`, `lib/screens/admin/admin_shell.dart`; `lib/core/formatters.dart`; `lib/mock/mock_data.dart` (xoá dần khi nối service) |
| Module A – Tài khoản & sân (admin) | Trinh | `lib/screens/auth/`, `lib/screens/user/account/`, `lib/screens/admin/account/`, `lib/screens/admin/venues/` |
| Module B – Sân, giải & thông báo | Công | `lib/screens/user/home/` (gồm màn Thông báo), `map/`, `venue/`, `tournament/`, `lib/screens/admin/tournaments/` |
| Module C – Đặt sân & thanh toán | Bảo | `lib/screens/user/booking/`, `payment/`, `activity/` |
| Module D – Đơn & đối soát (admin) | Xuân Trang | `lib/screens/admin/home/`, `admin/orders/`, `admin/reconcile/`, `admin/widgets/` |

> Tên thư mục chỉnh theo code UI thật. Nguyên tắc: **mỗi người chỉ sửa thư mục của mình**.
> File dùng chung (theme.dart, widgets/, formatters.dart, app_routes.dart, mock_data.dart, main.dart, pubspec.yaml): chỉ dùng, không tự sửa. Cần đổi thì nhắn Trinh. Riêng `payment_badge.dart` cần đổi thì nhắn Xuân Trang.
> `admin/widgets/` của Xuân Trang: A và B được dùng, không tự sửa. Mở màn của người khác thì gọi tên route, không import file của người kia.
> Mỗi màn có ghi TODO(tên): mở tab Problems trong VS Code để thấy chỗ cần nối service.

## 2. Nội dung từng module
| Module | Màn hình | Gọi service |
| --- | --- | --- |
| Trinh – Tài khoản | Đăng ký, OTP, Đăng nhập, Quên MK, Tài khoản, Thông tin, Đổi MK, Trợ giúp | `AuthService`, `UserService` |
| Công – Sân, giải & thông báo | Trang chủ, Bản đồ, Chi tiết sân, Giải đấu, Chi tiết giải, Thông báo | `VenueService`, `TournamentService`, `BookingService` |
| Bảo – Đặt sân & thanh toán | Chọn lịch, Biên lai thanh toán, Mã QR, Gửi yêu cầu, Đăng ký giải, Hoạt động của tôi, Biên lai | `BookingService` |
| Trang – Admin | Trang chủ, Đơn đặt, Chi tiết đơn, Quản lý sân, Chi tiết sân, Thêm/sửa sân, Giải đấu, Chi tiết giải, Tạo giải, Tài khoản, Thông tin, Đổi MK | `BookingService`, `VenueService`, `TournamentService`, `UserService` |

Phòng hờ:
| Module | Màn hình | Gọi service |
| --- | --- | --- |
| Trinh – Tài khoản & sân (admin) | **Khách:** Đăng ký, OTP, Đăng nhập, Quên MK, Tài khoản, Thông tin, Đổi MK, Trợ giúp · **Admin:** Tài khoản, Thông tin, Đổi MK, Quản lý sân, Chi tiết sân, Thêm/sửa sân | `AuthService`, `UserService`, `VenueService` |
| Công – Sân, giải & thông báo | **Khách:** Trang chủ, Bản đồ, Chi tiết sân, Giải đấu, Chi tiết giải, Thông báo · **Admin:** Giải đấu, Chi tiết giải, Tạo giải | `VenueService`, `TournamentService`, `BookingService` |
| Bảo – Đặt sân & thanh toán | Chọn lịch, Biên lai thanh toán, Mã QR, Gửi yêu cầu, Đăng ký giải, Hoạt động của tôi, Biên lai | `BookingService` |
| Trang – Đơn & đối soát (admin) | Trang chủ admin, Đơn đặt, Chi tiết đơn, Đối soát | `BookingService`, `PaymentService` |

Nhãn trạng thái tiền (Chưa nhận tiền / Đã nhận tiền / Lệch số tiền) admin và bạn thanh toán tự chốt widget dùng lib/widgets/payment_badge.dart
Hiện giữ vô thời hạn: chỗ 

Mỗi màn đạt khi: lấy dữ liệu thật qua service · có đủ trạng thái đang tải / lỗi / trống · lỗi hiện `e.message` · bấm nút xong tải lại dữ liệu · màu chữ lấy từ `theme.dart`.

## 3. Tiến độ (tick khi xong)

> Sửa file này và đổi `[ ]` thành `[x]` khi xong, rồi commit. Hoặc dùng tab **Projects** trên GitHub để kéo thẻ.
> “Mỗi ngày: mở PR trước 22:00, merge 22:00–24:00, sáng hôm sau pull main trước khi làm.”
> Hạn: 22:00 Thứ Bảy 31/10 chốt code · Thứ Hai 2/11 demo.

### Thứ Hai 26/10 – Nền tảng
- [x] Backend: API sân, tài khoản, giải, đặt sân, duyệt đơn — Trang
- [x] Server chạy trên Vercel — Trang
- [x] Service Flutter gọi API, khóa Firestore — Trang
- [x] Theme màu + font Montserrat — Trang (theme + font), Trinh (màu bổ sung)
- [x] UI mẫu đủ màn (chưa nối dữ liệu) — Trinh
- [x] Địa chỉ thật + tọa độ + ảnh cho 12 sân — Trang

### Thứ Ba 27/10 – Họp, gộp nền & chia việc
- [ ] Họp chốt thanh toán và cách chia việc — _Cả nhóm_
- [ ] UI mẫu push lên `main` — Trinh
- [ ] Khai báo tên route cho mọi màn trong `app_routes.dart` — Trinh
- [ ] Cấu hình tài khoản nhận tiền (số tài khoản demo) trong `lib/core/api_config.dart` — Trang
- [ ] Mọi người `git pull`, tạo branch module của mình — _Cả nhóm_

### Thứ Tư 28/10 – Code ngày 1
- [ ] A: Đăng ký, Xác nhận OTP, Đăng nhập, Quên mật khẩu — Trinh
- [ ] B: Trang chủ (tìm, lọc môn), Chi tiết sân — Công
- [ ] C: Chọn lịch (ô đã kín, tính tiền), Biên lai thanh toán (tạo đơn khi bấm Tiếp tục) — Bảo
- [ ] D: Trang chủ admin, Đơn đặt (lọc), Chi tiết đơn (duyệt / từ chối / hủy) — Trang

### Thứ Năm 29/10 – Code ngày 2
- [ ] A: Tài khoản, Thông tin cơ bản, Đổi mật khẩu, Trợ giúp — Trinh
- [ ] B: Giải đấu, Chi tiết giải, Thông báo — Công
- [ ] C: Mã QR, Gửi yêu cầu, Đăng ký giải — Bảo
- [ ] D: Quản lý sân, Chi tiết sân, Thêm / sửa sân (tạm ngưng) — Trang

### Thứ Sáu 30/10 – Code ngày 3
- [ ] A: Chặn chức năng cần đăng nhập, quay lại đúng màn sau khi đăng nhập — Trinh
- [ ] B: Bản đồ — Công
- [ ] C: Hoạt động của tôi, Biên lai (3 trạng thái đơn) — Bảo
- [ ] D: Giải đấu, Chi tiết giải, Tạo giải (admin) — Trang

### Thứ Bảy 31/10 – Hoàn thiện (22:00 chốt code)
- [ ] A: Đăng nhập vào đúng app theo vai trò (khách / admin) — Trinh
- [ ] B: Kéo xuống tải lại, trạng thái trống / lỗi cho các màn của mình — Công
- [ ] C: Trạng thái đang tải / lỗi / trống, kiểm tra tiền đặt cố định — Bảo
- [ ] D: Tài khoản, Thông tin cơ bản, Đổi mật khẩu (admin) — Trang
- [ ] Mở PR phần cuối của module trước 22:00 — _Cả nhóm_

### Chủ Nhật 1/11 – Gộp & kiểm thử
- [ ] Merge PR cuối của Thứ Bảy (buổi sáng) — Trang + Trinh
- [ ] Chạy thử luồng khách: đăng ký → đặt sân → chuyển khoản → gửi yêu cầu — _Cả nhóm_
- [ ] Chạy thử luồng admin: duyệt / từ chối / hủy → khách thấy đúng trạng thái — _Cả nhóm_
- [ ] Sửa lỗi phát hiện khi chạy thử (PR sửa lỗi merge ngay trong ngày) — _Người phụ trách module_
- [ ] Chuẩn bị dữ liệu demo (tài khoản khách, admin, đơn mẫu) — Trang

### Thứ Hai 2/11 – Demo
- [ ] Tập demo 1 lượt buổi sáng (khách đặt sân → admin duyệt → khách thấy Đã duyệt) — _Cả nhóm_
- [ ] Demo — _Cả nhóm_

**TH2: Có đối **

> Sửa file này và đổi `[ ]` thành `[x]` khi xong, rồi commit. Hoặc dùng tab **Projects** trên GitHub để kéo thẻ.
> Mỗi ngày: mở PR trước 22:00, merge 22:00–24:00, sáng hôm sau pull main trước khi làm.
> Thanh toán: admin import sao kê .xlsx; đơn chuyển khoản khớp đúng tiền tự chuyển sang Đã duyệt; lệch tiền và thanh toán trực tiếp vẫn duyệt tay.
> Admin chia theo thư mục: Trinh `admin/account/`, `admin/venues/` · Công `admin/tournaments/` · Trang `admin/home/`, `admin/orders/`, `admin/reconcile/`, `admin/widgets/`. Mở màn của người khác thì gọi tên route, không import file của người kia.
> Hạn: 22:00 Thứ Bảy 31/10 chốt code · Thứ Hai 2/11 demo.

### Thứ Hai 26/10 – Nền tảng
- [x] Backend: API sân, tài khoản, giải, đặt sân, duyệt đơn — Trang
- [x] Server chạy trên Vercel — Trang
- [x] Service Flutter gọi API, khóa Firestore — Trang
- [x] Theme màu + font Montserrat — Trang (theme + font), Trinh (màu bổ sung)
- [x] UI mẫu đủ màn (chưa nối dữ liệu) — Trinh
- [x] API import sao kê + `PaymentService` — Trang
- [x] Địa chỉ thật + tọa độ + ảnh cho 12 sân — Trang

### Thứ Ba 27/10 – Họp, gộp nền & chia việc
- [ ] Họp chốt thanh toán và cách chia việc — _Cả nhóm_
- [ ] UI mẫu push lên `main`, tách màn admin vào đúng thư mục từng người — Trinh
- [ ] Khai báo tên route cho mọi màn (cả khách và admin) trong `app_routes.dart` — Trinh
- [ ] Cấu hình tài khoản nhận tiền (số tài khoản demo) trong `lib/core/api_config.dart` — Trang
- [ ] **Backend: đơn khớp đúng tiền khi import thì tự duyệt (`routes/payments.js`) — Trang**
- [ ] **Widget nhãn tiền dùng chung `lib/widgets/payment_badge.dart` — Trang**
- [ ] Mọi người `git pull`, tạo branch module của mình — _Cả nhóm_

### Thứ Tư 28/10 – Code ngày 1
- [ ] A: Đăng ký, Xác nhận OTP, Đăng nhập, Quên mật khẩu — Trinh
- [ ] B: Trang chủ (tìm, lọc môn), Chi tiết sân — Công
- [ ] C: Chọn lịch (ô đã kín, tính tiền), Biên lai thanh toán (tạo đơn khi bấm Tiếp tục), 
Thanh toán → tạo đơn khi bấm Tiếp tục → Mã QR hiện booking.code, booking.total → Tôi đã thanh toán” — Bảo
- [ ] D: Trang chủ admin, Đơn đặt (lọc), Chi tiết đơn (duyệt / từ chối / hủy) — Trang

### Thứ Năm 29/10 – Code ngày 2
- [ ] A: Tài khoản, Thông tin cơ bản, Đổi mật khẩu, Trợ giúp — Trinh
- [ ] B: Giải đấu, Chi tiết giải, Thông báo — Công
- [ ] C: Mã QR (**mã đơn làm nội dung chuyển khoản, có nút Sao chép**), Gửi yêu cầu, Đăng ký giải — Bảo
- [ ] **D: Màn Đối soát sao kê — Trang, “Chi tiết đơn hiện trạng thái tiền + nút Đánh dấu đã nhận tiền”**

### Thứ Sáu 30/10 – Code ngày 3
- [ ] A: Admin: Quản lý sân, Chi tiết sân, Thêm / sửa sân (tạm ngưng) — Trinh
- [ ] B: Bản đồ; Admin: Giải đấu, Chi tiết giải — Công
- [ ] C: Hoạt động của tôi, Biên lai (3 trạng thái đơn **+ trạng thái tiền bằng `PaymentBadge`**) — Bảo
- [ ] **D: Nhãn tiền ở Đơn đặt và Chi tiết đơn; bộ lọc Chưa nhận tiền; thẻ Đối soát ở Trang chủ admin — Trang**

### Thứ Bảy 31/10 – Hoàn thiện (22:00 chốt code)
- [ ] A: Admin: Tài khoản, Thông tin cơ bản, Đổi mật khẩu (dùng lại form bên khách); chặn chức năng cần đăng nhập; đăng nhập vào đúng app theo vai trò — Trinh
- [ ] B: Admin: Tạo giải; kéo xuống tải lại, trạng thái trống / lỗi cho các màn của mình — Công
- [ ] C: Trạng thái đang tải / lỗi / trống, kiểm tra tiền đặt cố định — Bảo
- [ ] D: Chạy thử import trên Vercel với đơn thật, hỗ trợ review PR của nhóm — Trang
- [ ] Mở PR phần cuối của module trước 22:00 — _Cả nhóm_

### Chủ Nhật 1/11 – Gộp & kiểm thử
- [ ] Merge PR cuối của Thứ Bảy (buổi sáng) — Trang + Trinh
- [ ] Chạy thử luồng khách: đăng ký → đặt sân → chuyển khoản → gửi yêu cầu — _Cả nhóm_
- [ ] **Chạy thử luồng đối soát: sửa sao kê theo mã đơn thật → import → đơn tự duyệt → khách thấy Đã duyệt và Đã nhận tiền — _Cả nhóm_**
- [ ] Chạy thử admin: duyệt tay đơn lệch tiền / thanh toán trực tiếp, từ chối / hủy, quản lý sân, tạo giải — _Cả nhóm_
- [ ] Sửa lỗi phát hiện khi chạy thử (PR sửa lỗi merge ngay trong ngày) — _Người phụ trách module_
- [ ] Chuẩn bị dữ liệu demo **+ file sao kê mẫu** — Trang

### Thứ Hai 2/11 – Demo
- [ ] Tập demo 1 lượt buổi sáng (khách đặt sân → **admin import sao kê → đơn tự duyệt** → khách thấy Đã duyệt) — _Cả nhóm_
- [ ] Demo / nộp bài với thầy — _Cả nhóm_

## LƯU Ý THỜI GIAN MN ĐƯA CODE LÊN GITHUB VÀ THỜI GIAN MỌI NGƯỜI LẤY VỀ NÀY QUAN TRỌNG NHA ##
### Mỗi ngày
- **Pull Request (PR):** báo cho nhóm là mình đã đẩy code lên GitHub và nhờ gộp vào code chung.
- **Merge:** gộp PR đó vào code chung của nhóm (nhánh `main`).
- **`git pull origin main`:** kéo code chung mới nhất từ GitHub về máy mình.

| Giờ | Việc |
| --- | --- |
| Trước **22:00** | Push và mở Pull Request cho phần đã chạy được (không cần xong cả module, cái nào làm được rồi cứ đẩy lên) |
| **22:00 – 24:00** | Xuân Trang kiểm thử và merge **lần lượt từng Pull Request** |
| Trước **6:00** sáng | Trang báo vào nhóm đã gộp xong, mọi người chạy `git pull origin main` rồi làm tiếp |

- PR (báo cho nhóm là mình đã đẩy code lên GitHub) mở sau 22:00 để sang tối hôm sau (trừ sửa lỗi gấp).
- Người duyệt và merge: **Xuân Trang**. PR của Trang do ....... duyệt. **Không tự merge PR của mình.**
- Thứ tự merge: phần dùng chung trước (`theme.dart`, `widgets`, `services`, `models`), rồi module ít phụ thuộc (Trinh, Công), sau đó Bảo, Trang.
- Merge **nhỏ và thường xuyên**, đừng dồn một PR khổng lồ vào ngày cuối.

### Biết khi nào có code mới

- Xem tin nhắn nhóm sau mỗi lần merge.
- Hoặc tự kiểm tra: `git fetch` rồi `git status`. Thấy `behind 'origin/main'` là có code mới.
- Cần chức năng người khác chưa merge: làm tạm bằng dữ liệu giả, có rồi thì thay vào. Không ngồi chờ.

### Mốc chốt

| Thời điểm | Mốc |
| --- | --- |
| **Thứ Năm 29/10, 22:00** | Hạn chót mở PR cho mọi chức năng chính |
| **Thứ Sáu 30/10, 23:00** | **Chốt code**: sau giờ này chỉ nhận sửa lỗi, không có PR thêm tính năng |
| **Thứ Bảy 31/10** | Không merge nữa, chỉ tập demo trên bản đã chốt |

## 4. Hướng dẫn GitHub cho từng người 
### Lần đầu
```
git clone https://github.com/trangnguyen2006/san-nha.git
cd san-nha
flutter pub get
```

### Bắt đầu module (một lần)
```
git checkout main
git pull
git checkout -b module-a-tai-khoan        # đặt tên theo module của mình
```

### Mỗi ngày
```
git checkout module-a-tai-khoan           # vào đúng branch của mình
git pull origin main                      # lấy code mới nhất của nhóm
# ... làm việc ...
git add .
git commit -m "A: man dang nhap goi AuthService"
git push -u origin module-a-tai-khoan     # lần sau chỉ cần: git push
```

### Gộp vào main
1. Lên GitHub, bấm **Compare & pull request** (hoặc tab **Pull requests → New**).
2. Chọn `base: main` ← `compare: branch của mình`, ghi ngắn đã làm gì.
3. Nhờ 1 bạn xem, chạy thử. Không tự bấm merge pull nếu chưa kiểm trang hoặc nhờ Trang bấm **Merge pull request**.
4. Merge xong, mọi người `git pull origin main` vào branch của mình sau 6h sáng

### Khi bị xung đột (conflict)
- VS Code tô 2 phần: **Current** (của mình) và **Incoming** (của người khác).
- Chọn **Accept Current / Incoming / Both** cho đúng, xóa hết dấu `<<<<<<<`, `=======`, `>>>>>>>`.
- `git add .` → `git commit` → `git push`.
- Không chắc thì hỏi người viết phần kia, **đừng xóa code của người khác**.

## 5. Quy tắc chung

- **Không push thẳng lên `main`.** Mọi thứ vào `main` qua Pull Request.
- **Không dùng `git push --force`.**
- **Không đẩy** `serviceAccountKey.json`, `.env` (đã chặn trong `.gitignore`).
- Chỉ sửa file của mình. File dùng chung (`main.dart`, `theme.dart`, `pubspec.yaml`, `services/`, `models/`): **báo người phụ trách**.
- Thêm thư viện: báo nhóm trước, thêm xong push ngay.
- Commit nhỏ, ghi rõ module ở đầu: `Trinh: ...`, `Công: ...`, `Bảo: ...`, `Trang: ...`, `BE: ...`.
- Push code backend lên `main` là **server Vercel cập nhật ngay**: chạy thử trên máy trước khi push.
- Cần hàm API mới: nhắn Trang, đừng tự gọi Firestore trong màn hình.
