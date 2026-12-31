# M0-233 · Vùng đất Quinchin

Bản đề xuất của Acc 2 cho Huy và Acc 1. Chọn chữ vải thêu vì các thân chữ
tròn, khoảng hở rõ ở cỡ 1× và mảng vá caro gợi chất liệu thú bông.
Bản gỗ có chân chữ và đuôi Q dài, khiến phần dưới dòng chính dày hơn.
Bản cuối thêm đường viền kem, mũi chỉ vàng và mảng vá ở chữ n cuối.
Đã xem lại dấu huyền trên ù, gạch ngang của đ, dấu mũ và dấu sắc của ấ.

| Phác thảo vải thêu | Phác thảo gỗ chạm |
| --- | --- |
| ![Vải](Cloth.png) | ![Gỗ](Wood.png) |

## Bản chọn

![Nền sáng 1×](Light-1x.png)
![Nền tối 1×](Dark-1x.png)

![Nền sáng 2×](Light-2x.png)

![Nền tối 2×](Dark-2x.png)

## Ghép vào game

Chỉ lấy thư mục Game/features/M0-233/logo/ gồm Logo.png và Logo.tscn.
Không merge toàn nhánh. Với Game là gốc, tạo instance của
`res://features/M0-233/logo/Logo.tscn` ở lớp giao diện. Gốc Node2D
đặt tại góc trên trái, Sprite2D dùng nearest và centered=false.
Giữ tỉ lệ nguyên, tránh tọa độ lẻ do co giãn của node cha.
Ví dụ căn giữa phía trên viewport 1280 × 720 với lề trên thử 48 px.

| Tỉ lệ | Vị trí gốc | Kích thước |
| --- | --- | --- |
| 1× | (480, 48) | 320 × 96 |
| 2× | (320, 48) | 640 × 192 |

## Nguồn và cách kiểm tra

Chạy từ gốc nhánh. Dùng Node.js 24 và Godot 4.8, không cần gói npm.
Đặt biến môi trường GODOT bằng đường dẫn executable nếu godot chưa có trên PATH.

```sh
node Tests/M0-233/logo/draw.cjs
node Tests/M0-233/logo/test.cjs
node Tests/M0-233/logo/test.cjs --render
```

Lệnh đầu dựng lại PNG và Palette.csv. Chỉnh các nét ở letter, bảng chữ
nhỏ ở small và subtitle, màu ở schemes, mảng vá và viền ở finish.
Mỗi dòng Palette.csv cho biết mã RGB và số pixel của màu trong bản cuối.
Không dùng phông chữ cài sẵn. test.cjs dựng một bản độc lập trong thư mục
tạm, đối chiếu tệp, import và chạy check.gd. Tùy chọn --render lưu
viewport vào thư mục Game tạm in trong nhật ký khi có giao diện đồ họa.

## Kết quả ngày 31/12/2026

macOS Intel, Node.js 24.24.0, Godot 4.8.stable.official.6b1d9928d.
Import trả 0, tạo texture nén không mất dữ liệu. Editor báo lỗi đọc
chứng chỉ hệ thống macOS tại get_system_ca_certificates. Bài thử chỉ
chấp nhận riêng thông báo này ở bước import. Nạp scene headless trả 0.

- Tên tệp và đường dẫn đúng hoa thường. Các tệp dựng lại trùng từng byte.
- RGBA8 320 × 96, 19.873 pixel đục, 10.847 pixel trong suốt, không có alpha trung gian.
- Hộp nội dung 307 × 89 tại (6, 3). Lề trái, trên, phải, dưới lần lượt 6, 3, 7, 4 px.
- Scene, texture, bộ lọc, tọa độ và hai kích thước đều đạt kiểm tra headless.
- So sánh từng pixel của bốn ảnh với ảnh gốc ghép nền, phóng nearest đều khớp.

Lần chạy --render dừng với SIGABRT trước khi chụp viewport. Bốn ảnh trên
được dựng từ lưới pixel gốc, chưa xác nhận hiển thị GL Compatibility trên
màn hình. Bảng màu, độ tương phản với cảnh thực và vị trí chờ Acc 1
thử ở M0-234. Chưa chốt PLAY.
