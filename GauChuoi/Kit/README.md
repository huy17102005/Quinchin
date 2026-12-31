# Gấu Chuối · số 2 trong gia đình Quinchin

Dùng Godot 4.8 mở project.godot trong thư mục này, nhấn F5. Bản xem tự chạy đủ tám hướng. Dùng mũi tên để di chuyển, giữ Shift để bay nhanh và Space để trở về chế độ tự động.

## Tích hợp

Chép thư mục GauChuoi cạnh tệp hướng dẫn này vào gốc dự án Godot đích để có res://GauChuoi/GauChuoi.tscn. Giữ nguyên project.godot, bộ điều khiển và atlas gia đình. Trong [danh sách của Acc 1](https://github.com/huy17102005/Quinchin/blob/513c8a8da2da09568c874712a586f7f0f585960c/Game/features/M0-240/family/plush.gd), Gấu Chuối mang chỉ số 2. Kiểm tra tên nếu danh sách thay đổi.

Ví dụ cho Node2D quản lý di chuyển khi đã chọn Gấu Chuối.

```gdscript
const GAU_CHUOI = preload("res://GauChuoi/GauChuoi.tscn")
var visual

func _ready():
    visual = GAU_CHUOI.instantiate()
    add_child(visual)

func update_visual(velocity: Vector2, look := Vector2.ZERO):
    visual.drive(velocity, look)
```

Gọi update_visual sau khi tính vận tốc thực mỗi khung hình. Node cha xử lý di chuyển, AI và va chạm. Gốc là tâm bóng trên mặt đất. Gấu Chuối luôn lơ lửng, nên airborne() trả về true. Chuyển động lên xuống đã nằm trong ảnh. Giữ nguyên độ cao của node cha. HatAnchor bám theo cuống. Ẩn Shadow nếu bản đồ đã vẽ bóng.

## Tỉ lệ và chuyển động

Ở tỉ lệ 1×, bé cao 95 px từ cuống đến chóp nâu, bằng Capy có giọt xanh. Khung chính diện đầu tiên rộng 51 px. Đuôi luôn cách mốc đất từ 4 đến 10 px. Gốc mỗi ô là (48,116) trong ảnh 96 × 128 px. Tám hàng lần lượt là s, se, e, ne, n, nw, w, sw. Mỗi hàng có 12 khung. Ba tên idle, walk và run tương ứng với lơ lửng tại chỗ, lướt và bay nhanh ở 6, 12 và 18 hình/giây.

## Kiểm thử

Từ đây chạy lần lượt với Godot 4.8 trên PATH.

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --quit-after 200 -s res://Tests/verify.gd
```

Cần bốn dòng PASS và không có lỗi script. Bộ thử kiểm tra 288 khung, một chóp nâu liền, độ cao lơ lửng, mắt, tỉ lệ, 64 lượt đổi hướng, 24 vòng lặp và điều khiển demo. Bản thử tách riêng khỏi game chính.
