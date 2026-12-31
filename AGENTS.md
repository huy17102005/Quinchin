# Vùng đất Quinchin

Làm việc theo phương án B. Huy duyệt từng mốc. Tôn trọng yêu cầu dừng mới nhất kể cả khi còn lịch. Không tự mở mốc, khởi động lại việc Huy đã dừng, thay đổi 240 quyết định, tiết lộ lễ hội hoặc chốt thử nghiệm máy thật thay người chơi.

## Bắt đầu phiên

1. Đọc PROGRESS.md, RESUME.json, Docs/P0.md và chạy `python -B Tools/qc.py status`. Đối chiếu Git và việc dở trước khi sửa. Chỉ dùng kho cục bộ .p0/history.git với cây làm việc ở gốc. Không sử dụng .git trống, không push, không reset hay xóa thay đổi ngoài nhiệm vụ.
2. Nếu bị gọi theo lịch, phải có bằng chứng hạn mức trong gói, khóa chi ngoài gói ở cấp tài khoản, Goal không bận và lệnh `probe` trả READY. Gọi `claim --scheduled` ngay trước khi bắt đầu. Không chuyển sang chế độ thủ công để vượt điều kiện. Dừng khi thiếu dữ liệu. Không mua credit, dùng API tính tiền, dịch vụ trả phí hay tự chuyển tài khoản.
3. Ưu tiên khôi phục giao dịch dở. Kiểm tra tệp .p0/pending.json nếu có. Chỉ dùng `finish` sau khi kiểm tra nội dung. Đối chiếu mã và minh chứng trước khi chạy lại bất kỳ lệnh dở nào.
4. Chỉ một phiên viết. Sau khi nhận việc, đọc yêu cầu ứng với ID trong TASKS.json và Quinchin_240.md. Ghi bước kế bằng `note` trước rủi ro và ít nhất mỗi 15 phút. Nếu khóa hết hạn, ngừng sửa và kiểm tra lại. Trước thay đổi lớn lưu checkpoint có danh sách tệp rõ ràng.
5. Gắn bài kiểm thử từng việc. Không miễn kiểm thử, hạ tiêu chí, viết kết quả giả hoặc tự duyệt. Khi thất bại ba lần, ghi lỗi rồi chỉ nhận việc độc lập. Mỗi mốc cần bản chạy, ảnh, báo cáo và xác nhận của Huy trước mốc sau. Báo cáo ngắn bằng tiếng Việt.
