# Dưa Hấu · số 1 trong gia đình Quinchin

Dùng Godot 4.8 mở project.godot trong thư mục này, nhấn F5. Bản xem tự chạy đủ tám hướng. Dùng mũi tên để di chuyển, giữ Shift để chạy và Space để trở về chế độ tự động.

## Tích hợp

Chép thư mục DuaHau cạnh tệp hướng dẫn này vào gốc dự án Godot đích để có res://DuaHau/DuaHau.tscn. Giữ nguyên project.godot, bộ điều khiển và atlas gia đình. Trong [danh sách của Acc 1](https://github.com/huy17102005/Quinchin/blob/513c8a8da2da09568c874712a586f7f0f585960c/Game/features/M0-240/family/plush.gd), Dưa Hấu mang chỉ số 1. Kiểm tra tên nếu danh sách thay đổi.

Ví dụ cho Node2D quản lý di chuyển khi đã chọn Dưa Hấu.

```gdscript
const DUA_HAU = preload("res://DuaHau/DuaHau.tscn")
var visual

func _ready():
    visual = DUA_HAU.instantiate()
    add_child(visual)

func update_visual(velocity: Vector2, look := Vector2.ZERO):
    visual.drive(velocity, look)
```

Gọi update_visual sau khi tính vận tốc thực mỗi khung hình. Node cha xử lý di chuyển, AI và va chạm. Gốc là tâm bóng dưới chân. Dưa Hấu đi trên mặt đất, có HatAnchor bám đỉnh đầu. Ẩn Shadow nếu bản đồ đã vẽ bóng. Có thể dùng face(hướng) để nhìn khi đứng hoặc set_motion(hướng, chạy, nhịp) để chọn hoạt ảnh thủ công.

Dưa Hấu đứng chính diện rộng 101 px và cao 51 px ở khung đầu. Capy lớn có giọt xanh cao 95 px. Hai cảnh dùng cùng tỉ lệ 1×, cùng mốc mặt đất. Khi đổi cỡ trên bản đồ, nhân tỉ lệ cả hai với cùng hệ số. Mặt trước có bốn hạt và miệng cười, mặt sau trơn. Hai chân trắng bước luân phiên.

Mỗi ô 128 × 112 px, mốc đất (64,100), tám hàng s, se, e, ne, n, nw, w, sw. Mỗi hàng 12 khung. idle, walk, run lần lượt 6, 12 và 18 hình/giây.

## Kiểm thử

Từ đây chạy lần lượt với Godot 4.8 trên PATH.

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --quit-after 200 -s res://Tests/verify.gd
```

Cần bốn dòng PASS và không có lỗi script. Bộ thử kiểm tra 288 vùng ảnh, mặt trước, lưng, chân trắng, tỉ lệ, 64 lượt đổi hướng, 24 hoạt ảnh lặp và di chuyển rồi dừng. Bản thử chưa tích hợp vào game chính.
