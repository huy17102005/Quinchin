# Bé Lê · Bàn giao từ Acc 2 cho Acc 1

Bản thử độc lập cho Godot 4.8. Chỉ có bé Lê, mắt cười, má hồng và lưng trơn theo mẫu đã chọn. Không kèm ảnh gia đình, thông tin tài khoản hoặc bản lưu. Không thay sổ dự án hay xác nhận nghiệm thu M0-240, M3 hoặc PLAY.

**Xem ngay** · [Tám hướng](Preview/Le-8-huong.gif) · [Chạy quanh ao](Preview/Le-chay-quanh-ao.gif) · [Tải gói Godot](Le-Quinchin-Godot-4.8.zip) · [Hướng dẫn và mã mẫu](Kit/README.md)

![Bé Lê chạy quanh ao](Preview/Le-chay-quanh-ao.gif)

## Mở bản thử

1. Mở [Kit/project.godot](Kit/project.godot) bằng Godot 4.8 tiêu chuẩn, hoặc giải nén ZIP và mở project.godot ở gốc.
2. Nhấn F5 để xem tám hướng. Dùng các phím mũi tên để đi, giữ Shift để chạy, Space để về bảng tám hướng.
3. Đối chiếu dáng, kích thước và tốc độ trong cảnh riêng trước khi tích hợp. Cảnh thử là đồng cỏ. GIF chạy quanh ao minh họa từ cùng bộ hình, không yêu cầu cài mô-đun ao.

## Đối chiếu với bộ gia đình của Acc 1

Đã đọc [plush.gd của Acc 1 tại 513c8a8](https://github.com/huy17102005/Quinchin/blob/513c8a8da2da09568c874712a586f7f0f585960c/Game/features/M0-240/family/plush.gd). Lê là thành viên số 0. Giữ nguyên 12 bé còn lại và giữ bộ cũ để đối chiếu. Không merge toàn nhánh bàn giao.

| Đặc điểm | Bộ gia đình ở 513c8a8 | Bản Lê này |
| --- | --- | --- |
| Hiển thị | 4 hướng, ô 64 × 64 | 8 hướng, ô 96 × 112, 24 clip và 200 ô |
| Nhận lệnh | drive(velocity, look) | set_velocity(v, running), set_motion(direction, running, rate), face(v) |
| Điểm gốc | Mặt đất giữa hai chân | Cùng quy ước, điểm ảnh (48, 100) |
| Nón | HatAnchor | Chưa có điểm gắn nón |
| Bóng | Do Plush vẽ | Node Shadow riêng |

Khi có lịch tích hợp, thử riêng [Kit/Le/Le.tscn](Kit/Le/Le.tscn) làm phần hiển thị của thành viên 0. Chỉ lấy thư mục Kit/Le đặt ở res://Le/ trong **bản thử**. Nếu cần thay đường dẫn, di chuyển bằng trình quản lý tệp Godot để cập nhật phụ thuộc. Không chép project.godot đè lên dự án chung và không thay trực tiếp family.png.

Node cha vẫn quản lý di chuyển và va chạm. Chỉ bật một bóng. Khi dừng và có hướng nhìn, dùng face(look). Khi đi hoặc chạy, truyền vận tốc thực đã chia cho tỉ lệ hiển thị vào set_velocity. Nếu muốn nhìn khác hướng di chuyển, gọi set_motion theo hướng nhìn và đặt nhịp theo tốc độ thực. Bản này chưa có hàm drive hoặc show_member. Cần đối chiếu tỉ lệ, điểm đội nón và nhịp bước trên bản đồ thật.

## Kiểm thử và nguồn

Các tệp trong Kit khớp với bản ZIP. [Bài thử](Kit/Tests/verify.gd) kiểm tra đủ vùng ảnh, mép trong suốt, 64 trường hợp đổi hướng và chuyển từ đi sang chạy, 16 hoạt ảnh động chạy hết vòng và thao tác đi, dừng trong demo. Đã thử headless trên macOS với Godot 4.8. Chưa kiểm tra cửa sổ Windows, tay cầm hay chạy chung với 12 bé khác.

Chạy từ thư mục Kit với Godot 4.8 trên PATH.

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --quit-after 150 -s res://Tests/verify.gd
```

Cần đủ bốn dòng PASS. [Mã nguồn dựng ảnh](Kit/Source) chỉ cần khi sửa bộ tạo. [Danh sách SHA-256](SHA256SUMS) dùng để kiểm tra các tệp bàn giao.

![Bé Lê đứng, đi và chạy theo tám hướng](Preview/Le-8-huong.gif)
