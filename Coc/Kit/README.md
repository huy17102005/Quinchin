# Cóc · số 3 trong gia đình Quinchin

Dùng Godot 4.8 mở project.godot trong thư mục này, nhấn F5. Bản xem tự chạy đủ tám hướng. Dùng mũi tên để di chuyển, giữ Shift để chạy và Space để trở về chế độ tự động.

## Tích hợp

Chép thư mục Coc cạnh tệp hướng dẫn này vào gốc dự án Godot đích để có res://Coc/Coc.tscn. Giữ nguyên project.godot, bộ điều khiển và atlas gia đình. Trong [danh sách của Acc 1](https://github.com/huy17102005/Quinchin/blob/513c8a8da2da09568c874712a586f7f0f585960c/Game/features/M0-240/family/plush.gd), Cóc mang chỉ số 3. Kiểm tra tên nếu danh sách thay đổi.

Ví dụ cho Node2D quản lý di chuyển khi đã chọn Cóc.

```gdscript
const COC = preload("res://Coc/Coc.tscn")
var visual

func _ready():
    visual = COC.instantiate()
    add_child(visual)

func update_visual(velocity: Vector2, look := Vector2.ZERO):
    visual.drive(velocity, look)
```

Gọi update_visual sau khi tính vận tốc thực mỗi khung hình. Node cha xử lý di chuyển, AI và va chạm. Gốc là tâm bóng dưới chân. Cóc đi trên mặt đất, có HatAnchor bám đỉnh đầu. Ẩn Shadow nếu bản đồ đã vẽ bóng. Có thể dùng face(hướng) để nhìn khi đứng hoặc set_motion(hướng, chạy, nhịp) để chọn hoạt ảnh thủ công.

Cóc và Capy Móc Khóa cùng tỉ lệ 0,5×. Ở khung đầu khi đứng chính diện, Cóc cao 85 px và ngang 41 px, Capy Móc Khóa cao 77 px và ngang 64 px trước khi thu nhỏ. Giữ cùng tỉ lệ nếu thay cỡ trên bản đồ. Miệng mở cố định, trán và mõm liền nhau, mắt thêu dấu X, xích đung đưa sau đầu. Tư thế trong ảnh mẫu đã được chuyển từ ngồi sang đứng.

Mỗi ô 96 × 112 px, mốc đất (48,98), tám hàng s, se, e, ne, n, nw, w, sw. Mỗi hàng 12 khung. idle, walk, run lần lượt 6, 12 và 18 hình/giây.

## Kiểm thử

Từ đây chạy lần lượt với Godot 4.8 trên PATH.

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --quit-after 200 -s res://Tests/verify.gd
```

Cần bốn dòng PASS và không có lỗi script. Bộ thử kiểm tra 288 vùng ảnh, khe miệng theo hướng, đế chân, tỉ lệ, 64 lượt đổi hướng, 24 hoạt ảnh lặp và di chuyển rồi dừng. Bản thử chưa tích hợp vào game chính.
