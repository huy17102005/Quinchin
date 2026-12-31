# Chupachup · số 9 trong gia đình Quinchin

Mở project.godot bằng Godot 4.8 và nhấn F5. Màn hình nền kem hiện ba góc cùng lúc và tự chuyển qua tám hướng. Nhấn mũi tên để điều khiển một bé, giữ Shift để tăng tốc. Space trở về tự động.

## Tích hợp sau

Chép thư mục Chupachup cạnh tệp này vào gốc dự án Godot đích để có res://Chupachup/Chupachup.tscn. Chỉ cần thư mục đó. Giữ nguyên project.godot, cấu hình, các thành viên khác và atlas gia đình của game. Đối chiếu tên Chupachup với [danh sách gia đình của Acc 1](https://github.com/huy17102005/Quinchin/blob/513c8a8da2da09568c874712a586f7f0f585960c/Game/features/M0-240/family/plush.gd) trước khi chọn theo chỉ số.

Ví dụ dùng trong Node2D của nhân vật khi thành viên số 9 được chọn.

```gdscript
const PLUSH = preload("res://Chupachup/Chupachup.tscn")
var visual

func _ready():
    visual = PLUSH.instantiate()
    add_child(visual)

func update_visual(velocity: Vector2, look := Vector2.ZERO):
    visual.drive(velocity, look)
```

Gọi update_visual sau khi tính vận tốc thực mỗi khung hình. Node cha quản lý vị trí, va chạm và AI. (0,0) là tâm bóng trên đất. Bé tự lơ lửng, tránh cộng thêm độ cao bay. Nếu game đã vẽ bóng, ẩn Shadow. HatAnchor đi theo đỉnh đầu. Tỉ lệ mặc định 0,85× để thử cạnh các bé đã dựng. Để thử ở cỡ nhỏ gần TOP 37 của M0-240, đặt scale đồng đều khoảng 0,43× rồi đối chiếu trên bản đồ. Chưa chốt kích thước trong game.

Có thể gọi face(hướng) để nhìn khi đứng hoặc set_motion(hướng, chạy, nhịp) để điều khiển trực tiếp. Ba bảng ảnh trong suốt, ô 96 × 112, gốc đất (48,105), hàng s, se, e, ne, n, nw, w, sw. Mỗi hàng 12 khung. idle, walk và run tương ứng lơ lửng, lướt và lướt nhanh, với 6, 12 và 18 hình/giây. Lưng liền màu, hai góc ngang oval dẹt. Huy hiệu nhỏ được giản lược ở độ phân giải pixel.

## Kiểm thử

Từ thư mục chứa project.godot chạy lần lượt

```sh
godot --headless --path . --import
godot --headless --path . --fixed-fps 60 --quit-after 200 -s res://Tests/verify.gd
```

Cần bốn dòng PASS, gồm 288 vùng ảnh, dáng ngang, lưng, 64 lần đổi hướng, phát hết 24 hoạt ảnh lặp và di chuyển rồi dừng trong demo. Chưa thử trong game chính.
