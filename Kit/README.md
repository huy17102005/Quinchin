# Capy · Bộ chuyển động 8 hướng

**V2 · Chân ngắn và bè.** Mỗi bàn chân rộng 17 px khi đứng chính diện, hai đầu ngón tròn ló ra 7 px dưới bụng. Capy vẫn cao 95 px và giữ nguyên điểm tiếp đất.

Bản thử độc lập cho Vùng đất Quinchin. Đây là bé Capy nâu to với giọt nước mũi xanh, thứ 12 trong hồ sơ gia đình. Chỉ số trong danh sách bắt đầu từ 0 của Acc 1 là 11. Đừng thay Capy Móc Khóa hoặc Capy C2.

## Chơi thử

Mở project.godot bằng Godot 4.8 tiêu chuẩn và nhấn F5 khi nhập xong tài nguyên. Cảnh tự chạy qua ba trạng thái. Dùng phím mũi tên để chuyển sang điều khiển Capy, hai phím để đi chéo, giữ Shift để chạy. Thả phím để đứng nhìn theo hướng cuối. Nhấn Space để về bảng tám hướng.

## Gắn vào bản thử

Chép thư mục Capy vào gốc dự án để có res://Capy/Capy.tscn. Nếu muốn chuyển chỗ, dùng trình quản lý tệp Godot để cập nhật các phụ thuộc. Không thay thế project.godot chung. Không cần autoload hoặc plugin.

Gốc Node2D là điểm tiếp đất. Node cha quản lý vị trí, va chạm, vận tốc và AI. Capy chỉ điều khiển hình ảnh. Nếu đã có bóng bên ngoài, ẩn Shadow. HatAnchor là vị trí dự kiến gắn nón, không kèm trang phục. Đối chiếu điểm này trên bản đồ trước khi dùng nón thật.

```gdscript
extends CharacterBody2D

@onready var capy = $Capy

func _physics_process(_delta):
    var input = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
    var run = Input.is_key_pressed(KEY_SHIFT)
    velocity = input * (120.0 if run else 32.0)
    move_and_slide()
    capy.set_velocity(get_real_velocity(), run)
```

Ví dụ trên dùng tỉ lệ 1×. Nếu hình được phóng to theo hệ số riêng, chia vận tốc cho hệ số đó.

| Lời gọi | Tác dụng |
| --- | --- |
| drive(velocity, look) | Nhận vận tốc và hướng nhìn tùy chọn. Chạy từ 76 px/s, có thể thay run_threshold. Vận tốc bằng 0 thì đứng. |
| set_velocity(v, running) | Dùng khi game có trạng thái chạy riêng và biết vận tốc thực tế sau va chạm. |
| set_motion(direction, running, rate) | Chỉ định hướng và nhịp, mặc định rate bằng 1. |
| face(v) | Dừng và nhìn theo hướng v. |

Chọn một cách điều khiển trong mỗi bước. Hướng dùng tọa độ Godot, trục Y dương xuống dưới. Tư thế đổi hướng giữa lúc di chuyển giữ nguyên pha chân.

## Hình và chuyển động

Ba bảng PNG RGBA trong Capy, mỗi ô 96 × 112 px. Tâm chân (48, 100), lọc nearest. Từ trên xuống là s, se, e, ne, n, nw, w, sw. Khung chính diện đứng yên có phần nhìn thấy 71 × 95 px, so với 57 × 87 px của Lê. Tỉ lệ chốt khi thử chung trên bản đồ.

| Ảnh | Số khung mỗi hướng | Tốc độ gốc |
| --- | ---: | --- |
| idle.png | 1 | Tĩnh |
| walk.png | 12 | 12 fps, 32 px/s |
| run.png | 12 | 20 fps, 120 px/s |

Có 24 clip và 200 ô ảnh. Tên clip gồm trạng thái và hướng, ví dụ walk_se và run_nw. Giọt xanh theo lỗ mũi trái của Capy, thay đổi độ rộng theo góc nhìn và ẩn ở ba hướng quay lưng. Không có hành động tương tác hoặc trang phục.

Tạo hình dựa trên ba ảnh thú bông của người dùng. Năm lớp thân pixel tạo riêng theo mẫu. Chương trình dựng khớp tay, chân, giọt xanh và bảng ảnh có thể chạy lại bằng Node.js với pngjs 7 qua `node Source/frames.cjs`. Lệnh tạo lại ba ảnh và frames.tres. Chỉ cần Godot để chơi thử, không dùng ảnh gia đình gốc.

## Kiểm thử

Từ gốc bộ thử, với Godot 4.8 trên PATH, chạy lần lượt

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --quit-after 160 -s res://Tests/verify.gd
```

Cần đủ năm dòng PASS. Kiểm tra vùng ảnh, dáng chân chính diện và viền trong suốt, giọt xanh, drive và HatAnchor khi đứng, 64 trường hợp chuyển hướng và nhịp, 16 hoạt ảnh lặp cùng lúc, điều khiển và dừng. Chưa nghiệm thu cửa sổ thật, Windows, tay cầm hay bản tích hợp.
