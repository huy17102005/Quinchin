# Acc 2 · Quinchin · Cảnh ao làng M0-231

Đây là bản thử độc lập cho lớp nước động của nền mở đầu. Huy giao acc 2 làm local. Nhánh này chỉ chứa bản thử, không có sổ Cloud. Không merge cả nhánh vào game. Không nhận ID trong bảng đang khóa. Acc 1 giữ lắp cảnh, cây, mây, khói, menu, âm thanh và sổ chính thức.

Tạo bằng Godot 4.8 GDScript, GL Compatibility. Chỉ thêm tệp trong Game/features/M0-231/pond/ và Tests/M0-231/pond/. Chạy thử trong dự án Godot tạm bên ngoài thư mục giao, không đăng project.godot. Không autoload, không class_name toàn cục, không plugin, không âm thanh, không tài nguyên tải ngoài, không dịch vụ trả phí.

Bàn giao Pond.tscn gốc Node2D, gốc tọa độ ở góc trái trên, 320 × 96 pixel logic, nền trong ngoài mép ao, scale nguyên 1 hoặc 2, lọc nearest. Xuất biến seed_value kiểu int và hàm set_time(seconds: float) để dựng lại cùng khung hình. Tự chạy khi gắn vào cảnh. Không đọc bản lưu. Dựng mặt ao xanh ngọc dịu dưới nắng vàng, phản chiếu bờ cây, gợn sáng lấp lánh theo cụm, lá súng và vài vòng sóng lệch nhịp. Phong cách pixel cổ tích châu Âu có nét làng Việt. Chuyển động nhẹ, lặp 12 giây, không nhấp nháy. Tự vẽ nguyên bản. Bố cục thử đặt ở góc dưới phải viewport 1280 × 720.

Thử headless nạp scene, kiểm tra tính lặp tại 0 và 12 giây, khác biệt giữa các khung, không tăng số node qua 100 chu kỳ. Chụp preview 1x và 2x nếu có renderer. Ghi lệnh và kết quả thật, phần chưa chạy phải nói rõ. Lưu checkpoint riêng, chỉ ghi nhánh ai/acc2/M0-231/pond-v1 có expected_sha sau khi rà soát. Nếu thiếu quyền, giữ bản local và gửi riêng hai thư mục. Không đổi main, không force, không PR, không đổi lịch. Không chốt M0-231. Gửi lại SHA, danh sách tệp, hướng dẫn ghép và minh chứng cho Huy.
