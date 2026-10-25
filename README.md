# san_nha

# SAN-NHA-APP — KẾ HOẠCH HỌP NHÓM

**Ngày họp:** 25/10/2026  
**Mục tiêu:** Chốt chức năng cần làm, phân chia module và thống nhất kế hoạch hoàn thành MVP trong một tuần.

## 1. Agenda cuộc họp hôm nay

| Nội dung | Kết quả cần đạt (Outcome) |
|---|---|
| Xem lại UI tham khảo | Thống nhất danh sách màn hình cần có và luồng sử dụng |
| Chốt phạm vi MVP | Xác định chức năng bắt buộc và chức năng để sau |
| Xác định dữ liệu và công nghệ | Thống nhất thông tin cần lưu, phương án database, cách đăng nhập và API dự kiến |
| Chia module và giao việc | Mỗi người có module, thư mục phụ trách, branch và deadline |
| Chốt lịch triển khai và GitHub | Thống nhất mốc hoàn thành, kiểm thử và tích hợp code |

## 2. Phân chia module dự kiến

Hoành thành| Thành viên | Module phụ trách | Kết quả cần bàn giao | Deadline |
|---|---|---|---|
| Trưởng nhóm | Nền tảng ứng dụng, điều hướng, tích hợp và review code | Các module được tích hợp, ứng dụng chạy ổn định | 31/10 |
| Thành viên 2 | Danh sách sân, tìm kiếm, lọc, chi tiết và quản lý sân | Các màn hình sân hoạt động theo yêu cầu | 30/10 |
| Thành viên 3 | Đặt sân, lịch đặt, hủy đơn và giao diện quản lý đơn | Hoàn thành luồng đặt sân chính | 30/10 |
| Thành viên 4 | Backend Node.js/Express, database và API | API hoạt động, dữ liệu được lưu và truy xuất | 31/10 |

*Phân công và deadline sẽ được xác nhận lại sau khi nhóm xem UI và đánh giá khối lượng công việc.*

## 3. Lịch triển khai trong tuần

| Ngày | Công việc chính | Outcome |
|---|---|---|
| 25/10 | Họp, chốt MVP, dữ liệu, kiến trúc và phân công | Có kế hoạch chung và nhiệm vụ cụ thể |
| 26/10 | Dựng UI bằng dữ liệu mẫu, thiết lập backend và database | Các thành viên bắt đầu code song song |
| 27–28/10 | Hoàn thiện từng module và API ưu tiên | Các phần chức năng chạy được độc lập |
| 29–30/10 | Kết nối API, tích hợp và kiểm thử luồng đặt sân | User và Admin thực hiện được các chức năng chính |
| 31/10 | Sửa lỗi, ổn định ứng dụng và chuẩn bị demo | Có phiên bản hoàn chỉnh để trình diễn |
| 01/11 | Dự kiến demo cuối cùng, nếu đúng hạn nộp | Bản demo sẵn sàng |

## 4. Kết quả bắt buộc sau cuộc họp

- [ ] Danh sách màn hình và chức năng MVP đã thống nhất.
- [ ] Phạm vi chức năng ưu tiên và chức năng để sau đã rõ.
- [ ] Đã quyết định phương án xác thực và cơ sở dữ liệu.
- [ ] Đã xác định dữ liệu cần lưu và API ưu tiên cần xây dựng.
- [ ] Mỗi thành viên có module, branch, đầu việc và deadline.
- [ ] Đã thống nhất quy trình tạo Pull Request, review và merge vào `main`.
- [ ] Mỗi người biết việc đầu tiên cần bắt đầu vào ngày 26/10.

## 5. Quy ước làm việc

- Mỗi người làm trên branch riêng, không code trực tiếp trên `main`.
- Frontend có thể dùng dữ liệu mẫu trong khi backend phát triển API.
- Backend và frontend thống nhất cấu trúc dữ liệu trước khi kết nối.
- Tích hợp code từng phần từ ngày 27–28/10, không chờ đến cuối tuần.
- Ưu tiên hoàn thành luồng **xem sân → chọn giờ → đặt sân → xem lịch đặt** trước các chức năng nâng cao.
