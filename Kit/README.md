# Lê · Bộ chuyển động 8 hướng cho Quinchin

Bản thử riêng cho Godot 4.8 tiêu chuẩn, dùng GDScript và GL Compatibility.
Bé Lê giữ hình quả lê, lá xanh, mắt cười, má hồng, tay chân nâu và lưng trơn.
Mẫu dựa trên ảnh thú bông do người dùng cung cấp và thiết kế bốn góc đã duyệt.
Thân pixel được dựng từ lớp hình tạo riêng theo mẫu. Lá, cuống và chuyển động tay chân được dựng bằng mã.
Các hướng bên trái dùng hình phản chiếu. Không kèm ảnh gia đình, dữ liệu lưu, âm thanh hay plugin.

## Xem thử

Giải nén, mở project.godot trong Godot 4.8, đợi nhập tài nguyên rồi nhấn F5.
Cảnh sẽ lần lượt cho xem cả tám hướng khi đứng, đi và chạy.

- Mũi tên để điều khiển một bé Lê. Dùng hai phím để đi chéo.
- Giữ Shift để chạy. Thả phím để đứng và giữ hướng vừa nhìn.
- Nhấn Space để quay lại bảng tám hướng.

Cảnh thử có nền đồng cỏ. Phần chạy quanh ao là GIF minh họa riêng, dùng ảnh động từ mô-đun ao của Quinchin. Gói nhân vật không phụ thuộc mô-đun ao.

## Tích hợp khi có nhánh được giao

Chỉ chép thư mục Le vào gốc dự án đích để có res://Le/Le.tscn.
Không thay project.godot của game. Giữ đường dẫn này hoặc chuyển bằng trình quản lý tệp của Godot để cập nhật phụ thuộc.
Đặt Le làm node con hiển thị của đối tượng di chuyển. Node cha quản lý vị trí, va chạm, hành vi và đồng bộ. Không áp dụng dịch chuyển lần hai.
Điểm gốc là mặt đất giữa hai chân. Shadow tách riêng, có thể ẩn nếu game đã có bóng.
Mẫu không tự đọc phím hoặc ghi dữ liệu. Không khai báo class_name, autoload hay InputMap.

```gdscript
extends CharacterBody2D

@onready var le = $Le

func _physics_process(_delta):
    var input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var run = Input.is_key_pressed(KEY_SHIFT)
    velocity = input * (120.0 if run else 32.0)
    move_and_slide()
    le.set_velocity(get_real_velocity(), run)
```

Ví dụ dùng tỉ lệ 1×. Nếu chỉ phóng to node hình, chia vận tốc cho tỉ lệ trước khi gọi set_velocity.
Có thể gọi set_motion(hướng, chạy, nhịp) thay thế. Nhịp 1.0 là tốc độ gốc, không cần tự tăng frame.
face(Vector2.LEFT) đặt hướng đứng nhìn trái. Khi đổi hướng giữa hai bước, khung và tiến độ trong khung được giữ lại.
Kích thước là lựa chọn cho bản thử. Tỉ lệ cuối cùng cần đối chiếu bản đồ và nhân vật chính khi tích hợp.

## Tài nguyên

Ba ảnh RGBA. Mỗi ô 96 × 112 px, gốc chân (48, 100). Dùng nearest, không mipmap.
Từ trên xuống là s, se, e, ne, n, nw, w, sw. Trục Y dương đi xuống.
Tên clip ghép trạng thái với hướng, ví dụ walk_se hoặc run_nw.

| Ảnh | Khung mỗi hướng | Tốc độ | Vòng |
| --- | ---: | ---: | ---: |
| idle.png | 1 | Tĩnh | Giữ hướng |
| walk.png | 12 | 12 fps | 1 giây |
| run.png | 12 | 20 fps | 0,6 giây |

24 clip, 200 ô ảnh. Không có đường chỉ ở lưng, nón, trang phục hay động tác tương tác.
Le/frames.tres chứa các vùng AtlasTexture. Le/Le.gd điều khiển AnimatedSprite2D trong Le/Le.tscn.
Source lưu năm thân, lá, cuống và mã tạo lại ba ảnh cùng frames.tres. Không cần Node.js khi chơi.
Nếu sửa bộ tạo, dùng Node.js và pngjs 7 rồi chạy `node Source/frames.cjs` từ gốc.
Sao lưu trước khi chạy vì lệnh này tạo lại các bảng ảnh và tài nguyên khung hình.

## Kiểm tra

Từ gốc đã giải nén, dùng Godot 4.8 chuẩn có hỗ trợ GDScript assert.

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --quit-after 150 -s res://Tests/verify.gd
```

Cần đủ bốn dòng PASS. Kiểm tra 200 vùng và mép trong suốt, 64 thay đổi hướng khi đổi dáng đi,
16 hoạt ảnh động chạy hết và lặp, thử điều khiển và dừng trong Demo.
Kết quả thử thuộc Godot headless trên macOS. Chưa nghiệm thu cửa sổ thật, Windows, tay cầm hoặc bản tích hợp.
