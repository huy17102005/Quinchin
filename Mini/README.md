# Hai bé Capy mini · Bàn giao Acc 1

[Tải gói Godot 4.8](CapyMini-Godot-4.8.zip) · [Hướng dẫn và mã ví dụ](Kit/README.md) · [Thư mục để tích hợp](Kit/MiniCapy)

Chỉ cần chép Kit/MiniCapy vào gốc dự án Godot đích. Giữ nguyên bộ điều khiển, cấu hình và atlas gia đình. Không gộp cả nhánh vào game.

### Capy C2 · số 12

![Capy C2](Preview/CapyC2.png)

### Capy Móc Khóa · số 10

![Capy Móc Khóa](Preview/CapyMocKhoa.png)

## Tạo lại bảng ảnh

Thư mục Source chứa hai bộ tạo chuyển động, ảnh tạo hình và trình tạo SpriteFrames. Dùng Node.js với pngjs 7, chạy `node Source/build.cjs` từ thư mục Mini trong bản sao làm việc. Lệnh ghi lại ba PNG và frames.tres của mỗi bé trong Kit/MiniCapy. Godot dùng ngay các tài nguyên đã kết xuất, không cần cài Node để chơi thử.

Bản thử Godot và kiểm thử có sẵn trong Kit. Mã dựng hình nằm riêng trên nhánh. [Xem mã dựng hình](Source) · [Xem kiểm thử](Kit/Tests/verify.gd)
