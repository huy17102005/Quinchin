# Quinchin • Nhân vật bông v1

Bản thử mỹ thuật cho 13 mẫu. Không có ảnh gốc. Không coi là đã duyệt M0-240 hoặc M3, không thay thế 240 quyết định. Dùng trong cảnh thử tách biệt trước khi chốt tạo hình. Tỷ lệ và bảng màu có thể chỉnh.

Chỉ lấy Game/features/M0-240/family và Tests/M0-240/family. Không merge cả nhánh. Trong một dự án có Game là gốc, import bằng Godot 4.8 rồi nạp res://features/M0-240/family/Plush.tscn. Gốc Node2D ở điểm tiếp đất. Gán member từ 0 đến 12 trước add_child hoặc gọi show_member(index) sau khi thêm. Danh sách tên trong plush.gd theo thứ tự hồ sơ gốc. Dùng scale nguyên và lọc nearest. Mỗi bước gọi drive(velocity, look) với hướng nhìn tùy chọn. Node cha quản lý vị trí và va chạm. HatAnchor là điểm đặt nón trang trí duy nhất. Chưa gắn AI, hội thoại hay dữ liệu lưu.

Chupachup và Gấu Chuối lơ lửng. Chupachup có đuôi, không có chân. Hai Thỏ dùng mẫu mặt chung và tỷ lệ khác nhau. Chưa có xác nhận cuối về tỷ lệ. Hình thêu bụng Chupachup được cách điệu vì kích thước pixel.

Atlas PNG RGBA gồm 13 nhóm 4 hàng theo hướng xuống, phải, lên, trái. Mỗi ô 64 × 64. Cột 0 và 1 dành cho đứng yên hoặc chớp mắt, các cột 2–9 là tám nhịp di chuyển. Một số dáng có pha trùng nhau. Để dựng lại chạy node Tests/M0-240/family/draw.cjs tại gốc kho. Không phụ thuộc npm. Để thử chạy godot --headless --path Game --import rồi godot --headless --path Game --script ../Tests/M0-240/family/check.gd hoặc dùng đường dẫn tuyệt đối của check.gd. Chạy lại trong môi trường tích hợp. Không tự ghi PLAY.
