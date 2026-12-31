# Dudu · số 7 trong gia đình Quinchin

Dùng Godot 4.8 mở project.godot trong thư mục này, nhấn F5. Bản xem tự chạy đủ tám hướng. Dùng mũi tên để di chuyển, giữ Shift để chạy và Space để trở về chế độ tự động.

## Tích hợp

Chép thư mục Dudu cạnh tệp hướng dẫn này vào gốc dự án Godot đích để có res://Dudu/Dudu.tscn. Giữ nguyên project.godot, bộ điều khiển và atlas gia đình. Trong [danh sách của Acc 1](https://github.com/huy17102005/Quinchin/blob/513c8a8da2da09568c874712a586f7f0f585960c/Game/features/M0-240/family/plush.gd), Dudu mang chỉ số 7. Kiểm tra tên nếu danh sách thay đổi.

Ví dụ cho Node2D quản lý di chuyển khi đã chọn Dudu.

```gdscript
const DUDU = preload("res://Dudu/Dudu.tscn")
var visual

func _ready():
    visual = DUDU.instantiate()
    add_child(visual)

func update_visual(velocity: Vector2, look := Vector2.ZERO):
    visual.drive(velocity, look)
```

Gọi update_visual sau khi tính vận tốc thực mỗi khung hình. Node cha xử lý di chuyển, AI và va chạm. Gốc là tâm bóng dưới chân. Dudu đi trên mặt đất, có HatAnchor bám đỉnh đầu. Ẩn Shadow nếu bản đồ đã vẽ bóng. Có thể dùng face(hướng) để nhìn khi đứng hoặc set_motion(hướng, chạy, nhịp) để chọn hoạt ảnh thủ công.

Dudu đứng chính diện rộng 41 px và cao 56 px ở khung đầu. Dưa Hấu cao 51 px. Hai cảnh dùng cùng tỉ lệ 1× và cùng mốc mặt đất. Dudu thường mỉm cười khép miệng. Khi đứng yên, bé cười mở miệng trong hai khung 4 và 5 tính từ 0. Hai chấm mày xanh nhạt nằm phía trên đôi mắt xanh đậm. Chóp đuôi màu kem đung đưa theo bước chân.

Mỗi ô 96 × 112 px, mốc đất (48,100), tám hàng s, se, e, ne, n, nw, w, sw. Mỗi hàng 12 khung. idle, walk, run lần lượt 6, 12 và 18 hình/giây.

## Kiểm thử

Từ đây chạy lần lượt với Godot 4.8 trên PATH.

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --quit-after 200 -s res://Tests/verify.gd
```

Cần bốn dòng PASS và không có lỗi script. Bộ thử kiểm tra 288 vùng ảnh, mắt, mày, hai kiểu cười, lưng, tỉ lệ, 64 lượt đổi hướng, 24 hoạt ảnh lặp và di chuyển rồi dừng. Bản thử chưa tích hợp vào game chính.
