# san_nha
# Sân Nhà – Hướng dẫn làm việc nhóm & tiến độ

Hạn chót: **Thứ Bảy 31/10/2026**.
Server chung: `https://san-nha-red.vercel.app` · Cách cài đặt và chạy: xem `README.md`.

## 1. Phân công

| Vai trò | Người | Thư mục / file phụ trách |
| --- | --- | --- |
| Backend + dữ liệu | Xuân Trang | `backend/`, `lib/services/`, `lib/models/`, `lib/core/api_config.dart`, lib/core/booking_rules.dart, lib/core/dates.dart |
| UI mẫu + theme | Trinh | `lib/core/theme.dart`, `lib/widgets/`, `lib/main.dart`, điều hướng:  lib/core/app_routes.dart, lib/screens/user/user_shell.dart, lib/screens/admin/admin_shell.dart; lib/core/formatters.dart; lib/mock/mock_data.dart (dữ liệu giả, xoá dần khi nối service) | 
| Module A – Tài khoản | Trinh | `lib/screens/auth/`, `lib/screens/user/account/` |
| Module B – Xem sân & giải | Công | `lib/screens/user/home/ (bao gồm cả màn thông báo)`, `map/`, `venue/`, `tournament/` |
| Module C – Đặt sân & thanh toán | Bảo | `lib/screens/user/booking/`, `payment/`, `activity/` |
| Module D – Admin | Trang | `lib/screens/admin/, admin/widgets/; trừ admin_shell.dart là điều hướng của Trinh` |

> Tên thư mục màn hình chỉnh theo code UI thật. Nguyên tắc: **mỗi người chỉ sửa thư mục của mình**.
> Các file dùng chung (theme.dart, widgets/, formatters.dart, app_routes.dart, mock_data.dart, main.dart): chỉ dùng, không tự sửa. Cần đổi thì nhắn Trinh.
>	Mỗi màn có ghi TODO(tên): mở tab Problems trong VS Code để thấy chỗ mình cần nối service.


## 2. Nội dung từng module

| Module | Màn hình | Gọi service |
| --- | --- | --- |
| Trinh – Tài khoản | Đăng ký, Đăng nhập, Quên mật khẩu, Tài khoản, Thông tin cơ bản, Đổi mật khẩu, Trợ giúp | `AuthService`, `UserService` |
| Công – Xem sân & giải | Trang chủ (tìm, lọc môn), Bản đồ, Chi tiết sân (thông tin + bảng giá), Giải đấu, Chi tiết giải | `VenueService`, `TournamentService` |
| Bảo – Đặt sân & thanh toán | Chọn lịch (vãng lai / cố định), Biên lai thanh toán, Mã QR, Gửi yêu cầu, Đăng ký giải, Hoạt động của tôi, Biên lai | `BookingService` (`getTaken`, `quote`, `createCourtBooking`, `registerTournament`, `getMine`) |
| Trang – Admin | Trang chủ admin, Đơn đặt (lọc), Chi tiết đơn (duyệt / từ chối / hủy), Quản lý sân (thêm, sửa, tạm ngưng), Giải đấu, Tạo giải, Đối soát sao kê | `BookingService`, `VenueService`, `TournamentService`, `PaymentService` |

Mỗi màn đạt khi: lấy dữ liệu thật qua service · có đủ trạng thái đang tải / lỗi / trống · lỗi hiện `e.message` · bấm nút xong tải lại dữ liệu · màu chữ lấy từ `theme.dart`.

## 3. Tiến độ (tick khi xong)

> Sửa file này và đổi `[ ]` thành `[x]` khi xong, rồi commit. Hoặc dùng tab **Projects** trên GitHub để kéo thẻ.
> “Mỗi ngày: mở PR trước 22:00, merge 22:00–24:00, sáng hôm sau pull main trước khi làm.”

### Thứ Hai 26/10 – Nền tảng
- [x] Backend: API sân, tài khoản, giải, đặt sân, duyệt đơn — Trang
- [x] Server chạy trên Vercel — Trang
- [x] Service Flutter gọi API, khóa Firestore — Trang
- [X] Theme màu + font Montserrat — Trang đã có theme + font,Trinh thêm màu bổ sung (phần problem visual code có kêu), các chi tiết nhỏ thì dùng màu gì trong pallet
- [X] UI mẫu đủ màn (chưa nối dữ liệu) — Trinh, không tính thanh toán
- [X] API import sao kê + `PaymentService` — Trang, còn thiếu 1 status thanh toán
- [X] Địa chỉ thật + tọa độ cho 12 sân, ảnh sân — Trang, còn ảnh sân

### Thứ Ba 27/10 – Gộp nền & chia việc
- [ ] UI mẫu push lên `main` — Trinh
- [ ] Mọi người `git pull`, tạo branch module của mình — _Cả nhóm_
- [ ] A: Đăng ký, Đăng nhập — Trinh
- [ ] B: Trang chủ, Chi tiết sân — Công
- [ ] C: Chọn lịch (hiện ô đã kín, tính tiền) — Bảo
- [ ] D: Đơn đặt, Chi tiết đơn (duyệt / từ chối / hủy) — Trang

### Thứ Tư 28/10 – Làm module
- [ ] A: Tài khoản, Thông tin cơ bản, Đổi mật khẩu — Trinh
- [ ] B: Giải đấu, Chi tiết giải, Bản đồ — Công
- [ ] C: Thanh toán, Mã QR, Gửi yêu cầu, Đăng ký giải — Bảo
- [ ] D: Quản lý sân (thêm, sửa, tạm ngưng) — Trang

### Thứ Năm 29/10 – Hoàn thiện module, mở Pull Request
- [ ] A: Chặn chức năng cần đăng nhập, quay lại đúng màn sau khi đăng nhập — Trinh
- [ ] B: Kéo xuống tải lại, trạng thái trống / lỗi — Công
- [ ] C: Hoạt động của tôi, Biên lai (3 trạng thái đơn) — Bảo
- [ ] D: Giải đấu, Tạo giải, Đối soát sao kê — Trang
- [ ] Mỗi module mở Pull Request — Cả nhóm

### Thứ Sáu 30/10 – Gộp & kiểm thử
- [ ] Chạy thử trọn luồng khách: đăng ký → đặt sân → chuyển khoản — _Cả nhóm_
- [ ] Chạy thử trọn luồng admin: đối soát → duyệt → khách thấy Đã duyệt — _Cả nhóm_
- [ ] Sửa lỗi phát hiện khi chạy thử — _Người phụ trách module_
- [ ] Bộ Postman export vào `backend/postman/` — Trang

### Thứ Bảy 31/10 – Demo
- [ ] Chuẩn bị dữ liệu demo + file sao kê mẫu — Trang
- [ ] Tập demo 1 lượt (khách → admin → đối soát) — _Cả nhóm_
- [ ] Nộp bài / demo với thầy — _Cả nhóm_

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
